local _, ns = ...
-- Read-only graph queries; never use AetherGuide's shared navigation job.
function ns:RequestFarmLeg()
 local r=self.route; self.farmLeg=nil
 if not r or r.paused then return end
 r.terrainPath=nil; r.terrainShown=nil; r.terrainCursor=1; r.terrainLast=nil; r.terrainMap=nil
 local e=_G.AetherGuide; local n=type(e)=='table' and e.TerrainNavigation; local w=type(e)=='table' and e.ReferenceWorld
 if type(n)~="table" or type(w)~="table" or not n.Search or not w.Zone then r.terrainStatus='unavailable'; return end
 local map,x,y=self.PlayerMapPos(); local p=r.stops[r.idx]
 if map~=r.mapID or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) then r.terrainStatus='off-map'; return end
 r.terrainStatus='pending'; r.terrainMap=map; r.terrainLast={x=x,y=y}; r.terrainRetryAt=GetTime()+15
 self.farmLeg={route=r,idx=r.idx,deadline=GetTime()+8,co=coroutine.create(function()
  local z=w:Zone(map); if not z then return nil,'no terrain map' end
  local a,b=n:Locate(z,x,y),n:Locate(z,p.x,p.y)
  if not a or not b then return nil,'unmapped endpoint' end
  local result,why=n:Search(z,a,b,true); if not result then return nil,why end
  if type(result.ids)~="table" or #result.ids<1 or #result.ids>4096 then return nil,"invalid path" end
  local points={}
  for i=1,#result.ids do
   local px,py=n:XY(z,result.ids[i])
   if not self.ValidCoordinate(px) or not self.ValidCoordinate(py) then return nil,"invalid path" end
   points[i]={x=px,y=py}
   if i%128==0 then coroutine.yield() end
  end
  return points,'reference path'
 end)}
end
function ns:TickFarmLeg()
 local j=self.farmLeg; if not j then return end
 local r=self.route; if r~=j.route or r.paused or r.idx~=j.idx then self.farmLeg=nil; return end
 if GetTime()>=j.deadline then
  self.farmLeg=nil; r.terrainStatus="timed out"; return
 end
 local ok,path,why=coroutine.resume(j.co)
 if not ok or coroutine.status(j.co)=='dead' then
  self.farmLeg=nil; r.terrainPath=ok and path or nil; r.terrainCursor=1; r.terrainStatus=ok and (type(why)=="string" and why or "unavailable") or "query failed"
  if r.terrainPath then self:GuideFarmLeg() end
 end
end
function ns:GuideFarmLeg()
 local r=self.route; if not r or r.paused or not r.terrainPath then return end
 local map,x,y=self.PlayerMapPos(); if map~=r.mapID or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) then return end
 local dist=self.RouteSolver.yardsFn(map); local p=r.terrainPath[r.terrainCursor]
 local here={x=x,y=y}
 -- Catch up after passing intermediate reference points between position samples.
 for i=r.terrainCursor,math.min(#r.terrainPath,r.terrainCursor+11) do
  if dist(r.terrainPath[i],here)<=20 then r.terrainCursor=i+1 end
 end
 p=r.terrainPath[r.terrainCursor]
 if p then
  if r.terrainShown~=r.terrainCursor then r.terrainShown=r.terrainCursor; (self.FarmWaypoint or self.WaypointAt)(self,map,p.x,p.y,r.label..ns.L[" (terrain reference)"],true) end
 elseif r.terrainShown then r.terrainShown=nil; self:RouteWaypoint(true) end
end
-- Replan on map re-entry or substantial deviation from the current segment.
function ns:MonitorFarmLeg()
 local r=self.route; if not r or r.paused then return end
 local map,x,y=self.PlayerMapPos()
 if map~=r.mapID or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) then
  if not r.offMap or r.terrainMap then
   r.travelSample=nil; self.farmLeg=nil; r.terrainPath=nil; r.terrainShown=nil; r.terrainMap=nil
   r.terrainStatus='off-map'; r.offMap=true; r.terrainRetryAt=nil
   r.bestDistance=nil; r.stalled=nil; r.arrivalLock=nil
   if self.ClearFarmWaypoint then self:ClearFarmWaypoint() end
   if self.UpdateRouteBar then self:UpdateRouteBar() end
  end
  return
 end
 local now=GetTime()
 if r.offMap or r.terrainStatus=='off-map' then
  r.offMap=nil; self:RouteWaypoint(true); self:RequestFarmLeg()
  if self.UpdateRouteBar then self:UpdateRouteBar() end
  return
 end
 if now<(r.terrainRetryAt or 0) then return end
 if r.terrainStatus=='unavailable' and _G.AetherGuide and not r.terrainMap then
  self:RequestFarmLeg(); r.terrainRetryAt=now+15; return
 end
 if self.farmLeg or not r.terrainPath then return end
 local p=r.terrainPath[r.terrainCursor]; if not p then return end
 local a=r.terrainPath[r.terrainCursor-1] or r.terrainLast or p
 local w,h=self.MapYards(map); w,h=w or 1000,h or 667
 local dx,dy=(p.x-a.x)*w,(p.y-a.y)*h
 local ex,ey=(x-a.x)*w,(y-a.y)*h
 local t=math.max(0,math.min(1,(ex*dx+ey*dy)/math.max(0.001,dx*dx+dy*dy)))
 if (ex-t*dx)^2+(ey-t*dy)^2>100^2 then
  self:RouteWaypoint(true); self:RequestFarmLeg(); r.terrainRetryAt=now+15
 end
end
local frame=CreateFrame('Frame'); local elapsed=0
frame:SetScript('OnUpdate',function(_,dt)
 if not ns.route or ns.route.paused or ns.routeEditing then return end
 if ns.farmLeg then ns:TickFarmLeg() end
 if ns.farmLoop then ns:TickFarmLoop() end
 elapsed=elapsed+dt
 if elapsed>=0.5 then elapsed=0; ns:MonitorFarmLeg(); ns:GuideFarmLeg() end
end)

-- Bounded all-pairs reference costs for bounded loops; never reorder an active lap.
function ns:RequestFarmLoop()
 self.farmLoop=nil
 local r=self.route; if not r or r.paused then return end
 local e=_G.AetherGuide; local n=type(e)=='table' and e.TerrainNavigation; local w=type(e)=='table' and e.ReferenceWorld
 if type(n)~="table" or type(w)~="table" or not n.Search or not w.Zone or #r.stops<3 or #r.stops>400 then r.loopTerrainStatus='geometric'; return end
 r.loopTerrainStatus='pending'
 local stops=r.stops; local dist=self.RouteSolver.yardsFn(r.mapID)
 self.farmLoop={route=r,stops=stops,ticks=0,co=coroutine.create(function()
  local z=w:Zone(r.mapID); if not z then return nil,'no terrain map' end
  local ids,costs={},{}
  for i,p in ipairs(stops) do ids[i]=n:Locate(z,p.x,p.y); if not ids[i] then return nil,'unmapped stop' end; costs[i]={} end
  -- Large loops: bounded adjacent swaps, evaluated against actual bidirectional costs.
  if #stops>40 then
   local order={}; for i=1,#stops do order[i]=i end
   local function edge(i,j)
    if costs[i][j] then return costs[i][j] end
    local a=n:Search(z,ids[i],ids[j],true); coroutine.yield()
    local b=n:Search(z,ids[j],ids[i],true); coroutine.yield()
    if not a or not b or type(a.yards)~='number' or type(b.yards)~='number' or a.yards<0 or b.yards<0 or a.yards~=a.yards or b.yards~=b.yards or a.yards==math.huge or b.yards==math.huge then return nil end
    local c=math.max(dist(stops[i],stops[j]),a.yards,b.yards); costs[i][j]=c; costs[j][i]=c; return c
   end
   local total=0; local count=#order
   for i=1,count do local c=edge(order[i],order[i%count+1]); if not c then return nil,'incomplete terrain costs' end; total=total+c end
   for i=2,count-1 do
    local a,b,c,d=order[i-1],order[i],order[i+1],order[(i+1)%count+1]
    local ab,cd,ac,bd=edge(a,b),edge(c,d),edge(a,c),edge(b,d)
    if ab and cd and ac and bd and ac+bd<ab+cd then order[i],order[i+1]=c,b; total=total+ac+bd-ab-cd end
   end
   local result={}; for i,j in ipairs(order) do result[i]=stops[j] end
   return result,total,costs
  end
  for i=1,#stops do
   costs[i][i]=0
   for j=i+1,#stops do
    local a=n:Search(z,ids[i],ids[j],true)
    coroutine.yield()
    local b=n:Search(z,ids[j],ids[i],true)
    if not a or not b or type(a.yards)~='number' or type(b.yards)~='number' or a.yards<0 or b.yards<0 or a.yards~=a.yards or b.yards~=b.yards or a.yards==math.huge or b.yards==math.huge then return nil,'incomplete terrain costs' end
    local c=math.max(dist(stops[i],stops[j]),a.yards,b.yards); costs[i][j]=c; costs[j][i]=c
    coroutine.yield()
   end
  end
  local ordered=self.RouteSolver.solve(stops,dist,stops[1],costs)
  local index={}; for i,p in ipairs(stops) do index[p]=i end
  local function length(t) local sum=0; for i,p in ipairs(t) do sum=sum+costs[index[p]][index[t[i%#t+1]]] end; return sum end
  if length(ordered)>length(stops) then ordered=stops end
  return ordered,length(ordered),costs
 end)}
end
function ns:TickFarmLoop()
 local j=self.farmLoop; if not j then return end
 local r=self.route
 if r~=j.route or r.paused or r.stops~=j.stops or r.idx~=1 or (r.laps or 0)>0 then self.farmLoop=nil; if r==j.route then r.loopTerrainStatus='geometric (route advanced)' end; return end
 j.ticks=j.ticks+1
 if j.ticks>6000 then self.farmLoop=nil; r.loopTerrainStatus="geometric (search limit)"; return end
 local ok,ordered,length,costs=coroutine.resume(j.co)
 if not ok or coroutine.status(j.co)=='dead' then
  self.farmLoop=nil
  if not ok or not ordered then r.loopTerrainStatus='geometric (incomplete terrain)'; return end
  r.edges=costs
  r.edgeIndex={}
  for i,q in ipairs(j.stops) do r.edgeIndex[q]=i end
  if self.CacheFarmTerrain then
   for i,a in ipairs(ordered) do
    local b=ordered[i%#ordered+1]
    local d=costs[r.edgeIndex[a]][r.edgeIndex[b]]
    self:CacheFarmTerrain(r.mapID,a,b,d)
   end
  end
  r.stops=ordered; r.length=length; r.loopTerrainStatus='reference terrain costs'
  if self.AdaptFarmStop then self:AdaptFarmStop(r,"auto") end
  if self.CheckpointFarmRoute then self:CheckpointFarmRoute() end
  self:RouteWaypoint(true); self:RequestFarmLeg()
  if self.MarkMapDirty then self:MarkMapDirty() end
  if self.UpdateRouteBar then self:UpdateRouteBar() end
 end
end
