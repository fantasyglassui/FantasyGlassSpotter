-- Fantasy Glass Spotter: glass search bar on the world map (works with Blizzard's map and OpenMap)
-- Type a mob's name, pick it, and the map jumps (or with OpenMap, glides) to its spawns.

local ADDON, ns = ...
local L = ns.L
local bar, results
local rows = {}
local MAX_RESULTS = 8
local ROW_H = 40
local current = {}   -- npcIDs shown
local sel = 1

local RANK = { elite = L["Elite"], rareelite = L["Rare Elite"], rare = L["Rare"], worldboss = L["Boss"] }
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
	if button == "RightButton" then
		ns:MobMenu(id)
		return
	end
	if IsShiftKeyDown() then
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
	T.RowStyle(row)
	row.icon = row:CreateTexture(nil, "ARTWORK")
	row.icon:SetSize(18, 18)
	row.icon:SetPoint("LEFT", 9, 0)
	row.mk = CreateFrame("Frame", nil, row)
	row.mk:SetSize(22, 22)
	row.mk:SetPoint("LEFT", 7, 0)
	row.name = T.Text(row, 13, "medium")
	row.name:SetPoint("TOPLEFT", 38, -5)
	row.name:SetPoint("RIGHT", -6, 0)
	row.name:SetJustifyH("LEFT")
	row.name:SetWordWrap(false)
	row.sub = T.Text(row, 11, "faint")
	row.sub:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -2)
	row.sub:SetPoint("RIGHT", -6, 0)
	row.sub:SetJustifyH("LEFT")
	row.sub:SetWordWrap(false)
	row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	row:SetScript("OnClick", function(self, button) choose(self.npcID, button) end)
	row:SetScript("OnEnter", function(self)
		sel = i; paintSelection()
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine(L["Click: show on the map"], 0.4, 0.8, 1)
		GameTooltip:AddLine(L["Shift-click: track / untrack  -  Right-click: more"], 0.4, 0.8, 1)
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
			row.icon:Show(); row.mk:Hide()
			row.name:SetText((ns.ItemColoredName and ns.ItemColoredName(id.item) or ns:ItemName(id.item)) .. "  " .. ns.Hex("faint") .. L["(item)|r"])
			row.sub:SetText(L["Dropped by "] .. #ns:DroppersOf(id.item) .. L[" mobs - click to show them all"])
			row:Show()
		elseif id then
			row = row or makeRow(i)
			local info = ns:MobInfo(id)
			row.npcID = id
			ns.PinArt.Mob(row.mk, 22, ns.db.tracked[id], info.class)
			row.mk:Show(); row.icon:Hide()
			local c = info.friendly and "88cc88" or RANK_COLOR[info.class]
			row.name:SetText(c and ("|cff" .. c .. info.name .. "|r") or info.name)
			local zone, count = bestZone(id)
			local parts = {}
			if info.minLevel then
				parts[#parts + 1] = L["Lv "] .. (info.minLevel == info.maxLevel and info.minLevel or (info.minLevel .. "-" .. info.maxLevel))
			end
			if RANK[info.class] then parts[#parts + 1] = RANK[info.class] end
			parts[#parts + 1] = zone and (ns.GetMapName(zone) .. " (" .. count .. ")") or L["no spawns known"]
			row.sub:SetText(table.concat(parts, "  \194\183  "))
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
		results:SetHeight(n * ROW_H + 10)
	end
	results:Show()
	paintSelection()
end

-- The search lives in a small button on the map (by default under the map's own buttons, top left).
-- Clicking it opens the bar beside it; the bar folds away again when you leave it empty. Drag the
-- button to put it anywhere on the map: its place is saved. Right-click puts it back.
local btn
local DEFAULT_POS = { x = 14, y = -150 } -- from the map's top left

local function host()
	local sc = WorldMapFrame.ScrollContainer
	return type(sc) == "table" and sc or WorldMapFrame
end

-- the bar and its results open toward the middle of the map, so they never run off its edge
local function placeBar()
	if not (btn and bar) then return end
	local h = host()
	local hx, hy = h:GetCenter()
	local bx, by = btn:GetCenter()
	local right = not (hx and bx) or bx <= hx
	local down = not (hy and by) or by >= hy
	bar:ClearAllPoints()
	if right then bar:SetPoint("LEFT", btn, "RIGHT", 6, 0) else bar:SetPoint("RIGHT", btn, "LEFT", -6, 0) end
	results:ClearAllPoints()
	local v, ov = down and "TOP" or "BOTTOM", down and "BOTTOM" or "TOP"
	local side = right and "LEFT" or "RIGHT"
	results:SetPoint(v .. side, bar, ov .. side, 0, down and -4 or 4)
end

local function placeButton()
	local pos = ns.db.settings.mapSearchPos or DEFAULT_POS
	btn:ClearAllPoints()
	btn:SetPoint("TOPLEFT", host(), "TOPLEFT", pos.x, pos.y)
	placeBar()
end

local function expand()
	placeBar()
	bar:Show()
	bar:SetFocus()
end

local function collapse()
	if not bar then return end
	bar:ClearFocus()
	hideResults()
	bar:Hide()
end

local function build()
	if bar or not WorldMapFrame then return end
	local T = ns.Theme

	btn = CreateFrame("Button", "FantasyGlassSpotterMapSearchButton", WorldMapFrame)
	btn:SetSize(28, 28)
	btn:SetFrameStrata("HIGH")
	btn:SetClampedToScreen(true)
	T.Glass(btn, "window")
	local icon = T.Icon(btn, "search", 15, "dim", "OVERLAY")
	icon:SetPoint("CENTER")
	btn.icon = icon
	btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	btn:RegisterForDrag("LeftButton")
	btn:SetMovable(true)
	btn:SetScript("OnClick", function(_, button)
		if button == "RightButton" then
			ns.db.settings.mapSearchPos = nil
			placeButton()
			return
		end
		if bar:IsShown() then collapse() else expand() end
	end)
	btn:SetScript("OnDragStart", function(self) collapse(); self:StartMoving() end)
	btn:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local h = host()
		local l, t = self:GetLeft(), self:GetTop()
		local hl, ht = h:GetLeft(), h:GetTop()
		if l and hl then
			local s = self:GetEffectiveScale() / h:GetEffectiveScale()
			ns.db.settings.mapSearchPos = { x = math.floor(l * s - hl + 0.5), y = math.floor(t * s - ht + 0.5) }
		end
		placeButton()
	end)
	btn:SetScript("OnEnter", function(self)
		icon:SetVertexColor(T.C("text"))
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Find a mob or an item"])
		GameTooltip:AddLine(L["Click: search  -  Drag: move  -  Right-click: put back"], 0.8, 0.8, 0.8)
		GameTooltip:Show()
	end)
	btn:SetScript("OnLeave", function() icon:SetVertexColor(T.C("dim")); GameTooltip:Hide() end)

	bar = T.SearchBox(btn, 240, 30, L["Find a mob..."])
	bar:SetFrameStrata("DIALOG")
	-- a solid backing so it reads over map art
	local back = T.Slice(bar:CreateTexture(nil, "BACKGROUND", nil, -6), "r6")
	back:SetPoint("TOPLEFT", -1, 1); back:SetPoint("BOTTOMRIGHT", 1, -1)
	T.Paint(back, function(t, P) t:SetVertexColor(P.bg[1], P.bg[2], P.bg[3], 0.96) end)

	results = CreateFrame("Frame", nil, bar)
	results:SetFrameStrata("DIALOG")
	results:SetWidth(320)
	T.Glass(results, "window")
	results.none = T.Text(results, 12, "muted")
	results.none:SetPoint("CENTER")
	results.none:SetText(L["No mob by that name"])
	results:Hide()
	bar:Hide()
	placeButton()

	bar:HookScript("OnTextChanged", update)
	bar:HookScript("OnEditFocusGained", update)
	bar:HookScript("OnEditFocusLost", function()
		C_Timer.After(0.2, function()
			if results and not results:IsMouseOver() then
				hideResults()
				-- an empty bar folds back into its button
				if bar and bar:GetText() == "" and not bar:HasFocus() then bar:Hide() end
			end
		end)
	end)
	bar:SetScript("OnEnterPressed", function() choose(current[sel]) end)
	bar:SetScript("OnEscapePressed", function(self)
		if results:IsShown() then hideResults() else collapse() end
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
		if btn then btn:Show() end
	elseif btn then
		collapse()
		btn:Hide()
	end
end

ns:OnChange(function() ns:UpdateMapSearch() end)

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
	ns:UpdateMapSearch()
	if WorldMapFrame then
		WorldMapFrame:HookScript("OnHide", function()
			if bar and bar:GetText() == "" then collapse() elseif bar then bar:ClearFocus(); hideResults() end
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
	if bar then expand() end
end
