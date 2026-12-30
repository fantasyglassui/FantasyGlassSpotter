-- Preview on copied coordinates. A moving vignette, group report or log
-- entry can be inspected without turning it into a permanent route stop.
local _,ns=...
local function collect(id,map,mode)
 local ids,points={},{}
 local function copy(x,y)
  if ns.ValidCoordinate(x) and ns.ValidCoordinate(y) then points[#points+1]={x=x,y=y} end
 end
 if mode=="Watched" then
  if not ns.db.settings.bundled or not ns:FieldReady() then return nil,"Enable matching community data for this circuit." end
  for npc in pairs(ns.fieldIndex.rare) do
   local flat=(ns.foreverSpawns[npc] or {})[map]
   if ns.db.watchlist[npc] and flat and #flat>=2 then ids[#ids+1]=npc end
  end
  table.sort(ids)
  for _,npc in ipairs(ids) do
   local flat=ns.foreverSpawns[npc][map]
   for i=1,#flat-1,2 do copy(flat[i]/100,flat[i+1]/100) end
  end
  if #ids==0 then return nil,"Watch a v41 rare in this zone to preview a circuit." end
 else
  ids[1]=id
  for _,p in ipairs(ns:PointsFor(id,map)) do copy(p.x,p.y) end
 end
 if #points==0 then return nil,"No saved spawn positions on this map." end
 return points,table.concat(ids,","),#ids
end
function ns:SpawnRoutePreview(r,map,mode)
 if not r or not self.ValidID(map) then return nil,"Select a mapped zone." end
 local points,key,count=collect(r.id,map,mode)
 if not points then return nil,key end
 local solver=self.RouteSolver
 local w,h=self.MapYards(map)
 local dist=solver.yardsFn(map)
 local pm,px,py=self.PlayerMapPos()
 local start=pm==map and self.ValidCoordinate(px) and self.ValidCoordinate(py) and {x=px,y=py} or nil
 local stops=solver.solve(solver.cluster(points,dist,w,h),dist,start)
 local length=solver.loopLength(stops,dist)
 if mode=="Area" and length>2500 then
  local area=solver.bestArea(stops,dist,start)
  if #area>=3 and #area<#stops then
   stops=solver.solve(area,dist,start)
   length=solver.loopLength(stops,dist)
  end
 end
 if not self.ValidRouteStops(stops) then return nil,"No usable stops in this zone." end
 local route=self.route
 local label=mode=="Watched" and ("Watched rares / "..self.GetMapName(map)) or r.name
 local def={mapID=map,kind="mob",stops=stops,label=label}
 if mode~="Watched" then def.npc=r.id;def.respawn=self:RespawnEstimate(r.id) end
 return {def=def,mode=mode,length=w and h and length or nil,ids=key,count=count,
  map=map,id=r.id,points=points,expires=GetTime()+12,session=self.farmSession,playerMap=pm,
  route=route,serial=route and route.lapSerial,idx=route and route.idx,paused=route and route.paused,
  lap=self.lapClock,editing=self.routeEditing,bundled=self.db.settings.bundled}
end
function ns:UseSpawnRoute(q,id,map)
 if not q then return false,"Preview a route first." end
 local route=self.route
 if GetTime()>q.expires or q.id~=id or q.map~=map or self.PlayerMapPos()~=q.playerMap or
  self.db.settings.bundled~=q.bundled or self.farmSession~=q.session or route~=q.route or
  self.lapClock~=q.lap or self.routeEditing~=q.editing or
  (route and (q.serial~=route.lapSerial or q.idx~=route.idx or q.paused~=route.paused)) then
  return false,"Preview expired or route changed. Preview again."
 end
 local pts,key=collect(id,map,q.mode)
 local stale="Spawn positions or watchlist changed. Preview again."
 if not pts or key~=q.ids or #pts~=#q.points then return false,stale end
 for i,p in ipairs(pts) do
  if p.x~=q.points[i].x or p.y~=q.points[i].y then return false,stale end
 end
 if not self:LoadRoute(q.def,true) then return false,"Could not load this route." end
 return true
end
