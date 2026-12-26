-- Adaptive choices affect only this running copy and its resume checkpoint.
local _,ns=...
local L=ns.L
local speed=ns.FarmSpeed
local function edge(r,a,b,dist)
 local index=r.edgeIndex
 if index and index[a] and index[b] then
  local v=r.edges[index[a]][index[b]]
  if v then return v end
 end
 return dist(a,b)
end
local function wait(r,p)
 local left=math.max(0,(p.avoidUntil or 0)-GetTime())
 if r.npc and ns.db and ns.db.kills and ns.LocalRespawnEstimate and ns.LastKillNear then
  local k=ns:LastKillNear(r.npc,r.mapID,p.x,p.y)
  if k and k.verified and ns.Now then
   local age=ns.Now()-k.t
   if age>=0 then
    local est,n,spread=ns:LocalRespawnEstimate(r.npc,r.mapID,p.x,p.y)
    if est and n>=3 and (not spread or spread<=est*.35) then left=math.max(left,est-age) end
   end
  end
 end
 return left
end
function ns:FarmCircuitStats(r)
 if not r or not self.MapYards(r.mapID) then return end
 local p=self:FarmProfile()
 local dist=self.RouteSolver.yardsFn(r.mapID)
 local seconds,walk,delayed=0,0,0
 local learned,graph=0,0
 local start=r.idx or 1
 for i=0,#r.stops-1 do
  local j=(start-1+i)%#r.stops+1
  local a,b=r.stops[j],r.stops[j%#r.stops+1]
  local delay=wait(r,a)-seconds
  if delay>0 then seconds=seconds+delay; delayed=delayed+1 end
  local d=edge(r,a,b,dist)
  local travel=d/speed(p)
  if self.TravelEdge then
   local index=r.edgeIndex
   local edges=index and r.edges and r.edges[index[a]]
   local source
   travel,d,source=self:TravelEdge(r.mapID,a,b,dist(a,b),edges and edges[index[b]])
   if source=="Learned" then learned=learned+1 elseif source=="Terrain" then graph=graph+1 end
  end
  walk=walk+d
  seconds=seconds+8+travel
 end
 return {seconds=seconds,yards=walk,delayed=delayed,cost=walk*p.cost/1000,
  efficiency=60*#r.stops/seconds,terrain=r.edges~=nil or graph>0,learned=learned,graph=graph}
end
-- Compare a small forward window. Move a better candidate to the front
-- without revisiting the completed prefix or losing the deferred stop.
function ns:AdaptFarmStop(r,reason)
 local profile=self:FarmProfile()
 if not r or r.paused or #r.stops<2 or (reason=="auto" and not profile.adaptive) then return end
 local map,x,y=self.PlayerMapPos()
 if map~=r.mapID or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) or not self.MapYards(map) then return end
 local first=r.idx
 local dist=self.RouteSolver.yardsFn(map)
 local here={x=x,y=y}
 local v=speed(profile)
 local previous=r.stops[(first-2)%#r.stops+1]
 local function distance(q)
  if r.edges and dist(here,previous)<40 then return edge(r,previous,q,dist) end
  return dist(here,q)
 end
 local a=r.stops[first]
 local origin=distance(a)/v
 local delay=wait(r,a)
 if reason=="auto" and delay<=origin then return end
 local best,score=first,math.max(origin,delay)
 for i=first+1,math.min(#r.stops,first+12) do
  local q=r.stops[i]
  local travel=distance(q)/v
  local back=edge(r,q,a,dist)/v
  local estimate=math.max(travel,wait(r,q))+.25*math.max(0,travel+back-origin)
  if estimate+1<score then score,best=estimate,i end
 end
 if best==first then return end
 local stops={}
 for i,q in ipairs(r.stops) do stops[i]=q end
 table.insert(stops,first,table.remove(stops,best))
 r.stops=stops
 r.length=self.RouteSolver.loopLength(stops,function(u,vv)return edge(r,u,vv,dist)end)
 r.loopTerrainStatus=r.edges and "adaptive terrain" or "adaptive geometric"
 return true
end
function ns:RecoverFarmStop(r)
 if not self:FarmProfile().adaptive or r.lastRecovery then return end
 local p=r.stops[r.idx]
 local why=type(r.terrainStatus)=="string" and r.terrainStatus:lower()
 if self.DeferFarmStop and (why=="no path" or why=="disconnected" or why=="unreachable") and
    self:DeferFarmStop(r,false) then return end
 r.lastRecovery=p
 -- A stall alone may mean the player stopped to loot. Retry guidance
 -- without treating a missing or incomplete terrain map as a blockage.
 self:RefreshFarmGuidance()
 local m,x,y=self.PlayerMapPos()
 if m==r.mapID and self.ValidCoordinate(x) and self.ValidCoordinate(y) then
  r.recoveryStart=self.RouteSolver.yardsFn(m)({x=x,y=y},r.stops[r.idx])
 end
 r.recoveryMessage=L["Slow progress. Guidance recalculated."]
 self:UpdateRouteBar()
end
function ns:CircuitAction(action)
 local p=self:FarmProfile()
 if action=="adaptive" then
  p.adaptive=not p.adaptive
  return p.adaptive and L["Adaptive routing on for this character."] or L["Adaptive routing off."]
 end
 local r=self.route
 if not r or r.paused or self.PlayerMapPos()~=r.mapID then return L["Resume an active route in this zone first."] end
 if action=="empty" then
  local q=r.stops[r.idx]
  q.avoidUntil=GetTime()+300
  if #r.stops>1 then self:RouteStep(1) end
  return L["Marked the stop empty for five minutes on this run."]
 end
 local moved=self:AdaptFarmStop(r,"manual")
 self:RefreshFarmGuidance()
 return moved and L["Changed the next stop. The remaining stops are kept."] or L["Kept the next stop and refreshed guidance."]
end

-- Union the current circuit and one native gathering row on its own map.
function ns:MixFarmRoute(row)
 local r=self.route
 if not r or not row or not row.node or row.map~=r.mapID then return L["Choose a resource on the active route's map."] end
 local points=self:FarmPlanPoints(row)
 local w,h=self.MapYards(r.mapID)
 if not w or not h then return L["Map scale is unavailable."] end
 local all={}
 local dist=self.RouteSolver.yardsFn(r.mapID)
 for _,p in ipairs(r.stops) do all[#all+1]={x=p.x,y=p.y} end
 for _,p in ipairs(points) do
  local include=true
  for _,q in ipairs(all) do if dist(p,q)<25 then include=false; break end end
  if include then all[#all+1]={x=p.x,y=p.y} end
  if #all>400 then return L["More than 400 stops. Choose a smaller route."] end
 end
 if #all==#r.stops then return L["These points already fall near existing stops."] end
 self:StartRoute({[r.mapID]=all},L["Mixed / "]..row.node,{mapID=r.mapID,kind="item",wholeZone=true})
 return L["Combined loop started. Save it under a new name in Routes."]
end
