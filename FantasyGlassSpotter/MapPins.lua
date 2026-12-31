-- Fantasy Glass Spotter: world map pins
-- Draws pins on the world map canvas. Points recorded on a zone map are
-- also projected onto parent maps (continent view) when possible.

local ADDON, ns = ...
local L = ns.L

local pins = {}
local used = 0
local canvas
local routeLayer, routeLines
local lastMap, lastScale, lastW, lastH
local dirty = true

-- World-map visibility is temporary. Never rewrite the user's tracking list.
local hidden={}
local filterButton,tray,paint
local refreshAt
local countdowns={}
local function active(mode,stitched)
 return mode=="On" or (mode~="Off" and stitched)
end
local function invalidate()
 dirty=true
 if paint then paint() end
end
local function mobLayer(id)
 if hidden.focus then return false end
 if id==ns.previewID or ns.previewSet and ns.previewSet[id] then return true end
 if ns.db.tracked[id] then return not hidden.tracked end
 return not hidden.others
end
local function reset()
 hidden={}
 ns.db.settings.mapGrouping="Auto"
 ns.db.settings.mapCooldown="Auto"
 invalidate()
end
local function filters()
 if filterButton then return end
 local T=ns.Theme
 filterButton=T.Button(WorldMapFrame,"Farm pins",110,29,"ghost")
 filterButton:SetPoint("BOTTOMLEFT",WorldMapFrame,"BOTTOMLEFT",14,28)
 filterButton:SetFrameStrata("HIGH")
 tray=CreateFrame("Frame","FantasyGlassSpotterMapFilters",WorldMapFrame)
 tray:SetSize(264,317);tray:SetFrameStrata("HIGH");tray:SetClampedToScreen(true)
 tray:SetPoint("BOTTOMLEFT",filterButton,"TOPLEFT",0,5)
 local function fitTray()
  local w,h=UIParent:GetWidth(),UIParent:GetHeight()
  if w>0 and h>0 then
   local parentScale=WorldMapFrame.GetEffectiveScale and WorldMapFrame:GetEffectiveScale()
   local uiScale=UIParent.GetEffectiveScale and UIParent:GetEffectiveScale()
   local ratio=parentScale and parentScale>0 and uiScale and uiScale/parentScale or 1
   local scale=math.min(ns.db.settings.windowScale or 1,w/288,h/395)*ratio
   filterButton:SetScale(scale);tray:SetScale(scale)
  end
 end
 ns.OptionalEvent(tray,"DISPLAY_SIZE_CHANGED");ns.OptionalEvent(tray,"UI_SCALE_CHANGED")
 tray:SetScript("OnEvent",fitTray)
 tray:SetScript("OnShow",fitTray)
 fitTray()
 T.Glass(tray,"window")
 local function label(x,y,width,size,role,content)
  local t=T.Text(tray,size,role);t:SetWidth(width);t:SetJustifyH("LEFT");t:SetPoint("TOPLEFT",x,-y);t:SetText(content)
  return t
 end
 local function button(x,y,w,caption,fn)
  local b=T.Button(tray,caption,w,29,"ghost");b:SetPoint("TOPLEFT",x,-y);b:SetScript("OnClick",fn);return b
 end
 label(13,12,202,14,"strong","Farming layers")
 button(220,5,33,"X",function()tray:Hide()end)
 local layers={{"herb","Herbs"},{"ore","Ore"},{"chest","Chests"},{"live","Live rares"},{"tracked","Tracked"},{"others","Other mobs"}}
 local buttons={}
 for i,v in ipairs(layers) do
  local k=v[1]
  buttons[i]=button(11+123*((i-1)%2),41+33*math.floor((i-1)/2),119,v[2],function()
   hidden.focus=nil;hidden[k]=not hidden[k] or nil;invalidate()
  end)
 end
 local focus=button(11,142,119,"Route only",function()hidden.focus=not hidden.focus or nil;invalidate()end)
 button(134,142,119,"Reset filters",reset)
 local modes={}
 for i,v in ipairs({{"mapGrouping","Group pins"},{"mapCooldown","Respawn hints"}}) do
  local key=v[1]
  local b=button(11,145+i*34,242,v[2],function()
   local s=ns.db.settings
   s[key]=s[key]=="On" and "Off" or s[key]=="Off" and "Auto" or "On"
   invalidate()
  end)
  modes[i]=function()
   local value=ns.db.settings[key] or "Auto"
   b:SetText(v[2].."   /   "..value)
   b:SetSelected(active(value,ns.OpenMap and ns.OpenMap.Stitched()))
  end
 end
 local hint=label(13,251,238,12,"dim","")
 hint:SetHeight(59);hint:SetWordWrap(true)
 paint=function()
  filterButton:SetText(next(hidden) and "Farm pins *" or "Farm pins")
  for i,v in ipairs(layers) do buttons[i]:SetSelected(not hidden.focus and not hidden[v[1]]) end
  focus:SetSelected(not not hidden.focus)
  for _,fn in ipairs(modes) do fn() end
  hint:SetText(hidden.focus and "Only the route is visible. Choose a layer or Reset filters to leave this view." or
    "Auto uses stitched OpenMap. Filters narrow enabled layers. Gold times are estimates. Click a group to inspect its sites.")
 end
 tray:Hide()
 filterButton:SetScript("OnClick",function()tray:SetShown(not tray:IsShown());if tray:IsShown() then paint() end end)
 paint()
end
function ns:FarmMapFilters(arg)
 if arg=="reset" then reset();return self:Print("Farm map filters reset.") end
 if not WorldMapFrame or not WorldMapFrame:IsShown() or not self.db.settings.worldmap then
  return self:Print("Open the world map with world map pins enabled first.")
 end
 filters();tray:Show();paint()
end

-- Bin projected positions in screen pixels per identity, source zone and state.
-- A group retains a real point for context menus, never an averaged waypoint.
local function group(cells,x,y,down,p,scale,w,h,backAt)
 if not cells then return end
 local i=math.floor(x*w*scale/26)
 local j=math.floor(y*h*scale/26)
 local key=(i*100000+j)*2+(down and 1 or 0)
 local first=cells[key]
 if not first then return key end
 local list=first.group
 if backAt then first.backAt=math.min(first.backAt or backAt,backAt) end
 if not list then list={{x=first.zx,y=first.zy}};first.group=list end
 list[#list+1]=p
 return nil,true
end
local function badge(pin,scale,updating)
 local n=pin.group and #pin.group
 local wait=pin.backAt and math.max(1,math.ceil(pin.backAt-time()))
 if wait then
  if not updating then countdowns[#countdowns+1]=pin end
  -- Wake at the next displayed minute change, then only at expiry.
  local delay=wait<60 and wait or wait==60 and 1 or ((wait-1)%60)+1
  refreshAt=math.min(refreshAt or math.huge,GetTime()+delay)
 end
 local value=n and tostring(n) or nil
 if wait then
  local text=wait>=60 and "~"..math.ceil(wait/60).."m" or "<1m"
  value=n and (n.." / "..text) or text
 end
 local b=pin.farmBadge
 if not value then if b and b:IsShown() then b:Hide() end;return end
 if not b then
  b=pin:CreateFontString(nil,"OVERLAY");pin.farmBadge=b
  b:SetPoint("BOTTOM",pin,"TOP",0,0)
 end
 if pin.badgeScale~=scale then b:SetFont(ns.Theme.FONT,math.max(5,12/scale),"OUTLINE");pin.badgeScale=scale end
 if b:GetText()~=value then b:SetText(value) end
 if pin.badgeWait~=(wait~=nil) then
  pin.badgeWait=wait~=nil
  if wait then b:SetTextColor(1,.76,.27) else b:SetTextColor(.56,1,.93) end
 end
 if not b:IsShown() then b:Show() end
end
local function pinInfo(p)
 if p.group then
  GameTooltip:AddLine(#p.group.." mapped sites. Click to inspect. Right-click for options.",.56,1,.93,true)
 end
 if p.backAt then
  GameTooltip:AddLine((p.group and "First estimated return in group ~" or "Estimated return ~")..ns.FormatDuration(math.max(0,p.backAt-time()))..". Availability is unconfirmed.",1,.76,.27,true)
 end
end
local function inspect(p,button)
 if button=="RightButton" or not p.group then return false end
 if InCombatLockdown and InCombatLockdown() then return true end
 if ns.OpenMap and ns.OpenMap.Stitched() and ns.OpenMap.FlyTo(p.srcMap,p.group) then return true end
 ns.db.settings.mapGrouping="Off";invalidate()
 ns:Print("Showing individual sites. Use Farm pins to group them again.")
 return true
end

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
	pinInfo(self)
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
 if inspect(self,button) then return end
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
		if inspect(self,button) then return end
  if button == "RightButton" then ns:NodeMenu(self.node, self.srcMap)
		else ns:WaypointAt(self.srcMap, self.zx, self.zy, self.node) end
	end)
	pin:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine("|T" .. ns:NodeIcon(self.node) .. ":0|t " .. self.node)
		pinInfo(self)
  GameTooltip:AddLine(ns:NodeSkillText(self.node), 0.8, 0.8, 0.8)
		GameTooltip:AddLine(string.format("%s %.1f, %.1f", ns.GetMapName(self.srcMap), self.zx * 100, self.zy * 100), 0.8, 0.8, 0.8)
		GameTooltip:AddLine(L["Click: waypoint here.  Right-click: hide this type, farm route"], 0.4, 0.8, 1)
		GameTooltip:Show()
	end)
	pin:SetScript("OnLeave", function() GameTooltip:Hide() end)
	nodePins[i] = pin
	return pin
end

-- Gold destination diamond, or the original star for plain pins.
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
	stopPin.number=stopPin:CreateFontString(nil,"OVERLAY")
	stopPin.number:SetTextColor(1,.92,.7)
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
		if not R or ns.OpenMap.HostMap() ~= R.mapID then return end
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
local function identity(x,y) return x,y end
local function projector(srcMap,dstMap)
 if srcMap==dstMap then return identity end
 if not C_Map or type(C_Map.GetMapRectOnMap)~="function" then return end
 local ok,x0,x1,y0,y1=pcall(C_Map.GetMapRectOnMap,srcMap,dstMap)
 if not (ok and type(x0)=="number" and type(x1)=="number" and type(y0)=="number" and type(y1)=="number"
  and x1>x0 and y1>y0 and x1<math.huge and y1<math.huge and x0> -math.huge and y0> -math.huge) then return end
 local dx,dy=x1-x0,y1-y0
 return function(x,y) return x0+x*dx,y0+y*dy end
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

local function dimension(v)return type(v)=="number" and v>0 and v<math.huge end
local function drawWorld(self,mapID,scale,w,h)
	local s = self.db.settings
	if not s.worldmap or not WorldMapFrame:IsShown() then return end
 if not w then
  mapID=ns.OpenMap.HostMap()
  w,h=canvas:GetSize()
  scale=canvas:GetScale() or 1
 end
 if not mapID or not dimension(w) or not dimension(h) or not dimension(scale) then return end
 local size=(dimension(s.pinSize) and s.pinSize<=32 and s.pinSize or 14)/scale

	-- which mobs to draw: tracked ones, plus every recorded mob if "show all" is on
	local show = {}
	for npcID in pairs(self.db.tracked) do if mobLayer(npcID) then show[npcID] = true end end
	if s.showAll then for npcID in pairs(self.db.mobs) do if mobLayer(npcID) then show[npcID] = true end end end
	if not hidden.focus and self.previewID then show[self.previewID] = true end
	if not hidden.focus and self.previewSet then for id in pairs(self.previewSet) do show[id] = true end end

	local OMx = self.OpenMap
	local stitched = OMx and OMx.Stitched()
 local grouping=not self.routeEditing and active(s.mapGrouping,stitched)
 local cooldown=active(s.mapCooldown,stitched)
 if tray and tray:IsShown() and (tray.stitched~=stitched or tray.scope~=s) then
  tray.stitched=stitched;tray.scope=s;paint()
 end
	local level = stitched and OMx.PinLevel(canvas) or (canvas:GetFrameLevel() + 2000)

	-- patrol routes, on a layer just under the pins
	if not routeLayer then
		routeLayer = CreateFrame("Frame", nil, canvas)
		routeLayer:SetAllPoints(canvas)
		routeLines = ns.Lines.New(routeLayer, "ARTWORK")
	end
	routeLayer:SetFrameLevel(math.max(1, level - 1))
 -- Reuse one transform (including negative lookups) per source zone in
 -- this draw. Recompute on the next redraw for OpenMap or changing maps.
 local projections,nearCenter={},{}
 local lo,hi=stitched and -1.5 or 0,stitched and 2.5 or 1
 local function projFor(src,cheapCheck)
  local transform=projections[src]
  if transform==nil then
   if stitched then transform=function(x,y) return OMx.CanvasPos(src,x,y,mapID) end
   elseif src==mapID or isDescendant(src,mapID) then transform=projector(src,mapID) end
   projections[src]=transform or false
  end
  if stitched and cheapCheck then
   if nearCenter[src]==nil then
    local x,y=transform(.5,.5)
    nearCenter[src]=not not (x and y and x>=-2.5 and x<=3.5 and y>=-2.5 and y<=3.5)
   end
   if not nearCenter[src] then return nil end
  end
  return transform,lo,hi
 end
 if s.routes then
  local function project(srcMap,x,y)
   local proj=projFor(srcMap)
   if not proj then return end
   local cx,cy=proj(x,y)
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
   local proj=projFor(srcMap)
			if proj then
				local cells=grouping and {}
    local pinSize = (stitched or srcMap == mapID) and size or size * 0.7
				for _, p in ipairs(self:FarmMobPoints(npcID, srcMap)) do
					local x, y = proj(p.x, p.y)
					if x and x >= lo and x <= hi and y >= lo and y <= hi then
						local down,backAt
      if strong and ns.PointStatus then
       local _,dead,left=ns:PointStatus(npcID,srcMap,p.x,p.y)
       down=dead
       if cooldown and dead and left then backAt=time()+left end
      end
      local key,merged=group(cells,x,y,down,p,scale,w,h,backAt)
      if not merged then
      used=used+1
      local pin=getPin(used)
      pin.group=nil;pin.backAt=backAt
      if key then cells[key]=pin end
						pin.npcID, pin.point, pin.zx, pin.zy, pin.srcMap = npcID, p, p.x, p.y, srcMap
						-- database points are drawn a bit smaller than ones you've confirmed
						local sz = p.db and pinSize * 0.85 or pinSize
						if glass then sz = sz * PA.SCALE end
      PA.Style(pin,glass,sz,icon,class,icon or 8)
      PA.Place(pin,canvas,"TOPLEFT",x*w,-y*h,level)
						local a = strong and (p.db and 0.85 or 1) or 0.55
						-- a database spot you keep finding empty: faded
						if p.db and not p.from and ns.SpotLooksMoved and ns:SpotLooksMoved(npcID, srcMap, p.x, p.y) then a = math.min(a, 0.3) end
						if down then a=backAt and .74 or .3 end
      PA.Opacity(pin,a)
      end
					end
				end
			end
		end
	end

	-- gathering nodes
	if not hidden.focus and s.nodeWorldmap and ns:AnyNodesShown() and (ns.nodes or ns:EnsureData()) and ns.nodes then
		for _, name in ipairs(ns:NodesShownNow()) do
			if nodeUsed>=MAX_NODE_PINS then break end
   local icon = ns:NodeIcon(name)
			local kind = ns.nodes[name] and ns.nodes[name][1]
			if not hidden[kind] then
   for srcMap in pairs(ns:NodeMaps(name)) do
				if nodeUsed>=MAX_NODE_PINS then break end
    local proj = projFor(srcMap, true)
				if proj then
					local cells=grouping and {}
     local nsz = (stitched or srcMap == mapID) and size * 0.8 or size * 0.55
					for _, p in ipairs(ns:NodePoints(name, srcMap)) do
						if nodeUsed >= MAX_NODE_PINS then break end
						local x, y = proj(p.x, p.y)
						if x and x >= lo and x <= hi and y >= lo and y <= hi then
       local picked=ns:IsPicked(name,srcMap,p.x,p.y)
       local backAt
       if picked and cooldown then
        local t=ns:GatherPickedAt(name,srcMap,p.x,p.y)
        if t then backAt=t+ns:NodeRespawn(name) end
       end
       if not picked or backAt then
       local key,merged=group(cells,x,y,picked,p,scale,w,h,backAt)
       if not merged then
							nodeUsed = nodeUsed + 1
							local pin = getNodePin(nodeUsed)
       pin.group=nil;pin.backAt=backAt
       if key then cells[key]=pin end
       PA.Opacity(pin,picked and .74 or 1)
							pin.node, pin.srcMap, pin.zx, pin.zy = name, srcMap, p.x, p.y
       PA.Style(pin,glass,glass and nsz*PA.SCALE or nsz,nil,kind,icon,true)
       PA.Place(pin,canvas,"TOPLEFT",x*w,-y*h,math.max(1,level-2))
       end
       end
						end
					end
				end
			end
		end
	end

	end
 for i=1,used do badge(pins[i],scale) end
 for i=1,nodeUsed do badge(nodePins[i],scale) end
 -- farming route: a loop through its stops, with the current stop marked
	local R = ns.route
	if R and routeLines then
  local proj = projFor(R.mapID)
  if proj and R.density and self.DrawFarmHeat then
   self:DrawFarmHeat(R,routeLayer,proj,w,h,lo,hi,scale)
  end
  if proj then
			local n = #R.stops
			local th = 3 / scale
   local cx,cy,fx,fy
   if n>0 then
    local firstX,firstY=proj(R.stops[1].x,R.stops[1].y)
    local x1,y1=firstX,firstY
    for i=1,n do
     if i==R.idx then cx,cy=x1,y1 end
     if i==R.idx%n+1 then fx,fy=x1,y1 end
     local x2,y2=firstX,firstY
     if i<n then x2,y2=proj(R.stops[i+1].x,R.stops[i+1].y) end
     if x1 and x2 and n>1 then
      routeLines:Add(1,canvas,x1*w,-y1*h,x2*w,-y2*h,0,0,0,0.6,th+2)
      local red,green,blue,a=self.FarmLegColor(i%n+1,R.idx,R.paused)
      routeLines:Add(2,canvas,x1*w,-y1*h,x2*w,-y2*h,red,green,blue,a,th)
     end
     x1,y1=x2,y2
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
			if cx then
				local sp = getStopPin()
				local sz = size * 1.4
				sp:SetSize(sz, sz)
				sp.ring:SetSize(sz * 2, sz * 2)
				sp.tex:SetSize(sz, sz)
    sp.ring:SetShown(not glass)
    self:StyleFarmPin(sp,glass,sz*1.35,R.paused)
    local normal=not self.routeEditing and glass
    sp.number:SetShown(normal)
    if normal then
     if sp.numberScale~=scale then
      sp.numberScale=scale
      sp.number:SetFont(ns.Theme.FONT,math.max(6,12/scale),"OUTLINE")
     end
     sp.number:ClearAllPoints()
     sp.number:SetPoint("CENTER",sp,"CENTER",0,(cy*h<sz*1.4 and -1 or 1)*(sz*.66+8/scale))
     sp.number:SetText((R.paused and "Paused  " or "")..R.idx.." / "..n)
     if not R.paused and fx then
      local follow=self:FarmFollowing(sp,canvas,fx*w,fy*h,cx*w,cy*h,1/scale)
      if follow then follow:SetFrameLevel(level+3) end
     end
    end
				sp:ClearAllPoints()
				sp:SetPoint("CENTER", canvas, "TOPLEFT", cx * w, -cy * h)
				sp:SetFrameLevel(level + 4)
				sp:Show()
			end
		end
	end

	-- live rares (their marker is up right now)
	if not hidden.focus and not hidden.live and s.livePins and ns.liveRares then
		for _, e in pairs(ns.liveRares) do
			local x, y
   local proj=projFor(e.m)
   if proj then x,y=proj(e.x,e.y) end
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

function ns:RefreshWorldMap(mapID,scale,w,h)
 dirty=false;refreshAt=nil;wipe(countdowns)
 if not canvas then return end
 if self.ClearFarmHeat then self:ClearFarmHeat() end
 local oldPins,oldNodes=used,nodeUsed
 used,nodeUsed=0,0
 for i=1,liveUsed do livePins[i]:Hide(); livePins[i].entry=nil end
 liveUsed=0
 if stopPin then stopPin:Hide();if stopPin.follow then stopPin.follow:Hide() end end
 for i=1,editUsed do if not editPins[i].dragging then editPins[i]:Hide() end end
 editUsed=0
 if routeLines then routeLines:Begin(true) end
 drawWorld(self,mapID,scale,w,h)
 if routeLines then routeLines:Finish() end
 for i=used+1,oldPins do pins[i]:Hide(); pins[i].point=nil;pins[i].group=nil;pins[i].backAt=nil end
 for i=nodeUsed+1,oldNodes do nodePins[i]:Hide();nodePins[i].group=nil;nodePins[i].backAt=nil end
end

ns:OnChange(function() dirty = true end)
function ns:MarkMapDirty() dirty = true end
if ns.OpenMap then ns.OpenMap.OnViewChanged(function() dirty = true end) end

-- Poll the map: works without depending on data-provider internals.
local driver = CreateFrame("Frame")
local elapsedT = 0
local function poll()
	if not ns.db or not WorldMapFrame then return end
	if not canvas then
		canvas = (WorldMapFrame.GetCanvas and WorldMapFrame:GetCanvas())
			or (WorldMapFrame.ScrollContainer and WorldMapFrame.ScrollContainer.Child)
		if not canvas then return end
	end
	if not WorldMapFrame:IsShown() then
  if lastMap and ns.ClearFarmHeat then ns:ClearFarmHeat() end
		lastMap = nil
		return
	end
	if ns.db.settings.worldmap then
  filters()
  if not filterButton:IsShown() then filterButton:Show() end
 elseif filterButton then filterButton:Hide();tray:Hide() end
 if not dirty and refreshAt and GetTime()>=refreshAt then
  refreshAt=nil
  for _,pin in ipairs(countdowns) do
   if not pin.backAt or pin.backAt<=time() then dirty=true;break end
   badge(pin,pin.badgeScale,true)
  end
 end
 local mapID = ns.OpenMap.HostMap()
 local scale = canvas:GetScale() or 1
	local cw,ch=canvas:GetSize()
	if dirty or mapID ~= lastMap or scale ~= lastScale or cw ~= lastW or ch ~= lastH then
		lastMap,lastScale,lastW,lastH=mapID,scale,cw,ch
		local ok,err=ns:ProfileCall("world map",ns.RefreshWorldMap,ns,mapID,scale,cw,ch)
  if not ok then error(err,0) end
 end
end
local interval=.15
driver:SetScript("OnUpdate",function(_,elapsed)
 elapsedT=elapsedT+elapsed
 if elapsedT<interval then return end
 elapsedT=0
 local ok,err=pcall(poll)
 interval=ok and .15 or 1
 if not ok then
  dirty=true
  if ns.ClearFarmHeat then ns:ClearFarmHeat() end
  for _,pool in ipairs({pins,nodePins,editPins,livePins}) do
   for _,p in ipairs(pool) do if not p.dragging then p:Hide() end end
  end
  if stopPin then stopPin:Hide();if stopPin.follow then stopPin.follow:Hide() end end
  if routeLines then routeLines:Begin() end
  used,nodeUsed,liveUsed,editUsed=0,0,0,0
  ns:LogError("world map",err)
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
		ns.After(0.05, function() self.OpenMap.FlyTo(bestMap, pts) end)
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
