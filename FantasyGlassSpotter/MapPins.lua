-- Fantasy Glass Spotter: world map pins
-- Draws pins on the world map canvas. Points recorded on a zone map are
-- also projected onto parent maps (continent view) when possible.

local ADDON, ns = ...
local L = ns.L

local pins = {}
local used = 0
local canvas
local routeLayer, routeLines
local lastMap, lastScale, lastW
local dirty = true

local function onEnter(self)
	local info = ns:MobInfo(self.npcID)
	if not info then return end
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	local icon = ns.db.tracked[self.npcID]
	local color = ns.ICON_COLORS[icon or 8] or "ffffff"
	GameTooltip:AddLine("|cff" .. color .. info.name .. "|r")
	if info.subName then GameTooltip:AddLine("<" .. info.subName .. ">", 0.8, 0.8, 0.8) end
	if info.minLevel then
		local lvl = info.minLevel == info.maxLevel and tostring(info.minLevel) or (info.minLevel .. "-" .. info.maxLevel)
		local cls = (info.class and info.class ~= "normal") and (" (" .. info.class .. ")") or ""
		GameTooltip:AddLine(L["Level "] .. lvl .. cls, 1, 1, 1)
	end
	local p = self.point
	if p.from then
		GameTooltip:AddLine(string.format(L["Spawn point from %s"], p.from), 0.6, 0.8, 1)
	elseif p.db then
		GameTooltip:AddLine(L["Spawn point from the bundled database"], 0.6, 0.8, 1)
		local moved, visits = false, 0
		if ns.SpotLooksMoved and self.srcMap then moved, visits = ns:SpotLooksMoved(self.npcID, self.srcMap, p.x, p.y) end
		if moved then
			GameTooltip:AddLine(string.format(L["Probably moved: you've been here %d times and never seen it"], visits), 1, 0.6, 0.4, true)
		end
	else
		GameTooltip:AddLine(string.format(L["You've seen it here %d time%s"], p.n, p.n == 1 and "" or "s"), 0.4, 1, 0.4)
	end
	GameTooltip:AddLine(string.format(L["Coords: %.1f, %.1f"], self.zx * 100, self.zy * 100), 0.8, 0.8, 0.8)
	if ns.PointStatus and self.srcMap then
		local status, down = ns:PointStatus(self.npcID, self.srcMap, self.zx, self.zy)
		if status then GameTooltip:AddLine(status, down and 1 or 0.5, down and 0.5 or 1, 0.5) end
	end
	local est, n
	if ns.RespawnEstimate then est, n = ns:RespawnEstimate(self.npcID) end
	if est then GameTooltip:AddLine(L["Respawn ~"] .. ns.FormatDuration(est) .. " (" .. n .. L[" measured)"], 0.8, 0.8, 0.8) end
	if ns.RoutesFor and ns:RoutesFor(self.npcID) then GameTooltip:AddLine(L["Patrols: see the line on the map"], 0.6, 0.8, 1) end
	if p.t then GameTooltip:AddLine(L["Last seen: "] .. date("%Y-%m-%d %H:%M", p.t), 0.6, 0.6, 0.6) end
	GameTooltip:AddLine(" ")
	GameTooltip:AddLine(L["Click: waypoint here.  Right-click: track, farm route..."], 0.4, 0.8, 1)
	GameTooltip:Show()
end

local function onClick(self, button)
	if button == "RightButton" then ns:MobMenu(self.npcID, self.srcMap)
	else
		local info = ns:MobInfo(self.npcID)
		ns:WaypointAt(self.srcMap, self.zx, self.zy, info and info.name or ("NPC " .. self.npcID))
	end
end

-- gathering node pins
local nodePins, nodeUsed = {}, 0
local MAX_NODE_PINS = 800    -- herb, ore and chest pins drawn at once (more slows the game)
local function getNodePin(i)
	local pin = nodePins[i]
	if pin then return pin end
	pin = CreateFrame("Button", nil, canvas)
	pin.tex = pin:CreateTexture(nil, "OVERLAY")
	pin.tex:SetAllPoints()
	pin.border = pin:CreateTexture(nil, "ARTWORK")
	pin.border:SetPoint("TOPLEFT", -1, 1); pin.border:SetPoint("BOTTOMRIGHT", 1, -1)
	pin.border:SetColorTexture(0, 0, 0, 0.8)
	pin:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	pin:SetScript("OnClick", function(self, button)
		if button == "RightButton" then ns:NodeMenu(self.node, self.srcMap)
		else ns:WaypointAt(self.srcMap, self.zx, self.zy, self.node) end
	end)
	pin:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine("|T" .. ns:NodeIcon(self.node) .. ":0|t " .. self.node)
		GameTooltip:AddLine(ns:NodeSkillText(self.node), 0.8, 0.8, 0.8)
		GameTooltip:AddLine(string.format("%s %.1f, %.1f", ns.GetMapName(self.srcMap), self.zx * 100, self.zy * 100), 0.8, 0.8, 0.8)
		GameTooltip:AddLine(L["Click: waypoint here.  Right-click: hide this type, farm route"], 0.4, 0.8, 1)
		GameTooltip:Show()
	end)
	pin:SetScript("OnLeave", function() GameTooltip:Hide() end)
	nodePins[i] = pin
	return pin
end

-- the current stop of a farming route: a gold star in a ring
local stopPin
local function getStopPin()
	if stopPin then return stopPin end
	stopPin = CreateFrame("Frame", nil, canvas)
	stopPin.ring = stopPin:CreateTexture(nil, "ARTWORK")
	stopPin.ring:SetPoint("CENTER")
	stopPin.ring:SetTexture("Interface\\Cooldown\\star4")
	stopPin.ring:SetVertexColor(0.95, 0.78, 0.42, 1)
	stopPin.ring:SetBlendMode("ADD")
	stopPin.tex = stopPin:CreateTexture(nil, "OVERLAY")
	stopPin.tex:SetPoint("CENTER")
	stopPin.tex:SetTexture(ns.ICON_PATH .. 1)
	return stopPin
end

-- the route editor: every stop as a numbered glass dot you can drag
local editPins, editUsed = {}, 0
local function cursorOnCanvas()
	local x, y = GetCursorPosition()
	local es = canvas:GetEffectiveScale()
	local l, t, cw, ch = canvas:GetLeft(), canvas:GetTop(), canvas:GetWidth(), canvas:GetHeight()
	if not (l and t and cw and cw > 0 and ch > 0) then return nil end
	return (x / es - l) / cw, (t - y / es) / ch
end
ns.MapCursor = cursorOnCanvas
local function getEditPin(i)
	local pin = editPins[i]
	if pin then return pin end
	pin = CreateFrame("Button", nil, canvas)
	pin.tex = pin:CreateTexture(nil, "ARTWORK")
	pin.tex:SetAllPoints()
	pin.tex:SetTexture("Interface\\Common\\Indicator-Gray")
	pin.num = pin:CreateFontString(nil, "OVERLAY")
	pin.num:SetFont(ns.Theme.FONT_NUM or ns.Theme.FONT, 10, "OUTLINE")
	pin.num:SetPoint("CENTER")
	pin:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	pin:RegisterForDrag("LeftButton")
	pin:SetScript("OnDragStart", function(self)
		self.dragging = true
		self:SetScript("OnUpdate", function(p)
			local x, y = cursorOnCanvas()
			if x then
				p:ClearAllPoints()
				p:SetPoint("CENTER", canvas, "TOPLEFT", x * canvas:GetWidth(), -y * canvas:GetHeight())
			end
		end)
	end)
	pin:SetScript("OnDragStop", function(self)
		self:SetScript("OnUpdate", nil)
		self.dragging = nil
		local x, y = cursorOnCanvas()
		if x then ns:RouteMoveStop(self.stop, x, y) end
	end)
	pin:SetScript("OnClick", function(self, button)
		if IsShiftKeyDown() or button == "RightButton" then ns:RouteRemoveStop(self.stop)
		else ns:RouteSetCurrent(self.stop) end
	end)
	pin:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(string.format(L["Stop %d"], self.stop))
		GameTooltip:AddLine(L["Drag to move. Click: go here next. Shift-click or right-click: remove."], 0.4, 0.8, 1, true)
		GameTooltip:Show()
	end)
	pin:SetScript("OnLeave", function() GameTooltip:Hide() end)
	editPins[i] = pin
	return pin
end

-- alt-click the map while editing: a new stop there
local function hookEditClicks()
	local sc = WorldMapFrame and rawget(WorldMapFrame, "ScrollContainer")
	local target = sc or canvas
	if not target or not target.HookScript or ns.editClickHooked then return end
	ns.editClickHooked = true
	target:HookScript("OnMouseUp", function(_, button)
		if button ~= "LeftButton" or not ns.routeEditing or not (IsAltKeyDown and IsAltKeyDown()) then return end
		local R = ns.route
		if not R or WorldMapFrame:GetMapID() ~= R.mapID then return end
		local x, y = cursorOnCanvas()
		if x and x >= 0 and x <= 1 and y >= 0 and y <= 1 then ns:RouteAddStop(x, y) end
	end)
end

-- live rare pins: the rare marker's icon in a pulsing arcane ring, with a name label
local livePins, liveUsed = {}, 0
local function getLivePin(i)
	local pin = livePins[i]
	if pin then return pin end
	pin = CreateFrame("Button", nil, canvas)
	pin.ring = pin:CreateTexture(nil, "ARTWORK")
	pin.ring:SetPoint("CENTER")
	pin.ring:SetTexture("Interface\\Cooldown\\star4")
	pin.ring:SetVertexColor(0.55, 0.78, 1, 1)
	pin.ring:SetBlendMode("ADD")
	pin.tex = pin:CreateTexture(nil, "OVERLAY")
	pin.tex:SetPoint("CENTER")
	pin.label = pin:CreateFontString(nil, "OVERLAY")
	pin.label:SetFont(ns.Theme.FONT, 11, "OUTLINE")
	pin.label:SetTextColor(0.95, 0.78, 0.42)
	pin.label:SetPoint("TOP", pin, "BOTTOM", 0, -1)
	if pin.CreateAnimationGroup then
		local ag = pin.ring:CreateAnimationGroup()
		ag:SetLooping("BOUNCE")
		local a = ag:CreateAnimation("Alpha")
		a:SetFromAlpha(1); a:SetToAlpha(0.25); a:SetDuration(0.8)
		local sc = ag:CreateAnimation("Scale")
		if sc.SetScaleFrom then sc:SetScaleFrom(0.8, 0.8); sc:SetScaleTo(1.15, 1.15) else sc:SetScale(1.4, 1.4) end
		sc:SetDuration(0.8)
		ag:Play()
		pin.anim = ag
	end
	pin:SetScript("OnEnter", function(self)
		local e = self.entry
		if not e then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(ns.Hex("accent") .. e.name .. L["|r  (here now)"])
		GameTooltip:AddLine(string.format("%s %.1f, %.1f", ns.GetMapName(e.m), e.x * 100, e.y * 100), 0.8, 0.8, 0.8)
		local suffix = e.guid and ns.AlertSuffix and ns:AlertSuffix(e.guid) or ""
		if suffix ~= "" then
			local clean = (suffix:gsub("^ %(", ""))
			clean = (clean:gsub("%)$", ""))
			GameTooltip:AddLine(clean, 0.8, 0.8, 0.8)
		end
		GameTooltip:AddLine(L["Live position from its rare marker"], 0.6, 0.8, 1)
		GameTooltip:AddLine(L["Click: waypoint here.  Right-click: track, farm route..."], 0.4, 0.8, 1)
		GameTooltip:Show()
	end)
	pin:SetScript("OnLeave", function() GameTooltip:Hide() end)
	pin:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	pin:SetScript("OnClick", function(self, button)
		local e = self.entry
		if not e then return end
		if button == "RightButton" then ns:MobMenu(e.id, e.m, { seenAt = { e.m, e.x, e.y } })
		else ns:WaypointAt(e.m, e.x, e.y, e.name) end
	end)
	livePins[i] = pin
	return pin
end

local function getPin(i)
	local pin = pins[i]
	if not pin then
		pin = CreateFrame("Button", nil, canvas)
		pin.tex = pin:CreateTexture(nil, "OVERLAY")
		pin.tex:SetAllPoints()
		pin:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		pin:SetScript("OnEnter", onEnter)
		pin:SetScript("OnLeave", function() GameTooltip:Hide() end)
		pin:SetScript("OnClick", onClick)
		pins[i] = pin
	end
	return pin
end

-- returns a function mapping (x,y) on srcMap to (x,y) on dstMap, or nil
local rectCache = {}
local function projector(srcMap, dstMap)
	if srcMap == dstMap then return function(x, y) return x, y end end
	local key = srcMap .. ":" .. dstMap
	local r = rectCache[key]
	if r == nil then
		r = false
		if C_Map.GetMapRectOnMap then
			local ok, minX, maxX, minY, maxY = pcall(C_Map.GetMapRectOnMap, srcMap, dstMap)
			if ok and minX and maxX and maxX > minX and maxY > minY then
				r = { minX, maxX, minY, maxY }
			end
		end
		rectCache[key] = r
	end
	if not r then return nil end
	return function(x, y)
		return r[1] + x * (r[2] - r[1]), r[3] + y * (r[4] - r[3])
	end
end

local function isDescendant(srcMap, dstMap)
	if not C_Map or type(C_Map.GetMapInfo)~="function" then return false end
 local ok,info=pcall(C_Map.GetMapInfo,srcMap)
	local guard = 0
	while ok and type(info)=="table" and ns.ValidID(ns.clean(info.parentMapID)) and guard<10 do
		if info.parentMapID == dstMap then return true end
		ok,info=pcall(C_Map.GetMapInfo,info.parentMapID)
		guard = guard + 1
	end
	return false
end

function ns:RefreshWorldMap()
	dirty = false
	if not canvas then return end
	for i = 1, used do pins[i]:Hide() end
	used = 0
	for i = 1, liveUsed do livePins[i]:Hide() end
	liveUsed = 0
	for i = 1, nodeUsed do nodePins[i]:Hide() end
	nodeUsed = 0
	if stopPin then stopPin:Hide() end
	for i = 1, editUsed do if not editPins[i].dragging then editPins[i]:Hide() end end
	editUsed = 0
	if routeLines then routeLines:Begin() end
	local s = self.db.settings
	if not s.worldmap or not WorldMapFrame:IsShown() then return end
	local mapID = WorldMapFrame:GetMapID()
	if not mapID then return end

	local w, h = canvas:GetSize()
	local scale = canvas:GetScale() or 1
	local size = s.pinSize / scale

	-- which mobs to draw: tracked ones, plus every recorded mob if "show all" is on
	local show = {}
	for npcID in pairs(self.db.tracked) do show[npcID] = true end
	if s.showAll then for npcID in pairs(self.db.mobs) do show[npcID] = true end end
	if self.previewID then show[self.previewID] = true end
	if self.previewSet then for id in pairs(self.previewSet) do show[id] = true end end

	local OMx = self.OpenMap
	local stitched = OMx and OMx.Stitched()
	local level = stitched and OMx.PinLevel(canvas) or (canvas:GetFrameLevel() + 2000)

	-- patrol routes, on a layer just under the pins
	if not routeLayer then
		routeLayer = CreateFrame("Frame", nil, canvas)
		routeLayer:SetAllPoints(canvas)
		routeLines = ns.Lines.New(routeLayer, "ARTWORK")
	end
	routeLayer:SetFrameLevel(math.max(1, level - 1))
	routeLines:Begin()
	if s.routes then
		local function project(srcMap, x, y)
			local cx, cy
			if stitched then
				cx, cy = OMx.CanvasPos(srcMap, x, y)
			elseif srcMap == mapID or isDescendant(srcMap, mapID) then
				local proj = projector(srcMap, mapID)
				if proj then cx, cy = proj(x, y) end
			end
			if cx and cx > -1.5 and cx < 2.5 and cy > -1.5 and cy < 2.5 then return cx * w, cy * h end
		end
		for npcID in pairs(show) do
			local strong = self.db.tracked[npcID] or npcID == self.previewID or (self.previewSet and self.previewSet[npcID])
			ns.Lines.DrawRoutes(routeLines, canvas, npcID, project, 2.5 / scale, strong and 0.85 or 0.4)
		end
	end

	local PA = ns.PinArt
	local glass = PA and PA.On()
	for npcID in pairs(show) do
		local icon = self.db.tracked[npcID]
		local strong = icon or npcID == self.previewID
		local info = glass and self:MobInfo(npcID)
		local class = info and info.class
		for srcMap in pairs(self:MapsFor(npcID)) do
			-- how to turn this zone's coordinates into canvas coordinates
			local proj, lo, hi
			if stitched then
				-- OpenMap: every zone is on one seamless map, so place by its API
				proj = function(x, y) return OMx.CanvasPos(srcMap, x, y) end
				lo, hi = -1.5, 2.5
			elseif srcMap == mapID or isDescendant(srcMap, mapID) then
				proj = projector(srcMap, mapID)
				lo, hi = 0, 1
			end
			if proj then
				local pinSize = (stitched or srcMap == mapID) and size or size * 0.7
				for _, p in ipairs(self:FarmMobPoints(npcID, srcMap)) do
					local x, y = proj(p.x, p.y)
					if x and x >= lo and x <= hi and y >= lo and y <= hi then
						used = used + 1
						local pin = getPin(used)
						pin.npcID, pin.point, pin.zx, pin.zy, pin.srcMap = npcID, p, p.x, p.y, srcMap
						-- database points are drawn a bit smaller than ones you've confirmed
						local sz = p.db and pinSize * 0.85 or pinSize
						if glass then sz = sz * PA.SCALE end
						pin:SetSize(sz, sz)
						pin:ClearAllPoints()
						pin:SetPoint("CENTER", canvas, "TOPLEFT", x * w, -y * h)
						pin:SetFrameLevel(level)
						if glass then
							PA.Mob(pin, sz, icon, class)
						else
							if PA then PA.Plain(pin) end
							pin.tex:SetTexture(ns.ICON_PATH .. (icon or 8))
						end
						local a = strong and (p.db and 0.85 or 1) or 0.55
						-- a database spot you keep finding empty: faded
						if p.db and not p.from and ns.SpotLooksMoved and ns:SpotLooksMoved(npcID, srcMap, p.x, p.y) then a = math.min(a, 0.3) end
						-- probably still dead (killed recently, respawn not due): dim it
						if strong and ns.PointStatus then
							local _, down = ns:PointStatus(npcID, srcMap, p.x, p.y)
							if down then a = 0.3 end
						end
						pin:SetAlpha(a)
						pin:Show()
					end
				end
			end
		end
	end

	-- one projection function per source map, for nodes and the farming route
	local function projFor(srcMap, cheapCheck)
		if stitched then
			if cheapCheck then
				local cx, cy = OMx.CanvasPos(srcMap, 0.5, 0.5)
				if not cx or cx < -2.5 or cx > 3.5 or cy < -2.5 or cy > 3.5 then return nil end
			end
			return function(x, y) return OMx.CanvasPos(srcMap, x, y) end, -1.5, 2.5
		elseif srcMap == mapID or isDescendant(srcMap, mapID) then
			return projector(srcMap, mapID), 0, 1
		end
	end

	-- gathering nodes
	if s.nodeWorldmap and ns.AnyNodesShown and ns:AnyNodesShown() then
		for _, name in ipairs(ns:NodesShownNow()) do
			local icon = ns:NodeIcon(name)
			local kind = ns.nodes[name] and ns.nodes[name][1]
			for srcMap in pairs(ns:NodeMaps(name)) do
				local proj, lo, hi = projFor(srcMap, true)
				if proj then
					local nsz = (stitched or srcMap == mapID) and size * 0.8 or size * 0.55
					for _, p in ipairs(ns:NodePoints(name, srcMap)) do
						if nodeUsed >= MAX_NODE_PINS then break end
						local x, y = proj(p.x, p.y)
						if x and x >= lo and x <= hi and y >= lo and y <= hi and not ns:IsPicked(name, srcMap, p.x, p.y) then
							nodeUsed = nodeUsed + 1
							local pin = getNodePin(nodeUsed)
							pin.node, pin.srcMap, pin.zx, pin.zy = name, srcMap, p.x, p.y
							if glass then
								local gs = nsz * PA.SCALE
								pin:SetSize(gs, gs)
								PA.Node(pin, icon, kind)
							else
								if PA then PA.Plain(pin) end
								pin.tex:SetTexture(icon)
								pin:SetSize(nsz, nsz)
							end
							pin:ClearAllPoints()
							pin:SetPoint("CENTER", canvas, "TOPLEFT", x * w, -y * h)
							pin:SetFrameLevel(math.max(1, level - 2))
							pin:Show()
						end
					end
				end
			end
		end
	end

	-- farming route: a loop through its stops, with the current stop marked
	local R = ns.route
	if R and routeLines then
		local proj = projFor(R.mapID)
		if proj then
			local n = #R.stops
			local th = 3 / scale
			for i = 1, n do
				local a, b = R.stops[i], R.stops[i % n + 1]
				local x1, y1 = proj(a.x, a.y)
				local x2, y2 = proj(b.x, b.y)
				if x1 and x2 and n > 1 then
					routeLines:Add(1, canvas, x1 * w, -y1 * h, x2 * w, -y2 * h, 0, 0, 0, 0.6, th + 2)
					routeLines:Add(2, canvas, x1 * w, -y1 * h, x2 * w, -y2 * h, 0.35, 0.85, 1, 0.9, th)
				end
			end
			-- editing (only on the route's own zone map, where the map's position is the zone's)
			if self.routeEditing and mapID == R.mapID and not stitched then
				hookEditClicks()
				for i, st in ipairs(R.stops) do
					local pin = getEditPin(i)
					editUsed = i
					pin.stop = i
					if not pin.dragging then
						local es = size * 1.1
						pin:SetSize(es, es)
						pin.num:SetText(i)
						pin.tex:SetVertexColor(i == R.idx and 0.95 or 0.35, i == R.idx and 0.78 or 0.85, i == R.idx and 0.42 or 1, 1)
						pin:ClearAllPoints()
						pin:SetPoint("CENTER", canvas, "TOPLEFT", st.x * w, -st.y * h)
						pin:SetFrameLevel(level + 6)
						pin:Show()
					end
				end
			end
			local cur = R.stops[R.idx]
			local cx, cy
			if cur then cx, cy = proj(cur.x, cur.y) end
			if cx then
				local sp = getStopPin()
				local sz = size * 1.4
				sp:SetSize(sz, sz)
				sp.ring:SetSize(sz * 2, sz * 2)
				sp.tex:SetSize(sz, sz)
				sp:ClearAllPoints()
				sp:SetPoint("CENTER", canvas, "TOPLEFT", cx * w, -cy * h)
				sp:SetFrameLevel(level + 4)
				sp:Show()
			end
		end
	end

	-- live rares (their marker is up right now)
	if s.livePins and ns.liveRares then
		for _, e in pairs(ns.liveRares) do
			local x, y
			if stitched then
				x, y = OMx.CanvasPos(e.m, e.x, e.y)
			elseif e.m == mapID or isDescendant(e.m, mapID) then
				local proj = projector(e.m, mapID)
				if proj then x, y = proj(e.x, e.y) end
			end
			if x and x >= -1.5 and x <= 2.5 and y >= -1.5 and y <= 2.5 then
				liveUsed = liveUsed + 1
				local pin = getLivePin(liveUsed)
				local sz = size * 1.5
				pin.entry = e
				pin:SetSize(sz, sz)
				pin.ring:SetSize(sz * 2, sz * 2)
				pin.tex:SetSize(sz, sz)
				local okAtlas = e.atlas and pin.tex.SetAtlas and pcall(pin.tex.SetAtlas, pin.tex, e.atlas)
				if not okAtlas then pin.tex:SetTexture(ns.ICON_PATH .. (self.db.tracked[e.id] or 8)) end
				pin.label:SetFont(ns.Theme.FONT, math.max(8, 11 / scale), "OUTLINE")
				pin.label:SetText(e.name)
				pin:ClearAllPoints()
				pin:SetPoint("CENTER", canvas, "TOPLEFT", x * w, -y * h)
				pin:SetFrameLevel(level + 5)
				pin:Show()
			end
		end
	end
end

ns:OnChange(function() dirty = true end)
function ns:MarkMapDirty() dirty = true end
if ns.OpenMap then ns.OpenMap.OnViewChanged(function() dirty = true end) end

-- Poll the map: works without depending on data-provider internals.
local driver = CreateFrame("Frame")
local elapsedT = 0
driver:SetScript("OnUpdate", function(_, elapsed)
	elapsedT = elapsedT + elapsed
	if elapsedT < 0.15 then return end
	elapsedT = 0
	if not ns.db or not WorldMapFrame then return end
	if not canvas then
		canvas = (WorldMapFrame.GetCanvas and WorldMapFrame:GetCanvas())
			or (WorldMapFrame.ScrollContainer and WorldMapFrame.ScrollContainer.Child)
		if not canvas then return end
	end
	if not WorldMapFrame:IsShown() then
		lastMap = nil
		return
	end
	local mapID = WorldMapFrame:GetMapID()
	local scale = canvas:GetScale()
	local cw = canvas:GetWidth()
	if dirty or mapID ~= lastMap or scale ~= lastScale or cw ~= lastW then
		lastMap, lastScale, lastW = mapID, scale, cw
		local ok,err=ns:ProfileCall("world map",ns.RefreshWorldMap,ns)
  if not ok then ns:LogError("world map",err) end
 end
end)

-- Show one mob on the world map without tracking it, and open the map on
-- the zone where it has the most spawn points.
function ns:Preview(npcID, onMap)
	local info = npcID and self:MobInfo(npcID)
	if not info then return self:Print(L["Not found."]) end
	self.previewID = npcID
	self.previewSet = nil
	dirty = true
	local bestMap, bestCount
	local cur = self.PlayerMapPos()
	for m in pairs(self:MapsFor(npcID)) do
		local c = #self:PointsFor(npcID, m)
		if m == cur then c = c + 100000 end -- prefer the zone you're in
		if not bestCount or c > bestCount then bestMap, bestCount = m, c end
	end
	if onMap and self:MapsFor(npcID)[onMap] then bestMap = onMap end
	if not bestMap then
		return self:Print(info.name .. L[": no spawn points known."])
	end
	if InCombatLockdown() then
		self:Print(L["Previewing "] .. info.name .. L[" - open your map to see it."])
		return
	end
	if not WorldMapFrame:IsShown() then
		if ToggleWorldMap then ToggleWorldMap() else ShowUIPanel(WorldMapFrame) end
	end
	WorldMapFrame:SetMapID(bestMap)
	-- with OpenMap, glide the seamless map onto this mob's spawns
	if self.OpenMap and self.OpenMap.Present() then
		local pts = self:PointsFor(npcID, bestMap)
		C_Timer.After(0.05, function() self.OpenMap.FlyTo(bestMap, pts) end)
	end
	if self.db.tracked[npcID] then
		self:Print(L["Showing "] .. info.name .. L[" in "] .. self.GetMapName(bestMap) .. ".")
	else
		self:Print(L["Previewing "] .. info.name .. L[" in "] .. self.GetMapName(bestMap) .. L[" (not tracked). /fgs clearpreview to hide."])
	end
end

-- show several mobs at once (e.g. everything that drops an item)
function ns:PreviewMany(ids, label)
	self.previewSet = {}
	self.previewID = nil
	local zoneCount = {}
	for _, id in ipairs(ids) do
		self.previewSet[id] = true
		for m in pairs(self:MapsFor(id)) do zoneCount[m] = (zoneCount[m] or 0) + 1 end
	end
	dirty = true
	local cur = self.PlayerMapPos()
	local best, bestN
	for m, n in pairs(zoneCount) do
		if m == cur then n = n + 100000 end
		if not bestN or n > bestN then best, bestN = m, n end
	end
	if not best then return self:Print(L["No spawn points known."]) end
	if InCombatLockdown() then return self:Print(L["Showing "] .. (label or L["mobs"]) .. L[" - open your map to see them."]) end
	if not WorldMapFrame:IsShown() then
		if ToggleWorldMap then ToggleWorldMap() else ShowUIPanel(WorldMapFrame) end
	end
	WorldMapFrame:SetMapID(best)
	self:Print(L["Showing "] .. #ids .. L[" mobs"] .. (label and (L[" that drop "] .. label) or "") .. L[". /fgs clearpreview to hide."])
end

function ns:ClearPreview()
	self.previewSet = nil
	self.previewID = nil
	dirty = true
end
