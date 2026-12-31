-- Build suggestions on request only. Distances are straight lines to recorded sites.
local _,ns=...
local fmt=string.format
local function label(id)return ns:ItemName(id) or "Item "..id end
local function name(m)return ns.GetMapName(m) or "Unknown zone" end
local function enabled()
 return ns.db.settings.bundled and ns:EnsureData() and ns:FieldReady()
end
local function matches(g)
 for _,item in ipairs(ns:QuickMaterials(tostring(g.id))) do
  if item.id==g.id and (not item.node or ns:CanGather(item.node)) then
   local r=ns:QuickLocations(item)[1]
   if r then return {id=g.id,kind=item.kind,node=item.node,map=r.map,npc=r.npc} end
  end
 end
end
function ns:RepeatDraft(run)
 if not self.db.settings.record or not enabled() then return end
 for _,r in ipairs(self:FarmProfile().runs) do
  if r==run and not r.auto and r.detail and #r.detail.goals==1 then
   local d=r.detail
   local g=d.goals[1]
   local plan=d.plan or matches(g)
   if not plan then return end
   return {id=g.id,qty=g.qty,minutes=plan.minutes or math.max(5,math.min(180,math.ceil(r.elapsed/60))),
    kind=plan.kind,map=plan.map,npc=plan.npc,node=plan.node,repeatRun=true}
  end
 end
end
function ns:FarmAdvice(view)
 local p=self:FarmProfile()
 local list={}
 local record=self.db.settings.record
 if view=="repeat" and not record then return list,"Run recording is off. Enable it in settings to use run history." end
 if not enabled() then return list,"Enable bundled data and the Data addon to plan a farm. You can still open saved routes." end
 local map,x,y=self.PlayerMapPos()
 map=map or self.CurrentMap()
 local history={}
 if record then
  for _,r in ipairs(p.runs) do
   local d=r.detail
   if not r.auto and d and #d.goals==1 then
    local g=d.goals[1]
    history[g.id]=(history[g.id] or 0)+1
    if view=="repeat" then
     local plan=d.plan
     local reason=plan and (plan.kind.." in "..name(plan.map).."  /  "..plan.minutes.." min") or "Rebuild from goal and elapsed time"
     list[#list+1]={run=r,title=label(g.id).."  x"..g.qty,sub=reason,stat=g.have>=g.qty and "Goal reached" or g.have.." collected",
      note=plan and "Open the last planned source and time budget. Stops are recalculated from current data." or
      "Original source unavailable. A mapped source will be suggested. Check the location and estimated minutes before starting."}
    end
   end
  end
 end
 if view=="repeat" then return list,"Finish a recorded session with one item goal. Automatically closed sessions are skipped." end
 local nearby=view=="near"
 if nearby and not map then return list,"Your zone is unavailable. Step outside and try again." end
 local w,h
 if map and x and y then w,h=self.MapYards(map) end
 local distances={}
 local fav=p.quickFavorite
 local byID={}
 for _,t in ipairs(p.quickFarms) do
  local a=byID[t.id] or {};byID[t.id]=a;a[#a+1]=t
 end
 local function match(t,mode,map,node,npc)
  return t.map==map and t.kind==mode and t.node==node and t.npc==npc
 end
 local function saved(id,mode,map,node,npc)
  if fav and fav.id==id and match(fav,mode,map,node,npc) then return fav end
  local a=byID[id]
  if a then for _,t in ipairs(a) do if match(t,mode,map,node,npc) then return t end end end
 end
 local function add(v)
  local localZone=v.map==map
  if nearby and not localZone then return end
  local node=v.mode=="Gather" and v.title or nil
  local favorite=saved(v.id,v.mode,v.map,node,v.npc)
  local n=history[v.id] or 0
  local why={}
  if favorite then why[#why+1]="Saved favorite";v.fav=favorite end
  if n>0 then why[#why+1]=n.." past "..(n==1 and "goal" or "goals") end
  if node then why[#why+1]=v.known and (v.kind=="ore" and "Mining rank fits" or "Herbalism rank fits") or "Check skill" end
  if localZone then why[#why+1]="In your zone" end
  local key=node or v.npc
  if localZone and w and h and w>0 and h>0 then
   if not distances[key] then
    local pts=(node and self.foreverNodes[node] or self.foreverSpawns[key])[map]
    local best=math.huge
    for i=1,#pts-1,2 do
     best=math.min(best,((x-pts[i]/100)*w)^2+((y-pts[i+1]/100)*h)^2)
    end
    distances[key]=math.sqrt(best)
   end
   v.distance=distances[key]
  end
  v.priority=(favorite and 1000 or 0)+n*10+(v.known and 5 or 0)+(localZone and 3 or 0)
  local source=node and name(v.map) or ((self:NpcName(v.npc) or "NPC "..v.npc).." / "..name(v.map))
  local reason=table.concat(why," / ")
  v.note=reason.."\n"..source.." / "..v.mode.." / "..v.stat.."\n"..(v.note or "")
  v.sub=nearby and (v.mode.." / "..source.." / "..v.stat) or source.." / "..reason
  if nearby then v.stat=v.distance and fmt("~%.0f yd",v.distance) or "In zone" end
  list[#list+1]=v
 end
 for _,v in ipairs(self:FarmPicks(nil,nearby)) do add(v) end
 for _,kind in ipairs({"loot","skin"}) do
  for _,v in ipairs(self:FarmPicks(kind,true)) do add(v) end
 end
 -- Include requested creature farms outside this zone without scanning every zone for every drop.
 if not nearby then
  local wanted={}
  for id in pairs(history) do wanted[id]=true end
  for _,t in ipairs(p.quickFarms) do wanted[t.id]=true end
  if fav then wanted[fav.id]=true end
  for id in pairs(wanted) do
   for _,mode in ipairs({"Loot","Skin"}) do
    local first=true
    for _,r in ipairs(self:RankFarmSources(id,mode=="Skin")) do
     if r.samples>=20 and r.rate>0 and (first or saved(id,mode,r.map,nil,r.npc)) then
      first=false
      add({id=id,map=r.map,npc=r.npc,mode=mode,title=label(id),stat=r.samples.." attempts",score=r.score})
     end
    end
   end
  end
 end
 table.sort(list,function(a,b)
  if nearby and a.distance~=b.distance then return (a.distance or math.huge)<(b.distance or math.huge) end
  if a.priority~=b.priority then return a.priority>b.priority end
  if a.mode~=b.mode then return a.mode<b.mode end
  if a.score~=b.score then return a.score>b.score end
  if a.id~=b.id then return a.id<b.id end
  if a.map~=b.map then return a.map<b.map end
  if a.npc~=b.npc then return a.npc<b.npc end
  return a.title<b.title
 end)
 local seen,out={},{}
 for _,v in ipairs(list) do
  local key=nearby and (v.npc or v.title) or v.id
  if not seen[key] then seen[key]=true;out[#out+1]=v end
 end
 return out,nearby and "No mapped choices here. Try For you or browse all zones on the left." or "Try choosing a category or saving a favorite in Quick plan."
end
