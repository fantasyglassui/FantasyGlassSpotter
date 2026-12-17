-- Fantasy Glass Spotter: rare log - every rare you (or your group) have spotted, newest first

local ADDON, ns = ...
local win, area, rows, filterChips = nil, nil, {}, {}
local ROW_H = 38
local filter = "all"   -- "all", "zone", "watched"

local SRC = { marker = "rare marker", nameplate = "nameplate" }

local function srcText(src)
	if not src then return "" end
	local who = src:match("^party:(.+)")
	if who then return "seen by " .. who end
	return SRC[src] or src
end

local function entries()
	local out = {}
	local zone = filter == "zone" and C_Map.GetBestMapForUnit("player")
	for _, e in ipairs(ns.db.rareLog) do
		if filter == "all" or (filter == "zone" and e.m == zone) or (filter == "watched" and ns.db.watchlist[e.id]) then
			out[#out + 1] = e
		end
	end
	return out
end

local function isLive(id)
	for _, e in pairs(ns.liveRares or {}) do if e.id == id then return true end end
	return false
end

local function makeRow(i)
	local T = ns.Theme
	local row = CreateFrame("Button", nil, area.content)
	row:SetHeight(ROW_H)
	row:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
	row:SetPoint("RIGHT", area.content, "RIGHT")
	local hl = row:CreateTexture(nil, "BACKGROUND")
	hl:SetAllPoints()
	T.Gradient(hl, "HORIZONTAL", 0.4, 0.6, 1, 0.25, 0.4, 0.6, 1, 0)
	row:SetHighlightTexture(hl)
	local sep = row:CreateTexture(nil, "BACKGROUND", nil, 1)
	sep:SetPoint("BOTTOMLEFT", 6, 0); sep:SetPoint("BOTTOMRIGHT", -6, 0); sep:SetHeight(1)
	sep:SetColorTexture(T.GOLD_DIM[1], T.GOLD_DIM[2], T.GOLD_DIM[3], 0.25)
	row.icon = row:CreateTexture(nil, "ARTWORK")
	row.icon:SetSize(20, 20)
	row.icon:SetPoint("LEFT", 6, 0)
	row.live = T.Text(row, 10)
	row.live:SetPoint("TOPRIGHT", -8, -5)
	row.live:SetText("|cff8cc8ffLIVE|r")
	row.when = T.Text(row, 11, "muted")
	row.when:SetPoint("RIGHT", -8, -6)
	row.watch = row:CreateTexture(nil, "ARTWORK")
	row.watch:SetSize(14, 14)
	row.watch:SetPoint("RIGHT", row.when, "LEFT", -6, 0)
	row.watch:SetTexture(ns.ICON_PATH .. 1)
	row.name = T.Text(row, 13)
	row.name:SetPoint("TOPLEFT", 34, -4)
	row.name:SetPoint("RIGHT", row.watch, "LEFT", -6, 0)
	row.name:SetJustifyH("LEFT")
	row.name:SetWordWrap(false)
	row.sub = T.Text(row, 11, "muted")
	row.sub:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -3)
	row.sub:SetPoint("RIGHT", row.watch, "LEFT", -6, 0)
	row.sub:SetJustifyH("LEFT")
	row.sub:SetWordWrap(false)
	row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	row:SetScript("OnClick", function(self, button)
		local e = self.entry
		if not e then return end
		if button == "RightButton" then
			ns:WaypointAt(e.m, e.x, e.y, e.name)
		elseif IsShiftKeyDown() then
			ns:ToggleWatch(e.id)
		else
			ns:Preview(e.id, e.m)
			if ns.OpenMap and ns.OpenMap.Present() then
				C_Timer.After(0.1, function() ns.OpenMap.FlyTo(e.m, { { x = e.x, y = e.y } }) end)
			end
		end
	end)
	row:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine("Click: show on the map", 0.4, 0.8, 1)
		GameTooltip:AddLine("Shift-click: watch / unwatch this rare", 0.4, 0.8, 1)
		GameTooltip:AddLine("Right-click: waypoint to where it was seen", 0.4, 0.8, 1)
		GameTooltip:Show()
	end)
	row:SetScript("OnLeave", function() GameTooltip:Hide() end)
	rows[i] = row
	return row
end

local function update()
	if not win or not win:IsShown() then return end
	for _, c in ipairs(filterChips) do c:SetSelected(c.key == filter) end
	local list = entries()
	local now = ns.Now and ns.Now() or time()
	for i, e in ipairs(list) do
		local row = rows[i] or makeRow(i)
		row.entry = e
		local icon = ns.db.tracked[e.id]
		row.icon:SetTexture(ns.ICON_PATH .. (icon or 8))
		local info = ns:MobInfo(e.id)
		local name = (info and info.name) or e.name
		local lvl = info and ns.LevelText(info) or ""
		row.name:SetText("|cffd0d4dc" .. name .. "|r|cff909090" .. lvl .. "|r")
		row.sub:SetText(string.format("%s  %.1f, %.1f  -  %s", ns.GetMapName(e.m), e.x * 100, e.y * 100, srcText(e.src)))
		row.when:SetText(ns.FormatDuration(now - e.t) .. " ago")
		row.watch:SetShown(ns.db.watchlist[e.id] and true or false)
		row.live:SetShown(isLive(e.id))
		row:Show()
	end
	for i = #list + 1, #rows do rows[i]:Hide() end
	area.content:SetHeight(math.max(1, #list * ROW_H))
	area:Update()
	win.empty:SetShown(#list == 0)
	win.count:SetText(#list .. " of " .. #ns.db.rareLog .. " sightings")
end

local function build()
	local T = ns.Theme
	win = T.Window("FantasyGlassSpotterRareLogFrame", 520, 480, "Rare log")
	win:SetFrameStrata("DIALOG")

	local FILTERS = { { "all", "All" }, { "zone", "This zone" }, { "watched", "Watched" } }
	local prev
	for _, f in ipairs(FILTERS) do
		local b = T.Button(win, f[2], 90, 22)
		if prev then b:SetPoint("LEFT", prev, "RIGHT", 6, 0) else b:SetPoint("TOPLEFT", 14, -46) end
		b.key = f[1]
		b:SetScript("OnClick", function() filter = f[1]; update() end)
		filterChips[#filterChips + 1] = b
		prev = b
	end
	local clear = T.Button(win, "Clear log", 90, 22)
	clear:SetPoint("TOPRIGHT", -14, -46)
	clear:SetScript("OnClick", function() StaticPopup_Show("FANTASYGLASSSPOTTER_CLEAR_RARELOG") end)

	local box = CreateFrame("Frame", nil, win)
	box:SetPoint("TOPLEFT", 12, -76)
	box:SetPoint("BOTTOMRIGHT", -12, 34)
	T.Glass(box, "inset")
	area = T.Scroll(box, 520 - 24 - 20, ROW_H * 2)
	area.scroll:SetPoint("TOPLEFT", 4, -4)
	area.scroll:SetPoint("BOTTOMRIGHT", -14, 4)

	win.empty = T.Text(box, 12, "muted")
	win.empty:SetPoint("CENTER")
	win.empty:SetWidth(380)
	win.empty:SetText("No rares here yet. Rares you see, by their minimap marker or nameplate, and rares your group shares will be listed here.")
	win.count = T.Text(win, 11, "muted")
	win.count:SetPoint("BOTTOMLEFT", 16, 12)
	local hint = T.Text(win, 11, "muted")
	hint:SetPoint("BOTTOMRIGHT", -16, 12)
	hint:SetText("|cff8cc8ffLIVE|r = its marker is up now")

	win:SetScript("OnShow", update)
	win:Hide()
end

StaticPopupDialogs["FANTASYGLASSSPOTTER_CLEAR_RARELOG"] = {
	text = "Clear the rare log?",
	button1 = YES or "Yes",
	button2 = NO or "No",
	OnAccept = function() wipe(ns.db.rareLog); ns:Notify() end,
	timeout = 0,
	whileDead = true,
	hideOnEscape = true,
}

function ns:ToggleRareLog()
	if not win then build() end
	win:SetShown(not win:IsShown())
end

local pending = false
ns:OnChange(function()
	if not win or not win:IsShown() or pending then return end
	pending = true
	C_Timer.After(0.5, function() pending = false; update() end)
end)

-- keep the "x ago" times and LIVE tags fresh
local ticker = CreateFrame("Frame")
local acc = 0
ticker:SetScript("OnUpdate", function(_, elapsed)
	acc = acc + elapsed
	if acc < 5 then return end
	acc = 0
	if win and win:IsShown() then update() end
end)
