-- On-demand farming decisions. No event listeners, persistent indexes or idle scans.
local _,ns=...
local fmt=string.format
local function money(c)
 if math.abs(c)>1e14 then return fmt("%.3g g",c/10000) end
 return (c<0 and "-" or "")..ns.MoneyShort(math.abs(c))
end
local function zone(m)return m and ns.GetMapName(m) or "Unknown start" end
local function label(id)return ns:ItemName(id) or "Item "..id end
local function usable()
 return ns.db.settings.bundled and ns:EnsureData() and ns:FieldReady()
end
local function source(id)
 if not usable() then return end
 if (ns.foreverLoot or {})[id] then return "Loot" end
 if (ns.foreverSkinning or {})[id] then return "Skin" end
 for name in pairs(ns.foreverNodes or {}) do
  if ns.nodes[name] and ns.nodes[name][3]==id then return "Gather" end
 end
end
-- Use the whole trip, including dry runs and expenses. Never divide only
-- the profitable sessions by their time or assign all proceeds to one item.
function ns:FarmReturnRanks(here)
  local map=self.CurrentMap()
 local groups,rows={},{}
 local missing,short=0,0
 for _,r in ipairs(self:FarmProfile().runs) do
  local goals=r.detail and r.detail.goals
  if goals and #goals==1 and r.map and (not here or map==r.map) and not r.auto then
   if r.unknown>0 then missing=missing+1
   elseif r.elapsed<60 then short=short+1
   else
    local g=goals[1]
    local key=r.map.."/"..g.id
    local v=groups[key]
    if not v then
     v={id=g.id,map=r.map,elapsed=0,net=0,n=0,units=0,cost=0}
     groups[key]=v;rows[#rows+1]=v
    end
    v.elapsed=v.elapsed+r.elapsed;v.n=v.n+1
    v.net=v.net+r.value-r.expense;v.cost=v.cost+r.expense
    -- Goal progress can include carry from a prior login. Count only
    -- this trip's loot. An omitted ledger entry can be a truncated row.
    local ledger=r.detail.sales
    local count
    if ledger then
     for _,item in ipairs(ledger.items) do
      if item.id==g.id then count=item.n;break end
     end
     if not count and ledger.kinds==#ledger.items then count=0 end
    end
    if count then v.units=v.units+count else v.incomplete=true end
   end
  end
 end
 for _,v in ipairs(rows) do
  v.rate=v.net*3600/v.elapsed
  v.title=label(v.id)
  v.sub=zone(v.map).."   /   "..v.n.." runs"
  v.stat=money(v.rate).."/h"
  v.note=fmt("Started in %s\n%d runs   /   %.1f min\n%s\n\nEstimated whole-trip net %s after %s in costs. Includes other loot. Prices are frozen at review.\n\n%s",
   zone(v.map),v.n,v.elapsed/60,v.incomplete and "Target count incomplete" or (v.units.." target units looted"),money(v.net),money(v.cost),
   v.n<3 and "Early result. Fewer than three runs." or "Weighted by total time farmed.")
 end
 table.sort(rows,function(a,b)
  if a.rate~=b.rate then return a.rate>b.rate end
  if a.elapsed~=b.elapsed then return a.elapsed>b.elapsed end
  if a.id~=b.id then return a.id<b.id end
  return a.map<b.map
 end)
 return rows,fmt("Single target, 1 min minimum. Excluded %d unpriced and %d short runs.",missing,short)
end

-- Community position counts describe coverage. Only the unit rate for
-- mob drops has an attempt denominator. Keep those rankings separate.
function ns:FarmPicks(kind,here)
 local rows={}
 if not usable() then return rows,"Community data unavailable. Rankings still work offline." end
 local map,x,y=self.PlayerMapPos()
 map=map or self.CurrentMap()
 if not map and here then return rows,"Zone unavailable. Try All zones or step outside." end
 local function localMap(m) return not here or m==map end
 if kind=="loot" or kind=="skin" then
  local skin=kind=="skin"
  local pool=skin and self.foreverSkinning or self.foreverLoot
  local byItem={}
  for id,mobs in pairs(pool or {}) do
   for npc,d in pairs(mobs) do
    if d[2]>=20 and d[1]>0 and d[1]<=d[2] then
     for m,pts in pairs(self.foreverSpawns[npc] or {}) do
      if localMap(m) and #pts>=2 then
       local score=(d[3] or d[1])/(d[2]+20)
       local prev=byItem[id]
       if not prev or score>prev.score or (score==prev.score and (npc<prev.npc or npc==prev.npc and m<prev.map)) then
        byItem[id]={id=id,npc=npc,map=m,score=score,d=d,mode=skin and "Skin" or "Loot"}
       end
      end
     end
    end
   end
  end
  for _,v in pairs(byItem) do
   local d=v.d
   v.title=label(v.id);v.sub=(self:NpcName(v.npc) or "NPC "..v.npc).."   /   "..zone(v.map)
   v.stat=fmt("%.2f per try",(d[3] or d[1])/d[2])
   v.note=fmt("%s\n\n%s units per attempt\n%d hits in %d community attempts\n%s sample strength\n\nRanked by units with a 20-attempt penalty for small samples. No travel or kill speed assumed.",
     v.sub,fmt("%.2f",(d[3] or d[1])/d[2]),d[1],d[2],self:FarmSampleStrength(d[2]))
   rows[#rows+1]=v
  end
 else
  local skills={herb=self:GatherSkill("herb"),ore=self:GatherSkill("ore")}
  local w,h
  if x and y then w,h=self.MapYards(map) end
  for node,maps in pairs(self.foreverNodes or {}) do
   local d=self.nodes[node]
   if d and (d[1]=="herb" or d[1]=="ore") and (not kind or kind==d[1]) and self.ValidID(d[3]) then
    local rank=skills[d[1]]
    local need=d[2] or 0
    if not rank or need<=rank then
     for m,pts in pairs(maps) do
      if localMap(m) and #pts>=2 then
       local nearest
       if m==map and w and h then
        for i=1,#pts-1,2 do
         local dist=((pts[i]/100-x)*w)^2+((pts[i+1]/100-y)*h)^2
         if not nearest or nearest>dist then nearest=dist end
        end
       end
       local count=math.floor(#pts/2)
       local v={id=d[3],title=node,map=m,mode="Gather",score=count,known=rank~=nil,kind=d[1]}
       v.sub=zone(m).."   /   "..(rank and "Rank "..rank or "Skill unknown")
       v.stat=count.." sites"
       v.note=fmt("%s in %s\n%s   /   Requires %s\n%s\n\n%d community positions. More positions mean better coverage. Availability and hourly yield are unknown.",
        d[1]=="herb" and "Herbalism" or "Mining",zone(m),rank and "Rank "..rank or "Check skill",need>0 and need or "unknown",
        nearest and fmt("Nearest site about %.0f yd away",math.sqrt(nearest)) or "Distance unavailable",count)
       rows[#rows+1]=v
      end
     end
    end
   end
  end
 end
 table.sort(rows,function(a,b)
  if a.known~=b.known then return a.known end
  if a.score~=b.score then return a.score>b.score end
  if a.title~=b.title then return a.title<b.title end
  if a.id~=b.id then return a.id<b.id end
  return a.map<b.map
 end)
 return rows,(kind=="loot" or kind=="skin") and "Best sampled source per item. At least 20 community attempts." or "Known skills first, then site count. Check your rank when unknown."
end

function ns:MakeFarmInsights(f,ui,w)
 local box,btn,text,txt=w.box,w.btn,w.text,w.txt
 local function line(p,x,y,width,size,role)
  return ns.Theme.FitLine(p,text(p,x,y,width,size,role),10)
 end
 local tabs,views={},{}
 local current,results,selected,offset,here,kind,focus
 local open,redraw,refresh
 local list=box(f,22,110,490,430,"panel")
 local side=box(f,522,110,296,430,"inset")
 local info=line(list,16,15,458,12,"dim")
 local empty=w.block(list,28,120,434,128,15,"dim")
 local rows={}
 local function tab(k,title,provider)
  local id=#tabs+1
  local b=btn(f,22+(id-1)*121,61,116,33,title,function()open(k)end,"ghost")
  views[k]={b=b,load=provider};tabs[id]=b
 end
 local kinds={{"Gathering"},{"Herbs","herb"},{"Mining","ore"},{"Loot","loot"},{"Skinning","skin"}}
 local function draft(v)
  local mode=v.mode or source(v.id)
  if mode then return ui:go("Plan",{library=v.id,mode=mode,pick=true}) end
  ui:go("Summary")
 end
 local function actions(v)
  local mode=v.mode or source(v.id)
  local a={{mode and "Draft in Plan" or "Open review",function()draft(v)end}}
  if ns.FarmTrends and mode and mode~="Gather" then
   a[2]={"Compare evidence",function()focus={id=v.id,mode=mode};open("evidence")end}
  end
  return a
 end
 kind=1;here=true
 tab("nearby","Suggestions",function()
  local r,msg=ns:FarmPicks(kinds[kind][2],here)
  return r,msg,"Try another profession or switch to All zones. With community data off, use Rankings for your own runs.",actions
 end)
 tab("rank","Rankings",function()
  local r,msg=ns:FarmReturnRanks(here)
  return r,msg,"Finish a priced run of at least a minute with one target and loot recording on. Auto-closed runs are excluded.",actions
 end)
 if ns.FieldRouteView then tab("route","Route",function()return ns:FieldRouteView(refresh)end) end
 local account=false
 if ns.FarmTrends then
  tab("trends","Trends",function()return ns:FarmTrends(account)end)
  tab("evidence","Evidence",function()return ns:FarmEvidenceRows(focus)end)
 end
 btn(f,695,61,123,33,"Back to Plan",function()ui:go("Plan")end)
 local heading=line(side,17,18,262,11,"label")
 local title=line(side,17,47,262,18,"strong")
 local detail=w.block(side,17,85,262,207,13,"text")
 local buttons={}
 for i=1,3 do
  buttons[i]=btn(side,16,297+(i-1)*41,264,34,"",function(b)if b.run then b.run() end end,i==1 and "primary" or "ghost")
 end
 for i=1,6 do
  local r=box(list,12,43+(i-1)*54,466,50,i%2==1 and "inset" or nil)
  rows[i]={frame=r,title=line(r,10,6,275,14,"strong"),sub=line(r,10,28,362,11,"dim"),stat=line(r,290,8,96,12,"accent"),
   mark=w.stripe(r,0,6,3,38,"accent",1),view=btn(r,391,9,68,32,"View",function()selected=offset+i;redraw() end,"ghost")}
 end
 local prev=btn(list,13,382,57,31,"Prev",function()offset=math.max(0,offset-6);selected=offset+1;redraw()end)
 local nextPage=btn(list,75,382,57,31,"Next",function()if offset+6<#results then offset=offset+6;selected=offset+1;redraw()end end)
 local pages=text(list,139,391,58,11,"dim","","CENTER")
 local filter=btn(list,199,382,99,31,"",function()
  if current=="trends" then account=not account else kind=kind%#kinds+1 end
  refresh()
 end)
 local area=btn(list,304,382,92,31,"",function()here=not here;refresh()end)
 btn(list,401,382,76,31,"Refresh",function()refresh()end)
 local actionsFor
 redraw=function()
  for i,r in ipairs(rows) do
   local v=results[offset+i]
   r.frame:SetShown(v~=nil)
   if v then
    txt(r.title,v.title);txt(r.sub,v.sub);txt(r.stat,v.stat)
    r.mark:SetShown(selected==offset+i);r.view:SetSelected(selected==offset+i)
   end
  end
  local v=results[selected]
  empty:SetShown(not v)
  prev:SetEnabled(offset>0);nextPage:SetEnabled(offset+6<#results)
  txt(pages,#results>0 and fmt("%d / %d",1+offset/6,math.ceil(#results/6)) or "0")
  txt(heading,v and (v.heading or "Why this farm") or "Getting started")
  txt(title,v and v.title or "No results")
  txt(detail,v and v.note or "Refresh after moving zones, updating a route or recording a farming session.")
  local a=v and actionsFor and actionsFor(v) or {}
  for i,b in ipairs(buttons) do
   b.run=a[i] and a[i][2] or nil
   b:SetShown(b.run~=nil)
   if b.run then b:SetText(a[i][1]) end
  end
 end
 refresh=function()
  local msg,hint
  selected,offset=1,0
  results,msg,hint,actionsFor=views[current].load()
  txt(info,msg);txt(empty,hint)
  filter:SetShown(current=="nearby" or current=="trends")
  filter:SetText(current=="trends" and (account and "Account" or "Character") or kinds[kind][1])
  area:SetShown(current=="nearby" or current=="rank")
  area:SetText(here and "This zone" or "All zones")
  redraw()
 end
 open=function(key)
  current=views[key] and key or "nearby"
  for k,t in pairs(views) do t.b:SetSelected(current==k) end
  refresh()
 end
 return {open=function(key)focus=nil;open(key)end,wheel=function(d)
  if d>0 and offset>0 then offset=offset-6
  elseif d<0 and offset+6<#results then offset=offset+6
  else return end
  selected=offset+1;redraw()
 end}
end
