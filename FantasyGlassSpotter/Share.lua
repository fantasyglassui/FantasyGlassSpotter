-- Fantasy Glass Spotter: sharing
--  * Export / import codes: copy a text code, paste it into a friend's Fantasy Glass Spotter.
--  * Live sharing: party/raid (and optionally guild) members running Fantasy Glass Spotter send
--    each other sightings and kills of tracked mobs and rares, with alerts.

local ADDON, ns = ...
local L = ns.L
local Share = {}
ns.Share = Share

local PREFIX = "FGSpotter" -- addon message prefixes are limited to 16 characters
local CODE_PREFIX = "FGS1;"
local OLD_PREFIX = "SPSC1;" -- codes made before the rename still import

---------------------------------------------------------------------------
-- Export / import codes
---------------------------------------------------------------------------
local function safeName(s)
	-- spaces become "_": importing removes whitespace (codes get line breaks when pasted around)
	return (tostring(s or ""):gsub("[=~:;|,%.\r\n_]", " "):gsub("%s", "_"))
end

-- which: "tracked" or "all"
function Share.Export(which)
	local parts = { "FGS1" }
	local mobs = 0
	for npcID, mob in pairs(ns.db.mobs) do
		if which == "all" or ns.db.tracked[npcID] then
			local maps = {}
			for mapID, pts in pairs(mob.maps) do
				local list = {}
				for _, p in ipairs(pts) do
					list[#list + 1] = string.format("%d.%d.%d", math.floor(p.x * 1000 + 0.5), math.floor(p.y * 1000 + 0.5), p.n or 1)
				end
				if #list > 0 then maps[#maps + 1] = mapID .. ":" .. table.concat(list, ",") end
			end
			if #maps > 0 then
				parts[#parts + 1] = npcID .. "=" .. safeName(mob.name) .. "~" .. table.concat(maps, "~")
				mobs = mobs + 1
			end
		end
	end
	-- measured respawn times travel too
	for npcID, samples in pairs(ns.db.respawn) do
		if (which == "all" or ns.db.tracked[npcID]) and #samples > 0 then
			parts[#parts + 1] = "R" .. npcID .. "=" .. table.concat(samples, ",")
		end
	end
	return table.concat(parts, ";"), mobs
end

-- returns mobs, newPoints or nil, error
function Share.Import(code)
	code = (code or ""):gsub("%s+", "")
	if code:sub(1, #OLD_PREFIX) == OLD_PREFIX then code = CODE_PREFIX .. code:sub(#OLD_PREFIX + 1) end
	if code:sub(1, #CODE_PREFIX) ~= CODE_PREFIX then return nil, L["That isn't a Fantasy Glass Spotter code (it should start with FGS1;)."] end
	local mobs, newPts, bad = 0, 0, 0
	ns:Batch(function()
		for block in code:sub(#CODE_PREFIX + 1):gmatch("[^;]+") do
			if block:sub(1, 1) == "R" then
				local id, list = block:match("^R(%d+)=([%d,]+)$")
				id = tonumber(id)
				if id then
					local samples = ns.db.respawn[id] or {}
					for v in list:gmatch("%d+") do
						v = tonumber(v)
						if v and v > 0 and v < 172800 and #samples < 20 then samples[#samples + 1] = v end
					end
					ns.db.respawn[id] = samples
				end
			else
				local id, name, rest = block:match("^(%d+)=([^~]*)~(.+)$")
				id = tonumber(id)
				if id then
					mobs = mobs + 1
					name = name:gsub("_", " ")
					if name == "" then name = nil end
					for mapPart in rest:gmatch("[^~]+") do
						local mapID, pts = mapPart:match("^(%d+):(.+)$")
						mapID = tonumber(mapID)
						if mapID and pts then
							for px, py, n in pts:gmatch("(%d+)%.(%d+)%.(%d+)") do
								px, py, n = tonumber(px), tonumber(py), tonumber(n)
								if px and px <= 1000 and py <= 1000 and n and n > 0 then
									if ns:AddSighting(id, mapID, px / 1000, py / 1000, { name = name, weight = math.min(n, 50), fromOthers = true }) then
										newPts = newPts + 1
									end
								else
									bad = bad + 1
								end
							end
						end
					end
				else
					bad = bad + 1
				end
			end
		end
	end)
	if mobs == 0 then return nil, L["The code didn't contain any sightings."] end
	return mobs, newPts, bad
end

---------------------------------------------------------------------------
-- Share window
---------------------------------------------------------------------------
local win, eb, status

local function buildWindow()
	local T = ns.Theme
	win = T.Window("FantasyGlassSpotterShareFrame", 540, 432, L["Share sightings"])
	win:SetFrameStrata("DIALOG")

	local help = T.Text(win, 12)
	help:SetPoint("TOPLEFT", 16, -62)
	help:SetPoint("RIGHT", -16, 0)
	help:SetJustifyH("LEFT")
	help:SetText(L["Export makes a code with your sightings: press Ctrl+C to copy it and send it to a friend."]
		.. L[" To import, paste a friend's code below (Ctrl+V) and press Import. Their points merge with yours."])
	help:SetJustifyV("TOP")

	local box = CreateFrame("Frame", nil, win)
	box:SetPoint("TOPLEFT", help, "BOTTOMLEFT", -2, -10) -- below the help, however many lines it takes
	box:SetPoint("BOTTOMRIGHT", -14, 76)
	T.Glass(box, "inset")

	local sf = CreateFrame("ScrollFrame", nil, box)
	sf:SetPoint("TOPLEFT", 8, -8)
	sf:SetPoint("BOTTOMRIGHT", -8, 8)
	eb = CreateFrame("EditBox", nil, sf)
	eb:SetMultiLine(true)
	eb:SetAutoFocus(false)
	eb:SetFont(T.FONT, 11, "")
	eb:SetTextColor(T.TEXT[1], T.TEXT[2], T.TEXT[3])
	eb:SetWidth(540 - 28 - 16)
	eb:SetHeight(200)
	sf:SetScrollChild(eb)
	sf:EnableMouseWheel(true)
	sf:SetScript("OnMouseWheel", function(self, d)
		local range = self.GetVerticalScrollRange and self:GetVerticalScrollRange() or 0
		self:SetVerticalScroll(math.max(0, math.min(range, self:GetVerticalScroll() - d * 40)))
	end)
	sf:SetScript("OnMouseDown", function() eb:SetFocus() end)
	eb:SetScript("OnEscapePressed", eb.ClearFocus)
	eb:SetScript("OnCursorChanged", function(_, _, y, _, h)
		local top, cur, view = -y, sf:GetVerticalScroll(), sf:GetHeight()
		if top < cur then sf:SetVerticalScroll(top)
		elseif top + h > cur + view then sf:SetVerticalScroll(top + h - view) end
	end)

	status = T.Text(win, 12, "gold")
	status:SetPoint("BOTTOMLEFT", 16, 50)
	status:SetPoint("RIGHT", -16, 0)
	status:SetJustifyH("LEFT")

	local function export(which)
		local code, n = Share.Export(which)
		if n == 0 then
			eb:SetText("")
			status:SetText(which == "tracked" and L["None of your tracked mobs have recorded sightings yet."] or L["You haven't recorded any sightings yet."])
			return
		end
		eb:SetText(code)
		eb:SetFocus()
		eb:HighlightText()
		status:SetText(string.format(L["Code for %d mob%s ready (%d characters). Press Ctrl+C to copy."], n, n == 1 and "" or "s", #code))
	end
	local b1 = T.Button(win, L["Export tracked"], 130, 26)
	b1:SetPoint("BOTTOMLEFT", 14, 14)
	b1:SetScript("OnClick", function() export("tracked") end)
	local b2 = T.Button(win, L["Export everything"], 140, 26)
	b2:SetPoint("LEFT", b1, "RIGHT", 8, 0)
	b2:SetScript("OnClick", function() export("all") end)
	local b3 = T.Button(win, L["Import"], 110, 26, "primary")
	b3:SetPoint("BOTTOMRIGHT", -14, 14)
	b3:SetScript("OnClick", function()
		local mobs, newPts, bad = Share.Import(eb:GetText())
		if not mobs then
			status:SetText(ns.Hex("bad") .. newPts .. "|r")
		else
			status:SetText(string.format(L["Imported %d mob%s, %d new spawn point%s%s."], mobs, mobs == 1 and "" or "s",
				newPts, newPts == 1 and "" or "s", (bad and bad > 0) and (" (" .. bad .. L[" unreadable parts skipped)"]) or ""))
			eb:SetText("")
		end
	end)
	local b4 = T.Button(win, L["Clear"], 70, 26, "ghost")
	b4:SetPoint("RIGHT", b3, "LEFT", -8, 0)
	b4:SetScript("OnClick", function() eb:SetText(""); status:SetText("") end)
	win:Hide()
end

function ns:ToggleShare()
	if not win then buildWindow() end
	win:SetShown(not win:IsShown())
	if win:IsShown() then status:SetText("") end
end

---------------------------------------------------------------------------
-- Live sharing over addon messages
---------------------------------------------------------------------------
local queue = {}
local registered = false

local function channels()
	local out = {}
	local s = ns.db.settings
	if s.shareParty then
		if IsInRaid and IsInRaid() then out[#out + 1] = "RAID"
		elseif IsInGroup and IsInGroup() then out[#out + 1] = "PARTY" end
	end
	if s.shareGuild and IsInGuild and IsInGuild() then out[#out + 1] = "GUILD" end
	return out
end

function Share.Broadcast(msg)
	if not registered then return end
	for _, ch in ipairs(channels()) do
		if #queue >= 40 then table.remove(queue, 1) end
		queue[#queue + 1] = { ch, msg }
	end
end

-- to your party or raid only (camping a rare)
function Share.SendGroup(msg)
	if not registered then return end
	local ch = (IsInRaid and IsInRaid() and "RAID") or (IsInGroup and IsInGroup() and "PARTY")
	if not ch then return end
	if #queue >= 40 then table.remove(queue, 1) end
	queue[#queue + 1] = { ch, msg }
end

-- send at most ~2 messages a second
local sender = CreateFrame("Frame")
local acc = 0
sender:SetScript("OnUpdate", function(_, elapsed)
	acc = acc + elapsed
	if acc < 0.5 or #queue == 0 then return end
	acc = 0
	local item = table.remove(queue, 1)
	local send = C_ChatInfo and C_ChatInfo.SendAddonMessage or _G.SendAddonMessage
	if send then pcall(send, PREFIX, item[2], item[1]) end
end)

local function coord(v) return math.floor(v * 1000 + 0.5) end

-- worth telling others about: mobs you track, and rares
local function worthSharing(npcID, class)
	if ns.db.tracked[npcID] then return true end
	if ns:IsRareClass(class) then return true end
	local info = ns:MobInfo(npcID)
	return info and ns:IsRareClass(info.class)
end

-- A = sighting worth an alert: A|npcID|mapID|x|y|class|name
table.insert(ns.sightingHooks, function(npcID, guid, name, mapID, x, y, class)
	if not worthSharing(npcID, class) then return end
	local msg = string.format("A|%d|%d|%d|%d|%s|%s", npcID, mapID, coord(x), coord(y), class or "", safeName(name or ""))
	Share.Broadcast(msg)
	-- rares (not your tracked mobs) also go to every Spotter player
	local info = ns:MobInfo(npcID)
	if ns.Network and (ns:IsRareClass(class) or (info and ns:IsRareClass(info.class))) then ns.Network.Send(msg) end
end)

-- K = kill: K|npcID|mapID|x|y|serverTime (called by Timers.lua)
function Share.BroadcastKill(npcID, mapID, x, y, t)
	if not worthSharing(npcID) then return end
	local msg = string.format("K|%d|%d|%d|%d|%d", npcID, mapID, coord(x), coord(y), t)
	Share.Broadcast(msg)
	local info = ns:MobInfo(npcID)
	if ns.Network and info and ns:IsRareClass(info.class) then ns.Network.Send(msg) end
end

local function isMe(sender)
	local me = UnitName("player")
	local short = Ambiguate and Ambiguate(sender, "none") or sender
	return short == me or sender == me
end

Share.PREFIX = PREFIX
Share.SafeName = safeName

local function onMessage(text, channel, sender)
	if isMe(sender) then return end
	-- the Spotter network (Network.lua) has its own rules
	if channel == "CHANNEL" then
		if ns.Network then ns.Network.OnMessage(text, sender) end
		return
	end
	-- a catch-up answer from the Spotter network (only whispers that start with S and a digit, or SE)
	if channel == "WHISPER" then
		if ns.Network and (text:match("^S%d|") or text == "SE") then ns.Network.OnSync(text, sender) end
		return
	end
	local kind, a, b, c, d, e, f = strsplit("|", text)
	local npcID, mapID, x, y = tonumber(a), tonumber(b), tonumber(c), tonumber(d)
	if not (npcID and mapID and x and y) or x < 0 or x > 1000 or y < 0 or y > 1000 then return end
	x, y = x / 1000, y / 1000
	local s = ns.db.settings
	-- you keep what your group (or guild) sends when you share with them
	local accept = s.acceptShared and ((channel == "GUILD" and s.shareGuild) or (channel ~= "GUILD" and s.shareParty))
	local who = Ambiguate and Ambiguate(sender, "short") or sender
	if kind == "A" then
		local class = (e ~= "" and e) or nil
		local name = (f ~= "" and f) or nil
		-- only take their name for mobs we have no name for
		local useName = (not ns:NpcName(npcID)) and name or nil
		if accept then ns:AddSighting(npcID, mapID, x, y, { name = useName, fromOthers = true }) end
		local info = ns:MobInfo(npcID)
		local mobName = (info and info.name) or name or (L["NPC "] .. npcID)
		local rare = ns:IsRareClass(class) or (info and ns:IsRareClass(info.class))
		if ns.db.tracked[npcID] then
			local key = "shared:" .. npcID .. ":" .. math.floor(GetTime() / 120)
			ns:Alert(key, npcID, string.format(L["%s spotted %s in %s (%.1f, %.1f)"], who, mobName, ns.GetMapName(mapID), x * 100, y * 100),
				{ kind = "tracked", name = mobName, mapID = mapID, x = x, y = y, label = string.format(L["Spotted by %s"], who) })
		end
		if rare and s.groupRareAlerts then
			ns:RareSeen(npcID, mobName, mapID, x, y, nil, "party:" .. who)
		end
	elseif kind == "C" then
		if channel ~= "GUILD" and ns.CampMessage then ns:CampMessage(who, npcID, e == "1") end
	elseif kind == "K" then
		local t = tonumber(e)
		if t and ns.RecordKill then ns:RecordKill(npcID, mapID, x, y, t, nil, true) end
	end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("CHAT_MSG_ADDON")
f:SetScript("OnEvent", function(_, event, prefix, text, channel, sender)
	if event == "PLAYER_LOGIN" then
		local reg = C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix or _G.RegisterAddonMessagePrefix
		if reg then registered = pcall(reg, PREFIX) end
	elseif prefix == PREFIX and type(text) == "string" and type(sender) == "string" then
		local ok, err = pcall(onMessage, text, channel, sender)
		if not ok then ns:LogError("sharing", err) end
	end
end)
