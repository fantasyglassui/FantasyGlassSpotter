-- Read-only resource summaries. Only expand coordinates for a selected
-- location or an explicit route request. Keep Field finds private.
local _,ns=...
local function usable()
 return ns.db.settings.bundled and ns:EnsureData() and type(ns.nodes)=="table"
end
local function match(s,q) return s and s:lower():find(q,1,true)~=nil end
local function zoneMatch(map,q)
 return tostring(map)==q or match(ns.GetMapName(map),q)
end
local function itemName(id)
 return ns:ItemName(id) or ("Item "..id)
end
local function valid(p) return ns.ValidCoordinate(p.x) and ns.ValidCoordinate(p.y) end
local function sources(name,d)
 local sizes={}
 for m,t in pairs(d[4]) do
  if ns.ValidID(m) and #t>=2 then sizes[m]=math.floor(#t/2) end
 end
 for m,t in pairs((ns.db.nodeSpots or {})[name] or {}) do
  if ns.ValidID(m) and #t>0 then sizes[m]=(sizes[m] or 0)+#t end
 end
 return sizes
end
local function skinRows(rows,q,here,tracked,pm)
 for id in pairs(ns.foreverSkinning) do
  local name=itemName(id)
  local direct=match(name,q) or tostring(id)==q
  local r={key=id,id=id,name=name,skin=true,places={},plan="Skin"}
  for _,v in ipairs(ns:RankFarmSources(id,true)) do
   if (not here or pm==v.map) and (not tracked or ns.db.tracked[v.npc]) and
    (direct or tostring(v.npc)==q or match(ns:NpcName(v.npc),q) or zoneMatch(v.map,q)) then
    if v.map==pm then r.here=true end
    r.places[#r.places+1]=v
   end
  end
  if r.places[1] then rows[#rows+1]=r end
 end
end

function ns:GatherCatalog(kind,query,here,tracked,skillOnly)
 local rows={}
 local pm=self.PlayerMapPos()
 local skill=self:GatherSkill(kind)
 local info={skill=skill,map=pm}
 if not usable() then
  info.reason="Enable bundled data and install the Data addon to browse gathering."
  return rows,info
 end
 if here and not pm then info.reason="Position unavailable. Clear Here to search all zones.";return rows,info end
 local q=self.LibraryText(query)
 if not q then info.reason="Search by name, item link or ID.";return rows,info end
 q=q:lower()
 local ready=self:FieldReady()
 if kind=="skin" then
  if not ready then info.reason="Skinning requires the matching v41 Data addon.";return rows,info end
  skinRows(rows,q,here,tracked,pm)
 else
  local object=ready and self.fieldIndex.objects[tonumber(q)]
  for _,name in ipairs(self:NodeTypes(kind)) do
   local d=self.nodes[name]
   local id=self.ValidID(d[3]) and d[3] or nil
   local need=d[2] or 0
   local locked=skill and need>skill
   if locked and not info.nextRank then info.nextRank,info.nextName=need,name end
   if (not tracked or self:NodeShown(name)) and (not skillOnly or not skill or need>0 and not locked) then
    local direct=match(name,q) or object==name or id and (tostring(id)==q or match(itemName(id),q))
    local r={key=name,name=name,id=id,need=need,locked=locked,places={}}
    if ready and id and self.foreverNodes[name] and next(self.foreverNodes[name]) then r.plan="Gather" end
    for map,count in pairs(sources(name,d)) do
     if (not here or map==pm) and (direct or zoneMatch(map,q)) then
      if pm==map then r.here=true end
      r.places[#r.places+1]={map=map,spots=count}
     end
    end
    if #r.places>0 then
     table.sort(r.places,function(a,b)
      if (a.map==pm)~=(b.map==pm) then return a.map==pm end
      if a.spots~=b.spots then return a.spots>b.spots end
      return a.map<b.map
     end)
     rows[#rows+1]=r
    end
   end
  end
 end
 table.sort(rows,function(a,b)
  if a.here~=b.here then return a.here==true end
  if a.locked~=b.locked then return not a.locked end
  if a.need~=b.need then return a.need<b.need end
  if a.name~=b.name then return a.name<b.name end
  return a.key<b.key
 end)
 return rows,info
end

local function origin(rec)
 if rec.mine and rec.others then return "You + shared" end
 if rec.mine then return "Your record" end
 return rec.others and "Shared record" or "Recorded"
end
local function coord(x,y)
 return math.floor(x*10000+.5)*10001+math.floor(y*10000+.5)
end
function ns:GatherPins(r,v)
 local points={cool=0,native=0,recorded=0}
 if not r or not v or not usable() then return points end
 if r.skin then
  if not self:FieldReady() or not (self.foreverSkinning[r.id] or {})[v.npc] then return points end
  for _,p in ipairs(self:FarmPlanPoints({map=v.map,npcs={v.npc}})) do
   if valid(p) then points[#points+1]={x=p.x,y=p.y,source="v41 spawn"} end
  end
  return points
 end
 local name,m=r.name,v.map
 local index={}
 local native=self:FieldReady() and (self.foreverNodes[name] or {})[m]
 if native then
  for i=1,#native-1,2 do index[coord(native[i]/100,native[i+1]/100)]=true end
 end
 local delay,_,label,samples=self:NodeRespawnEvidence(name)
 points.delay,points.method,points.samples=delay,label,samples
 local now=time()
 for _,p in ipairs(self:NodePoints(name,m)) do
  if valid(p) then
   local source="Database"
   if p.rec then
    source=origin(p.rec);points.recorded=points.recorded+1
   elseif index[coord(p.x,p.y)] then
    source="v41 node";points.native=points.native+1
   end
   local t=self:GatherPickedAt(name,m,p.x,p.y)
   local back=t and t+delay
   local cooling=back and now<back
   if cooling then
    points.cool=points.cool+1;points.nextBack=math.min(back,points.nextBack or back)
   end
   points[#points+1]={x=p.x,y=p.y,source=source,back=back,picked=t,cooling=cooling}
  end
 end
 return points
end

function ns:GatherNearest(points,map)
 local pm,x,y=self.PlayerMapPos()
 if pm~=map or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) then return end
 local dist=self.RouteSolver.yardsFn(map)
 local best,range
 local start,now={x=x,y=y},time()
 for i,p in ipairs(points) do
  if not p.back or now>=p.back then
   local d=dist(start,p)
   if not range or d<range then best,range=i,d end
  end
 end
 return best
end

-- Collect fresh copies for both preview and commit. Tracked spans professions
-- in this zone. Profession is independent of search, tracking and map filters.
local function collect(name,map,mode)
 if not usable() or not ns.nodes[name] or not ns.ValidID(map) then return nil,"Choose a mapped node." end
 local kind=ns.nodes[name][1]
 local skills={herb=ns:GatherSkill("herb"),ore=ns:GatherSkill("ore")}
 local names=mode=="Single" and {name} or ns:NodeTypes(mode=="Profession" and kind or nil)
 local q={points={},included={},cool=0,blocked=0,unknown=false,skills=skills}
 local now=time()
 for _,key in ipairs(names) do
  local d=ns.nodes[key]
  if (mode~="Tracked" or ns:NodeShown(key)) and
   (d[4][map] or ((ns.db.nodeSpots or {})[key] or {})[map]) then
   local rank=skills[d[1]]
   if rank and rank<(d[2] or 0) then
    q.blocked=q.blocked+1
   else
    local before=#q.points
    local delay=ns:NodeRespawn(key)
    for _,p in ipairs(ns:NodePoints(key,map)) do
     if valid(p) then
      local at=ns:GatherPickedAt(key,map,p.x,p.y)
      if at and now<at+delay then q.cool=q.cool+1
      else q.points[#q.points+1]={x=p.x,y=p.y,node=key} end
     end
    end
    if #q.points>before then
     q.included[#q.included+1]=key
     if d[1]~="chest" and (not rank or not d[2] or d[2]<=0) then q.unknown=true end
    end
   end
  end
 end
 if #q.points==0 then
  return nil,q.cool>0 and "Every eligible pin has a pickup timer." or
   q.blocked>0 and "Your skill is too low for these nodes." or "No tracked nodes in this zone."
 end
 return q
end
function ns:GatherRoutePreview(name,map,mode)
 if mode~="Single" and mode~="Tracked" and mode~="Profession" then return nil,"Choose a route type." end
 local q,why=collect(name,map,mode)
 if not q then return nil,why end
 local pm,x,y=self.PlayerMapPos()
 local start=pm==map and self.ValidCoordinate(x) and self.ValidCoordinate(y) and {x=x,y=y}
 local solver=self.RouteSolver
 local w,h=self.MapYards(map)
 local dist=solver.yardsFn(map)
 local stops=solver.solve(solver.cluster(q.points,dist,w,h),dist,start)
 if not self.ValidRouteStops(stops) then return nil,"No usable stops in this zone." end
 local label=mode=="Single" and name or mode=="Tracked" and "Tracked nodes" or self.NODE_KIND_LABEL[self.nodes[name][1]]
 q.length=w and h and solver.loopLength(stops,dist) or nil
 q.def={mapID=map,kind="node",node=q.included,label=label,stops=stops}
 q.mode,q.name,q.map,q.pm=mode,name,map,pm
 q.expires,q.session,q.route=GetTime()+12,self.farmSession,self.route
 q.lap,q.editing=self.lapClock,self.routeEditing
 if q.route then q.serial,q.idx,q.paused=q.route.lapSerial,q.route.idx,q.route.paused end
 return q
end
function ns:UseGatherRoute(q,name,map)
 if not q or not q.def then return false,"Preview a route first." end
 local route=self.route
 if q.expires<=GetTime() or q.name~=name or q.map~=map or q.pm~=self.PlayerMapPos()
  or route~=q.route or q.session~=self.farmSession or self.lapClock~=q.lap or q.editing~=self.routeEditing
  or (route and (q.serial~=route.lapSerial or q.idx~=route.idx or q.paused~=route.paused)) then
  return false,"Route changed or expired. Preview again."
 end
 local fresh=collect(name,map,q.mode)
 local stale="Nodes or skill changed. Preview again."
 if not fresh or #q.points~=#fresh.points or q.skills.herb~=fresh.skills.herb or q.skills.ore~=fresh.skills.ore then
  return false,stale
 end
 for i,p in ipairs(fresh.points) do
  local old=q.points[i]
  if p.node~=old.node or p.x~=old.x or p.y~=old.y then return false,stale end
 end
 if not self:LoadRoute(q.def,true) then return false,"Unable to load this route." end
 return true
end
