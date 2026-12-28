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

local show,shown,near,resources={},{},{},{}
local arrowSeen,stopSeen,followSeen
local function positive(v)return type(v)=="number" and v>0 and v<math.huge end
local function sampleView()
 local rotate=GetCVar and GetCVar("rotateMinimap")=="1"
 local facing=rotate and GetPlayerFacing and ns.clean(GetPlayerFacing()) or 0
 if type(facing)~="number" or not (math.abs(facing)<math.huge) then facing=0 end
 return Minimap:GetZoom() or 0,Minimap:GetWidth(),IsIndoors and IsIndoors(),rotate,facing,Minimap:GetHeight()
end
local function drawMini(self,mapID,px,py,zoom,width,indoors,rotate,facing,height)
	if not self.db.settings.minimap then return end
	local hasLive = self.db.settings.livePins and self.liveRares and next(self.liveRares)
	local hasNodes = self.db.settings.nodeMinimap and self.AnyNodesShown and self:AnyNodesShown() and (self.nodes or self:EnsureData())
	if not next(self.db.tracked) and not self.previewID and not self.previewSet and not hasLive and not hasNodes and not self.route then return end

	if not zoom then
  mapID,px,py=self.PlayerMapPos()
  zoom,width,indoors,rotate,facing,height=sampleView()
 end
	if not mapID or not self.ValidCoordinate(px) or not self.ValidCoordinate(py) then return end
	local mw, mh = self.MapYards(mapID)
	if not positive(mw) or not positive(mh) or not positive(width) then return end

	local diameter = (indoors and INDOOR or OUTDOOR)[zoom] or 466
	local radiusYards = diameter / 2
 local radiusPx=width/2
	local sinF, cosF = 0, 1
	if rotate and facing~=0 then sinF, cosF = math.sin(facing), math.cos(facing) end

	local PA=self.PinArt
 local glass=PA.On()
 local R=self.route
 local routeTakesArrow=R and not R.paused and R.mapID==mapID and R.stops[R.idx]
 wipe(show)
	for npcID, icon in pairs(self.db.tracked) do show[npcID] = icon end
	if self.previewID and not show[self.previewID] then show[self.previewID] = 8 end
	if self.previewSet then for id in pairs(self.previewSet) do show[id] = show[id] or 8 end end
	local nearest, nearestDist, nearestUX, nearestUY, nearestIcon
	local anyInside = false

	for npcID, icon in pairs(show) do
  local mark=self.db.tracked[npcID]
  local wantNearest=mark and self.db.settings.edgeArrow and not routeTakesArrow and not anyInside
  local nearby,closest=self:NearbyFarmMobs(npcID,mapID,px,py,radiusYards/mw,radiusYards/mh,wantNearest,mw,mh,near)
  if closest and (math.abs(closest.x-px)*mw>radiusYards or math.abs(closest.y-py)*mh>radiusYards) then nearby[#nearby+1]=closest end
  local class,checked
  for _, p in ipairs(nearby) do
			local east = (p.x - px) * mw
			local north = -(p.y - py) * mh
			local dist = math.sqrt(east * east + north * north)
			local ux, uy = east, north
			if rotate and facing~=0 then
				ux, uy = east * cosF + north * sinF, -east * sinF + north * cosF
			end
			if wantNearest and (not nearestDist or dist < nearestDist) then
				nearest, nearestDist, nearestUX, nearestUY, nearestIcon = npcID, dist, ux, uy, icon
			end
			if dist <= radiusYards * 0.95 then
				if self.db.tracked[npcID] then anyInside = true end
				used = used + 1
				local pin = getPin(used)
				pin.npcID, pin.dist, pin.n = npcID, math.floor(dist + 0.5), p.n
    if glass and not checked then
     local info=self:MobInfo(npcID)
     class=info and info.class;checked=true
    end
    PA.Style(pin,glass,glass and 16 or 12,mark,class,icon)
				local moved = p.db and not p.from and ns.SpotLooksMoved and ns:SpotLooksMoved(npcID, mapID, p.x, p.y)
    PA.Opacity(pin,moved and .3 or (p.db and .8 or 1))
    PA.Place(pin,Minimap,"CENTER",ux/radiusYards*radiusPx,uy/radiusYards*radiusPx)
			end
		end
	end

	-- gathering nodes near you (from the map's grid, not the whole zone)
	if hasNodes then
		wipe(shown)
  for name in pairs(self.db.settings.nodes) do if self:NodeShownNow(name) then shown[name]=true end end
		for _, p in ipairs(self:NodesNear(mapID, px, py, radiusYards,resources)) do
			local name = p.node
			if nodeUsed>=150 then break end
   if shown[name] then
				local east = (p.x - px) * mw
				local north = -(p.y - py) * mh
				local dist = math.sqrt(east * east + north * north)
				if dist <= radiusYards * 0.95 and not self:IsPicked(name, mapID, p.x, p.y) then
					local ux, uy = east, north
					if rotate and facing~=0 then ux, uy = east * cosF + north * sinF, -east * sinF + north * cosF end
					nodeUsed = nodeUsed + 1
					local n = getNodeIcon(nodeUsed)
					n.node, n.dist = name, math.floor(dist + 0.5)
     local icon=shown[name]
     if icon==true then icon=self:NodeIcon(name); shown[name]=icon end
     PA.Style(n,glass,glass and 15 or 11,nil,self.nodes[name] and self.nodes[name][1],icon,true)
     PA.Place(n,Minimap,"CENTER",ux/radiusYards*radiusPx,uy/radiusYards*radiusPx)
				end
			end
		end
	end

	-- farming route: the edge arrow points at the current stop instead
	if routeTakesArrow then
		local stop = R.stops[R.idx]
		local east = (stop.x - px) * mw
		local north = -(stop.y - py) * mh
		local ux, uy = east, north
		if rotate and facing~=0 then ux, uy = east * cosF + north * sinF, -east * sinF + north * cosF end
		nearest, nearestDist, nearestUX, nearestUY, nearestIcon = "route", math.sqrt(east * east + north * north), ux, uy, 1
		anyInside = false
		if nearestDist <= radiusYards * 0.95 then
			local sp = getStopPin()
   self:StyleFarmPin(sp,glass,23,false)
			sp.dist = math.floor(nearestDist + 0.5)
   local k=radiusPx/radiusYards
   local tx,ty=ux*k,uy*k
   if tx~=sp.tx or ty~=sp.ty then
    sp.tx,sp.ty=tx,ty;sp:ClearAllPoints()
    sp:SetPoint("CENTER", Minimap, "CENTER",tx,ty)
   end
   stopSeen=true
   if not sp:IsShown() then sp:Show() end
   -- Only show the following stop when both pins fit the minimap.
   if glass and not self.routeEditing and #R.stops>1 then
    local after=R.stops[R.idx%#R.stops+1]
    local e,n=(after.x-px)*mw,(py-after.y)*mh
    local d2=e*e+n*n
    if d2<=(radiusYards*.86)^2 and d2*k*k>14^2 then
     local ax,ay=(e*cosF+n*sinF)*k,(-e*sinF+n*cosF)*k
     local half=(height or Minimap:GetHeight() or width)/2
     local follow=self:FarmFollowing(sp,Minimap,radiusPx+ax,half-ay,radiusPx+tx,half-ty,.94)
     if follow then
      followSeen=true
      local level=Minimap:GetFrameLevel()+5
      if level~=follow.level then follow:SetFrameLevel(level);follow.level=level end
     end
    end
   end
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
					if rotate and facing~=0 then ux, uy = east * cosF + north * sinF, -east * sinF + north * cosF end
					ringUsed = ringUsed + 1
					local r = getRing(ringUsed)
					r.name, r.dist = e.name, math.floor(dist + 0.5)
     PA.Place(r,Minimap,"CENTER",ux/radiusYards*radiusPx,uy/radiusYards*radiusPx)
				end
			end
		end
	end

	if self.db.settings.edgeArrow and nearest and not anyInside and nearestDist > radiusYards * 0.95 then
		local a = getArrow()
  local ang=math.atan2(nearestUY,nearestUX)
  local radius=radiusPx-8
  if a.angle~=ang or a.radius~=radius then
   local cx,cy=math.cos(ang),math.sin(ang)
   a:ClearAllPoints()
   a:SetPoint("CENTER",Minimap,"CENTER",cx*radius,cy*radius)
   if a.tex.SetRotation then a.tex:SetRotation(ang-math.pi/2) end
   a.icon:ClearAllPoints();a.icon:SetPoint("CENTER",a,"CENTER",-cx*14,-cy*14)
   a.label:ClearAllPoints();a.label:SetPoint("CENTER",a,"CENTER",-cx*30,-cy*30)
   a.angle,a.radius=ang,radius
  end
  local style=nearest=="route" and glass and "route" or nearestIcon
  if a.style~=style then
   if style=="route" then
    a.icon:SetTexture("Interface\\AddOns\\FantasyGlassSpotter\\Media\\Pins\\gem")
    a.icon:SetVertexColor(1,.8,.38)
   else
    a.icon:SetTexture(ns.ICON_PATH..nearestIcon)
    a.icon:SetVertexColor(1,1,1)
   end
   a.style=style
  end
  local dist=math.floor(nearestDist+.5)
  if dist~=a.dist then a.label:SetText(dist.."y") end
  a.npcID,a.dist=nearest,dist
  arrowSeen=true
  if not a:IsShown() then a:Show() end
	end
end

-- A failed draw may already have reused some pooled frames. Retire
-- the whole pass rather than leave a stale destination on screen.
local function clearMini()
 for _,pool in ipairs({pins,rings,nodeIcons}) do for _,p in ipairs(pool) do p:Hide() end end
 if arrow then arrow:Hide() end
 if stopPin then stopPin:Hide();if stopPin.follow then stopPin.follow:Hide() end end
 used,ringUsed,nodeUsed=0,0,0
 wipe(near);wipe(resources)
end
function ns:RefreshMinimap(...)
 local oldPins,oldRings,oldNodes=used,ringUsed,nodeUsed
 used,ringUsed,nodeUsed=0,0,0
 arrowSeen,stopSeen,followSeen=false,false,false
 drawMini(self,...)
 if arrow and not arrowSeen and arrow:IsShown() then arrow:Hide() end
 if stopPin then
  if not stopSeen and stopPin:IsShown() then stopPin:Hide() end
  if not followSeen and stopPin.follow and stopPin.follow:IsShown() then stopPin.follow:Hide() end
 end
 for i=used+1,oldPins do pins[i]:Hide() end
 for i=ringUsed+1,oldRings do rings[i]:Hide() end
 for i=nodeUsed+1,oldNodes do nodeIcons[i]:Hide() end
 wipe(near)
 wipe(resources)
end

-- redraw only when it would look different: you moved or turned, the zoom or the data changed,
-- or once every 2 seconds (live rares move, spawns come due)
local driver = CreateFrame("Frame")
local t, sinceFull = 0, 0
local lastMap,lastX,lastY,lastFacing,lastZoom,lastWidth,lastRotate,lastIndoor
local lastHeight
local changed = true
ns:OnChange(function() changed = true end)
function ns:MarkMinimapDirty() changed = true end
ns.perfFrames = ns.perfFrames or {}
ns.perfFrames["minimap pins"] = driver
local function poll()
	if not (ns.db and Minimap and Minimap:IsVisible()) then changed=true;return end
 local s=ns.db.settings
 if not s.minimap or not (next(ns.db.tracked) or ns.previewID or ns.previewSet or ns.route or
   (s.livePins and ns.liveRares and next(ns.liveRares)) or (s.nodeMinimap and ns:AnyNodesShown())) then
  if used+ringUsed+nodeUsed>0 or (arrow and arrow:IsShown()) or (stopPin and stopPin:IsShown()) then ns:RefreshMinimap() end
  changed=true
  return
 end
 local mapID,x,y=ns.PlayerMapPos()
 local zoom,width,indoor,rotate,facing,height=sampleView()
 if not ns.ValidCoordinate(x) or not ns.ValidCoordinate(y) then x,y=nil,nil end
	local moved = mapID~=lastMap or (x==nil)~=(lastX==nil) or (x and lastX and (math.abs(x-lastX)>.0004 or math.abs(y-lastY)>.0004))
	local turned = math.abs((facing or 0) - (lastFacing or 0)) > 0.02
	if not (changed or moved or zoom ~= lastZoom or sinceFull >= 2 or (turned and rotate) or width~=lastWidth or height~=lastHeight or rotate~=lastRotate or indoor~=lastIndoor) then return end
	lastMap, lastX, lastY, lastFacing, lastZoom = mapID, x, y, facing, zoom
	lastWidth,lastRotate,lastIndoor,lastHeight=width,rotate,indoor,height
 changed, sinceFull = false, 0
	local ok, err = ns:ProfileCall("minimap",ns.RefreshMinimap,ns,mapID,x,y,zoom,width,indoor,rotate,facing,height)
 if not ok then error(err,0) end
end
local interval=.1
driver:SetScript("OnUpdate",function(_,elapsed)
 t=t+elapsed
 if t<interval then return end
 sinceFull=sinceFull+t;t=0
 local ok,err=pcall(poll)
 interval=ok and .1 or 1
 if not ok then
  changed=true;clearMini();ns:LogError("minimap",err)
 end
end)
