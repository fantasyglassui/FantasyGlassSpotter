-- Personal locations approximate the player's position. Never write them to the
-- community layer, shared sightings or the combat respawn table.
local _,ns=...
local L=ns.L
local fmt=string.format
-- page and button names stay English in code; the window translates them where drawn
local _={L["Favorites"],L["Rares"],L["My finds"],L["Data"],L["Watch"],L["Favorite"],L["Remove"],L["Tracker"],L["Start"],L["Details"]}
local function text(s,limit)
 return type(s)=="string" and #s>0 and #s<=limit and not s:find("[|%c]")
end
local function cleanPreset(r)
 if type(r)~="table" or not ns.ValidID(r.map) then return end
 if text(r.node,120) then return {node=r.node,map=r.map,mine=r.mine==true} end
 if type(r.npcs)~="table" or #r.npcs<1 or #r.npcs>5 then return end
 local copy={map=r.map,npcs={},skin=r.skin==true,items={}}
 for i=1,#r.npcs do
  if not ns.ValidID(r.npcs[i]) then return end
  copy.npcs[i]=r.npcs[i]
 end
 for i=1,5 do
  local id=type(r.items)=="table" and r.items[i]
  if ns.ValidID(id) then copy.items[#copy.items+1]=id end
 end
 copy.npc=#copy.npcs==1 and copy.npcs[1] or nil
 return copy
end
function ns:CleanFarmField(p,old)
 p.finds={}; p.presets={}; p.heat=old.heat==true; p.compact=old.compact~=false
 p.lastPack=text(old.lastPack,64) and old.lastPack or nil
 for i=1,512 do
  local q=type(old.finds)=="table" and old.finds[i]
  if type(q)=="table" and text(q.node,120) and self.ValidID(q.map) and self.ValidCoordinate(q.x)
   and self.ValidCoordinate(q.y) and self.FarmUInt(q.at,1e11) and q.at<=time()+60 and self.FarmUInt(q.n,1000000) and q.n>0 then
   local v={map=q.map,node=q.node,x=q.x,y=q.y,at=q.at,n=q.n,gaps={},auto=q.auto==true}
   for j=1,8 do
    local s=type(q.gaps)=="table" and q.gaps[j]
    if self.FarmUInt(s,7200) and s>=60 then v.gaps[#v.gaps+1]=s end
   end
   p.finds[#p.finds+1]=v
  end
 end
 for i=1,24 do
  local f=type(old.presets)=="table" and cleanPreset(old.presets[i])
  if f then p.presets[#p.presets+1]=f end
 end
end
function ns:FieldRemember(name,auto)
 if not self.db.settings.record or self.db.settings.bundled==false then return L["Enable recording and bundled data first."] end
 if not (self.foreverNodes and self.foreverNodes[name]) then return L["Select a supported resource first."] end
 local map,x,y=self.PlayerMapPos()
 if not map or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) then return L["Player position unavailable."] end
 local w,h=self.MapYards(map)
 if not w or not h then return L["Map scale unavailable."] end
 local now=time()
 local list=self:FarmProfile().finds
 local idx,best=nil,25^2
 for i,q in ipairs(list) do
  if q.map==map and q.node==name then
   local d=((q.x-x)*w)^2+((q.y-y)*h)^2
   if d<=best then best=d;idx=i end
  end
 end
 local q
 if idx then
  q=list[idx]
  local gap=now-q.at
  if gap<60 then return L["Already recorded here within one minute."] end
  table.remove(list,idx)
  if gap<=7200 then table.insert(q.gaps,1,gap);q.gaps[9]=nil end
  local n=math.min(q.n,9)
  q.x=(q.x*n+x)/(n+1); q.y=(q.y*n+y)/(n+1)
  q.n=math.min(1000000,q.n+1);q.auto=q.auto or auto==true
 else q={map=map,node=name,x=x,y=y,n=1,gaps={},auto=auto==true} end
 q.at=now; table.insert(list,1,q); list[513]=nil
 self.fieldRecorded=(self.fieldRecorded or 0)+1
 return fmt(L["Recorded %s at %.1f, %.1f. See Field > My finds."],name,x*100,y*100),true
end

-- Older data folders can still provide basic sightings. Only enable the Field
-- tools when all of the community layers needed by this view are available.
local packDigest="89c53a863fd11e65077e584cdfc96ce329d957fa38be2e1554c33ac4c8fd7d2d"
function ns:FieldReady()
 local f=self.fieldIndex
 return type(self.FarmUInt)=="function" and type(f)=="table" and f.version=="44" and f.digest==packDigest
  and type(self.foreverPack)=="table" and self.foreverPack.version==44
  and self.ForeverCommunityDigest==packDigest and self.ForeverGatheringDigest==packDigest
  and self.ForeverContainersDigest==packDigest and type(f.materials)=="table"
  and type(f.rare)=="table" and type(f.objects)=="table"
  and type(self.foreverSpawns)=="table" and type(self.foreverNodes)=="table"
  and type(self.foreverLoot)=="table" and type(self.foreverSkinning)=="table" and type(self.nodes)=="table"
end
local repair=L["Field data unavailable. Enable the matching Data addon and restart WoW."]

-- Require every nonempty slot to resolve to the exact same known GameObject.
function ns:ObserveFieldWindow()
 if not self.db.settings.record or self.db.settings.bundled==false or not self:FieldReady() or not GetLootSourceInfo or not GetNumLootItems then return end
 local n=self.clean(GetNumLootItems())
 if not self.FarmUInt(n,100) or n<1 then return end
 local source
 for i=1,n do
  local guid,_,other=GetLootSourceInfo(i)
  guid=self.clean(guid)
  if type(guid)~="string" or #guid>160 or other~=nil or (source and guid~=source) then return end
  source=guid
 end
 local id=tonumber(source:match("^GameObject%-%d+%-%d+%-%d+%-%d+%-(%d+)%-%x+$") or "")
 if id and self.fieldIndex.objects[id] then
  self:FieldRemember(self.fieldIndex.objects[id],true)
  return true
 end
end

function ns:FieldEstimate(q)
 if #q.gaps<3 then return end
 local a={}
 for i,v in ipairs(q.gaps) do a[i]=v end
 table.sort(a)
 return (a[math.floor((#a+1)/2)]+a[math.ceil((#a+1)/2)])/2
end
function ns:FieldNodeHint(node,map,x,y)
 local w,h=self.MapYards(map)
 if not w or not h then return end
 for _,q in ipairs(self:FarmProfile().finds) do
  if q.node==node and q.map==map and ((x-q.x)*w)^2+((y-q.y)*h)^2<=35^2 then
   local med=self:FieldEstimate(q)
   return med and fmt(L["Your median revisit   %s  (n=%d)"],self.FormatDuration(med),#q.gaps) or
    fmt(L["Personal visits   %d  /  Need 3 intervals"],q.n)
  end
 end
end
function ns:FieldRows(mode,query)
 local rows={}
 if not self:EnsureData() or not self:FieldReady() then return rows end
 local p=self:FarmProfile()
 local current=self.PlayerMapPos()
 local q=query:lower()
 local function add(r,label)
  local zone=self.GetMapName(r.map)
  local hay=label.." "..zone.." "..r.map.." "..(r.npc or "").." "..table.concat(r.items or {}," ")
  if not hay:lower():find(q,1,true) then return end
  r.label=label;r.sub=zone;r.spots=r.mine and r.count or #self:FarmPlanPoints(r)
  if r.spots==0 then return end
  r.metric=fmt(L["%d pins"],r.spots)
  if r.rare then
   r.sub=zone.." / "..r.npc..(self.db.watchlist[r.npc] and L[" / Watching"] or "")
  elseif r.mine then r.sub=zone..L[" / Personal observations"]
  elseif r.slot and r.items and #r.items>0 then r.sub=zone..L[" / Items "]..table.concat(r.items,",") end
  rows[#rows+1]=r
 end
 if mode=="Rares" then
  for id in pairs(self.fieldIndex.rare) do
   for map in pairs(self.foreverSpawns[id] or {}) do
    add({npc=id,npcs={id},map=map,rare=true},self:NpcName(id) or (L["NPC "]..id))
   end
  end
 elseif mode=="My finds" then
  local groups={}
  for _,v in ipairs(p.finds) do
   if self.foreverNodes[v.node] then
    local k=v.node.."/"..v.map
    local row=groups[k] or {node=v.node,mine=true,map=v.map,count=0}
    row.count=row.count+1;groups[k]=row
   end
  end
  for _,row in pairs(groups) do add(row,row.node) end
 else
  for i,v in ipairs(p.presets) do
   local r=cleanPreset(v)
   local valid=r and (r.node and self.foreverNodes[r.node] or r.npcs)
   for _,id in ipairs(r and r.npcs or {}) do if not (self.foreverSpawns[id] or {})[r.map] then valid=false end end
   if valid then
    r.slot=i;r.rare=r.npc and self.fieldIndex.rare[r.npc]
    r.targets=math.max(1,#(r.items or {}));r.coverage=0
    for _,id in ipairs(r.items or {}) do
     local data=r.skin and self.foreverSkinning or self.foreverLoot
     for _,npc in ipairs(r.npcs) do if (data[id] or {})[npc] then r.coverage=r.coverage+1;break end end
    end
    add(r,r.node or (r.npc and (self:NpcName(r.npc) or L["NPC "]..r.npc)) or fmt(L["Combined / %d mobs"],#r.npcs))
   end
  end
 end
 if mode~="Favorites" then table.sort(rows,function(a,b)
  if (a.map==current)~=(b.map==current) then return a.map==current end
  if a.rare and (not not self.db.watchlist[a.npc])~=(not not self.db.watchlist[b.npc]) then return self.db.watchlist[a.npc]==true end
  if a.label~=b.label then return a.label<b.label end
  return a.map<b.map
 end) end
 return rows
end
function ns:SaveFarmFavorite(r)
 if not r then return L["Select a source first."] end
 local saved=cleanPreset(r)
 if not saved then return L["Select a mapped source first."] end
 if saved.items then for _,d in ipairs(r.details or {}) do saved.items[#saved.items+1]=d.item end end
 local function key(t)
  return table.concat({t.map,t.node or "",t.mine and "mine" or "",t.skin and "skin" or "",
    table.concat(t.npcs or {},","),table.concat(t.items or {},",")},"/")
 end
 local list=self:FarmProfile().presets
 for i,t in ipairs(list) do
  if key(t)==key(saved) then table.remove(list,i);break end
 end
 if #list>=24 then return L["Remove a favorite first. Each character has 24 slots."] end
 table.insert(list,1,saved)
 return L["Saved to Field > Favorites."]
end

-- Only immutable community positions are counted for the pack review.
function ns:FieldCheck(inspectOnly)
 if not self:EnsureData() or not self:FieldReady() then return end
 if not inspectOnly and self.fieldAudit and self.fieldAudit.digest==self.fieldIndex.digest then return self.fieldAudit end
 local a={objects=0,mapped=0,loot=0,skins=0,digest=self.fieldIndex.digest,duplicates=0,flags=0,nodes=0,mobs=0,rare=0,fish=0,chest=0}
 local function count(flat,field)
  local seen={}
  for i=1,#flat,2 do
   local x,y=flat[i],flat[i+1]
   if type(x)~="number" or type(y)~="number" or not ns.ValidCoordinate(x/100) or not ns.ValidCoordinate(y/100)
     or (x==0 and y==0) or (x==100 and y==100) then a.flags=a.flags+1
   else
    local k=x.."/"..y
    if seen[k] then a.duplicates=a.duplicates+1 else seen[k]=true;a[field]=a[field]+1 end
   end
  end
 end
 local function layers(t)
  if type(t)=="table" and next(t) then return t end
  a.flags=a.flags+1
  return {}
 end
 -- rows and spawns from players' records (ns.playerLayer) aren't part of the pack
 local layer=self.playerLayer or {loot={},skins={},spawns={}}
 for npc,maps in pairs(self.foreverSpawns) do
  if not layer.spawns[npc] then
  a.mapped=a.mapped+1
  if not self.ValidID(npc) then a.flags=a.flags+1 end
  for map,v in pairs(layers(maps)) do
   if not self.ValidID(map) then a.flags=a.flags+1 end
   count(layers(v),"mobs")
  end
  end
 end
 for field,source in pairs({loot=self.foreverLoot,skins=self.foreverSkinning}) do
  for id,rows in pairs(source) do
   local mine=layer[field][id]
   local pack=0
   for npc in pairs(type(rows)=="table" and rows or {}) do if not (mine and mine[npc]) then pack=pack+1 end end
   -- an item only players recorded is skipped whole; an empty pack entry is still flagged
   for npc,r in pairs((pack>0 or not mine) and layers(rows) or {}) do
    if not (mine and mine[npc]) then
    a[field]=a[field]+1
    if not self.ValidID(id) or not self.foreverSpawns[npc] or type(r)~="table" or
     not self.FarmUInt(r[2],1e12) or r[2]<1 or not self.FarmUInt(r[1],r[2]) or
     not self.FarmUInt(r[3],1e15) or r[3]<r[1] then a.flags=a.flags+1 end
    end
   end
  end
 end
 for name,maps in pairs(self.foreverNodes) do
  local kind=type(self.nodes[name])=="table" and self.nodes[name][1]
  if not kind then a.flags=a.flags+1 end
  for map,flat in pairs(layers(maps)) do
   if not self.ValidID(map) then a.flags=a.flags+1 end
   local v=layers(flat)
   count(v,"nodes")
   if kind=="fish" or kind=="chest" then a[kind]=a[kind]+math.floor(#v/2) end
  end
 end
 for id,name in pairs(self.fieldIndex.objects) do
  a.objects=a.objects+1
  if not self.ValidID(id) or type(name)~="string" or not self.foreverNodes[name] then a.flags=a.flags+1 end
 end
 for id in pairs(self.fieldIndex.rare) do
  a.rare=a.rare+1
  if not self.foreverSpawns[id] then a.flags=a.flags+1 end
 end
 a.materials=0
 for id,item in pairs(self.fieldIndex.materials) do
  local node=self.nodes[self.fieldIndex.objects[id]]
  if not node or not self.ValidID(item) or node[3]~=item then a.flags=a.flags+1 end
  a.materials=a.materials+1
 end
 -- Version and per-layer stamps were checked by FieldReady. Verify content as well.
 a.complete=a.mapped==1327 and a.mobs==9038 and a.loot==5064 and a.skins==557
  and a.objects==55 and a.materials==47 and a.nodes==1192 and a.chest==77 and a.rare==29 and a.fish==0
  and a.flags==0 and a.duplicates==0
 if inspectOnly then return a end
 local p=self:FarmProfile()
 a.changed=p.lastPack and p.lastPack~=a.digest
 p.lastPack=a.digest
 self.fieldAudit=a
 return a
end

function ns:MakeFieldView(ui)
 local field=ui:view("Field")
 local filter=field:box(L["Name, zone or ID"],0,158,80)
 local page,buttons="Favorites",{}
 function field.current()return page end
 function field:enter(section)
  if page~=section then filter:SetText("") end
  page=section
 end
 local function describe(r)
  local info={}
  local pts=ns:FarmPlanPoints(r)
  if r.mine then
   info[1]=L["Personal player positions"]
   info[2]=L["Median gaps are revisit hints."]
   table.sort(pts,function(a,b)return a.at>b.at end)
   for i=1,math.min(5,#pts) do
    local q=pts[i]
    local gap=ns:FieldEstimate(q)
    info[i+2]=fmt("%.1f, %.1f   %s   %s",q.x*100,q.y*100,q.auto and L["Loot"] or L["Mark"],
     gap and ("~"..ns.FormatDuration(gap)) or fmt(L["%d visits"],q.n))
   end
  elseif r.rare then
   local close=ns:FarmLocalComparison(r.npc,r.map)
   info[1]=ns.db.watchlist[r.npc] and L["On watchlist"] or L["Rare farming source"]
   info[2]=close and fmt(L["%d personal clusters nearby"],close) or L["Map scale unavailable"]
   local hit
   for _,v in ipairs(ns.db.rareLog) do
    if v.id==r.npc and v.m==r.map and (v.src=="marker" or v.src=="nameplate") then hit=v;break end
   end
   info[3]=hit and fmt(L["Last seen here %s ago"],ns.FormatDuration(ns.Now()-hit.t)) or L["No recent local sighting"]
   local est,n=ns:RespawnEstimate(r.npc)
   info[4]=est and n>=3 and fmt(L["Respawn hint   ~%s / n=%d"],ns.FormatDuration(est),n) or L["Sparse respawn evidence"]
   for _,point in ipairs(pts) do
    local k=ns.LastKillNear and ns:LastKillNear(r.npc,r.map,point.x,point.y)
    if k and k.verified then
     local seconds,count,spread=ns:LocalRespawnEstimate(r.npc,r.map,point.x,point.y)
     if seconds and count>=3 then
      info[4]=spread>seconds*.35 and L["Variable local timing"] or fmt(L["Local median   %s / n=%d"],ns.FormatDuration(seconds),count)
      break
     end
    end
   end
   info[5]=L["Route follows community pins."]
   info[6]=L["Check availability in game."]
  else
   info[1]=r.node and L["Community resource"] or (r.skin and L["Skinning preset"] or L["Loot preset"])
   info[2]=fmt(L["%s on this map"],r.metric)
   info[3]=L["Quick start begins a new run."]
   info[4]=L["Running sessions are preserved."]
  end
  info[8]=ns:FarmProfile().heat and L["Density   /   warmer = more pins"] or L["Pins show recorded locations."]
  ui:detail(r.label,r.sub,info,r.map,pts)
 end
 local function start(r)
  if #ns:FarmPlanPoints(r)==0 then return ui:message(L["No current points. Choose another location."]) end
  ns:RouteForFarmPlan(r)
  if not ns.farmSession then ns:FarmCommand("start") end
  ui.updateHeader()
  ui:message(L["Route and session active. See Review for results."])
 end
 local ops={}
 local function op(label,x,w,fn)
  ops[label]=field:button(label,x,w,fn,true)
 end
 local function selection()return ui.rows[ui.selected]end
 op("Community",0,165,function() ui:go("Group","Community") end)
 op("Watch",0,79,function()
  local r=selection()
  if r and r.rare then ns:ToggleWatch(r.npc); field:refresh() end
 end)
 op("Favorite",85,87,function() ui:message(ns:SaveFarmFavorite(selection())) end)
 op("Inspect",178,82,function()
  local r=selection()
  if r and r.rare then ns:OpenSpawnBook("rares",r.npc,r.map) end
 end)
 op("Remove",0,92,function()
  local r=selection()
  if r and r.slot then table.remove(ns:FarmProfile().presets,r.slot);field:refresh() end
 end)
 op("Tracker",100,99,function()
  local p=ns:FarmProfile();p.compact=not p.compact
  ns:RefreshFarmTracker();field:refresh()
 end)
 function field:refresh()
  self.pending=nil
  for title,b in pairs(buttons) do b:SetSelected(page==title) end
  ops.Community:SetShown(page=="Data")
  ops.Watch:SetShown(page=="Rares")
  ops.Inspect:SetShown(page=="Rares")
  ops.Favorite:SetShown(page=="Rares" or page=="My finds")
  ops.Remove:SetShown(page=="Favorites")
  ops.Tracker:SetShown(page=="Favorites")
  ops.Tracker:SetSelected(ns:FarmProfile().compact)
  filter:SetShown(page~="Data")
  if page=="Data" then
   local a=ns:FieldCheck()
   if not a then return ui:empty(repair) end
   local rows={{label=L["Community pack v"]..ns.fieldIndex.version,sub=not a.complete and L["Unexpected data counts or ID"] or a.changed and L["Changed since your last check"] or L["Installed database"],
    metric=fmt(L["%d pins"],a.mobs)},{label=L["Gathering and treasure"],sub=fmt(L["%d chest locations / %d fishing pools"],a.chest,a.fish),metric=fmt(L["%d pins"],a.nodes)},
    {label=L["Position checks"],sub=fmt(L["%d duplicates / %d data flags"],a.duplicates,a.flags),metric=fmt(L["%d rares"],a.rare)}}
   local function detail(r)
    ui:detail(r.label,r.sub,{L["Database ID   "]..a.digest:sub(1,12),fmt(L["%d positions for %d mobs"],a.mobs,a.mapped),fmt(L["%d gathering points / %d chests"],a.nodes-a.chest,a.chest),
     fmt(L["%d mapped rare mobs"],a.rare),fmt(L["%d loot / %d skinning links"],a.loot,a.skins),fmt(L["%d gathering IDs matched to items"],a.materials),
     a.fish==0 and L["No verified fishing pools."] or fmt(L["%d observed pool positions"],a.fish),fmt(L["%d flags / %d duplicates"],a.flags,a.duplicates)})
   end
   return ui:list(rows,L["Checks cover installed observations. Use /fgs diag for event counts."],"Details",detail,detail)
  end
  local rows=ns:FieldRows(page,filter:GetText())
  if not ns:FieldReady() then return ui:empty(repair) end
  local hint=page=="Favorites" and L["Save sources from Planner, Gather or Rares."] or page=="My finds" and
   L["Gather in a session or choose Mark here in Gather."] or L["Choose Watch to change rare alerts."]
  ui:list(rows,#rows==0 and hint or L["Start opens a route and keeps any active session."],"Start",start,describe)
 end
 for i,k in ipairs({"Favorites","Rares","My finds","Data"}) do
  local title=k
  buttons[k]=field:button(k,164+(i-1)*88,82,function() page=title; filter:SetText(""); field:refresh() end)
 end
 filter:HookScript("OnTextChanged",function()
  field.pending=.16;ui:empty(L["Filtering locations..."])
 end)
 function field:update(dt)
  if not self.pending then return end
  self.pending=self.pending-dt
  if self.pending<=0 then self:refresh() end
 end
 filter:SetScript("OnEnterPressed",function()filter:ClearFocus();field:refresh()end)
end
