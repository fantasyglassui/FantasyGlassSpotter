-- Explicit resume keeps progress across reloads without installing a waypoint on login.
local _, ns = ...
local L = ns.L
local function integer(n,low,high)
 return type(n)=="number" and n>=low and n<=high and n%1==0
end
local function copyStops(stops)
 if type(stops)~="table" or #stops<1 or #stops>400 then return end
 local points={}
 for i in pairs(stops) do if not integer(i,1,#stops) then return end end
 for i=1,#stops do
  local p=stops[i]
  if type(p)~="table" or not ns.ValidCoordinate(p.x) or not ns.ValidCoordinate(p.y) then return end
  points[i]={x=p.x,y=p.y,n=integer(p.n,1,1000000) and p.n or 1}
 end
 return points
end
local function snapshot(r)
 if type(r)~="table" or not ns.ValidID(r.mapID) then return end
 local stops=copyStops(r.stops)
 if not stops or not integer(r.idx,1,#stops) or not integer(r.laps or 0,0,10000000) then return end
 local kind=({mob=true,item=true,node=true})[r.kind] and r.kind or "mob"
 local label=r.label
 if type(label)~="string" or #label==0 or #label>180 or label:find("[%c|]") then label=L["Farm route"] end
 local respawn=r.respawn
 if not (type(respawn)=="number" and respawn>=15 and respawn<=172800) then respawn=nil end
 local node
 if type(r.node)=="string" then node=r.node
 elseif type(r.node)=="table" then
  node={}
  for _,name in ipairs(r.node) do
   if type(name)=="string" and #node<256 then node[#node+1]=name end
  end
 end
 return {node=node,saved=type(r.saved)=="string" and r.saved or nil,mapID=r.mapID,stops=stops,idx=r.idx,laps=r.laps or 0,kind=kind,label=label,
         respawn=respawn,npc=ns.ValidID(r.npc) and r.npc or nil}
end
function ns:ValidateFarmResume()
 self.db.farmResume=snapshot(self.db.farmResume)
end
function ns:CheckpointFarmRoute()
 local r=self.route
 if not self.db or not r then return end
 if r.savedOrder~=r.stops or self.db.farmResume~=r.savedRecord or not r.savedRecord then
  local s=snapshot(r)
  self.db.farmResume=s
  r.savedOrder,r.savedRecord=r.stops,s
 else
  r.savedRecord.idx,r.savedRecord.laps=r.idx,r.laps or 0
 end
end

-- Only remove the TomTom handle we created or a matching native map pin.
local function nativePin()
 if not (C_Map and C_Map.GetUserWaypoint) then return end
 local point=C_Map.GetUserWaypoint()
 if point and point.position and point.position.GetXY then
  local x,y=point.position:GetXY()
  return point.uiMapID,x,y
 end
end
function ns:ClearFarmWaypoint()
 local old=self.farmPin
 self.farmPin=nil
 if not old then return end
 if old.provider then
  if old.uid and old.provider.RemoveWaypoint then pcall(old.provider.RemoveWaypoint,old.provider,old.uid) end
 elseif C_Map and C_Map.ClearUserWaypoint then
  local ok,map,x,y=pcall(nativePin)
  if ok and map==old.map and self.ValidCoordinate(x) and self.ValidCoordinate(y)
    and math.abs(x-old.x)<0.00001 and math.abs(y-old.y)<0.00001 then
   pcall(C_Map.ClearUserWaypoint)
  end
 end
end
-- takeOver: a route you just started may replace the map pin you had; later legs leave your own pin alone
function ns:FarmWaypoint(map,x,y,label,quiet,takeOver)
 self:ClearFarmWaypoint()
 local provider=type(TomTom)=="table" and type(TomTom.AddWaypoint)=="function" and TomTom
 if takeOver then
 elseif not provider and C_Map and C_Map.HasUserWaypoint then
  local ok,exists=pcall(C_Map.HasUserWaypoint)
  if not ok or exists then return end
 elseif not provider and C_Map and C_Map.GetUserWaypoint then
  local ok,pin=pcall(C_Map.GetUserWaypoint)
  if not ok or pin then return end
 end
 local ok,uid=pcall(self.WaypointAt,self,map,x,y,label,quiet)
 if ok and uid~=false then self.farmPin={map=map,x=x,y=y,provider=provider,uid=uid}
 elseif not ok and self.LogError then self:LogError("route waypoint",uid) end
end
local function cancel(self,r)
 self.farmLoop,self.farmLeg=nil,nil
 r.terrainPath,r.terrainShown,r.terrainMap,r.terrainRetryAt=nil,nil,nil,nil
 r.stalled,r.progressAt,r.bestDistance=nil,nil,nil
 r.arrivalLock=nil; r.recoveryMessage=nil; r.recoveryStart=nil
 if r.loopTerrainStatus=="pending" then r.loopTerrainStatus="geometric" end
 self:ClearFarmWaypoint()
end
function ns:RefreshFarmGuidance()
 local r=self.route
 if not r then return end
 cancel(self,r)
 r.offMap=nil
 if r.paused then r.terrainStatus="paused"
 else self:RouteWaypoint(true); self:RequestFarmLeg() end
 self:CheckpointFarmRoute()
 if self.MarkMapDirty then self:MarkMapDirty() end
 self:UpdateRouteBar()
end
function ns:PauseFarmRoute()
 local r=self.route
 if not r then return self:Print(L["No active farming route."]) end
 if self.farmSession then self.farmSession.comparison=nil end
 r.paused=true
 self:RefreshFarmGuidance()
end
function ns:RestoreFarmRoute(record)
 local r=snapshot(record)
 if not r then return false end
 r.length=self.RouteSolver.loopLength(r.stops,self.RouteSolver.yardsFn(r.mapID))
 r.loopTerrainStatus="saved order"
 self.routeEditing=nil
 self.route=r
 self:RefreshFarmGuidance()
 self:ShowRouteBar()
 self:Notify()
 return true
end
function ns:ResumeFarmRoute()
 local r=self.route
 if not r then
  if not self:RestoreFarmRoute(self.db.farmResume) then self:Print(L["No saved route progress."]) end
  return
 end
 r.paused=nil
 self:RefreshFarmGuidance()
end
function ns:RejoinFarmRoute()
 local r=self.route
 if not r then return self:Print(L["No active farming route."]) end
 local map,x,y=self.PlayerMapPos()
 if map~=r.mapID or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) then
  return self:Print(L["Return to the route map to rejoin."])
 end
 local dist=self.RouteSolver.yardsFn(map)
 local pos={x=x,y=y}
 local best,idx=math.huge,r.idx
 for i,p in ipairs(r.stops) do
  local d=dist(pos,p)
  if d<best then best,idx=d,i end
 end
 r.idx,r.paused=idx,nil
 self:RefreshFarmGuidance()
end

-- Progress is measured against the current destination, never against elapsed time alone.
function ns:CheckFarmArrival(map,x,y)
 local r=self.route
 if not r or r.paused or map~=r.mapID or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) then return end
 local p=r.stops[r.idx]
 local dist=self.RouteSolver.yardsFn(map)
 local here={x=x,y=y}
 local remaining=dist(p,here)
 local now=GetTime()
 if r.arrivalLock then
  local unlock=(#r.stops==1) and 48 or 12
  if remaining<=35 and dist(here,r.arrivalLock)<unlock then return end
  r.arrivalLock=nil
 end
 if not r.bestDistance or remaining<r.bestDistance-8 then
  r.bestDistance,r.progressAt=remaining,now
  if r.stalled then r.stalled=nil; self:UpdateRouteBar() end
  if r.recoveryMessage and r.recoveryStart and remaining<r.recoveryStart-12 then
   r.recoveryMessage=nil; r.recoveryStart=nil; self:UpdateRouteBar()
  end
 elseif remaining>35 and now-r.progressAt>=45 and not r.stalled then
  r.stalled=true; self:UpdateRouteBar()
  if self.RecoverFarmStop then self:RecoverFarmStop(r) end
 end
 if not self.db.settings.routeAutoAdvance or remaining>35 then return end
 -- Reaching the actual destination always wins over a stale or pending terrain leg.
 if #r.stops==1 then
  r.arrivalLock=here
  if self.farmLeg or r.terrainPath then
   self.farmLeg=nil; r.terrainPath=nil; r.terrainShown=nil; r.terrainStatus="arrived"
   self:RouteWaypoint(true)
  end
  return
 end
 self:RouteStep(1)
 r.arrivalLock=here
end
