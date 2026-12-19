-- Fantasy Glass Spotter: rare timer panel
-- A small glass panel listing your tracked and watched mobs (and any rare whose
-- marker is up) with live status: up now, seen recently, back in ~Xm, ...

local ADDON, ns = ...
local L = ns.L
local panel
local rows = {}
local ROW_H = 22
local MAX_ROWS = 12
local SEEN_RECENT = 10 * 60

-- status colors come from the theme (see Theme.lua)
local function hex(role) return ns.Hex(role) end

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
	if e then return 0, hex("good") .. L["Up now|r"], 0 end
	local k = ns.LastKill and ns:LastKill(id)
	local est = ns.RespawnEstimate and ns:RespawnEstimate(id)
	if k and now - k.t < 6 * 3600 then
		local since = now - k.t
		if est then
			local left = est - since
			if left > 0 then return 1, hex("accent") .. L["Back in ~"] .. ns.FormatDuration(left) .. "|r", left end
			return 2, hex("live") .. L["Should be up|r "] .. hex("faint") .. L["(killed "] .. ns.FormatDuration(since) .. L[" ago)|r"], since
		end
		return 3, hex("bad") .. L["Killed "] .. ns.FormatDuration(since) .. L[" ago|r"], since
	end
	local seen = lastSeen(id)
	if seen and now - seen < SEEN_RECENT then
		return 4, hex("live") .. L["Seen "] .. ns.FormatDuration(now - seen) .. L[" ago|r"], now - seen
	end
	return 5, hex("faint") .. (seen and (L["Seen "] .. ns.FormatDuration(now - seen) .. L[" ago"]) or L["No sightings yet"]) .. "|r", math.huge
end

ns.TimerStatus = function(_, id) return status(id) end
ns.LastSeen = function(_, id) return lastSeen(id) end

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
		list[#list + 1] = { id = id, rank = rank, text = text, secs = secs, name = info and info.name or (L["NPC "] .. id) }
	end
	table.sort(list, function(a, b)
		if a.rank ~= b.rank then return a.rank < b.rank end
		if a.secs ~= b.secs then return a.secs < b.secs end
		return a.name < b.name
	end)
	return list
end
ns.TimerEntries = function() return entries() end

local function makeRow(i)
	local T = ns.Theme
	local row = CreateFrame("Button", nil, panel)
	row:SetHeight(ROW_H)
	row:SetPoint("TOPLEFT", 8, -30 - (i - 1) * ROW_H)
	row:SetPoint("RIGHT", panel, "RIGHT", -8, 0)
	T.RowStyle(row)
	row.mk = CreateFrame("Frame", nil, row)
	row.mk:SetSize(16, 16)
	row.mk:SetPoint("LEFT", 2, 0)
	row.status = T.Text(row, 11, "num")
	row.status:SetPoint("RIGHT", -2, 0)
	row.status:SetJustifyH("RIGHT")
	row.name = T.Text(row, 12, "medium")
	row.name:SetPoint("LEFT", 24, 0)
	row.name:SetPoint("RIGHT", row.status, "LEFT", -6, 0)
	row.name:SetJustifyH("LEFT")
	row.name:SetWordWrap(false)
	row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	row:SetScript("OnClick", function(self, button)
		local id = self.id
		if not id then return end
		if button == "RightButton" then
			local e = liveEntry(id)
			ns:MobMenu(id, e and e.m, { seenAt = e and { e.m, e.x, e.y } or nil })
		else
			ns:ShowMob(id)
		end
	end)
	row:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine(self.nameText or "")
		local summary = ns.TimerSummary and ns:TimerSummary(self.id)
		if summary then GameTooltip:AddLine(summary, 0.8, 0.8, 0.8, true) end
		GameTooltip:AddLine(L["Click: details  -  Right-click: more"], 0.4, 0.8, 1)
		GameTooltip:Show()
	end)
	row:SetScript("OnLeave", function() GameTooltip:Hide() end)
	rows[i] = row
	return row
end

local function build()
	local T = ns.Theme
	panel = ns:PanelSection("timers", 1, "FantasyGlassSpotterTimers")
	panel:SetScript("OnMouseUp", function(_, button)
		if button ~= "RightButton" then return end
		ns:OpenMenu(L["Rare timers"], {
			{ ns.db.settings.panelLocked and L["Unlock the panel"] or L["Lock the panel"], function() ns:TogglePanelLock() end },
			{ L["Hide rare timers"], function() ns.db.settings.timerPanel = false; ns:UpdateTimerPanel() end },
		})
	end)
	local title = T.Text(panel, 10, "label")
	title:SetPoint("TOPLEFT", 12, -9)
	title:SetText(L["Rare timers"])
	panel.more = T.Text(panel, 10, "muted")
	panel.more:SetPoint("BOTTOMRIGHT", -10, 4)

	local close = CreateFrame("Button", nil, panel)
	close:SetSize(16, 16)
	close:SetPoint("TOPRIGHT", -6, -5)
	local cx = T.Icon(close, "x", 12, "faint")
	cx:SetPoint("CENTER")
	close:SetScript("OnClick", function()
		ns.db.settings.timerPanel = false
		ns:Print(L["Rare timer panel hidden. Turn it back on in Settings or with /fgs timers."])
		ns:UpdateTimerPanel()
	end)
	panel.lock = ns:PanelLockButton(panel)
	panel.lock:SetPoint("RIGHT", close, "LEFT", -2, 0)
end

-- the short status on the panel: "up now", "~3m", "should be up", in its colour
local SHORT_ROLE = { [0] = "good", [1] = "warn", [2] = "good", [3] = "bad", [4] = "live", [5] = "faint" }
local function shortStatus(rank, secs)
	local text
	if rank == 0 then text = L["up now"]
	elseif rank == 1 then text = "~" .. ns.FormatDuration(secs)
	elseif rank == 2 then text = L["should be up"]
	elseif rank == 3 then text = string.format(L["killed %s ago"], ns.FormatDuration(secs))
	elseif rank == 4 then text = string.format(L["seen %s ago"], ns.FormatDuration(secs))
	else text = "\226\128\148" end
	return ns.Hex(SHORT_ROLE[rank] or "faint") .. text .. "|r"
end

function ns:UpdateTimerPanel()
	if not self.db then return end
	local list = (self.db.settings.timerPanel) and entries() or {}
	if #list == 0 then
		if panel and panel:IsShown() then panel:Hide(); self:LayoutPanel() end
		return
	end
	if not panel then build() end
	local n = math.min(#list, MAX_ROWS)
	for i = 1, n do
		local e = list[i]
		local row = rows[i] or makeRow(i)
		row.id = e.id
		row.nameText = e.name
		local info = self:MobInfo(e.id)
		self.PinArt.Mob(row.mk, 16, self.db.tracked[e.id], info and info.class or "rare")
		row.name:SetText(e.name)
		row.status:SetText(shortStatus(e.rank, e.secs))
		row:Show()
	end
	for i = n + 1, #rows do rows[i]:Hide() end
	panel.more:SetText(#list > n and ("+" .. (#list - n) .. L[" more"]) or "")
	if rawget(panel, "lock") then panel.lock:Update() end
	panel:SetHeight(34 + n * ROW_H + (#list > n and 14 or 6))
	panel:Show()
	self:LayoutPanel()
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
