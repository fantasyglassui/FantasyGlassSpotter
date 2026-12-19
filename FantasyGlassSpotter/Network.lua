-- Fantasy Glass Spotter: the Spotter network
-- Every player running Fantasy Glass Spotter joins one hidden add-on channel (on by default; Settings >
-- Sharing). Over it:
--   * rares: sightings and kills, so timers and the rare log fill in; alerts only for rares in your zone
--   * new spawn spots: where you see a mob that the database has no spot for. One player's report puts
--     the spot on everyone's maps (as a shared spot) and into their "Contribute data" codes, so it
--     reaches the next release; the merge tool still wants it from more than one player's code
--   * respawn times players measured, for mobs you haven't timed yourself
-- Messages are add-on messages: nothing appears in chat. Each sender is rate-limited and every value is
-- checked. If the game refuses the channel, the network switches itself off and says why in /fgs report.

local ADDON, ns = ...
local L = ns.L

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

local function findChannel()
	local id = GetChannelName and GetChannelName(CHANNEL)
	if type(id) == "number" and id > 0 then
		Net.channelID = id
		hideChannel()
		return true
	end
	Net.channelID = nil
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
	C_Timer.After(3, findChannel)
end

function Net.Leave()
	if GetChannelName and GetChannelName(CHANNEL) > 0 and LeaveChannelByName then pcall(LeaveChannelByName, CHANNEL) end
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
	if not Net.channelID then return end
	if #queue >= MAX_QUEUE then table.remove(queue, 1) end
	queue[#queue + 1] = msg
end

local sendFrame = CreateFrame("Frame")
local acc = 0
sendFrame:SetScript("OnUpdate", function(_, elapsed)
	acc = acc + elapsed
	if acc < SEND_EVERY or #queue == 0 or not Net.channelID then return end
	acc = 0
	local msg = table.remove(queue, 1)
	local send = C_ChatInfo and C_ChatInfo.SendAddonMessage or _G.SendAddonMessage
	if send then
		local ok = pcall(send, ns.Share.PREFIX, msg, "CHANNEL", Net.channelID)
		if ok then Net.stats.sent = Net.stats.sent + 1 end
	end
end)

local function coord(v) return math.floor(v * 1000 + 0.5) end
local function cell(npcID, mapID, x, y) return npcID .. ":" .. mapID .. ":" .. math.floor(x * GRID) .. ":" .. math.floor(y * GRID) end

-- your own sightings: a spot the database doesn't have goes out once (N|npcID|mapID|x|y|min|max|class|name)
table.insert(ns.sightingHooks, function(npcID, guid, name, mapID, x, y, class)
	if not Net.channelID or not ns.bundled then return end -- without the database every spot would look new
	if not ns:IsNewSpot(npcID, mapID, { x = x, y = y }) then return end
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
	Net.Send(string.format("G|%s|%d|%d|%d", ns.Share.SafeName(name), mapID, coord(x), coord(y)))
end

local function receivePick(enc, mapID, x, y)
	local name = enc:gsub("_", " ")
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

-- called by Share.lua for every add-on message from the network channel
function Net.OnMessage(text, sender)
	if not ns.db.settings.network then return end
	if not allow(sender) then Net.stats.ignored = Net.stats.ignored + 1; return end
	Net.stats.received = Net.stats.received + 1
	local kind, a, b, c, d, e, f, g, h = strsplit("|", text)
	if kind == "G" then
		local mapID, x, y = tonumber(b), tonumber(c), tonumber(d)
		if type(a) == "string" and #a <= 60 and mapID and x and y and x >= 0 and x <= 1000 and y >= 0 and y <= 1000 then
			if ns:EnsureData() then receivePick(a, mapID, x / 1000, y / 1000) end
		end
		return
	end
	local npcID = tonumber(a)
	if not npcID or npcID <= 0 or npcID > 10000000 then return end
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
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:RegisterEvent("CHANNEL_UI_UPDATE")
ev:RegisterEvent("ADDON_ACTION_FORBIDDEN")
ev:RegisterEvent("ADDON_ACTION_BLOCKED")
ev:SetScript("OnEvent", function(_, event, a1, a2)
	if event == "PLAYER_LOGIN" then
		-- Forever's way (ChatFrameUtil), with the older global as a fallback
		local addFilter = (ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter) or ChatFrame_AddMessageEventFilter
		if addFilter then
			for _, e in ipairs({ "CHAT_MSG_CHANNEL_NOTICE", "CHAT_MSG_CHANNEL_NOTICE_USER", "CHAT_MSG_CHANNEL_JOIN", "CHAT_MSG_CHANNEL_LEAVE" }) do
				pcall(addFilter, e, quietNotice)
			end
		end
		-- a little after login, so the game's own channels (General, Trade...) keep their numbers
		C_Timer.After(10, Net.Join)
	elseif event == "PLAYER_REGEN_ENABLED" then
		if Net.joinAfterCombat then Net.joinAfterCombat = false; Net.Join() end
	elseif event == "CHANNEL_UI_UPDATE" then
		if ns.db and ns.db.settings.network then findChannel() end
	elseif (event == "ADDON_ACTION_FORBIDDEN" or event == "ADDON_ACTION_BLOCKED") and a1 == ADDON then
		local fn = tostring(a2 or "")
		if fn:find("Channel", 1, true) or fn:find("AddonMessage", 1, true) then
			db().blocked = fn
			ns.db.settings.network = false
			Net.channelID = nil
			ns:LogError("network", "the game refused " .. fn .. "; the Spotter network is now off")
		end
	end
end)

-- the Settings switch
ns:OnChange(function()
	if not ns.db then return end
	if ns.db.settings.network and not Net.channelID and not Net.joining and not db().blocked then
		Net.joining = true
		C_Timer.After(1, function() Net.joining = false; Net.Join() end)
	elseif not ns.db.settings.network and Net.channelID then
		Net.Leave()
	end
end)
