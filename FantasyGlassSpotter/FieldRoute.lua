-- Only change the active circuit, on explicit opt-in. Never cross the lap
-- boundary, modify a timed lap or save route preferences in a shared code.
local _,ns=...
local fmt=string.format
local function locked()return InCombatLockdown and InCombatLockdown()end
local function valid(r)
 return r and r.node and ns.ValidID(r.mapID) and type(r.stops)=="table" and r.stops[r.idx]
end
local function distance(r)
 local plain=ns.RouteSolver.yardsFn(r.mapID)
 return function(a,b)
  local idx=r.edgeIndex
  local row=r.edges and idx and idx[a] and r.edges[idx[a]]
  return row and idx[b] and row[idx[b]] or plain(a,b)
 end
end
function ns:ReadyFarmStop(r)
 if not valid(r) then return nil,"Start a gathering route to inspect stops." end
 if r.paused or self.lapClock or self.routeEditing or locked() then
  return nil,"Resume outside combat, editing and timed laps."
 end
 local map,x,y=self.PlayerMapPos()
 if map~=r.mapID or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) or not self.MapYards(map) then
  return nil,"Position and distance are needed in the route zone."
 end
 local first=r.idx
 local dist=distance(r)
 local origin={x=x,y=y}
 local skipped,total,best,score=0,0
 local current=r.stops[first]
 -- Penalize detours back to the deferred stop. Preserve route order on ties.
 for i=first,math.min(first+11,#r.stops) do
  local p=r.stops[i]
  total=total+1
  if (p.avoidUntil or 0)>GetTime() or self:StopPicked(r.node,map,p) then
   skipped=skipped+1
  else
   local yards=dist(origin,p)
   local cost=yards+.25*math.max(0,yards+dist(p,current)-dist(origin,current))
   if not score or cost+10<score then
    score=cost;best={index=i,point=p,yards=yards}
   end
  end
 end
 if not best then return nil,fmt("All %d checked stops are cooling or deferred. Refresh after a pickup timer clears.",total) end
 best.checked=total;best.skipped=skipped
 return best
end
function ns:ApplyReadyStop(r)
 if self.route~=r or not r or not r.readyOrder then return end
 local v=self:ReadyFarmStop(r)
 if not v or v.index==r.idx then return end
 local nextOrder={}
 for i,p in ipairs(r.stops) do nextOrder[i]=p end
 table.insert(nextOrder,r.idx,table.remove(nextOrder,v.index))
 local length=self.RouteSolver.loopLength(nextOrder,distance(r))
 self.farmLoop=nil
 r.stops=nextOrder;r.length=length;r.lastRecovery=nil
 r.loopTerrainStatus="Ready stops"
 return true
end

-- Count stops once per visible redraw. At most 96 non-interactive textures.
-- Cell centers stay in source-map space until the current map projects them.
function ns:FarmHeatCells(r)
 local cells,byKey,peak={},{},0
 if not valid(r) then return cells,peak end
 for _,p in ipairs(r.stops) do
  if self.ValidCoordinate(p.x) and self.ValidCoordinate(p.y) then
   local col=math.min(11,math.floor(p.x*12))
   local row=math.min(7,math.floor(p.y*8))
   local key=row*12+col
   local c=byKey[key]
   if not c then
    c={count=0,x=0,y=0};cells[#cells+1]=c;byKey[key]=c
   end
   c.count=c.count+1;c.x=c.x+p.x;c.y=c.y+p.y
   peak=math.max(peak,c.count)
  end
 end
 for _,c in ipairs(cells) do c.x=c.x/c.count;c.y=c.y/c.count end
 return cells,peak
end
local pool,used={},0
function ns:ClearFarmHeat()
 for i=1,used do pool[i]:Hide() end
 used=0
end
function ns:DrawFarmHeat(r,layer,project,w,h,lo,hi,scale)
 local cells,peak=self:FarmHeatCells(r)
 for _,c in ipairs(cells) do
  local x,y=project(c.x,c.y)
  if x and y and x>=lo and y>=lo and x<=hi and y<=hi then
   used=used+1
   local tile=pool[used]
   if not tile then
    tile=layer:CreateTexture(nil,"BACKGROUND")
    pool[used]=tile
   end
   local intensity=c.count/peak
   local size=(17+20*intensity)/scale
   tile:ClearAllPoints();tile:SetPoint("CENTER",layer,"TOPLEFT",x*w,-y*h)
   tile:SetSize(size,size)
   tile:SetColorTexture(.15+.8*intensity,.82,.8-.52*intensity,.17+.28*intensity)
   tile:Show()
  end
 end
 return used
end

local function frameRoute(r)
 if r~=ns.route then return end
 if locked() or not WorldMapFrame or not ns.db.settings.worldmap then
  return ns:Print("Enable world map pins and frame the route outside combat.")
 end
 local frame=WorldMapFrame
 local function show()
  if not frame:IsShown() then
   if OpenWorldMap then OpenWorldMap(r.mapID)
   elseif ToggleWorldMap then ToggleWorldMap()
   elseif ShowUIPanel then ShowUIPanel(frame) end
  end
  if frame:IsShown() and frame.SetMapID then frame:SetMapID(r.mapID) end
 end
 if not pcall(show) or not frame:IsShown() then return ns:Print("Open the world map to see this route.") end
 ns:MarkMapDirty()
 if ns.OpenMap and ns.OpenMap.Present() then
  local order,serial=r.stops,r.lapSerial
  ns.After(.05,function()
   if ns.route==r and r.stops==order and serial==r.lapSerial and frame:IsShown() and not locked() then
    ns.OpenMap.FlyTo(r.mapID,order)
   end
  end)
 end
end

function ns:FieldRouteView(refresh)
 local r=self.route
 if not valid(r) then
  return {},"No gathering route is active.","Start a herb or mining route in Browse, then return to Picks and refresh."
 end
 local v,why=self:ReadyFarmStop(r)
 local cells,peak=self:FarmHeatCells(r)
 local order,index,serial=r.stops,r.idx,r.lapSerial
 local function guard(fn)
  return function()
   if ns.route==r and order==r.stops and index==r.idx and serial==r.lapSerial then fn() end
   refresh()
  end
 end
 local results={
  {heading="Next stop",title=v and ("Stop "..v.index) or "Hold position",sub=ns.GetMapName(r.mapID),
   stat=v and fmt("%.0f yd",v.yards) or "Waiting",
   note=(v and fmt("Near %.1f, %.1f\n%d checked   /   %d cooling or deferred\n\n",v.point.x*100,v.point.y*100,v.checked,v.skipped) or why.."\n\n")..
    "Ready order checks up to 12 stops as you advance. It favors nearby sites without a known cooldown. A spawn is never guaranteed."},
  {heading="Map overlay",title="Route density",sub=fmt("%d occupied areas   /   %d stops",#cells,#order),stat=r.density and "On" or "Off",
   note=fmt("Largest cluster   /   %d stops\n\nBrighter squares mark denser clusters of route stops, including picked sites. Colors show coverage only.\n\nFrame route centers the map and fits the circuit in stitched OpenMap.",peak)}
 }
 return results,"Current route only. Refresh to check cooldowns or changes.","",function()
  local a={{r.density and "Hide density" or "Show density",guard(function()
    r.density=not r.density;ns:MarkMapDirty()
   end)},{"Frame route",guard(function()frameRoute(r)end)}}
  if r.readyOrder or v then
   table.insert(a,1,{r.readyOrder and "Disable ready order" or "Enable ready order",guard(function()
    if r.readyOrder then r.readyOrder=nil;return end
    local current=ns:ReadyFarmStop(r)
    if not current or not v or current.point~=v.point then return end
    r.readyOrder=true
    if ns:ApplyReadyStop(r) then ns:RefreshFarmGuidance() end
   end)})
  end
  return a
 end
end

ns.FrameFarmRoute=frameRoute
