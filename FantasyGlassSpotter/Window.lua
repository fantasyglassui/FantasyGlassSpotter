-- Fantasy Glass Spotter: main window, in the Frosted HUD look
-- A header (emblem, title, what you're looking at, search), a sidebar (Spawns, Tracked, Rares, Zones,
-- Gathering, Farm, Settings) and a page: a list of mobs with their details beside it (a small map of
-- their spawns, respawn, drops and actions), the herbs and ore to show, the best places to farm, the
-- rares with their timers, or the settings.

local ADDON, ns = ...
local L = ns.L

local W, H = 960, 600
local MIN_W, MIN_H, MAX_W, MAX_H = 860, 540, 1500, 1050
local SIDEBAR = 168
local PAD = 16
local DET_W = 300
local ROW_H, ROW_SUB_H, ROW_HEAD_H, ROW_GAP = 34, 46, 28, 2
local MAX_ROWS = 400
local PREVIEW_W, PREVIEW_H = DET_W, 130

local win, body, mid, det, settingsPanel, listObj, gath, farmCard, raresTop
local tabButtons = {}
local library,libraryQuery
local spawnBook,spawnRequest,spawnMode
local gatherBook,gatherRequest
local state = {
	tab = nil, zone = nil, selected = nil, mapList = nil, mapIdx = 1,
	searchMode = "mobs", item = nil, rareView = "live",
}

local RANK_COLOR = { elite = "f2c76b", rareelite = "9fc4ff", rare = "d0d4dc", worldboss = "ff9a4a" }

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
-- The list: rows with a glass marker (or an icon), a name with its level and zone, an optional
-- second line, a number on the right and a star that tracks the mob
---------------------------------------------------------------------------
-- an item: { text, sub, right, rightRole, npcID, mapID, marker = { mark, class }, node = { icon, kind },
--   icon, head (a small capitals heading), selected, dim, onClick(button), tooltip, itemID }
local function rowHeight(it)
	if it.head then return ROW_HEAD_H end
	if it.msg then return 64 end
	return it.sub and ROW_SUB_H or ROW_H
end

local function createList(parent, width)
	local T = ns.Theme
	local area = T.Scroll(parent, width or 400, ROW_H * 3)
	local content = area.content
	local rows = {}
	local obj = { scroll = area.scroll, area = area, content = content }

	local function makeRow(i)
		local row = CreateFrame("Button", nil, content)
		row:SetHeight(ROW_H)
		row:SetPoint("RIGHT", content, "RIGHT")
		T.RowStyle(row)
		-- the glass marker (mobs, herbs, ore) or a plain icon
		row.mk = CreateFrame("Frame", nil, row)
		row.mk:SetSize(22, 22)
		row.mk:SetPoint("LEFT", 8, 0)
		row.icon = row:CreateTexture(nil, "ARTWORK")
		row.icon:SetSize(18, 18)
		row.icon:SetPoint("LEFT", 10, 0)
		-- the star: one click tracks or stops tracking
		local star = CreateFrame("Button", nil, row)
		star:SetSize(22, 22)
		star:SetPoint("RIGHT", -4, 0)
		star.tex = T.Icon(star, "star", 14)
		star.tex:SetPoint("CENTER")
		star:SetScript("OnClick", function()
			local it = row.item
			if it and it.npcID then ns:ToggleTrack(it.npcID) end
		end)
		star:SetScript("OnEnter", function(self)
			local it = row.item
			if not (it and it.npcID) then return end
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:AddLine(ns.db.tracked[it.npcID] and L["Stop tracking"] or L["Track: pins on your maps and an alert when it's near"], 1, 1, 1, true)
			GameTooltip:Show()
		end)
		star:SetScript("OnLeave", function() GameTooltip:Hide() end)
		row.star = star
		row.right = T.Text(row, 12, "num-dim")
		row.right:SetPoint("RIGHT", star, "LEFT", -4, 0)
		row.right:SetJustifyH("RIGHT")
		row.text = T.Text(row, 13, "medium")
		row.text:SetJustifyH("LEFT")
		row.text:SetWordWrap(false)
		row.sub = T.Text(row, 11, "faint")
		row.sub:SetJustifyH("LEFT")
		row.sub:SetWordWrap(false)
		row.head = T.Text(row, 10, "label")
		row.head:SetPoint("BOTTOMLEFT", 10, 6)
		row.head:SetPoint("RIGHT", -10, 0)
		row.head:SetJustifyH("LEFT")
		row.head:SetWordWrap(false)
		row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		row:SetScript("OnClick", function(self, button)
			if self.item and self.item.onClick then self.item.onClick(button) end
		end)
		row:SetScript("OnEnter", function(self)
			local it = self.item
			if not it then return end
			if it.npcID and not ns.db.tracked[it.npcID] then self.star:SetAlpha(1) end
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
		row:SetScript("OnLeave", function(self)
			local it = self.item
			if it and it.npcID and not ns.db.tracked[it.npcID] and not self.star:IsMouseOver() then self.star:SetAlpha(0) end
			GameTooltip:Hide()
		end)
		star:HookScript("OnEnter", function(self) self:SetAlpha(1) end)
		star:HookScript("OnLeave", function(self)
			local it = row.item
			if it and it.npcID and not ns.db.tracked[it.npcID] and not row:IsMouseOver() then self:SetAlpha(0) end
		end)
		rows[i] = row
		return row
	end

	function obj:SetItems(items, resetScroll)
		local n = math.min(#items, MAX_ROWS)
		local y = 0
		for i = 1, n do
			local it = items[i]
			local row = rows[i] or makeRow(i)
			row.item = it
			local h = rowHeight(it)
			row:SetHeight(h)
			row:ClearAllPoints()
			row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -y)
			row:SetPoint("RIGHT", content, "RIGHT")
			y = y + h + ROW_GAP
			if it.head then
				row.head:SetText(it.text or "")
				row.head:Show()
				row.text:Hide(); row.sub:Hide(); row.right:Hide(); row.mk:Hide(); row.icon:Hide(); row.star:Hide()
				row.sel:Hide()
				row:SetEnabled(false)
			else
				row.head:Hide()
				row.text:Show(); row.right:Show()
				-- marker, icon, or neither (the text starts at the left then)
				local textX = 12
				if it.marker then
					ns.PinArt.Mob(row.mk, 22, it.marker[1], it.marker[2])
					row.mk:SetAlpha(it.dim and 0.5 or 1)
					row.mk:Show(); row.icon:Hide()
					textX = 40
				elseif it.node then
					ns.PinArt.Node(row.mk, it.node[1], it.node[2])
					row.mk:SetAlpha(it.dim and 0.45 or 1)
					row.mk:Show(); row.icon:Hide()
					textX = 40
				elseif it.icon then
					row.icon:SetTexture(it.icon)
					row.icon:SetAlpha(it.iconAlpha or 1)
					row.icon:SetVertexColor(it.iconR or 1, it.iconG or 1, it.iconB or 1)
					row.icon:Show(); row.mk:Hide()
					textX = 38
				else
					row.icon:Hide(); row.mk:Hide()
				end
				row.text:SetText(it.text or "")
				row.right:SetText(it.right or "")
				local role = it.rightRole or "dim"
				local c = ns.Theme.P[role] or ns.Theme.P.dim
				row.right:SetTextColor(c[1], c[2], c[3])
				row.text:ClearAllPoints()
				row.sub:ClearAllPoints()
				row.text:SetWordWrap(it.msg and true or false)
				if it.msg then
					row.text:SetPoint("TOPLEFT", textX, -8)
					row.sub:Hide()
				elseif it.sub then
					row.text:SetPoint("TOPLEFT", textX, -7)
					row.sub:SetPoint("TOPLEFT", row.text, "BOTTOMLEFT", 0, -2)
					row.sub:SetPoint("RIGHT", row.right, "LEFT", -8, 0)
					row.sub:SetText(it.sub)
					row.sub:Show()
				else
					row.text:SetPoint("LEFT", textX, 0)
					row.sub:Hide()
				end
				row.text:SetPoint("RIGHT", row.right, "LEFT", -8, 0)
				-- the star: gold when tracked; on other mob rows, faint
				if it.npcID then
					local tracked = ns.db.tracked[it.npcID]
					local col = tracked and ns.Theme.P.money or ns.Theme.P.dim
					row.star.tex:SetVertexColor(col[1], col[2], col[3], 1)
					-- untracked: only while the row is hovered
					row.star:SetAlpha(tracked and 1 or (row:IsMouseOver() and 1 or 0))
					row.star:Show()
				else
					row.star:Hide()
				end
				row.right:ClearAllPoints()
				if it.npcID then row.right:SetPoint("RIGHT", row.star, "LEFT", -4, 0) else row.right:SetPoint("RIGHT", -12, 0) end
				row.sel:SetShown(it.selected and true or false)
				row:SetEnabled(it.onClick ~= nil)
			end
			row:Show()
		end
		for i = n + 1, #rows do rows[i]:Hide() end
		content:SetHeight(math.max(1, y))
		area:Update(resetScroll)
		-- bring the selected row into view (opening a mob from elsewhere, or a new page)
		if rawget(obj, "scrollToSel") then
			obj.scrollToSel = nil
			local sy = 0
			for i = 1, n do
				if items[i].selected then
					local top, h = sy, rowHeight(items[i])
					local view = area.scroll:GetHeight() or 300
					local cur = area.bar:GetValue() or 0
					if top < cur or top + h > cur + view then
						local lo, hi = area.bar:GetMinMaxValues()
						area.bar:SetValue(math.max(lo or 0, math.min(hi or 0, top - 8)))
					end
					break
				end
				sy = sy + rowHeight(items[i]) + ROW_GAP
			end
		end
	end
	return obj
end

---------------------------------------------------------------------------
-- The details: a small map of the spawns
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

-- a spot on the preview: the same glass marker as on the maps (mark = { raid mark, class })
local function paintDot(i, x, y, mark, sz, alpha)
	local pv = det.preview
	local d = dots[i]
	if not d then d = CreateFrame("Frame", nil, pv.canvas); dots[i] = d end
	d:SetSize(sz, sz)
	d:SetFrameLevel(pv.canvas:GetFrameLevel() + 3)
	if mark.node then ns.PinArt.Node(d, mark.node, mark.kind) else ns.PinArt.Mob(d, sz, mark[1], mark[2]) end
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
	local info = ns:MobInfo(npcID)
	local mark = { ns.db.tracked[npcID], info and info.class }
	for i = 1, math.min(#pts, 300) do
		local p = pts[i]
		local a = p.db and 0.85 or 1
		if ns.PointStatus then
			local _, down = ns:PointStatus(npcID, mapID, p.x, p.y)
			if down then a = 0.3 end
		end
		paintDot(i, p.x, p.y, mark, p.db and 14 or 18, a)
	end
	paintPlayer(mapID)
	pv.zoom:SetText(view.z > 1 and string.format("%.1fx", view.z) or "")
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
		det.zone:SetText(ns.GetMapName(m[1]) .. ns.Hex("faint") .. "  " .. m[2] .. (#maps > 1 and ("  \194\183  " .. state.mapIdx .. "/" .. #maps) or "") .. "|r")
		det.prev:SetShown(#maps > 1)
		det.next:SetShown(#maps > 1)
		det.preview:Show()
		return m[1]
	end
	det.zone:SetText(ns.Hex("faint") .. L["No spawn points known yet|r"])
	det.prev:Hide(); det.next:Hide()
	det.preview:Hide()
end

-- the three tiles under the map: respawn, last kill, is it up?
local function setTile(i, label, value, role)
	local t = det.tiles[i]
	t.label:SetText(label)
	-- long values ("il y a 50m") step the size down rather than cutting off
	local font, _, flags = t.value:GetFont()
	local size, room = 15, (t:GetWidth() or 0) - 16
	if font then t.value:SetFont(font, size, flags or "") end
	t.value:SetText(value)
	while font and room > 0 and size > 11 and (t.value:GetStringWidth() or 0) > room do
		size = size - 1
		t.value:SetFont(font, size, flags or "")
	end
	local c = ns.Theme.P[role or "text"] or ns.Theme.P.text
	t.value:SetTextColor(c[1], c[2], c[3])
end

local RANK_WORD = { elite = L["elite"], rareelite = L["rare elite"], rare = L["rare"], worldboss = L["boss"] }

local function updateDetail()
	local id = state.selected
	local info = id and ns:MobInfo(id)
	det.content:SetShown(info ~= nil)
	det.empty:SetShown(info == nil)
	if not info then return end

	ns.PinArt.Mob(det.mk, 34, ns.db.tracked[id], info.class)
	det.name:SetText(coloredName(info))
	local counts = {}
	for m in pairs(ns:MapsFor(id)) do counts[m] = #ns:PointsFor(id, m) end
	local maps = sortedMaps(counts)
	local lvl = info.minLevel and (L["Level "] .. ns.LevelText(info):gsub("[%[%] ]", "")) or L["Level ?"]
	local rank = RANK_WORD[info.class]
	local where = maps[1] and ns.GetMapName(maps[1][1])
	det.sub:SetText(lvl .. (rank and (" " .. rank) or "") .. (where and ("  \194\183  " .. where) or "")
		.. (info.subName and ("  \194\183  <" .. info.subName .. ">") or "") .. (info.friendly and ("  " .. ns.Hex("good") .. L["Friendly|r"]) or ""))

	local mapID = applyMapList(maps)
	if mapID then drawPreview(id, mapID) end

	-- respawn, last kill, up?
	local est = ns:RespawnEstimate(id)
	setTile(1, L["Respawn"], est and ("~" .. ns.FormatDuration(est)) or "\226\128\148", est and "text" or "faint")
	local k = ns:LastKill(id)
	local since = k and (ns.Now() - k.t)
	setTile(2, L["Last kill"], (since and since < 86400) and string.format(L["%s ago"], ns.FormatDuration(since)) or "\226\128\148", since and "text" or "faint")
	local rankN, secs
	if ns.TimerStatus then local _; rankN, _, secs = ns:TimerStatus(id) end
	local up, upRole = "?", "faint"
	if rankN == 0 then up, upRole = L["Up now"], "good"
	elseif rankN == 1 then up, upRole = "~" .. ns.FormatDuration(secs), "warn"
	elseif rankN == 2 then up, upRole = "Check", "warn"
	elseif rankN == 3 and secs and secs < 300 then up, upRole = L["Dead"], "bad" -- just killed; after that, with no respawn time, we can't say
	elseif rankN == 4 then up, upRole = "Seen", "accent" end
	setTile(3, L["Up?"], up, upRole)

	-- drops (most likely first, with the chance players counted), then skinning
	local drops = ns:DropsOf(id)
	local skins = ns:SkinsOf(id)
	det.dropIDs = drops
	local list = {}
	for _, itemID in ipairs(drops) do
		local chance, _, kills = ns:DropRate(itemID, id)
		list[#list + 1] = { itemID, chance, kills }
	end
	table.sort(list, function(a, b) return (a[2] or -1) > (b[2] or -1) end)
	local room = rawget(det, "dropRoom") or 5
	local nSkin = math.min(#skins, 2)
	local shown = 0
	for i = 1, #det.dropLines do
		local ln = det.dropLines[i]
		local e = list[i]
		if e and i <= room - nSkin then
			ln.l:SetText(itemColoredName(e[1]))
			ln.r:SetText(e[2] and ns.ChanceText(e[2], e[3]) or (ns.Hex("faint") .. "\226\128\148|r"))
			ln:Show()
			shown = shown + 1
		else
			ln:Hide()
		end
	end
	for j = 1, nSkin do
		local ln = det.dropLines[shown + j]
		if ln then
			local sk = skins[j]
			ln.l:SetText(ns.Hex("faint") .. L["Skinning: "] .. "|r" .. itemColoredName(sk[1]))
			ln.r:SetText(ns.ChanceText(sk[2], sk[3]))
			ln:Show()
		end
	end
	local more = #list - shown
	det.dropsMore:SetText(more > 0 and ("+" .. more .. L[" more"]) or "")
	det.dropsNone:SetShown(#list == 0 and #skins == 0)
	local loot, skin
	if ns.MobWorth then loot, skin = ns:MobWorth(id) end
	det.worth:SetText((loot and (loot + (skin or 0)) > 0) and (L["Worth per kill"] .. "  " .. ns.Hex("money") .. ns.MoneyText(loot + (skin or 0), true) .. "|r") or "")

	-- actions
	local tracked = ns.db.tracked[id]
	det.track:SetText(tracked and L["Tracking"] or L["Track"])
	det.track:SetSelected(tracked and true or false)
	local spots = #maps > 0
	det.way:SetEnabled(spots)
	det.route:SetEnabled(spots)
end

local function selectMob(id, preferMap)
	state.selected = id
	state.mapIdx = 1
	state.preferMap = preferMap
end

---------------------------------------------------------------------------
-- List contents per page
---------------------------------------------------------------------------
local Refresh, rememberSearch
local pageSubtitle            -- what the window's subtitle says for the page shown

local ROW_TIP = {
	{ L["Click: show details"], 0.4, 0.8, 1 },
	{ L["Star at the end of the row: track / stop tracking"], 0.4, 0.8, 1 },
	{ L["Right-click: everything you can do with it"], 0.4, 0.8, 1 },
}

local RANK_TITLE = { elite = L["Elite"], rareelite = L["Rare elite"], rare = L["Rare"], worldboss = L["Boss"] }
local DOT = "  \194\183  "

-- a mob's main zone: the given one, or where it has the most spots
local function mainMap(id, mapID)
	if mapID then return mapID end
	local best, n = nil, -1
	for m in pairs(ns:MapsFor(id)) do
		local c = #ns:PointsFor(id, m)
		if c > n then best, n = m, c end
	end
	return best
end

local function spawnsText(n)
	return string.format(n == 1 and L["%d spawn"] or L["%d spawns"], n)
end

-- the second line of a mob's row: rank, respawn, tracked or watched (nil when there's nothing to say)
local function mobSub(id, info)
	local parts = {}
	if RANK_TITLE[info.class] then parts[#parts + 1] = RANK_TITLE[info.class] end
	local est = ns:RespawnEstimate(id)
	if est then parts[#parts + 1] = L["respawn ~"] .. ns.FormatDuration(est) end
	if ns.db.tracked[id] then parts[#parts + 1] = L["tracked"] elseif ns.db.watchlist[id] then parts[#parts + 1] = L["watched"] end
	local seen = ns.LastSeen and ns:LastSeen(id)
	if seen and ns.Now() - seen < 7 * 86400 then parts[#parts + 1] = string.format(L["seen %s ago"], ns.FormatDuration(ns.Now() - seen)) end
	if #parts == 0 then return nil end
	return table.concat(parts, DOT)
end

local function mobItem(id, mapID, filtered)
	local info = ns:MobInfo(id)
	if not info then return nil end
	if filtered and not passFilters(id, info) then return nil end
	local zone = mainMap(id, mapID)
	local count = zone and #ns:PointsFor(id, zone) or (ns:MobStats(id))
	local rare = ns:IsRareClass(info.class)
	-- compact: the name and level, and just the number
	local compact = ns.db.settings.compact
	return {
		text = coloredName(info) .. ns.Hex("faint") .. ns.LevelText(info) .. ((zone and not compact) and (" " .. ns.GetMapName(zone)) or "") .. "|r",
		sub = mobSub(id, info),
		right = compact and tostring(count) or spawnsText(count),
		rightRole = rare and "warn" or "dim",
		marker = { ns.db.tracked[id], info.class },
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
	return { { text = ns.Hex("faint") .. text .. "|r", msg = true } }
end

local function heading(text)
	return { head = true, text = text }
end

---------------------------------------------------------------------------
-- Farm: the best places to farm mobs, to gather, or one item
---------------------------------------------------------------------------
local function gatherItems()
	pageSubtitle = L["Herbs and ore, ranked for your skill"]
	farmCard.title:SetText(L["Best places to gather"])
	local spots = ns:BestGatherSpots()
	if #spots == 0 then
		return message(L["Nothing to rank yet: no herbs or ore you can gather have prices. Scan the Auction House, or learn Herbalism or Mining."]), {}
	end
	local items = {}
	for i, sp in ipairs(spots) do
		local names = #sp.names <= 3 and table.concat(sp.names, ", ") or string.format(L["%s + %d more"], table.concat({ sp.names[1], sp.names[2] }, ", "), #sp.names - 2)
		items[#items + 1] = {
			text = ns.GetMapName(sp.mapID) .. ns.Hex("faint") .. "  " .. (sp.kind == "herb" and L["Herbs"] or L["Ore"]) .. "|r",
			sub = names .. DOT .. string.format(L["~%d nodes an hour"], math.floor(sp.perHour + 0.5)),
			node = { ns:NodeIcon(sp.names[1]), sp.kind },
			right = ns.MoneyShort(sp.gold) .. " / h",
			rightRole = "money",
			selected = (state.farmSel or 1) == i,
			chartName = ns.GetMapName(sp.mapID), chartValue = sp.gold,
			start = function() ns:RouteForNodes(sp.names, sp.mapID) end,
			tooltip = {
				{ names, 1, 1, 1 },
				{ string.format(L["~%s an hour (an estimate)"], ns.MoneyText(sp.gold, true)), 1, 0.85, 0.4 },
				{ string.format(L["%d spots, ~%d nodes an hour on a %d yard loop"], sp.spots, math.floor(sp.perHour + 0.5), math.floor(sp.lap / 10 + 0.5) * 10), 0.85, 0.85, 0.85 },
				{ L["Click: choose it, then Start farm route"], 0.4, 0.8, 1 },
			},
		}
		local it = items[#items]
		it.onClick = function() state.farmSel = i; Refresh() end
	end
	return items
end

local function farmItems()
	if state.farmMode == "gather" and not state.farmItem then return gatherItems() end
	local item = state.farmItem
	farmCard.title:SetText(L["Compared"])
	pageSubtitle = item and (ns:ItemName(item) or (L["Item "] .. item)) or L["Ranked for you"]
	local spots = ns:BestFarmSpots(item)
	if #spots == 0 then
		return message(item and L["No mob at your level has a drop chance counted for this item yet."]
			or L["Nothing to rank yet: no mobs around your level have drops counted by players."])
	end
	local items = {}
	for i, sp in ipairs(spots) do
		local it = mobItem(sp.npcID, sp.mapID)
		if it then
			local info = ns:MobInfo(sp.npcID)
			it.sub = string.format(L["%d spawns"], sp.spawns) .. DOT .. string.format(L["~%d kills an hour"], math.floor(sp.kills + 0.5))
				.. DOT .. string.format(sp.measured and L["respawn ~%s (measured)"] or L["respawn ~%s (a guess)"], ns.FormatDuration(sp.respawn))
			it.right = item and string.format(L["%.1f / h"], sp.value) or (ns.MoneyShort(sp.gold) .. " / h")
			it.rightRole = item and "text" or "money"
			it.selected = (state.farmSel or 1) == #items + 1
			it.chartName, it.chartValue = info and info.name or "?", item and sp.value or sp.gold
			it.start = function() ns:RouteForMob(sp.npcID, sp.mapID) end
			local tip = {}
			if item then tip[#tip + 1] = { string.format(L["~%.1f an hour"], sp.value), 1, 0.85, 0.4 } end
			tip[#tip + 1] = { string.format(L["~%s an hour (an estimate)"], ns.MoneyText(sp.gold, true)), 1, 0.85, 0.4 }
			tip[#tip + 1] = { string.format(L["~%d kills an hour, ~%s a kill"], math.floor(sp.kills + 0.5), ns.MoneyText(sp.worth, true)), 0.85, 0.85, 0.85 }
			local rate, runs
			if ns.RouteGoldRate and info then rate, runs = ns:RouteGoldRate(info.name) end
			if rate then tip[#tip + 1] = { string.format(L["Your runs: %s an hour (%d)"], ns.MoneyText(rate, true), runs), 0.5, 1, 0.5 } end
			tip[#tip + 1] = { L["Right-click: farm route, track, waypoint"], 0.4, 0.8, 1 }
			it.tooltip = tip
			local n = #items + 1
			local open = it.onClick
			it.onClick = function(button)
				if button == "RightButton" then return open(button) end
				state.farmSel = n
				Refresh()
			end
			items[n] = it
		end
	end
	return items
end

---------------------------------------------------------------------------
-- Rares: live and timed, the log, the watchlist
---------------------------------------------------------------------------
local STATUS_ROLE = { [0] = "good", [1] = "warn", [2] = "good", [3] = "bad", [4] = "good", [5] = "faint" }
local function rareStatus(id)
	local rank, _, secs = ns:TimerStatus(id)
	local now = ns.Now()
	local text
	if rank == 0 then text = L["up now"]
	elseif rank == 1 then text = string.format(L["back in ~%s"], ns.FormatDuration(secs))
	elseif rank == 2 then text = "Check spawn"
 elseif rank == 4 then text = "Seen recently"
	elseif rank == 3 then text = string.format(L["killed %s ago"], ns.FormatDuration(secs))
	else text = "\226\128\148" end
	-- the second line: when it was killed or seen, its respawn
	local parts = {}
	local k = ns:LastKill(id)
	if k and now - k.t < 86400 then parts[#parts + 1] = string.format(L["Killed %s ago"], ns.FormatDuration(now - k.t)) end
	local est = ns:RespawnEstimate(id)
	if est then parts[#parts + 1] = L["respawn ~"] .. ns.FormatDuration(est) end
	if #parts == 0 then
		local seen = ns:LastSeen(id)
		if seen then parts[#parts + 1] = string.format(L["Last seen %s ago"], ns.FormatDuration(now - seen)) end
	end
	if ns.db.watchlist[id] then parts[#parts + 1] = L["watched"] end
	if ns.CampersOf then
		local c = ns:CampersOf(id)
		if c then parts[#parts + 1] = string.format(L["camped: %s"], table.concat(c, ", ")) end
	end
	return rank, text, STATUS_ROLE[rank] or "faint", #parts > 0 and table.concat(parts, DOT) or nil
end

local function rareItem(id)
	local it = mobItem(id)
	if not it then return nil end
	local rank, text, role, sub = rareStatus(id)
	it.right, it.rightRole, it.sub, it.rank = text, role, sub, rank
	return it
end

local function raresItems()
	local view = state.rareView
	local items = {}
	if view == "log" then
		pageSubtitle = string.format(L["%d sightings"], #ns.db.rareLog)
		local now = ns.Now()
		for i, e in ipairs(ns.db.rareLog) do
			if i > 200 then break end
			local info = ns:MobInfo(e.id)
			local who = e.src and e.src:match("^party:(.+)")
			items[#items + 1] = {
				text = (info and coloredName(info) or e.name or ("NPC " .. e.id)) .. ns.Hex("faint") .. " " .. ns.GetMapName(e.m) .. "|r",
				sub = string.format("%.1f, %.1f", (e.x or 0) * 100, (e.y or 0) * 100) .. (who and (DOT .. L["seen by "] .. who) or ""),
				right = string.format(L["%s ago"], ns.FormatDuration(now - e.t)),
				rightRole = "faint",
				marker = { ns.db.tracked[e.id], info and info.class or "rare" },
				npcID = e.id,
				selected = state.selected == e.id,
				onClick = function(button)
					if button == "RightButton" then return ns:MobMenu(e.id, e.m, { seenAt = { e.m, e.x, e.y } }) end
					ns:WaypointAt(e.m, e.x, e.y, e.name)
				end,
				tooltip = { { L["Click: waypoint where it was seen"], 0.4, 0.8, 1 }, { L["Right-click: track, watch, farm route..."], 0.4, 0.8, 1 } },
			}
		end
		if #items == 0 then return message(L["No rares here yet. Rares you see (by their minimap marker or nameplate) and ones your group shares show up here."]) end
		return items
	end
	local ids, seen = {}, {}
	local function add(id) if id and not seen[id] then seen[id] = true; ids[#ids + 1] = id end end
	if view == "watch" then
		for id in pairs(ns.db.watchlist) do add(id) end
	else
		for _, e in ipairs(ns.TimerEntries()) do add(e.id) end
		local mapID = ns.PlayerMapPos() or ns.CurrentMap()
		if mapID then
			for _, id in ipairs(ns:MobsOnMap(mapID)) do
				local info = ns:MobInfo(id)
				if info and ns:IsRareClass(info.class) then add(id) end
			end
		end
	end
	local up, timed = 0, 0
	for _, id in ipairs(ids) do
		local it = rareItem(id)
		if it then
			items[#items + 1] = it
			if it.rank == 0 then up = up + 1 elseif it.rank == 1 or it.rank == 2 then timed = timed + 1 end
		end
	end
	table.sort(items, function(a, b)
		if a.rank ~= b.rank then return a.rank < b.rank end
		return a.sortName < b.sortName
	end)
	pageSubtitle = string.format(L["%d up now  \194\183  %d timed"], up, timed)
	if #items == 0 then
		return message(view == "watch" and L["Nothing watched yet. Right-click a rare and choose Watch rare."]
			or L["No rares known here yet. Rares you see, and ones your group shares, show up here with their timers."])
	end
	return items
end

---------------------------------------------------------------------------
-- Spawns, Tracked, Zones and search results
---------------------------------------------------------------------------
local function buildItems()
	local tab = state.tab
	if tab == "farm" then return farmItems() end
	if tab == "rares" then return raresItems() end
	local level = UnitLevel and UnitLevel("player") or 1
	if tab == "tracked" then
		local ids = {}
		for id in pairs(ns.db.tracked) do ids[#ids + 1] = id end
		local items = mobItems(ids)
		table.sort(items, function(a, b) return a.sortName < b.sortName end)
		pageSubtitle = string.format(#items == 1 and L["%d tracked"] or L["%d tracked"], #items)
		if #items == 0 then return message(L["Nothing tracked yet. Find a mob under Spawns, Zones or the search and click the star at the end of its row."]) end
		return items
	elseif tab == "nearby" then
		local mapID = ns.PlayerMapPos() or ns.CurrentMap()
		if not mapID then
			pageSubtitle = L["This zone"]
			return message(L["Your position isn't available here."])
		end
		local items = mobItems(ns:MobsOnMap(mapID), mapID, true)
		table.sort(items, byLevel)
		pageSubtitle = ns.GetMapName(mapID) .. DOT .. string.format(L["level %d"], level)
		if #items == 0 then return message(L["No known mobs here match the filters."]) end
		return items
	elseif tab == "zones" then
		if not state.zone then
			pageSubtitle = L["Every zone with known spawns"]
			local items = {}
			for _, z in ipairs(ns:ZonesWithMobs()) do
				items[#items + 1] = {
					text = z.name, right = tostring(z.count), icon = ns.Theme.UI .. "i_map",
					iconR = 0.6, iconG = 0.63, iconB = 0.71,
					onClick = function() state.zone = z.mapID; selectMob(nil); Refresh(true) end,
				}
			end
			return items
		end
		local items = mobItems(ns:MobsOnMap(state.zone), state.zone, true)
		table.sort(items, byLevel)
		pageSubtitle = ns.GetMapName(state.zone) .. DOT .. string.format(L["%d kinds of mobs"], #items)
		if #items == 0 then return message(L["No mobs here match the filters."]) end
		return items
	elseif tab == "search" then
		if state.item then
			-- mobs that drop the chosen item, most likely first
			pageSubtitle = itemColoredName(state.item)
			local items = mobItems(ns:DroppersOf(state.item), nil, true)
			local item = state.item
			for _, it in ipairs(items) do
				local chance, _, kills = ns:DropRate(item, it.npcID)
				it.chance = chance or -1
				if chance then it.right = ns.ChanceText(chance, kills); it.rightRole = "text" else it.right = "" end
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
			items[#items + 1] = heading(title .. (n and ("  " .. n) or ""))
		end
		if q == "" then
			-- before typing: recent searches and the rares around you
			pageSubtitle = L["Search"]
			local recent = ns.db.recentSearches
			if #recent > 0 then
				section(L["Recent searches"])
				for _, r in ipairs(recent) do
					items[#items + 1] = { text = ns.Hex("dim") .. r .. "|r", icon = ns.Theme.UI .. "i_search", iconR = 0.6, iconG = 0.63, iconB = 0.71,
						onClick = function() win.search:SetText(r) end }
				end
			end
			local rares, seen = {}, {}
			for _, e in pairs(ns.liveRares or {}) do
				if not seen[e.id] then seen[e.id] = true; rares[#rares + 1] = e.id end
			end
			local mapID = ns.PlayerMapPos() or ns.CurrentMap()
			if mapID then
				for _, id in ipairs(ns:MobsOnMap(mapID)) do
					local info = ns:MobInfo(id)
					if info and ns:IsRareClass(info.class) and not seen[id] then seen[id] = true; rares[#rares + 1] = id end
				end
			end
			if #rares > 0 then
				section(L["Rares in this zone"])
				for _, it in ipairs(mobItems(rares, mapID)) do items[#items + 1] = it end
			end
			if #items == 0 then return message(L["Type in the search box at the top: a mob, an item, a herb or ore, or a zone."]) end
			return items
		end
		pageSubtitle = string.format(L["Results for \"%s\""], q)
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
				local n = #ns:DroppersOf(itemID)
				items[#items + 1] = {
					text = itemColoredName(itemID),
					right = string.format(n == 1 and L["%d dropper"] or L["%d droppers"], n),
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
					text = name, node = { ns:NodeIcon(name), ns.nodes[name][1] }, right = tostring(ns:NodeCount(name)),
					onClick = function(button)
						rememberSearch(q)
						if button == "RightButton" then return ns:NodeMenu(name) end
						ns:SetNodeShown(name, true)
						ns:OpenGatherBook(name)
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
					text = z.name, icon = ns.Theme.UI .. "i_map", iconR = 0.6, iconG = 0.63, iconB = 0.71, right = tostring(z.count),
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
-- Gathering: herbs on the left, ore and chests on the right, each with a box to show it on the maps
---------------------------------------------------------------------------
local GATHER_ROW = 34
local function buildGathering(parent)
	local T = ns.Theme
	local g = CreateFrame("Frame", nil, parent)
	g:SetAllPoints()
	g.title = T.Section(g, 12)
	g.title:SetPoint("TOPLEFT", 0, -6)
	g.title:SetText(L["Herbs, ore and chests"])
	local CH = {
		{ "none", L["None"], L["Hide all herbs, ore and chests"] },
		{ "skill", L["My skill"], L["Only herbs and ore your Herbalism or Mining can gather (the rest stay listed, dimmed)"] },
		{ "herb", L["All herbs"], L["Show all herbs on your maps"] },
		{ "ore", L["All ore"], L["Show all ore on your maps"] },
	}
	g.chips = {}
	local prev
	for i = #CH, 1, -1 do
		local k = CH[i]
		local b = T.Chip(g, k[2])
		if prev then b:SetPoint("RIGHT", prev, "LEFT", -6, 0) else b:SetPoint("TOPRIGHT", 0, 0) end
		b:SetScript("OnClick", function()
			if k[1] == "skill" then
				ns.db.settings.nodesMySkill = not ns.db.settings.nodesMySkill
				ns:Notify()
			else
				ns:ShowNodeKind(k[1])
			end
			Refresh()
		end)
		b:HookScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine(k[3], 1, 1, 1, true)
			GameTooltip:Show()
		end)
		b:HookScript("OnLeave", function() GameTooltip:Hide() end)
		b.key = k[1]
		g.chips[k[1]] = b
		prev = b
	end
	g.note = T.Text(g, 12, "faint")
	g.note:SetPoint("TOPLEFT", 0, -38)
	g.note:SetPoint("RIGHT", 0, 0)
	g.note:SetJustifyH("LEFT")
	g.note:SetText(L["Nothing shows until you pick it. What you gather vanishes from your maps until it's likely back."])

	-- two columns, each a header and a scrolling list of rows
	g.cols = {}
	for c = 1, 2 do
		local col = CreateFrame("Frame", nil, g)
		col.left = T.Text(col, 10, "label")
		col.left:SetPoint("TOPLEFT", 10, 0)
		col.left:SetJustifyH("LEFT")
		col.left:SetText(c == 1 and L["Herbs (skill)"] or L["Ore and chests"])
		col.right = T.Text(col, 10, "label")
		col.right:SetPoint("TOPRIGHT", -18, 0)
		col.right:SetJustifyH("RIGHT")
		col.right:SetText(L["In zone"])
		col.area = T.Scroll(col, 300, GATHER_ROW * 3)
		col.area.scroll:SetPoint("TOPLEFT", 0, -18)
		col.area.scroll:SetPoint("BOTTOMRIGHT", -8, 0)
		col.rows = {}
		g.cols[c] = col
	end

	-- footer: a route through what's shown here, and the map
	g.routeBtn = T.Button(g, "", 280, 32, "primary", "route")
	g.routeBtn:SetPoint("BOTTOMLEFT", 0, 0)
	g.routeBtn:SetScript("OnClick", function()
		local names = rawget(g, "shownHere") or {}
		if #names == 1 then ns:RouteForNode(names[1]) elseif #names > 1 then ns:RouteForNodes(names) end
	end)
	g.mapBtn = T.Button(g, L["Show on map"], 130, 32, nil, "map")
	g.mapBtn:SetPoint("LEFT", g.routeBtn, "RIGHT", 8, 0)
	g.mapBtn:SetScript("OnClick", function()
		if InCombatLockdown() then return end
		local m = ns.CurrentMap()
		if not WorldMapFrame:IsShown() then ToggleWorldMap() end
		if m then WorldMapFrame:SetMapID(m) end
	end)

	local function makeRow(col, i)
		local row = CreateFrame("Button", nil, col.area.content)
		row:SetHeight(GATHER_ROW)
		row:SetPoint("TOPLEFT", 0, -(i - 1) * (GATHER_ROW + ROW_GAP))
		row:SetPoint("RIGHT", col.area.content, "RIGHT")
		T.RowStyle(row)
		row.box = T.Box(row, 14)
		row.box:SetPoint("LEFT", 10, 0)
		row.box:EnableMouse(false)
		row.mk = CreateFrame("Frame", nil, row)
		row.mk:SetSize(20, 20)
		row.mk:SetPoint("LEFT", 32, 0)
		row.right = T.Text(row, 12, "num-good")
		row.right:SetPoint("RIGHT", -10, 0)
		row.text = T.Text(row, 13, "medium")
		row.text:SetPoint("LEFT", 60, 0)
		row.text:SetPoint("RIGHT", row.right, "LEFT", -8, 0)
		row.text:SetJustifyH("LEFT")
		row.text:SetWordWrap(false)
		row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		row:SetScript("OnClick", function(self, button)
			local name = self.node
			if not name then return end
			if button == "RightButton" then
				ns:NodeMenu(name)
			elseif IsShiftKeyDown() then
				ns:RouteForNode(name)
			else
				ns:SetNodeShown(name, not ns:NodeShown(name))
			end
			Refresh()
		end)
		row:SetScript("OnEnter", function(self)
			local name = self.node
			if not name then return end
			local d = ns.nodes[name]
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:AddLine(name)
			GameTooltip:AddLine(ns:NodeSkillText(name), 0.8, 0.8, 0.8)
			if not ns:CanGather(name) then
				GameTooltip:AddLine(string.format(L["Needs skill %d: above yours, so it stays off the maps while My skill is on"], d[2]), 1, 0.78, 0.35, true)
			end
			GameTooltip:AddLine(L["Click: show / hide on your maps"], 0.4, 0.8, 1)
			GameTooltip:AddLine(L["Shift-click: farming route through them"], 0.4, 0.8, 1)
			GameTooltip:AddLine(L["Right-click: everything you can do with it"], 0.4, 0.8, 1)
			GameTooltip:Show()
		end)
		row:SetScript("OnLeave", function() GameTooltip:Hide() end)
		col.rows[i] = row
		return row
	end

	function g:Update(resetScroll)
		local cur = ns.CurrentMap()
		local lists = { {}, {} }
		for _, name in ipairs(ns:NodeTypes()) do
			local d = ns.nodes[name]
			table.insert(d[1] == "herb" and lists[1] or lists[2], name)
		end
		local shownN, spotsHere = 0, 0
		self.shownHere = {}
		for c = 1, 2 do
			local col = self.cols[c]
			for i, name in ipairs(lists[c]) do
				local row = col.rows[i] or makeRow(col, i)
				local d = ns.nodes[name]
				local here = cur and ns:NodeCount(name, cur) or 0
				local shown = ns:NodeShown(name)
				local can = ns:CanGather(name)
				row.node = name
				row.box:SetChecked(shown)
				ns.PinArt.Node(row.mk, ns:NodeIcon(name), d[1])
				row.mk:SetAlpha(can and 1 or 0.45)
				row.text:SetText((shown and ns.Hex("text") or can and ns.Hex("dim") or ns.Hex("faint")) .. name .. "|r"
					.. (d[2] > 0 and ((can and ns.Hex("faint") or ns.Hex("warn")) .. " (" .. d[2] .. ")|r") or ""))
				row.right:SetText(here > 0 and string.format(L["%d here"], here) or "\226\128\148")
				local col2 = here > 0 and ns.Theme.P.good or ns.Theme.P.faint
				row.right:SetTextColor(col2[1], col2[2], col2[3])
				row.sel:SetShown(shown)
				row:Show()
				if shown then
					shownN = shownN + 1
					if here > 0 then spotsHere = spotsHere + here; self.shownHere[#self.shownHere + 1] = name end
				end
			end
			for i = #lists[c] + 1, #col.rows do col.rows[i]:Hide() end
			col.area.content:SetHeight(math.max(1, #lists[c] * (GATHER_ROW + ROW_GAP)))
			col.area:Update(resetScroll)
		end
		self.chips.none:SetSelected(shownN == 0)
		self.chips.skill:SetSelected(ns.db.settings.nodesMySkill and true or false)
		local zone = cur and ns.GetMapName(cur) or ""
		pageSubtitle = string.format(L["%d selected  \194\183  %d spots in %s"], shownN, spotsHere, zone)
		local names = self.shownHere
		if #names == 0 then
			self.routeBtn:SetText(L["Route through what's shown here"])
			self.routeBtn:Disable()
		else
			local label = #names <= 2 and table.concat(names, " + ") or string.format(L["%s + %d more"], names[1], #names - 1)
			self.routeBtn:SetText(string.format(L["Route through %s"], label))
			self.routeBtn:Enable()
		end
		local w = math.max(180, math.min(380, (self.routeBtn.label:GetStringWidth() or 0) + 52))
		self.routeBtn:SetWidth(w)
	end

	function g:Layout()
		local w = self:GetWidth()
		local cw = math.floor((w - 16) / 2)
		for c = 1, 2 do
			local col = self.cols[c]
			col:ClearAllPoints()
			col:SetPoint("TOPLEFT", (c - 1) * (cw + 16), -66)
			col:SetPoint("BOTTOM", 0, 46)
			col:SetWidth(cw)
			col.area.content:SetWidth(cw - 8)
		end
	end
	return g
end

---------------------------------------------------------------------------
-- Settings: what you use it for (four cards), the essentials in two columns, the rest behind a button
---------------------------------------------------------------------------
local PRESET_CARD = {
	rares = { "eye", L["Alerts for every rare, timers on screen"] },
	gathering = { "leaf", L["Your nodes, picked ones hidden, gold per hour"] },
	farming = { "coin", L["Prices, routes that move on, gold per hour"] },
	all = { "star", L["All of it on"] },
}

local function buildSettings(parent)
	local T = ns.Theme
	local p = CreateFrame("Frame", nil, parent)
	p:SetAllPoints()
	p.checks = {}

	-- everything scrolls, so it fits any window height
	local area = T.Scroll(p, 600, 40)
	area.scroll:SetPoint("TOPLEFT", 0, 0)
	area.scroll:SetPoint("BOTTOMRIGHT", -10, 0)
	local c = area.content
	p.area = area
	local CW = 600                  -- content width (set again in Layout)
	local COL_X, COL_W = { 0, 340 }, 300

	-- a heading with a hairline under it
	local into = c       -- where controls go: the page, or the advanced block
	local function heading(x, y, text)
		local h = T.Section(into, 12)
		h:SetPoint("TOPLEFT", x, y)
		h:SetText(text)
		local d = T.Divider(into, COL_W)
		d:SetPoint("TOPLEFT", x, y - 20)
		return y - 34
	end
	local function check(x, y, key, label, tip, sub)
		local cb = T.Check(into, label, nil, sub)
		cb:SetPoint("TOPLEFT", x, y)
		cb:SetScript("OnClick", function(self)
			ns.db.settings[key] = self:GetChecked() and true or false
			if key == "minimapButton" and ns.UpdateMinimapButton then ns:UpdateMinimapButton() end
			if key == "fguiTheme" then
				T.Refresh(); T.Repaint()
				ns:Print(L["The new look takes full effect after /reload."])
			end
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
		local subText = rawget(cb, "sub")
		if subText then
			subText:SetWidth(COL_W - 44)
			local h = subText:GetStringHeight()
			return y - 30 - math.ceil(type(h) == "number" and h or 14)
		end
		return y - 28
	end
	-- a value with - and + buttons
	local function stepper(x, y, getText, onStep)
		local label = T.Text(into, 13, "medium")
		label:SetPoint("TOPLEFT", x, y - 4)
		local minus = T.Button(into, "-", 26, 24)
		local plus = T.Button(into, "+", 26, 24)
		plus:SetPoint("LEFT", minus, "RIGHT", 4, 0)
		minus:SetScript("OnClick", function() onStep(-1); p:Update() end)
		plus:SetScript("OnClick", function() onStep(1); p:Update() end)
		local room = 0
		return function()
			label:SetText(getText())
			-- the buttons sit after the longest text this stepper has shown, so they never cover it
			room = math.max(room, 160, math.ceil(label:GetStringWidth() or 0) + 12)
			minus:ClearAllPoints()
			minus:SetPoint("TOPLEFT", x + room, y)
		end, y - 32
	end

	-- what you use Spotter for: four cards, one click sets the options that matter
	local setTitle = T.Section(c, 12)
	setTitle:SetPoint("TOPLEFT", 0, -2)
	setTitle:SetText(L["Set up for"])
	p.cards = {}
	for i, pr in ipairs(ns.PRESETS) do
		local card = CreateFrame("Button", nil, c)
		card:SetHeight(94) -- room for three lines of description (German and French run long)
		card.shape = T.Shape(card, "r6", "BACKGROUND")
		local meta = PRESET_CARD[pr.key] or { "star", "" }
		card.icon = T.Icon(card, meta[1], 16)
		card.icon:SetPoint("TOPLEFT", 12, -12)
		card.title = T.Text(card, 13, "strong")
		card.title:SetPoint("TOPLEFT", 12, -32)
		card.title:SetText(pr.label)
		card.desc = T.Text(card, 11, "faint")
		card.desc:SetPoint("TOPLEFT", card.title, "BOTTOMLEFT", 0, -3)
		card.desc:SetPoint("RIGHT", -10, 0)
		card.desc:SetJustifyH("LEFT")
		card.desc:SetJustifyV("TOP")
		card.desc:SetText(meta[2])
		card.check = T.Icon(card, "rec", 14, "good")
		card.check:SetPoint("TOPRIGHT", -10, -11)
		card.key = pr.key
		local hover = false
		function card:Paint()
			local on = ns.db.settings.preset == self.key
			self.shape:Set({ "plate", on and 0.13 or (hover and 0.07 or T.WASH_A) }, on and { "text", 0.85 } or { "border", hover and 0.4 or T.LINE_A })
			local col = on and T.P.text or T.P.dim
			self.icon:SetVertexColor(col[1], col[2], col[3])
			self.check:SetShown(on)
		end
		card:SetScript("OnClick", function() ns:ApplyPreset(pr.key); p:Update() end)
		card:SetScript("OnEnter", function(self)
			hover = true; self:Paint()
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine(pr.label)
			GameTooltip:AddLine(pr.tip, 1, 1, 1, true)
			GameTooltip:Show()
		end)
		card:SetScript("OnLeave", function(self) hover = false; self:Paint(); GameTooltip:Hide() end)
		p.cards[i] = card
	end

	-- the essentials, in two columns
	local TOP = -136
	local x, y = COL_X[1], TOP
	p.colHeads = {}
	y = heading(x, y, L["Spotting"])
	y = check(x, y, "record", L["Record mobs I see"], L["Save spawn points when you target, mouse over or see a mob's nameplate. Turn off to only view data."])
	y = check(x, y, "network", L["Spotter network"], L["Share with everyone running Fantasy Glass Spotter: rares you see (with where they are) and spawn spots the database is missing. Spots players report show on everyone's maps and in Contribute data, so they can go into the next release. Others see your character's name with what you share."],
		L["Share rares and new spots with everyone running Spotter"])
	y = check(x, y, "alert", L["Alert when a tracked mob is nearby"])
	local rl = T.Text(c, 13, "medium")
	rl:SetPoint("TOPLEFT", x, y - 4)
	rl:SetText(L["Rare alerts:"])
	p.modeChips = {}
	local MODES = { { "all", L["All rares"] }, { "watchlist", L["Watchlist"] }, { "off", L["Off"] } }
	local prev
	for _, m in ipairs(MODES) do
		local b = T.Chip(c, m[2], nil, 24)
		if prev then b:SetPoint("LEFT", prev, "RIGHT", 6, 0) else b:SetPoint("TOPLEFT", rl, "BOTTOMLEFT", 0, -8) end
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
	y = y - 66
	local leftY = y

	x, y = COL_X[2], TOP
	y = heading(x, y, L["On screen"])
	y = check(x, y, "worldmap", L["Pins on the world map"])
	y = check(x, y, "minimap", L["Pins on the minimap"])
	y = check(x, y, "timerPanel", L["Rare timers"], L["Your tracked and watched mobs on screen: up now, back in ~Xm, ..."])
	y = check(x, y, "goldPanel", L["Gold per hour"], L["Values what you gather and skin at market prices and shows gold per hour. Right-click it to choose what counts."])
	y = check(x, y, "minimapButton", L["Minimap button"])
	local basicY = math.min(leftY, y) - 8

	-- everything else, behind a button
	p.advToggle = T.Button(c, L["Advanced settings"], 170, 32, nil, "chev")
	p.advToggle:SetPoint("TOPLEFT", 0, basicY)
	p.advToggle:SetScript("OnClick", function() p.showAdvanced = not rawget(p, "showAdvanced"); p:Update() end)
	p.advNote = T.Text(c, 12, "faint")
	p.advNote:SetPoint("LEFT", p.advToggle, "RIGHT", 12, 0)
	p.advNote:SetText(L["Recording, sharing, map, sounds, window"])
	p.basicY = basicY - 48
	local adv = CreateFrame("Frame", nil, c)
	adv:SetPoint("TOPLEFT", 0, p.basicY)
	adv:SetSize(600, 10)
	p.adv = adv
	into = adv

	x, y = COL_X[1], 0
	y = heading(x, y, L["Recording"])
	do
		local cb = T.Check(into, L["Settings for this character only"])
		cb:SetPoint("TOPLEFT", x, y)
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
		y = y - 28
	end
	y = check(x, y, "pauseScan", L["Pause in dungeons, battlegrounds and cities"], L["No scanning where there's nothing to farm. Saves a little time every frame."])
	y = check(x, y, "bundled", L["Use the spawn database"], L["Include the bundled database (Classic spawns converted to WoW: Forever maps by QuestieDB)."])
	y = check(x, y, "otherAddons", L["Spots from other add-ons"], L["Show spawn spots that other installed add-ons know (Questie, AetherGuide) where you and the database have none."])
	y = heading(x, y - 10, L["Rares"])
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
	y = heading(x, y - 10, L["Sharing"])
	y = check(x, y, "shareParty", L["Share with my party / raid"], L["Send sightings and kills of tracked mobs and rares to group members running Fantasy Glass Spotter, and keep what they send you."])
	y = check(x, y, "shareGuild", L["Share with my guild"], L["Same, with your guild. Off by default."])
	y = heading(x, y - 10, L["Window"])
	p.updScale, y = stepper(x, y, function() return string.format(L["Window scale:  %d%%"], math.floor(ns.db.settings.windowScale * 100 + 0.5)) end, function(d)
		local st = ns.db.settings
		st.windowScale = math.max(0.7, math.min(1.4, (st.windowScale or 1) + d * 0.05))
		win.spotterScale=nil;win:SetScale(st.windowScale)
	end)
	if ns.HasFGUI and ns.HasFGUI() then
		y = check(x, y, "fguiTheme", L["Use my Fantasy Glass UI theme"], L["Take the colours and fonts of your Fantasy Glass UI theme instead of Spotter's own Frosted HUD look."])
	end
	local advLeft = y

	x, y = COL_X[2], 0
	y = heading(x, y, L["Map & minimap"])
	y = check(x, y, "routes", L["Patrol routes"], L["Draw the paths that patrolling mobs walk."])
	y = check(x, y, "showAll", L["Show every recorded mob on the map"], L["Not just tracked ones. Untracked mobs show faded."])
	y = check(x, y, "glassPins", L["Glass map markers"], L["Markers in the Fantasy Glass style: a crown for elites, sparkles for rares, herbs and ore in their colours. Off: the plain icons."])
	y = check(x, y, "mapSearch", L["Search bar on the world map"], L["A glass search box in the world map's corner."])
	y = check(x, y, "edgeArrow", L["Minimap arrow to nearest spawn"], L["When no tracked spawn is on the minimap, an arrow on its rim points at the nearest one."])
	y = check(x, y, "nameplateTags", L["Tags on nameplates"], L["A tracked mob's mark, or a gold star for rares, over its nameplate."])
	y = check(x, y, "tooltipLines", L["Spotter lines in tooltips"], L["Respawn time, when a rare is usually up and what a kill is worth on mobs; best dropper and price on items."])
	p.updPin, y = stepper(x, y, function() return L["Map pin size:  "] .. ns.db.settings.pinSize end, function(d)
		local st = ns.db.settings
		st.pinSize = math.max(8, math.min(32, st.pinSize + d * 2))
		ns:Notify()
	end)
	y = heading(x, y - 10, L["Alerts & farming"])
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
	local try = T.Button(into, L["Try an alert"], 120, 28, nil, "bell")
	try:SetPoint("TOPLEFT", x, y)
	try:SetScript("OnClick", function() ns:TestAlert() end)
	y = y - 40
	y = check(x, y, "routeAutoAdvance", L["Farm route: auto next stop"], L["Move the route's waypoint on when you reach each stop."])
	y = check(x, y, "autoScan", L["Scan the Auction House when it opens"], L["At most once an hour. Without it, use the Spotter: scan prices button on the Auction House."])
	p.advHeight = -math.min(advLeft, y) + 8
	adv:SetHeight(p.advHeight)
	into = c

	-- data, full width (placed by Flow, under the advanced block when it's open)
	local dataTitle = T.Section(c, 12)
	dataTitle:SetText(L["Data"])
	local dd = T.Divider(c, 600)
	local stats = T.Text(c, 12, "dim")
	stats:SetWidth(600)
	stats:SetJustifyH("LEFT")
	p.stats = stats

	-- buttons, in rows that wrap
	local BUTTONS = {
		{ L["Share sightings..."], function() ns:ToggleShare() end, 150, nil, nil, "share" },
		{ L["Contribute data..."], function() ns:ToggleContribute() end, 150, nil, L["Help fill the database's gaps with your recordings (opt-in, nothing is sent automatically)"] },
		{ L["Report a problem"], function() ns:ToggleReport() end, 150 },
		{ L["What's new"], function() ns:ShowWhatsNew() end, 120 },
		{ L["Welcome"], function() ns:ShowWelcome() end, 110 },
		{ L["Delete my data"], function() StaticPopup_Show("FANTASYGLASSSPOTTER_RESET") end, 140, nil, L["Delete all your recorded sightings, kills and respawn times"], "trash" },
	}
	p.buttons = {}
	for i, d in ipairs(BUTTONS) do
		local b = T.Button(c, d[1], d[3], 30, d[4], d[6])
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
	local credit = T.Text(c, 11, "faint")
	credit:SetWidth(600)
	credit:SetJustifyH("LEFT")
	credit:SetText(L["Spawn, route, loot and name data: QuestieDB (GPLv3), Classic data converted to WoW: Forever maps."] .. "\n"
		.. L["Forever creatures, spots and drop chances: WoW Forever Community Data Pack by WowAddons (wowaddons.gg/data) and its contributors, CC BY 4.0."]
		.. (ns.foreverPack and (" " .. string.format(L["Pack %s of %s."], ns.foreverPack.version, ns.foreverPack.date)) or ""))

	-- the page's width: the cards share it, the columns split it
	function p:Layout()
		local w = math.max(560, math.floor(self:GetWidth() - 14))
		CW = w
		c:SetWidth(w)
		local cw = math.floor((w - 3 * 8) / 4)
		for i, card in ipairs(self.cards) do
			card:ClearAllPoints()
			card:SetPoint("TOPLEFT", (i - 1) * (cw + 8), -24)
			card:SetWidth(cw)
		end
		dd:SetWidth(w)
		stats:SetWidth(w)
		credit:SetWidth(w)
	end

	-- places the buttons and credit under the stats (which change length) and sizes the scroll area
	local function num(v, d) return type(v) == "number" and v or d end
	function p:Flow()
		local top = self.basicY - (rawget(self, "showAdvanced") and self.advHeight or 0) - 4
		dataTitle:ClearAllPoints(); dataTitle:SetPoint("TOPLEFT", 0, top)
		dd:ClearAllPoints(); dd:SetPoint("TOPLEFT", 0, top - 20)
		self.stats:ClearAllPoints(); self.stats:SetPoint("TOPLEFT", 0, top - 32)
		local yy = top - 32 - math.ceil(num(self.stats:GetStringHeight(), 60)) - 14
		local xx = 0
		for _, b in ipairs(self.buttons) do
			if xx + b:GetWidth() > CW then xx = 0; yy = yy - 38 end
			b:ClearAllPoints()
			b:SetPoint("TOPLEFT", xx, yy)
			xx = xx + b:GetWidth() + 8
		end
		yy = yy - 46
		credit:ClearAllPoints()
		credit:SetPoint("TOPLEFT", 0, yy)
		c:SetHeight(-yy + math.ceil(num(credit:GetStringHeight(), 24)) + 12)
		self.area:Update()
	end

	function p:Update()
		self:Layout()
		for key, cb in pairs(self.checks) do cb:SetChecked(ns.db.settings[key]) end
		if self.charCheck then self.charCheck:SetChecked(ns:UsesCharacterSettings()) end
		self.updPin()
		self.updScale()
		self.updCd()
		for _, upd in ipairs(self.soundSteppers) do upd() end
		for _, b in ipairs(self.modeChips) do b:SetSelected((ns.db.settings.rareAlerts or "all") == b.mode) end
		for _, card in ipairs(self.cards) do card:Paint() end
		local open = rawget(self, "showAdvanced") and true or false
		self.adv:SetShown(open)
		self.advToggle:SetText(open and L["Hide advanced settings"] or L["Advanced settings"])
		self.advToggle:SetIcon(open and "chevd" or "chev")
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
				lines[#lines + 1] = ns.Hex("good") .. L["Spotter network|r: connected"] .. "  " .. ns.Hex("faint")
					.. string.format(L["%d spots from other players this session"], N.stats.spotsConfirmed) .. "|r"
			elseif n and n.blocked then
				lines[#lines + 1] = ns.Hex("bad") .. L["Spotter network|r: the game doesn't allow it here"]
			else
				lines[#lines + 1] = ns.Hex("faint") .. L["Spotter network: connecting..."] .. "|r"
			end
		end
		if ns.aetherGuideLinked then
			lines[#lines + 1] = ns.Hex("text") .. L["AetherGuide linked|r: its lookups include Spotter's spawn spots."]
		end
		if ns.OpenMap and ns.OpenMap.Present() then
			lines[#lines + 1] = ns.Hex("text") .. L["OpenMap detected|r: pins and routes follow its seamless map; Fantasy Glass Spotter has switches in its menu."]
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
-- Refresh: which page shows, its top row, the list and the details (throttled after data changes)
---------------------------------------------------------------------------
local TAB_TITLE = {
 library = "Farming library",
	nearby = L["Fantasy Glass Spotter"], tracked = L["Tracked"], rares = L["Rares"], zones = L["Zones"],
	gathering = L["Gathering"], farm = L["Farm"], settings = L["Settings"], search = L["Search"],
}

-- the right column beside the list: the details (mobs), the farm card, or nothing
local function placeList(top, right, bottom)
	mid:ClearAllPoints()
	mid:SetPoint("TOPLEFT", body, "TOPLEFT", 0, top)
	mid:SetPoint("BOTTOMLEFT", body, "BOTTOMLEFT", 0, bottom or 0)
	if right then mid:SetPoint("RIGHT", right, "LEFT", -PAD, 0) else mid:SetPoint("RIGHT", body, "RIGHT", 0, 0) end
	listObj.content:SetWidth(math.max(100, (mid:GetWidth() or 400) - 10))
end

local function updateFarmCard(items)
	local card = farmCard
	local list = {}
	for _, it in ipairs(items) do if it.chartValue then list[#list + 1] = it end end
	local top = list[1] and list[1].chartValue or 1
	card.empty:SetShown(#list == 0)
	for i, bar in ipairs(card.bars) do
		local it = list[i]
		if it and i <= 6 then
			bar.name:SetText(it.chartName)
			bar.value:SetText(state.tab == "farm" and state.farmItem and string.format("%.1f", it.chartValue) or ns.MoneyShort(it.chartValue))
			local f = math.max(0.03, it.chartValue / math.max(top, 1e-6))
			bar.fill:SetWidth(math.max(2, (bar.track:GetWidth() or 100) * f))
			bar:Show()
		else
			bar:Hide()
		end
	end
	local scan = ns.MarketScanInfo and ns:MarketScanInfo()
	if state.farmMode == "gather" and not state.farmItem then
		card.note:SetText(L["Estimates from node spots, how fast you walk a loop and your Auction House prices."])
	elseif scan then
		card.note:SetText(string.format(L["Estimates from spawns, respawn, drop chances and your Auction House scan (%s ago)."], ns.FormatDuration(math.max(0, ns.Now() - scan))))
	else
		card.note:SetText(ns.Hex("warn") .. L["Vendor prices until you scan the Auction House"] .. "|r")
	end
	local sel = items[state.farmSel or 1]
	card.start:SetEnabled(sel ~= nil and sel.start ~= nil)
	card.sel = sel
end

local function updateRaresTop(items)
	local top = raresTop
	for key, b in pairs(top.views) do b:SetSelected(state.rareView == key) end
	-- the live card: the first rare that's up now
	local live
	if state.rareView ~= "log" then
		for _, it in ipairs(items) do if it.rank == 0 then live = it; break end end
	end
	top.live:SetShown(live ~= nil)
	if live then
		local info = ns:MobInfo(live.npcID)
		local e
		for _, x in pairs(ns.liveRares or {}) do if x.id == live.npcID then e = x end end
		ns.PinArt.Mob(top.live.mk, 36, ns.db.tracked[live.npcID], info and info.class or "rare")
		top.live.name:SetText((info and info.name or "?") .. "  " .. ns.Hex("good") .. "\194\183 " .. L["up now"] .. "|r")
		local where = e and ns.GetMapName(e.m) or ""
		local dist = ""
		if e and ns.YardsTo then
			local d = ns:YardsTo(e.m, e.x, e.y)
			if d then dist = "  \194\183  " .. math.floor(d + 0.5) .. L[" yards"] end
		end
		top.live.sub:SetText(where .. dist)
		top.live.e = e
		top.live.id = live.npcID
	end
	local s = ns.db.settings
	local mode = (s.rareAlerts == "watchlist" and L["watchlist only"]) or (s.rareAlerts == "off" and L["off"]) or L["all rares"]
	top.foot:SetText(string.format(L["Alerts: %s  \194\183  same-rare cooldown %d min"], mode, s.rareCooldown or 10))
	return live and 76 or 0
end

Refresh = function(resetScroll)
	if not win or not win:IsShown() then return end
	local s = ns.db.settings
	for key, btn in pairs(tabButtons) do btn:SetSelected(key == state.tab or (key == "nearby" and state.tab == "search") or (state.tab=="spawnbook" and key==spawnMode) or (state.tab=="harvest" and key=="gathering")) end
 local expected=state.tab~="settings" and s.compact==true
 win.compactBtn:SetShown(state.tab~="settings")
 if win.renderCompact~=expected then ns:ApplyCompact() end
	local tab = state.tab
	local discovery=tab=="library"
 local spawns=tab=="spawnbook"
 local harvest=tab=="harvest"
 win.search:SetShown(not discovery and not spawns and not harvest)
 if gatherBook and not harvest then gatherBook:hide() end
 if spawnBook and not spawns then spawnBook:hide() end
 if library and not discovery then library:hide() end
 local isSettings = tab == "settings"
	local gathering = tab == "gathering"
	local farm = tab == "farm"
	local rares = tab == "rares"
	local compact = expected
	if not spawns and not harvest then win.title:SetText(TAB_TITLE[tab] or L["Fantasy Glass Spotter"]) end

	settingsPanel:SetShown(isSettings)
	gath:SetShown(gathering)
	mid:SetShown(not isSettings and not gathering and not discovery and not spawns and not harvest)
	farmCard:SetShown(farm and not compact)
	raresTop:SetShown(rares)
 if harvest then
  det:Hide()
  gatherBook=gatherBook or ns:MakeGatherBook(win,body)
  local request=gatherRequest;gatherRequest=nil
  return gatherBook:show(request)
 end
 if spawns then
  det:Hide()
  if not spawnBook then
   spawnBook=ns:MakeSpawnBook(win,body,passFilters,function(key,id,map,filtered,view)
    state.tab=key
    if key=="nearby" and id and filtered then
     state.tab,state.item="search",nil
     win.search:SetText(tostring(id))
    elseif key=="rares" then
     state.rareView=view==2 and "watch" or view==4 and "log" or "live"
    end
    selectMob(id,map)
    listObj.scrollToSel=id~=nil
    Refresh(true)
   end)
  end
  local request=spawnRequest;spawnRequest=nil
  return spawnBook:show(request)
 end
 if discovery then
  det:Hide()
  if not library then
   local function details(key,id,map)
    state.item,state.zone=nil,nil
    selectMob(nil)
    if key=="mob" then
     return ns:OpenSpawnBook("nearby",id,map)
    elseif key=="zones" then state.tab,state.zone="zones",id
    else state.tab=key end
    Refresh(true)
   end
   library=ns:MakeLibrary(win,body,passFilters,details)
  end
  local q=libraryQuery;libraryQuery=nil
  return library:show(q)
 end
 if isSettings then
		win:SetSubtitle(L["Changes save as you go"])
		settingsPanel:Update()
		det:Hide()
		return
	end
	if gathering then
		det:Hide()
		gath:Layout()
		gath:Update(resetScroll)
		win:SetSubtitle(pageSubtitle)
		return
	end

	local search = tab == "search"
	local droppers = search and state.item ~= nil
	local zoneIndex = tab == "zones" and not state.zone
	local mobPage = not farm and not rares
	local showDet = mobPage and not compact and not zoneIndex
	det:SetShown(showDet)

	-- the top row: filter chips (mob lists) or the page's title and choices
	local chips = mobPage and not zoneIndex and tab ~= "tracked"
	for _, c in ipairs(mid.chips) do
		c:SetShown(chips)
		c:SetSelected(c.get())
	end
	mid.title:SetShown(farm)
	mid.back:SetShown((tab == "zones" and state.zone ~= nil) or droppers or (farm and state.farmItem ~= nil))
	mid.back:SetText(droppers and L["< Search"] or farm and L["< Farm"] or L["< Zones"])
	mid.mapAll:SetShown(droppers)
	mid.routeItem:SetShown(droppers)
	mid.bestItem:SetShown(droppers)
	mid.farmMobs:SetShown(farm and not state.farmItem)
	mid.farmGather:SetShown(farm and not state.farmItem)
	mid.farmMobs:SetSelected(state.farmMode ~= "gather")
	mid.farmGather:SetSelected(state.farmMode == "gather")
	-- right-hand chips, right to left
	local prevR
	for _, b in ipairs({ mid.back, mid.mapAll, mid.routeItem, mid.bestItem, mid.farmGather, mid.farmMobs }) do
		if b:IsShown() then
			b:ClearAllPoints()
			if prevR then b:SetPoint("RIGHT", prevR, "LEFT", -6, 0) else b:SetPoint("TOPRIGHT", mid, "TOPRIGHT", 0, 0) end
			prevR = b
		end
	end
	-- the heading stops short of the chips (long translations end in "..." instead of running under them)
	mid.title:ClearAllPoints()
	mid.title:SetPoint("TOPLEFT", 0, -7)
	if prevR then mid.title:SetPoint("RIGHT", prevR, "LEFT", -10, 0) end
	mid.title:SetWordWrap(false)
	mid.title:SetJustifyH("LEFT")
	local level = UnitLevel and UnitLevel("player") or 1
	if farm then
		mid.title:SetText(state.farmItem and string.format(L["Where to farm %s"], ns:ItemName(state.farmItem) or (L["Item "] .. state.farmItem))
			or state.farmMode == "gather" and L["Best places to gather"] or string.format(L["Best places to farm at level %d"], level))
	end

	-- column header
	local left, right, rightTip
	if farm then
		left, right = state.farmMode == "gather" and not state.farmItem and L["Zone"] or L["Mob [level], zone"], state.farmItem and L["Per hour"] or L["Gold / h"]
		rightTip = state.farmItem and L["About how many you'd get an hour there"] or L["About how much an hour of farming it is worth at market prices"]
	elseif rares then
		left, right = state.rareView == "log" and L["Rare, zone"] or L["Rare, level, zone"], state.rareView == "log" and L["Seen"] or L["Status"]
	elseif zoneIndex then
		left, right, rightTip = L["Zone"], L["Mobs"], L["How many kinds of mobs spawn there"]
	elseif droppers then
		left, right, rightTip = L["Mob, level, zone"], L["Chance"], L["How often it drops, from kills players counted (~ = few kills). Mobs without a chance: nobody counted yet."]
	else
		left, right = L["Mob, level, zone"], L["Spawns"]
		rightTip = L["How many spawn spots it has in its zone"]
	end
	mid.colL:SetText(left)
	mid.colR:SetText(right)
	mid.cols.rightTip = rightTip

	-- what the page holds, then where the list sits
	pageSubtitle = nil
	local items = buildItems()
	local liveH = rares and updateRaresTop(items) or 0
	local hasTop = chips or farm or mid.back:IsShown() or droppers
	local top = rares and -(34 + liveH) or (hasTop and -38 or 0)
	mid.cols:ClearAllPoints()
	mid.cols:SetPoint("TOPLEFT", mid, "TOPLEFT", 0, top)
	mid.cols:SetPoint("RIGHT", mid, "RIGHT", 0, 0)
	placeList(0, showDet and det or (farm and not compact and farmCard) or nil, rares and 26 or 0)
	listObj.scroll:ClearAllPoints()
	listObj.scroll:SetPoint("TOPLEFT", mid, "TOPLEFT", 0, top - 20)
	listObj.scroll:SetPoint("BOTTOMRIGHT", mid, "BOTTOMRIGHT", -8, 0)

	-- nothing selected (a new page): show the first mob, so the details never belong to another list
	if showDet and not state.selected then
		for _, it in ipairs(items) do
			if it.npcID then
				selectMob(it.npcID, it.mapID)
				it.selected = true
				break
			end
		end
	end
	listObj:SetItems(items, resetScroll)
	if farm and not compact then updateFarmCard(items) end
	win:SetSubtitle(pageSubtitle)
	if showDet then updateDetail() end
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
	ns.After(0.3, function() pending = false; Refresh() end)
end)

-- items the game named late (their names come from the game): redraw the details once they load
local itemWait = CreateFrame("Frame")
ns.OptionalEvent(itemWait,"GET_ITEM_INFO_RECEIVED")
local itemPending = false
itemWait:SetScript("OnEvent", function()
	if not win or not win:IsShown() or not state.selected or itemPending then return end
	itemPending = true
	ns.After(0.5, function() itemPending = false; if win:IsShown() and det:IsShown() then updateDetail() end end)
end)

function ns:ShowFarm(itemID)
	state.farmItem = itemID
	state.farmSel = 1
	self:ToggleWindow("farm", true)
end

local function setTab(key)
	if key ~= state.tab then selectMob(nil); state.farmSel = 1 end
	state.tab = key
	if key == "search" and not state.item then win.search:SetFocus() else win.search:ClearFocus() end
	Refresh(true)
end

---------------------------------------------------------------------------
-- Layout (runs on resize): the details column and the map preview keep their width
---------------------------------------------------------------------------
local function layout()
 if win and UIParent and UIParent.GetWidth and UIParent.GetHeight then
  local w,h=UIParent:GetWidth(),UIParent:GetHeight()
  if w>0 and h>0 then
   local scale=math.min(ns.db.settings.windowScale or 1,w/(win:GetWidth()+20),h/(win:GetHeight()+20))
   if win.spotterScale~=scale then win.spotterScale=scale;win:SetScale(scale) end
  end
 end
 if not det or not det.preview then return end
	PREVIEW_W = DET_W
	PREVIEW_H = math.floor(math.max(110, math.min(170, (det:GetHeight() or 480) - 360)))
	det.preview:SetSize(PREVIEW_W, PREVIEW_H)
	det.preview.canvas:SetSize(PREVIEW_W - 2, PREVIEW_H - 2)
	-- as many drop lines as fit between the drops heading and the actions
	local room = (det:GetHeight() or 480) - (PREVIEW_H + 250)
	det.dropRoom = math.max(2, math.min(#det.dropLines, math.floor(room / 18)))
	if win:IsShown() then Refresh() end
end

---------------------------------------------------------------------------
-- Build the window
---------------------------------------------------------------------------
local TABS = {
 { "reforged", "Dashboard", "route" },
 { "library", "Library", "search" },
	{ "nearby", L["Spawns"], "pin" },
	{ "tracked", L["Tracked"], "star" },
	{ "rares", L["Rares"], "eye" },
	{ "zones", L["Zones"], "map" },
	{ "gathering", L["Gathering"], "leaf" },
	{ "farm", L["Farm"], "coin" },
	{ "settings", L["Settings"], "gear" },
}

local function tip(frame, lines)
	frame:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		local t = type(lines) == "function" and lines() or lines
		GameTooltip:AddLine(t[1], 1, 1, 1, true)
		if t[2] then GameTooltip:AddLine(t[2], 0.8, 0.8, 0.8, true) end
		GameTooltip:Show()
	end)
	frame:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

local function buildDetails(parent)
	local T = ns.Theme
	det = CreateFrame("Frame", nil, parent)
	det:SetWidth(DET_W)
	det:SetPoint("TOPRIGHT", 0, 0)
	det:SetPoint("BOTTOMRIGHT", 0, 0)
	local line = T.VLine(det)
	line:SetPoint("TOPRIGHT", det, "TOPLEFT", -PAD + 1, PAD)
	line:SetPoint("BOTTOMRIGHT", det, "BOTTOMLEFT", -PAD + 1, -PAD)
	det.empty = T.Text(det, 12, "faint")
	det.empty:SetPoint("CENTER")
	det.empty:SetWidth(240)
	det.empty:SetText(L["Select a mob to see where it spawns.\n\nThe star at the end of a row tracks it; right-click a row for more."])

	local c = CreateFrame("Frame", nil, det)
	c:SetAllPoints()
	det.content = c
	det.mk = CreateFrame("Frame", nil, c)
	det.mk:SetSize(34, 34)
	det.mk:SetPoint("TOPLEFT", 0, 0)
	det.name = T.Text(c, 20, "title")
	det.name:SetPoint("TOPLEFT", det.mk, "TOPRIGHT", 10, 2)
	det.name:SetPoint("RIGHT", c, "RIGHT", 0, 0)
	det.name:SetJustifyH("LEFT")
	det.name:SetWordWrap(false)
	det.sub = T.Text(c, 12, "faint")
	det.sub:SetPoint("TOPLEFT", det.name, "BOTTOMLEFT", 0, -2)
	det.sub:SetPoint("RIGHT", c, "RIGHT", 0, 0)
	det.sub:SetJustifyH("LEFT")
	det.sub:SetWordWrap(false)

	-- map preview: the spawns on the zone's map, zoomed in on them
	local pv = CreateFrame("Button", nil, c)
	pv:SetSize(PREVIEW_W, PREVIEW_H)
	pv:SetPoint("TOPLEFT", 0, -46)
	pv.shape = T.Shape(pv, "r6", "OVERLAY", 6)
	T.Paint(pv.shape, function(o) o:Set(nil, { "border", T.LINE_A + 0.06 }) end)
	pv.canvas = CreateFrame("Frame", nil, pv)
	pv.canvas:SetPoint("TOPLEFT", 1, -1)
	pv.canvas:SetSize(PREVIEW_W - 2, PREVIEW_H - 2)
	pv.canvas:SetClipsChildren(true)
	local bg = pv.canvas:CreateTexture(nil, "BACKGROUND", nil, -8)
	bg:SetAllPoints()
	bg:SetColorTexture(0.15, 0.19, 0.24, 1)
	local tint = pv.canvas:CreateTexture(nil, "ARTWORK", nil, 7)
	tint:SetAllPoints()
	T.Gradient(tint, "VERTICAL", 0.06, 0.07, 0.11, 0.35, 0.06, 0.07, 0.11, 0.05)
	pv.noArt = T.Text(pv.canvas, 11, "faint")
	pv.noArt:SetPoint("CENTER")
	pv.noArt:SetText(L["(map image unavailable)"])
	pv.zoom = T.Text(pv.canvas, 10, "num-faint")
	pv.zoom:SetPoint("BOTTOMRIGHT", -6, 5)
	pv.player = pv.canvas:CreateTexture(nil, "OVERLAY", nil, 7)
	pv.player:SetSize(7, 7)
	pv.player:SetColorTexture(0.4, 1, 1, 1)
	pv:SetScript("OnClick", function()
		local m = state.mapList and state.mapList[state.mapIdx]
		if state.selected and m then ns:Preview(state.selected, m[1]) end
	end)
	pv:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Click to open on the world map"], 1, 1, 1)
		GameTooltip:AddLine(L["Big icons: your sightings. Small: database."], 0.8, 0.8, 0.8)
		GameTooltip:AddLine(L["Faded icons: killed recently, probably not back yet"], 0.8, 0.8, 0.8)
		GameTooltip:AddLine(L["Lines: patrol routes. Cyan square: you"], 0.4, 1, 1)
		if view.z > 1 then GameTooltip:AddLine(L["Zoomed in on the spawns"], 0.8, 0.8, 0.8) end
		GameTooltip:Show()
	end)
	pv:SetScript("OnLeave", function() GameTooltip:Hide() end)
	det.preview = pv

	-- the zone shown, and < > when it spawns in several
	det.zone = T.Text(c, 11, "dim")
	det.zone:SetPoint("TOPLEFT", pv, "BOTTOMLEFT", 2, -7)
	det.zone:SetJustifyH("LEFT")
	det.zone:SetWordWrap(false)
	det.next = T.Button(c, "chev", 22, 20, "icon")
	det.next:SetPoint("TOPRIGHT", pv, "BOTTOMRIGHT", 0, -4)
	det.prev = T.Button(c, "chevl", 22, 20, "icon")
	det.prev:SetPoint("RIGHT", det.next, "LEFT", -2, 0)
	det.zone:SetPoint("RIGHT", det.prev, "LEFT", -6, 0)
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

	-- three tiles: respawn, last kill, up?
	det.tiles = {}
	local tw = math.floor((DET_W - 12) / 3)
	for i = 1, 3 do
		local t = CreateFrame("Frame", nil, c)
		t:SetSize(tw, 46)
		if i == 1 then t:SetPoint("TOPLEFT", det.zone, "BOTTOMLEFT", -2, -10) else t:SetPoint("LEFT", det.tiles[i - 1], "RIGHT", 6, 0) end
		T.Glass(t, "panel")
		t.label = T.Text(t, 10, "label")
		t.label:SetPoint("TOPLEFT", 10, -8)
		t.value = T.Text(t, 15, "num")
		t.value:SetPoint("TOPLEFT", t.label, "BOTTOMLEFT", 0, -3)
		t.value:SetPoint("RIGHT", -6, 0)
		t.value:SetJustifyH("LEFT")
		t.value:SetWordWrap(false)
		det.tiles[i] = t
	end
	local div = T.Divider(c, DET_W)
	div:SetPoint("TOPLEFT", det.tiles[1], "BOTTOMLEFT", 0, -12)

	-- drops: name and chance, most likely first
	det.dropsTitle = T.Section(c, 12)
	det.dropsTitle:SetPoint("TOPLEFT", div, "BOTTOMLEFT", 0, -12)
	det.dropsTitle:SetText(L["Drops"])
	det.worth = T.Text(c, 11, "faint")
	det.worth:SetPoint("RIGHT", c, "RIGHT", 0, 0)
	det.worth:SetPoint("BOTTOM", det.dropsTitle, "BOTTOM", 0, 0)
	det.worth:SetJustifyH("RIGHT")
	det.dropLines = {}
	for i = 1, 8 do
		local ln = CreateFrame("Frame", nil, c)
		ln:SetHeight(18)
		ln:SetPoint("TOPLEFT", det.dropsTitle, "BOTTOMLEFT", 0, -6 - (i - 1) * 18)
		ln:SetPoint("RIGHT", c, "RIGHT", 0, 0)
		ln.r = T.Text(ln, 12, "num")
		ln.r:SetPoint("RIGHT", 0, 0)
		ln.l = T.Text(ln, 12, "dim")
		ln.l:SetPoint("LEFT", 0, 0)
		ln.l:SetPoint("RIGHT", ln.r, "LEFT", -8, 0)
		ln.l:SetJustifyH("LEFT")
		ln.l:SetWordWrap(false)
		det.dropLines[i] = ln
	end
	det.dropsNone = T.Text(c, 12, "faint")
	det.dropsNone:SetPoint("TOPLEFT", det.dropsTitle, "BOTTOMLEFT", 0, -6)
	det.dropsNone:SetText(L["No known drops|r"])
	-- the full list on hover
	local dropsHit = CreateFrame("Frame", nil, c)
	dropsHit:SetPoint("TOPLEFT", det.dropsTitle, "TOPLEFT", 0, 4)
	dropsHit:SetPoint("RIGHT", c, "RIGHT")
	dropsHit:SetHeight(28 + 18 * 8)
	dropsHit:EnableMouse(true)
	det.dropsMore = T.Text(c, 11, "faint")
	det.dropsMore:SetPoint("BOTTOMLEFT", dropsHit, "BOTTOMLEFT", 0, 0)
	dropsHit:SetScript("OnEnter", function(self)
		local ids = rawget(det, "dropIDs") or {}
		local skins = state.selected and ns:SkinsOf(state.selected) or {}
		if #ids == 0 and #skins == 0 then return end
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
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
		local loot, skin
		if ns.MobWorth then loot, skin = ns:MobWorth(state.selected) end
		if loot and (loot > 0 or (skin or 0) > 0) then
			GameTooltip:AddLine(" ")
			GameTooltip:AddDoubleLine(L["Worth per kill"], ns.MoneyText(loot) .. ((skin or 0) > 0 and (ns.Hex("faint") .. "  +" .. ns.MoneyText(skin) .. " " .. L["skinned"] .. "|r") or ""), 0.6, 0.8, 1, 1, 1, 1)
		end
		if any then GameTooltip:AddLine(L["Chance / kills counted by players (WoW Forever data pack). ~ = few kills, rough."], 0.6, 0.6, 0.6, true) end
		if #ids > 25 then GameTooltip:AddLine("+" .. (#ids - 25) .. L[" more"], 0.6, 0.6, 0.6) end
		GameTooltip:Show()
	end)
	dropsHit:SetScript("OnLeave", function() GameTooltip:Hide() end)

	-- actions, along the bottom: Track (filled when tracking), Waypoint, Route, and more
	local function currentMap()
		local m = state.mapList and state.mapList[state.mapIdx]
		return m and m[1]
	end
	det.track = T.Button(c, L["Track"], 84, 32, "primary", "star")
	det.track:SetPoint("BOTTOMLEFT", 0, 0)
	det.track:SetScript("OnClick", function() if state.selected then ns:ToggleTrack(state.selected) end end)
	-- tracking: the light button; not tracking: a plain one
	local trackSel = det.track.SetSelected
	function det.track:SetSelected(on)
		self.isOn = on
		trackSel(self, false)
	end
	det.way = T.Button(c, L["Waypoint"], 96, 32, nil, "pin")
	det.way:SetPoint("LEFT", det.track, "RIGHT", 6, 0)
	det.way:SetScript("OnClick", function() if state.selected then ns:SetWaypoint(state.selected) end end)
	tip(det.way, { L["Waypoint to nearest spawn"] })
	det.route = T.Button(c, L["Route"], 72, 32, nil, "route")
	det.route:SetPoint("LEFT", det.way, "RIGHT", 6, 0)
	det.route:SetScript("OnClick", function() if state.selected then ns:RouteForMob(state.selected, currentMap()) end end)
	tip(det.route, { L["Farm route"], L["A short loop through this mob's spawns in the zone shown"] })
	det.more = T.Button(c, "more", 30, 32, nil, "more")
	det.more:SetText("")
	det.more:SetPoint("LEFT", det.route, "RIGHT", 6, 0)
	det.more:SetScript("OnClick", function() if state.selected then ns:MobMenu(state.selected, currentMap(), { noDetails = true }) end end)
	tip(det.more, { L["More"], L["Everything you can do with it (same as right-clicking it in the list)"] })
	return det
end

local function buildFarmCard(parent)
	local T = ns.Theme
	local card = CreateFrame("Frame", nil, parent)
	card:SetWidth(DET_W - 20)
	card:SetPoint("TOPRIGHT", 0, -38)
	card:SetPoint("BOTTOMRIGHT", 0, 0)
	T.Glass(card, "panel")
	card.title = T.Section(card, 12)
	card.title:SetPoint("TOPLEFT", 12, -12)
	card.title:SetText(L["Compared"])
	card.bars = {}
	for i = 1, 6 do
		local bar = CreateFrame("Frame", nil, card)
		bar:SetHeight(18)
		bar:SetPoint("TOPLEFT", 12, -36 - (i - 1) * 22)
		bar:SetPoint("RIGHT", -12, 0)
		bar.name = T.Text(bar, 11, "dim")
		bar.name:SetPoint("LEFT", 0, 0)
		bar.name:SetWidth(96)
		bar.name:SetJustifyH("LEFT")
		bar.name:SetWordWrap(false)
		bar.value = T.Text(bar, 11, "num-dim")
		bar.value:SetPoint("RIGHT", 0, 0)
		bar.value:SetWidth(52)
		bar.value:SetJustifyH("RIGHT")
		bar.track = CreateFrame("Frame", nil, bar)
		bar.track:SetHeight(8)
		bar.track:SetPoint("LEFT", bar.name, "RIGHT", 6, 0)
		bar.track:SetPoint("RIGHT", bar.value, "LEFT", -6, 0)
		local tr = T.Slice(bar.track:CreateTexture(nil, "BACKGROUND"), "pill_xs")
		tr:SetAllPoints()
		T.Paint(tr, function(t) t:SetVertexColor(1, 1, 1, T.WASH_A + 0.02) end)
		bar.fill = T.Slice(bar.track:CreateTexture(nil, "ARTWORK"), "pill_xs")
		bar.fill:SetPoint("TOPLEFT"); bar.fill:SetPoint("BOTTOMLEFT")
		T.Paint(bar.fill, function(t, P) t:SetVertexColor(P.money[1], P.money[2], P.money[3], 1) end)
		card.bars[i] = bar
	end
	-- nothing ranked yet: say so where the bars would be
	card.empty = T.Text(card, 12, "faint")
	card.empty:SetPoint("TOPLEFT", 12, -40)
	card.empty:SetPoint("RIGHT", -12, 0)
	card.empty:SetJustifyH("LEFT")
	card.empty:SetText(L["The top places show here once there's something to rank."])
	local div = T.Divider(card, DET_W - 44)
	div:SetPoint("TOPLEFT", 12, -36 - 6 * 22 - 4)
	card.note = T.Text(card, 12, "dim")
	card.note:SetPoint("TOPLEFT", div, "BOTTOMLEFT", 0, -10)
	card.note:SetPoint("RIGHT", -12, 0)
	card.note:SetJustifyH("LEFT")
	card.start = T.Button(card, L["Start farm route"], DET_W - 44, 32, "primary", "route")
	card.start:SetPoint("BOTTOMLEFT", 12, 12)
	card.start:SetPoint("BOTTOMRIGHT", -12, 12)
	card.start:SetScript("OnClick", function() local sel = rawget(card, "sel"); if sel and sel.start then sel.start() end end)
	return card
end

local function buildRaresTop(parent)
	local T = ns.Theme
	local top = CreateFrame("Frame", nil, parent)
	top:SetPoint("TOPLEFT", 0, 0)
	top:SetPoint("BOTTOMRIGHT", 0, 0)
	top.views = {}
	local prev
	for _, v in ipairs({ { "live", L["Live & timers"] }, { "log", L["Rare log"] }, { "watch", L["Watchlist"] } }) do
		local b = T.Chip(top, v[2])
		if prev then b:SetPoint("LEFT", prev, "RIGHT", 6, 0) else b:SetPoint("TOPLEFT", 0, 0) end
		b:SetScript("OnClick", function() state.rareView = v[1]; selectMob(nil); Refresh(true) end)
		top.views[v[1]] = b
		prev = b
	end
	-- the rare that's up right now
	local live = CreateFrame("Frame", nil, top)
	live:SetHeight(64)
	live:SetPoint("TOPLEFT", 0, -36)
	live:SetPoint("RIGHT", 0, 0)
	live.shape = T.Shape(live, "r6", "BACKGROUND")
	T.Paint(live.shape, function(o) o:Set({ "accent", 0.10 }, { "border", T.LINE_A }) end)
	live.mk = CreateFrame("Frame", nil, live)
	live.mk:SetSize(36, 36)
	live.mk:SetPoint("LEFT", 12, 0)
	live.name = T.Text(live, 15, "strong")
	live.name:SetPoint("TOPLEFT", 60, -14)
	live.sub = T.Text(live, 12, "dim")
	live.sub:SetPoint("TOPLEFT", live.name, "BOTTOMLEFT", 0, -3)
	live.way = T.Button(live, L["Waypoint"], 110, 30, "primary", "pin")
	live.way:SetPoint("RIGHT", -12, 0)
	live.way:SetScript("OnClick", function()
		local e = rawget(live, "e")
		if e then ns:WaypointAt(e.m, e.x, e.y, e.name) elseif rawget(live, "id") then ns:SetWaypoint(live.id) end
	end)
	top.live = live
	-- alerts, at the bottom
	top.bell = T.Icon(top, "bell", 14, "faint")
	top.bell:SetPoint("BOTTOMLEFT", 0, 4)
	top.foot = T.Text(top, 12, "faint")
	top.foot:SetPoint("LEFT", top.bell, "RIGHT", 8, 0)
	return top
end

local function build()
	local T = ns.Theme
	ns:EnsureData()
	local s = ns.db.settings
	win = T.Window("FantasyGlassSpotterFrame", s.windowW or W, s.windowH or H, L["Fantasy Glass Spotter"])
	win:SetScale(s.windowScale or 1)

	-- one search for everything, in the header: mobs, items, herbs and ore, zones
	win.search = T.SearchBox(win, 240, 30, L["Search mobs, items, herbs..."])
	win.search:SetPoint("TOPRIGHT", -84, -11)
	win.search:HookScript("OnTextChanged", function(self)
		local q = self:GetText() or ""
		if q ~= "" and (state.tab ~= "search" or state.item) then
			state.tab, state.item = "search", nil
		end
		if state.tab == "search" then selectMob(nil); Refresh(true) end
	end)
	win.search:SetScript("OnEnterPressed", function(self) rememberSearch(self:GetText()); self:ClearFocus() end)

	-- compact mode: a narrow window with just the list
	win.compactBtn = T.Button(win, "compact", 28, 28, "icon")
	win.compactBtn:SetPoint("RIGHT", win.close, "LEFT", -4, 0)
	win.compactBtn:SetScript("OnClick", function() ns:SetCompact(not s.compact) end)
	tip(win.compactBtn, function()
		return { s.compact and L["Full window"] or L["Compact window"], s.compact and L["Details, settings and the full sidebar"] or L["Just the list, to keep open while you play"] }
	end)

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
	grip:SetAlpha(0.5)
	grip:SetScript("OnMouseDown", function() win:StartSizing("BOTTOMRIGHT") end)
	grip:SetScript("OnMouseUp", function()
		win:StopMovingOrSizing()
		if win.renderCompact then s.compactH = math.floor(win:GetHeight())
		else s.windowW, s.windowH = math.floor(win:GetWidth()), math.floor(win:GetHeight()) end
		layout()
	end)
	win:SetScript("OnSizeChanged", function() layout() end)
 ns.OptionalEvent(win,"DISPLAY_SIZE_CHANGED");ns.OptionalEvent(win,"UI_SCALE_CHANGED")
 win:HookScript("OnEvent",function(_,event)
  if win:IsShown() and (event=="DISPLAY_SIZE_CHANGED" or event=="UI_SCALE_CHANGED") then layout() end
 end)

	-- sidebar
	local rail = T.VLine(win)
	rail:SetPoint("TOPLEFT", SIDEBAR, -T.HEADER_H)
	rail:SetPoint("BOTTOMLEFT", SIDEBAR, 1)
	win.rail = rail
	win.navButtons = {}
	for i, t in ipairs(TABS) do
		local b = T.Button(win, t[2], SIDEBAR - 20, 36, "nav", t[3])
		b:SetPoint("TOPLEFT", 10, -(T.HEADER_H + 7) - (i - 1) * 37)
		b:SetScript("OnClick", function()
   if t[1]=="reforged" then win:Hide();ns:ToggleFarmDashboard(ns.libraryReturn or "Farm")
   elseif t[1]=="nearby" or t[1]=="tracked" or t[1]=="rares" then ns:OpenSpawnBook(t[1])
   elseif t[1]=="settings" then ns:ToggleFarmDashboard("Settings","Interface")
   elseif t[1]=="gathering" then ns:OpenGatherBook()
   else setTab(t[1]) end
  end)
		b.name = t[2]
		tabButtons[t[1]] = b
		win.navButtons[#win.navButtons + 1] = b
	end
	-- at the bottom: track your target, and whether you're recording
	local targetBtn = T.Button(win, L["Track target"], SIDEBAR - 20, 30, nil, "target")
	targetBtn:SetPoint("BOTTOMLEFT", 10, 48)
	targetBtn:SetScript("OnClick", function() ns:TrackTarget() end)
	local recBtn = T.Button(win, "", SIDEBAR - 20, 30, "ghost", "rec")
	recBtn:SetPoint("BOTTOMLEFT", 10, 12)
	recBtn.labelX = 12
	recBtn:SetScript("OnClick", function()
		s.record = not s.record
		ns:Notify()
	end)
	local function updateRec()
  s=ns.db.settings
		recBtn:SetText(s.record and L["Recording"] or L["Not recording"])
		local c = s.record and T.P.good or T.P.bad
		recBtn.icon:SetVertexColor(c[1], c[2], c[3], 1)
	end
	recBtn:HookScript("OnEnter", function(self)
		updateRec()
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Click to turn recording "] .. (s.record and L["off"] or L["on"]), 1, 1, 1)
		GameTooltip:Show()
	end)
	recBtn:HookScript("OnLeave", function() updateRec(); GameTooltip:Hide() end)
	ns:OnChange(updateRec)
	updateRec()
	win.targetBtn, win.recBtn = targetBtn, recBtn
	-- in compact mode the labels are hidden: the name shows on hover
	for _, b in ipairs(win.navButtons) do
		b:HookScript("OnEnter", function(self)
			if not win.renderCompact then return end
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:AddLine(self.name)
			GameTooltip:Show()
		end)
		b:HookScript("OnLeave", function() GameTooltip:Hide() end)
	end

	-- the page area
	body = CreateFrame("Frame", nil, win)
	body:SetPoint("TOPLEFT", SIDEBAR + PAD, -(T.HEADER_H + PAD))
	body:SetPoint("BOTTOMRIGHT", -PAD, PAD)

	buildDetails(body)
	farmCard = buildFarmCard(body)
	raresTop = buildRaresTop(body)

	-- the list, with its top row of chips and its column header
	mid = CreateFrame("Frame", nil, body)
	mid:SetPoint("TOPLEFT", 0, 0)
	mid:SetPoint("BOTTOMLEFT", 0, 0)
	mid:SetPoint("RIGHT", det, "LEFT", -PAD, 0)
	mid.title = T.Section(mid, 12)
	mid.title:SetPoint("TOPLEFT", 0, -7)
	local CHIPS = {
		{ L["All"], function() local f = ns.db.settings.filters; return not (f.rare or f.elite or f.level) end,
			function() local f = ns.db.settings.filters; f.rare, f.elite, f.level = false, false, false end, L["Every mob (no filter)"] },
		{ L["Rares"], function() return s.filters.rare end, function() s.filters.rare = not s.filters.rare end, L["Only rare mobs"] },
		{ L["Elites"], function() return s.filters.elite end, function() s.filters.elite = not s.filters.elite end, L["Only elites (and rare elites, bosses)"] },
		{ L["My level"], function() return s.filters.level end, function() s.filters.level = not s.filters.level end, L["Only mobs near your level (-6 to +4)"] },
	}
	mid.chips = {}
	local prev
	for i, c in ipairs(CHIPS) do
		local b = T.Chip(mid, c[1])
		if prev then b:SetPoint("LEFT", prev, "RIGHT", 6, 0) else b:SetPoint("TOPLEFT", 0, 0) end
		b.get = function() return c[2]() and true or false end
		b:SetScript("OnClick", function() c[3](); Refresh(true) end)
		tip(b, { c[4] })
		mid.chips[i] = b
		prev = b
	end
	-- chips on the right: back, and for an item's droppers: map, route, best places
	mid.back = T.Chip(mid, L["< Zones"])
	mid.back:SetScript("OnClick", function()
		if state.tab == "search" then state.item = nil elseif state.tab == "farm" then state.farmItem = nil else state.zone = nil end
		selectMob(nil)
		Refresh(true)
	end)
	mid.mapAll = T.Chip(mid, L["Map"])
	mid.mapAll:SetScript("OnClick", function()
		if state.item then ns:PreviewMany(ns:DroppersOf(state.item), ns:ItemName(state.item)) end
	end)
	tip(mid.mapAll, { L["Show every mob that drops this on the world map"] })
	mid.routeItem = T.Chip(mid, L["Route"])
	mid.routeItem:SetScript("OnClick", function() if state.item then ns:RouteForItem(state.item) end end)
	tip(mid.routeItem, { L["Farming route through the spawns of every mob that drops this"] })
	mid.bestItem = T.Chip(mid, L["Best"])
	mid.bestItem:SetScript("OnClick", function()
		if not state.item then return end
		state.farmItem, state.tab, state.farmSel = state.item, "farm", 1
		selectMob(nil)
		Refresh(true)
	end)
	tip(mid.bestItem, { L["The best places to farm this at your level"] })
	mid.farmMobs = T.Chip(mid, L["Gold / hour"])
	mid.farmMobs:SetScript("OnClick", function() state.farmMode, state.farmSel = "mobs", 1; Refresh(true) end)
	tip(mid.farmMobs, { L["Rank mobs to farm"] })
	mid.farmGather = T.Chip(mid, L["Herbs & ore"])
	mid.farmGather:SetScript("OnClick", function() state.farmMode, state.farmSel = "gather", 1; Refresh(true) end)
	tip(mid.farmGather, { L["Rank zones for the herbs and ore you can gather"] })

	-- column header: what the list shows
	mid.cols = CreateFrame("Frame", nil, mid)
	mid.cols:SetHeight(14)
	mid.colL = T.Text(mid.cols, 10, "label")
	mid.colL:SetPoint("LEFT", 10, 0)
	mid.colL:SetJustifyH("LEFT")
	mid.colR = T.Text(mid.cols, 10, "label")
	mid.colR:SetPoint("RIGHT", -38, 0)
	mid.colR:SetJustifyH("RIGHT")
	mid.cols:EnableMouse(true)
	mid.cols:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["What the list shows"])
		if self.rightTip then GameTooltip:AddLine(self.rightTip, 0.8, 0.8, 0.8, true) end
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(L["Crown: elite. Sparkles: rare. Gold star: tracked."], 1, 1, 1, true)
		GameTooltip:AddLine(L["[12-14]: its level"], 0.8, 0.8, 0.8)
		GameTooltip:Show()
	end)
	mid.cols:SetScript("OnLeave", function() GameTooltip:Hide() end)

	listObj = createList(mid, 400)

	gath = buildGathering(body)
	gath:Hide()
	settingsPanel = buildSettings(body)
	settingsPanel:Hide()

	win:HookScript("OnHide",function()
  if library then library:release() end
  if spawnBook then spawnBook:hide() end
  if gatherBook then gatherBook:hide() end
 end)
 win:SetScript("OnShow", function()
  if not state.tab then state.tab = next(ns.db.tracked) and "tracked" or "nearby" end
		ns:ApplyCompact()
		layout()
		Refresh(true)
	end)
	win:Hide()
end

-- compact: an icon-only sidebar and the list; full: everything
local COMPACT_SIDE = 56
local COMPACT_LIST = 330
function ns:ApplyCompact()
	if not win then return end
	local s = self.db.settings
	local c = state.tab~="settings" and s.compact==true
 win.renderCompact=c
 win.compactBtn:SetShown(state.tab~="settings")
 local side = c and COMPACT_SIDE or SIDEBAR
	for i, b in ipairs(win.navButtons) do
  local step=c and 32 or 37
  b:ClearAllPoints();b:SetPoint("TOPLEFT",10,-(ns.Theme.HEADER_H+7)-(i-1)*step)
  b:SetHeight(step-1)
  b:SetWidth(side - 20)
		b.label:SetAlpha(c and 0 or 1)
	end
	win.rail:ClearAllPoints()
	win.rail:SetPoint("TOPLEFT", side, -ns.Theme.HEADER_H)
	win.rail:SetPoint("BOTTOMLEFT", side, 1)
	win.targetBtn:SetShown(not c)
	win.recBtn:SetShown(not c)
	body:ClearAllPoints()
	body:SetPoint("TOPLEFT", side + PAD, -(ns.Theme.HEADER_H + PAD))
	body:SetPoint("BOTTOMRIGHT", -PAD, PAD)
	win.title:SetShown(not c)
	win.subtitle:SetShown(not c)
	win.search:ClearAllPoints()
	if c then
		win.search:SetPoint("TOPLEFT", 52, -11)
		win.search:SetPoint("RIGHT", win.compactBtn, "LEFT", -6, 0)
	else
		win.search:SetWidth(240)
		win.search:SetPoint("RIGHT", win.compactBtn, "LEFT", -8, 0)
	end
	local w = c and (side + PAD + COMPACT_LIST + PAD) or (s.windowW or W)
	local h = c and (s.compactH or 520) or (s.windowH or H)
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

function ns:OpenGatherBook(name,map,query,kind,npc)
 gatherRequest={key=name,map=map,query=query,kind=kind,npc=npc}
 self:OpenSpotterLibrary("harvest")
end

function ns:OpenSpawnBook(mode,id,map,query)
 spawnMode=mode
 spawnRequest={mode=mode,id=id,map=map,query=query}
 self:OpenSpotterLibrary("spawnbook")
end

function ns:OpenSpotterLibrary(tab,query)
 if not tab and self.MakeLibrary then tab="library";libraryQuery=query end
 local panel=FantasyGlassSpotterFarmDashboard
 if panel and panel:IsShown() then panel:Hide() end
 if tab or not win or not win:IsShown() then self:ToggleWindow(tab) end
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
 if self.MakeSpawnBook and self.ValidID(npcID) then return self:OpenSpawnBook("nearby",npcID) end
	if not win then build() end
	selectMob(npcID)
	listObj.scrollToSel = true
	if not state.tab or state.tab=="library" or state.tab == "settings" or state.tab == "gathering" or state.tab == "farm" or state.tab == "rares" then state.tab = "search" end
	if win:IsShown() then Refresh() else win:Show() end
end

-- open the loot search on an item's droppers
function ns:ShowItem(itemID)
	if not win then build() end
	state.tab, state.searchMode, state.item = "search", "items", itemID
	if win:IsShown() then Refresh(true) else win:Show() end
end
