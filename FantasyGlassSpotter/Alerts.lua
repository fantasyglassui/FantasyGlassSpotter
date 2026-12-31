-- Fantasy Glass Spotter: alerts
-- An alert is a small glass card you can act on: who, how far and which way (kept up to date), a
-- Waypoint button, and it clears itself when the rare's marker goes or the mob dies. Each kind has
-- its own sound (rare, your group's rare, tracked mob nearby, respawn due), the taskbar icon
-- flashes when the game is in the background, and alerts you can't use are skipped: rares another
-- player tagged, dead mobs, rares far below your level. In combat alerts wait until it ends; in
-- instances they only go to chat.
-- With Fantasy Glass UI and its notices switched on (/fgs toggle toasts), alerts are its notices.

local ADDON, ns = ...
local L = ns.L

local function clock() return GetTime and GetTime() or time() end

local MAX_CARDS = 3
local CARD_W, CARD_H = 298, 52
local LIFETIME = { rare = 90, group = 90, tracked = 20, soon = 40, bags = 20 }
local GREY_LEVELS = 10          -- rares this far below your level aren't worth an alert (unless watched)
local SOON_AHEAD = 60           -- "should be up soon": this many seconds before the respawn is due
local COMBAT_STALE = 60         -- an alert that waited out a fight longer than this is dropped

-- sounds you can pick for each kind (sound kit ids; names from the game when it has them)
ns.ALERT_SOUNDS = {
	{ key = "warning", label = L["Raid warning"], kit = function() return SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959 end },
	{ key = "ready", label = L["Ready check"], kit = function() return SOUNDKIT and SOUNDKIT.READY_CHECK or 8960 end },
	{ key = "ping", label = L["Map ping"], kit = function() return SOUNDKIT and SOUNDKIT.MAP_PING or 3175 end },
	{ key = "bell", label = L["Bell"], kit = function() return SOUNDKIT and SOUNDKIT.ALARM_CLOCK_WARNING_3 or 12889 end },
	{ key = "none", label = L["Silent"] },
}
ns.ALERT_KIND_LABEL = { rare = L["Rare"], group = L["Group rare"], tracked = L["Tracked mob"], soon = L["Respawn due"], bags = L["Gold per hour"] }

local function soundFor(kind)
	local key = ns.db.settings.alertSounds and ns.db.settings.alertSounds[kind]
 if kind=="tracked" then
  local pick=ns.db.settings.sightSound
  key=pick=="Ping" and "ping" or pick=="Bell" and "bell" or pick=="Silent" and "none" or key
 end
	for _, s in ipairs(ns.ALERT_SOUNDS) do if s.key == key then return s end end
	return ns.ALERT_SOUNDS[1]
end

function ns:PlayAlertSound(kind)
	if not self.db.settings.sound then return end
	local s = soundFor(kind)
	if not s.kit then return end
	local id = s.kit()
	local play = (C_Sound and C_Sound.PlaySound) or PlaySound
	if id and play then pcall(play, id, "Master") end
end

---------------------------------------------------------------------------
-- Where it is from you
---------------------------------------------------------------------------
local DIRS = { L["N"], L["NE"], L["E"], L["SE"], L["S"], L["SW"], L["W"], L["NW"] }
-- "140 yd NE", or the zone's name when it isn't yours
function ns:WhereFromYou(mapID, x, y)
	if not (mapID and x and y) then return nil end
	local pm, px, py = self.PlayerMapPos()
	if pm ~= mapID or not px then return self.GetMapName(mapID) end
	local w, h = self.MapYards(mapID)
	if not w then return nil end
	local east, north = (x - px) * w, -(y - py) * h
	local dist = math.sqrt(east * east + north * north)
	if dist < 15 then return L["right here"] end
	local atan2 = math.atan2 or math.atan
	local ang = math.deg(atan2(east, north)) % 360
	local dir = DIRS[math.floor((ang + 22.5) / 45) % 8 + 1]
	return string.format(L["%d yd %s"], math.floor(dist / 5 + 0.5) * 5, dir)
end

---------------------------------------------------------------------------
-- Is it worth an alert?
---------------------------------------------------------------------------
-- a unit showing this mob right now (nameplate or target), if any
-- Share a lazy scan only within this half-second refresh. Never cache across clicks.
local units,scanned={},nil
local function unitFor(guid)
	if not guid or not UnitGUID then return nil end
 if scanned then
  if units[guid] then return units[guid] end
  while scanned<=40 do
   local u=scanned==0 and "target" or "nameplate"..scanned
   scanned=scanned+1
   local id=ns.ReadUnitGUID(u)
   if id then
    units[id]=units[id] or u
    if id==guid then return u end
   end
  end
  return
 end
	if ns.ReadUnitGUID("target") == guid then return "target" end
	for i = 1, 40 do
		local u = "nameplate" .. i
		if ns.ReadUnitGUID(u) == guid then return u end
	end
	return nil
end
ns.AlertUnitFor = unitFor

-- why an alert should be skipped (nil: show it)
function ns:AlertSkipReason(npcID, kind, guid)
	local unit = unitFor(guid)
	if unit then
		if UnitIsDead and UnitIsDead(unit) then return "dead" end
		if (kind == "rare" or kind == "group") and UnitIsTapDenied and UnitIsTapDenied(unit) then return "tagged" end
	end
	if kind == "rare" or kind == "group" then
		local info = self:MobInfo(npcID)
		local level = UnitLevel and UnitLevel("player") or 0
		if info and info.maxLevel and info.maxLevel > 0 and info.maxLevel < level - GREY_LEVELS
			and not self.db.watchlist[npcID] and not self.db.tracked[npcID] then
			return "low"
		end
	end
	return nil
end

---------------------------------------------------------------------------
-- The cards
---------------------------------------------------------------------------
local holder
local cards = {}          -- shown cards, newest first
local pool = {}

local function savePos()
	local point, _, relPoint, x, y = holder:GetPoint(1)
	ns.db.settings.alertPos = { point, relPoint, x, y }
end

local function placeHolder()
 holder.scope=ns.db.settings
 holder:ClearAllPoints()
	local pos = ns.db.settings.alertPos
	if type(pos) == "table" and pos[1] then
		holder:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
	else
		holder:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -42, -170)
	end
	end
local strip,dress
local function buildHolder()
 holder=CreateFrame("Frame","FantasyGlassSpotterAlerts",UIParent)
 holder:SetSize(CARD_W,CARD_H)
 ns.OptionalEvent(holder,"DISPLAY_SIZE_CHANGED");ns.OptionalEvent(holder,"UI_SCALE_CHANGED")
 holder:SetScript("OnEvent",function()if dress then dress() end end)
 placeHolder()
 holder:SetFrameStrata("HIGH")
	holder:SetMovable(true)
	holder:SetClampedToScreen(true)
end

local function layout()
 local extra=strip and strip:IsShown() and 54 or 0
 holder:SetHeight(math.max(CARD_H,extra+#cards*(CARD_H+6)-6))
	for i, c in ipairs(cards) do
		c:ClearAllPoints()
		c:SetPoint("TOP", holder, "TOP", 0, -extra-(i - 1) * (CARD_H + 6))
	end
end

local function removeCard(c)
	for i, x in ipairs(cards) do
		if x == c then table.remove(cards, i); break end
	end
	c:Hide()
	c.alert = nil;c.pending=nil;c.pinRoute=nil
	pool[#pool + 1] = c
	layout()
end

-- A card represents one sighting. Recheck it before moving a pin or map.
-- Keep only a bounded, login-local list. Never persist GUIDs or sender text.
local recent={}
local function remember(a)
 if not ns.ValidID(a.npcID) or not (a.kind=="tracked" or a.kind=="rare" or a.kind=="group") then return end
 for i,v in ipairs(recent) do
  if v==a or (a.guid and a.guid==v.guid) then table.remove(recent,i);break end
 end
 table.insert(recent,1,a);recent[21]=nil
end
local function locate(a)
 if a.dead then return "Dead" end
 local unit=unitFor(a.guid)
 if unit and UnitIsDead and ns.clean(UnitIsDead(unit)) then a.dead=true;a.goneAt=clock();return "Dead" end
 if a.guid then
  for _,e in pairs(ns.liveRares or {}) do
   if e.guid==a.guid and e.id==a.npcID and ns.ValidID(e.m) and ns.ValidCoordinate(e.x) and ns.ValidCoordinate(e.y) then
    a.mapID,a.x,a.y,a.hadMarker,a.goneAt=e.m,e.x,e.y,true,nil
    return "Live"
   end
  end
 end
 if a.hadMarker then a.goneAt=a.goneAt or clock();return "Lost" end
 return "Last known"
end
local function blocked()return InCombatLockdown and InCombatLockdown()end
dress=function()
 if not holder then return end
 if holder.scope~=ns.db.settings then placeHolder() end
 local s=ns.db.settings
 local scale=math.max(.7,math.min(1.4,s.sightScale or 1))
 local w=UIParent:GetWidth()
 local h=UIParent:GetHeight()
 holder:SetScale(w>0 and h>0 and math.min(scale,w/310,h/(MAX_CARDS*(CARD_H+6)+65)) or scale)
 holder:SetAlpha(math.max(.5,math.min(1,s.sightAlpha or 1)))
end
local function duration(a)
 if a.kind=="tracked" then return math.max(8,math.min(90,ns.db.settings.sightSeconds or 20)) end
 return LIFETIME[a.kind] or 60
end
local function restore(r)
 if r and ns.route==r and not r.paused and not ns.routeEditing and not blocked() then
  r.terrainShown=nil
  ns:RouteWaypoint(true)
 end
end
function ns:EndSight(reason)
 local t=self.sightFollow
 if not t then return end
 if blocked() then t.ending=reason or "Returned";return end
 self.sightFollow=nil
 if strip then strip:Hide();layout() end
 if self.farmPin==t.pin then self:ClearFarmWaypoint() end
 restore(self.route)
 if reason then self:Print(t.a.name.."  /  "..reason) end
end
local function showStrip(t,state)
 if not strip then
  local T=ns.Theme
  strip=CreateFrame("Frame","FantasyGlassSpotterFollowing",holder)
  strip:SetSize(298,49);strip:SetPoint("TOP",holder,"TOP",0,0);strip:Hide()
  T.Glass(strip,"window")
  local function line(y,size,role)
   local s=T.Text(strip,size,role);s:SetPoint("TOPLEFT",9,-y);s:SetWidth(203);s:SetWordWrap(false);s:SetJustifyH("LEFT")
   return T.FitLine(nil,s,10)
  end
  strip.title=line(7,14,"strong");strip.info=line(26,12,"accent")
  local b=T.Button(strip,"Return",72,30,"primary")
  b:SetPoint("RIGHT",-8,0)
  local down
  b:SetScript("OnMouseDown",function()down=ns.sightFollow end)
  b:SetScript("OnClick",function()
   local valid=not down or down==ns.sightFollow;down=nil
   if valid then ns:EndSight("Detour ended") end
  end)
 end
 local a=t.a
 if strip.title:GetText()~=a.name then strip.title:SetText(a.name) end
 strip.info:SetText(state.." / "..(ns:WhereFromYou(a.mapID,a.x,a.y) or ns.GetMapName(a.mapID)).." / "..math.max(0,math.ceil(t.untilTime-clock())).."s")
 if not strip:IsShown() then strip:Show();layout() end
end
local function follow(a)
 local mode=ns.WaypointProvider(true)
 if not mode then
  if ns.WaypointProvider(false) then return false end
  return ns:WaypointAt(a.mapID,a.x,a.y,a.name,true)
 end
 if ns.lapClock or ns.routeEditing then return false end
 local state=locate(a)
 if a.goneAt then return false end
 if ns.sightFollow then ns:EndSight() end
 local r=ns.route
 if not ns:FarmWaypoint(a.mapID,a.x,a.y,a.name,true) then restore(r);return false end
 local t={a=a,route=r,pin=ns.farmPin,untilTime=clock()+120,update=clock()+1}
 ns.sightFollow=t
 showStrip(t,state)
 return true
end
function ns:TickSight()
 local t=self.sightFollow
 if not t or blocked() then return end
 local a=t.a
 local state=locate(a)
 if t.ending or self.route~=t.route or self.lapClock or self.routeEditing or self.farmPin~=t.pin then
  return self:EndSight(t.ending or "Guidance changed")
 end
 if a.dead or a.goneAt and clock()-a.goneAt>=5 or clock()>=t.untilTime then
  return self:EndSight(a.dead and "Target dead" or a.goneAt and "Marker lost" or "Detour expired")
 end
 local p=t.pin
 if not p.provider then
  local ok,point=pcall(C_Map and C_Map.GetUserWaypoint)
  if not ok then return end
  if not point then return self:EndSight("Pin cleared") end
  local readable,id,x,y=pcall(function()
   return self.clean(point.uiMapID),self.PositionXY(point.position)
  end)
  if not readable then return end
  if not self.ValidID(id) or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) then return end
  if id~=p.map or
   math.abs(x-p.x)>=.00001 or math.abs(y-p.y)>=.00001 then
   return self:EndSight("Manual waypoint kept")
  end
 end
 if state=="Live" and clock()>=t.update and (a.mapID~=p.map or math.abs(a.x-p.x)>.0005 or math.abs(a.y-p.y)>.0005) then
  t.update=clock()+1
  self.sightFollow=nil
  local ok=self:FarmWaypoint(a.mapID,a.x,a.y,a.name,true)
  self.sightFollow=t
  if not ok then return self:EndSight("Pin unavailable") end
  t.pin=self.farmPin
 end
 showStrip(t,state)
end

local function canAct(c,a)
 return a and c.alert==a and not a.goneAt and clock()-(a.opened or a.t)<=duration(a) and (not a.opened or clock()-a.t<=180)
  and ns.ValidID(a.mapID) and ns.ValidCoordinate(a.x) and ns.ValidCoordinate(a.y)
  and not (InCombatLockdown and InCombatLockdown())
  and not ns:AlertSkipReason(a.npcID,a.kind,a.guid)
end
local function focus(c,a)
 local f=WorldMapFrame
 if not f then return ns:Print("World map unavailable.") end
 local map=a.mapID
 local function show()
  if not f:IsShown() then
   if OpenWorldMap then OpenWorldMap(map)
   elseif ToggleWorldMap then ToggleWorldMap()
   elseif ShowUIPanel then ShowUIPanel(f) end
  end
  if f:IsShown() and f.SetMapID then f:SetMapID(map) end
 end
 if not pcall(show) or not f:IsShown() then return ns:Print("Open the world map and try again.") end
 ns:MarkMapDirty()
 if ns.OpenMap and ns.OpenMap.Present() then
  ns.After(.05,function()
   if not canAct(c,a) or a.mapID~=map or not f:IsShown() then return end
   local ok,current=pcall(f.GetMapID,f)
   if not f.GetMapID or (ok and current==map) or ns.OpenMap.Stitched() then
    ns.OpenMap.FlyTo(map,{{x=a.x,y=a.y}})
   end
  end)
 end
end
local function attach(c,b,fn)
 local down
 b:SetScript("OnMouseDown",function()down=c.alert end)
 b:SetScript("OnClick",function()
  local a=down or c.alert;down=nil
  if canAct(c,a) then fn(c,a) end
 end)
end
local function place(c,a)
 local busy=ns.route~=nil
 local check=C_Map and (C_Map.HasUserWaypoint or C_Map.GetUserWaypoint)
 if check then
  local ok,v=pcall(check);busy=busy or not ok or v
 end
 if busy and (c.pending~=a or c.pinRoute~=ns.route or clock()>=c.untilTime or c.pinMap~=a.mapID) then
  c.pending=a;c.pinRoute=ns.route;c.pinMap=a.mapID;c.untilTime=clock()+5
  c.way:SetText("Confirm")
  ns:Print("Waypoint active. Click Confirm within 5 seconds to place the sighting pin. Return resumes the circuit. Manual pins are protected.")
  return
 end
 c.pending=nil;c.pinRoute=nil
 if follow(a) then
  ns:Print(string.format("%s   /   %s   %.1f, %.1f",a.name,ns.GetMapName(a.mapID),a.x*100,a.y*100))
  if c.alert==a then removeCard(c) end
 else
  c.way:SetText("Pin")
  ns:Print("Pin unavailable. Check for a manual waypoint, timed lap or route edit. Map is still available.")
 end
end

local function makeCard()
	local T = ns.Theme
	local c = CreateFrame("Button", nil, holder)
	c:SetSize(CARD_W, CARD_H)
	T.Glass(c, "window")
	c.icon = c:CreateTexture(nil, "ARTWORK")
	c.icon:SetSize(20, 20)
	c.icon:SetPoint("LEFT", 7, 0)
	c.kind = T.Text(c, 9, "label")
	c.kind:SetPoint("TOPLEFT", 32, -4)
	c.name = T.Text(c, 14, "strong")
	c.name:SetPoint("TOPLEFT", 32, -15)
	c.name:SetPoint("RIGHT", c, "RIGHT", -124, 0)
	c.name:SetJustifyH("LEFT")
	c.name:SetWordWrap(false)
	c.where = T.Text(c, 11, "num-money")
	c.where:SetPoint("TOPLEFT", c.name, "BOTTOMLEFT", 0, -1)
	c.where:SetPoint("RIGHT", c, "RIGHT", -124, 0)
	c.where:SetJustifyH("LEFT")
	c.where:SetWordWrap(false)
	T.FitLine(nil,c.name,10);T.FitLine(nil,c.where,10)
 c.kind:SetWidth(140);c.kind:SetJustifyH("LEFT");c.kind:SetWordWrap(false)
 c.way=T.Button(c,"Pin",56,26,"primary")
 c.way:SetPoint("RIGHT",-68,0)
 c.map=T.Button(c,"Map",43,26,"ghost")
 c.map:SetPoint("RIGHT",-23,0)
 attach(c,c.way,place);attach(c,c.map,focus)
 if ns.FarmHelp then
  ns:FarmHelp(c.way,"Pin sighting","Place a waypoint at the reported location. Confirm first if another pin or route is active.")
  ns:FarmHelp(c.map,"View sighting","Center stitched OpenMap on this sighting or open the zone. Your waypoint stays unchanged.")
 end
 c.close = CreateFrame("Button", nil, c)
	c.close:SetSize(18, 18)
	c.close:SetPoint("TOPRIGHT", -2, -3)
	local cx = T.Icon(c.close, "x", 12, "faint")
	cx:SetPoint("CENTER")
	c.close:SetScript("OnClick", function() removeCard(c) end)
	c:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	c:RegisterForDrag("LeftButton")
	c:SetScript("OnDragStart", function() if not ns.db.settings.panelLocked then holder:StartMoving() end end)
	c:SetScript("OnDragStop", function() holder:StopMovingOrSizing(); savePos() end)
	c:SetScript("OnClick", function(_, button)
		local a = c.alert
		if not a or not a.npcID or a.npcID == 0 then return end
		if button == "RightButton" then ns:MobMenu(a.npcID, a.mapID, a.mapID and { seenAt = { a.mapID, a.x, a.y } } or nil)
		else ns:ShowMob(a.npcID) end
	end)
	c:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
		GameTooltip:AddLine(self.alert and self.alert.text or "", 1, 1, 1, true)
		GameTooltip:AddLine(L["Click: details  -  Right-click: more  -  Drag: move"], 0.4, 0.8, 1)
		GameTooltip:Show()
	end)
	c:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return c
end

local function refreshCard(c)
	local a = c.alert
	local now = clock()
	local status=locate(a)
 if (a.goneAt and now - a.goneAt > 5) or now - (a.opened or a.t) > duration(a) or a.opened and now-a.t>180 then
		removeCard(c)
		return
	end
	local where = ns:WhereFromYou(a.mapID, a.x, a.y)
	local state = a.mapID and status or nil
	local subtitle=(where or "") .. (state and ("  " .. state) or "")
 if c.where:GetText()~=subtitle then c.where:SetText(subtitle) end
	local valid=ns.ValidID(a.mapID) and ns.ValidCoordinate(a.x) and ns.ValidCoordinate(a.y) and not a.goneAt
 c.way:SetShown(not not valid);c.map:SetShown(not not valid)
 if c.pending~=a or now>=(c.untilTime or 0) then
  c.pending=nil;c.pinRoute=nil
  if c.way:GetText()~="Pin" then c.way:SetText("Pin") end
 end
 local title=a.label or ns.ALERT_KIND_LABEL[a.kind] or ""
 local line=title.."  /  "..math.max(0,math.floor(now-a.t)).."s ago"
 if c.kind:GetText()~=line then c.kind:SetText(line) end
 if c.name:GetText()~=a.name then c.name:SetText(a.name or "") end
end

local function showCard(a)
	if not holder then buildHolder() end
 dress()
	-- the same mob again: refresh its card instead of stacking another
	for _, c in ipairs(cards) do
		if c.alert and c.alert.npcID == a.npcID then
			c.alert = a
			refreshCard(c)
			return c
		end
	end
	local c = table.remove(pool) or makeCard()
	c.alert = a
	local PA = ns.PinArt
	local mark = ns.db.tracked[a.npcID]
	c.icon:SetTexture(mark and (ns.ICON_PATH .. mark) or (a.kind == "soon" and "Interface\\Icons\\INV_Misc_PocketWatch_01")
		or (a.kind == "bags" and "Interface\\Icons\\INV_Misc_Bag_08")
		or (PA and "Interface\\AddOns\\FantasyGlassSpotter\\Media\\Pins\\gem") or (ns.ICON_PATH .. 8))
	c.kind:SetText(a.label or ns.ALERT_KIND_LABEL[a.kind] or "")
	c.name:SetText(a.name or "")
	table.insert(cards, 1, c)
	while #cards > MAX_CARDS do removeCard(cards[#cards]) end
	layout()
	c:Show()
	refreshCard(c)
	return c
end

function ns:SightHistory()
 return recent
end
function ns:SightView(f,ui,w)
 local left=w.box(f,22,123,468,357,"panel")
 local right=w.box(f,505,123,313,357,"panel")
 w.text(left,15,14,435,14,"strong","Sightings this login   /   Select to reopen")
 local empty=w.block(left,18,72,427,100,14,"dim","No sightings yet. Track a creature to see reports here. Up to 20 are kept until logout or reload.")
 local offset,paint=0
 local rows={}
 for i=1,5 do
  local b=w.btn(left,12,41+(i-1)*50,444,47,"",function()
   local a=rows[i].entry
   if not a or a~=recent[offset+i] or blocked() then return end
   locate(a)
   if a.dead or a.goneAt or clock()-a.t>180 or not ns.db.settings.sightCards and a.kind=="tracked" then
    return ns:ShowMob(a.npcID)
   end
   local copy={}
   for k,v in pairs(a) do copy[k]=v end
   copy.opened=clock()
   showCard(copy)
  end,"ghost")
  rows[i]={b=b,title=ns.Theme.FitLine(nil,w.text(b,10,5,422,14,"strong"),10),detail=ns.Theme.FitLine(nil,w.text(b,10,25,422,12,"dim"),10)}
 end
 local prev=w.btn(left,12,307,93,33,"Newer",function()offset=math.max(0,offset-5);paint()end)
 local nextB=w.btn(left,112,307,93,33,"Older",function()if offset+5<#recent then offset=offset+5;paint()end end)
 w.btn(left,332,307,124,33,"Clear history",function()recent={};offset=0;paint()end,"ghost")
 local count=w.text(left,213,315,110,13,"accent","","CENTER")
 w.text(right,15,14,280,14,"strong","Native notifications")
 local settings={}
 local function option(i,k,title,values,display)
  local b=w.btn(right,13,42+(i-1)*41,287,35,"",function()
   local s=ns.db.settings
   local index=0
   for j,v in ipairs(values) do if s[k]==v then index=j end end
   s[k]=values[index%#values+1]
   dress();paint()
  end)
  settings[i]=function()w.txt(b,title.."   /   "..display(ns.db.settings[k]))end
 end
 local function percent(v)return math.floor(v*100+.5).."%" end
 option(1,"sightScale","Size",{.8,.9,1,1.15,1.3},percent)
 option(2,"sightAlpha","Opacity",{.6,.75,.9,1},percent)
 option(3,"sightSeconds","Tracked duration",{10,20,30,45,60},function(v)return v.." seconds" end)
 option(4,"sightSound","Tracked sound",{"Default","Ping","Bell","Silent"},function(v)return v end)
 w.btn(right,13,207,140,34,"Preview",function()
  if blocked() then return end
  if not holder then buildHolder() end
  dress()
  showCard({npcID=0,name="Sample target",text="Drag this card to move alerts.",kind="tracked",t=clock()})
  ns:PlayAlertSound("tracked")
 end)
 w.btn(right,160,207,140,34,"Reset position",function()
  ns.db.settings.alertPos=nil
  if holder then holder:ClearAllPoints();holder:SetPoint("TOPRIGHT",UIParent,"TOPRIGHT",-42,-170) end
 end)
 w.block(right,14,249,282,52,12,"dim","Drag a card to reposition. Reports over 3 minutes old or lost open creature details.")
 w.btn(right,13,306,287,34,"Back to reminders",function()ui:go("Settings","Field")end)
 paint=function()
  for _,fn in ipairs(settings) do fn() end
  empty:SetShown(#recent==0)
  prev:SetEnabled(offset>0);nextB:SetEnabled(offset+5<#recent)
  w.txt(count,#recent.." / 20")
  for i,row in ipairs(rows) do
   local a=recent[offset+i];row.entry=a;row.b:SetShown(a~=nil)
   if a then
    local state=a.dead and "Dead" or a.goneAt and "Lost" or "Last known"
    if clock()-a.t<=180 and a.guid then
     for _,e in pairs(ns.liveRares or {}) do if e.guid==a.guid then state="Live";break end end
    end
    w.txt(row.title,a.name.."   /   "..state)
    local where=a.mapID and ns.GetMapName(a.mapID) or "Unknown zone"
    w.txt(row.detail,ns.RunTime(clock()-a.t).." ago   /   "..where..(ns.ValidCoordinate(a.x) and ns.ValidCoordinate(a.y) and string.format("   %.1f, %.1f",a.x*100,a.y*100) or ""))
   end
  end
 end
 return {open=function()offset=0;paint()end,tick=paint}
end

-- keep distances and "up now" current; clear finished cards
local ticker = CreateFrame("Frame")
local acc = 0
ticker:SetScript("OnUpdate", function(_, elapsed)
	acc = acc + elapsed
	if acc < 0.5 or (#cards == 0 and not ns.sightFollow) then return end
	acc = 0
 scanned=0
 local ok, err = pcall(function()
  if holder and holder.scope~=ns.db.settings then dress() end
  ns:TickSight()
  for i = #cards, 1, -1 do if cards[i] then refreshCard(cards[i]) end end
	end)
	scanned=nil;wipe(units)
 if not ok then ns:LogError("alert cards", err) end
end)

---------------------------------------------------------------------------
-- Alerting
---------------------------------------------------------------------------
local alerted = {}        -- keys already alerted
local canResume
local waiting = {}        -- alerts held back during a fight

local function inInstance()
	if not IsInInstance then return false end
	local inside, kind = IsInInstance()
	return inside and kind ~= "none" and kind ~= nil
end

function ns:ClearSightCards()
 for i=#cards,1,-1 do if cards[i].alert.kind=="tracked" then removeCard(cards[i]) end end
end
local function present(a)
 remember(a)
	local s = ns.db.settings
	local mark = ns.db.tracked[a.npcID]
	local line = string.format("|T%s%d:0|t %s", ns.ICON_PATH, mark or 8, a.text)
	ns:Print(line)
	if inInstance() then return end      -- in dungeons and battlegrounds: chat only
	if (a.kind~="tracked" or s.sightCards~=false) and not (ns.FGUIToast and s.fguiToasts and ns.FGUIToast(L["Fantasy Glass Spotter"], line)) then
		showCard(a)
	end
	ns:PlayAlertSound(a.kind)
	if s.flashTaskbar ~= false and FlashClientIcon then pcall(FlashClientIcon) end
	if ns.FireAPI and a.npcID ~= 0 then ns:FireAPI("ALERT", a.npcID, a.kind, a.mapID, a.x, a.y) end
end

-- key: show once per key (e.g. the mob's GUID); opts: { kind, name, mapID, x, y, guid, label }
function ns:Alert(key, npcID, text, opts)
	opts = opts or {}
	if key then
		if alerted[key] then return end
		alerted[key] = true
	end
	local kind = opts.kind or "tracked"
	local s = self.db.settings
	if (kind == "tracked" or kind == "soon") and not s.alert then return end
	local reason = self:AlertSkipReason(npcID, kind, opts.guid)
	if reason then
		self.lastSkipped = { npcID = npcID, kind = kind, reason = reason }
		return
	end
	local info = self:MobInfo(npcID)
	local a = { npcID = npcID, kind = kind, text = text, guid = opts.guid, label = opts.label,
		name = opts.name or (info and info.name) or self:NpcName(npcID) or (L["NPC "] .. npcID),
		mapID = opts.mapID, x = opts.x, y = opts.y, t = clock() }
	if InCombatLockdown and InCombatLockdown() then
		if canResume then waiting[#waiting + 1] = a end
		return
	end
	present(a)
end

-- a sample alert, to see the card and hear the sound
function ns:TestAlert()
	local mapID, x, y = self.PlayerMapPos()
	local a = { npcID = 0, kind = "rare", name = L["Sample rare"], text = L["This is what an alert looks like."],
		mapID = mapID, x = x and math.min(1, x + 0.02), y = y and math.max(0, y - 0.02), t = clock() }
	present(a)
end

-- shown cards (for tests and other add-ons): { { npcID, kind, name }, ... }
function ns:AlertCards()
	local out = {}
	for _, c in ipairs(cards) do if c.alert then out[#out + 1] = c.alert end end
	return out
end

function ns:ClearAlerts()
	for i = #cards, 1, -1 do removeCard(cards[i]) end
	wipe(waiting)
end

local ev = CreateFrame("Frame")
canResume=ns.OptionalEvent(ev,"PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", function()
	if #waiting == 0 then return end
	local list = waiting
	waiting = {}
	local now = clock()
	for _, a in ipairs(list) do
		-- still worth it after the fight?
		if now - a.t <= math.min(COMBAT_STALE,duration(a)) and not ns:AlertSkipReason(a.npcID, a.kind, a.guid) then
			a.t = now
			present(a)
		end
	end
end)

---------------------------------------------------------------------------
-- "Should be up soon": tracked and watched mobs whose measured respawn is nearly due
---------------------------------------------------------------------------
local soonT = 0
local soon = CreateFrame("Frame")
soon:SetScript("OnUpdate", function(_, elapsed)
	soonT = soonT + elapsed
	if soonT < 5 then return end
	soonT = 0
	if not ns.db or not ns.db.settings.alert or not ns.RespawnEstimate or not ns.LastKill then return end
	local ok, err = pcall(function()
		local now = ns.Now()
		local ids = {}
		for id in pairs(ns.db.tracked) do ids[id] = true end
		for id in pairs(ns.db.watchlist) do ids[id] = true end
		for id in pairs(ids) do
			local k = ns:LastKill(id)
			local est = k and ns:RespawnEstimate(id)
			if est then
				local left = est - (now - k.t)
				if left > 0 and left <= SOON_AHEAD then
					local name = ns:NpcName(id) or (L["NPC "] .. id)
					ns:Alert("soon:" .. id .. ":" .. k.t, id, string.format(L["%s should be up in ~%s"], name, ns.FormatDuration(left)),
						{ kind = "soon", mapID = k.m, x = k.x, y = k.y })
				end
			end
		end
	end)
	if not ok then ns:LogError("respawn due", err) end
end)
