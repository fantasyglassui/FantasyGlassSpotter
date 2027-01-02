-- The library joins read-only farming records by item and method. Never
-- interpret a legacy drop list as measured yield or as a Coach source.
local _,ns=...
local fmt=string.format
local function mapName(id) return ns.GetMapName(id) or ("Map "..id) end
local function normalize(s)
 return (s or ""):lower():gsub("[%s%p]+"," "):match("^%s*(.-)%s*$")
end
function ns.LibraryText(raw)
 local text=strtrim(type(raw)=="string" and raw or "")
 local link=text:match("|Hitem:(%d+)")
 if link and ns.ValidID(tonumber(link)) then return link end
 if #text>160 or text:find("[|%c]") then return nil end
 return text
end
local function before(a,b)
 if a.name~=b.name then return a.name<b.name end
 if a.kind~=b.kind then return a.kind<b.kind end
 return a.id<b.id
end
local function entry(kind,id,name,alias,extra)
 local key=normalize(name)
 local other=alias and alias~=name and normalize(alias)
 return {kind=kind,id=id,name=name,key=key,alias=other~=key and other or nil,extra=extra and normalize(extra)}
end
local function itemName(id)
 -- Use installed names. Requesting every missing name from the client on
 -- every keystroke is expensive and can cause an item event feedback loop.
 local it=ns.items and ns.items[id]
 local name=(ns.itemNames and ns.itemNames[id]) or (it and it[1]) or
  (ns.foreverItemNames and ns.foreverItemNames[id])
 if not name and C_Item and C_Item.GetItemNameByID then
  local ok,v=pcall(C_Item.GetItemNameByID,id)
  if ok and type(v)=="string" and v~="" then name=v end
 end
 return name or ("Item "..id)
end
local function catalog(ready)
 local c={materials={},mobs={},areas={},ready=ready,pack=ns.bundled,field=ns.fieldIndex}
 local zones=c.areas
 local function addDrop(kind,id,list)
  local it=ns.items and ns.items[id]
  local r=entry(kind,id,itemName(id),it and it[1])
  r.count=0
  if list then
   local maps={}
   for npc,v in pairs(list) do
    if v[2]>0 and v[1]>=0 and v[1]<=v[2] then
     local found=false
     for map,flat in pairs(ns.foreverSpawns[npc] or {}) do
      if #flat>=2 then
       found=true;maps[map]=true;zones[map]=true
      end
     end
     if found then r.count=r.count+1 end
    end
   end
   if r.count>0 then r.maps=maps;r.plan=kind end
  end
  if not r.plan then
   if kind=="Skin" or not it or #it[2]==0 then return end
   r.reference=true;r.count=#it[2]
  end
  c.materials[#c.materials+1]=r
 end
 for id in pairs(ns.items or {}) do addDrop("Loot",id,ready and ns.foreverLoot[id]) end
 if ready then
  for id,list in pairs(ns.foreverLoot) do
   if not (ns.items and ns.items[id]) then addDrop("Loot",id,list) end
  end
  for id,list in pairs(ns.foreverSkinning) do addDrop("Skin",id,list) end
 end
 for name,d in pairs(ns.nodes or {}) do
  local id=ns.ValidID(d[3]) and d[3] or nil
  local r=entry("Gather",id or 0,name,id and itemName(id),d[1]=="herb" and "herb herbs herbalism" or
   d[1]=="ore" and "ore mining" or "chest chests treasure")
  r.node,r.family,r.maps=name,d[1],d[4]
  if id and ready and ns.foreverNodes[name] and next(ns.foreverNodes[name]) then r.plan="Gather" end
  c.materials[#c.materials+1]=r
  for map in pairs(r.maps) do zones[map]=true end
 end
 for id,b in pairs(ns.bundled) do
  local r={kind="Mobs",id=id,name=ns:NpcName(id) or ("NPC "..id),maps=b[7]}
  c.mobs[#c.mobs+1]=r
  for map in pairs(r.maps) do zones[map]=true end
 end
 table.sort(c.materials,before)
 -- Normalized mob names are only needed for free-text mob searches.
 return c
end
local function matches(r,q,words,id,object)
 if id then
  if r.id==id or (object and r.node==object) then return 1 end
  return
 end
 if q=="" then return 1 end
 if r.key==q or r.alias==q then return 1 end
 if r.key:find(q,1,true)==1 or (r.alias and r.alias:find(q,1,true)==1) then return 2 end
 for _,word in ipairs(words) do
  if not (r.key:find(word,1,true) or (r.alias and r.alias:find(word,1,true)) or
    (r.extra and r.extra:find(word,1,true))) then return end
 end
 return 3
end
local function locations(r,scope)
 if not scope then return true end
 if r.maps and r.maps[scope] then return true end
 if r.node then
  local seen=ns.db.nodeSpots and ns.db.nodeSpots[r.node]
  return seen and seen[scope] and #seen[scope]>0
 end
end

-- Keep names and map membership while the window is open. Personal records
-- overlay this index without changing it. No point expansion until selection.
function ns:LibrarySearch(raw,kind,scope,pass)
 local text=self.LibraryText(raw)
 if not text then return {},"Use a name, an item link or a numeric ID." end
 local q=normalize(text)
 if q=="" and text~="" then return {},"Enter letters or an ID." end
 local words={}
 for w in q:gmatch("%S+") do words[#words+1]=w end
 local id=text:match("^%d+$") and tonumber(text)
 if id and not self.ValidID(id) then return {},"Enter a positive item, object, mob or map ID." end
 local enabled=self.db.settings.bundled and self:EnsureData()
 local ready=enabled and self:FieldReady()
 local c=self.libraryIndex
 if not enabled then c=nil;self.libraryIndex=nil
 elseif not c or c.pack~=self.bundled or c.field~=self.fieldIndex or c.ready~=ready then
  c=catalog(ready);self.libraryIndex=c
 end
 local object=ready and id and self.fieldIndex.objects[id]
 local here=self.PlayerMapPos()
 local groups={}
 local function add(r,rank,localMap)
  local tier=r.reference and 6 or r.kind=="Mobs" and (self.db.tracked[r.id] and 1 or 5)
   or r.kind=="Zones" and 4 or r.kind=="Gather" and 2 or 3
  local score=(rank-1)*20+tier+((scope or localMap) and 0 or 8)
  local g=groups[score]
  if not g then g={};groups[score]=g end
  g[#g+1]=r
 end
 if c and kind~="Mobs" and kind~="Zones" then
  for _,r in ipairs(c.materials) do
   if (kind=="All" or kind=="Materials" or r.kind==kind) and locations(r,scope) then
    local rank=matches(r,q,words,id,object)
    if rank then add(r,rank,here and locations(r,here)) end
   end
  end
 end
 if kind=="All" or kind=="Mobs" then
  local function mob(r,own)
   local maps=own and own.maps
   if scope and not ((maps and maps[scope]) or (r.maps and r.maps[scope])) then return end
   if not r.key and q~="" and not id then
    r.key=normalize(r.name)
    local alias=c.pack[r.id][1]
    if alias and alias~=r.name then r.alias=normalize(alias) end
   end
   local rank=matches(r,q,words,id)
   if not rank then return end
   if pass then
    local f=self.db.settings.filters
    local info=(f.level or f.rare or f.elite) and self:MobInfo(r.id)
    if not pass(r.id,info) then return end
   end
   add(r,rank,here and ((maps and maps[here]) or (r.maps and r.maps[here])))
  end
  if c then
   for _,r in ipairs(c.mobs) do if not self.db.mobs[r.id] then mob(r) end end
  end
  for npc,v in pairs(self.db.mobs) do
   local b=c and c.pack[npc]
   local name=v.name or self:NpcName(npc) or ("NPC "..npc)
   local r=entry("Mobs",npc,name,b and b[1],self:NpcName(npc))
   r.maps=b and b[7]
   mob(r,v)
  end
 end
 if kind=="All" or kind=="Zones" then
  local seen={}
  local function zone(map)
   if seen[map] or (scope and map~=scope) then return end
   seen[map]=true
   local r=entry("Zones",map,mapName(map))
   local rank=matches(r,q,words,id)
   if rank then add(r,rank,here==map) end
  end
  if c then for map in pairs(c.areas) do zone(map) end end
  for _,v in pairs(self.db.mobs) do for map in pairs(v.maps) do zone(map) end end
  if c then
   for name,maps in pairs(self.db.nodeSpots or {}) do
    if self.nodes[name] then for map in pairs(maps) do zone(map) end end
   end
  end
 end
 local out={}
 for i=1,54 do
  local g=groups[i]
  if g then
   if g[1].kind=="Zones" or g[1].kind=="Mobs" then table.sort(g,before) end
   for _,r in ipairs(g) do out[#out+1]=r end
  end
 end
 local hint
 if not enabled then hint="Personal sightings only. Check bundled data and the Data addon."
 elseif not ready then hint="Community index unavailable. Planning requires matching v44 data."
 elseif #out==0 then hint=scope and "Clear the zone filter to search everywhere." or "Try another name, category or ID. Mob filters apply." end
 return out,hint
end

local function pushMaps(out,maps,scope)
 for map in pairs(maps) do
  if not scope or scope==map then out[#out+1]={map=map} end
 end
end
function ns:LibrarySources(r,scope)
 local list={}
 if not r or r.reference then return list end
 if r.kind=="Mobs" then pushMaps(list,self:MapsFor(r.id),scope)
 elseif r.kind=="Zones" then list[1]={map=r.id}
 elseif r.node then
  local maps={}
  for map in pairs(r.maps) do maps[map]=true end
  for map in pairs((self.db.nodeSpots or {})[r.node] or {}) do maps[map]=true end
  pushMaps(list,maps,scope)
  for _,v in ipairs(list) do
   v.spots=self:NodeCount(r.node,v.map)+#(((self.db.nodeSpots or {})[r.node] or {})[v.map] or {})
  end
 elseif self:FieldReady() then
  for _,v in ipairs(self:RankFarmSources(r.id,r.kind=="Skin")) do
   if not scope or scope==v.map then list[#list+1]=v end
  end
 end
 local here=self.PlayerMapPos()
 table.sort(list,function(a,b)
  if (a.map==here)~=(b.map==here) then return a.map==here end
  if a.score and a.score~=b.score then return a.score>b.score end
  if a.samples and a.samples~=b.samples then return a.samples>b.samples end
  if a.spots and a.spots~=b.spots then return a.spots>b.spots end
  if a.map~=b.map then return a.map<b.map end
  return (a.npc or 0)<(b.npc or 0)
 end)
 return list
end

function ns:LibraryPoints(r,source)
 if not source or r.kind=="Zones" then return {} end
 if r.node then return self:NodePoints(r.node,source.map) end
 if r.kind=="Mobs" then return self:PointsFor(r.id,source.map) end
 return self:FarmPlanPoints({map=source.map,npcs={source.npc}})
end
function ns:LibraryZoneStats(map)
 local c=self.libraryIndex
 local loot,skin,nodes,mobs=0,0,0,0
 if c then
  for _,r in ipairs(c.materials) do
   if locations(r,map) then
    if r.node then nodes=nodes+1 elseif r.kind=="Skin" then skin=skin+1 else loot=loot+1 end
   end
  end
  for _,r in ipairs(c.mobs) do if r.maps[map] then mobs=mobs+1 end end
 end
 for id,v in pairs(self.db.mobs) do
  if v.maps[map] and not (c and c.pack[id] and c.pack[id][7][map]) then mobs=mobs+1 end
 end
 return fmt("%d loot  /  %d skin  /  %d nodes  /  %d mobs",loot,skin,nodes,mobs)
end
