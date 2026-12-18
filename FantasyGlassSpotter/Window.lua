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
		row.right = T.Text(row, 11, "muted")
		row.right:SetPoint("RIGHT", -4, 0)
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
				row.icon:Show()
			else
				row.icon:Hide()
			end
			row.text:SetText(it.text or "")
			row.right:SetText(it.right or "")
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

local function paintTiles(mapID)
	local pv = det.preview
	for _, t in ipairs(tiles) do t:Hide() end
	for _, d in ipairs(dots) do d:Hide() end
	pv.player:Hide()
	pv.noArt:Hide()
	if pv.lines then pv.lines:Begin() end
	local okL, layers = pcall(C_Map.GetMapArtLayers, mapID)
	local okT, textures = pcall(C_Map.GetMapArtLayerTextures, mapID, 1)
	local L = okL and layers and layers[1]
	if L and okT and textures and #textures > 0 and L.tileWidth and L.tileWidth > 0 then
		local cols = math.ceil(L.layerWidth / L.tileWidth)
		local tw = PREVIEW_W * L.tileWidth / L.layerWidth
		local th = PREVIEW_H * L.tileHeight / L.layerHeight
		for i, fileID in ipairs(textures) do
			local t = tiles[i]
			if not t then t = pv.canvas:CreateTexture(nil, "BACKGROUND"); tiles[i] = t end
			local c, r = (i - 1) % cols, math.floor((i - 1) / cols)
			t:SetTexture(fileID)
			t:SetSize(tw, th)
			t:ClearAllPoints()
			t:SetPoint("TOPLEFT", pv.canvas, "TOPLEFT", c * tw, -r * th)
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
	d:SetPoint("CENTER", pv.canvas, "TOPLEFT", x * PREVIEW_W, -y * PREVIEW_H)
	d:Show()
end

local function paintPlayer(mapID)
	local pv = det.preview
	local pm, px, py = ns.PlayerMapPos()
	if pm == mapID then
		pv.player:ClearAllPoints()
		pv.player:SetPoint("CENTER", pv.canvas, "TOPLEFT", px * PREVIEW_W, -py * PREVIEW_H)
		pv.player:Show()
	end
end

local function drawPreview(npcID, mapID)
	local pv = det.preview
	paintTiles(mapID)
	-- patrol routes
	if not pv.lines then pv.lines = ns.Lines.New(pv.canvas, "OVERLAY") end
	pv.lines:Begin()
	ns.Lines.DrawRoutes(pv.lines, pv.canvas, npcID, function(src, x, y)
		if src == mapID then return x * PREVIEW_W, y * PREVIEW_H end
	end, 1.5, 0.9)
	-- spawn dots (dim ones that are probably still dead)
	local icon = ns.ICON_PATH .. (ns.db.tracked[npcID] or 8)
	local pts = ns:PointsFor(npcID, mapID)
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
end

local function drawNodePreview(name, mapID)
	paintTiles(mapID)
	local icon = ns:NodeIcon(name)
	local pts = ns:NodePoints(name, mapID)
	for i = 1, math.min(#pts, 400) do paintDot(i, pts[i].x, pts[i].y, icon, 8, 1) end
	paintPlayer(mapID)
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
		det.empty:SetText(L["Click a herb, ore or chest type to show it on your maps.\n\nShift-click one for a farming route."])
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
	det.showMap:SetText(L["Open map"])
	det.way:SetText(L["Nearest"])
	det.way:SetEnabled(dist ~= nil)
	det.forget:SetText(L["Farm route"])
	det.forget:SetEnabled(mapID ~= nil)
	det.watch:Hide()
	det.log:Hide()
end

local function updateDetail()
	if state.tab == "gathering" then return updateNodeDetail() end
	det.empty:SetText(L["Select a mob to see where it spawns.\n\nShift-click a mob in the list to track it."])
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

	-- what it drops
	local drops = ns:DropsOf(id)
	det.dropIDs = drops
	if #drops > 0 then
		local names = {}
		for i = 1, math.min(3, #drops) do names[i] = itemColoredName(drops[i]) end
		det.drops:SetText(L["Drops: "] .. table.concat(names, ", ") .. (#drops > 3 and ("  " .. ns.Hex("faint") .. "+" .. (#drops - 3) .. L[" more|r"]) or ""))
	else
		det.drops:SetText(ns.Hex("faint") .. L["No known drops|r"])
	end

	-- maps this mob is on, most points first
	local counts = {}
	for m in pairs(ns:MapsFor(id)) do counts[m] = #ns:PointsFor(id, m) end
	local maps = sortedMaps(counts)
	local mapID = applyMapList(maps)
	if mapID then drawPreview(id, mapID) end

	det.track:SetText(ns.db.tracked[id] and L["Untrack"] or L["Track"])
	det.showMap:SetText(L["Show on map"])
	det.way:SetText(L["Waypoint"])
	det.forget:SetText(L["Forget my data"])
	det.log:SetText(L["Farm route"])
	det.watch:Show()
	det.log:Show()
	det.showMap:SetEnabled(#maps > 0)
	det.way:SetEnabled(#maps > 0)
	det.log:SetEnabled(#maps > 0)
	det.forget:SetEnabled(ns.db.mobs[id] ~= nil)
	local rare = ns:IsRareClass(info.class) or ns.db.watchlist[id]
	det.watch:SetEnabled(rare and true or false)
	det.watch:SetText(ns.db.watchlist[id] and L["Unwatch"] or L["Watch rare"])
end

local function selectMob(id, preferMap)
	state.selected = id
	state.mapIdx = 1
	state.preferMap = preferMap
end

---------------------------------------------------------------------------
-- List contents per tab
---------------------------------------------------------------------------
local Refresh

local ROW_TIP = {
	{ L["Click: show details"], 0.4, 0.8, 1 },
	{ L["Shift-click: track / untrack"], 0.4, 0.8, 1 },
	{ L["Right-click: waypoint to nearest spawn"], 0.4, 0.8, 1 },
}

local function mobItem(id, mapID, filtered)
	local info = ns:MobInfo(id)
	if not info then return nil end
	if filtered and not passFilters(id, info) then return nil end
	local icon = ns.db.tracked[id]
	local right
	if mapID then
		right = tostring(#ns:PointsFor(id, mapID))
	else
		right = tostring((ns:MobStats(id)))
	end
	return {
		text = coloredName(info) .. ns.Hex("faint") .. ns.LevelText(info) .. "|r",
		right = right,
		icon = icon and (ns.ICON_PATH .. icon) or nil,
		selected = state.selected == id,
		tooltip = ROW_TIP,
		onClick = function(button)
			if button == "RightButton" then
				ns:SetWaypoint(id)
			elseif IsShiftKeyDown() then
				ns:ToggleTrack(id)
			else
				selectMob(id, mapID)
				Refresh()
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

local function buildItems()
	local tab = state.tab
	if tab == "tracked" then
		mid.header:SetText(L["Tracked mobs"])
		local ids = {}
		for id in pairs(ns.db.tracked) do ids[#ids + 1] = id end
		local items = mobItems(ids)
		table.sort(items, function(a, b) return a.sortName < b.sortName end)
		if #items == 0 then return message(L["Nothing tracked yet. Find a mob under This Zone, Zones or Search and shift-click it."]) end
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
					onClick = function() state.zone = z.mapID; Refresh(true) end,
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
			items[#items + 1] = {
				text = (shown and ns.Hex("text") or ns.Hex("dim")) .. name .. "|r" .. (d[2] > 0 and (ns.Hex("faint") .. " (" .. d[2] .. ")|r") or ""),
				right = here > 0 and (ns.Hex("good") .. here .. L[" here|r"]) or tostring(ns:NodeCount(name)),
				icon = ns:NodeIcon(name),
				iconAlpha = shown and 1 or 0.45,
				selected = shown,
				tooltip = {
					{ L["Click: show / hide on your maps"], 0.4, 0.8, 1 },
					{ L["Shift-click: farming route through them"], 0.4, 0.8, 1 },
					{ L["Right-click: waypoint to the nearest one"], 0.4, 0.8, 1 },
				},
				onClick = function(button)
					state.nodeSel = name
					if button == "RightButton" then
						local m, x, y = ns:NearestNode(name)
						if m then ns:WaypointAt(m, x, y, name) else ns:Print(L["No "] .. name .. L[" in your zone."]) end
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
		if state.searchMode == "items" and state.item then
			-- mobs that drop the chosen item
			mid.header:SetText(itemColoredName(state.item))
			local items = mobItems(ns:DroppersOf(state.item), nil, true)
			table.sort(items, byLevel)
			if #items == 0 then return message(L["No droppers match the filters."]) end
			return items
		end
		mid.header:SetText("")
		local q = mid.search:GetText()
		if state.searchMode == "items" then
			if q == "" then return message(L["Type an item name, e.g. Runecloth. Lists which mobs drop it (no drop rates)."]) end
			local items = {}
			for _, itemID in ipairs(ns:FindItems(q, MAX_ROWS)) do
				items[#items + 1] = {
					text = itemColoredName(itemID),
					right = tostring(#ns:DroppersOf(itemID)),
					icon = itemIcon(itemID),
					itemID = itemID,
					onClick = function() state.item = itemID; Refresh(true) end,
				}
			end
			if #items == 0 then return message(L["No item with known droppers matches."]) end
			return items
		end
		if q == "" then return message(L["Type a mob name or NPC ID."]) end
		local items = mobItems(ns:FindMobs(q), nil, true)
		if #items == 0 then return message(L["No matches (check the filters below)."]) end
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
	local isSettings = state.tab == "settings"
	settingsPanel:SetShown(isSettings)
	mid:SetShown(not isSettings)
	det:SetShown(not isSettings)
	if isSettings then
		settingsPanel:Update()
		return
	end
	local search = state.tab == "search"
	local droppers = search and state.searchMode == "items" and state.item ~= nil
	mid.search:SetShown(search and not droppers)
	mid.modeMobs:SetShown(search and not droppers)
	mid.modeItems:SetShown(search and not droppers)
	mid.modeMobs:SetSelected(state.searchMode == "mobs")
	mid.modeItems:SetSelected(state.searchMode == "items")
	mid.header:SetShown(not search or droppers)
	mid.back:SetShown((state.tab == "zones" and state.zone ~= nil) or droppers)
	mid.back:SetText(droppers and L["< Items"] or L["< Zones"])
	mid.mapAll:SetShown(droppers)
	mid.routeItem:SetShown(droppers)
	-- the header gets all the room the buttons beside it leave
	local room = 8
	for _, b in ipairs({ mid.back, mid.mapAll, mid.routeItem }) do if b:IsShown() then room = room + b:GetWidth() + 4 end end
	mid.header:SetPoint("RIGHT", -room, 0)
	local gathering = state.tab == "gathering"
	for _, b in ipairs(mid.kindBtns) do b:SetShown(gathering) end
	if gathering then mid.header:Hide() end
	local chips = state.tab ~= "tracked" and state.tab ~= "gathering" and not (search and state.searchMode == "items" and not droppers)
	for _, c in ipairs(mid.chips) do
		c:SetShown(chips)
		c:SetSelected(c.get())
	end
	listObj:SetItems(buildItems(), resetScroll)
	updateDetail()
end

local pending = false
ns:OnChange(function()
	if not win or not win:IsShown() or pending then return end
	pending = true
	C_Timer.After(0.3, function() pending = false; Refresh() end)
end)

local function setTab(key)
	state.tab = key
	if key == "search" and not state.item then mid.search:SetFocus() else mid.search:ClearFocus() end
	Refresh(true)
end

---------------------------------------------------------------------------
-- Layout (runs on resize)
---------------------------------------------------------------------------
local function layout()
	if not det or not det.preview then return end
	local dw = det:GetWidth() - 20
	local dh = det:GetHeight() - 262
	PREVIEW_W = math.max(200, math.min(dw, dh * 1.5))
	PREVIEW_H = PREVIEW_W / 1.5
	det.preview:SetSize(PREVIEW_W + 4, PREVIEW_H + 4)
	det.preview.canvas:SetSize(PREVIEW_W, PREVIEW_H)
	local half = math.floor((PREVIEW_W + 4 - 6) / 2)
	for _, b in ipairs({ det.track, det.showMap, det.way, det.forget, det.watch, det.log }) do b:SetWidth(half) end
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

	local title = T.Text(p, 18, "title")
	title:SetPoint("TOPLEFT", 16, -12)
	title:SetText(L["Settings"])

	local COLS = {
		{
			{ "record", L["Record mobs I see"], L["Save spawn points when you target, mouse over or see a mob's nameplate. Turn off to only view data."] },
			{ "bundled", L["Use the spawn database"], L["Include the bundled database (Classic spawns converted to WoW: Forever maps by QuestieDB)."] },
			{ "acceptShared", L["Accept shared sightings"], L["Store sightings that party, raid or guild members running Fantasy Glass Spotter send you."] },
			{ "shareParty", L["Share with my party / raid"], L["Send sightings and kills of tracked mobs and rares to group members running Fantasy Glass Spotter."] },
			{ "shareGuild", L["Share with my guild"], L["Same, with your guild. Off by default."] },
			{ "groupRareAlerts", L["Alert on rares others spot"], L["Alert when a group or guild member's Fantasy Glass Spotter spots a rare."] },
			{ "vignettes", L["Detect rares from minimap markers"], L["Use the game's rare markers (vignettes) to spot rares early and get their exact position."] },
			{ "livePins", L["Live pins for rares in view"], L["While a rare's marker is up, show where it is right now on the world map and ring it on the minimap."] },
			{ "ignoreCritters", L["Don't record critters"] },
			{ "otherAddons", L["Spots from other add-ons"], L["Show spawn spots that other installed add-ons know (Questie, AetherGuide) where you and the database have none."] },
			{ "timerPanel", L["Rare timer panel"], L["A small on-screen panel with your tracked and watched mobs: up now, back in ~Xm, ..."] },
		},
		{
			{ "worldmap", L["Pins on the world map"] },
			{ "routes", L["Patrol routes"], L["Draw the paths that patrolling mobs walk."] },
			{ "minimap", L["Pins on the minimap"] },
			{ "edgeArrow", L["Minimap arrow to nearest spawn"], L["When no tracked spawn is on the minimap, an arrow on its rim points at the nearest one."] },
			{ "mapSearch", L["Search bar on the world map"], L["A glass search box in the world map's corner."] },
			{ "showAll", L["Show every recorded mob on the map"], L["Not just tracked ones. Untracked mobs show as faded skulls."] },
			{ "alert", L["Alert when a tracked mob is nearby"] },
			{ "sound", L["Play a sound with alerts"] },
			{ "minimapButton", L["Minimap button"] },
			{ "routeAutoAdvance", L["Farm route: auto next stop"], L["Move the route's waypoint on when you reach each stop."] },
		},
	}
	for ci, col in ipairs(COLS) do
		local y = -44
		for _, opt in ipairs(col) do
			local key, label, tip = opt[1], opt[2], opt[3]
			local cb = T.Check(p, label)
			cb:SetPoint("TOPLEFT", ci == 1 and 18 or 300, y)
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
			y = y - 24
		end
	end

	-- pin size and window scale
	local function stepper(labelX, y, getText, onStep)
		local label = T.Text(p, 12)
		label:SetPoint("TOPLEFT", labelX, y)
		local minus = T.Button(p, "-", 24, 20)
		local plus = T.Button(p, "+", 24, 20)
		plus:SetPoint("LEFT", minus, "RIGHT", 4, 0)
		minus:SetScript("OnClick", function() onStep(-1); p:Update() end)
		plus:SetScript("OnClick", function() onStep(1); p:Update() end)
		local room = 0
		return function()
			label:SetText(getText())
			-- the buttons sit after the longest text this stepper has shown, so they never cover it
			room = math.max(room, 150, math.ceil(label:GetStringWidth() or 0) + 12)
			minus:ClearAllPoints()
			minus:SetPoint("TOPLEFT", labelX + room, y + 3)
		end
	end
	p.updPin = stepper(18, -308, function() return L["Map pin size:  "] .. ns.db.settings.pinSize end, function(d)
		local s = ns.db.settings
		s.pinSize = math.max(8, math.min(32, s.pinSize + d * 2))
		ns:Notify()
	end)
	p.updScale = stepper(300, -308, function() return string.format(L["Window scale:  %d%%"], math.floor(ns.db.settings.windowScale * 100 + 0.5)) end, function(d)
		local s = ns.db.settings
		s.windowScale = math.max(0.7, math.min(1.4, (s.windowScale or 1) + d * 0.05))
		win:SetScale(s.windowScale)
	end)

	-- rare alerts: mode chips + cooldown
	local rl = T.Text(p, 12)
	rl:SetPoint("TOPLEFT", 18, -338)
	rl:SetText(L["Rare alerts:"])
	p.modeChips = {}
	local MODES = { { "all", L["All rares"], 74 }, { "watchlist", L["Watchlist"], 74 }, { "off", L["Off"], 40 } }
	local prev
	for _, m in ipairs(MODES) do
		local b = T.Chip(p, m[2], m[3], 20)
		if prev then b:SetPoint("LEFT", prev, "RIGHT", 4, 0) else b:SetPoint("TOPLEFT", 100, -335) end
		b:SetScript("OnClick", function() ns.db.settings.rareAlerts = m[1]; p:Update() end)
		b:HookScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine(m[1] == "all" and L["Alert for every rare you or your group spot"]
				or m[1] == "watchlist" and L["Only rares on your watchlist (Watch button in a rare's details, or shift-click in the rare log)"]
				or L["No rare alerts (tracked mobs still alert)"], 1, 1, 1, true)
			GameTooltip:Show()
		end)
		b:HookScript("OnLeave", function() GameTooltip:Hide() end)
		b.mode = m[1]
		p.modeChips[#p.modeChips + 1] = b
		prev = b
	end
	p.updCd = stepper(300, -338, function()
		local cd = ns.db.settings.rareCooldown or 10
		return L["Same-rare cooldown:  "] .. (cd == 0 and "none" or (cd .. L[" min"]))
	end, function(d)
		local st = ns.db.settings
		st.rareCooldown = math.max(0, math.min(60, (st.rareCooldown or 10) + d * 5))
	end)

	local div = T.Divider(p, 540)
	div:SetPoint("TOPLEFT", 16, -368)

	local dataTitle = T.Text(p, 16, "title")
	dataTitle:SetPoint("TOPLEFT", 16, -378)
	dataTitle:SetText(L["Data"])
	local stats = T.Text(p, 12)
	stats:SetPoint("TOPLEFT", 18, -402)
	stats:SetPoint("RIGHT", -16, 0)
	stats:SetJustifyH("LEFT")
	p.stats = stats

	local share = T.Button(p, L["Share sightings..."], 140, 24, "primary")
	share:SetPoint("BOTTOMLEFT", 16, 44)
	share:SetScript("OnClick", function() ns:ToggleShare() end)
	local report = T.Button(p, L["Report a problem"], 140, 24)
	report:SetPoint("LEFT", share, "RIGHT", 8, 0)
	report:SetScript("OnClick", function() ns:ToggleReport() end)
	local welcome = T.Button(p, L["Welcome"], 90, 24)
	welcome:SetPoint("LEFT", report, "RIGHT", 8, 0)
	welcome:SetScript("OnClick", function() ns:ShowWelcome() end)
	local contribute = T.Button(p, L["Contribute data..."], 140, 24)
	contribute:SetPoint("BOTTOMLEFT", share, "TOPLEFT", 0, 8)
	contribute:SetScript("OnClick", function() ns:ToggleContribute() end)
	contribute:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(L["Help fill the database's gaps with your recordings (opt-in, nothing is sent automatically)"], 1, 1, 1, true)
		GameTooltip:Show()
	end)
	contribute:HookScript("OnLeave", function() GameTooltip:Hide() end)
	local news = T.Button(p, L["What's new"], 140, 24)
	news:SetPoint("LEFT", contribute, "RIGHT", 8, 0)
	news:SetScript("OnClick", function() ns:ShowWhatsNew() end)
	local reset = T.Button(p, L["Delete my data"], 124, 24)
	reset:SetPoint("LEFT", welcome, "RIGHT", 8, 0)
	reset:SetScript("OnClick", function() StaticPopup_Show("FANTASYGLASSSPOTTER_RESET") end)
	reset:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(L["Delete all your recorded sightings, kills and respawn times"], 1, 1, 1, true)
		GameTooltip:Show()
	end)
	reset:HookScript("OnLeave", function() GameTooltip:Hide() end)

	local credit = T.Text(p, 11, "muted")
	credit:SetPoint("BOTTOMLEFT", 16, 12)
	credit:SetPoint("RIGHT", -16, 0)
	credit:SetJustifyH("LEFT")
	credit:SetText(L["Spawn, route, loot and name data: QuestieDB (GPLv3), Classic data converted to WoW: Forever maps. Forever-only or moved mobs may be missing."])

	function p:Update()
		for key, cb in pairs(self.checks) do cb:SetChecked(ns.db.settings[key]) end
		self.updPin()
		self.updScale()
		self.updCd()
		for _, b in ipairs(self.modeChips) do b:SetSelected((ns.db.settings.rareAlerts or "all") == b.mode) end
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
		if ns.aetherGuideLinked then
			lines[#lines + 1] = ns.Hex("accent") .. L["AetherGuide linked|r: its lookups include Spotter's spawn spots."]
		end
		if ns.OpenMap and ns.OpenMap.Present() then
			lines[#lines + 1] = ns.Hex("accent") .. L["OpenMap detected|r: pins and routes follow its seamless map; Fantasy Glass Spotter has switches in its menu."]
		else
			lines[#lines + 1] = ns.Hex("faint") .. L["OpenMap not loaded: using the standard world map.|r"]
		end
		self.stats:SetText(table.concat(lines, "\n"))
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
		s.windowW, s.windowH = math.floor(win:GetWidth()), math.floor(win:GetHeight())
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

	-- middle: list
	mid = CreateFrame("Frame", nil, win)
	mid:SetPoint("TOPLEFT", SIDEBAR + 4, -46)
	mid:SetPoint("BOTTOMLEFT", SIDEBAR + 4, 12)
	mid:SetWidth(LIST_W)
	T.Glass(mid, "panel")

	mid.header = T.Text(mid, 15, "title")
	mid.header:SetPoint("TOPLEFT", 10, -9)
	mid.header:SetPoint("RIGHT", -170, 0)
	mid.header:SetJustifyH("LEFT")
	mid.header:SetWordWrap(false)

	mid.back = T.Chip(mid, L["< Zones"], 64, 20)
	mid.back:SetPoint("TOPRIGHT", -6, -6)
	mid.back:SetScript("OnClick", function()
		if state.tab == "search" then state.item = nil else state.zone = nil end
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
	mid.kindBtns = {}
	local KINDS = {
		{ "herb", L["Herbs"], L["Show all herbs on your maps"] }, { "ore", L["Ore"], L["Show all ore on your maps"] },
		{ "chest", L["Chests"], L["Show all chests on your maps"] }, { "none", L["None"] },
	}
	local kw = math.floor((LIST_W - 12 - 9) / 4)
	for i, k in ipairs(KINDS) do
		local b = T.Chip(mid, k[2], kw, 22)
		b:SetPoint("TOPLEFT", 6 + (i - 1) * (kw + 3), -6)
		b:SetScript("OnClick", function() ns:ShowNodeKind(k[1]); Refresh() end)
		b:HookScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine(k[1] == "none" and L["Hide all herbs, ore and chests"] or k[3], 1, 1, 1)
			GameTooltip:Show()
		end)
		b:HookScript("OnLeave", function() GameTooltip:Hide() end)
		mid.kindBtns[i] = b
	end

	mid.search = T.SearchBox(mid, LIST_W - 16 - 104, 22, L["Search..."])
	mid.search:SetPoint("TOPLEFT", 8, -6)
	mid.search:HookScript("OnTextChanged", function() Refresh(true) end)
	mid.search:SetScript("OnEnterPressed", mid.search.ClearFocus)
	mid.modeItems = T.Chip(mid, L["Items"], 50, 22)
	mid.modeItems:SetPoint("TOPRIGHT", -6, -6)
	mid.modeItems:SetScript("OnClick", function() state.searchMode = "items"; state.item = nil; Refresh(true) end)
	mid.modeMobs = T.Chip(mid, L["Mobs"], 48, 22)
	mid.modeMobs:SetPoint("RIGHT", mid.modeItems, "LEFT", -4, 0)
	mid.modeMobs:SetScript("OnClick", function() state.searchMode = "mobs"; Refresh(true) end)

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
		b:SetPoint("BOTTOMLEFT", 6 + (i - 1) * (chipW + 3), 6)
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
	listObj.scroll:SetPoint("TOPLEFT", 6, -34)
	listObj.scroll:SetPoint("BOTTOMRIGHT", -14, 30)

	-- right: details
	det = CreateFrame("Frame", nil, win)
	det:SetPoint("TOPLEFT", mid, "TOPRIGHT", 8, 0)
	det:SetPoint("BOTTOMRIGHT", -12, 12)
	T.Glass(det, "panel")
	det.empty = T.Text(det, 12, "muted")
	det.empty:SetPoint("CENTER")
	det.empty:SetWidth(220)
	det.empty:SetText(L["Select a mob to see where it spawns.\n\nShift-click a mob in the list to track it."])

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
		local ids = det.dropIDs
		if not ids or #ids == 0 then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Drops (from the database, no rates)"])
		for i = 1, math.min(#ids, 25) do
			GameTooltip:AddLine("|T" .. itemIcon(ids[i]) .. ":0|t " .. itemColoredName(ids[i]))
		end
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
		GameTooltip:Show()
	end)
	pv:SetScript("OnLeave", function(self)
		self.frameEdge:SetColor(T.C("border", 0.9))
		GameTooltip:Hide()
	end)
	det.preview = pv

	-- actions
	local half = math.floor((PREVIEW_W + 4 - 6) / 2)
	det.track = T.Button(c, L["Track"], half, 24, "primary")
	det.track:SetPoint("TOPLEFT", pv, "BOTTOMLEFT", 0, -10)
	det.track:SetScript("OnClick", function()
		if state.tab == "gathering" then
			if state.nodeSel then ns:SetNodeShown(state.nodeSel, not ns:NodeShown(state.nodeSel)) end
		elseif state.selected then ns:ToggleTrack(state.selected) end
	end)
	det.showMap = T.Button(c, L["Show on map"], half, 24)
	det.showMap:SetPoint("LEFT", det.track, "RIGHT", 6, 0)
	det.showMap:SetScript("OnClick", function()
		local m = state.mapList and state.mapList[state.mapIdx]
		if state.tab == "gathering" then
			if state.nodeSel and m then
				ns:SetNodeShown(state.nodeSel, true)
				if not InCombatLockdown() then
					if not WorldMapFrame:IsShown() then ToggleWorldMap() end
					WorldMapFrame:SetMapID(m[1])
				end
			end
		elseif state.selected then ns:Preview(state.selected, m and m[1]) end
	end)
	det.way = T.Button(c, L["Waypoint"], half, 24)
	det.way:SetPoint("TOPLEFT", det.track, "BOTTOMLEFT", 0, -6)
	det.way:SetScript("OnClick", function()
		if state.tab == "gathering" then
			if state.nodeSel then
				local m, x, y = ns:NearestNode(state.nodeSel)
				if m then ns:WaypointAt(m, x, y, state.nodeSel) else ns:Print(L["None in your zone."]) end
			end
		elseif state.selected then ns:SetWaypoint(state.selected) end
	end)
	det.forget = T.Button(c, L["Forget my data"], half, 24)
	det.forget:SetPoint("LEFT", det.way, "RIGHT", 6, 0)
	det.forget:SetScript("OnClick", function()
		if state.tab == "gathering" then
			local m = state.mapList and state.mapList[state.mapIdx]
			if state.nodeSel and m then ns:RouteForNode(state.nodeSel, m[1]) end
			return
		end
		local id = state.selected
		if id and ns.db.mobs[id] then
			ns.db.mobs[id] = nil
			ns:Print(L["Forgot your recordings of "] .. (ns:MobInfo(id) and ns:MobInfo(id).name or id))
			ns:Notify()
		end
	end)

	det.watch = T.Button(c, L["Watch rare"], half, 24)
	det.watch:SetPoint("TOPLEFT", det.way, "BOTTOMLEFT", 0, -6)
	det.watch:SetScript("OnClick", function() if state.selected then ns:ToggleWatch(state.selected) end end)
	det.watch:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Add this rare to your watchlist"], 1, 1, 1)
		GameTooltip:AddLine(L["With rare alerts set to Watchlist, only watched rares alert you."], 0.8, 0.8, 0.8, true)
		GameTooltip:Show()
	end)
	det.watch:HookScript("OnLeave", function() GameTooltip:Hide() end)
	det.log = T.Button(c, L["Farm route"], half, 24)
	det.log:SetPoint("LEFT", det.watch, "RIGHT", 6, 0)
	det.log:SetScript("OnClick", function()
		local m = state.mapList and state.mapList[state.mapIdx]
		if state.selected then ns:RouteForMob(state.selected, m and m[1]) end
	end)
	det.log:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["A short loop through this mob's spawns in the zone shown"], 1, 1, 1, true)
		GameTooltip:Show()
	end)
	det.log:HookScript("OnLeave", function() GameTooltip:Hide() end)

	settingsPanel = buildSettings(win)
	settingsPanel:Hide()

	win:SetScript("OnShow", function()
		if not state.tab then state.tab = next(ns.db.tracked) and "tracked" or "nearby" end
		layout()
		Refresh(true)
	end)
	win:Hide()
end

function ns:ToggleWindow(tab)
	if not win then build() end
	if tab then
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
