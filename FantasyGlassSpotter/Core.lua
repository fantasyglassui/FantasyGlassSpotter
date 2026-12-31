-- Fantasy Glass Spotter: Core
-- Records mob sightings (target, mouseover, nameplates) and stores them as
-- spawn points per map. NPC positions aren't exposed to addons, so each
-- sighting is stored at YOUR position when you saw the mob; points within
-- MERGE_YARDS of each other are merged into one spawn point.

local ADDON, ns = ...
local L = ns.L
_G.FantasyGlassSpotter = ns

ns.ICON_PATH = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_"
ns.LOGO = "Interface\\AddOns\\FantasyGlassSpotter\\Media\\icon"
ns.MINIMAP_ICON = "Interface\\AddOns\\FantasyGlassSpotter\\Media\\minimap" -- the spyglass alone, for round buttons
ns.ISSUES_URL = "https://github.com/fantasyglassui/FantasyGlassSpotter/issues/new?template=bug_report.yml"
-- Some client builds expose both APIs but provide only a subset of
-- metadata in the namespace. Keep an explicit mismatching tag visible.
local function readMetadata(get,folder,field)
 if type(get)~="function" then return end
 local ok,v=pcall(get,folder,field)
 if ok and type(v)=="string" and v:find("%S") then return v:match("^%s*(.-)%s*$") end
end
function ns.AddonMetadata(folder,field)
 local api=type(C_AddOns)=="table" and C_AddOns.GetAddOnMetadata
 local v=readMetadata(api,folder,field)
 if v then return v end
 if api~=_G.GetAddOnMetadata then return readMetadata(_G.GetAddOnMetadata,folder,field) end
end
ns.version=ns.AddonMetadata(ADDON,"Version") or "?"
ns.ICON_COLORS = { -- matches the raid target icons 1..8
	"ffff00", "ff7f00", "c040ff", "00ff00", "c0c0c0", "3399ff", "ff3333", "ffffff",
}

local MERGE_YARDS = 30       -- sightings closer than this become one point
local MERGE_FALLBACK = 0.012 -- map-units radius if map size is unknown
local MAX_POINTS = 150       -- per mob, per map

local issecret = _G.issecretvalue or function() return false end
local function clean(v)
	if issecret(v) or v == nil then return nil end
	return v
end
ns.clean = clean

-- An unavailable unit token has no identity. Avoid stale targets and
-- never substitute the last visible unit for an unreadable one.
local function unitText(fn,unit)
 if type(fn)~="function" then return end
 local ok,value=pcall(fn,unit)
 if ok and type(clean(value))=="string" and value~="" then return value end
end
function ns.ReadUnitGUID(unit) return unitText(UnitGUID,unit) end

-- An absent optional event must not abort the rest of a module. Keep the
-- names local and report each once, even if several features listen.
ns.missingEvents={}
function ns.OptionalEvent(frame,event)
 local ok,registered=pcall(frame.RegisterEvent,frame,event)
 if ok and registered~=false then return true end
 ns.missingEvents[event]=true
 return false
end
-- Only allocate a fallback frame if this client cannot schedule a delay.
-- Never replace the global timer API. Work posted by a callback waits for
-- the next frame, including zero-delay auction batches.
local afterFrame,queue,nextAt=nil,{},math.huge
local function enqueue(job)
 queue[#queue+1]=job
 nextAt=math.min(nextAt,job.at)
end
local function dispatch(f)
 local now=GetTime()
 if now<nextAt then return end
 local due=queue
 queue,nextAt={},math.huge
 for _,job in ipairs(due) do
  if job.at>now then enqueue(job)
  else
   local ok,err=pcall(job.fn)
   if not ok then ns:LogError("delayed update",err) end
  end
 end
 if #queue==0 then f:Hide() end
end
function ns.After(delay,fn)
 local api=type(C_Timer)=="table" and C_Timer.After
 if type(api)=="function" then
  local ok,accepted=pcall(api,delay,fn)
  if ok and accepted~=false then return end
 end
 if not afterFrame then
  afterFrame=CreateFrame("Frame")
  afterFrame:SetScript("OnUpdate",dispatch)
 end
 enqueue({at=GetTime()+delay,fn=fn})
 afterFrame:Show()
end

-- Wallet APIs can be temporarily unavailable on a loading screen or
-- logout. Only use a real reading as the baseline for a cash change.
function ns.ReadWallet()
 if type(GetMoney)~="function" then return end
 local ok,value=pcall(GetMoney)
 if not ok then return end
 value=clean(value)
 if type(value)=="number" and value>=0 and value<1e18 and value%1==0 then return value end
end
function ns.ValidID(v) return type(v)=="number" and v>=1 and v<=2147483647 and v%1==0 end
function ns.ValidCoordinate(v) return type(v)=="number" and v>=0 and v<=1 end

-- Both editors, checkpoints and the FGSR1 codec use the same route limits.
ns.RouteLimits = { stops = 400, routes = 50, name = 80 }
ns.RouteNameKey = _G.strlower or string.lower
function ns.RouteName(value)
 if type(value)~="string" or value:find("[|%c]") then return end
 local name=value:match("^%s*(.-)%s*$")
 if name~="" and #name<=ns.RouteLimits.name then return name end
end

function ns.ValidRouteStops(stops)
 if type(stops)~="table" or #stops<1 or #stops>ns.RouteLimits.stops then return false end
 local count=0
 for i,p in pairs(stops) do
  if type(i)~="number" or i%1~=0 or i<1 or i>#stops or type(p)~="table" or
   not ns.ValidCoordinate(p.x) or not ns.ValidCoordinate(p.y) then return false end
  count=count+1
 end
 return count==#stops
end

local defaults = {
	mobs = {},     -- [npcID] = { name, minLevel, maxLevel, class, maps = { [mapID] = { {x,y,n,t}, ... } } }
	tracked = {},  -- [npcID] = iconIndex (1-8)
	kills = {},    -- [npcID] = { {t, m, x, y}, ... } recent kills
	respawn = {},  -- [npcID] = { seconds, ... } measured respawn times
	rareLog = {},  -- newest first: { id, name, t, m, x, y, src }
	rareHours = {},   -- [npcID] = { [hour+1] = sightings }: when rares are up (Insight.lua)
	watchlist = {},   -- [npcID] = true: rares to alert for in "watchlist" mode
	rareAlerted = {}, -- [npcID] = last alert time (cooldown)
	recentSearches = {}, -- the window's last searches, newest first
	patrols = {},        -- learned patrols: [npcID][mapID] = { { p = {x,y,...}, n, t, mine, others }, ... } (Learn.lua)
	absent = {},         -- database spots you visited without the mob: ["npc:map:x:y"] = { v, t, ok } (Learn.lua)
	market = {},         -- Auction House prices: ["realm-faction"] = { prices = { [itemID] = copper }, t, listings, items } (Market.lua)
	goldSession = {},    -- the gold-per-hour session in progress (GoldRate.lua)
	goldHistory = {},    -- finished sessions, newest first: { t, s, v, z }
	savedRoutes = {},    -- loops you saved: [name] = { mapID, label, kind, node, stops, t } (Route.lua)
	routeStats = {},     -- gold per hour by farming route: [label] = { runs, v, s, t } (GoldRate.lua)
	picked = {},
	pickedLast = {},     -- a spot's last pick, to time the next one: ["name|map|x:y"] = time
	nodeRespawn = {},    -- learned gaps between picks of one spot: [name] = { seconds, ... }         -- nodes you gathered, hidden until they're likely back: ["name|map|x:y"] = time (Gathering.lua)
	settings = {
		record = true,    -- record mobs you see (turn off for a read-only viewer)
		bundled = true,   -- use the bundled spawn database (Data.lua)
		showAll = false,  -- show every recorded mob on the world map, not just tracked ones
		worldmap = true,
		minimap = true,
		alert = true,     -- warn when a tracked mob appears nearby
		sound = true,
		pinSize = 14,
		ignoreCritters = true,
		hideFriendly = true,   -- hide friendly NPCs in zone lists
		minimapButton = true,
		mapSearch = true,      -- search bar on the world map
		otherAddons = true,    -- spots from other installed add-ons (Sources.lua)
		fguiToasts = false,    -- with Fantasy Glass UI: alerts as its notices instead of Spotter's cards
		flashTaskbar = true,   -- flash the game's taskbar icon with an alert
		alertSounds = { rare = "warning", group = "ping", tracked = "ready", soon = "bell", bags = "bell" },
		routes = true,         -- draw patrol routes
		edgeArrow = true,      -- minimap rim arrow to the nearest tracked spawn
		shareParty = true,     -- share sightings/alerts with party & raid members running Fantasy Glass Spotter
		shareGuild = false,    -- ...and with your guild
		network = true,        -- the Spotter network: everyone running the add-on (Network.lua)
		acceptShared = true,   -- store sightings other players share with you
		groupRareAlerts = true,-- alert when someone in your group spots a rare
		vignettes = true,      -- use rare markers (vignettes) if the client has them
		livePins = true,       -- live pins for rares whose marker is visible
		pauseScan = true,      -- no scanning in dungeons, battlegrounds and cities (Tools.lua)
		fguiTheme = false,     -- with Fantasy Glass UI: take its theme's colours and fonts instead of Frosted HUD
		nameplateTags = true,  -- a mark over tracked mobs' and rares' nameplates
		tooltipLines = true,   -- respawn, worth and price lines in unit and item tooltips
		rareAlerts = "all",    -- "all", "watchlist" or "off"
		rareCooldown = 10,     -- minutes before the same rare alerts again
		nodes = {},            -- [node name] = true: herb / ore / chest types shown on the maps
		nodeWorldmap = true,
		nodeMinimap = true,
		timerPanel = true,     -- the on-screen rare timer panel
		panelLocked = false,   -- the on-screen panel (rare timers, gold per hour) can't be dragged
		routeAutoAdvance = true, -- farming route: move to the next stop when you reach one
		nodesMySkill = true,   -- leave herbs and ore above your skill off the maps
		glassPins = true,      -- glass map markers (Pins.lua); off: the plain icons
		goldPanel = true,      -- the gold-per-hour panel (shows once a session has loot)
		goldAutoStart = true,  -- a session starts with the first counted loot
		goldIdle = 10,         -- minutes without counted loot before a session pauses (0: never)
		goldCount = { herb = true, ore = true, skin = true, fish = true, chest = false, mob = false, trash = true, money = false },
		priceSource = "ah",    -- "ah": Auction House prices (vendor when there's none), "vendor"
		autoScan = false,      -- scan the Auction House when it opens (at most once an hour)
		windowScale = 1,
  glassPalette = "Mint", compact = false,
  miniTracker = false, goalNotices = true, goalChime = false, farmReminders = true, timeNotices=true, slowNotices=true, bagNotices=true, chatNotices=true, mapGrouping="Auto", mapCooldown="Auto", sightCards = true, sightScale=1, sightAlpha=1, sightSeconds=20, sightSound="Default",
  simpleFarm = false, trackerFolded = false, trackerLocked = false,
		filters = { rare = false, elite = false, level = false },
		buttonAngle = 200,
	},
}

local function applyDefaults(dst, src)
	for k, v in pairs(src) do
		if type(v) == "table" then
			if type(dst[k]) ~= "table" then dst[k] = {} end
			applyDefaults(dst[k], v)
		elseif dst[k] == nil then
			dst[k] = v
		end
	end
end

---------------------------------------------------------------------------
-- Only fill missing preferences. Preserve unfamiliar keys and collections
-- added by earlier builds. Never treat a malformed flag as permission.
local permissions={shareParty=true,shareGuild=true,network=true,acceptShared=true,record=true}
local function repair(t,base)
 for k,default in pairs(base) do
  local v=t[k]
  if type(default)=="table" then
   if type(v)~="table" then v={};t[k]=v end
   repair(v,default)
  elseif type(v)~=type(default) or type(v)=="number" and (v~=v or math.abs(v)==math.huge) then
   t[k]=default
  end
 end
end
function ns.NormalizeSettings(s,existingCharacter)
 for k in pairs(permissions) do
  if (existingCharacter or s[k]~=nil) and type(s[k])~="boolean" then s[k]=false end
 end
 repair(s,defaults.settings)
 -- Only repair presentation fields. Leave custom keys and permissions alone.
 for _,key in ipairs({"mapGrouping","mapCooldown"}) do
  if s[key]~="On" and s[key]~="Off" then s[key]="Auto" end
 end
 if s.sightScale<.7 or s.sightScale>1.4 then s.sightScale=1 end
 if s.sightAlpha<.5 or s.sightAlpha>1 then s.sightAlpha=1 end
 if s.sightSeconds<8 or s.sightSeconds>90 then s.sightSeconds=20 end
 if s.sightSound~="Ping" and s.sightSound~="Bell" and s.sightSound~="Silent" then s.sightSound="Default" end
 local function offset(x)return type(x)=="number" and math.abs(x)<10000 end
 local p=s.miniOffset
 if type(p)~="table" or not offset(p[1]) or not offset(p[2]) then s.miniOffset=nil end
 local anchors={TOP=true,TOPLEFT=true,TOPRIGHT=true,CENTER=true,LEFT=true,RIGHT=true,BOTTOM=true,BOTTOMLEFT=true,BOTTOMRIGHT=true}
 p=s.alertPos
 if type(p)~="table" or not anchors[p[1]] or not anchors[p[2]] or not offset(p[3]) or not offset(p[4]) then s.alertPos=nil end
 if s.windowScale<.5 or s.windowScale>2 then s.windowScale=1 end
 if s.pinSize<8 or s.pinSize>32 or s.pinSize%1~=0 then s.pinSize=14 end
 if s.rareCooldown<0 or s.rareCooldown>240 or s.rareCooldown%1~=0 then s.rareCooldown=10 end
 if s.goldIdle<0 then s.goldIdle=10 end
 if s.rareAlerts~="all" and s.rareAlerts~="watchlist" and s.rareAlerts~="off" then s.rareAlerts="all" end
end
-- Presentation preference only. Scope follows the active settings table.
function ns:SimpleView()
 return self.db and self.db.settings and self.db.settings.simpleFarm==true or false
end
function ns:SetSimpleView(on)
 self.db.settings.simpleFarm=on==true
 self.simpleExpanded=nil
 self:RefreshFarmTracker()
 if self.route then self:UpdateRouteBar() end
end
function ns.IsPermission(k)return permissions[k] end

-- Callbacks (UI / pins refresh when data changes)
---------------------------------------------------------------------------
ns.listeners = {}
function ns:OnChange(fn) table.insert(self.listeners, fn) end
function ns:Notify()
 if self.InvalidateFarmMobSpatial then self:InvalidateFarmMobSpatial() end
	if self.suspendNotify then self.pendingNotify = true; return end
	for _, fn in ipairs(self.listeners) do
		local ok, err = pcall(fn)
		if not ok then self:LogError("refresh", err) end
	end
end

-- Errors the add-on caught and survived: kept for Report a problem (last 25, repeats counted)
ns.errorLog = {}
function ns:LogError(where, err)
	local msg = (where .. ": " .. tostring(err)):sub(1,2048)
	local log = self.errorLog
	for _, e in ipairs(log) do
		if e.msg == msg then
			e.count = e.count + 1
			e.t = time()
			return
		end
	end
	table.insert(log, 1, { msg = msg, count = 1, t = time() })
	while #log > 25 do table.remove(log) end
	if self.debug then self:Print(ns.Hex("bad") .. msg .. "|r") end
end

-- run fn without a refresh per change, then refresh once
function ns:Batch(fn)
	local previous = self.suspendNotify
	self.suspendNotify = true
	local ok, err = pcall(fn)
	self.suspendNotify = previous
 self.importCounts=nil
	if not previous and self.pendingNotify then self.pendingNotify = false; self:Notify() end
	if not ok then error(err, 0) end
end

function ns:IsRareClass(class)
	return class == "rare" or class == "rareelite" or class == "worldboss" or class == "rare-marker"
end

function ns:Print(msg)
	DEFAULT_CHAT_FRAME:AddMessage("|cff33ccffFantasy Glass|r Spotter: " .. tostring(msg))
end

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
function ns.NpcIDFromGUID(guid)
	guid = clean(guid)
	if type(guid) ~= "string" then return nil end
	local unitType, _, _, _, _, npcID = strsplit("-", guid)
	if unitType ~= "Creature" and unitType ~= "Vehicle" then return nil end
	return tonumber(npcID)
end

function ns.MapInfo(mapID)
 if not ns.ValidID(mapID) or not C_Map or type(C_Map.GetMapInfo)~="function" then return end
 local ok,info=pcall(C_Map.GetMapInfo,mapID)
 if ok and type(clean(info))=="table" then return info end
end
function ns.GetMapName(mapID)
	local info=ns.MapInfo(mapID)
	if info and type(clean(info.name))=="string" and info.name~="" then return info.name end
	return L["Map "] .. tostring(mapID)
end

-- Use a map ID alone for lists. Navigation always needs a valid pair.
local function currentMap()
 local api=C_Map and C_Map.GetBestMapForUnit
 if type(api)~="function" then return end
 local id=clean(api("player"))
 if ns.ValidID(id) then return id end
end
function ns.CurrentMap()
 local ok,id=pcall(currentMap)
 if ok then return id end
end
-- Called inside a protected read by position, native pins and rare markers.
function ns.PositionXY(pos)
 if not clean(pos) then return end
 local x,y
 if type(pos.GetXY)=="function" then x,y=pos:GetXY()
 elseif type(pos)=="table" then x,y=pos.x,pos.y end
 x,y=clean(x),clean(y)
 if ns.ValidCoordinate(x) and ns.ValidCoordinate(y) then return x,y end
end
local function position()
 local mapID=currentMap()
 if not mapID or type(C_Map.GetPlayerMapPosition)~="function" then return end
 local x,y=ns.PositionXY(C_Map.GetPlayerMapPosition(mapID,"player"))
 if not x or (x==0 and y==0) then return end
 return mapID,x,y
end

function ns.PlayerMapPos()
	local ok,map,x,y=pcall(position)
	if ok then return map,x,y end
	return nil
end

local function mapYards(mapID)
	if C_Map and C_Map.GetMapWorldSize then
		local ok, w, h = pcall(C_Map.GetMapWorldSize, mapID)
		if ok and type(clean(w))=="number" and type(clean(h))=="number" and w>0 and h>0 and w<math.huge and h<math.huge then return w,h end
	end
	return nil
end
ns.MapYards = mapYards

-- fromOthers: the point came from a friend's code or a group member (it isn't contributed as yours)
-- o: weight (sightings this counts as; 0 = only sharpens the position), q (how precise: 2 = exact
-- rare marker, 1 = within 10 yards, 0.5 = within 28, 0.15 = only on a far nameplate), fromOthers, net
local function addPoint(mob, mapID, x, y, o)
	local weight = o.weight or 1
	local q = o.q or 0.5
	local fromOthers, net = o.fromOthers, o.net
	mob.maps[mapID] = mob.maps[mapID] or {}
	local pts = mob.maps[mapID]
	local w, h = mapYards(mapID)
	-- a far sighting may be off by a nameplate's range, so it joins a spot from further away
	local radius = MERGE_YARDS + (q < 0.4 and 15 or 0)
	local best, bestDist
	for _, p in ipairs(pts) do
		local dx, dy = p.x - x, p.y - y
		local d
		if w then
			d = math.sqrt((dx * w) ^ 2 + (dy * h) ^ 2)
			if d <= radius and (not bestDist or d < bestDist) then best, bestDist = p, d end
		else
			d = math.sqrt(dx * dx + dy * dy)
			if d <= MERGE_FALLBACK and (not bestDist or d < bestDist) then best, bestDist = p, d end
		end
	end
	local now = time()
	if best then
  if fromOthers and best.mine then return false end
  if not fromOthers and best.others then
   best.x,best.y,best.n,best.q,best.mine,best.others,best.t=x,y,1,q,true,nil,now
   return false
  end
  -- the centre is weighted by precision: close and exact sightings pull hardest
		local Q = best.q or (best.n * 0.3)
		best.x = (best.x * Q + x * q) / (Q + q)
		best.y = (best.y * Q + y * q) / (Q + q)
		best.q = math.min(Q + q, 200)
		best.n = best.n + weight
		best.t = now
		if not fromOthers then best.mine = true end
		if net then best.net = math.max(best.net or 0, net) end
		return false
	end
	if weight == 0 then weight = 1 end
	table.insert(pts, { x = x, y = y, n = weight, q = q, t = now, mine = (not fromOthers) or nil, others = fromOthers or nil, net = net })
	if #pts > MAX_POINTS then
		-- drop the least-confirmed, oldest point
		local worst = 1
		for i, p in ipairs(pts) do
			local q = pts[worst]
			if p.n < q.n or (p.n == q.n and p.t < q.t) then worst = i end
		end
		table.remove(pts, worst)
	end
	return true
end

---------------------------------------------------------------------------
-- Recording
---------------------------------------------------------------------------
local seenGUID,seenRing,seenCursor={},{},1
local function remember(guid,q,map)
 if type(guid)~="string" or seenGUID[guid] then return end
 local old=seenRing[seenCursor];if old then seenGUID[old]=nil end
 seenRing[seenCursor]=guid; seenCursor=seenCursor%20000+1
 seenGUID[guid]={q=q,m=map}
end
-- how precisely your position stands for a unit's: within 10 yards, within 28, or further (nameplate range)
function ns.UnitPrecision(unit)
	if CheckInteractDistance then
		local ok, near = pcall(CheckInteractDistance, unit, 3)
		if ok and near then return 1 end
		local ok2, mid = pcall(CheckInteractDistance, unit, 4)
		if ok2 and mid then return 0.5 end
	end
	return 0.15
end

ns.observeHooks = {}   -- fn(unit, guid, npcID, q, mapID, x, y) every time a mob is seen (Learn.lua)
function ns:RunObserveHooks(unit, guid, npcID, q, mapID, x, y)
	for _, fn in ipairs(self.observeHooks) do
		local ok, err = pcall(fn, unit, guid, npcID, q, mapID, x, y)
		if not ok then self:LogError("observe", err) end
	end
end
ns.sightingHooks = {}  -- fn(npcID, guid, name, mapID, x, y, class) after a new mob instance is seen

-- alerts: Alerts.lua (ns:Alert)

-- extra text for alerts, e.g. " (spawned 4m ago)"; filled in by Timers.lua
function ns:AlertSuffix(guid) return "" end

local function alertTracked(npcID, name, guid)
	local mapID, x, y = ns.PlayerMapPos()
	ns:Alert(guid, npcID, (name or ns:NpcName(npcID) or (L["NPC "] .. npcID)) .. L[" is nearby!"] .. ns:AlertSuffix(guid),
		{ kind = "tracked", guid = guid, name = name, mapID = mapID, x = x, y = y })
end

-- Store one sighting. opts: { weight, level, class, name }. Returns true if it made a new point.
-- a zone, city or dungeon map; never the world or a continent (where a "spot" covers half a continent)
function ns.IsSpotMap(mapID)
	if type(mapID) ~= "number" then return false end
 local info=ns.MapInfo(mapID)
	return not (info and type(info.mapType) == "number" and info.mapType < 3)
end

function ns:AddSighting(npcID, mapID, x, y, opts)
	opts = opts or {}
	if not (self.ValidID(npcID) and self.ValidID(mapID) and self.ValidCoordinate(x) and self.ValidCoordinate(y) and ns.IsSpotMap(mapID)) then return false end
	local mob = self.db.mobs[npcID]
 if opts.fromOthers then
  local count=self.suspendNotify and self.importCounts
  if not count then
   count={points=0,mobs=0}
   for _,record in pairs(self.db.mobs) do
    count.mobs=count.mobs+1
    for _,points in pairs(record.maps) do count.points=count.points+#points end
   end
   if self.suspendNotify then self.importCounts=count end
  end
  if count.points>=50000 or (not mob and count.mobs>=5000) then return false end
  if mob then
   local m=0; for _ in pairs(mob.maps) do m=m+1 end
   if not mob.maps[mapID] and m>=16 then return false end
   local pts=mob.maps[mapID]; if pts and #pts>=150 then return false end
  end
  opts={fromOthers=true,weight=1,name=opts.name,q=opts.q,net=opts.net,level=opts.level,class=opts.class}
 end
	if not mob then
  if self.importCounts then self.importCounts.mobs=self.importCounts.mobs+1 end
		mob = { maps = {} }
		self.db.mobs[npcID] = mob
	end
	if type(opts.name)=="string" and opts.name ~= "" and (not opts.fromOthers or not mob.name) then mob.name = opts.name:sub(1, 120) end
	local level = opts.level
	if type(level) == "number" and level > 0 then
		mob.minLevel = math.min(mob.minLevel or level, level)
		mob.maxLevel = math.max(mob.maxLevel or level, level)
	end
	if opts.class then mob.class = opts.class end
	local isNew = addPoint(mob, mapID, x, y, { weight = opts.weight, q = opts.q or (opts.fromOthers and 0.3 or 0.5),
		fromOthers = opts.fromOthers, net = opts.net })
	if self.importCounts and isNew then self.importCounts.points=self.importCounts.points+1 end
 if self.spawnBrowserOpen and (isNew or self.spawnFocus==npcID) then self.spawnRevision=(self.spawnRevision or 0)+1 end
 if self.FireAPI then self:FireAPI("SIGHTING", npcID, mapID, x, y, opts.fromOthers and "shared" or "mine") end
	self:Notify()
	return isNew
end

-- a unit counts as "seen" once per spawned instance (GUID)
function ns:SeenGUID(guid) return seenGUID[guid] end
function ns:MarkSeen(guid) remember(guid,2,0) end -- (an exact marker sighting)

local function recordUnit(unit)
	if ns.ScanPaused and ns:ScanPaused() then return end
	if not UnitExists(unit) then return end
	local guid = ns.ReadUnitGUID(unit)
	local npcID = ns.NpcIDFromGUID(guid)
	if not npcID then return end

	local name = unitText(UnitName,unit)
	if ns.db.tracked[npcID] then alertTracked(npcID, name, guid) end
	local seen = seenGUID[guid]
	if seen then
		-- seen again, maybe closer: sharpen its spot (it isn't counted again), and let the learners look
		local mapID, x, y = ns.PlayerMapPos()
		if not mapID then return end
		local q = ns.UnitPrecision(unit)
		if q >= seen.q + 0.3 and mapID == seen.m and ns.db.settings.record then
			seen.q = q
			ns:AddSighting(npcID, mapID, x, y, { weight = 0, q = q })
		end
		ns:RunObserveHooks(unit, guid, npcID, q, mapID, x, y)
		return
	end

	if ns.db.settings.ignoreCritters then
		local ctype = clean(UnitCreatureType(unit))
		if ctype == "Critter" or ctype == "Non-combat Pet" then return end
	end

	local mapID, x, y = ns.PlayerMapPos()
	if not mapID then return end -- e.g. inside instances with no map position
	local q = ns.UnitPrecision(unit)
	remember(guid,q,mapID)

	local level = clean(UnitLevel(unit))
	local class = clean(UnitClassification(unit))
	if ns.db.settings.record then
		ns:AddSighting(npcID, mapID, x, y, { name = name, level = level, class = class, q = q })
	end
	ns:RunSightingHooks(npcID, guid, name, mapID, x, y, class)
	ns:RunObserveHooks(unit, guid, npcID, q, mapID, x, y)
end

function ns:RunSightingHooks(...)
	for _, fn in ipairs(self.sightingHooks) do
		local ok, err = pcall(fn, ...)
		if not ok then self:LogError("sighting hook", err) end
	end
end

function ns:RecordUnit(unit)
	local ok, err = pcall(recordUnit, unit)
	if not ok then self:LogError("recording", err) end
end

---------------------------------------------------------------------------
-- Bundled database (FantasyGlassSpotter_Data, loaded on first use)
---------------------------------------------------------------------------
local RANKS = { [0] = "normal", "elite", "rareelite", "worldboss", "rare" }
ns.RANKS = RANKS

local f = CreateFrame("Frame")
-- Permit one new attempt after combat or an explicit installation check.
-- Repeated map, search and price lookups must never become a retry loop.
function ns:RetryDataLoad()
 if not self.dataRetry or self.bundled or self.foreverPack then return end
 if type(InCombatLockdown)=="function" then
  local ok,busy=pcall(InCombatLockdown)
  if not ok or busy then return end
 end
 self.dataTried,self.dataRetry=nil,nil
end

function ns:EnsureData()
	if type(self.bundled)=="table" then
		if self.ApplyResourceNames then self:ApplyResourceNames() end
		self.dataFailure,self.dataRetry=nil,nil
		if not self.playerLayer and self.MergePlayerRecords then self:MergePlayerRecords() end
		return true
	end
	if self.dataTried then return false end
	self.dataTried = true
	local load = type(C_AddOns)=="table" and C_AddOns.LoadAddOn
	local legacy=_G.LoadAddOn
	local ok, loaded, reason
	if type(load)=="function" then ok,loaded,reason=pcall(load,"FantasyGlassSpotter_Data") end
	-- Do not retry an explicit disabled/missing response or a partial load.
	if not ok and not self.bundled and not self.foreverPack and type(legacy)=="function" and legacy~=load then
		ok,loaded,reason=pcall(legacy,"FantasyGlassSpotter_Data")
	end
	if type(self.bundled)~="table" then
		self.bundled=nil
		self.dataFailure=type(reason)=="string" and reason or (ok and "incomplete" or "load failed")
		if not self.foreverPack and not self.fieldIndex and not self.foreverSpawns then
			if reason=="IN_COMBAT" or reason=="IN_COMBAT_LOCKDOWN" then
				self.dataRetry="combat"
				ns.OptionalEvent(f,"PLAYER_REGEN_ENABLED")
				self:Print("Community data is unavailable during combat. Try again after combat.")
				return false
			elseif not ok or (not loaded and reason==nil) then
				self.dataRetry="manual"
				self:Print("Community data could not load. Run /fgs check to retry.")
				return false
			end
		end
		self:Print(L["The spawn database (FantasyGlassSpotter_Data) isn't installed or is disabled"]
			.. (reason and (" (" .. tostring(reason) .. ")") or "") .. L[". Only your own sightings are available."])
		return false
	end
	if self.ApplyResourceNames then self:ApplyResourceNames() end
	self.dataFailure,self.dataRetry=nil,nil
	if self.MergePlayerRecords then self:MergePlayerRecords() end
	return true
end

function ns:Bundled(npcID)
	if not self.db.settings.bundled then return nil end
	if not self.bundled and not self:EnsureData() then return nil end
	return self.bundled[npcID]
end

-- the mob's name in the client's language when we have it
function ns:NpcName(npcID)
	local b = self.bundled and self.bundled[npcID]
	return (self.npcNames and self.npcNames[npcID]) or (b and b[1]) or nil
end

-- Merged info for a mob, or nil if neither source knows it
function ns:MobInfo(npcID)
	local mob, b = self.db.mobs[npcID], self:Bundled(npcID)
	if not mob and not b then return nil end
	local info = { npcID = npcID, recorded = mob ~= nil and next(mob.maps) ~= nil, inDB = b ~= nil }
	local observed=mob and mob.name
 if b and self.oldCommunityLabel and observed==self.oldCommunityLabel[npcID] then observed=nil end
 info.name = observed or self:NpcName(npcID) or (L["NPC "] .. npcID)
	info.minLevel = (mob and mob.minLevel) or (b and b[2] ~= 0 and b[2]) or nil
	info.maxLevel = (mob and mob.maxLevel) or (b and b[3] ~= 0 and b[3]) or nil
	info.class = (mob and mob.class) or (b and RANKS[b[4]]) or nil
	info.friendly = b and b[5] or nil
	info.subName = b and b[6] or nil
	return info
end

-- set of mapIDs this mob has points on
function ns:MapsFor(npcID)
	local out = {}
	local mob, b = self.db.mobs[npcID], self:Bundled(npcID)
	if mob then for m in pairs(mob.maps) do out[m] = true end end
	if b then for m in pairs(b[7]) do out[m] = true end end
	-- spots other installed add-ons know (Sources.lua)
	if self.ExternalSpawns then
		local ext = self:ExternalSpawns(npcID)
		if ext then for m in pairs(ext) do out[m] = true end end
	end
	return out
end

local dbPointCache,pointSlots,pointCursor = {},{},0
local function bundledPoints(b, npcID, mapID)
	local key = b[7][mapID] -- the immutable source list identifies this spawn set
	local list = dbPointCache[key]
	if not list then
		list = {}
		local flat = b[7][mapID]
		if flat then
			for i = 1, #flat - 1, 2 do
				list[#list + 1] = { x = flat[i] / 100, y = flat[i + 1] / 100, db = true }
			end
		end
		pointCursor=pointCursor%256+1
  local old=pointSlots[pointCursor]
  if old then dbPointCache[old]=nil end
  pointSlots[pointCursor]=key
  dbPointCache[key]=list
	end
	return list
end

-- all points for a mob on one map: recorded first, then database points
-- (database points that one of your recordings already covers are skipped)
function ns:PointsFor(npcID, mapID)
	local out = {}
	local mob, b = self.db.mobs[npcID], self:Bundled(npcID)
	local mine = mob and mob.maps[mapID]
	if mine then for _, p in ipairs(mine) do out[#out + 1] = p end end
	if b and b[7][mapID] then
		local w, h = mapYards(mapID)
		for _, p in ipairs(bundledPoints(b, npcID, mapID)) do
			local covered = false
			if mine then
				for _, q in ipairs(mine) do
					local dx, dy = p.x - q.x, p.y - q.y
					local d = w and math.sqrt((dx * w) ^ 2 + (dy * h) ^ 2) <= MERGE_YARDS
						or (math.sqrt(dx * dx + dy * dy) <= MERGE_FALLBACK)
					if d then covered = true; break end
				end
			end
			if not covered then out[#out + 1] = p end
		end
	end
	-- then spots from other add-ons, where neither you nor the database has one close by
	local ext = self.ExternalSpawns and self:ExternalSpawns(npcID)
	if ext and ext[mapID] then
		local w, h = mapYards(mapID)
		local n = #out
		for _, p in ipairs(ext[mapID]) do
			local covered = false
			for i = 1, n do
				local q = out[i]
				local dx, dy = p.x - q.x, p.y - q.y
				if (w and math.sqrt((dx * w) ^ 2 + (dy * h) ^ 2) <= MERGE_YARDS * 2) or (not w and math.sqrt(dx * dx + dy * dy) <= MERGE_FALLBACK * 2) then
					covered = true; break
				end
			end
			if not covered then out[#out + 1] = p end
		end
	end
	return out
end

-- is a recorded point somewhere the bundled database has no spawn of this mob? (for contributions)
-- the database spot a sighting belongs to (the nearest one within merging distance), or nil
function ns:KnownSpotNear(npcID, mapID, p)
	local b = self.bundled and self.bundled[npcID]
	if not (b and b[7][mapID]) then return nil end
	local w, h = mapYards(mapID)
	local best, bestD
	for _, q in ipairs(bundledPoints(b, npcID, mapID)) do
		local dx, dy = p.x - q.x, p.y - q.y
		local d, limit
		if w then d, limit = math.sqrt((dx * w) ^ 2 + (dy * h) ^ 2), MERGE_YARDS * 2
		else d, limit = math.sqrt(dx * dx + dy * dy), MERGE_FALLBACK * 2 end
		if d <= limit and (not bestD or d < bestD) then best, bestD = q, d end
	end
	return best
end

function ns:IsNewSpot(npcID, mapID, p)
	return self:KnownSpotNear(npcID, mapID, p) == nil
end

-- "npcID:mapID:x:y" (x, y 0-1000) for a database spot: the key players' confirmations of it are kept under
function ns.SpotKey(npcID, mapID, q)
	return npcID .. ":" .. mapID .. ":" .. math.floor(q.x * 1000 + 0.5) .. ":" .. math.floor(q.y * 1000 + 0.5)
end

-- you saw a mob at a spot the database already has: remember when (and how often), so the spot counts
-- as confirmed on WoW: Forever. Returns the key the first time today (worth telling the network), else nil.
function ns:ConfirmSpot(npcID, mapID, p)
	local q = self:KnownSpotNear(npcID, mapID, p)
	if not q then return nil end
	self.db.confirm = self.db.confirm or {}
	local key = ns.SpotKey(npcID, mapID, q)
	local e = self.db.confirm[key]
	local now = time()
	if e and now - (e.t or 0) < 86400 then e.n = (e.n or 1) + (now - (e.t or 0) > 300 and 1 or 0); e.t = now; return nil end
	if e then e.n, e.t = (e.n or 1) + 1, now else self.db.confirm[key] = { t = now, n = 1 } end
	return key
end

local function sortIDs(self, out)
	table.sort(out, function(a, b)
		local ta, tb = self.db.tracked[a] and 1 or 0, self.db.tracked[b] and 1 or 0
		if ta ~= tb then return ta > tb end
		local na = (self.db.mobs[a] and self.db.mobs[a].name) or self:NpcName(a) or ""
		local nb = (self.db.mobs[b] and self.db.mobs[b].name) or self:NpcName(b) or ""
		if na ~= nb then return na < nb end
		return a < b
	end)
	return out
end

-- Empty query: tracked + recorded mobs. Otherwise searches both sources.
function ns:FindMobs(query)
	local out, seen = {}, {}
	query = query and query:lower() or ""
	local function consider(id, name)
		if seen[id] then return end
		local n = (name or ""):lower()
		if n:find(query, 1, true) or tostring(id) == query then
			seen[id] = true
			out[#out + 1] = id
		end
	end
	for id in pairs(self.db.tracked) do
		local info = self:MobInfo(id)
		consider(id, info and info.name)
	end
	for id, mob in pairs(self.db.mobs) do consider(id, mob.name) end
	if query ~= "" and self.db.settings.bundled and self:EnsureData() then
		local loc = self.npcNames
		for id, b in pairs(self.bundled) do
			consider(id, b[1])
			if loc and loc[id] then consider(id, loc[id]) end
		end
	end
	return sortIDs(self, out)
end

-- exact name match first (recorded, then database), then partial
function ns:ResolveMob(query)
	if not query or query == "" then return nil end
	local q = query:lower()
	local id = tonumber(query)
	if id and self:MobInfo(id) then return id end
	local partial
	for npcID, mob in pairs(self.db.mobs) do
		local n = (mob.name or ""):lower()
		if n == q then return npcID end
		if not partial and n:find(q, 1, true) then partial = npcID end
	end
	if self.db.settings.bundled and self:EnsureData() then
		local exact
		local loc = self.npcNames
		for npcID, b in pairs(self.bundled) do
			-- match the English name and, on other clients, the translated one
			local n1 = b[1]:lower()
			local n2 = loc and loc[npcID] and loc[npcID]:lower()
			if (n1 == q or n2 == q) and (not exact or npcID < exact) then exact = npcID end
			if not partial and (n1:find(q, 1, true) or (n2 and n2:find(q, 1, true))) then partial = npcID end
		end
		if exact then return exact end
	end
	return partial
end

local function nextIcon(db)
	local used = {}
	for _, icon in pairs(db.tracked) do used[icon] = true end
	for i = 1, 8 do if not used[i] then return i end end
	local count = 0
	for _ in pairs(db.tracked) do count = count + 1 end
	return (count % 8) + 1
end

function ns:Track(npcID, name)
	if not npcID then return end
	if not self:MobInfo(npcID) then
		self.db.mobs[npcID] = { name = name, maps = {} }
	end
	if not self.db.tracked[npcID] then
		self.db.tracked[npcID] = nextIcon(self.db)
		self.spawnRevision=(self.spawnRevision or 0)+1
		if self.FireAPI then self:FireAPI("TRACKED_CHANGED", npcID, true) end
	end
	local info = self:MobInfo(npcID)
	local _, _, maps = self:MobStats(npcID)
	self:Print(L["Tracking "] .. info.name .. (maps == 0 and L[" (no spawn points known yet)"] or ""))
	self:Notify()
end

function ns:Untrack(npcID)
	if not npcID or not self.db.tracked[npcID] then return end
	self.db.tracked[npcID] = nil
	self.spawnRevision=(self.spawnRevision or 0)+1
	if self.FireAPI then self:FireAPI("TRACKED_CHANGED", npcID, false) end
	local info = self:MobInfo(npcID)
	self:Print(L["Stopped tracking "] .. (info and info.name or npcID))
	self:Notify()
end

function ns:ToggleTrack(npcID)
	if self.db.tracked[npcID] then self:Untrack(npcID) else self:Track(npcID) end
end

function ns:TrackTarget()
	local guid = ns.ReadUnitGUID("target")
	local npcID = self.NpcIDFromGUID(guid)
	if not npcID then
		self:Print(L["Target an NPC first."])
		return
	end
	self:RecordUnit("target")
	self:Track(npcID, unitText(UnitName,"target"))
end

-- points, sightings (your own), maps, recordedPoints, databasePoints
function ns:MobStats(npcID)
	local points, sightings, maps, mine, fromDB = 0, 0, 0, 0, 0
	for mapID in pairs(self:MapsFor(npcID)) do
		maps = maps + 1
		for _, p in ipairs(self:PointsFor(npcID, mapID)) do
			points = points + 1
			if p.db then fromDB = fromDB + 1 else
				mine = mine + 1
				sightings = sightings + (p.n or 0)
			end
		end
	end
	return points, sightings, maps, mine, fromDB
end

-- Nearest spawn on the player's current map, else the best point anywhere
function ns:NearestSpawn(npcID)
	local maps = self:MapsFor(npcID)
	local mapID, px, py = self.PlayerMapPos()
	if mapID and maps[mapID] then
		local w, h = mapYards(mapID)
		w, h = w or 1, h or 1
		local best, bestD
		for _, p in ipairs(self:PointsFor(npcID, mapID)) do
			local d = ((p.x - px) * w) ^ 2 + ((p.y - py) * h) ^ 2
			if not bestD or d < bestD then best, bestD = p, d end
		end
		if best then return mapID, best.x, best.y, math.sqrt(bestD) end
	end
	local bm, bp
	for m in pairs(maps) do
		for _, p in ipairs(self:PointsFor(npcID, m)) do
			if not bp or (p.n or 0) > (bp.n or 0) then bm, bp = m, p end
		end
	end
	if bp then return bm, bp.x, bp.y end
end

function ns:SetWaypoint(npcID)
	local info = self:MobInfo(npcID)
	local mapID, x, y = self:NearestSpawn(npcID)
	if not mapID then
		self:Print(L["No spawn points known for that mob yet."])
		return
	end
	self:WaypointAt(mapID, x, y, info and info.name or tostring(npcID))
end

-- for the key binding: the target's nearest spawn if it has any, else the closest spawn of any tracked mob
-- in your zone, else the nearest spawn of the first tracked mob
function ns:WaypointNearestTracked()
	local target = self.NpcIDFromGUID and self.NpcIDFromGUID(ns.ReadUnitGUID("target"))
	if target and self:NearestSpawn(target) then return self:SetWaypoint(target) end
	local bestID, bestD, firstID
	for id in pairs(self.db.tracked) do
		firstID = firstID or id
		local _, _, _, d = self:NearestSpawn(id)
		if d and (not bestD or d < bestD) then bestID, bestD = id, d end
	end
	local id = bestID or firstID
	if not id then return self:Print(L["Not tracking anything. Use /fgs track <name>."]) end
	self:SetWaypoint(id)
end

-- Route pins must be removable and distinguishable from user pins.
-- Manual requests can still use a provider with only a placement API.
function ns.WaypointProvider(route)
 if type(TomTom)=="table" and type(TomTom.AddWaypoint)=="function"
   and (not route or type(TomTom.RemoveWaypoint)=="function") then return "TomTom",TomTom end
 if type(C_Map)=="table" and type(C_Map.SetUserWaypoint)=="function"
   and type(C_Map.CanSetUserWaypointOnMap)=="function"
   and type(UiMapPoint)=="table" and type(UiMapPoint.CreateFromCoordinates)=="function"
   and (not route or (type(C_Map.GetUserWaypoint)=="function" and type(C_Map.ClearUserWaypoint)=="function")) then
  return "built-in"
 end
end

local function placePin(map,x,y,title,route)
 local name,provider=ns.WaypointProvider(route)
 if provider then
  local uid=provider:AddWaypoint(map,x,y,{title=title})
  if not uid then return false end
  return uid
 end
 if not name or not C_Map.CanSetUserWaypointOnMap(map) then return false end
 local point=UiMapPoint.CreateFromCoordinates(map,x,y)
 if not point or C_Map.SetUserWaypoint(point)==false then return false end
 -- A blocked arrow does not undo an already placed pin. Retain ownership.
 if C_SuperTrack and type(C_SuperTrack.SetSuperTrackedUserWaypoint)=="function" then
  pcall(C_SuperTrack.SetSuperTrackedUserWaypoint,true)
 end
 return true
end
function ns:WaypointAt(mapID,x,y,title,quiet,route)
 if not self.ValidID(mapID) or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) then return false end
 local ok,uid=pcall(placePin,mapID,x,y,title,route)
 if not quiet then
  self:Print(string.format("%s: %s %.1f, %.1f",title or "?",self.GetMapName(mapID),x*100,y*100))
 end
 if not ok then
  self:LogError("waypoint",uid)
  return false
 end
 return uid
end

---------------------------------------------------------------------------
-- Loot (which mobs drop an item; from the bundled database, no drop rates)
---------------------------------------------------------------------------
-- the bundled name, else the game's (items only the game names come without one: their names are
-- Blizzard's); nil until the game has loaded the item, which is then asked for
-- Keep the same vendor price on the plan, the gold panel and Review.
local function vendorQuote(get,id)
 if type(get)~="function" then return end
 local ok,_,_,_,_,_,_,_,_,_,_,price=pcall(get,id)
 if ok and type(clean(price))=="number" and price>0 and price<1e12 then return price end
end
function ns.VendorQuote(id)
 if not ns.ValidID(id) then return end
 local get=type(C_Item)=="table" and C_Item.GetItemInfo
 local price=vendorQuote(get,id)
 if price then return price end
 if get~=_G.GetItemInfo then return vendorQuote(_G.GetItemInfo,id) end
end
function ns:ItemName(itemID)
	local it = self.items and self.items[itemID]
	local name = (self.itemNames and self.itemNames[itemID]) or (it and it[1]) or nil
	if name then return name end
	-- the game's own (translated) name first; the community pack's name only while the game hasn't loaded it
	if C_Item and C_Item.GetItemNameByID then
		local ok, n = pcall(C_Item.GetItemNameByID, itemID)
		if ok and type(clean(n)) == "string" and n ~= "" then return n end
		if C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, itemID) end
	end
	if type(_G.GetItemInfo)=="function" then
		local ok,n=pcall(_G.GetItemInfo,itemID)
		if ok and type(clean(n))=="string" and n~="" then return n end
	end
	return self.foreverItemNames and self.foreverItemNames[itemID] or nil
end

function ns:FindItems(query, limit)
	local out = {}
	if not query or query == "" or not self:EnsureData() or not self.items then return out end
	local q = query:lower()
	local loc = self.itemNames
	for id, it in pairs(self.items) do
		local n = (it[1] or self:ItemName(id) or ""):lower()
		local ln = loc and loc[id] and loc[id]:lower()
		local score = (n == q or ln == q) and 0
			or ((n:sub(1, #q) == q or (ln and ln:sub(1, #q) == q)) and 1)
			or ((n:find(q, 1, true) or (ln and ln:find(q, 1, true))) and 2)
		if score and n ~= "" then out[#out + 1] = { id = id, score = score, name = self:ItemName(id) or n } end
	end
	table.sort(out, function(a, b)
		if a.score ~= b.score then return a.score < b.score end
		return a.name < b.name
	end)
	local ids = {}
	for i = 1, math.min(#out, limit or 300) do ids[i] = out[i].id end
	return ids
end

-- mobs that drop an item (only ones with known spawns)
function ns:DroppersOf(itemID)
	local it = self.items and self.items[itemID]
	return it and it[2] or {}
end

-- how often a mob drops an item, from what players looted (the WoW Forever data pack):
-- chance (0-1), drops, kills; nil when nobody counted it
function ns:DropRate(itemID, npcID)
	if not self:EnsureData() or not (self.foreverLoot or self.dropRates) then return nil end
	if not self.foreverLoot and not self.rateIndex then
		local idx = {}
		for item, list in pairs(self.dropRates) do
			local t = {}
			for i = 1, #list - 2, 3 do t[list[i]] = { list[i + 1], list[i + 2] } end
			idx[item] = t
		end
		self.rateIndex = idx
	end
	local rates = self.foreverLoot or self.rateIndex
	local r = rates[itemID] and rates[itemID][npcID]
	local drops, kills = r and r[1] or 0, r and r[2] or 0
	-- plus what you looted yourself, and what other Spotter players counted (each player once)
	local own = self.db and self.db.drops and self.db.drops[npcID]
	if own and (own.k or 0) > 0 then drops, kills = drops + ((own.i or {})[itemID] or 0), kills + own.k end
	local theirs = self.db and self.db.net and self.db.net.drops and self.db.net.drops[npcID]
	if theirs then
		for _, e in pairs(theirs) do
			if (e.k or 0) > 0 then drops, kills = drops + ((e.i or {})[itemID] or 0), kills + e.k end
		end
	end
	if kills <= 0 or (drops <= 0 and not r) then return nil end
	return drops / kills, drops, kills
end

-- what skinning a mob gives, from what players skinned (the WoW Forever data pack), most likely
-- first: { { itemID, chance, skinned }, ... }
function ns:SkinsOf(npcID)
	if not self:EnsureData() or not (self.foreverSkinning or self.skinRates) then return {} end
	if not self.skinIndex then
		local idx = {}
		local function add(id, item, drops, total)
			if total <= 0 then return end
			local rows = idx[id] or {}
			idx[id] = rows
			rows[#rows + 1] = { item, drops / total, total }
		end
		if self.foreverSkinning then
			for item, list in pairs(self.foreverSkinning) do
				for id, sample in pairs(list) do add(id, item, sample[1], sample[2]) end
			end
		else
			for item, list in pairs(self.skinRates) do
				for i = 1, #list - 2, 3 do add(list[i], item, list[i+1], list[i+2]) end
			end
		end
		for _, t in pairs(idx) do
			table.sort(t, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
		end
		self.skinIndex = idx
	end
	return self.skinIndex[npcID] or {}
end

-- "31%" (or "~31%" when few kills were counted)
function ns.ChanceText(chance, kills)
	if not chance then return nil end
	local pct = chance * 100
	local txt = pct >= 10 and string.format("%d%%", math.floor(pct + 0.5)) or string.format("%.1f%%", pct)
	return (kills < 20 and "~" or "") .. txt
end

-- items a mob drops (reverse index, built on first use), most likely first
function ns:DropsOf(npcID)
	if not self:EnsureData() or not self.items then return {} end
	if not self.dropIndex then
		local idx = {}
		for itemID, it in pairs(self.items) do
			for _, n in ipairs(it[2]) do
				local t = idx[n]
				if not t then t = {}; idx[n] = t end
				t[#t + 1] = itemID
			end
		end
		-- most likely first (by players' counts), then the rest
		for n, list in pairs(idx) do
			table.sort(list, function(a, b)
				local ra, rb = self:DropRate(a, n) or -1, self:DropRate(b, n) or -1
				if ra ~= rb then return ra > rb end
				return a < b
			end)
		end
		self.dropIndex = idx
	end
	return self.dropIndex[npcID] or {}
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
-- Before the rename this addon was "SpawnScout". If the old addon is still installed
-- for your first login, its data (SpawnScoutDB) is copied over at login.
local function deepCopy(v)
	if type(v) ~= "table" then return v end
	local t = {}
	for k, x in pairs(v) do t[k] = deepCopy(x) end
	return t
end

local function migrateFromSpawnScout()
	local old = _G.SpawnScoutDB
	local db = ns.db
	local isAddOnLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or _G.IsAddOnLoaded
	local probed,active=pcall(isAddOnLoaded,"SpawnScout")
	local oldRunning=probed and active
	if type(old) == "table" and not db.migratedFrom then
		for _, k in ipairs({ "mobs", "tracked", "kills", "respawn", "rareLog", "watchlist", "rareAlerted" }) do
			if type(old[k]) == "table" and next(old[k]) then
				if not next(db[k]) then
					db[k] = deepCopy(old[k])
				else
					for key, v in pairs(old[k]) do if db[k][key] == nil then db[k][key] = deepCopy(v) end end
				end
			end
		end
		if type(old.settings) == "table" then
			for k, v in pairs(old.settings) do db.settings[k] = deepCopy(v) end
		end
		db.migratedFrom = "SpawnScout"
		ns.justMigrated = true
		ns:Notify()
		ns:Print(L["Copied your SpawnScout data over. You can now delete the old SpawnScout and SpawnScout_Data folders."])
	elseif oldRunning then
		ns:Print(L["The old SpawnScout addon is still installed. Delete its folders (or disable it) so you don't get double pins and alerts."])
	end
end

f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(_, event, arg1)
	if event == "ADDON_LOADED" then
		if arg1 ~= ADDON then return end
		if type(FantasyGlassSpotterDB)~="table" then FantasyGlassSpotterDB={} end
		local saved=FantasyGlassSpotterDB.settings
		if saved~=nil and type(saved)~="table" then
			FantasyGlassSpotterDB.settings={}
			ns.NormalizeSettings(FantasyGlassSpotterDB.settings,true)
		end
		applyDefaults(FantasyGlassSpotterDB, defaults)
		ns.db = FantasyGlassSpotterDB
  ns.NormalizeSettings(ns.db.settings)
  ns:ValidateSavedData()
		f:UnregisterEvent("ADDON_LOADED")
		ns.OptionalEvent(f,"PLAYER_TARGET_CHANGED")
		ns.OptionalEvent(f,"UPDATE_MOUSEOVER_UNIT")
		ns.OptionalEvent(f,"NAME_PLATE_UNIT_ADDED")
		if ns.OnReady then ns:OnReady() end
	elseif event == "PLAYER_LOGIN" then
		migrateFromSpawnScout()
  applyDefaults(ns.db,defaults)
  ns.NormalizeSettings(ns.db.settings)
  ns:ValidateSavedData()
		-- 2.0.0's presets switched every herb and ore on, which slows the game: start from none
		if ns.db and not ns.db.nodesCleared201 then
			wipe(ns.db.settings.nodes)
			ns.db.nodesCleared201 = true
		end
	elseif event=="PLAYER_REGEN_ENABLED" then
		f:UnregisterEvent("PLAYER_REGEN_ENABLED")
		if ns.dataRetry=="combat" then ns:RetryDataLoad() end
	elseif event == "PLAYER_TARGET_CHANGED" then
		ns:RecordUnit("target")
	elseif event == "UPDATE_MOUSEOVER_UNIT" then
		ns:RecordUnit("mouseover")
	elseif event == "NAME_PLATE_UNIT_ADDED" then
		ns:RecordUnit(arg1)
	end
end)
