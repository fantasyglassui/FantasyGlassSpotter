-- Fantasy Glass Spotter: OpenMap support (https://github.com/openmap-world/openmap)
-- Uses OpenMap's public OpenMapAPI (docs/api.md). Everything here is optional:
-- without OpenMap, Fantasy Glass Spotter uses the standard world map.

local ADDON, ns = ...
local L = ns.L
local OMx = {}
ns.OpenMap = OMx

local function api()
	local OM = _G.OpenMapAPI
	if type(OM)=="table" and OM.major == 1 then return OM end
end

function OMx.Present() return api() ~= nil end

-- true while the world map is showing OpenMap's seamless stitched map
function OMx.Stitched()
	local OM = api()
	if not OM then return false end
	local ok, on = pcall(OM.IsStitched)
	return ok and on or false
end

-- a point on a zone map (0..1) -> position on the world map canvas (0..1 is
-- the map underneath; values outside are still visible on the stitched view)
function OMx.HostMap()
 local f=WorldMapFrame
 if not f or type(f.GetMapID)~="function" then return end
 local ok,id=pcall(f.GetMapID,f)
 if ok and ns.ValidID(ns.clean(id)) then return id end
end
-- A later map action supersedes any queued animation, even for the same mob.
local request
local function openFrame(f,id)
 if not f:IsShown() then
  if id and OpenWorldMap then OpenWorldMap(id)
  elseif ToggleWorldMap then ToggleWorldMap()
  elseif ShowUIPanel then ShowUIPanel(f) end
 end
 if not f:IsShown() then return false end
 if id and f.SetMapID then f:SetMapID(id) end
 return f:IsShown()
end
function OMx.ShowMap(id)
 request=nil
 local f=WorldMapFrame
 if not f or (id~=nil and not ns.ValidID(id)) or (InCombatLockdown and InCombatLockdown()) then return end
 local ok,shown=pcall(openFrame,f,id)
 if not ok or not shown then return end
 request={frame=f,host=OMx.HostMap()}
 return request
end
function OMx.CanFocus(token)
 if not token or token~=request or token.frame~=WorldMapFrame or (InCombatLockdown and InCombatLockdown()) then return false end
 local ok,shown=pcall(token.frame.IsShown,token.frame)
 if not ok or not shown then return false end
 if not token.frame.GetMapID then return true end
 local current=OMx.HostMap()
 return current~=nil and (not token.host or current==token.host)
end
local function validPair(x,y)
 return type(x)=="number" and type(y)=="number" and math.abs(x)<math.huge and math.abs(y)<math.huge
end
function OMx.CanvasPos(srcMap, x, y, host)
	local OM = api()
	if not OM then return end
	host = host or OMx.HostMap()
	if not host then return end
	local ok, u, v = pcall(OM.WorldFromMap, srcMap, x, y)
	if not ok or not validPair(u,v) then return end
	local ok2, cx, cy = pcall(OM.MapFromWorld, host, u, v)
	if ok2 and validPair(cx,cy) then return cx,cy end
end

-- frame level our pins need to sit above OpenMap's stitched art
function OMx.PinLevel(canvas)
	local OM = api()
	local top
 if OM and type(OM.version)=="number" and OM.version>=2 and type(OM.ArtTopLevel)=="function" then
  local ok,value=pcall(OM.ArtTopLevel)
  if ok and type(value)=="number" and value>=0 and value<65515 then top=value end
 end
	if type(top) == "number" then return top + 20 end
	return canvas:GetFrameLevel() + 2000
end

-- glide the stitched map so the given points fill the view. points: { {x,y}, ... } on mapID
function OMx.FlyTo(mapID, points)
	local OM = api()
	if not OM or not OMx.Stitched() then return false end
	local u0, v0, u1, v1
	for _, p in ipairs(points) do
		local ok, u, v = pcall(OM.WorldFromMap, mapID, p.x, p.y)
		if ok and validPair(u,v) then
			u0, v0 = math.min(u0 or u, u), math.min(v0 or v, v)
			u1, v1 = math.max(u1 or u, u), math.max(v1 or v, v)
		end
	end
	if not u0 then return false end
	local span = math.max(u1 - u0, v1 - v0, 0.004)
	local zoom = math.max(2, math.min(40, 1 / (span * 2.2)))
	local ok, moved = pcall(OM.ShowWorld, (u0 + u1) / 2, (v0 + v1) / 2, zoom)
	return ok and moved
end

-- called when OpenMap's view moves or it switches between its map and Blizzard's
local listeners = {}
function OMx.OnViewChanged(fn) listeners[#listeners + 1] = fn end
local function fire() for _, fn in ipairs(listeners) do pcall(fn) end end

local function register()
	local OM = api()
	if not OM then return end
	if OM.RegisterCallback then
		pcall(OM.RegisterCallback, OMx, "OpenMap_ViewChanged", fire)
		pcall(OM.RegisterCallback, OMx, "OpenMap_StitchedChanged", fire)
		if type(OM.version)=="number" and OM.version >= 6 then pcall(OM.RegisterCallback, OMx, "OpenMap_Showing", fire) end
	end
	if OM.RegisterMenuToggle then
		local icon = ns.LOGO
		pcall(OM.RegisterMenuToggle, "Fantasy Glass Spotter", {
			id = "fgspotter_pins",
			label = L["Mob spawns"],
			icon = icon,
			section = L["Fantasy Glass Spotter"],
			get = function() return ns.db.settings.worldmap end,
			set = function(on) ns.db.settings.worldmap = on and true or false; ns:Notify() end,
			onRightClick = function() ns:ToggleWindow() end,
			rightClickTip = L["open Fantasy Glass Spotter"],
		})
		pcall(OM.RegisterMenuToggle, "Fantasy Glass Spotter", {
			id = "fgspotter_search",
			label = L["Mob search bar"],
			icon = "Interface\\Common\\UI-Searchbox-Icon",
			section = L["Fantasy Glass Spotter"],
			get = function() return ns.db.settings.mapSearch end,
			set = function(on) ns.db.settings.mapSearch = on and true or false; ns:Notify() end,
			onRightClick = function() ns:ToggleWindow("search") end,
			rightClickTip = L["open Fantasy Glass Spotter's search"],
		})
		pcall(OM.RegisterMenuToggle, "Fantasy Glass Spotter", {
			id = "fgspotter_all",
			label = L["All recorded mobs"],
			icon = ns.ICON_PATH .. 7,
			section = L["Fantasy Glass Spotter"],
			get = function() return ns.db.settings.showAll end,
			set = function(on) ns.db.settings.showAll = on and true or false; ns:Notify() end,
		})
	end
	ns:OnChange(function()
		if OM.RefreshMenuToggles then pcall(OM.RefreshMenuToggles) end
	end)
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function() register() end)
