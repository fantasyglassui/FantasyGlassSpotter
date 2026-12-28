-- Read models for the spawn browser. Keep map evidence, live markers and
-- group reports separate. No SavedVariables or waypoint writes on preview.
local _,ns=...
local fmt=string.format
local function valid(p)
 return p and ns.ValidCoordinate(p.x) and ns.ValidCoordinate(p.y)
end
local function here(id,map)
 local own=ns.db.mobs[id]
 local data=ns:Bundled(id)
 return map and ((own and own.maps[map]) or (data and data[7][map]))~=nil
end
local function source(e)
 if e.src=="marker" then return "Marker sighting" end
 if e.src=="nameplate" then return "Local sighting" end
 if type(e.src)=="string" and e.src:find("^party:") then return "Group sighting" end
 return "Sighting"
end
local function latest(a,b,map)
 if not b then return true end
 if a.m~=b.m and (a.m==map or b.m==map) then return a.m==map end
 if a.t~=b.t then return a.t>b.t end
 if a.m~=b.m then return a.m<b.m end
 if a.x~=b.x then return a.x<b.x end
 return a.y<b.y
end
local function marker(e)
 return valid(e) and ns.ValidID(e.id) and ns.ValidID(e.m) and type(e.t)=="number"
end
local function title(id,info,event)
 return (info and info.name) or (event and event.name) or ns:NpcName(id) or ("NPC "..id)
end
-- Gather the recent log once per roster, not once per mob. Marker entries
-- can exist without a saved mob, e.g. when recording has been turned off.
function ns:SpawnRoster(mode,filter,raw,pick,pass)
 local db=self.db
 local map=self.PlayerMapPos()
 local q=strtrim(raw or ""):lower()
 if #q>120 or q:find("[|%c]") then return {} end
 local numeric=tonumber(q)
 local out,added,recent,live={},{},{},{}
 local field=db.settings.bundled and self:FieldReady() and self.fieldIndex.rare or {}
 for _,e in ipairs(db.rareLog) do
  if marker(e) and e.t<=self.Now() and not recent[e.id] then recent[e.id]=e end
 end
 for _,e in pairs(self.liveRares) do
  if marker(e) and latest(e,live[e.id],map) then live[e.id]=e end
 end
 local function add(id,direct)
  if added[id] or not self.ValidID(id) then return end
  added[id]=true
  local info=self:MobInfo(id)
  local event=live[id] or recent[id]
  local watched,tracked=db.watchlist[id],db.tracked[id]
  if not (info or event or watched or tracked or field[id]) then return end
  local name=title(id,info,event)
  local rare=(info and self:IsRareClass(info.class)) or field[id] or event~=nil
  local localMap=here(id,map) or (event and event.m==map)
  local text=name:lower()
  if not direct then
   local b=self:Bundled(id)
   if numeric and id~=numeric then return end
   if not numeric and q~="" and not (text:find(q,1,true) or (b and b[1] and b[1]:lower():find(q,1,true))) then return end
   if mode=="rares" then
    if not rare and not watched then return end
    if filter==1 and q=="" and not (localMap or live[id]) then return end
   elseif mode=="tracked" then
    if filter==2 and not localMap or filter==3 and not rare or filter==4 and not watched then return end
   elseif pass and info and not pass(id,info) then return end
  end
  local match=(text==q or id==numeric) and 0 or text:find(q,1,true)==1 and 1 or 2
  local rank=live[id] and 0 or (watched and 1 or tracked and 2 or 3)
  out[#out+1]={id=id,name=name,info=info,rare=not not rare,live=live[id],seen=recent[id],
   localMap=not not localMap,match=match,rank=rank}
 end
 if pick then add(pick,true) end
 if mode=="tracked" then
  for id in pairs(db.tracked) do add(id) end
 elseif mode=="rares" then
  if filter==2 then for id in pairs(db.watchlist) do add(id) end
  elseif filter==3 then for id in pairs(field) do add(id) end
  elseif filter==4 then for id in pairs(recent) do add(id) end
  else
   for id in pairs(live) do add(id) end
   if q~="" then for _,id in ipairs(self:FindMobs(q)) do add(id) end
   elseif map then for _,id in ipairs(self:MobsOnMap(map)) do add(id) end end
   for id in pairs(recent) do add(id) end
   for id in pairs(db.watchlist) do add(id) end
  end
 elseif q~="" then
  for _,id in ipairs(self:FindMobs(q)) do add(id) end
 elseif map then
  for _,id in ipairs(self:MobsOnMap(map)) do add(id) end
 end
 table.sort(out,function(a,b)
  if a.match~=b.match then return a.match<b.match end
  if mode=="rares" and filter==4 and a.seen and b.seen and a.seen.t~=b.seen.t then return a.seen.t>b.seen.t end
  if a.rank~=b.rank then return a.rank<b.rank end
  if a.localMap~=b.localMap then return a.localMap end
  if a.name~=b.name then return a.name<b.name end
  return a.id<b.id
 end)
 return out
end

function ns:SpawnMaps(r,preferred)
 local map=self.PlayerMapPos()
 local pool=self:MapsFor(r.id)
 if r.seen then pool[r.seen.m]=true end
 for _,e in pairs(self.liveRares) do
  if e.id==r.id and marker(e) then pool[e.m]=true end
 end
 local maps={}
 for m in pairs(pool) do maps[#maps+1]=m end
 table.sort(maps)
 local first=preferred and pool[preferred] and preferred or r.live and r.live.m or
  (map and pool[map] and map) or (r.seen and r.seen.m)
 for i,m in ipairs(maps) do if m==first then return maps,i end end
 return maps,1
end
function ns:SpawnPins(r,map)
 local pins={}
 if not map then return pins end
 local pm,px,py=self.PlayerMapPos()
 local w,h=self.MapYards(map)
 local scaled=pm==map and w and h and w>0 and h>0 and self.ValidCoordinate(px) and self.ValidCoordinate(py)
 local function insert(p,label,priority,key)
  if not valid(p) then return end
  pins[#pins+1]={x=p.x,y=p.y,source=label,order=priority,marker=key,t=p.t,n=p.n,
   distance=scaled and math.sqrt(((p.x-px)*w)^2+((p.y-py)*h)^2) or nil}
 end
 for key,e in pairs(self.liveRares) do
  if e.id==r.id and e.m==map and marker(e) then insert(e,"Live marker",0,key) end
 end
 for _,p in ipairs(self:PointsFor(r.id,map)) do
  local label=p.from or p.db and "Database" or p.mine and "Personal" or p.others and "Shared" or "Recorded"
  insert(p,label,2)
 end
 -- Historical reports can be inspected even when there is no database
 -- entry. Never include last-seen positions in a farm circuit.
 if r.seen and r.seen.m==map then insert(r.seen,source(r.seen),1) end
 table.sort(pins,function(a,b)
  if a.order~=b.order then return a.order<b.order end
  if a.distance~=b.distance then return a.distance<b.distance end
  if a.x~=b.x then return a.x<b.x end
  if a.y~=b.y then return a.y<b.y end
  return a.source<b.source
 end)
 return pins
end
function ns:SpawnPointValid(r,map,p)
 if not p or not map then return false end
 if p.marker then
  local e=self.liveRares[p.marker]
  return e and e.id==r.id and e.m==map and e.x==p.x and e.y==p.y
 end
 if p.order==1 then
  for _,e in ipairs(self.db.rareLog) do
   if e.id==r.id then return e.m==map and e.t==p.t and e.x==p.x and e.y==p.y end
  end
 else
  for _,e in ipairs(self:PointsFor(r.id,map)) do
   if e.x==p.x and e.y==p.y then return true end
  end
 end
 return false
end

-- The only countdown is tied to a verified kill at this location and a
-- stable local median. The general mob timer is context, never pin evidence.
function ns:SpawnClock(id,map,p)
 if not p then return {text="No pin selected"} end
 if p.marker then return {text=self:SpawnPointValid({id=id},map,p) and "Live marker" or "Marker expired"} end
 local now=self.Now()
 local k=self:LastKillNear(id,map,p.x,p.y)
 local age=k and now-k.t
 if not age or age<0 or age>86400 then
  local report=self:ReportedKillNear(id,map,p.x,p.y)
  return {text=report and ("Group kill report   "..self.FormatDuration(now-report.t).." ago") or "No recent kill here"}
 end
 local q={age=age,text="Killed here   "..self.FormatDuration(age).." ago"}
 if not k.verified then q.text="Unverified kill record";return q end
 local median,n,spread=self:LocalRespawnEstimate(id,map,p.x,p.y)
 q.n=n
 if not median or n<3 then return q end
 if spread>median*.35 then q.text="Variable timing   /   n="..n;return q end
 q.median=median
 q.left=math.max(0,median-age)
 q.text=q.left>0 and ("Estimate   ~"..self.FormatDuration(q.left).." left") or "Estimate passed   /   Check spawn"
 return q
end
function ns:SpawnSighting(r)
 if not r.seen then return "No rare sightings logged" end
 return source(r.seen).."   /   "..self.FormatDuration(self.Now()-r.seen.t).." ago"
end

-- Build only the requested mob's rows, including player-only drops. The
-- original reverse index is read if present. Do not sort the whole database.
function ns:SpawnDrops(id,skin)
 local rows,seen={},{}
 local ready=self.db.settings.bundled and self:EnsureData()
 local native=ready and (skin and self.foreverSkinning or not skin and self.foreverLoot)
 local function add(item,chance,count)
  if seen[item] or not self.ValidID(item) then return end
  seen[item]=true
  if not skin and ready then
   local rate,_,n=self:DropRate(item,id)
   chance,count=rate,n
  end
  local personal=not skin and self.db.drops and self.db.drops[id]
  if not ready and personal and personal.k and personal.k>0 then
   count=personal.k;chance=((personal.i or {})[item] or 0)/count
  end
  local canPlan=native and self:FieldReady() and native[item] and native[item][id] and self.foreverSpawns[id]
  rows[#rows+1]={item=item,rate=chance,n=count,mode=canPlan and (skin and "Skin" or "Loot") or nil}
 end
 if skin then
  if ready then for _,e in ipairs(self:SkinsOf(id)) do add(e[1],e[2],e[3]) end end
 else
  if ready then
   if self.dropIndex then
    for _,item in ipairs(self.dropIndex[id] or {}) do add(item) end
   else
    for item,it in pairs(self.items or {}) do
     for _,npc in ipairs(it[2]) do if npc==id then add(item);break end end
    end
   end
   for item,mobs in pairs(native or {}) do if mobs[id] then add(item) end end
  end
  for item in pairs((self.db.drops and self.db.drops[id] or {}).i or {}) do add(item) end
 end
 table.sort(rows,function(a,b)
  if a.rate~=b.rate then return (a.rate or -1)>(b.rate or -1) end
  if a.n~=b.n then return (a.n or 0)>(b.n or 0) end
  return a.item<b.item
 end)
 return rows
end
