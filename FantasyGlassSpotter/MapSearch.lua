-- Fantasy Glass Spotter: glass search bar on the world map (works with Blizzard's map and OpenMap)
-- Type a mob's name, pick it, and the map jumps (or with OpenMap, glides) to its spawns.

local ADDON, ns = ...
local bar, results
local rows = {}
local MAX_RESULTS = 8
local ROW_H = 34
local current = {}   -- npcIDs shown
local sel = 1

local RANK = { elite = "Elite", rareelite = "Rare Elite", rare = "Rare", worldboss = "Boss" }
local RANK_COLOR = { elite = "f2c76b", rareelite = "9fc4ff", rare = "d0d4dc", worldboss = "ff9a4a" }

local function bestZone(id)
	local best, bestN
	for m in pairs(ns:MapsFor(id)) do
		local n = #ns:PointsFor(id, m)
		if not bestN or n > bestN then best, bestN = m, n end
	end
	return best, bestN or 0
end

-- prefix matches first, then tracked, then alphabetical
local function search(q)
	local ids = ns:FindMobs(q)
	local ql = q:lower()
	local ranked = {}
	for i, id in ipairs(ids) do
		local info = ns:MobInfo(id)
		if info then
			local n = info.name:lower()
			local score = (n == ql and 0) or (n:sub(1, #ql) == ql and 1) or 2
			ranked[#ranked + 1] = { id = id, score = score, tracked = ns.db.tracked[id] and 0 or 1, name = n, i = i }
		end
		if #ranked >= 200 then break end
	end
	table.sort(ranked, function(a, b)
		if a.score ~= b.score then return a.score < b.score end
		if a.tracked ~= b.tracked then return a.tracked < b.tracked end
		if a.name ~= b.name then return a.name < b.name end
		return a.id < b.id
	end)
	local out = {}
	for i = 1, math.min(MAX_RESULTS, #ranked) do out[i] = ranked[i].id end
	return out
end

local function hideResults() if results then results:Hide() end end

local function choose(id, button)
	if not id then return end
	if type(id) == "table" then -- an item result
		bar:ClearFocus()
		hideResults()
		if button == "RightButton" or IsShiftKeyDown() then
			ns:ShowItem(id.item)
		else
			ns:PreviewMany(ns:DroppersOf(id.item), ns:ItemName(id.item))
		end
		return
	end
	if button == "RightButton" or IsShiftKeyDown() then
		ns:ToggleTrack(id)
		return
	end
	bar:ClearFocus()
	hideResults()
	ns:Preview(id)
end

local function paintSelection()
	for i, row in ipairs(rows) do row.sel:SetShown(i == sel and row:IsShown()) end
end

local function makeRow(i)
	local T = ns.Theme
	local row = CreateFrame("Button", nil, results)
	row:SetHeight(ROW_H)
	row:SetPoint("TOPLEFT", 4, -4 - (i - 1) * ROW_H)
	row:SetPoint("RIGHT", results, "RIGHT", -4, 0)
	local hl = row:CreateTexture(nil, "BACKGROUND")
	hl:SetAllPoints()
	T.Gradient(hl, "HORIZONTAL", 0.4, 0.6, 1, 0.25, 0.4, 0.6, 1, 0)
	row:SetHighlightTexture(hl)
	row.sel = row:CreateTexture(nil, "BACKGROUND", nil, 1)
	row.sel:SetAllPoints()
	T.Gradient(row.sel, "HORIZONTAL", T.GOLD[1], T.GOLD[2], T.GOLD[3], 0.28, T.GOLD[1], T.GOLD[2], T.GOLD[3], 0.02)
	row.icon = row:CreateTexture(nil, "ARTWORK")
	row.icon:SetSize(18, 18)
	row.icon:SetPoint("LEFT", 6, 0)
	row.name = T.Text(row, 13)
	row.name:SetPoint("TOPLEFT", 30, -3)
	row.name:SetPoint("RIGHT", -6, 0)
	row.name:SetJustifyH("LEFT")
	row.name:SetWordWrap(false)
	row.sub = T.Text(row, 11, "muted")
	row.sub:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -2)
	row.sub:SetPoint("RIGHT", -6, 0)
	row.sub:SetJustifyH("LEFT")
	row.sub:SetWordWrap(false)
	row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	row:SetScript("OnClick", function(self, button) choose(self.npcID, button) end)
	row:SetScript("OnEnter", function(self)
		sel = i; paintSelection()
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine("Click: show on the map", 0.4, 0.8, 1)
		GameTooltip:AddLine("Shift- or right-click: track / untrack", 0.4, 0.8, 1)
		GameTooltip:Show()
	end)
	row:SetScript("OnLeave", function() GameTooltip:Hide() end)
	rows[i] = row
	return row
end

local function update()
	if not bar then return end
	local q = strtrim(bar:GetText() or "")
	if q == "" then hideResults(); return end
	current = search(q)
	-- up to 2 item matches at the end: "which mobs drop this"
	if #q >= 3 then
		for _, itemID in ipairs(ns:FindItems(q, 2)) do
			if #current >= MAX_RESULTS then break end
			current[#current + 1] = { item = itemID }
		end
	end
	sel = 1
	local n = #current
	for i = 1, math.max(n, #rows) do
		local row = rows[i]
		local id = current[i]
		if type(id) == "table" then
			row = row or makeRow(i)
			row.npcID = id
			row.icon:SetTexture(ns.ItemIcon and ns.ItemIcon(id.item) or "Interface\\Icons\\INV_Misc_Bag_10")
			row.icon:SetAlpha(1)
			row.name:SetText((ns.ItemColoredName and ns.ItemColoredName(id.item) or ns:ItemName(id.item)) .. "  |cff8a90a8(item)|r")
			row.sub:SetText("Dropped by " .. #ns:DroppersOf(id.item) .. " mobs - click to show them all")
			row:Show()
		elseif id then
			row = row or makeRow(i)
			local info = ns:MobInfo(id)
			row.npcID = id
			local icon = ns.db.tracked[id]
			row.icon:SetTexture(ns.ICON_PATH .. (icon or 8))
			row.icon:SetAlpha(icon and 1 or 0.35)
			local c = info.friendly and "88cc88" or RANK_COLOR[info.class]
			row.name:SetText(c and ("|cff" .. c .. info.name .. "|r") or info.name)
			local zone, count = bestZone(id)
			local parts = {}
			if info.minLevel then
				parts[#parts + 1] = "Lv " .. (info.minLevel == info.maxLevel and info.minLevel or (info.minLevel .. "-" .. info.maxLevel))
			end
			if RANK[info.class] then parts[#parts + 1] = RANK[info.class] end
			parts[#parts + 1] = zone and (ns.GetMapName(zone) .. " (" .. count .. ")") or "no spawns known"
			row.sub:SetText(table.concat(parts, "  -  "))
			row:Show()
		elseif row then
			row:Hide()
		end
	end
	if n == 0 then
		results.none:Show()
		results:SetHeight(32)
	else
		results.none:Hide()
		results:SetHeight(n * ROW_H + 8)
	end
	results:Show()
	paintSelection()
end

local function build()
	if bar or not WorldMapFrame then return end
	local T = ns.Theme
	local host = WorldMapFrame.ScrollContainer or WorldMapFrame
	bar = T.SearchBox(WorldMapFrame, 230, 26, "Find a mob...")
	bar:SetFrameStrata("DIALOG")
	bar:SetPoint("TOPRIGHT", host, "TOPRIGHT", -14, -14)
	-- a gold rim so it reads as part of the map's frame
	T.Edge(bar, "OVERLAY", 3, T.GOLD[1], T.GOLD[2], T.GOLD[3], 0.9, -1)
	local crest = bar:CreateTexture(nil, "OVERLAY")
	crest:SetSize(18, 18)
	crest:SetPoint("RIGHT", bar, "LEFT", -6, 0)
	crest:SetTexture(ns.ICON_PATH .. 8)

	results = CreateFrame("Frame", nil, bar)
	results:SetFrameStrata("DIALOG")
	results:SetWidth(320)
	results:SetPoint("TOPRIGHT", bar, "BOTTOMRIGHT", 0, -4)
	T.Glass(results, "window")
	results.none = T.Text(results, 12, "muted")
	results.none:SetPoint("CENTER")
	results.none:SetText("No mob by that name")
	results:Hide()

	bar:HookScript("OnTextChanged", update)
	bar:HookScript("OnEditFocusGained", update)
	bar:HookScript("OnEditFocusLost", function()
		C_Timer.After(0.2, function()
			if results and not results:IsMouseOver() then hideResults() end
		end)
	end)
	bar:SetScript("OnEnterPressed", function() choose(current[sel]) end)
	bar:SetScript("OnEscapePressed", function(self)
		if results:IsShown() then hideResults() else self:ClearFocus() end
	end)
	bar:SetScript("OnTabPressed", function()
		if #current > 0 then sel = (sel % #current) + 1; paintSelection() end
	end)
	if bar.SetAltArrowKeyMode then bar:SetAltArrowKeyMode(false) end
	bar:SetScript("OnArrowPressed", function(_, key)
		if #current == 0 then return end
		if key == "DOWN" then sel = (sel % #current) + 1
		elseif key == "UP" then sel = ((sel - 2) % #current) + 1 end
		paintSelection()
	end)
end

function ns:UpdateMapSearch()
	if not self.db then return end
	if self.db.settings.mapSearch and WorldMapFrame then
		build()
		if bar then bar:Show() end
	elseif bar then
		bar:ClearFocus()
		bar:Hide()
	end
end

ns:OnChange(function() ns:UpdateMapSearch() end)

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
	ns:UpdateMapSearch()
	if WorldMapFrame then
		WorldMapFrame:HookScript("OnHide", function()
			if bar then bar:ClearFocus(); hideResults() end
		end)
	end
end)

function ns:FocusMapSearch()
	if not WorldMapFrame then return end
	if not WorldMapFrame:IsShown() then
		if InCombatLockdown() then return end
		if ToggleWorldMap then ToggleWorldMap() else ShowUIPanel(WorldMapFrame) end
	end
	self.db.settings.mapSearch = true
	self:UpdateMapSearch()
	if bar then bar:SetFocus() end
end
