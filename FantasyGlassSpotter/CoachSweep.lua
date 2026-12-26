-- A short visit to one mapped source per remaining target. This search runs
-- only on preview and confirmation. No new player history or timers.
local _,ns=...
local fmt=string.format
local function sq(a,b) return (a.u-b.u)^2+(a.v-b.v)^2 end
local function byKey(a,b) return a.key<b.key end

-- Start from the player's position and up to 24 pins for the least
-- represented material. Try a compact group and a chain of nearby stops.
-- Each new pin must cover a missing material, so a set has at most five.
function ns:CoachSweepSets(pins,ids,player)
 local pools={}
 for _,id in ipairs(ids) do pools[id]={} end
 for _,p in ipairs(pins) do
  for id in pairs(p.ids) do
   local pool=pools[id]
   pool[#pool+1]=p
  end
 end
 local rare=pools[ids[1]]
 for _,id in ipairs(ids) do
  if #pools[id]<#rare then rare=pools[id] end
 end
 if #rare==0 then return {} end
 local sets,seen={},{}
 local function build(anchor,chain)
  local chosen,counts={},{}
  local remaining=#ids
  while remaining>0 do
   local best,score
   for _,id in ipairs(ids) do
    if not counts[id] then
     for _,p in ipairs(pools[id]) do
      local d=sq(anchor,p)
      if not best or d<score or (d==score and p.key<best.key) then best,score=p,d end
     end
    end
   end
   chosen[#chosen+1]=best
   for id in pairs(best.ids) do
    if not counts[id] then remaining=remaining-1 end
    counts[id]=(counts[id] or 0)+1
   end
   if chain then anchor=best end
  end
  -- A later multi-drop source may make a previous pin redundant.
  for i=#chosen,1,-1 do
   local p=chosen[i]
   local needed=false
   for id in pairs(p.ids) do if counts[id]==1 then needed=true end end
   if not needed then
    for id in pairs(p.ids) do counts[id]=counts[id]-1 end
    table.remove(chosen,i)
   end
  end
  table.sort(chosen,byKey)
  local key={}
  for i,p in ipairs(chosen) do key[i]=p.key end
  key=table.concat(key,",")
  if not seen[key] then seen[key]=true;sets[#sets+1]=chosen end
 end
 local function visit(anchor)
  build(anchor,false)
  if #ids>2 then build(anchor,true) end
 end
 if player then visit(player) end
 local n=math.min(24,#rare)
 for i=1,n do visit(rare[1+math.floor((i-1)*(#rare-1)/math.max(1,n-1))]) end
 return sets
end

-- Preview uses the route engine's clustering, ordering and initial adaptive
-- adjustment on private tables. The return trip belongs only to a full lap.
function ns:MeasureCoachSweep(r,pins,player,w,h,speed)
 local solver=self.RouteSolver
 local distance=solver.yardsFn(r.map)
 local members={}
 local stops=solver.cluster(r.points,distance,w,h,members)
 stops=solver.solve(stops,distance,player)
 local route={mapID=r.map,stops=stops,idx=1,npc=r.npc}
 if self.AdaptFarmStop then self:AdaptFarmStop(route,"auto") end
 stops=route.stops
 local order,legs={},{}
 local yards,travel,graph,learned=0,0,0,0
 for i,p in ipairs(stops) do
  order[i]=fmt("%.8f,%.8f",p.x,p.y)
  if i>1 then
   local a=stops[i-1]
   local seconds,d,kind=self:TravelEdge(r.map,a,p,distance(a,p))
   yards=yards+d;travel=travel+seconds
   if kind=="Learned" then learned=learned+1 elseif kind=="Terrain" then graph=graph+1 end
  end
  local names,materials={},{}
  for _,j in ipairs(members[p]) do
   for id in pairs(pins[j].ids) do materials[id]=true end
   for k in pairs(pins[j].sources) do names[k]=true end
  end
  local sources,targets={},{}
  for k in pairs(names) do sources[#sources+1]=k end
  table.sort(sources)
  for _,id in ipairs(r.ids) do if materials[id] then targets[#targets+1]=id end end
  legs[i]={sources=sources,ids=targets}
 end
 stops.sweep=true
 r.preview,r.legs,r.order=stops,legs,table.concat(order,"/")
 r.walk=travel
 r.lap=travel+self:TravelEdge(r.map,stops[#stops],stops[1],distance(stops[#stops],stops[1]))
 r.legBasis=learned>0 and (learned==#stops-1 and "Learned" or "Mixed") or
  graph>0 and (graph==#stops-1 and "Terrain" or "Mixed") or "Direct"
 if player then
  local approach=distance(player,stops[1])
  r.travel,r.cost,r.tripType=approach/speed,approach*r.unitCost/1000,"Direct"
 end
 if r.travel then r.firstPass=r.travel+r.walk end
 local start=stops[1]
 r.title=fmt("Sweep   /   %d stop%s",#stops,#stops==1 and "" or "s")
 r.label=fmt("%s   /   %d stop%s",self.GetMapName(r.map) or ("Map "..r.map),#stops,#stops==1 and "" or "s")
 r.sub=fmt("Start %.1f, %.1f   /   %.1f min per lap",100*start.x,100*start.y,r.lap/60)
 if #stops==1 then r.sub=fmt("Single stop   /   %.1f, %.1f",100*start.x,100*start.y) end
 r.metric=r.firstPass and fmt("~%.1f min",r.firstPass/60) or "Trip unknown"
 local info={r.firstPass and fmt("To last stop   %s travel",r.metric) or "Travel to first stop unknown"}
 if r.firstPass and r.tripType~="Direct" then info[1]=fmt("%s   /   %s to last stop",r.tripType,r.metric) end
 for i,p in ipairs(stops) do
  local k=legs[i].sources[1]
  local name=r.nodes and k or self:NpcName(k) or ("NPC "..k)
  info[#info+1]=fmt("%d. %.1f, %.1f   %s",i,p.x*100,p.y*100,name)
 end
 info[#info+1]=fmt("%s   %.0f yd   /   %.1f min",r.legBasis,yards,r.walk/60)
 info[#info+1]="Hover for sources and items."
 r.info=info
end

function ns:RankCoachSweeps(rows)
 table.sort(rows,function(a,b)
  if (a.firstPass==nil)~=(b.firstPass==nil) then return a.firstPass~=nil end
  local t,u=a.firstPass or a.walk,b.firstPass or b.walk
  if t~=u then return t<u end
  if a.lap~=b.lap then return a.lap<b.lap end
  if #a.preview~=#b.preview then return #a.preview<#b.preview end
  return a.key<b.key
 end)
 for i=#rows,4,-1 do rows[i]=nil end
end
