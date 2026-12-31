-- Read-only session comparisons. Work from the retained character history.
local _,ns=...
local fmt=string.format
local function units(d,id)
 if not d then return end
 for _,v in ipairs(d.items) do if v.id==id then return v.n end end
 if #d.items==d.kinds then return 0 end
end
local function best(a,x)return a and math.max(a,x) or x end
local function baseline(id,row)
 local b={n=0,time=0,total=0}
 local older=not row
 for _,r in ipairs(ns:FarmProfile().runs) do
  local d=r.detail
  if older and not r.auto and r.elapsed>=60 and d and #d.goals==1 and d.goals[1].id==id then
   local count=units(d.sales,id)
   if count then
    b.n=b.n+1;b.time=b.time+r.elapsed;b.total=b.total+count
    b.speed=best(b.speed,count*3600/r.elapsed)
   end
   if r.unknown==0 then b.net=best(b.net,(r.value-r.expense)*3600/r.elapsed) end
  end
  if r==row then older=true end
 end
 if b.time>0 then b.mean=b.total*3600/b.time end
 return b
end
-- The denominator and loot both belong to this login. Carry only reduces the remainder.
function ns:GoalPace(s,g,elapsed)
 if not s or not g or not self.db.settings.record or s.skipLootDetails then return end
 local n=s.loot[g.id] or 0
 if elapsed<60 then return nil,nil,"Timing first minute" end
 if n==0 then return nil,0,"Waiting for target loot" end
 local eta=math.ceil(math.max(0,g.qty-g.have)*elapsed/n)
 return eta,n*3600/elapsed,eta==0 and "Goal reached" or "ETA ~"..self.RunTime(eta)
end
local function speed(x)return x and fmt("%.1f /h",x) or "--" end
local function money(x)return x and ((x<0 and "-" or "")..ns.LiveMoney(math.abs(x)).."/h") or "--" end
local function delta(rate,b)
 if rate and b.mean and b.mean>0 then return fmt("%+.0f%% vs average",100*(rate/b.mean-1)) end
 return "No positive baseline yet"
end
function ns:SessionReport(run)
 local goals=run and run.goals
 local a={title="Session report",headline="No recorded goal",note="Set one target in Quick plan to compare your collection speed.",pace="",prior="",best="",net="",next="Choose a goal and farm for at least a minute."}
 if not run then return a end
 a.headline=fmt("%s elapsed    /    %d kills",self.RunTime(run.elapsed),run.kills)
 a.net=run.partial and "Missing prices. Check Loot." or "Estimated net   "..money(run.rate)
 if not goals or #goals==0 or run.private or not self.db.settings.record then
  if run.private or not self.db.settings.record then a.note="Recording off or incomplete. Personal comparisons are unavailable." end
  return a
 end
 local done=0
 for _,v in ipairs(goals) do if v.have>=v.qty then done=done+1 end end
 if #goals>1 then
  a.title=fmt("%d of %d targets reached",done,#goals)
  a.note="See Overview for each goal. Personal bests use single-target runs."
  a.next="Use Plan to compare routes for the full list."
  return a
 end
 local g=goals[1]
 a.title=self:ItemName(g.id) or "Item "..g.id
 a.headline=fmt("%d / %d    •    %s    •    %s",g.have,g.qty,done==1 and "Goal reached" or run.live and "In progress" or "Short by "..(g.qty-g.have),self.RunTime(run.elapsed))
 local row=run.row
 local b=baseline(g.id,row)
 local count=run.live and (run.live.loot[g.id] or 0) or units(run.ledger,g.id)
 local rate=count and run.elapsed>=60 and count*3600/run.elapsed
 local valid=row and not row.auto and run.elapsed>=60
 local fast=valid and rate and b.speed and rate>b.speed
 local rich=valid and not run.partial and b.net and run.rate>b.net
 a.pace="Target pace   "..speed(rate).."    /    "..(rate and delta(rate,b) or "Insufficient data")
 a.prior=fmt("Earlier average   %s    /    %d runs",speed(b.mean),b.n)
 a.best="Previous best   "..speed(b.speed).."    /    "..money(b.net)
 a.note=fast and rich and "Personal best for pace and estimated net!" or fast and "Personal best for collection speed!" or rich and "Personal best for estimated net!" or
  row and row.auto and "Auto-closed run. Excluded from records." or run.elapsed<60 and "Records need at least one minute." or not count and "Target count unavailable in the saved breakdown." or
  not b.speed and "No earlier comparable pace in saved history." or "Same goal item across all zones. Average weighted by time."
 a.next=done==1 and (run.live and "Goal reached. Stop in Farm to record the result." or "Goal reached. Repeat this plan or try a different spot.") or
  "Check another source before changing your route. Travel can cost time."
 if run.live and done==0 then
  local eta,_,hint=self:GoalPace(run.live,g,run.elapsed)
  local _,_,left=self:RunTargets(run.live)
  a.next=(hint or "")..". "..(eta and left and eta>left and "Past your budget. Compare another spot." or rate and b.mean and rate<b.mean and "Below your usual pace. Compare spots." or "Based on loot this session.")
 end
 a.goal=g
 return a
end

-- Resolve alternatives only on a click. Never start a route here.
function ns:OtherFarmSpot(run)
 if not run or not run.goals or #run.goals~=1 or not self.db.settings.record then return end
 local g=run.goals[1]
 local plan
 if run.live then
  if self.farmSession~=run.live then return end
  local now=self:RunTargets(run.live)
  if #now~=1 or now[1].id~=g.id or now[1].qty~=g.qty then return end
  local c,r=self:FarmProfile().coach,self.route
  plan={minutes=c.key and c.minutes or 15,kind=c.key and c.mode or nil,map=r and r.mapID,source=r and r.coachSource,node=r and r.node,npc=r and r.npc}
 else
  plan=self:RepeatDraft(run.row)
  if not plan then return end
 end
 for _,item in ipairs(self:QuickMaterials(tostring(g.id))) do
  if item.id==g.id and (not plan.kind or item.kind==plan.kind) and (not item.node or self:CanGather(item.node)) then
   for _,r in ipairs(self:QuickLocations(item)) do
    if r.map~=plan.map or (plan.source and plan.source~=r.source) or
      (not plan.source and (item.node~=plan.node or r.npc~=plan.npc)) then
     return {repeatRun=true,id=g.id,kind=item.kind,map=r.map,npc=r.npc,node=item.node,qty=g.qty,minutes=plan.minutes}
    end
   end
  end
 end
end
function ns:MakeSessionReport(page,ui,w)
 local l,r=page.left,page.right
 local lines={}
 for i,k in ipairs({"title","headline","pace","prior","best","net","note"}) do
  lines[k]=self.Theme.FitLine(l,w.text(l,16,17+(i-1)*36,437,i==1 and 19 or 14,i==1 and "strong" or (i==3 or i==7) and "accent" or "text"),10)
 end
 w.text(r,16,16,280,12,"label","Next step")
 local advice=w.block(r,16,42,280,69,14,"text")
 local shown,failed
 local function draft(alt)
  if not shown then return end
  local q
  if alt then q=ns:OtherFarmSpot(shown)
  elseif shown.row then q=ns:RepeatDraft(shown.row) end
  if q then return ui:go("Quick",q) end
  failed="No matching draft available. Check your goal, skills and bundled data."
  w.txt(advice,failed)
 end
 local other=w.btn(r,16,116,280,34,"Compare another spot",function()draft(true)end,"primary")
 local again=w.btn(r,16,157,280,34,"Repeat this run",function()draft(false)end)
 w.btn(r,16,198,280,32,"Open dashboard",function()ui:go("Farm")end)
 if ns.FarmHelp then
  ns:FarmHelp(other,"Compare sources","Preview a different mapped source in Quick plan. For older runs, the starting suggestion is reconstructed. Confirming a change keeps live loot and time.")
 end
 w.btn(r,16,235,280,32,"How records work",function()
  failed="Earlier saved runs for this item, 60s or longer. Net includes all priced loot minus costs. Auto-closed runs are excluded."
  w.txt(advice,failed)
 end,"ghost")
 return function(run)
  if not shown or not run or shown.live~=run.live or shown.row~=run.row then failed=nil end
  shown=run
  local a=ns:SessionReport(run)
  for key,t in pairs(lines) do w.txt(t,a[key]) end
  w.txt(advice,failed or a.next)
  local ok=a.goal and (run.live or run.row and not run.row.auto)
  other:SetShown(not not ok);again:SetShown(not not (ok and run.row))
 end
end
