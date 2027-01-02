-- History and evidence are independent views. Never join account and
-- character archives, transmit personal records or rewrite a frozen quote.
local _,ns=...
local fmt=string.format
local function money(v)
 if not v then return "Unpriced" end
 if math.abs(v)>1e14 then return fmt("%.3g g",v/10000) end
 return (v<0 and "-" or "")..ns.MoneyShort(math.abs(v))
end
local function side(list,a,b,account)
 local t={n=0,valid=0,elapsed=0,pricedTime=0,amount=0,kills=0,missing=0}
 for i=a,b do
  local r=list[i]
  t.n=t.n+1;t.elapsed=t.elapsed+r.elapsed
  if type(r.kills)=="number" then t.kills=t.kills+r.kills else t.noKills=true end
  t.missing=t.missing+r.unknown
  if r.unknown==0 then
   t.valid=t.valid+1;t.pricedTime=t.pricedTime+r.elapsed
   t.amount=t.amount+(account and r.estimate or r.value-r.expense)
  end
 end
 if t.pricedTime>0 then t.rate=t.amount*3600/t.pricedTime end
 return t
end
local function explain(t)
 if t.n==0 then return "No older run yet" end
 return fmt("%d of %d priced   /   %.1f min priced\n%s   /   %d missing units",t.valid,t.n,t.pricedTime/60,
  t.rate and money(t.rate).."/h" or "No rate",t.missing)
end
function ns:FarmTrends(account)
 local history=account and (self.db.farmHistory or {}) or self:FarmProfile().runs
 local title=account and "Account auction estimate" or "Character net estimate"
 local desc=account and "After auction fees, before trip expenses." or "Sale value less trip expenses."
 local index,groups={},{{name="All zones",list={}}}
 for i=1,math.min(20,#history) do
  local r=history[i]
  if not r.auto and r.elapsed>=60 then
   table.insert(groups[1].list,r)
   if r.map then
    local g=index[r.map]
    if not g then
     g={map=r.map,name=self.GetMapName(r.map),list={}}
     groups[#groups+1]=g;index[r.map]=g
    end
    table.insert(g.list,r)
   end
  end
 end
 local rows={}
 for _,g in ipairs(groups) do
  local list=g.list
  if #list>0 then
   local split=math.ceil(#list/2)
   local a=side(list,1,split,account)
   local b=side(list,split+1,#list,account)
   local delta=a.rate and b.rate and a.rate-b.rate
   local change=delta and ((delta>0 and "+" or "")..money(delta).."/h") or "No comparison"
   local summary=fmt("%d runs   /   %.1f min",#list,(a.elapsed+b.elapsed)/60)
   if not a.noKills and not b.noKills then summary=summary.."   /   "..(a.kills+b.kills).." kills" end
   rows[#rows+1]={title=g.name,map=g.map,heading=title,stat=a.rate and money(a.rate).."/h" or "No rate",
    sub=summary,recent=a,prior=b,delta=delta,
    note="Recent\n"..explain(a).."\n\nEarlier\n"..explain(b).."\n\n"..change.."\n"..desc}
  end
 end
 return rows,"By starting zone. Newest half vs older half. Priced runs set the rate.",
  "Complete a farming session of at least a minute. Runs closed by logout or reload are excluded.",
  function()return {{"Open review",function()ns:ToggleFarmDashboard("Summary")end}} end
end

-- Personal loot windows are keyed by zone and source. Community hit
-- fractions are per creature, so never add up attempts from different maps.
local function target(focus)
 if focus and ns.ValidID(focus.id) then return focus.id,focus.mode=="Skin" end
 local p=ns:FarmProfile()
 local c=p.coach
 if c.key and c.mode~="Gather" and c.items[1] then return c.items[1].id,c.mode=="Skin" end
 if p.goal then return p.goal,not ns.foreverLoot[p.goal] and ns.foreverSkinning[p.goal]~=nil end
 for _,r in ipairs(p.runs) do
  local g=r.detail and r.detail.goals[1]
  if g and (ns.foreverLoot[g.id] or ns.foreverSkinning[g.id]) then
   return g.id,not ns.foreverLoot[g.id]
  end
 end
end
function ns:FarmEvidenceRows(focus)
 local rows={}
 local hint="Choose Loot or Skinning in Suggestions, select a material and use Compare evidence. You can also set a target in Plan."
 if not self.db.settings.bundled or not self:EnsureData() or not self:FieldReady() then
  return rows,"No matching community pack.","Enable bundled data or open Trends for your own records."
 end
 local id,skin=target(focus)
 if not id then return rows,"Choose a material to compare sources.",hint end
 local pool=skin and self.foreverSkinning or self.foreverLoot
 local label=self:ItemName(id) or "Item "..id
 local map=self.CurrentMap()
 for _,v in ipairs(self:RankFarmSources(id,skin)) do
  local d=pool[id][v.npc]
  local e=self:FarmEvidence(v.map,v.npc,id,skin,{d[1],d[2],d[3] or d[1]})
  local near,far=self:FarmLocalComparison(v.npc,v.map)
  local verdict="No personal sample"
  if e.n>0 then
   verdict=e.n<20 and "Small personal sample" or e.below and "Lower personal hit rate" or
    e.personalLow>e.high and "Higher personal hit rate" or "Ranges overlap"
  end
  local name=self:NpcName(v.npc) or "NPC "..v.npc
  local where=self.GetMapName(v.map)
  local sightings=near and fmt("Your sightings within 60 yd of a listed site   %d / %d",near,near+far) or "Sighting distance unavailable"
  local personal=e.n>0 and fmt("%d / %d hits   %.1f%%\n%.1f to %.1f%%",e.hits,e.n,e.hits*100/e.n,e.personalLow*100,e.personalHigh*100) or "No matching loot windows"
  rows[#rows+1]={npc=v.npc,map=v.map,id=id,mode=skin and "Skin" or "Loot",title=name,heading=verdict,sub=where.."   /   "..e.n.." personal attempts",
   stat=fmt("%.1f%% pack",v.rate*100),n=e.n,near=near,far=far,samples=v.samples,score=v.score,
   note=fmt("Community across zones\n%d / %d hits   %.1f%%\n%.1f to %.1f%%\n\nThis character in this zone\n%s\n\n95%% Wilson ranges\n%s",d[1],d[2],v.rate*100,e.low*100,e.high*100,personal,sightings)}
 end
 table.sort(rows,function(a,b)
  if (a.map==map)~=(b.map==map) then return a.map==map end
  if a.score~=b.score then return a.score>b.score end
  if a.npc~=b.npc then return a.npc<b.npc end
  return a.map<b.map
 end)
 return rows,label.."   /   "..(skin and "Skinning" or "Loot").."   /   Community v44, current zone first",hint,
  function(v)
   return {{"Inspect source",function()
     ns.libraryReturn="Plan";ns:OpenSpawnBook("nearby",v.npc,v.map)
    end},{"Draft in Plan",function()
     ns:ToggleFarmDashboard("Plan",{library=v.id,mode=v.mode,pick=true})
    end},{"Sharing settings",function()ns:ToggleFarmDashboard("Group","Sharing")end}}
  end
end
