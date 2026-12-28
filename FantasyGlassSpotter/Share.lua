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
local function importWork(code, checkpoint, preview)
	if type(code) ~= "string" or #code > 1000000 then return nil, L["Invalid or oversized import (1 MB limit)."] end
	code = code:gsub("%s+", "")
	if code:sub(1, #OLD_PREFIX) == OLD_PREFIX then code = CODE_PREFIX .. code:sub(#OLD_PREFIX + 1) end
	if code:sub(1, #CODE_PREFIX) ~= CODE_PREFIX then return nil, L["That isn't a Fantasy Glass Spotter code (it should start with FGS1;)."] end
	local mobs, newPts, bad, respawnAdded = 0, 0, 0, 0
 local seen = {}
 local budget=2000
 -- Use the same bounds, token budget and duplicate rules for preview.
 -- Only candidate counts can be predicted before spatial merging.
 local shared=ns.db.sharedRespawn or {}
 if preview then
  local copy={}
  for id,values in pairs(shared) do
   local list={}
   for i,v in ipairs(values) do list[i]=v end
   copy[id]=list
  end
  shared=copy
 else ns.db.sharedRespawn=shared end
 local room=500
 for _ in pairs(shared) do room=room-1 end
			for block in code:sub(#CODE_PREFIX + 1):gmatch("[^;]+") do
            if budget<=0 then break end
            budget=budget-1; if checkpoint then checkpoint() end
			if block:sub(1, 1) == "R" then
				local id, list = block:match("^R(%d+)=([%d,]+)$")
				id = tonumber(id)
				if ns.ValidID(id) and budget>0 and (shared[id] or room>0) then
                    budget=budget-1; if checkpoint then checkpoint() end
					local samples = shared[id] or {}
					for v in list:gmatch("%d+") do
                        if budget<=0 or #samples>=20 then break end
                        budget=budget-1; if checkpoint then checkpoint() end
						v = tonumber(v)
						if v and v >= 15 and v <= 172800 and #samples < 20 then
 local exists=false; for _,old in ipairs(samples) do if old==v then exists=true; break end end
 if not exists then samples[#samples+1]=v; respawnAdded=respawnAdded+1 end
 end
					end
					if not shared[id] then room=room-1 end
     shared[id] = samples
				end
			else
				local id, name, rest = block:match("^(%d+)=([^~]*)~(.+)$")
				id = tonumber(id)
				if ns.ValidID(id) then
					mobs = mobs + 1
					name = name:gsub("_", " "):gsub("[%c|]", ""):sub(1,120)
					if name == "" then name = nil end
					for mapPart in rest:gmatch("[^~]+") do
                        if budget<=0 then break end
                        budget=budget-1; if checkpoint then checkpoint() end
						local mapID, pts = mapPart:match("^(%d+):(.+)$")
						mapID = tonumber(mapID)
						if ns.ValidID(mapID) and pts then
							for token in pts:gmatch("[^,]+") do
                                if budget<=0 then break end
                                budget=budget-1; if checkpoint then checkpoint() end
                                local px, py, n = token:match("^(%d+)%.(%d+)%.(%d+)$")
								px, py, n = tonumber(px), tonumber(py), tonumber(n)
								if px and py and px <= 1000 and py <= 1000 and n and n > 0 and n < math.huge then
									local key=id..":"..mapID..":"..px..":"..py
 local mob=ns.db.mobs[id]; local existing=mob and mob.maps[mapID] or {}
 local duplicate=seen[key]
 for _,p in ipairs(existing) do if math.abs(p.x-px/1000)<=0.00051 and math.abs(p.y-py/1000)<=0.00051 then duplicate=true; break end end
 seen[key]=true
 if not duplicate and (preview and ns.IsSpotMap(mapID) or not preview and ns:AddSighting(id, mapID, px / 1000, py / 1000, { name = name, weight = 1, fromOthers = true })) then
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
	if mobs == 0 and respawnAdded == 0 then return nil, L["The code didn't contain any sightings."] end
	return mobs, newPts, bad, respawnAdded, budget<=0
end

-- Batch each slice independently; never yield across the client's protected call.
function Share.Import(code)
 if Share.job then return nil, L["An import is already running."] end
 local a,b,c,d,e
 ns:Batch(function() a,b,c,d,e=importWork(code) end)
 return a,b,c,d,e
end
function Share.CancelImport()
 if not Share.job then return false end
 Share.job.cancelled=true
 return true
end
function Share.ImportAsync(code, done, preview)
 if Share.job then return false, L["An import is already running."] end
 if type(done)~="function" then return false, "Invalid completion callback" end
 if not C_Timer or not C_Timer.After then return false, "Timer API unavailable" end
 local job={preview=preview}; Share.job=job
 local count=0
 local co=coroutine.create(function()
  return importWork(code,function() count=count+1; if count>=40 then count=0; coroutine.yield() end end,preview)
 end)
 local function finish(...)
  if Share.job~=job then return end
  Share.job=nil; done(...)
 end
 local function step()
  if Share.job~=job then return end
  if job.cancelled then finish(nil,preview and "Preview cancelled." or "Import cancelled. Applied records retained."); return end
  local ok,a,b,c,d,e
  local function resume()ok,a,b,c,d,e=coroutine.resume(co)end
  local safe=pcall(function() if preview then resume() else ns:Batch(resume) end end)
  if not safe or not ok then finish(nil,preview and "Preview failed." or "Import failed. Applied records retained."); return end
  if coroutine.status(co)=="dead" then finish(a,b,c,d,e) else local scheduled=pcall(C_Timer.After,0.01,step); if not scheduled then finish(nil,preview and "Preview scheduling failed." or "Import scheduling failed. Applied records retained.") end end
 end
 local scheduled=pcall(C_Timer.After,0,step)
 if not scheduled then Share.job=nil; return false,L["Import failed. What was already added is kept."] end
 return true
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
	help:SetText("Copy recorded positions and respawn samples with Ctrl+C. Exports can include shared sightings. Paste a code and preview it before merging.")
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
		if n == 0 and code=="FGS1" then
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
 local reviewed
 local b3=T.Button(win,"Preview",110,26,"primary")
 b3:SetPoint("BOTTOMRIGHT",-14,14)
 local function reset()
  reviewed=nil
  if not Share.job then b3:SetText("Preview") end
 end
 eb:HookScript("OnTextChanged",function() reset();status:SetText("") end)
 win:HookScript("OnHide",function()
  if Share.job and Share.job.preview then Share.CancelImport() end
  reset();eb:ClearFocus()
 end)
 b3:SetScript("OnClick",function()
  if Share.job then Share.CancelImport();return end
  local code=eb:GetText()
  local preview=code~=reviewed
  reviewed=nil
  b3:SetText("Cancel");status:SetText(preview and "Checking code..." or "Merging...")
  local started,err=Share.ImportAsync(code,function(mobs,points,bad,samples,limited)
   reset()
   if not mobs then status:SetText(points);return end
   if preview then
    if not win:IsShown() or code~=eb:GetText() then return end
    if points==0 and samples==0 then status:SetText("No new candidates. Check for duplicates or unreadable records.");return end
    reviewed=code;b3:SetText("Merge")
    status:SetText(string.format("%d candidate pins, %d samples, %d invalid%s. Nearby pins may merge.",
     points,samples,bad,limited and " (limit reached)" or ""))
   else
    if not limited and eb:GetText()==code then eb:SetText("") end
    status:SetText(string.format("Added %d pins and %d samples. %d invalid%s",points,samples,bad,
     limited and ". Limit reached. Split the code." or "."))
   end
  end,preview)
  if not started then reset();status:SetText(err) end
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
local received, receivedCount = {}, 0
local ring, cursor = {}, 1
local function allowIncoming(sender, text, now)
 local key=sender.."\031"..text
 if received[key] and now-received[key]<120 then return false end
 if not received[key] then
  local old=ring[cursor]; if old then received[old]=nil else receivedCount=receivedCount+1 end
  ring[cursor]=key; cursor=cursor%2048+1
 end
 received[key]=now; return true
end
Share.AllowIncoming=allowIncoming
local rateWindow, total, perSender = -1, 0, {}
function Share.AllowRate(sender, now)
 local window=math.floor(now/10)
 if window~=rateWindow then rateWindow,total,perSender=window,0,{} end
 if total>=120 or (perSender[sender] or 0)>=12 then return false end
 total=total+1; perSender[sender]=(perSender[sender] or 0)+1; return true
end
local registered = false
function Share.Ready() return registered end
function Share.GroupChannel()
 if IsInRaid and IsInRaid() then return "RAID" end
 if IsInGroup and IsInGroup() then return "PARTY" end
end
function Share.DropQueue(channel)
 for i=#queue,1,-1 do
  if not channel or queue[i][1]==channel then table.remove(queue,i) end
 end
end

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
	if not registered or type(msg)~="string" or #msg>255 then return end
	for _, ch in ipairs(channels()) do
		if #queue >= 40 then table.remove(queue, 1) end
		queue[#queue + 1] = { ch, msg, GetTime() }
	end
end

-- to your party or raid only (camping a rare)
function Share.SendGroup(msg)
 if not registered or not ns.db.settings.shareParty or type(msg)~="string" or #msg>255 then return false end
 local ch=Share.GroupChannel()
 if not ch then return false end
	if #queue >= 40 then table.remove(queue, 1) end
	queue[#queue + 1] = { ch, msg, GetTime() }
 return true
end

-- send at most ~2 messages a second
local sender = CreateFrame("Frame")
local acc = 0
sender:SetScript("OnUpdate", function(_, elapsed)
	acc = acc + elapsed
	if acc < 0.5 or #queue == 0 then return end
	acc = 0
	local item = table.remove(queue, 1)
 if GetTime()-item[3]>15 then return end
	local allowed=false; for _,ch in ipairs(channels()) do if ch==item[1] then allowed=true end end
 if not allowed then return end
 local send = C_ChatInfo and C_ChatInfo.SendAddonMessage or _G.SendAddonMessage
	if send then pcall(send, PREFIX, item[2], item[1]) end
end)

if sender.RegisterEvent then
 pcall(sender.RegisterEvent,sender,"GROUP_ROSTER_UPDATE")
 pcall(sender.RegisterEvent,sender,"PLAYER_GUILD_UPDATE")
 sender:SetScript("OnEvent",function(_,event)
  -- drop only messages for a group or guild you are no longer in
  local open={}; for _,ch in ipairs(channels()) do open[ch]=true end
  for i=#queue,1,-1 do if not open[queue[i][1]] then table.remove(queue,i) end end
  if ns.GroupRosterChanged then ns:GroupRosterChanged(event) end
 end)
end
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
	if ns.clean then text,sender,channel=ns.clean(text),ns.clean(sender),ns.clean(channel) end
 if type(text)~="string" or type(sender)~="string" or sender=="" or sender:find("[|%c]") or text:find("%c") or #sender>256 or #text>255 or not ns.db or isMe(sender) then return end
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
 local settings = ns.db.settings
 if not ((channel == "PARTY" or channel == "RAID") and settings.shareParty or channel == "GUILD" and settings.shareGuild) then return end
 if not settings.acceptShared then return end
 if not Share.AllowRate(sender,GetTime()) then return end
 -- Camp changes are state updates. A stop followed by another start
 -- must work even within the duplicate window for ordinary sightings.
 if text:sub(1,2)~="C|" and not allowIncoming(channel..":"..sender,text,GetTime()) then return end
 if text:sub(1,3)=="F1|" then
  if channel~="GUILD" and ns.GroupBeacon then ns:GroupBeacon(sender,channel,text) end
  return
 end
	local kind, a, b, c, d, e, f, extra = strsplit("|", text)
 if extra or not (a and a:match("^%d+$") and b and b:match("^%d+$") and c and c:match("^%d+$") and d and d:match("^%d+$")) then return end
 if kind=="A" then
  if not f or #f>120 or not e or #e>24 or not ns.IsSpotMap(tonumber(b)) then return end
 elseif kind=="C" then
  if b~="0" or c~="0" or d~="0" or not ns.ValidID(tonumber(a)) then return end
  if f or (e~="0" and e~="1") then return end
  if channel~="GUILD" and ns.CampMessage then ns:CampMessage(sender,tonumber(a),e=="1") end
  return
 elseif kind=="K" then
  if f or not e or not e:match("^%d+$") then return end
 else return end
	local npcID, mapID, x, y = tonumber(a), tonumber(b), tonumber(c), tonumber(d)
	if not (ns.ValidID(npcID) and ns.ValidID(mapID) and x and y) or not (x>=0 and x<=1000 and y>=0 and y<=1000 and x%1==0 and y%1==0) then return end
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
  if ns.GroupReport then ns:GroupReport("Sighting",sender,channel,mapID,x,y,npcID) end
		if ns.db.tracked[npcID] then
			local key = "shared:" .. npcID .. ":" .. math.floor(GetTime() / 120)
			ns:Alert(key, npcID, string.format(L["%s spotted %s in %s (%.1f, %.1f)"], who, mobName, ns.GetMapName(mapID), x * 100, y * 100),
				{ kind = "tracked", name = mobName, mapID = mapID, x = x, y = y, label = string.format(L["Spotted by %s"], who) })
		end
		if rare and s.groupRareAlerts then
			ns:RareSeen(npcID, mobName, mapID, x, y, nil, "party:" .. who)
		end
 elseif kind=="K" and ns.RecordKill then
  if ns:RecordKill(npcID,mapID,x,y,tonumber(e),nil,true) and ns.GroupReport then
   ns:GroupReport("Kill",sender,channel,mapID,x,y,npcID,tonumber(e))
  end
 end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
ns.OptionalEvent(f,"CHAT_MSG_ADDON")
f:SetScript("OnEvent", function(_, event, prefix, text, channel, sender)
	if event == "PLAYER_LOGIN" then
		local reg = C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix or _G.RegisterAddonMessagePrefix
		if reg then local ok,result=pcall(reg,PREFIX); registered=ok and result~=false end
	elseif prefix == PREFIX and type(text) == "string" and type(sender) == "string" then
		local ok, err = pcall(onMessage, text, channel, sender)
		if not ok then ns:LogError("sharing", err) end
	end
end)
