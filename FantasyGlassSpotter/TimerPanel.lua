-- Fantasy Glass Spotter: rare timer panel
-- A small glass panel listing your tracked and watched mobs (and any rare whose
-- marker is up) with live status: up now, seen recently, back in ~Xm, ...

local ADDON, ns = ...
local panel
local rows = {}
local ROW_H = 20
local MAX_ROWS = 12
local SEEN_RECENT = 10 * 60

local GREEN, BLUE, GOLD, GREY, RED = "7dffa0", "8cc8ff", "f2c76b", "8a90a8", "ff9a7a"

local function liveEntry(id)
	for _, e in pairs(ns.liveRares or {}) do if e.id == id then return e end end
end

local function lastSeen(id)
	local t
	for _, e in ipairs(ns.db.rareLog) do
		if e.id == id then t = e.t; break end -- newest first
	end
	local mob = ns.db.mobs[id]
	if mob then
		for _, pts in pairs(mob.maps) do
			for _, p in ipairs(pts) do if p.t and (not t or p.t > t) then t = p.t end end
		end
	end
	return t
end

-- returns sort rank, colored status text, seconds (for ordering)
local function status(id)
	local now = ns.Now()
	local e = liveEntry(id)
	if e then return 0, "|cff" .. GREEN .. "Up now|r", 0 end
	local k = ns.LastKill and ns:LastKill(id)
	local est = ns.RespawnEstimate and ns:RespawnEstimate(id)
	if k and now - k.t < 6 * 3600 then
		local since = now - k.t
		if est then
			local left = est - since
			if left > 0 then return 1, "|cff" .. GOLD .. "Back in ~" .. ns.FormatDuration(left) .. "|r", left end
			return 2, "|cff" .. BLUE .. "Should be up|r |cff" .. GREY .. "(killed " .. ns.FormatDuration(since) .. " ago)|r", since
		end
		return 3, "|cff" .. RED .. "Killed " .. ns.FormatDuration(since) .. " ago|r", since
	end
	local seen = lastSeen(id)
	if seen and now - seen < SEEN_RECENT then
		return 4, "|cff" .. BLUE .. "Seen " .. ns.FormatDuration(now - seen) .. " ago|r", now - seen
	end
	return 5, "|cff" .. GREY .. (seen and ("Seen " .. ns.FormatDuration(now - seen) .. " ago") or "No sightings yet") .. "|r", math.huge
end

local function entries()
	local ids, seen = {}, {}
	local function add(id) if id and not seen[id] then seen[id] = true; ids[#ids + 1] = id end end
	for id in pairs(ns.db.tracked) do add(id) end
	for id in pairs(ns.db.watchlist) do add(id) end
	for _, e in pairs(ns.liveRares or {}) do add(e.id) end
	local list = {}
	for _, id in ipairs(ids) do
		local rank, text, secs = status(id)
		local info = ns:MobInfo(id)
		list[#list + 1] = { id = id, rank = rank, text = text, secs = secs, name = info and info.name or ("NPC " .. id) }
	end
	table.sort(list, function(a, b)
		if a.rank ~= b.rank then return a.rank < b.rank end
		if a.secs ~= b.secs then return a.secs < b.secs end
		return a.name < b.name
	end)
	return list
end

local function makeRow(i)
	local T = ns.Theme
	local row = CreateFrame("Button", nil, panel)
	row:SetHeight(ROW_H)
	row:SetPoint("TOPLEFT", 8, -28 - (i - 1) * ROW_H)
	row:SetPoint("RIGHT", panel, "RIGHT", -8, 0)
	local hl = row:CreateTexture(nil, "BACKGROUND")
	hl:SetAllPoints()
	T.Gradient(hl, "HORIZONTAL", 0.4, 0.6, 1, 0.25, 0.4, 0.6, 1, 0)
	row:SetHighlightTexture(hl)
	row.icon = row:CreateTexture(nil, "ARTWORK")
	row.icon:SetSize(14, 14)
	row.icon:SetPoint("LEFT", 2, 0)
	row.status = T.Text(row, 11)
	row.status:SetPoint("RIGHT", -2, 0)
	row.status:SetJustifyH("RIGHT")
	row.name = T.Text(row, 12)
	row.name:SetPoint("LEFT", 20, 0)
	row.name:SetPoint("RIGHT", row.status, "LEFT", -6, 0)
	row.name:SetJustifyH("LEFT")
	row.name:SetWordWrap(false)
	row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	row:SetScript("OnClick", function(self, button)
		local id = self.id
		if not id then return end
		if button == "RightButton" then
			local e = liveEntry(id)
			if e then ns:WaypointAt(e.m, e.x, e.y, e.name) else ns:SetWaypoint(id) end
		else
			ns:ShowMob(id)
		end
	end)
	row:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine(self.nameText or "")
		local summary = ns.TimerSummary and ns:TimerSummary(self.id)
		if summary then GameTooltip:AddLine(summary, 0.8, 0.8, 0.8, true) end
		GameTooltip:AddLine("Click: details  -  Right-click: waypoint", 0.4, 0.8, 1)
		GameTooltip:Show()
	end)
	row:SetScript("OnLeave", function() GameTooltip:Hide() end)
	rows[i] = row
	return row
end

local function savePos()
	local point, _, relPoint, x, y = panel:GetPoint(1)
	ns.db.settings.timerPos = { point, relPoint, x, y }
end

local function build()
	local T = ns.Theme
	panel = CreateFrame("Frame", "FantasyGlassSpotterTimers", UIParent)
	panel:SetSize(270, 60)
	local pos = ns.db.settings.timerPos
	if type(pos) == "table" and pos[1] then
		panel:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
	else
		panel:SetPoint("RIGHT", UIParent, "RIGHT", -60, 120)
	end
	panel:SetFrameStrata("MEDIUM")
	panel:SetMovable(true)
	panel:EnableMouse(true)
	panel:SetClampedToScreen(true)
	panel:RegisterForDrag("LeftButton")
	panel:SetScript("OnDragStart", function(self) if not ns.db.settings.timerLocked then self:StartMoving() end end)
	panel:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); savePos() end)
	T.Glass(panel, "window")
	local title = T.Text(panel, 14, "title")
	title:SetPoint("TOPLEFT", 10, -7)
	title:SetText("Rare timers")
	panel.more = T.Text(panel, 10, "muted")
	panel.more:SetPoint("BOTTOMRIGHT", -10, 6)

	local close = CreateFrame("Button", nil, panel)
	close:SetSize(16, 16)
	close:SetPoint("TOPRIGHT", -6, -5)
	local cx = T.Text(close, 13, "gold")
	cx:SetPoint("CENTER")
	cx:SetText("x")
	close:SetScript("OnClick", function()
		ns.db.settings.timerPanel = false
		ns:Print("Rare timer panel hidden. Turn it back on in Settings or with /fgs timers.")
		ns:UpdateTimerPanel()
	end)
	local lock = CreateFrame("Button", nil, panel)
	lock:SetSize(34, 16)
	lock:SetPoint("RIGHT", close, "LEFT", -2, 0)
	lock.text = T.Text(lock, 10, "muted")
	lock.text:SetPoint("CENTER")
	lock:SetScript("OnClick", function()
		ns.db.settings.timerLocked = not ns.db.settings.timerLocked
		ns:UpdateTimerPanel()
	end)
	panel.lock = lock
	panel:Hide()
end

function ns:UpdateTimerPanel()
	if not self.db then return end
	local list = (self.db.settings.timerPanel) and entries() or {}
	if #list == 0 then
		if panel then panel:Hide() end
		return
	end
	if not panel then build() end
	local n = math.min(#list, MAX_ROWS)
	for i = 1, n do
		local e = list[i]
		local row = rows[i] or makeRow(i)
		row.id = e.id
		row.nameText = e.name
		local icon = self.db.tracked[e.id]
		row.icon:SetTexture(self.ICON_PATH .. (icon or 8))
		row.icon:SetAlpha(icon and 1 or 0.5)
		row.name:SetText(e.name)
		row.status:SetText(e.text)
		row:Show()
	end
	for i = n + 1, #rows do rows[i]:Hide() end
	panel.more:SetText(#list > n and ("+" .. (#list - n) .. " more") or "")
	panel:SetHeight(32 + n * ROW_H + (#list > n and 12 or 4))
	panel.lock.text:SetText(self.db.settings.timerLocked and "locked" or "lock")
	panel:Show()
end

-- refresh once a second (countdowns)
local ticker = CreateFrame("Frame")
local acc = 0
ticker:SetScript("OnUpdate", function(_, elapsed)
	acc = acc + elapsed
	if acc < 1 then return end
	acc = 0
	if ns.db then
		local ok, err = pcall(ns.UpdateTimerPanel, ns)
		if not ok then ns:LogError("timer panel", err) end
	end
end)
