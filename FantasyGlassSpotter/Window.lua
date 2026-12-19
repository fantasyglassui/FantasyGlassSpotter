-- Fantasy Glass Spotter: main window
-- Sidebar tabs (Tracked / This Zone / Zones / Search / Settings), a list, and a
-- detail panel with a small zone map showing the selected mob's spawns and routes.

local ADDON, ns = ...
local L = ns.L

local W, H = 700, 620
local MIN_W, MIN_H, MAX_W, MAX_H = 700, 620, 1400, 1000
local SIDEBAR = 112
local LIST_W = 270
local ROW_H = 20
local MAX_ROWS = 400
local PREVIEW_W, PREVIEW_H = 252, 168

local win, mid, det, settingsPanel, listObj
local tabButtons = {}
local state = {
	tab = nil, zone = nil, selected = nil, mapList = nil, mapIdx = 1,
	searchMode = "mobs", item = nil,
}

local RANK_COLOR = { elite = "f2c76b", rareelite = "9fc4ff", rare = "d0d4dc", worldboss = "ff9a4a" }
local RANK_LABEL = { elite = L["Elite"], rareelite = L["Rare Elite"], rare = L["Rare"], worldboss = L["Boss"] }

function ns.LevelText(info)
	if not info or not info.minLevel then return "" end
	if info.minLevel == info.maxLevel then return " [" .. info.minLevel .. "]" end
	return " [" .. info.minLevel .. "-" .. info.maxLevel .. "]"
end

-- a small icon before a mob's name: rare, elite, boss or friendly (the colors say the same)
local RANK_ICON = {
	elite = { "Interface\\Tooltips\\EliteNameplateIcon", 1, 0.82, 0.3 },
	rareelite = { "Interface\\Tooltips\\EliteNameplateIcon", 0.62, 0.77, 1 },
	rare = { "Interface\\Tooltips\\EliteNameplateIcon", 0.82, 0.83, 0.86 },
	worldboss = { "Interface\\TargetingFrame\\UI-TargetingFrame-Skull", 1, 0.6, 0.3 },
}
local FRIENDLY_ICON = { "Interface\\COMMON\\Indicator-Green", 1, 1, 1 }
local function rankIcon(info)
	if info.friendly then return FRIENDLY_ICON end
	return RANK_ICON[info.class]
end

local function coloredName(info)
	local c = info.friendly and "88cc88" or RANK_COLOR[info.class]
	return c and ("|cff" .. c .. info.name .. "|r") or info.name
end

---------------------------------------------------------------------------
-- Items (loot) display helpers
---------------------------------------------------------------------------
local function itemIcon(itemID)
	if C_Item and C_Item.GetItemIconByID then
		local ok, icon = pcall(C_Item.GetItemIconByID, itemID)
		if ok and icon then return icon end
	end
	if GetItemIcon then
		local ok, icon = pcall(GetItemIcon, itemID)
		if ok and icon then return icon end
	end
	return "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function itemColoredName(itemID)
	local name = ns:ItemName(itemID) or (L["Item "] .. itemID)
	local q
	if C_Item and C_Item.GetItemQualityByID then
		local ok, v = pcall(C_Item.GetItemQualityByID, itemID)
		if ok then q = v end
	end
	local c = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
	if c and c.hex then return c.hex .. name .. "|r" end
	return name
end
ns.ItemColoredName = itemColoredName
ns.ItemIcon = itemIcon

---------------------------------------------------------------------------
-- Zone index (which mobs spawn on which map)
---------------------------------------------------------------------------
local mapIndex
local function buildIndex()
	mapIndex = {}
	if not ns:EnsureData() then return end
	for id, b in pairs(ns.bundled) do
		for m in pairs(b[7]) do
			local t = mapIndex[m]
			if not t then t = {}; mapIndex[m] = t end
			t[#t + 1] = id
		end
	end
end

function ns:MobsOnMap(mapID)
	if not mapIndex then buildIndex() end
	local out, seen = {}, {}
	if self.db.settings.bundled then
		for _, id in ipairs(mapIndex[mapID] or {}) do seen[id] = true; out[#out + 1] = id end
	end
	for id, mob in pairs(self.db.mobs) do
		if mob.maps[mapID] and not seen[id] then seen[id] = true; out[#out + 1] = id end
	end
	return out
end

function ns:ZonesWithMobs()
	if not mapIndex then buildIndex() end
	local maps = {}
	if self.db.settings.bundled then for m in pairs(mapIndex) do maps[m] = true end end
	for _, mob in pairs(self.db.mobs) do for m in pairs(mob.maps) do maps[m] = true end end
	local out = {}
	for m in pairs(maps) do out[#out + 1] = { mapID = m, name = ns.GetMapName(m), count = #self:MobsOnMap(m) } end
	table.sort(out, function(a, b) return a.name < b.name end)
	return out
end

local function isFriendly(id)
	local b = ns.bundled and ns.bundled[id]
	return b and b[5] ~= nil
end

-- list filters (chips under the list)
local function passFilters(id, info)
	if ns.db.tracked[id] then return true end
	local s = ns.db.settings
	local f = s.filters
	if s.hideFriendly and isFriendly(id) then return false end
	if f.rare and not ns:IsRareClass(info.class) then return false end
	if f.elite and not (info.class == "elite" or info.class == "rareelite" or info.class == "worldboss") then return false end
	if f.level and info.minLevel then
		local pl = UnitLevel("player") or 1
		if (info.maxLevel or info.minLevel) < pl - 6 or info.minLevel > pl + 4 then return false end
	end
	return true
end

---------------------------------------------------------------------------
-- Scrolling list widget
---------------------------------------------------------------------------
local function createList(parent)
	local T = ns.Theme
	local area = T.Scroll(parent, LIST_W - 22, ROW_H * 3)
	local content = area.content
	local rows = {}
	local obj = { scroll = area.scroll, area = area }

	local function makeRow(i)
		local row = CreateFrame("Button", nil, content)
		row:SetHeight(ROW_H)
		row:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
		row:SetPoint("RIGHT", content, "RIGHT")
		T.RowStyle(row)
		row.icon = row:CreateTexture(nil, "ARTWORK")
		row.icon:SetSize(14, 14)
		row.icon:SetPoint("LEFT", 4, 0)
		-- the track pin: one click tracks or stops tracking (filled when tracked)
		local pin = CreateFrame("Button", nil, row)
		pin:SetSize(18, 18)
		pin:SetPoint("RIGHT", -2, 0)
		pin.tex = pin:CreateTexture(nil, "ARTWORK")
		pin.tex:SetSize(14, 14)
		pin.tex:SetPoint("CENTER")
		pin:SetScript("OnClick", function()
			local it = row.item
			if it and it.npcID then ns:ToggleTrack(it.npcID) end
		end)
		pin:SetScript("OnEnter", function(self)
			local it = row.item
			if not (it and it.npcID) then return end
			if not ns.db.tracked[it.npcID] then self.tex:SetAlpha(0.8) end
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:AddLine(ns.db.tracked[it.npcID] and L["Stop tracking"] or L["Track: pins on your maps and an alert when it's near"], 1, 1, 1, true)
			GameTooltip:Show()
		end)
		pin:SetScript("OnLeave", function(self)
			local it = row.item
			if it and it.npcID and not ns.db.tracked[it.npcID] then self.tex:SetAlpha(0.28) end
			GameTooltip:Hide()
		end)
		row.pin = pin
		row.right = T.Text(row, 11, "num-dim")
		row.right:SetPoint("RIGHT", pin, "LEFT", -2, 0)
		row.text = T.Text(row, 12)
		row.text:SetPoint("LEFT", 22, 0)
		row.text:SetPoint("RIGHT", row.right, "LEFT", -4, 0)
		row.text:SetJustifyH("LEFT")
		row.text:SetWordWrap(false)
		row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		row:SetScript("OnClick", function(self, button)
			if self.item and self.item.onClick then self.item.onClick(button) end
		end)
		row:SetScript("OnEnter", function(self)
			local it = self.item
			if not it then return end
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			if it.itemID and GameTooltip.SetItemByID then
				pcall(GameTooltip.SetItemByID, GameTooltip, it.itemID)
				GameTooltip:AddLine(" ")
				GameTooltip:AddLine(L["Click: show the mobs that drop it"], 0.4, 0.8, 1)
				GameTooltip:Show()
				return
			end
			if not it.tooltip then GameTooltip:Hide(); return end
			for _, line in ipairs(it.tooltip) do GameTooltip:AddLine(line[1], line[2], line[3], line[4], true) end
			GameTooltip:Show()
		end)
		row:SetScript("OnLeave", function() GameTooltip:Hide() end)
		rows[i] = row
		return row
	end

	function obj:SetItems(items, resetScroll)
		local n = math.min(#items, MAX_ROWS)
		for i = 1, n do
			local it = items[i]
			local row = rows[i] or makeRow(i)
			row.item = it
			if it.icon then
				row.icon:SetTexture(it.icon)
				row.icon:SetAlpha(it.iconAlpha or 1)
				row.icon:SetVertexColor(it.iconR or 1, it.iconG or 1, it.iconB or 1)
				row.icon:Show()
			else
				row.icon:Hide()
			end
			row.text:SetText(it.text or "")
			row.right:SetText(it.right or "")
			if it.npcID then
				local icon = ns.db.tracked[it.npcID]
				row.pin.tex:SetTexture(ns.ICON_PATH .. (icon or 8))
				row.pin.tex:SetDesaturated(not icon)
				row.pin.tex:SetAlpha(icon and 1 or 0.28)
				row.pin:Show()
			else
				row.pin:Hide()
			end
			local sel = it.selected and true or false
			row.sel:SetShown(sel)
			row.bar:SetShown(sel)
			row:SetEnabled(it.onClick ~= nil)
			row:Show()
		end
		for i = n + 1, #rows do rows[i]:Hide() end
		content:SetHeight(math.max(1, n * ROW_H))
		area:Update(resetScroll)
	end
	return obj
end

---------------------------------------------------------------------------
-- Detail panel
---------------------------------------------------------------------------
local tiles, dots = {}, {}
-- the preview shows the part of the map around the spawns: view.z is the zoom, ox/oy the top-left corner
local view = { ox = 0, oy = 0, z = 1 }
local function vx(x) return (x - view.ox) * view.z * PREVIEW_W end
local function vy(y) return (y - view.oy) * view.z * PREVIEW_H end
-- zooms (up to 4x) so the points fill most of the preview, never past the map's edges
local function fitView(pts)
	view.ox, view.oy, view.z = 0, 0, 1
	if not pts or #pts == 0 then return end
	local x0, y0, x1, y1 = 1, 1, 0, 0
	for _, p in ipairs(pts) do
		if p.x < x0 then x0 = p.x end
		if p.x > x1 then x1 = p.x end
		if p.y < y0 then y0 = p.y end
		if p.y > y1 then y1 = p.y end
	end
	local z = math.max(1, math.min(4, 0.75 / math.max(x1 - x0, y1 - y0, 0.04)))
	if z < 1.25 then return end
	local function corner(c) return math.max(0, math.min(1 - 1 / z, c - 0.5 / z)) end
	view.z, view.ox, view.oy = z, corner((x0 + x1) / 2), corner((y0 + y1) / 2)
end

local function paintTiles(mapID)
	local pv = det.preview
	for _, t in ipairs(tiles) do t:Hide() end
	for _, d in ipairs(dots) do d:Hide() end
	pv.player:Hide()
	pv.noArt:Hide()
	if rawget(pv, "lines") then pv.lines:Begin() end
	local okL, layers = pcall(C_Map.GetMapArtLayers, mapID)
	local okT, textures = pcall(C_Map.GetMapArtLayerTextures, mapID, 1)
	local L = okL and layers and layers[1]
	if L and okT and textures and #textures > 0 and L.tileWidth and L.tileWidth > 0 then
		local cols = math.ceil(L.layerWidth / L.tileWidth)
		local tw = PREVIEW_W * view.z * L.tileWidth / L.layerWidth
		local th = PREVIEW_H * view.z * L.tileHeight / L.layerHeight
		local dx, dy = view.ox * view.z * PREVIEW_W, view.oy * view.z * PREVIEW_H
		for i, fileID in ipairs(textures) do
			local t = tiles[i]
			if not t then t = pv.canvas:CreateTexture(nil, "BACKGROUND"); tiles[i] = t end
			local c, r = (i - 1) % cols, math.floor((i - 1) / cols)
			t:SetTexture(fileID)
			t:SetSize(tw, th)
			t:ClearAllPoints()
			t:SetPoint("TOPLEFT", pv.canvas, "TOPLEFT", c * tw - dx, -(r * th - dy))
			t:Show()
		end
	else
		pv.noArt:Show()
	end
end

local function paintDot(i, x, y, texture, sz, alpha)
	local pv = det.preview
	local d = dots[i]
	if not d then d = pv.canvas:CreateTexture(nil, "OVERLAY", nil, 5); dots[i] = d end
	d:SetTexture(texture)
	d:SetSize(sz, sz)
	d:SetAlpha(alpha or 1)
	d:ClearAllPoints()
	d:SetPoint("CENTER", pv.canvas, "TOPLEFT", vx(x), -vy(y))
	d:Show()
end

local function paintPlayer(mapID)
	local pv = det.preview
	local pm, px, py = ns.PlayerMapPos()
	if pm == mapID then
		pv.player:ClearAllPoints()
		pv.player:SetPoint("CENTER", pv.canvas, "TOPLEFT", vx(px), -vy(py))
		pv.player:Show()
	end
end

local function drawPreview(npcID, mapID)
	local pv = det.preview
	local pts = ns:PointsFor(npcID, mapID)
	fitView(pts)
	paintTiles(mapID)
	-- patrol routes
	if not rawget(pv, "lines") then pv.lines = ns.Lines.New(pv.canvas, "OVERLAY") end
	pv.lines:Begin()
	ns.Lines.DrawRoutes(pv.lines, pv.canvas, npcID, function(src, x, y)
		if src == mapID then return vx(x), vy(y) end
	end, 1.5, 0.9)
	-- spawn dots (dim ones that are probably still dead)
	local icon = ns.ICON_PATH .. (ns.db.tracked[npcID] or 8)
	for i = 1, math.min(#pts, 300) do
		local p = pts[i]
		local a = p.db and 0.85 or 1
		if ns.PointStatus then
			local _, down = ns:PointStatus(npcID, mapID, p.x, p.y)
			if down then a = 0.3 end
		end
		paintDot(i, p.x, p.y, icon, p.db and 9 or 12, a)
	end
	paintPlayer(mapID)
	pv.zoom:SetText(view.z > 1 and string.format("%.1fx", view.z) or "")
end

local function drawNodePreview(name, mapID)
	local pts = ns:NodePoints(name, mapID)
	fitView(pts)
	paintTiles(mapID)
	local icon = ns:NodeIcon(name)
	for i = 1, math.min(#pts, 400) do paintDot(i, pts[i].x, pts[i].y, icon, 8, 1) end
	paintPlayer(mapID)
	det.preview.zoom:SetText(view.z > 1 and string.format("%.1fx", view.z) or "")
end

-- zone list for the detail panel's < > switcher: { {mapID, count}, ... } most first
local function sortedMaps(counts)
	local maps = {}
	for m, n in pairs(counts) do maps[#maps + 1] = { m, n } end
	table.sort(maps, function(a, b) return a[2] > b[2] end)
	return maps
end

local function applyMapList(maps)
	state.mapList = maps
	if state.preferMap then
		for i, m in ipairs(maps) do if m[1] == state.preferMap then state.mapIdx = i end end
		state.preferMap = nil
	end
	if state.mapIdx > #maps then state.mapIdx = 1 end
	if #maps > 0 then
		local m = maps[state.mapIdx]
		det.zone:SetText(ns.GetMapName(m[1]) .. "  " .. ns.Hex("faint") .. "(" .. m[2] .. (#maps > 1 and (L[", zone "] .. state.mapIdx .. "/" .. #maps) or "") .. ")|r")
		det.prev:SetEnabled(#maps > 1)
		det.next:SetEnabled(#maps > 1)
		det.preview:Show()
		return m[1]
	end
	det.zone:SetText(ns.Hex("faint") .. L["No spawn points known yet|r"])
	det.prev:Disable(); det.next:Disable()
	det.preview:Hide()
end

local function updateNodeDetail()
	local name = state.nodeSel
	local d = name and ns:NodeData(name)
	det.content:SetShown(d ~= nil)
	det.empty:SetShown(d == nil)
	if not d then
		det.empty:SetText(L["Click a herb, ore or chest type to show it on your maps.\n\nRight-click one for a waypoint or a farming route."])
		return
	end
	det.name:SetText("|T" .. ns:NodeIcon(name) .. ":0|t " .. ns.Hex("accent") .. name .. "|r")
	det.sub:SetText(ns.NODE_KIND_LABEL[d[1]] or "")
	det.level:SetText(ns:NodeSkillText(name))
	local zones = 0
	for _ in pairs(d[4]) do zones = zones + 1 end
	det.counts:SetText(string.format(L["%d nodes in %d zone%s  -  %s"], ns:NodeCount(name), zones, zones == 1 and "" or "s",
		ns:NodeShown(name) and ns.Hex("good") .. L["shown on your maps|r"] or ns.Hex("faint") .. "hidden|r"))
	local _, _, _, dist = ns:NearestNode(name)
	det.timers:SetText(dist and (L["Nearest: "] .. math.floor(dist + 0.5) .. L[" yards"]) or ns.Hex("faint") .. L["None in your zone|r"])
	det.drops:SetText(ns.Hex("faint") .. L["Classic positions; Forever-only nodes may be missing|r"])
	det.dropIDs = nil
	local counts = {}
	for m in pairs(d[4]) do counts[m] = ns:NodeCount(name, m) end
	local mapID = applyMapList(sortedMaps(counts))
	if mapID then drawNodePreview(name, mapID) end
	det.track:SetText(ns:NodeShown(name) and L["Hide from maps"] or L["Show on maps"])
	det.showMap:SetShown(mapID ~= nil)
	det.way:SetShown(dist ~= nil)
	det.route:SetShown(mapID ~= nil)
	det.watch:Hide()
	det.forget:Hide()
	det.more:Show()
	det:PlaceActions()
end

local function updateDetail()
	if state.tab == "gathering" then return updateNodeDetail() end
	det.empty:SetText(L["Select a mob to see where it spawns.\n\nThe pin at the end of a row tracks it; right-click a row for more."])
	local id = state.selected
	local info = id and ns:MobInfo(id)
	det.content:SetShown(info ~= nil)
	det.empty:SetShown(info == nil)
	if not info then return end

	det.name:SetText(coloredName(info))
	det.sub:SetText(info.subName and ("<" .. info.subName .. ">") or "")
	local lvl = info.minLevel and (L["Level "] .. ns.LevelText(info):gsub("[%[%] ]", "")) or L["Level ?"]
	local rank = RANK_LABEL[info.class]
	det.level:SetText(lvl .. (rank and ("  " .. rank) or "") .. (info.friendly and "  " .. ns.Hex("good") .. L["Friendly|r"] or "") .. "   " .. ns.Hex("faint") .. L["ID "] .. id .. "|r")
	local points, sightings, _, mine, fromDB = ns:MobStats(id)
	det.counts:SetText(string.format(L["%d spawn points  "] .. ns.Hex("good") .. L["%d yours|r (%d sightings)  "] .. ns.Hex("accent") .. L["%d database|r"], points, mine, sightings, fromDB))
	local timers = ns.TimerSummary and ns:TimerSummary(id)
	local routes = ns:RoutesFor(id)
	det.timers:SetText((timers or ns.Hex("faint") .. L["No kills recorded yet|r"]) .. (routes and "  " .. ns.Hex("accent") .. L["- patrols|r"] or ""))

	-- what it drops (and what skinning it gives); one line, so fewer drops when it's skinnable
	local drops = ns:DropsOf(id)
	local skins = ns:SkinsOf(id)
	det.dropIDs = drops
	local shown = #skins > 0 and 2 or 3
	local text
	if #drops > 0 then
		local names = {}
		for i = 1, math.min(shown, #drops) do
			local chance, _, kills = ns:DropRate(drops[i], id)
			names[i] = itemColoredName(drops[i]) .. (chance and (ns.Hex("faint") .. " " .. ns.ChanceText(chance, kills) .. "|r") or "")
		end
		text = L["Drops: "] .. table.concat(names, ", ") .. (#drops > shown and ("  " .. ns.Hex("faint") .. "+" .. (#drops - shown) .. L[" more|r"]) or "")
	else
		text = ns.Hex("faint") .. L["No known drops|r"]
	end
	if #skins > 0 then
		text = text .. "   " .. L["Skinning: "] .. itemColoredName(skins[1][1]) .. ns.Hex("faint") .. " " .. ns.ChanceText(skins[1][2], skins[1][3]) .. "|r"
	end
	det.drops:SetText(text)

	-- maps this mob is on, most points first
	local counts = {}
	for m in pairs(ns:MapsFor(id)) do counts[m] = #ns:PointsFor(id, m) end
	local maps = sortedMaps(counts)
	local mapID = applyMapList(maps)
	if mapID then drawPreview(id, mapID) end

	local tracked = ns.db.tracked[id]
	det.track:SetText(tracked and ("|T" .. ns.ICON_PATH .. tracked .. ":0|t " .. L["Tracking - click to stop"]) or L["Track"])
	-- only the actions that apply
	local spots = #maps > 0
	det.showMap:SetShown(spots)
	det.way:SetShown(spots)
	det.route:SetShown(spots)
	local watched = ns.db.watchlist[id]
	det.watch:SetShown((ns:IsRareClass(info.class) or watched) and true or false)
	det.watch.img:SetDesaturated(not watched)
	det.forget:SetShown(ns.db.mobs[id] ~= nil)
	det.more:Show()
	det:PlaceActions()
end

local function selectMob(id, preferMap)
	state.selected = id
	state.mapIdx = 1
	state.preferMap = preferMap
end

---------------------------------------------------------------------------
-- List contents per tab
---------------------------------------------------------------------------
local Refresh, rememberSearch

local ROW_TIP = {
	{ L["Click: show details"], 0.4, 0.8, 1 },
	{ L["Pin at the end of the row: track / stop tracking"], 0.4, 0.8, 1 },
	{ L["Right-click: everything you can do with it"], 0.4, 0.8, 1 },
}

local function mobItem(id, mapID, filtered)
	local info = ns:MobInfo(id)
	if not info then return nil end
	if filtered and not passFilters(id, info) then return nil end
	local right
	if mapID then
		right = tostring(#ns:PointsFor(id, mapID))
	else
		right = tostring((ns:MobStats(id)))
	end
	return {
		text = coloredName(info) .. ns.Hex("faint") .. ns.LevelText(info) .. "|r",
		right = right,
		icon = rankIcon(info) and rankIcon(info)[1] or nil,
		iconR = rankIcon(info) and rankIcon(info)[2], iconG = rankIcon(info) and rankIcon(info)[3], iconB = rankIcon(info) and rankIcon(info)[4],
		npcID = id,
		mapID = mapID,
		selected = state.selected == id,
		tooltip = ROW_TIP,
		onClick = function(button)
			if button == "RightButton" then
				ns:MobMenu(id, mapID)
			elseif IsShiftKeyDown() then
				ns:ToggleTrack(id)
			else
				selectMob(id, mapID)
				-- the details need the full window
				if ns.db.settings.compact then ns:SetCompact(false) else Refresh() end
			end
		end,
		sortLevel = info.minLevel or 0,
		sortName = info.name,
	}
end

local function mobItems(ids, mapID, filtered)
	local items = {}
	for _, id in ipairs(ids) do
		local it = mobItem(id, mapID, filtered)
		if it then items[#items + 1] = it end
		if #items >= MAX_ROWS then break end
	end
	return items
end

local function byLevel(a, b)
	if a.sortLevel ~= b.sortLevel then return a.sortLevel < b.sortLevel end
	return a.sortName < b.sortName
end

local function message(text)
	return { { text = ns.Hex("faint") .. text .. "|r" } }
end

-- the best places to farm (Farm.lua), or where to farm one item
-- the best zones to gather herbs or ore you can pick
local function gatherItems()
	mid.header:SetText(L["Best places to gather"])
	local spots = ns:BestGatherSpots()
	if #spots == 0 then
		return message(L["Nothing to rank yet: no herbs or ore you can gather have prices. Scan the Auction House, or learn Herbalism or Mining."])
	end
	local items = {}
	for _, sp in ipairs(spots) do
		local d = ns.nodes[sp.names[1]]
		local names = #sp.names <= 3 and table.concat(sp.names, ", ") or string.format(L["%s + %d more"], table.concat({ sp.names[1], sp.names[2] }, ", "), #sp.names - 2)
		items[#items + 1] = {
			text = ns.GetMapName(sp.mapID) .. ns.Hex("faint") .. "  " .. (sp.kind == "herb" and L["Herbs"] or L["Ore"]) .. "|r",
			icon = ns:NodeIcon(sp.names[1]),
			right = ns.MoneyShort(sp.gold),
			tooltip = {
				{ names, 1, 1, 1 },
				{ string.format(L["~%s an hour (an estimate)"], ns.MoneyText(sp.gold, true)), 1, 0.85, 0.4 },
				{ string.format(L["%d spots, ~%d nodes an hour on a %d yard loop"], sp.spots, math.floor(sp.perHour + 0.5), math.floor(sp.lap / 10 + 0.5) * 10), 0.85, 0.85, 0.85 },
				{ L["Click: show them and start a route through them"], 0.4, 0.8, 1 },
			},
			onClick = function()
				ns:RouteForNodes(sp.names, sp.mapID)
				Refresh()
			end,
		}
	end
	return items
end

local function farmItems()
	if state.farmMode == "gather" and not state.farmItem then return gatherItems() end
	local item = state.farmItem
	local level = UnitLevel and UnitLevel("player") or 1
	mid.header:SetText(item and string.format(L["Where to farm %s"], ns:ItemName(item) or (L["Item "] .. item))
		or string.format(L["Best places to farm at level %d"], level))
	local spots = ns:BestFarmSpots(item)
	if #spots == 0 then
		return message(item and L["No mob at your level has a drop chance counted for this item yet."]
			or L["Nothing to rank yet: no mobs around your level have drops counted by players."])
	end
	local items = {}
	if not item and not ns:MarketScanInfo() and ns.db.settings.priceSource ~= "vendor" then
		items[1] = { text = ns.Hex("warn") .. L["Vendor prices until you scan the Auction House"] .. "|r" }
	end
	for _, sp in ipairs(spots) do
		local it = mobItem(sp.npcID, sp.mapID)
		if it then
			local info = ns:MobInfo(sp.npcID)
			it.text = it.text .. ns.Hex("faint") .. "  " .. ns.GetMapName(sp.mapID) .. "|r"
			it.right = item and string.format("%.1f", sp.value) or ns.MoneyShort(sp.gold)
			local tip = {}
			if item then
				tip[#tip + 1] = { string.format(L["~%.1f an hour"], sp.value), 1, 0.85, 0.4 }
			end
			tip[#tip + 1] = { string.format(L["~%s an hour (an estimate)"], ns.MoneyText(sp.gold, true)), 1, 0.85, 0.4 }
			tip[#tip + 1] = { string.format(sp.measured and L["%d spawns in its best area, respawn ~%s (measured)"]
				or L["%d spawns in its best area, respawn ~%s (a guess)"], sp.spawns, ns.FormatDuration(sp.respawn)), 0.85, 0.85, 0.85 }
			tip[#tip + 1] = { string.format(L["~%d kills an hour, ~%s a kill"], math.floor(sp.kills + 0.5), ns.MoneyText(sp.worth, true)), 0.85, 0.85, 0.85 }
			local rate, runs = ns.RouteGoldRate and info and ns:RouteGoldRate(info.name)
			if rate then tip[#tip + 1] = { string.format(L["Your runs: %s an hour (%d)"], ns.MoneyText(rate, true), runs), 0.5, 1, 0.5 } end
			tip[#tip + 1] = { L["Right-click: farm route, track, waypoint"], 0.4, 0.8, 1 }
			it.tooltip = tip
			items[#items + 1] = it
		end
	end
	return items
end

local function buildItems()
	local tab = state.tab
	if tab == "farm" then return farmItems() end
	if tab == "tracked" then
		mid.header:SetText(L["Tracked mobs"])
		local ids = {}
		for id in pairs(ns.db.tracked) do ids[#ids + 1] = id end
		local items = mobItems(ids)
		table.sort(items, function(a, b) return a.sortName < b.sortName end)
		if #items == 0 then return message(L["Nothing tracked yet. Find a mob under This Zone, Zones or Search and click the pin at the end of its row."]) end
		return items
	elseif tab == "nearby" then
		local mapID = ns.PlayerMapPos() or C_Map.GetBestMapForUnit("player")
		if not mapID then
			mid.header:SetText(L["This zone"])
			return message(L["Your position isn't available here."])
		end
		local items = mobItems(ns:MobsOnMap(mapID), mapID, true)
		table.sort(items, byLevel)
		mid.header:SetText(ns.GetMapName(mapID) .. "  " .. ns.Hex("faint") .. "(" .. #items .. ")|r")
		if #items == 0 then return message(L["No known mobs here match the filters."]) end
		return items
	elseif tab == "zones" then
		if not state.zone then
			mid.header:SetText(L["Zones"])
			local items = {}
			for _, z in ipairs(ns:ZonesWithMobs()) do
				items[#items + 1] = {
					text = z.name, right = tostring(z.count),
					onClick = function() state.zone = z.mapID; selectMob(nil); Refresh(true) end,
				}
			end
			return items
		end
		local items = mobItems(ns:MobsOnMap(state.zone), state.zone, true)
		table.sort(items, byLevel)
		mid.header:SetText(ns.GetMapName(state.zone) .. "  " .. ns.Hex("faint") .. "(" .. #items .. ")|r")
		if #items == 0 then return message(L["No mobs here match the filters."]) end
		return items
	elseif tab == "gathering" then
		local items = {}
		local cur = C_Map.GetBestMapForUnit("player")
		local lastKind
		for _, name in ipairs(ns:NodeTypes()) do
			local d = ns.nodes[name]
			if d[1] ~= lastKind then
				lastKind = d[1]
				items[#items + 1] = { text = ns.Hex("accent") .. (ns.NODE_KIND_LABEL[d[1]] or d[1]) .. "|r" }
			end
			local here = cur and ns:NodeCount(name, cur) or 0
			local shown = ns:NodeShown(name)
			local can = ns:CanGather(name)
			items[#items + 1] = {
				text = (not can and ns.Hex("faint") or shown and ns.Hex("text") or ns.Hex("dim")) .. name .. "|r"
					.. (d[2] > 0 and ((can and ns.Hex("faint") or ns.Hex("warn")) .. " (" .. d[2] .. ")|r") or ""),
				right = here > 0 and (ns.Hex("good") .. here .. L[" here|r"]) or tostring(ns:NodeCount(name)),
				icon = ns:NodeIcon(name),
				iconAlpha = shown and 1 or 0.45,
				selected = shown,
				tooltip = {
					can and { L["Click: show / hide on your maps"], 0.4, 0.8, 1 }
						or { string.format(L["Needs skill %d: above yours, so it stays off the maps while My skill is on"], d[2]), 1, 0.78, 0.35 },
					{ L["Shift-click: farming route through them"], 0.4, 0.8, 1 },
					{ L["Right-click: everything you can do with it"], 0.4, 0.8, 1 },
				},
				onClick = function(button)
					state.nodeSel = name
					if button == "RightButton" then
						ns:NodeMenu(name)
					elseif IsShiftKeyDown() then
						ns:RouteForNode(name)
					else
						ns:SetNodeShown(name, not ns:NodeShown(name))
					end
					Refresh()
				end,
			}
		end
		if #items == 0 then return message(L["Node data isn't available (is FantasyGlassSpotter_Data installed?)."]) end
		return items
	elseif tab == "search" then
		if state.item then
			-- mobs that drop the chosen item
			mid.header:SetText(itemColoredName(state.item))
			local items = mobItems(ns:DroppersOf(state.item), nil, true)
			-- most likely droppers first, with their chance where players counted it
			local item = state.item
			for _, it in ipairs(items) do
				local chance, _, kills = ns:DropRate(item, it.npcID)
				it.chance = chance or -1
				if chance then it.right = ns.ChanceText(chance, kills) end
			end
			table.sort(items, function(a, b)
				if a.chance ~= b.chance then return a.chance > b.chance end
				return byLevel(a, b)
			end)
			if #items == 0 then return message(L["No droppers match the filters."]) end
			local worth = ns:ItemWorthText(item)
			if worth then table.insert(items, 1, { text = worth }) end
			return items
		end
		local q = strtrim(win.search:GetText() or "")
		local items = {}
		local function section(title, n)
			items[#items + 1] = { text = ns.Hex("accent") .. title .. "|r" .. (n and (ns.Hex("faint") .. "  " .. n .. "|r") or "") }
		end
		if q == "" then
			-- before typing: recent searches and the rares around you
			mid.header:SetText(L["Search"])
			local recent = ns.db.recentSearches
			if #recent > 0 then
				section(L["Recent searches"])
				for _, r in ipairs(recent) do
					items[#items + 1] = { text = ns.Hex("dim") .. r .. "|r", icon = "Interface\\Common\\UI-Searchbox-Icon",
						onClick = function() win.search:SetText(r) end }
				end
			end
			local rares, seen = {}, {}
			for _, e in pairs(ns.liveRares or {}) do
				if not seen[e.id] then seen[e.id] = true; rares[#rares + 1] = e.id end
			end
			local mapID = ns.PlayerMapPos() or C_Map.GetBestMapForUnit("player")
			if mapID then
				for _, id in ipairs(ns:MobsOnMap(mapID)) do
					local info = ns:MobInfo(id)
					if info and ns:IsRareClass(info.class) and not seen[id] then seen[id] = true; rares[#rares + 1] = id end
				end
			end
			if #rares > 0 then
				section(L["Rares in this zone"])
				local list = mobItems(rares, mapID)
				for _, it in ipairs(list) do items[#items + 1] = it end
			end
			if #items == 0 then return message(L["Type in the search box at the top: a mob, an item, a herb or ore, or a zone."]) end
			return items
		end
		mid.header:SetText(string.format(L["Results for \"%s\""], q))
		-- mobs
		local mobs = mobItems(ns:FindMobs(q), nil, true)
		if #mobs > 0 then
			section(L["Mobs"], #mobs)
			for i = 1, math.min(#mobs, 60) do
				local it = mobs[i]
				local click = it.onClick
				it.onClick = function(button) rememberSearch(q); click(button) end
				items[#items + 1] = it
			end
		end
		-- items (which mobs drop them)
		local found = ns:FindItems(q, 12)
		if #found > 0 then
			section(L["Items"], #found)
			for _, itemID in ipairs(found) do
				items[#items + 1] = {
					text = itemColoredName(itemID),
					right = tostring(#ns:DroppersOf(itemID)),
					icon = itemIcon(itemID),
					itemID = itemID,
					onClick = function() rememberSearch(q); state.item = itemID; selectMob(nil); Refresh(true) end,
				}
			end
		end
		-- herbs, ore and chests
		local lq = q:lower()
		local nodes = {}
		for _, name in ipairs(ns:NodeTypes()) do
			if name:lower():find(lq, 1, true) then nodes[#nodes + 1] = name end
		end
		if #nodes > 0 then
			section(L["Herbs, ore and chests"], #nodes)
			for i = 1, math.min(#nodes, 10) do
				local name = nodes[i]
				items[#items + 1] = {
					text = name, icon = ns:NodeIcon(name), right = tostring(ns:NodeCount(name)),
					onClick = function(button)
						rememberSearch(q)
						if button == "RightButton" then return ns:NodeMenu(name) end
						state.tab, state.nodeSel = "gathering", name
						Refresh(true)
					end,
				}
			end
		end
		-- zones
		local zones = {}
		for _, z in ipairs(ns:ZonesWithMobs()) do
			if z.name:lower():find(lq, 1, true) then zones[#zones + 1] = z end
		end
		if #zones > 0 then
			section(L["Zones"], #zones)
			for i = 1, math.min(#zones, 8) do
				local z = zones[i]
				items[#items + 1] = {
					text = z.name, icon = "Interface\\Icons\\INV_Misc_Map02", right = tostring(z.count),
					onClick = function() rememberSearch(q); state.tab, state.zone = "zones", z.mapID; selectMob(nil); Refresh(true) end,
				}
			end
		end
		if #items == 0 then return message(L["No matches (check the filters above)."]) end
		return items
	end
	return {}
end

---------------------------------------------------------------------------
-- Refresh (throttled when triggered by data changes)
---------------------------------------------------------------------------
Refresh = function(resetScroll)
	if not win or not win:IsShown() then return end
	for key, btn in pairs(tabButtons) do
		btn:SetSelected(key == state.tab)
	end
	if state.tab == "settings" and ns.db.settings.compact then return ns:SetCompact(false) end
	local isSettings = state.tab == "settings"
	settingsPanel:SetShown(isSettings)
	mid:SetShown(not isSettings)
	det:SetShown(not isSettings and not ns.db.settings.compact)
	if isSettings then
		settingsPanel:Update()
		return
	end
	local search = state.tab == "search"
	local droppers = search and state.item ~= nil
	local gathering = state.tab == "gathering"
	local zoneIndex = state.tab == "zones" and not state.zone
	local farm = state.tab == "farm"
	mid.header:SetShown(not gathering)
	mid.back:SetShown((state.tab == "zones" and state.zone ~= nil) or droppers or (farm and state.farmItem ~= nil))
	mid.back:SetText(droppers and L["< Search"] or farm and L["< Farm"] or L["< Zones"])
	mid.mapAll:SetShown(droppers)
	mid.routeItem:SetShown(droppers)
	mid.bestItem:SetShown(droppers)
	mid.farmMode:SetShown(farm and not state.farmItem)
	mid.farmMode:SetText(state.farmMode == "gather" and L["Mobs"] or L["Herbs & ore"])
	-- the header gets all the room the buttons beside it leave
	local room = 8
	for _, b in ipairs({ mid.back, mid.mapAll, mid.routeItem, mid.bestItem, mid.farmMode }) do if b:IsShown() then room = room + b:GetWidth() + 4 end end
	mid.header:SetPoint("RIGHT", -room, 0)
	for _, b in ipairs(mid.kindBtns) do
		b:SetShown(gathering)
		if b.skill then b:SetSelected(ns.db.settings.nodesMySkill and true or false) end
	end

	-- filters (at the top, with how many are on) where the list holds mobs
	local chips = not gathering and not zoneIndex and state.tab ~= "tracked" and not farm
	local on = 0
	for _, c in ipairs(mid.chips) do
		c:SetShown(chips)
		local sel = c.get() and true or false
		c:SetSelected(sel)
		if sel then on = on + 1 end
	end
	local top = chips and -54 or -32
	mid.cols:ClearAllPoints()
	mid.cols:SetPoint("TOPLEFT", 8, top)
	mid.cols:SetPoint("RIGHT", mid, "RIGHT", -14, 0)
	listObj.scroll:ClearAllPoints()
	listObj.scroll:SetPoint("TOPLEFT", 6, top - 18)
	listObj.scroll:SetPoint("BOTTOMRIGHT", -14, 8)
	local left, right, rightTip, mobs
	if farm then
		left, right, rightTip, mobs = L["Mob [level], zone"], state.farmItem and L["Per hour"] or L["Gold / h"],
			state.farmItem and L["About how many you'd get an hour there"] or L["About how much an hour of farming it is worth at market prices"], true
	elseif gathering then
		left, right, rightTip = L["Herb, ore or chest (skill)"], L["Here / all"], L["How many are in your zone (green), else how many in all"]
	elseif zoneIndex then
		left, right, rightTip = L["Zone"], L["Mobs"], L["How many kinds of mobs spawn there"]
	elseif search and not droppers then
		left, right, rightTip, mobs = L["Results"], L["Spots"], L["How many spawn spots are known"], true
	elseif droppers then
		left, right, rightTip, mobs = L["Mob [level]"], L["Chance"], L["How often it drops, from kills players counted (~ = few kills). Mobs without a chance: nobody counted yet."], true
	else
		left, right, mobs = L["Mob [level]"], L["Spots"], true
		rightTip = (state.tab == "nearby" or state.tab == "zones") and L["How many spawn spots it has in this zone"] or L["How many spawn spots are known"]
	end
	if chips and on > 0 then left = left .. "  " .. ns.Hex("accent") .. string.format(on == 1 and L["%d filter on"] or L["%d filters on"], on) .. "|r" end
	mid.colL:SetText(left)
	mid.colR:SetText(right)
	mid.cols.right, mid.cols.rightTip, mid.cols.mobs = right, rightTip, mobs

	local items = buildItems()
	-- nothing selected (a new tab): show the first mob, so the details never belong to another list
	if not gathering and not state.selected then
		for _, it in ipairs(items) do
			if it.npcID then
				selectMob(it.npcID, it.mapID)
				it.selected = true
				break
			end
		end
	end
	listObj:SetItems(items, resetScroll)
	updateDetail()
end

rememberSearch = function(q)
	q = strtrim(q or "")
	if q == "" then return end
	local list = ns.db.recentSearches
	for i = #list, 1, -1 do if list[i]:lower() == q:lower() then table.remove(list, i) end end
	table.insert(list, 1, q)
	while #list > 8 do table.remove(list) end
end
ns.RememberSearch = rememberSearch


local pending = false
ns:OnChange(function()
	if not win or not win:IsShown() or pending then return end
	pending = true
	C_Timer.After(0.3, function() pending = false; Refresh() end)
end)

-- items the game named late (their names come from the game): redraw the details once they load
local itemWait = CreateFrame("Frame")
itemWait:RegisterEvent("GET_ITEM_INFO_RECEIVED")
local itemPending = false
itemWait:SetScript("OnEvent", function()
	if not win or not win:IsShown() or not state.selected or itemPending then return end
	itemPending = true
	C_Timer.After(0.5, function() itemPending = false; if win:IsShown() then updateDetail() end end)
end)

function ns:ShowFarm(itemID)
	state.farmItem = itemID
	self:ToggleWindow("farm", true)
end

local function setTab(key)
	if key ~= state.tab then selectMob(nil) end
	state.tab = key
	if key == "search" and not state.item then win.search:SetFocus() else win.search:ClearFocus() end
	Refresh(true)
end

---------------------------------------------------------------------------
-- Layout (runs on resize)
---------------------------------------------------------------------------
local function layout()
	if not det or not det.preview then return end
	local dw = det:GetWidth() - 20
	local dh = det:GetHeight() - 268
	PREVIEW_W = math.max(200, math.min(dw, dh * 1.5))
	PREVIEW_H = PREVIEW_W / 1.5
	det.preview:SetSize(PREVIEW_W + 4, PREVIEW_H + 4)
	det.preview.canvas:SetSize(PREVIEW_W, PREVIEW_H)
	det.track:SetWidth(PREVIEW_W + 4)
	if win:IsShown() then updateDetail() end
end

---------------------------------------------------------------------------
-- Settings panel
---------------------------------------------------------------------------
local function buildSettings(parent)
	local T = ns.Theme
	local p = CreateFrame("Frame", nil, parent)
	p:SetPoint("TOPLEFT", SIDEBAR + 4, -46)
	p:SetPoint("BOTTOMRIGHT", -12, 12)
	T.Glass(p, "panel")
	p.checks = {}

	-- everything scrolls, so it fits any window height
	local area = T.Scroll(p, 540, 40)
	area.scroll:SetPoint("TOPLEFT", 4, -4)
	area.scroll:SetPoint("BOTTOMRIGHT", -14, 4)
	local c = area.content
	p.area = area
	local COL_X, COL_W = { 12, 290 }, 266

	local title = T.Text(c, 18, "title")
	title:SetPoint("TOPLEFT", 12, -8)
	title:SetText(L["Settings"])

	-- a heading with a hairline under it
	local into = c       -- where controls go: the page, or the advanced block
	local function heading(x, y, text)
		local h = T.Section(into, 11)
		h:SetPoint("TOPLEFT", x, y + 1)
		h:SetText(text)
		local d = T.Divider(into, COL_W)
		d:SetPoint("TOPLEFT", x, y - 17)
		return y - 26
	end
	local function check(x, y, key, label, tip)
		local cb = T.Check(into, label)
		cb:SetPoint("TOPLEFT", x + 2, y)
		cb:SetScript("OnClick", function(self)
			ns.db.settings[key] = self:GetChecked() and true or false
			if key == "minimapButton" and ns.UpdateMinimapButton then ns:UpdateMinimapButton() end
			ns:Notify()
		end)
		if tip then
			cb:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				GameTooltip:AddLine(tip, 1, 1, 1, true)
				GameTooltip:Show()
			end)
			cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
		end
		p.checks[key] = cb
		return y - 22
	end
	-- a value with - and + buttons
	local function stepper(x, y, getText, onStep)
		local label = T.Text(into, 12)
		label:SetPoint("TOPLEFT", x + 2, y - 2)
		local minus = T.Button(into, "-", 24, 20)
		local plus = T.Button(into, "+", 24, 20)
		plus:SetPoint("LEFT", minus, "RIGHT", 4, 0)
		minus:SetScript("OnClick", function() onStep(-1); p:Update() end)
		plus:SetScript("OnClick", function() onStep(1); p:Update() end)
		local room = 0
		return function()
			label:SetText(getText())
			-- the buttons sit after the longest text this stepper has shown, so they never cover it
			room = math.max(room, 150, math.ceil(label:GetStringWidth() or 0) + 12)
			minus:ClearAllPoints()
			minus:SetPoint("TOPLEFT", x + 2 + room, y + 1)
		end, y - 26
	end

	-- what you use Spotter for: one click sets the options that matter
	local pl = T.Text(c, 12)
	pl:SetPoint("TOPLEFT", 14, -44)
	pl:SetText(L["Set up for:"])
	p.presetChips = {}
	local prevChip
	for _, pr in ipairs(ns.PRESETS) do
		local b = T.Chip(c, pr.label, 92, 22)
		if prevChip then b:SetPoint("LEFT", prevChip, "RIGHT", 6, 0) else b:SetPoint("TOPLEFT", 96, -40) end
		b:SetScript("OnClick", function() ns:ApplyPreset(pr.key); p:Update() end)
		b:HookScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine(pr.label)
			GameTooltip:AddLine(pr.tip, 1, 1, 1, true)
			GameTooltip:Show()
		end)
		b:HookScript("OnLeave", function() GameTooltip:Hide() end)
		b.key = pr.key
		p.presetChips[#p.presetChips + 1] = b
		prevChip = b
	end

	-- the essentials
	local x, y = COL_X[1], -74
	y = heading(x, y, L["Spotting"])
	y = check(x, y, "record", L["Record mobs I see"], L["Save spawn points when you target, mouse over or see a mob's nameplate. Turn off to only view data."])
	y = check(x, y, "network", L["Spotter network (all players)"], L["Share with everyone running Fantasy Glass Spotter: rares you see (with where they are) and spawn spots the database is missing. Spots players report show on everyone's maps and in Contribute data, so they can go into the next release. Others see your character's name with what you share."])
	local rl = T.Text(c, 12)
	rl:SetPoint("TOPLEFT", x + 2, y - 2)
	rl:SetText(L["Rare alerts:"])
	y = y - 20
	p.modeChips = {}
	local MODES = { { "all", L["All rares"], 80 }, { "watchlist", L["Watchlist"], 80 }, { "off", L["Off"], 50 } }
	local prev
	for _, m in ipairs(MODES) do
		local b = T.Chip(c, m[2], m[3], 20)
		if prev then b:SetPoint("LEFT", prev, "RIGHT", 4, 0) else b:SetPoint("TOPLEFT", x + 2, y) end
		b:SetScript("OnClick", function() ns.db.settings.rareAlerts = m[1]; p:Update() end)
		b:HookScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine(m[1] == "all" and L["Alert for every rare you or your group spot"]
				or m[1] == "watchlist" and L["Only rares on your watchlist (the eye button in a rare's details, or right-click it anywhere)"]
				or L["No rare alerts (tracked mobs still alert)"], 1, 1, 1, true)
			GameTooltip:Show()
		end)
		b:HookScript("OnLeave", function() GameTooltip:Hide() end)
		b.mode = m[1]
		p.modeChips[#p.modeChips + 1] = b
		prev = b
	end
	y = y - 28
	y = check(x, y, "alert", L["Alert when a tracked mob is nearby"])
	local leftY = y

	x, y = COL_X[2], -74
	y = heading(x, y, L["On screen"])
	y = check(x, y, "worldmap", L["Pins on the world map"])
	y = check(x, y, "minimap", L["Pins on the minimap"])
	y = check(x, y, "timerPanel", L["Rare timers"], L["Your tracked and watched mobs on screen: up now, back in ~Xm, ..."])
	y = check(x, y, "goldPanel", L["Gold per hour"], L["Values what you gather and skin at market prices and shows gold per hour. Right-click it to choose what counts."])
	y = check(x, y, "minimapButton", L["Minimap button"])
	local basicY = math.min(leftY, y) - 6

	-- everything else, behind a button
	p.advToggle = T.Chip(c, L["Advanced settings"], 150, 22)
	p.advToggle:SetPoint("TOPLEFT", 12, basicY)
	p.advToggle:SetScript("OnClick", function() p.showAdvanced = not p.showAdvanced; p:Update() end)
	p.basicY = basicY - 30
	local adv = CreateFrame("Frame", nil, c)
	adv:SetPoint("TOPLEFT", 0, p.basicY)
	adv:SetSize(560, 10)
	p.adv = adv
	into = adv

	x, y = COL_X[1], -4
	y = heading(x, y, L["Recording"])
	do
		local cb = T.Check(into, L["Settings for this character only"])
		cb:SetPoint("TOPLEFT", x + 2, y)
		cb:SetScript("OnClick", function(self)
			ns:UseCharacterSettings(self:GetChecked() and true or false)
			p:Update()
		end)
		cb:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:AddLine(L["This character keeps its own copy of every setting. Untick to use the shared settings again (its own are kept)."], 1, 1, 1, true)
			GameTooltip:Show()
		end)
		cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
		p.charCheck = cb
		y = y - 22
	end
	y = check(x, y, "pauseScan", L["Pause in dungeons, battlegrounds and cities"], L["No scanning where there's nothing to farm. Saves a little time every frame."])
	y = check(x, y, "bundled", L["Use the spawn database"], L["Include the bundled database (Classic spawns converted to WoW: Forever maps by QuestieDB)."])
	y = check(x, y, "otherAddons", L["Spots from other add-ons"], L["Show spawn spots that other installed add-ons know (Questie, AetherGuide) where you and the database have none."])
	y = heading(x, y - 8, L["Rares"])
	y = check(x, y, "vignettes", L["Detect rares from minimap markers"], L["Use the game's rare markers (vignettes) to spot rares early and get their exact position."])
	y = check(x, y, "livePins", L["Live pins for rares in view"], L["While a rare's marker is up, show where it is right now on the world map and ring it on the minimap."])
	y = check(x, y, "groupRareAlerts", L["Alert on rares others spot"], L["Alert when a group or guild member's Fantasy Glass Spotter spots a rare."])
	p.updCd, y = stepper(x, y, function()
		local cd = ns.db.settings.rareCooldown or 10
		return L["Same-rare cooldown:  "] .. (cd == 0 and "none" or (cd .. L[" min"]))
	end, function(d)
		local st = ns.db.settings
		st.rareCooldown = math.max(0, math.min(60, (st.rareCooldown or 10) + d * 5))
	end)
	y = heading(x, y - 8, L["Sharing"])
	y = check(x, y, "shareParty", L["Share with my party / raid"], L["Send sightings and kills of tracked mobs and rares to group members running Fantasy Glass Spotter, and keep what they send you."])
	y = check(x, y, "shareGuild", L["Share with my guild"], L["Same, with your guild. Off by default."])
	local advLeft = y

	x, y = COL_X[2], -4
	y = heading(x, y, L["Map & minimap"])
	y = check(x, y, "routes", L["Patrol routes"], L["Draw the paths that patrolling mobs walk."])
	y = check(x, y, "showAll", L["Show every recorded mob on the map"], L["Not just tracked ones. Untracked mobs show faded."])
	y = check(x, y, "glassPins", L["Glass map markers"], L["Markers in the Fantasy Glass style: a crown for elites, sparkles for rares, herbs and ore in their colours. Off: the plain icons."])
	y = check(x, y, "mapSearch", L["Search bar on the world map"], L["A glass search box in the world map's corner."])
	y = check(x, y, "edgeArrow", L["Minimap arrow to nearest spawn"], L["When no tracked spawn is on the minimap, an arrow on its rim points at the nearest one."])
	y = check(x, y, "nameplateTags", L["Tags on nameplates"], L["A tracked mob's mark, or a gold star for rares, over its nameplate."])
	y = check(x, y, "tooltipLines", L["Spotter lines in tooltips"], L["Respawn time, when a rare is usually up and what a kill is worth on mobs; best dropper and price on items."])
	p.updPin, y = stepper(x, y - 4, function() return L["Map pin size:  "] .. ns.db.settings.pinSize end, function(d)
		local st = ns.db.settings
		st.pinSize = math.max(8, math.min(32, st.pinSize + d * 2))
		ns:Notify()
	end)
	y = heading(x, y - 8, L["Alerts & farming"])
	y = check(x, y, "sound", L["Play a sound with alerts"])
	y = check(x, y, "flashTaskbar", L["Flash the taskbar icon"], L["When the game is in the background, its taskbar icon flashes with an alert."])
	p.soundSteppers = {}
	for _, kind in ipairs({ "rare", "group", "tracked", "soon" }) do
		local upd
		upd, y = stepper(x, y, function()
			local key = ns.db.settings.alertSounds[kind]
			local label = ns.ALERT_SOUNDS[1].label
			for _, snd in ipairs(ns.ALERT_SOUNDS) do if snd.key == key then label = snd.label end end
			return ns.ALERT_KIND_LABEL[kind] .. ":  " .. label
		end, function(d)
			local list, key = ns.ALERT_SOUNDS, ns.db.settings.alertSounds[kind]
			local i = 1
			for j, snd in ipairs(list) do if snd.key == key then i = j end end
			i = (i - 1 + d) % #list + 1
			ns.db.settings.alertSounds[kind] = list[i].key
			ns:PlayAlertSound(kind)
		end)
		p.soundSteppers[#p.soundSteppers + 1] = upd
	end
	local try = T.Button(into, L["Try an alert"], 110, 22)
	try:SetPoint("TOPLEFT", x + 2, y)
	try:SetScript("OnClick", function() ns:TestAlert() end)
	y = y - 30
	y = check(x, y, "routeAutoAdvance", L["Farm route: auto next stop"], L["Move the route's waypoint on when you reach each stop."])
	y = check(x, y, "autoScan", L["Scan the Auction House when it opens"], L["At most once an hour. Without it, use the Spotter: scan prices button on the Auction House."])
	y = heading(x, y - 8, L["Window"])
	p.updScale, y = stepper(x, y, function() return string.format(L["Window scale:  %d%%"], math.floor(ns.db.settings.windowScale * 100 + 0.5)) end, function(d)
		local st = ns.db.settings
		st.windowScale = math.max(0.7, math.min(1.4, (st.windowScale or 1) + d * 0.05))
		win:SetScale(st.windowScale)
	end)
	p.advHeight = -math.min(advLeft, y) + 6
	adv:SetHeight(p.advHeight)
	into = c

	-- data, full width (placed by Flow, under the advanced block when it's open)
	local dataTitle = T.Section(c, 11)
	dataTitle:SetText(L["Data"])
	local dd = T.Divider(c, 544)
	local stats = T.Text(c, 12)
	stats:SetWidth(530)
	stats:SetJustifyH("LEFT")
	p.stats = stats

	-- buttons, in rows that wrap
	local BUTTONS = {
		{ L["Share sightings..."], function() ns:ToggleShare() end, 140, "primary" },
		{ L["Contribute data..."], function() ns:ToggleContribute() end, 140, nil, L["Help fill the database's gaps with your recordings (opt-in, nothing is sent automatically)"] },
		{ L["Report a problem"], function() ns:ToggleReport() end, 140 },
		{ L["What's new"], function() ns:ShowWhatsNew() end, 110 },
		{ L["Welcome"], function() ns:ShowWelcome() end, 100 },
		{ L["Delete my data"], function() StaticPopup_Show("FANTASYGLASSSPOTTER_RESET") end, 130, nil, L["Delete all your recorded sightings, kills and respawn times"] },
	}
	p.buttons = {}
	for i, d in ipairs(BUTTONS) do
		local b = T.Button(c, d[1], d[3], 24, d[4])
		b:SetScript("OnClick", d[2])
		if d[5] then
			b:HookScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOP")
				GameTooltip:AddLine(d[5], 1, 1, 1, true)
				GameTooltip:Show()
			end)
			b:HookScript("OnLeave", function() GameTooltip:Hide() end)
		end
		p.buttons[i] = b
	end
	local credit = T.Text(c, 11, "muted")
	credit:SetWidth(530)
	credit:SetJustifyH("LEFT")
	credit:SetText(L["Spawn, route, loot and name data: QuestieDB (GPLv3), Classic data converted to WoW: Forever maps."] .. "\n"
		.. L["Forever creatures, spots and drop chances: WoW Forever Community Data Pack by WowAddons (wowaddons.gg/data) and its contributors, CC BY 4.0."]
		.. (ns.foreverPack and (" " .. string.format(L["Pack %s of %s."], ns.foreverPack.version, ns.foreverPack.date)) or ""))

	-- places the buttons and credit under the stats (which change length) and sizes the scroll area
	local function num(v, d) return type(v) == "number" and v or d end
	function p:Flow()
		local top = self.basicY - (self.showAdvanced and self.advHeight or 0) - 6
		dataTitle:ClearAllPoints(); dataTitle:SetPoint("TOPLEFT", 12, top)
		dd:ClearAllPoints(); dd:SetPoint("TOPLEFT", 12, top - 17)
		self.stats:ClearAllPoints(); self.stats:SetPoint("TOPLEFT", 14, top - 26)
		self.statsY = top - 26
		local yy = self.statsY - math.ceil(num(self.stats:GetStringHeight(), 60)) - 14
		local xx = 12
		for _, b in ipairs(self.buttons) do
			if xx + b:GetWidth() > 552 then xx = 12; yy = yy - 30 end
			b:ClearAllPoints()
			b:SetPoint("TOPLEFT", xx, yy)
			xx = xx + b:GetWidth() + 8
		end
		yy = yy - 36
		credit:ClearAllPoints()
		credit:SetPoint("TOPLEFT", 14, yy)
		c:SetHeight(-yy + math.ceil(num(credit:GetStringHeight(), 24)) + 12)
		self.area:Update()
	end

	function p:Update()
		for key, cb in pairs(self.checks) do cb:SetChecked(ns.db.settings[key]) end
		if self.charCheck then self.charCheck:SetChecked(ns:UsesCharacterSettings()) end
		self.updPin()
		self.updScale()
		self.updCd()
		for _, upd in ipairs(self.soundSteppers) do upd() end
		for _, b in ipairs(self.modeChips) do b:SetSelected((ns.db.settings.rareAlerts or "all") == b.mode) end
		for _, b in ipairs(self.presetChips) do b:SetSelected(ns.db.settings.preset == b.key) end
		self.adv:SetShown(self.showAdvanced and true or false)
		self.advToggle:SetText(self.showAdvanced and L["Hide advanced settings"] or L["Advanced settings"])
		local dbCount, routeCount, itemCount = 0, 0, 0
		if ns.bundled then for _ in pairs(ns.bundled) do dbCount = dbCount + 1 end end
		if ns.routes then for _ in pairs(ns.routes) do routeCount = routeCount + 1 end end
		if ns.items then for _ in pairs(ns.items) do itemCount = itemCount + 1 end end
		local mobs, pts = 0, 0
		for _, mob in pairs(ns.db.mobs) do
			mobs = mobs + 1
			for _, list in pairs(mob.maps) do pts = pts + #list end
		end
		local timed = 0
		for _, s in pairs(ns.db.respawn) do if #s > 0 then timed = timed + 1 end end
		local lines = {
			ns.bundled and string.format(L["Database: %d mobs, %d patrol routes, %d items with drop lists"], dbCount, routeCount, itemCount)
				or ns.Hex("bad") .. L["Database not loaded (is the FantasyGlassSpotter_Data folder installed?)|r"],
			string.format(L["Your recordings: %d mobs, %d spawn points, respawn times for %d mobs, %d rares in the log"],
				mobs, pts, timed, #ns.db.rareLog),
		}
		local others = ns.ExternalSourceNames and ns:ExternalSourceNames() or {}
		if #others > 0 then
			lines[#lines + 1] = string.format(L["Spots from other add-ons: %s"], table.concat(others, ", "))
				.. (ns.db.settings.otherAddons and "" or (" " .. ns.Hex("faint") .. L["(switched off)"] .. "|r"))
		end
		local N = ns.Network
		if N and ns.db.settings.network then
			local n = ns.db.net
			if N.Active() then
				lines[#lines + 1] = ns.Hex("accent") .. L["Spotter network|r: connected"] .. "  " .. ns.Hex("faint")
					.. string.format(L["%d spots from other players this session"], N.stats.spotsConfirmed) .. "|r"
			elseif n and n.blocked then
				lines[#lines + 1] = ns.Hex("bad") .. L["Spotter network|r: the game doesn't allow it here"]
			else
				lines[#lines + 1] = ns.Hex("faint") .. L["Spotter network: connecting..."] .. "|r"
			end
		end
		if ns.aetherGuideLinked then
			lines[#lines + 1] = ns.Hex("accent") .. L["AetherGuide linked|r: its lookups include Spotter's spawn spots."]
		end
		if ns.OpenMap and ns.OpenMap.Present() then
			lines[#lines + 1] = ns.Hex("accent") .. L["OpenMap detected|r: pins and routes follow its seamless map; Fantasy Glass Spotter has switches in its menu."]
		else
			lines[#lines + 1] = ns.Hex("faint") .. L["OpenMap not loaded: using the standard world map.|r"]
		end
		self.stats:SetText(table.concat(lines, "\n"))
		self:Flow()
	end
	return p
end

StaticPopupDialogs["FANTASYGLASSSPOTTER_RESET"] = {
	text = L["Delete ALL of your recorded Fantasy Glass Spotter sightings, kills and respawn times?\n(The bundled database isn't affected.)"],
	button1 = YES or L["Yes"],
	button2 = NO or L["No"],
	OnAccept = function()
		wipe(ns.db.mobs)
		wipe(ns.db.kills)
		wipe(ns.db.respawn)
		ns:Print(L["All recorded data deleted."])
		ns:Notify()
	end,
	timeout = 0,
	whileDead = true,
	hideOnEscape = true,
}

---------------------------------------------------------------------------
-- Build the window
---------------------------------------------------------------------------
local function build()
	local T = ns.Theme
	ns:EnsureData()
	local s = ns.db.settings
	win = T.Window("FantasyGlassSpotterFrame", s.windowW or W, s.windowH or H, L["Fantasy Glass Spotter"])
	win:SetScale(s.windowScale or 1)

	-- one search for everything, in the title bar: mobs, items, herbs and ore, zones
	win.search = T.SearchBox(win, 220, 24, L["Search mobs, items, herbs..."])
	win.search:SetPoint("TOPRIGHT", -70, -9)
	win.search:HookScript("OnTextChanged", function(self)
		local q = self:GetText() or ""
		if q ~= "" and (state.tab ~= "search" or state.item) then
			state.tab, state.item = "search", nil
		end
		if state.tab == "search" then selectMob(nil); Refresh(true) end
	end)
	win.search:SetScript("OnEnterPressed", function(self) rememberSearch(self:GetText()); self:ClearFocus() end)

	-- resizing
	win:SetResizable(true)
	if win.SetResizeBounds then
		pcall(win.SetResizeBounds, win, MIN_W, MIN_H, MAX_W, MAX_H)
	elseif win.SetMinResize then
		pcall(win.SetMinResize, win, MIN_W, MIN_H)
		pcall(win.SetMaxResize, win, MAX_W, MAX_H)
	end
	local grip = CreateFrame("Button", nil, win)
	grip:SetSize(16, 16)
	grip:SetPoint("BOTTOMRIGHT", -3, 3)
	grip:SetFrameLevel(win:GetFrameLevel() + 20)
	grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
	grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
	grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
	grip:SetScript("OnMouseDown", function() win:StartSizing("BOTTOMRIGHT") end)
	grip:SetScript("OnMouseUp", function()
		win:StopMovingOrSizing()
		if s.compact then s.compactH = math.floor(win:GetHeight())
		else s.windowW, s.windowH = math.floor(win:GetWidth()), math.floor(win:GetHeight()) end
		layout()
	end)
	win:SetScript("OnSizeChanged", function() layout() end)

	-- sidebar
	local TABS = {
		{ "tracked", L["Tracked"], ns.ICON_PATH .. 8 },
		{ "nearby", L["This Zone"], "Interface\\Icons\\INV_Misc_Map_01" },
		{ "zones", L["Zones"], "Interface\\Icons\\INV_Misc_Map02" },
		{ "search", L["Search"], "Interface\\Icons\\INV_Misc_Spyglass_03" },
		{ "gathering", L["Gathering"], "Interface\\Icons\\INV_Misc_Flower_02" },
		{ "farm", L["Farm"], "Interface\\Icons\\INV_Misc_Coin_02" },
		{ "settings", L["Settings"], "Interface\\Icons\\INV_Misc_Gear_01" },
	}
	-- a faint rail behind the navigation
	local rail = win:CreateTexture(nil, "BACKGROUND", nil, -5)
	rail:SetPoint("TOPLEFT", 1, -42)
	rail:SetPoint("BOTTOMLEFT", 1, 1)
	rail:SetWidth(SIDEBAR)
	T.Fill(rail, "inset", 0.35)
	for i, t in ipairs(TABS) do
		local b = T.Button(win, t[2], SIDEBAR, 30, "nav")
		b:SetIcon(t[3])
		if t[1] == "tracked" then b.icon:SetTexCoord(0, 1, 0, 1) end
		b:SetPoint("TOPLEFT", 1, -50 - (i - 1) * 32)
		b:SetScript("OnClick", function() setTab(t[1]) end)
		b.name = t[2]
		tabButtons[t[1]] = b
	end
	local logBtn = T.Button(win, L["Rare log"], SIDEBAR, 30, "nav")
	logBtn:SetIcon(ns.ICON_PATH .. 1)
	logBtn.icon:SetTexCoord(0, 1, 0, 1)
	logBtn:SetPoint("BOTTOMLEFT", 1, 112)
	logBtn:SetScript("OnClick", function() ns:ToggleRareLog() end)
	local shareBtn = T.Button(win, L["Share"], SIDEBAR, 30, "nav")
	shareBtn:SetIcon("Interface\\Icons\\INV_Letter_15")
	shareBtn:SetPoint("BOTTOMLEFT", 1, 80)
	shareBtn:SetScript("OnClick", function() ns:ToggleShare() end)
	local targetBtn = T.Button(win, L["Track target"], SIDEBAR - 20, 24, "primary")
	targetBtn:SetPoint("BOTTOMLEFT", 10, 44)
	targetBtn:SetScript("OnClick", function() ns:TrackTarget() end)
	local recBtn = T.Button(win, "", SIDEBAR - 20, 24, "ghost")
	recBtn:SetPoint("BOTTOMLEFT", 10, 12)
	recBtn:SetScript("OnClick", function()
		s.record = not s.record
		ns:Notify()
	end)
	local function updateRec()
		recBtn:SetText(s.record and (ns.Hex("good") .. L["\226\128\162|r Recording"]) or (ns.Hex("bad") .. L["\226\128\162|r Not recording"]))
	end
	recBtn:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Click to turn recording "] .. (s.record and L["off"] or L["on"]), 1, 1, 1)
		GameTooltip:Show()
	end)
	recBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)
	ns:OnChange(updateRec)
	updateRec()
	logBtn.name, shareBtn.name = L["Rare log"], L["Share"]
	win.navButtons = { logBtn, shareBtn }
	for _, b in pairs(tabButtons) do win.navButtons[#win.navButtons + 1] = b end
	win.rail, win.targetBtn, win.recBtn = rail, targetBtn, recBtn
	-- in compact mode the labels are hidden: the name shows on hover
	for _, b in ipairs(win.navButtons) do
		b:HookScript("OnEnter", function(self)
			if not s.compact then return end
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:AddLine(self.name)
			GameTooltip:Show()
		end)
		b:HookScript("OnLeave", function() GameTooltip:Hide() end)
	end

	-- compact mode: a narrow window with just the list (title bar button, or /fgs compact)
	win.compactBtn = T.Button(win, "", 26, 26, "ghost")
	win.compactBtn:SetPoint("TOPRIGHT", -38, -8)
	win.compactBtn.img = win.compactBtn:CreateTexture(nil, "ARTWORK")
	win.compactBtn.img:SetSize(22, 22)
	win.compactBtn.img:SetPoint("CENTER")
	win.compactBtn:SetScript("OnClick", function() ns:SetCompact(not s.compact) end)
	win.compactBtn:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
		GameTooltip:AddLine(s.compact and L["Full window"] or L["Compact window"])
		GameTooltip:AddLine(s.compact and L["Details, settings and the full sidebar"] or L["Just the list, to keep open while you play"], 0.8, 0.8, 0.8)
		GameTooltip:Show()
	end)
	win.compactBtn:HookScript("OnLeave", function() GameTooltip:Hide() end)

	-- middle: list
	mid = CreateFrame("Frame", nil, win)
	mid:SetPoint("TOPLEFT", SIDEBAR + 4, -46)
	mid:SetPoint("BOTTOMLEFT", SIDEBAR + 4, 12)
	mid:SetWidth(LIST_W)
	T.Glass(mid, "panel")

	mid.header = T.Section(mid, 12)
	mid.header:SetPoint("TOPLEFT", 10, -9)
	mid.header:SetPoint("RIGHT", -170, 0)
	mid.header:SetJustifyH("LEFT")
	mid.header:SetWordWrap(false)

	mid.back = T.Chip(mid, L["< Zones"], 64, 20)
	mid.back:SetPoint("TOPRIGHT", -6, -6)
	mid.back:SetScript("OnClick", function()
		if state.tab == "search" then state.item = nil elseif state.tab == "farm" then state.farmItem = nil else state.zone = nil end
		selectMob(nil)
		Refresh(true)
	end)
	mid.mapAll = T.Chip(mid, L["Map"], 44, 20)
	mid.mapAll:SetPoint("RIGHT", mid.back, "LEFT", -4, 0)
	mid.mapAll:SetScript("OnClick", function()
		if state.item then ns:PreviewMany(ns:DroppersOf(state.item), ns:ItemName(state.item)) end
	end)
	mid.mapAll:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Show every mob that drops this on the world map"], 1, 1, 1)
		GameTooltip:Show()
	end)
	mid.mapAll:HookScript("OnLeave", function() GameTooltip:Hide() end)
	mid.routeItem = T.Chip(mid, L["Route"], 50, 20)
	mid.routeItem:SetPoint("RIGHT", mid.mapAll, "LEFT", -4, 0)
	mid.routeItem:SetScript("OnClick", function() if state.item then ns:RouteForItem(state.item) end end)
	mid.routeItem:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Farming route through the spawns of every mob that drops this"], 1, 1, 1, true)
		GameTooltip:Show()
	end)
	mid.routeItem:HookScript("OnLeave", function() GameTooltip:Hide() end)
	mid.farmMode = T.Chip(mid, L["Herbs & ore"], 96, 20)
	mid.farmMode:SetPoint("TOPRIGHT", -6, -6)
	mid.farmMode:SetScript("OnClick", function()
		state.farmMode = state.farmMode == "gather" and "mobs" or "gather"
		Refresh(true)
	end)
	mid.farmMode:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(state.farmMode == "gather" and L["Rank mobs to farm instead"] or L["Rank zones for the herbs and ore you can gather"], 1, 1, 1, true)
		GameTooltip:Show()
	end)
	mid.farmMode:HookScript("OnLeave", function() GameTooltip:Hide() end)
	mid.bestItem = T.Chip(mid, L["Best"], 44, 20)
	mid.bestItem:SetPoint("RIGHT", mid.routeItem, "LEFT", -4, 0)
	mid.bestItem:SetScript("OnClick", function()
		if not state.item then return end
		state.farmItem, state.tab = state.item, "farm"
		selectMob(nil)
		Refresh(true)
	end)
	mid.bestItem:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["The best places to farm this at your level"], 1, 1, 1, true)
		GameTooltip:Show()
	end)
	mid.bestItem:HookScript("OnLeave", function() GameTooltip:Hide() end)
	mid.kindBtns = {}
	local KINDS = {
		{ "herb", L["Herbs"], L["Show all herbs on your maps"] }, { "ore", L["Ore"], L["Show all ore on your maps"] },
		{ "chest", L["Chests"], L["Show all chests on your maps"] }, { "none", L["None"] },
		{ "skill", L["My skill"], L["Only herbs and ore your Herbalism or Mining can gather (the rest stay listed, dimmed)"] },
	}
	local kw = math.floor((LIST_W - 12 - 12) / 5)
	for i, k in ipairs(KINDS) do
		local b = T.Chip(mid, k[2], kw, 22)
		b:SetPoint("TOPLEFT", 6 + (i - 1) * (kw + 3), -6)
		b:SetScript("OnClick", function()
			if k[1] == "skill" then
				ns.db.settings.nodesMySkill = not ns.db.settings.nodesMySkill
				ns:Notify()
			else
				ns:ShowNodeKind(k[1])
			end
			Refresh()
		end)
		b.skill = k[1] == "skill"
		b:HookScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine(k[1] == "none" and L["Hide all herbs, ore and chests"] or k[3], 1, 1, 1, true)
			GameTooltip:Show()
		end)
		b:HookScript("OnLeave", function() GameTooltip:Hide() end)
		mid.kindBtns[i] = b
	end

	-- column header: what the list shows; hover it for what the icons and colors mean
	mid.cols = CreateFrame("Frame", nil, mid)
	mid.cols:SetHeight(16)
	mid.cols:SetPoint("LEFT", 8, 0)
	mid.cols:SetPoint("RIGHT", -14, 0)
	mid.colL = T.Text(mid.cols, 9, "label")
	mid.colL:SetPoint("LEFT", 2, 0)
	mid.colR = T.Text(mid.cols, 9, "label")
	mid.colR:SetPoint("RIGHT", -22, 0)
	local colLine = T.Divider(mid.cols, LIST_W - 22)
	colLine:SetPoint("BOTTOMLEFT", 0, 0)
	mid.cols:EnableMouse(true)
	mid.cols:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["What the list shows"])
		if self.right and self.right ~= "" then GameTooltip:AddLine(self.rightTip or "", 0.8, 0.8, 0.8, true) end
		if self.mobs then
			GameTooltip:AddLine(" ")
			GameTooltip:AddLine("|T" .. RANK_ICON.rare[1] .. ":0:0:0:0:64:64:0:64:0:64:209:212:219|t " .. ns.Hex("text") .. L["Rare|r (silver name)"])
			GameTooltip:AddLine("|T" .. RANK_ICON.elite[1] .. ":0:0:0:0:64:64:0:64:0:64:255:209:77|t |cfff2c76b" .. L["Elite|r (gold name)"])
			GameTooltip:AddLine("|T" .. RANK_ICON.rareelite[1] .. ":0:0:0:0:64:64:0:64:0:64:158:196:255|t |cff9fc4ff" .. L["Rare elite|r (blue name)"])
			GameTooltip:AddLine("|T" .. RANK_ICON.worldboss[1] .. ":0|t |cffff9a4a" .. L["Boss|r"])
			GameTooltip:AddLine("|T" .. FRIENDLY_ICON[1] .. ":0|t |cff88cc88" .. L["Friendly NPC|r (green name)"])
			GameTooltip:AddLine("|T" .. ns.ICON_PATH .. "8:0|t " .. L["Pin: click to track (bright when tracked)"], 1, 1, 1)
			GameTooltip:AddLine(L["[12-14]: its level"], 0.8, 0.8, 0.8)
		end
		GameTooltip:Show()
	end)
	mid.cols:SetScript("OnLeave", function() GameTooltip:Hide() end)

	-- filter chips
	local CHIPS = {
		{ L["Rares"], function() return s.filters.rare end, function() s.filters.rare = not s.filters.rare end, L["Only rare mobs"] },
		{ L["Elites"], function() return s.filters.elite end, function() s.filters.elite = not s.filters.elite end, L["Only elites (and rare elites, bosses)"] },
		{ L["My level"], function() return s.filters.level end, function() s.filters.level = not s.filters.level end, L["Only mobs near your level (-6 to +4)"] },
		{ L["No friendly"], function() return s.hideFriendly end, function() s.hideFriendly = not s.hideFriendly end, L["Hide friendly NPCs"] },
	}
	mid.chips = {}
	local chipW = math.floor((LIST_W - 12 - 9) / 4)
	for i, c in ipairs(CHIPS) do
		local b = T.Chip(mid, c[1], chipW, 18)
		b.fontSize = 10
		b:SetPoint("TOPLEFT", 6 + (i - 1) * (chipW + 3), -32)
		b.get = c[2]
		b:SetScript("OnClick", function() c[3](); Refresh(true) end)
		b:HookScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine(c[4], 1, 1, 1)
			GameTooltip:Show()
		end)
		b:HookScript("OnLeave", function() GameTooltip:Hide() end)
		mid.chips[i] = b
	end

	listObj = createList(mid)
	listObj.scroll:SetPoint("TOPLEFT", 6, -70)
	listObj.scroll:SetPoint("BOTTOMRIGHT", -14, 8)

	-- right: details
	det = CreateFrame("Frame", nil, win)
	det:SetPoint("TOPLEFT", mid, "TOPRIGHT", 8, 0)
	det:SetPoint("BOTTOMRIGHT", -12, 12)
	T.Glass(det, "panel")
	det.empty = T.Text(det, 12, "muted")
	det.empty:SetPoint("CENTER")
	det.empty:SetWidth(220)
	det.empty:SetText(L["Select a mob to see where it spawns.\n\nThe pin at the end of a row tracks it; right-click a row for more."])

	local c = CreateFrame("Frame", nil, det)
	c:SetPoint("TOPLEFT", 10, -8)
	c:SetPoint("BOTTOMRIGHT", -10, 8)
	det.content = c
	det.name = T.Text(c, 19, "title")
	det.name:SetPoint("TOPLEFT", 0, -2)
	det.name:SetPoint("RIGHT", 0, 0)
	det.name:SetJustifyH("LEFT")
	det.name:SetWordWrap(false)
	det.sub = T.Text(c, 11, "muted")
	det.sub:SetPoint("TOPLEFT", det.name, "BOTTOMLEFT", 0, -2)
	local function line(anchor, size)
		local fs = T.Text(c, size or 11)
		fs:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -4)
		fs:SetPoint("RIGHT", c, "RIGHT", 0, 0)
		fs:SetJustifyH("LEFT")
		fs:SetWordWrap(false)
		return fs
	end
	det.level = line(det.sub, 12)
	det.counts = line(det.level)
	det.timers = line(det.counts)
	det.drops = line(det.timers)
	-- hover the drops line for the full list
	local dropsHit = CreateFrame("Frame", nil, c)
	dropsHit:SetAllPoints(det.drops)
	dropsHit:EnableMouse(true)
	dropsHit:SetScript("OnEnter", function(self)
		local ids = det.dropIDs or {}
		local skins = state.selected and ns:SkinsOf(state.selected) or {}
		if #ids == 0 and #skins == 0 then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Drops"])
		local any = #skins > 0
		for i = 1, math.min(#ids, 25) do
			local chance, _, kills = ns:DropRate(ids[i], state.selected)
			if chance then any = true end
			local each = ns.MarketPrice and ns:MarketPrice(ids[i])
			GameTooltip:AddDoubleLine("|T" .. itemIcon(ids[i]) .. ":0|t " .. itemColoredName(ids[i]) .. (each and (ns.Hex("faint") .. "  " .. ns.MoneyText(each, true) .. "|r") or ""),
				chance and (ns.ChanceText(chance, kills) .. ns.Hex("faint") .. " / " .. kills .. "|r") or "", 1, 1, 1, 1, 1, 1)
		end
		if #skins > 0 then
			GameTooltip:AddLine(" ")
			GameTooltip:AddLine(L["Skinning"])
			for i = 1, math.min(#skins, 10) do
				local sk = skins[i]
				local each = ns.MarketPrice and ns:MarketPrice(sk[1])
				GameTooltip:AddDoubleLine("|T" .. itemIcon(sk[1]) .. ":0|t " .. itemColoredName(sk[1]) .. (each and (ns.Hex("faint") .. "  " .. ns.MoneyText(each, true) .. "|r") or ""),
					ns.ChanceText(sk[2], sk[3]) .. ns.Hex("faint") .. " / " .. sk[3] .. "|r", 1, 1, 1, 1, 1, 1)
			end
		end
		local loot, skin = ns.MobWorth and ns:MobWorth(state.selected)
		if loot and (loot > 0 or (skin or 0) > 0) then
			GameTooltip:AddLine(" ")
			GameTooltip:AddDoubleLine(L["Worth per kill"], ns.MoneyText(loot) .. ((skin or 0) > 0 and (ns.Hex("faint") .. "  +" .. ns.MoneyText(skin) .. " " .. L["skinned"] .. "|r") or ""), 0.6, 0.8, 1, 1, 1, 1)
		end
		if any then GameTooltip:AddLine(L["Chance / kills counted by players (WoW Forever data pack). ~ = few kills, rough."], 0.6, 0.6, 0.6, true) end
		if #ids > 25 then GameTooltip:AddLine("+" .. (#ids - 25) .. L[" more"], 0.6, 0.6, 0.6) end
		GameTooltip:Show()
	end)
	dropsHit:SetScript("OnLeave", function() GameTooltip:Hide() end)

	-- zone switcher
	det.prev = T.Button(c, "<", 22, 20, "ghost")
	det.prev:SetPoint("TOPLEFT", det.drops, "BOTTOMLEFT", 0, -8)
	det.next = T.Button(c, ">", 22, 20, "ghost")
	det.next:SetPoint("LEFT", det.prev, "RIGHT", 3, 0)
	det.zone = T.Text(c, 12, "gold")
	det.zone:SetPoint("LEFT", det.next, "RIGHT", 7, 0)
	det.zone:SetPoint("RIGHT", c, "RIGHT", 0, 0)
	det.zone:SetJustifyH("LEFT")
	det.zone:SetWordWrap(false)
	det.prev:SetScript("OnClick", function()
		local n = state.mapList and #state.mapList or 1
		state.mapIdx = ((state.mapIdx - 2) % n) + 1
		updateDetail()
	end)
	det.next:SetScript("OnClick", function()
		local n = state.mapList and #state.mapList or 1
		state.mapIdx = (state.mapIdx % n) + 1
		updateDetail()
	end)

	-- map preview: a gold-framed scrying glass
	local pv = CreateFrame("Button", nil, c)
	pv:SetSize(PREVIEW_W + 4, PREVIEW_H + 4)
	pv:SetPoint("TOPLEFT", det.prev, "BOTTOMLEFT", 0, -6)
	pv.frameEdge = T.Edge(pv, "OVERLAY", 5, 1, 1, 1, 1)
	pv.frameEdge:SetRole("border", 0.9)
	pv.canvas = CreateFrame("Frame", nil, pv)
	pv.canvas:SetPoint("TOPLEFT", 2, -2)
	pv.canvas:SetSize(PREVIEW_W, PREVIEW_H)
	pv.canvas:SetClipsChildren(true)
	local bg = pv.canvas:CreateTexture(nil, "BACKGROUND", nil, -8)
	bg:SetAllPoints()
	bg:SetColorTexture(0.05, 0.05, 0.08, 1)
	local tint = pv.canvas:CreateTexture(nil, "ARTWORK", nil, 7)
	tint:SetAllPoints()
	T.Gradient(tint, "VERTICAL", 0, 0, 0, 0.18, 0, 0, 0, 0)
	local glare = pv.canvas:CreateTexture(nil, "ARTWORK", nil, 7)
	glare:SetPoint("TOPLEFT"); glare:SetPoint("TOPRIGHT"); glare:SetPoint("BOTTOM", pv.canvas, "CENTER", 0, 20)
	T.Gradient(glare, "VERTICAL", 1, 1, 1, 0, 1, 1, 1, 0.06)
	pv.noArt = T.Text(pv.canvas, 11, "muted")
	pv.noArt:SetPoint("CENTER")
	pv.noArt:SetText(L["(map image unavailable)"])
	pv.zoom = T.Text(pv.canvas, 10, "faint")
	pv.zoom:SetPoint("BOTTOMRIGHT", -5, 4)
	pv.player = pv.canvas:CreateTexture(nil, "OVERLAY", nil, 7)
	pv.player:SetSize(7, 7)
	pv.player:SetColorTexture(0.4, 1, 1, 1)
	pv:SetScript("OnClick", function()
		local m = state.mapList and state.mapList[state.mapIdx]
		if state.selected and m then ns:Preview(state.selected, m[1]) end
	end)
	pv:SetScript("OnEnter", function(self)
		self.frameEdge:SetColor(T.C("accent", 1))
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Click to open on the world map"], 1, 1, 1)
		GameTooltip:AddLine(L["Big icons: your sightings. Small: database."], 0.8, 0.8, 0.8)
		GameTooltip:AddLine(L["Faded icons: killed recently, probably not back yet"], 0.8, 0.8, 0.8)
		GameTooltip:AddLine(L["Lines: patrol routes. Cyan square: you"], 0.4, 1, 1)
		if view.z > 1 then GameTooltip:AddLine(L["Zoomed in on the spawns"], 0.8, 0.8, 0.8) end
		GameTooltip:Show()
	end)
	pv:SetScript("OnLeave", function(self)
		self.frameEdge:SetColor(T.C("border", 0.9))
		GameTooltip:Hide()
	end)
	det.preview = pv

	-- actions: one big Track button, then small icon buttons for the rest (only the ones that apply)
	det.track = T.Button(c, L["Track"], PREVIEW_W + 4, 28, "primary")
	det.track.fontSize = 13
	det.track:SetPoint("TOPLEFT", pv, "BOTTOMLEFT", 0, -10)
	det.track:SetScript("OnClick", function()
		if state.tab == "gathering" then
			if state.nodeSel then ns:SetNodeShown(state.nodeSel, not ns:NodeShown(state.nodeSel)) end
		elseif state.selected then ns:ToggleTrack(state.selected) end
	end)
	local function currentMap()
		local m = state.mapList and state.mapList[state.mapIdx]
		return m and m[1]
	end
	local function iconButton(icon, tip, onClick)
		local b = T.Button(c, "", 38, 30)
		b.img = b:CreateTexture(nil, "ARTWORK")
		b.img:SetSize(20, 20)
		b.img:SetPoint("CENTER")
		b.img:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		b.img:SetTexture(icon)
		b.tip = tip
		b:SetScript("OnClick", onClick)
		b:HookScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			local t = type(self.tip) == "function" and self.tip() or self.tip
			GameTooltip:AddLine(t[1], 1, 1, 1)
			if t[2] then GameTooltip:AddLine(t[2], 0.8, 0.8, 0.8, true) end
			GameTooltip:Show()
		end)
		b:HookScript("OnLeave", function() GameTooltip:Hide() end)
		return b
	end
	local I = ns.MENU_ICON
	det.showMap = iconButton(I.map, function()
		return { state.tab == "gathering" and L["Open map"] or L["Show on map"], state.tab ~= "gathering" and L["Shows its spawns on the world map without tracking it"] or nil }
	end, function()
		local m = currentMap()
		if state.tab == "gathering" then
			if state.nodeSel and m then
				ns:SetNodeShown(state.nodeSel, true)
				if not InCombatLockdown() then
					if not WorldMapFrame:IsShown() then ToggleWorldMap() end
					WorldMapFrame:SetMapID(m)
				end
			end
		elseif state.selected then ns:Preview(state.selected, m) end
	end)
	det.way = iconButton(I.way, function()
		return { state.tab == "gathering" and L["Waypoint to the nearest one"] or L["Waypoint to nearest spawn"] }
	end, function()
		if state.tab == "gathering" then
			if state.nodeSel then
				local m, x, y = ns:NearestNode(state.nodeSel)
				if m then ns:WaypointAt(m, x, y, state.nodeSel) else ns:Print(L["None in your zone."]) end
			end
		elseif state.selected then ns:SetWaypoint(state.selected) end
	end)
	det.route = iconButton(I.route, function()
		return { L["Farm route"], state.tab == "gathering" and L["A short loop through them in the zone shown"] or L["A short loop through this mob's spawns in the zone shown"] }
	end, function()
		if state.tab == "gathering" then
			if state.nodeSel then ns:RouteForNode(state.nodeSel, currentMap()) end
		elseif state.selected then ns:RouteForMob(state.selected, currentMap()) end
	end)
	det.watch = iconButton(I.watch, function()
		local on = state.selected and ns.db.watchlist[state.selected]
		return { on and L["Unwatch"] or L["Watch rare"], L["With rare alerts set to Watchlist, only watched rares alert you."] }
	end, function() if state.selected then ns:ToggleWatch(state.selected) end end)
	det.forget = iconButton(I.forget, { L["Forget my data"], L["Deletes your own sightings of this mob (the database keeps its spots)"] }, function()
		local id = state.selected
		if id and ns.db.mobs[id] then
			ns.db.mobs[id] = nil
			ns:Print(L["Forgot your recordings of "] .. (ns:MobInfo(id) and ns:MobInfo(id).name or id))
			ns:Notify()
		end
	end)
	det.more = iconButton("Interface\\Icons\\INV_Misc_Gear_01", { L["More"], L["Everything you can do with it (same as right-clicking it in the list)"] }, function()
		if state.tab == "gathering" then
			if state.nodeSel then ns:NodeMenu(state.nodeSel, currentMap()) end
		elseif state.selected then ns:MobMenu(state.selected, currentMap(), { noDetails = true }) end
	end)
	det.actions = { det.showMap, det.way, det.route, det.watch, det.forget, det.more }
	-- lays out the icon buttons that are shown, left to right under Track
	function det:PlaceActions()
		local prevB
		for _, b in ipairs(self.actions) do
			if b:IsShown() then
				b:ClearAllPoints()
				if prevB then b:SetPoint("LEFT", prevB, "RIGHT", 6, 0) else b:SetPoint("TOPLEFT", self.track, "BOTTOMLEFT", 0, -8) end
				prevB = b
			end
		end
	end

	settingsPanel = buildSettings(win)
	settingsPanel:Hide()

	win:SetScript("OnShow", function()
		if not state.tab then state.tab = next(ns.db.tracked) and "tracked" or "nearby" end
		ns:ApplyCompact()
		layout()
		Refresh(true)
	end)
	win:Hide()
end

-- compact: icon-only sidebar and the list; full: everything
local COMPACT_SIDE = 36
function ns:ApplyCompact()
	if not win then return end
	local s = self.db.settings
	local c = s.compact and true or false
	local side = c and COMPACT_SIDE or SIDEBAR
	for _, b in ipairs(win.navButtons) do
		b:SetWidth(side)
		b.label:SetAlpha(c and 0 or 1)
	end
	win.rail:SetWidth(side)
	win.targetBtn:SetShown(not c)
	win.recBtn:SetShown(not c)
	mid:ClearAllPoints()
	mid:SetPoint("TOPLEFT", side + 4, -46)
	mid:SetPoint("BOTTOMLEFT", side + 4, 12)
	mid:SetWidth(LIST_W)
	win.title:SetShown(not c)
	win.search:ClearAllPoints()
	if c then
		win.search:SetPoint("TOPLEFT", 40, -9)
		win.search:SetPoint("RIGHT", win, "RIGHT", -70, 0)
	else
		win.search:SetWidth(220)
		win.search:SetPoint("TOPRIGHT", -70, -9)
	end
	win.compactBtn.img:SetTexture(c and "Interface\\Buttons\\UI-Panel-BiggerButton-Up" or "Interface\\Buttons\\UI-Panel-SmallerButton-Up")
	local w = c and (side + 4 + LIST_W + 12) or (s.windowW or W)
	local h = c and (s.compactH or 480) or (s.windowH or H)
	if win.SetResizeBounds then
		pcall(win.SetResizeBounds, win, c and w or MIN_W, c and 360 or MIN_H, c and w or MAX_W, MAX_H)
	elseif win.SetMinResize then
		pcall(win.SetMinResize, win, c and w or MIN_W, c and 360 or MIN_H)
		pcall(win.SetMaxResize, win, c and w or MAX_W, MAX_H)
	end
	win:SetSize(w, h)
end

function ns:SetCompact(on)
	self.db.settings.compact = on and true or false
	if not win then return end
	self:ApplyCompact()
	layout()
	Refresh(true)
end

function ns:ToggleWindow(tab)
	if not win then build() end
	if tab then
		if tab ~= state.tab then selectMob(nil) end
		state.tab = tab
		if win:IsShown() then Refresh(true) else win:Show() end
		return
	end
	win:SetShown(not win:IsShown())
end

-- open the window with a mob selected
function ns:ShowMob(npcID)
	if not win then build() end
	selectMob(npcID)
	if not state.tab or state.tab == "settings" then state.tab = "search" end
	if win:IsShown() then Refresh() else win:Show() end
end

-- open the loot search on an item's droppers
function ns:ShowItem(itemID)
	if not win then build() end
	state.tab, state.searchMode, state.item = "search", "items", itemID
	if win:IsShown() then Refresh(true) else win:Show() end
end
