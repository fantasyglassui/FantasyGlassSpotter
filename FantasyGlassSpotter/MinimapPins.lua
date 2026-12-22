-- Fantasy Glass Spotter: minimap pins for tracked mobs on your current map

local ADDON, ns = ...
local L = ns.L

-- Minimap view diameter in yards for zoom levels 0..5
local OUTDOOR = { [0] = 466 + 2 / 3, 400, 333 + 1 / 3, 266 + 2 / 3, 200, 133 + 1 / 3 }
local INDOOR  = { [0] = 300, 240, 180, 120, 80, 50 }

local pins = {}
local used = 0
local rings, ringUsed = {}, 0
local nodeIcons, nodeUsed = {}, 0

local function getNodeIcon(i)
	local n = nodeIcons[i]
	if n then return n end
	n = CreateFrame("Frame", nil, Minimap)
	n:SetSize(11, 11)
	n:SetFrameLevel(Minimap:GetFrameLevel() + 3)
	n.tex = n:CreateTexture(nil, "OVERLAY")
	n.tex:SetAllPoints()
	n:EnableMouse(true)
	n:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(self.node)
		GameTooltip:AddLine(ns:NodeSkillText(self.node) .. "  -  " .. self.dist .. L[" yards"], 0.8, 0.8, 0.8)
		GameTooltip:Show()
	end)
	n:SetScript("OnLeave", function() GameTooltip:Hide() end)
	nodeIcons[i] = n
	return n
end

local function getRing(i)
	local r = rings[i]
	if r then return r end
	r = CreateFrame("Frame", nil, Minimap)
	r:SetSize(30, 30)
	r:SetFrameLevel(Minimap:GetFrameLevel() + 4)
	r.tex = r:CreateTexture(nil, "OVERLAY")
	r.tex:SetAllPoints()
	r.tex:SetTexture("Interface\\Cooldown\\star4")
	r.tex:SetVertexColor(0.55, 0.78, 1, 1)
	r.tex:SetBlendMode("ADD")
	if r.CreateAnimationGroup then
		local ag = r.tex:CreateAnimationGroup()
		ag:SetLooping("BOUNCE")
		local a = ag:CreateAnimation("Alpha")
		a:SetFromAlpha(1); a:SetToAlpha(0.3); a:SetDuration(0.7)
		ag:Play()
	end
	r:EnableMouse(true)
	r:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(ns.Hex("accent") .. self.name .. "|r")
		GameTooltip:AddLine(self.dist .. L[" yards away (live)"], 0.8, 0.8, 0.8)
		GameTooltip:Show()
	end)
	r:SetScript("OnLeave", function() GameTooltip:Hide() end)
	rings[i] = r
	return r
end

local function getPin(i)
	local pin = pins[i]
	if not pin then
		pin = CreateFrame("Frame", nil, Minimap)
		pin:SetSize(12, 12)
		pin:SetFrameLevel(Minimap:GetFrameLevel() + 5)
		pin.tex = pin:CreateTexture(nil, "OVERLAY")
		pin.tex:SetAllPoints()
		pin:EnableMouse(true)
		pin:SetScript("OnEnter", function(self)
			local info = ns:MobInfo(self.npcID)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:AddLine(info and info.name or (L["NPC "] .. self.npcID))
			if self.n then
				GameTooltip:AddLine(string.format(L["Spawn point, %d yards away (you've seen it %d times)"], self.dist, self.n), 0.8, 0.8, 0.8)
			else
				GameTooltip:AddLine(string.format(L["Database spawn point, %d yards away"], self.dist), 0.8, 0.8, 0.8)
			end
			GameTooltip:Show()
		end)
		pin:SetScript("OnLeave", function() GameTooltip:Hide() end)
		pins[i] = pin
	end
	return pin
end

-- arrow on the minimap's rim pointing at the nearest tracked spawn that's off the minimap
local arrow
-- the route's current stop, drawn on the minimap when it's in range (the game's own waypoint can
-- vanish; this one stays)
local stopPin
local function getStopPin()
	if stopPin then return stopPin end
	stopPin = CreateFrame("Frame", "FantasyGlassSpotterRouteStop", Minimap)
	stopPin:SetSize(18, 18)
	stopPin:SetFrameLevel(Minimap:GetFrameLevel() + 7)
	stopPin.tex = stopPin:CreateTexture(nil, "ARTWORK")
	stopPin.tex:SetAllPoints()
	stopPin:EnableMouse(true)
	stopPin:SetScript("OnEnter", function(self)
		local R = ns.route
		if not R then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(L["Next stop on your farming route"])
		GameTooltip:AddLine(string.format(L["Stop %d of %d: %d yards"], R.idx, #R.stops, self.dist or 0), 1, 1, 1)
		GameTooltip:Show()
	end)
	stopPin:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return stopPin
end

local function getArrow()
	if arrow then return arrow end
	arrow = CreateFrame("Frame", nil, Minimap)
	arrow:SetSize(26, 26)
	arrow:SetFrameLevel(Minimap:GetFrameLevel() + 6)
	arrow.tex = arrow:CreateTexture(nil, "OVERLAY")
	arrow.tex:SetAllPoints()
	arrow.tex:SetTexture("Interface\\Minimap\\MinimapArrow")
	arrow.tex:SetVertexColor(0.95, 0.78, 0.42)
	arrow.icon = arrow:CreateTexture(nil, "OVERLAY", nil, 1)
	arrow.icon:SetSize(12, 12)
	arrow.label = arrow:CreateFontString(nil, "OVERLAY")
	arrow.label:SetFont(ns.Theme.FONT, 10, "OUTLINE")
	arrow.label:SetTextColor(1, 0.9, 0.6)
	arrow:EnableMouse(true)
	arrow:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		if self.npcID == "route" and ns.route then
			GameTooltip:AddLine(L["Next stop on your farming route"])
			GameTooltip:AddLine(string.format(L["Stop %d of %d: %d yards"], ns.route.idx, #ns.route.stops, self.dist), 1, 1, 1)
		else
			local info = ns:MobInfo(self.npcID)
			GameTooltip:AddLine(L["Nearest tracked spawn"])
			GameTooltip:AddLine((info and info.name or "?") .. ": " .. self.dist .. L[" yards"], 1, 1, 1)
		end
		GameTooltip:Show()
	end)
	arrow:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return arrow
end

function ns:RefreshMinimap()
	for i = 1, used do pins[i]:Hide() end
	used = 0
	for i = 1, ringUsed do rings[i]:Hide() end
	ringUsed = 0
	for i = 1, nodeUsed do nodeIcons[i]:Hide() end
	nodeUsed = 0
	if arrow then arrow:Hide() end
	if stopPin then stopPin:Hide() end
	if not self.db.settings.minimap then return end
	local hasLive = self.db.settings.livePins and self.liveRares and next(self.liveRares)
	local hasNodes = self.db.settings.nodeMinimap and self.AnyNodesShown and self:AnyNodesShown()
	if not next(self.db.tracked) and not self.previewID and not self.previewSet and not hasLive and not hasNodes and not self.route then return end

	local mapID, px, py = self.PlayerMapPos()
	if not mapID then return end
	local mw, mh = self.MapYards(mapID)
	if not mw then return end

	local zoom = Minimap:GetZoom() or 0
	local indoors = IsIndoors and IsIndoors()
	local diameter = (indoors and INDOOR or OUTDOOR)[zoom] or 466
	local radiusYards = diameter / 2
	local radiusPx = Minimap:GetWidth() / 2

	local rotate = GetCVar and GetCVar("rotateMinimap") == "1"
	local facing = rotate and ns.clean(GetPlayerFacing and GetPlayerFacing()) or nil
	local sinF, cosF = 0, 1
	if facing then sinF, cosF = math.sin(facing), math.cos(facing) end

	local show = {}
	for npcID, icon in pairs(self.db.tracked) do show[npcID] = icon end
	if self.previewID and not show[self.previewID] then show[self.previewID] = 8 end
	if self.previewSet then for id in pairs(self.previewSet) do show[id] = show[id] or 8 end end
	local nearest, nearestDist, nearestUX, nearestUY, nearestIcon
	local anyInside = false

	for npcID, icon in pairs(show) do
		local nearby,closest=self:NearbyFarmMobs(npcID,mapID,px,py,radiusYards/mw,radiusYards/mh,self.db.tracked[npcID],mw,mh)
  if closest and (math.abs(closest.x-px)*mw>radiusYards or math.abs(closest.y-py)*mh>radiusYards) then nearby[#nearby+1]=closest end
  for _, p in ipairs(nearby) do
			local east = (p.x - px) * mw
			local north = -(p.y - py) * mh
			local dist = math.sqrt(east * east + north * north)
			local ux, uy = east, north
			if facing then
				ux, uy = east * cosF + north * sinF, -east * sinF + north * cosF
			end
			if self.db.tracked[npcID] and (not nearestDist or dist < nearestDist) then
				nearest, nearestDist, nearestUX, nearestUY, nearestIcon = npcID, dist, ux, uy, icon
			end
			if dist <= radiusYards * 0.95 then
				if self.db.tracked[npcID] then anyInside = true end
				used = used + 1
				local pin = getPin(used)
				pin.npcID, pin.dist, pin.n = npcID, math.floor(dist + 0.5), p.n
				local PA = ns.PinArt
				if PA and PA.On() then
					pin:SetSize(16, 16)
					local info = self:MobInfo(npcID)
					PA.Mob(pin, 16, self.db.tracked[npcID], info and info.class)
				else
					if PA then PA.Plain(pin) end
					pin:SetSize(12, 12)
					pin.tex:SetTexture(ns.ICON_PATH .. icon)
				end
				local moved = p.db and not p.from and ns.SpotLooksMoved and ns:SpotLooksMoved(npcID, mapID, p.x, p.y)
				pin:SetAlpha(moved and 0.3 or (p.db and 0.8 or 1))
				pin:ClearAllPoints()
				pin:SetPoint("CENTER", Minimap, "CENTER", ux / radiusYards * radiusPx, uy / radiusYards * radiusPx)
				pin:Show()
			end
		end
	end

	-- gathering nodes near you (from the map's grid, not the whole zone)
	if hasNodes then
		local shown = {}
		for _, name in ipairs(self:NodesShownNow()) do shown[name] = true end
		for _, p in ipairs(self:NodesNear(mapID, px, py, radiusYards)) do
			local name = p.node
			if shown[name] and nodeUsed < 150 then
				local east = (p.x - px) * mw
				local north = -(p.y - py) * mh
				local dist = math.sqrt(east * east + north * north)
				if dist <= radiusYards * 0.95 and not self:IsPicked(name, mapID, p.x, p.y) then
					local ux, uy = east, north
					if facing then ux, uy = east * cosF + north * sinF, -east * sinF + north * cosF end
					nodeUsed = nodeUsed + 1
					local n = getNodeIcon(nodeUsed)
					n.node, n.dist = name, math.floor(dist + 0.5)
					local PA = ns.PinArt
					local icon = self:NodeIcon(name)
					if PA and PA.On() then
						n:SetSize(15, 15)
						PA.Node(n, icon, self.nodes[name] and self.nodes[name][1])
					else
						if PA then PA.Plain(n) end
						n:SetSize(11, 11)
						n.tex:SetTexture(icon)
					end
					n:ClearAllPoints()
					n:SetPoint("CENTER", Minimap, "CENTER", ux / radiusYards * radiusPx, uy / radiusYards * radiusPx)
					n:Show()
				end
			end
		end
	end

	-- farming route: the edge arrow points at the current stop instead
	local R = self.route
	if R and not R.paused and R.mapID == mapID and R.stops[R.idx] then
		local stop = R.stops[R.idx]
		local east = (stop.x - px) * mw
		local north = -(stop.y - py) * mh
		local ux, uy = east, north
		if facing then ux, uy = east * cosF + north * sinF, -east * sinF + north * cosF end
		nearest, nearestDist, nearestUX, nearestUY, nearestIcon = "route", math.sqrt(east * east + north * north), ux, uy, 1
		anyInside = false
		if nearestDist <= radiusYards * 0.95 then
			local sp = getStopPin()
			local PA = ns.PinArt
			if PA and PA.On() then
				PA.Mob(sp, 18, 1, nil)
			else
				sp.tex:SetTexture(ns.ICON_PATH .. 1)
			end
			sp.dist = math.floor(nearestDist + 0.5)
			sp:ClearAllPoints()
			sp:SetPoint("CENTER", Minimap, "CENTER", ux / radiusYards * radiusPx, uy / radiusYards * radiusPx)
			sp:Show()
		end
	end

	-- live rares: a pulsing ring around their marker
	if hasLive then
		for _, e in pairs(self.liveRares) do
			if e.m == mapID then
				local east = (e.x - px) * mw
				local north = -(e.y - py) * mh
				local dist = math.sqrt(east * east + north * north)
				if dist <= radiusYards * 0.95 then
					local ux, uy = east, north
					if facing then ux, uy = east * cosF + north * sinF, -east * sinF + north * cosF end
					ringUsed = ringUsed + 1
					local r = getRing(ringUsed)
					r.name, r.dist = e.name, math.floor(dist + 0.5)
					r:ClearAllPoints()
					r:SetPoint("CENTER", Minimap, "CENTER", ux / radiusYards * radiusPx, uy / radiusYards * radiusPx)
					r:Show()
				end
			end
		end
	end

	if self.db.settings.edgeArrow and nearest and not anyInside and nearestDist > radiusYards * 0.95 then
		local a = getArrow()
		local ang = math.atan2(nearestUY, nearestUX)
		local r = radiusPx - 8
		a:ClearAllPoints()
		a:SetPoint("CENTER", Minimap, "CENTER", math.cos(ang) * r, math.sin(ang) * r)
		if a.tex.SetRotation then a.tex:SetRotation(ang - math.pi / 2) end
		a.icon:SetTexture(ns.ICON_PATH .. nearestIcon)
		a.icon:ClearAllPoints()
		a.icon:SetPoint("CENTER", a, "CENTER", -math.cos(ang) * 14, -math.sin(ang) * 14)
		a.label:ClearAllPoints()
		a.label:SetPoint("CENTER", a, "CENTER", -math.cos(ang) * 30, -math.sin(ang) * 30)
		a.label:SetText(math.floor(nearestDist + 0.5) .. "y")
		a.npcID, a.dist = nearest, math.floor(nearestDist + 0.5)
		a:Show()
	end
end

-- redraw only when it would look different: you moved or turned, the zoom or the data changed,
-- or once every 2 seconds (live rares move, spawns come due)
local driver = CreateFrame("Frame")
local t, sinceFull = 0, 0
local lastMap, lastX, lastY, lastFacing, lastZoom
local changed = true
ns:OnChange(function() changed = true end)
function ns:MarkMinimapDirty() changed = true end
ns.perfFrames = ns.perfFrames or {}
ns.perfFrames["minimap pins"] = driver
driver:SetScript("OnUpdate", function(_, elapsed)
	t = t + elapsed
	if t < 0.1 then return end
	sinceFull = sinceFull + t
	t = 0
	if not (ns.db and Minimap and Minimap:IsVisible()) then return end
	local mapID, x, y = ns.PlayerMapPos()
	local facing = GetPlayerFacing and ns.clean(GetPlayerFacing()) or 0
	local zoom = Minimap:GetZoom() or 0
	local moved = mapID ~= lastMap or not x or not lastX or math.abs(x - lastX) > 0.0004 or math.abs(y - lastY) > 0.0004
	local turned = math.abs((facing or 0) - (lastFacing or 0)) > 0.02
	if not (changed or moved or zoom ~= lastZoom or sinceFull >= 2 or (turned and GetCVar and GetCVar("rotateMinimap") == "1")) then return end
	lastMap, lastX, lastY, lastFacing, lastZoom = mapID, x, y, facing, zoom
	changed, sinceFull = false, 0
	local ok, err = ns:ProfileCall("minimap",ns.RefreshMinimap,ns)
	if not ok then ns:LogError("minimap", err) end
end)
