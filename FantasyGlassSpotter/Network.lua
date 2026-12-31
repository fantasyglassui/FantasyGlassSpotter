-- Fantasy Glass Spotter: the Spotter network
-- Every player running Fantasy Glass Spotter joins one hidden add-on channel (on by default; Settings >
-- Sharing). Over it:
--   * rares: sightings and kills, so timers and the rare log fill in; alerts only for rares in your zone
--   * new spawn spots: where you see a mob that the database has no spot for. One player's report puts
--     the spot on everyone's maps (as a shared spot) and into their "Contribute data" codes, so it
--     reaches the next release; the merge tool still wants it from more than one player's code
--   * respawn times players measured, for mobs you haven't timed yourself
--   * confirmations: "I saw this mob at a spot the database has", so spots seen on WoW: Forever count as confirmed
--   * catch-up: a player who logs in asks once; one player who is online answers by whisper with what they've
--     learned (new spots, respawn times, confirmations, drop counts and levels), paced and capped
-- Messages are add-on messages: nothing appears in chat. Each sender is rate-limited and every value is
-- checked. If the game refuses the channel, the network switches itself off and says why in /fgs bug.

local ADDON, ns = ...
local L = ns.L

local function readNode(encoded)
 local name=encoded:gsub("_"," ")
 return ns.ResourceKey and ns.ResourceKey(name) or name
end
local function wire(name) return ns.WireNode and ns.WireNode(name) or name end
local Net = {}
ns.Network = Net
local CHANNEL = "FGSpotterNet"
local SEND_EVERY = 2.0       -- seconds between our network messages
local MAX_QUEUE = 30
local PER_SENDER = 20        -- messages a minute we take from one player
local CONFIRM = 1            -- players who must report a spot before it shows
local MAX_PENDING = 3000     -- spots waiting for a second player
local GRID = 200             -- spots within half a percent of the map are the same spot

Net.channelID = nil
Net.stats = { sent = 0, received = 0, spotsConfirmed = 0, ignored = 0 }

local function db()
	local n = ns.db.net
	if not n then
		n = { spots = {}, respawn = {}, sent = {}, sentCount = 0, pending = 0 }
		ns.db.net = n
	end
	return n
end

function Net.Active() return Net.channelID ~= nil end

---------------------------------------------------------------------------
-- joining the channel (and keeping it out of your chat windows)
---------------------------------------------------------------------------
local function hideChannel()
	if not ChatFrame_RemoveChannel then return end
	for i = 1, (NUM_CHAT_WINDOWS or 10) do
		local cf = _G["ChatFrame" .. i]
		if cf then pcall(ChatFrame_RemoveChannel, cf, CHANNEL) end
	end
end

local epoch=0
local function findChannel()
 if not ns.db.settings.network or db().blocked then return false end
	local id = GetChannelName and GetChannelName(CHANNEL)
	if type(id) == "number" and id > 0 then
  if Net.channelID and Net.channelID~=id then Net.Reset() end
		Net.channelID = id
		hideChannel()
		-- once in, ask for a catch-up (a little later, when the channel has settled; at most every 6 hours)
		if not Net.askScheduled then
			Net.askScheduled = true
			local token=epoch
   ns.After(45, function() if epoch==token and Net.AskCatchUp then Net.AskCatchUp() end end)
		end
		return true
	end
 if Net.channelID then Net.Reset() end
 Net.channelID=nil
 return false
end

function Net.Join()
	local s = ns.db.settings
	if not s.network or db().blocked then return end
	if InCombatLockdown and InCombatLockdown() then Net.joinAfterCombat = true; return end
	if findChannel() then return end
	if JoinTemporaryChannel then
		local ok, err = pcall(JoinTemporaryChannel, CHANNEL)
		if not ok then ns:LogError("network join", err) end
	end
	ns.After(3, findChannel)
end

function Net.Leave()
 if Net.Reset then Net.Reset() end
 if GetChannelName and (GetChannelName(CHANNEL) or 0) > 0 and LeaveChannelByName then pcall(LeaveChannelByName, CHANNEL) end
	Net.channelID = nil
end

-- the "joined channel" notices stay out of chat
local function quietNotice(_, _, _, _, _, _, _, _, _, channelName)
	if type(channelName) == "string" and channelName:find(CHANNEL, 1, true) then return true end
end

---------------------------------------------------------------------------
-- sending (slow and steady: the channel is shared by everyone on the realm)
---------------------------------------------------------------------------
local queue = {}
function Net.Send(msg)
 if not ns.db.settings.network or not Net.channelID or type(msg)~="string" or #msg>255 then return end
	if #queue >= MAX_QUEUE then table.remove(queue, 1) end
	queue[#queue + 1] = msg
end

local sendFrame = CreateFrame("Frame")
local acc = 0
sendFrame:SetScript("OnUpdate", function(_, elapsed)
	acc = acc + elapsed
	if acc < SEND_EVERY or #queue == 0 or not Net.channelID or not ns.db.settings.network then return end
	acc = 0
	local msg = table.remove(queue, 1)
	local send = C_ChatInfo and C_ChatInfo.SendAddonMessage or _G.SendAddonMessage
	if send then
  local ok,result=pcall(send,ns.Share.PREFIX,msg,"CHANNEL",Net.channelID)
  if ok and (result==nil or result==true or result==0) then Net.stats.sent=Net.stats.sent+1 end
	end
end)

local function coord(v) return math.floor(v * 1000 + 0.5) end
local function cell(npcID, mapID, x, y) return npcID .. ":" .. mapID .. ":" .. math.floor(x * GRID) .. ":" .. math.floor(y * GRID) end

-- your own sightings: a spot the database doesn't have goes out once (N|npcID|mapID|x|y|min|max|class|name);
-- one it has is a confirmation (C|npcID|mapID|x|y, the database spot's place), sent once a day and only when the
-- channel is quiet (it's the least urgent thing we send)
table.insert(ns.sightingHooks, function(npcID, guid, name, mapID, x, y, class)
	if not ns.bundled or not ns.IsSpotMap(mapID) then return end -- without the database every spot would look new
	local known = ns:KnownSpotNear(npcID, mapID, { x = x, y = y })
	if known then
		local key = ns:ConfirmSpot(npcID, mapID, { x = x, y = y })
		if key and Net.channelID and #queue < 5 then
			Net.Send(string.format("C|%d|%d|%d|%d", npcID, mapID, coord(known.x), coord(known.y)))
		end
		return
	end
	if not Net.channelID then return end
	local n = db()
	local key = cell(npcID, mapID, x, y)
	if n.sent[key] then return end
	if n.sentCount > 2000 then n.sent, n.sentCount = {}, 0 end
	n.sent[key] = true
	n.sentCount = n.sentCount + 1
	local mob = ns.db.mobs[npcID]
	Net.Send(string.format("N|%d|%d|%d|%d|%d|%d|%s|%s", npcID, mapID, coord(x), coord(y),
		mob and mob.minLevel or 0, mob and mob.maxLevel or 0, (class or ""):gsub("[|]", ""), ns.Share.SafeName(name or "")))
end)

-- a patrol you walked (P|npcID|mapID|x.y,x.y,...), at most 24 points
function Net.SharePatrol(npcID, mapID, flat)
	if not Net.channelID then return end
	local pts, step = {}, math.max(1, math.ceil((#flat / 2) / 24))
	for i = 1, #flat / 2, step do pts[#pts + 1] = coord(flat[2 * i - 1]) .. "." .. coord(flat[2 * i]) end
	local n = #flat / 2
	if (n - 1) % step ~= 0 then pts[#pts + 1] = coord(flat[2 * n - 1]) .. "." .. coord(flat[2 * n]) end
	Net.Send(string.format("P|%d|%d|%s", npcID, mapID, table.concat(pts, ",")))
end

-- a herb, vein or chest you gathered (G|name|mapID|x|y): it fades on other players' maps too
function Net.SharePick(name, mapID, x, y)
	if not Net.channelID then return end
	Net.Send(string.format("G|%s|%d|%d|%d", ns.Share.SafeName(wire(name)), mapID, coord(x), coord(y)))
end

-- a herb or ore spot you found that the database doesn't have (H|name|mapID|x|y): it goes on everyone's maps
function Net.ShareNodeSpot(name, mapID, x, y)
	if not Net.channelID then return end
	Net.Send(string.format("H|%s|%d|%d|%d", ns.Share.SafeName(wire(name)), mapID, coord(x), coord(y)))
end

-- you gathered at a database spot (HC|name|mapID|x|y, the database spot's place): once a day, when it's quiet
function Net.ShareNodeConfirm(name, mapID, x, y)
	if not Net.channelID or #queue >= 5 then return end
	Net.Send(string.format("HC|%s|%d|%d|%d", ns.Share.SafeName(wire(name)), mapID, coord(x), coord(y)))
end

local function receiveNodeConfirm(who, name, mapID, x, y)
	local n = db()
	n.nodeConfirm = n.nodeConfirm or {}
	local key = name .. "|" .. mapID .. "|" .. x .. "|" .. y
	local e, now = n.nodeConfirm[key], time()
	if not e then
		n.nodeConfirmCount = (n.nodeConfirmCount or 0) + 1
		if n.nodeConfirmCount > 20000 then n.nodeConfirm, n.nodeConfirmCount = {}, 1 end
		e = { t = now, n = 0, from = {} }
		n.nodeConfirm[key] = e
	end
	if now - e.t > 86400 then e.from = {} end
	if e.from and e.from[who] then return end
	if e.from then e.from[who] = true; if e.n >= 5 then e.from = nil end end
	e.n, e.t = e.n + 1, now
end

local function receiveNodeRespawn(who, name, secs, count)
	if secs < 60 or secs > 3 * 3600 or count < 3 then return end
	local n = db()
	n.nodeRespawn = n.nodeRespawn or {}
	n.nodeRespawn[name] = n.nodeRespawn[name] or {}
	n.nodeRespawn[name][who] = { secs, math.min(count, 20), time() }
	ns:GatherChanged()
end

local function receivePick(enc, mapID, x, y)
	local name = readNode(enc)
	if not ns.nodes or not ns.nodes[name] or ns.PlayerMapPos() ~= mapID then return end
	local p = ns:NodeNear(name, mapID, x, y, 15)
	if p and not ns:IsPicked(name, mapID, p.x, p.y) then ns:PickSpot(name, mapID, p, true) end
end

-- your measured respawn times (R|npcID|seconds|measurements), at most once an hour per mob
function Net.ShareRespawn(npcID)
	if not Net.channelID then return end
	local secs, count = ns:OwnRespawn(npcID)
	if not secs or count < 2 then return end
	local n = db()
	n.respawnSent = n.respawnSent or {}
	local last = n.respawnSent[npcID]
	if last and time() - last < 3600 then return end
	n.respawnSent[npcID] = time()
	Net.Send(string.format("R|%d|%d|%d", npcID, math.floor(secs + 0.5), count))
end

---------------------------------------------------------------------------
-- receiving
---------------------------------------------------------------------------
local heard = {} -- [sender] = { window start, count }
local function allow(sender)
	local now = GetTime()
	local h = heard[sender]
	if not h or now - h[1] > 60 then h = { now, 0 }; heard[sender] = h end
	h[2] = h[2] + 1
	return h[2] <= PER_SENDER
end

local function inMyZone(mapID)
	local m = ns.PlayerMapPos()
	return m ~= nil and m == mapID
end

-- a spot someone reported joins your maps (more reports of the same spot don't add pins)
local function receiveSpot(sender, npcID, mapID, x, y, minL, maxL, class, name)
	if not ns.db.settings.acceptShared then return end
	local n = db()
	local mob = n.spots[npcID]
	if not mob then mob = {}; n.spots[npcID] = mob end
	local list = mob[mapID]
	if not list then list = {}; mob[mapID] = list end
	local key = math.floor(x * GRID) .. ":" .. math.floor(y * GRID)
	local spot
	for _, p in ipairs(list) do
		if p.k == key or (math.abs(p.x - x) <= 1 / GRID and math.abs(p.y - y) <= 1 / GRID) then spot = p; break end
	end
	if not spot then
		-- the reports we keep (to know a spot when it comes again) are capped; the spots themselves stay on your maps
		n.stored = (n.stored or 0) + 1
		if n.stored > 20000 then n.spots, n.stored = {}, 1; mob = {}; n.spots[npcID] = mob; list = {}; mob[mapID] = list end
		if n.pending >= MAX_PENDING then return end
		spot = { k = key, x = x, y = y, from = {}, count = 0, t = time() }
		list[#list + 1] = spot
		n.pending = n.pending + 1
	end
	if spot.from[sender] or spot.done then return end
	spot.from[sender] = true
	spot.count = spot.count + 1
	if minL and minL > 0 then spot.minL, spot.maxL = minL, maxL end
	if class and class ~= "" then spot.class = class end
	if name and name ~= "" then spot.name = name end
	if spot.count >= CONFIRM then
		spot.done = true
		spot.from = {} -- names aren't needed any more (later reports of this spot are ignored)
		n.pending = math.max(0, n.pending - 1)
		local useName = (not ns:NpcName(npcID)) and spot.name or nil
		ns:AddSighting(npcID, mapID, spot.x, spot.y, { name = useName, fromOthers = true, net = spot.count,
			level = spot.maxL, class = spot.class })
		Net.stats.spotsConfirmed = Net.stats.spotsConfirmed + 1
	end
end

local function receiveRespawn(sender, npcID, secs, count)
	if secs < 15 or secs > 2 * 86400 or count < 2 then return end
	local n = db()
	local r = n.respawn[npcID]
	if not r then r = {}; n.respawn[npcID] = r end
	r[sender] = { secs, math.min(count, 20), time() }
end

-- the median of the respawn times other players measured: seconds, measurements
function Net.Respawn(npcID)
	local r = ns.db.net and ns.db.net.respawn[npcID]
	if not r then return nil end
	local vals, total = {}, 0
	for _, v in pairs(r) do vals[#vals + 1] = v[1]; total = total + v[2] end
	if #vals == 0 then return nil end
	table.sort(vals)
	local mid = math.floor((#vals + 1) / 2)
	return (#vals % 2 == 1) and vals[mid] or (vals[mid] + vals[mid + 1]) / 2, total
end

-- someone saw a mob at a database spot (counts each player once a day)
local function receiveConfirm(who, npcID, mapID, x, y)
	local n = db()
	n.confirm = n.confirm or {}
	local key = npcID .. ":" .. mapID .. ":" .. x .. ":" .. y
	local e = n.confirm[key]
	local now = time()
	if not e then
		n.confirmCount = (n.confirmCount or 0) + 1
		if n.confirmCount > 20000 then n.confirm, n.confirmCount = {}, 1 end
		e = { t = now, n = 0, from = {} }
		n.confirm[key] = e
	end
	if now - e.t > 86400 then e.from = {} end
	if e.from and e.from[who] then return end
	if e.from then e.from[who] = true; if e.n >= 5 then e.from = nil end end
	e.n, e.t = e.n + 1, now
end

-- when a database spot was last confirmed by you or other players: time, confirmations (nil if never)
function Net.Confirmed(npcID, mapID, q)
	local key = ns.SpotKey(npcID, mapID, q)
	local mine = ns.db.confirm and ns.db.confirm[key]
	local theirs = ns.db.net and ns.db.net.confirm and ns.db.net.confirm[key]
	if not mine and not theirs then return nil end
	return math.max(mine and mine.t or 0, theirs and theirs.t or 0), (mine and mine.n or 0) + (theirs and theirs.n or 0)
end

---------------------------------------------------------------------------
-- catch-up: ask once after joining; one player answers by whisper
--   Q|spots|version         (channel) "I'm new here, I know this many spots"
--   QA|name                 (channel) "I'm answering name" (others then stay quiet)
--   S1|npc|map|x.y,...|min|max|class   S2|npc,secs,n;...   S3|npc,map,x,y;...   S4|npc|looted|item.n,...
--   S5|npc,min,max;...      S6|node|map|x.y,...   S7|node,secs,n;...   S8|node,map,x,y;...
--   SE  (whispers to the asker)
---------------------------------------------------------------------------
local SYNC_EVERY = 6 * 3600      -- ask at most this often
local ANSWER_EVERY = 600         -- answer at most one player per 10 minutes
local SYNC_SEND_EVERY = 1.5      -- seconds between whispers
local SYNC_MAX = 120             -- whispers in one answer
local SYNC_FROM_MAX = 150        -- whispers we take from the player answering us

local syncQueue, syncTo, syncAcc = {}, nil, 0
local claimed = {}               -- [asker] = time someone said they'd answer
Net.syncFrom = nil               -- the player answering us, and until when we listen

-- the game answers a send with a result code rather than an error (Enum.SendAddonMessageResult):
-- "ok", "wait" (throttled: try the same message again later) or "no" (offline, other faction, not allowed...)
local THROTTLED = { [3] = true, [8] = true }
local whispered = {}             -- [lower-case name] = when we last whispered them (to spot "No player named")
local function nameKey(name)
	if type(name) ~= "string" then return nil end
	return (name:gsub("%-.*$", "")):lower()
end
local function whisper(msg, to)
	local send = C_ChatInfo and C_ChatInfo.SendAddonMessage or _G.SendAddonMessage
	if not send then return "no" end
	local k = nameKey(to); if k then whispered[k] = GetTime() end
	local ok, r = pcall(send, ns.Share.PREFIX, msg, "WHISPER", to)
	if not ok or r == false then return "no" end
	if r == nil or r == true or r == 0 then return "ok" end
	if THROTTLED[r] then return "wait" end
	return "no"
end

-- the answer goes by whisper; if the game won't whisper them (no add-on whispers, the other faction...), the
-- answer goes on the channel instead, addressed to them (T|name|...) and shorter, so the channel stays usable
local SYNC_CHANNEL_MAX = 40
local syncMode, syncClaimed
-- Invalidate delayed callbacks as well as the live send queues. No
-- observations, estimates or previously completed sync records are erased.
local stoppedAt
function Net.StopReceiving()
 stoppedAt=time()
 Net.syncFrom=nil
 for i=#queue,1,-1 do if queue[i]:sub(1,2)=="Q|" then table.remove(queue,i) end end
end
function Net.Reset()
 epoch=epoch+1
 Net.StopReceiving()
 wipe(queue);wipe(syncQueue);wipe(claimed)
 Net.askScheduled,Net.joinAfterCombat=nil,nil
 syncTo,syncMode,syncClaimed=nil,nil,false
end
function Net.SyncStatus()
 local f=Net.syncFrom
 if f and time()>f.untilT then Net.syncFrom=nil;f=nil end
 return f and f.got,syncTo and #syncQueue
end
local function startChannelMode()
	syncMode = "channel"
	while #syncQueue > SYNC_CHANNEL_MAX - 1 do table.remove(syncQueue, #syncQueue - 1) end -- keep SE last
end

-- The game reports an add-on whisper to someone who has logged off as sent, then prints
-- "No player named '...' is currently playing." once per message. Read that line: stop the
-- answer to that player, and keep the line out of chat when it's about one of our whispers.
local notFound
local function offlineName(msg)
	if type(msg) ~= "string" then return nil end
	if not notFound then
		local fmt = type(ERR_CHAT_PLAYER_NOT_FOUND_S) == "string" and ERR_CHAT_PLAYER_NOT_FOUND_S
			or "No player named '%s' is currently playing."
		notFound = "^" .. fmt:gsub("([%^%$%(%)%.%[%]%*%+%-%?])", "%%%1"):gsub("%%s", "(.+)") .. "$"
	end
	return msg:match(notFound)
end
function Net.PlayerOffline(msg)
	local k = nameKey(offlineName(msg))
	if not k then return false end
	local t = whispered[k]
	if not t or GetTime() - t > 60 then return false end -- not one of ours: leave the line alone
	if syncTo and nameKey(syncTo) == k then
		wipe(syncQueue); syncTo, syncMode = nil, nil
		Net.stats.syncOffline = (Net.stats.syncOffline or 0) + 1
	end
	return true
end
local function quietOffline(_, _, msg)
	if Net.PlayerOffline(msg) then return true end
end
Net.QuietOffline = quietOffline

local syncFrame = CreateFrame("Frame")
syncFrame:SetScript("OnUpdate", function(_, elapsed)
	if not syncTo or not ns.db.settings.network or not Net.channelID then return end
	syncAcc = syncAcc + elapsed
	local every = syncMode == "channel" and SEND_EVERY + 0.5 or SYNC_SEND_EVERY
	if syncAcc < every then return end
	syncAcc = 0
	local msg = syncQueue[1]
	if not msg then syncTo, syncMode = nil, nil; return end
	if syncMode == "channel" then
		if #queue > 3 then return end -- live messages first
		table.remove(syncQueue, 1)
		Net.Send("T|" .. syncTo .. "|" .. msg)
	else
		local r = whisper(msg, syncTo)
		if r == "wait" then return end
		if r == "no" then
			-- the first whisper failed: the answer goes on the channel instead (claimed there, so others stay quiet)
			if not syncClaimed and Net.channelID then
				startChannelMode()
				syncClaimed = true
				claimed[syncTo] = time()
				Net.Send("QA|" .. syncTo)
				return
			end
			wipe(syncQueue); syncTo, syncMode = nil, nil
			return
		end
		table.remove(syncQueue, 1)
		-- claim it only once a whisper got through, so if we can't reach them somebody else can answer
		if not syncClaimed then syncClaimed = true; claimed[syncTo] = time(); Net.Send("QA|" .. syncTo) end
	end
	Net.stats.syncSent = (Net.stats.syncSent or 0) + 1
end)

-- adds parts to messages of at most ~200 characters: head .. part;part;...
local function packer(out, head, sep)
	local cur
	return function(part)
		if part == nil then if cur then out[#out + 1] = cur end; cur = nil; return end
		if cur and #cur + #sep + #part > 200 then out[#out + 1] = cur; cur = nil end -- room for "T|name-realm|" on the channel
		cur = cur and (cur .. sep .. part) or (head .. part)
	end
end

-- what we'd tell a newcomer, newest first, capped
function Net.SyncMessages(limit)
	limit = limit or SYNC_MAX
	local out = {}
	-- spots the database lacks: your own and ones the network confirmed (S1, one message per mob and map)
	local spots = {}
	for id, mob in pairs(ns.db.mobs) do
		for mapID, pts in pairs(mob.maps or {}) do
			if ns.IsSpotMap(mapID) then
				local list, newest = {}, 0
				for _, p in ipairs(pts) do
					if (p.mine or (p.net or 0) >= 1) and ns:IsNewSpot(id, mapID, p) and #list < 20 then
						list[#list + 1] = coord(p.x) .. "." .. coord(p.y)
						newest = math.max(newest, p.t or 0)
					end
				end
				if #list > 0 then
					spots[#spots + 1] = { t = newest, msg = string.format("S1|%d|%d|%s|%d|%d|%s", id, mapID, table.concat(list, ","),
						mob.minLevel or 0, mob.maxLevel or 0, (mob.class or ""):gsub("[|;,]", "")) }
				end
			end
		end
	end
	table.sort(spots, function(a, b) return a.t > b.t end)
	for i = 1, math.min(#spots, math.floor(limit * 0.6)) do out[#out + 1] = spots[i].msg end
	-- respawn times you measured, and the network's medians (S2)
	local add = packer(out, "S2|", ";")
	for id in pairs(ns.db.respawn or {}) do
		local secs, count = ns:OwnRespawn(id)
		if secs and count >= 2 then add(string.format("%d,%d,%d", id, math.floor(secs + 0.5), count)) end
	end
	add(nil)
	-- confirmations of database spots, last 30 days (S3)
	add = packer(out, "S3|", ";")
	local now, conf = time(), {}
	for key, e in pairs(ns.db.confirm or {}) do if now - (e.t or 0) < 30 * 86400 then conf[#conf + 1] = { key, e.t } end end
	table.sort(conf, function(a, b) return a[2] > b[2] end)
	for i = 1, math.min(#conf, 300) do
		local id, m, x, y = conf[i][1]:match("^(%d+):(%d+):(%d+):(%d+)$")
		if id then add(id .. "," .. m .. "," .. x .. "," .. y) end
	end
	add(nil)
	-- drops you counted (S4, one message per mob, its most common items)
	for id, e in pairs(ns.db.drops or {}) do
		if (e.k or 0) >= 3 then
			local items = {}
			for item, c in pairs(e.i or {}) do items[#items + 1] = { item, c } end
			table.sort(items, function(a, b) return a[2] > b[2] end)
			local parts = {}
			for i = 1, math.min(#items, 12) do parts[#parts + 1] = items[i][1] .. "." .. items[i][2] end
			if #parts > 0 then out[#out + 1] = string.format("S4|%d|%d|%s", id, e.k, table.concat(parts, ",")) end
		end
	end
	-- herb and ore spots the database lacks (S6, one message per node type and map)
	local SafeName = ns.Share.SafeName
	for name, maps in pairs(ns.db.nodeSpots or {}) do
		for mapID, list in pairs(maps) do
			local pts = {}
			for _, p in ipairs(list) do
				if (p.mine or p.others) and #pts < 16 then pts[#pts + 1] = coord(p.x) .. "." .. coord(p.y) end
			end
			if #pts > 0 and #out < limit - 10 then out[#out + 1] = string.format("S6|%s|%d|%s", SafeName(wire(name)), mapID, table.concat(pts, ",")) end
		end
	end
	-- how long node types take to come back, as you learned it (S7)
	add = packer(out, "S7|", ";")
	for name, list in pairs(ns.db.nodeRespawn or {}) do
		if #list >= 3 then
			local secs = ns:NodeRespawn(name)
			add(string.format("%s,%d,%d", SafeName(wire(name)), math.floor(secs + 0.5), #list))
		end
	end
	add(nil)
	-- database herb and ore spots you gathered at, last 30 days (S8)
	add = packer(out, "S8|", ";")
	for key, e in pairs(ns.db.nodeConfirm or {}) do
		local name, m, x, y = key:match("^(.+)|(%d+)|(%d+)|(%d+)$")
		if name and now - (e.t or 0) < 30 * 86400 then add(SafeName(wire(name)) .. "," .. m .. "," .. x .. "," .. y) end
	end
	add(nil)
	-- levels you saw for mobs whose database levels differ (S5)
	add = packer(out, "S5|", ";")
	for id, mob in pairs(ns.db.mobs) do
		local b = ns.bundled and ns.bundled[id]
		if b and mob.minLevel and mob.maxLevel and (mob.minLevel < (b[2] or 0) or mob.maxLevel > (b[3] or 0)) then
			add(id .. "," .. mob.minLevel .. "," .. mob.maxLevel)
		end
	end
	add(nil)
	while #out > limit - 1 do table.remove(out) end
	out[#out + 1] = "SE"
	return out
end

-- how much we know (for the newcomer's question and our answer's worth)
local function knownCount()
	local n = 0
	for _, mob in pairs(ns.db.mobs) do for _, pts in pairs(mob.maps or {}) do n = n + #pts end end
	return n
end

function Net.AskCatchUp(force)
 if not ns.db.settings.network or not ns.db.settings.acceptShared or not Net.channelID then return false end
 local n = db()
	if not force and n.syncAsked and time() - n.syncAsked < SYNC_EVERY then return false end
	local token=epoch
 stoppedAt=nil
 Net.syncFrom=nil
 n.syncAsked = time()
	Net.Send(string.format("Q|%d|%s", knownCount(), tostring(ns.version or "")))
	-- nobody answered (nobody online, or they couldn't reach us): ask again in 15 minutes, twice at most
	local asked = n.syncAsked
	ns.After(15 * 60, function()
		local m = db()
  Net.SyncStatus()
		if token~=epoch or stoppedAt or m.syncAsked ~= asked or (m.syncDone and m.syncDone >= asked) or Net.syncFrom then return end
		m.syncRetries = (m.syncRetries or 0) + 1
		if m.syncRetries > 2 then m.syncRetries = 0; return end
		Net.AskCatchUp(true)
	end)
	return true
end

local function answer(asker, theirCount)
 if not ns.db.settings.network or not Net.channelID then return end
 local n = db()
	if syncTo or (n.syncAnswered and time() - n.syncAnswered < ANSWER_EVERY) then return end
	if claimed[asker] and time() - claimed[asker] < 120 then return end
	if knownCount() <= (theirCount or 0) then return end
	local msgs = Net.SyncMessages()
	if #msgs <= 1 then return end
	n.syncAnswered = time()
	syncQueue, syncTo, syncAcc, syncMode, syncClaimed = msgs, asker, SYNC_SEND_EVERY, nil, false
end

-- whispers from the player answering our catch-up (Share.lua passes them on)
function Net.OnSync(text, sender)
	if not ns.db.settings.network or not ns.db.settings.acceptShared or stoppedAt then return end
 if type(text)~="string" or #text>255 or not (text=="SE" or text:match("^S[1-8]|")) then return end
 local who = Ambiguate and Ambiguate(sender, "short") or sender
	local f = Net.syncFrom
 if f and time()>f.untilT then Net.syncFrom=nil;f=nil end
	-- we take one answer: from the first player who whispers after we asked, for ten minutes
	if not f then
		local asked = db().syncAsked
		if not asked or time()-asked<0 or time()-asked>300 or (db().syncDone or 0)>=asked then return end
		f = { who = sender, untilT = time() + 600, got = 0 }
		Net.syncFrom = f
	end
	if f.who ~= sender or time() > f.untilT then return end
	f.got = f.got + 1
	if f.got > SYNC_FROM_MAX then return end
	Net.stats.syncReceived = (Net.stats.syncReceived or 0) + 1
	local kind, a, b, c, d, e, g = strsplit("|", text)
	if kind == "S1" then
		local npcID, mapID = tonumber(a), tonumber(b)
		if not (ns.ValidID(npcID) and ns.ValidID(mapID) and type(c) == "string") or not ns.IsSpotMap(mapID) then return end
		local count = 0
		for px, py in c:gmatch("(%d+)%.(%d+)") do
			px, py = tonumber(px), tonumber(py)
			count = count + 1
			if count > 24 then break end
			if px <= 1000 and py <= 1000 then receiveSpot(who, npcID, mapID, px / 1000, py / 1000, tonumber(d), tonumber(e), g, nil) end
		end
	elseif kind == "S2" and type(a) == "string" then
		for id, secs, cnt in a:gmatch("(%d+),(%d+),(%d+)") do
			id, secs, cnt = tonumber(id), tonumber(secs), tonumber(cnt)
			if id > 0 and id <= 10000000 then receiveRespawn(who, id, secs, cnt) end
		end
	elseif kind == "S3" and type(a) == "string" then
		for id, m, x, y in a:gmatch("(%d+),(%d+),(%d+),(%d+)") do
			if ns.ValidID(tonumber(id)) and ns.ValidID(tonumber(m)) and tonumber(x) <= 1000 and tonumber(y) <= 1000 then receiveConfirm(who, tonumber(id), tonumber(m), tonumber(x), tonumber(y)) end
		end
	elseif kind == "S4" then
		local npcID, looted = tonumber(a), tonumber(b)
		if not (ns.ValidID(npcID) and ns.ValidID(looted) and looted < 100000 and type(c) == "string") then return end
		local n = db()
		n.drops = n.drops or {}
		local items = {}
		for item, cnt in c:gmatch("(%d+)%.(%d+)") do
			item, cnt = tonumber(item), tonumber(cnt)
			if ns.ValidID(item) and cnt <= looted then items[item] = cnt end
		end
		n.drops[npcID] = n.drops[npcID] or {}
		n.drops[npcID][who] = { k = looted, i = items, t = time() }
	elseif kind == "S5" and type(a) == "string" then
		local n = db()
		n.levels = n.levels or {}
		for id, lo, hi in a:gmatch("(%d+),(%d+),(%d+)") do
			id, lo, hi = tonumber(id), tonumber(lo), tonumber(hi)
			if ns.ValidID(id) and lo >= 1 and hi >= lo and hi <= 63 then n.levels[id] = { lo, hi, time() } end
		end
	elseif kind == "S6" then
		local mapID = tonumber(b)
		if type(a) ~= "string" or #a > 60 or not mapID or type(c) ~= "string" or not ns:EnsureData() then return end
		local name = readNode(a)
		if not (ns.nodes and ns.nodes[name]) then return end
		local count = 0
		for px, py in c:gmatch("(%d+)%.(%d+)") do
			count = count + 1
			if count > 24 then break end
			px, py = tonumber(px), tonumber(py)
			if px < 1000 and py < 1000 then ns:AddNodeSpot(name, mapID, px / 1000, py / 1000, { others = true }) end
		end
	elseif kind == "S7" and type(a) == "string" then
		for name, secs, cnt in a:gmatch("([^,;]+),(%d+),(%d+)") do
			name = readNode(name)
			if #name <= 60 and ns:NodeData(name) then receiveNodeRespawn(who, name, tonumber(secs), tonumber(cnt)) end
		end
	elseif kind == "S8" and type(a) == "string" then
		for name, m, x, y in a:gmatch("([^,;]+),(%d+),(%d+),(%d+)") do
			name = readNode(name)
			if #name <= 60 and ns.ValidID(tonumber(m)) and ns:NodeData(name) and tonumber(x) < 1000 and tonumber(y) < 1000 then receiveNodeConfirm(who, name, tonumber(m), tonumber(x), tonumber(y)) end
		end
	elseif kind == "SE" then
		Net.syncFrom = nil
		db().syncDone = time()
		db().syncRetries = 0
	end
end

-- called by Share.lua for every add-on message from the network channel
function Net.OnMessage(text, sender)
 if not ns.db.settings.network or type(text)~="string" or #text>255 then return end
 -- The receive switch covers pickups, kill timers and confirmations too.
 -- Continue to answer requests when the player opted into sending only.
 if not ns.db.settings.acceptShared and not (text:match("^Q|") or text:match("^QA|")) then return end
	if not allow(sender) then Net.stats.ignored = Net.stats.ignored + 1; return end
	Net.stats.received = Net.stats.received + 1
	local kind, a, b, c, d, e, f, g, h = strsplit("|", text)
	if kind == "T" then
		-- a catch-up answer sent on the channel because whispers didn't reach: only for the player it names
		local me = UnitName and UnitName("player")
		local name, realm = (a or ""):match("^([^-]+)-?(.*)$")
		local myRealm = GetNormalizedRealmName and GetNormalizedRealmName() or ""
		local payload = text:match("^T|[^|]+|(.+)$")
		local forMe = me and name == me and (realm == "" or myRealm == "" or realm == myRealm)
		if forMe and payload and (payload:match("^S%d|") or payload == "SE") then Net.OnSync(payload, sender) end
		return
	end
	if kind == "Q" then
		-- the full name (with the realm), so the whispers reach players from other realms too
		local their = tonumber(a) or 0
		-- wait a moment (somebody else may answer first), then answer if nobody has
		local token=epoch
  ns.After(1 + math.random() * 7, function() if token==epoch then answer(sender, their) end end)
		return
	elseif kind == "QA" then
		if type(a) == "string" and a ~= "" then claimed[a] = time() end
		return
	end
	if kind == "G" then
		local mapID, x, y = tonumber(b), tonumber(c), tonumber(d)
		if type(a) == "string" and #a <= 60 and mapID and x and y and x >= 0 and x <= 1000 and y >= 0 and y <= 1000 then
			if ns:EnsureData() then receivePick(a, mapID, x / 1000, y / 1000) end
		end
		return
	end
	if kind == "H" or kind == "HC" then
		local mapID, x, y = tonumber(b), tonumber(c), tonumber(d)
		if type(a) ~= "string" or #a > 60 or not (mapID and x and y) or x <= 0 or x >= 1000 or y <= 0 or y >= 1000 then return end
		if not ns:EnsureData() then return end
		local name = readNode(a)
		if not (ns.nodes and ns.nodes[name]) then return end
		local who = Ambiguate and Ambiguate(sender, "short") or sender
		if kind == "HC" then receiveNodeConfirm(who, name, mapID, x, y)
		elseif ns.db.settings.acceptShared then ns:AddNodeSpot(name, mapID, x / 1000, y / 1000, { others = true }) end
		return
	end
	local npcID = tonumber(a)
	if not ns.ValidID(npcID) or npcID > 10000000 then return end
	local who = Ambiguate and Ambiguate(sender, "short") or sender
	if kind == "P" then
		local mapID = tonumber(b)
		if not mapID or mapID <= 0 or type(c) ~= "string" or not ns.db.settings.acceptShared then return end
		local flat = {}
		for px, py in c:gmatch("(%d+)%.(%d+)") do
			px, py = tonumber(px), tonumber(py)
			if px > 1000 or py > 1000 then return end
			flat[#flat + 1], flat[#flat + 2] = px / 1000, py / 1000
			if #flat > 60 then return end
		end
		if #flat >= 4 then ns:AddPatrol(npcID, mapID, flat, { others = true }) end
		return
	end
	if kind == "R" then
		local secs, count = tonumber(b), tonumber(c)
		if secs and count then receiveRespawn(who, npcID, secs, count) end
		return
	end
	if kind == "C" then
		local mapID, x, y = tonumber(b), tonumber(c), tonumber(d)
		if mapID and x and y and mapID > 0 and x >= 0 and x <= 1000 and y >= 0 and y <= 1000 then receiveConfirm(who, npcID, mapID, x, y) end
		return
	end
	local mapID, x, y = tonumber(b), tonumber(c), tonumber(d)
	if not (mapID and x and y) or mapID <= 0 or x < 0 or x > 1000 or y < 0 or y > 1000 then return end
	x, y = x / 1000, y / 1000
	if kind == "N" then
		receiveSpot(who, npcID, mapID, x, y, tonumber(e), tonumber(f), g, h)
	elseif kind == "A" then
		-- a rare someone saw: logged, timed and alerted only when it's in your zone
		local info = ns:MobInfo(npcID)
		local class = (e ~= "" and e) or nil
		if not (ns:IsRareClass(class) or (info and ns:IsRareClass(info.class))) then return end
		if not inMyZone(mapID) or not ns.db.settings.groupRareAlerts then return end
		ns:RareSeen(npcID, (info and info.name) or (f ~= "" and f) or nil, mapID, x, y, nil, "net:" .. who)
	elseif kind == "K" then
		local t = tonumber(e)
		local info = ns:MobInfo(npcID)
		if t and info and ns:IsRareClass(info.class) and ns.RecordKill then ns:RecordKill(npcID, mapID, x, y, t, nil, true) end
	end
end

---------------------------------------------------------------------------
-- start up, and switch off for good if the game refuses
---------------------------------------------------------------------------
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ns.OptionalEvent(ev,"PLAYER_REGEN_ENABLED")
ns.OptionalEvent(ev,"CHANNEL_UI_UPDATE")
ns.OptionalEvent(ev,"ADDON_ACTION_FORBIDDEN")
ns.OptionalEvent(ev,"ADDON_ACTION_BLOCKED")
ns.OptionalEvent(ev,"CHAT_MSG_SYSTEM")
ev:SetScript("OnEvent", function(_, event, a1, a2)
	if event == "PLAYER_LOGIN" then
		-- Forever's way (ChatFrameUtil), with the older global as a fallback
		local addFilter = (ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter) or ChatFrame_AddMessageEventFilter
		if addFilter then
			for _, e in ipairs({ "CHAT_MSG_CHANNEL_NOTICE", "CHAT_MSG_CHANNEL_NOTICE_USER", "CHAT_MSG_CHANNEL_JOIN", "CHAT_MSG_CHANNEL_LEAVE" }) do
				pcall(addFilter, e, quietNotice)
			end
			pcall(addFilter, "CHAT_MSG_SYSTEM", quietOffline)
		end
		-- a little after login, so the game's own channels (General, Trade...) keep their numbers
		ns.After(10, Net.Join)
	elseif event == "PLAYER_REGEN_ENABLED" then
		if Net.joinAfterCombat then Net.joinAfterCombat = false; Net.Join() end
	elseif event == "CHAT_MSG_SYSTEM" then
		Net.PlayerOffline(a1) -- stops the answer even if no chat window shows system lines
	elseif event == "CHANNEL_UI_UPDATE" then
		if ns.db and ns.db.settings.network then findChannel() end
	elseif (event == "ADDON_ACTION_FORBIDDEN" or event == "ADDON_ACTION_BLOCKED") and a1 == ADDON then
		local fn = tostring(a2 or "")
		if fn:find("Channel", 1, true) or fn:find("AddonMessage", 1, true) then
			db().blocked = fn
			ns.db.settings.network = false
   Net.Reset()
			Net.channelID = nil
			ns:LogError("network", "the game refused " .. fn .. "; the Spotter network is now off")
		end
	end
end)

-- the Settings switch
local wasEnabled,wasReceiving
ns:OnChange(function()
 if not ns.db then return end
 local s=ns.db.settings
 if wasEnabled and not s.network and not Net.channelID then Net.Reset() end
 if wasReceiving and not s.acceptShared then Net.StopReceiving() end
 wasEnabled,wasReceiving=s.network,s.acceptShared
	if ns.db.settings.network and not Net.channelID and not Net.joining and not db().blocked then
		Net.joining = true
		ns.After(1, function() Net.joining = false; Net.Join() end)
	elseif not ns.db.settings.network and Net.channelID then
		Net.Leave()
	end
end)
