-- When a complete detour is unavailable, work on another checklist leg.
-- The original assignment, including all outstanding quantities, stays intact.
local _,ns=...
local fmt=string.format
local function name(map) return ns.GetMapName(map) or ("Map "..map) end
local function outstanding(c,s,leg)
 local ids={}
 for _,id in ipairs(leg.ids) do
  for _,q in ipairs(c.items) do
   if q.id==id and ns.CoachHave(s,id)<q.qty then ids[#ids+1]=id end
  end
 end
 return ids
end
local function needed(c,s,leg)
 for _,id in ipairs(leg.ids) do
  for _,q in ipairs(c.items) do
   if q.id==id and ns.CoachHave(s,id)<q.qty then return true end
  end
 end
end
local function deadline(reports)
 local last=0
 for _,q in ipairs(reports) do last=math.max(last,q.t+300) end
 return last
end
local function matches(live,old)
 return live.memo.run==old.run and live.memo.route==old.route and live.memo.source==old.source
  and live.idx==old.idx and live.order==old.order and live.reportRevision==old.revision
  and live.expires==old.expires and not live.finished and not live.expired and live.blocked>0
end
local function otherZone(self,live,i)
 local s=live.memo.session
 local c=self:FarmProfile().coach
 local leg=s.zoneRun.legs[i]
 if not leg or i==live.index or not needed(c,s,leg) then return end
 local reports,expires=self.CoachExclusions(s,c.key,leg.map)
 local rows=self:CoachLoops(i,false,true,nil,reports)
 local w,h=self.MapYards(leg.map)
 if not w or not h then return end
 for _,r in ipairs(rows) do
  local clear=true
  for _,p in ipairs(r.preview) do
   if not self.CoachPinClear(p,reports,w,h) then clear=false;break end
  end
  if clear then
   r.fallback={run=s.zoneRun,route=live.memo.route,source=live.memo.source,idx=live.idx,
    order=live.order,revision=live.reportRevision,expires=live.expires,otherExpiry=expires,
    from=live.index,untilTime=deadline(live.reports)}
   r.title=name(r.map)
   r.rowAction="Switch"
   r.sub=fmt("%d target%s   /   %s",#r.ids,#r.ids==1 and "" or "s",r.sub)
   r.info[#r.info]="Original zone stays on the list."
   return r
  end
 end
end

function ns:CoachFallbacks(live)
 local s=live.memo.session
 local c=self:FarmProfile().coach
 local rows={}
 for i in ipairs(s.zoneRun.legs) do
  local row=otherZone(self,live,i)
  if row then rows[#rows+1]=row end
 end
 table.sort(rows,function(a,b)
  if (a.firstPass==nil)~=(b.firstPass==nil) then return a.firstPass~=nil end
  if a.firstPass and a.firstPass~=b.firstPass then return a.firstPass<b.firstPass end
  return a.index<b.index
 end)
 local due=deadline(live.reports)
 local seconds=math.max(0,math.ceil(due-GetTime()))
 local active=s.coachReturns and s.coachReturns[live.index]
 local armed=active and active.run==s.zoneRun
 local tooLate=seconds>=c.minutes*60-self.CoachElapsed(s)
 local leg=s.zoneRun.legs[live.index]
 local note=fmt("Exclusions clear in ~%ds",seconds)
 for _,row in ipairs(rows) do row.fallback.noReminder=tooLate end
 local wait={label="Stay in "..name(live.map),sub="Keep this route   /   "..note,metric="Wait",
  due=not armed and due or nil,rowAction=armed and "Mute" or tooLate and "View" or "Remind",waiting=true,
  info={note,"Spawn times can vary."}}
 for _,id in ipairs(outstanding(c,s,leg)) do
  wait.info[#wait.info+1]=fmt("%d left   %s (%d)",live.needs[id],self:ItemName(id) or "Item",id)
 end
 wait.info[#wait.info+1]=tooLate and "Time runs out before expiry." or "Reminder only. No route change."
 table.insert(rows,1,wait)
 return rows
end

function ns:CheckCoachFallback(row)
 local a=row.fallback
 local live,why=self:CoachLiveStops()
 if not live then return {},why end
 local map,x,y=self.PlayerMapPos()
 if not matches(live,a) or live.index~=a.from or live.map~=map or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) then
  return {},"The original farm changed. Review your options again."
 end
 local fresh=otherZone(self,live,row.index)
 if not fresh or fresh.key~=row.key or fresh.fallback.otherExpiry~=a.otherExpiry then
  return {},"Destination or exclusions changed. Review your options again."
 end
 for id,qty in pairs(fresh.need) do
  if row.need[id]~=qty then return {},"Targets changed. Review your options again." end
 end
 return {fresh}
end

-- One short-lived reminder per tracked leg. Check at the regular Coach
-- cadence, even in transit. Never launch a route or scan pins on a tick.
function ns:SetCoachReturn(run,i,due)
 local s=self.farmSession
 if not s or s.zoneRun~=run or not run or not run.legs[i] then return false,"Tracking changed." end
 if not due then
  if s.coachReturns then s.coachReturns[i]=nil end
  return true,"Return reminder cleared."
 end
 local c=self:FarmProfile().coach
 if due<=GetTime() or due-GetTime()>=c.minutes*60-self.CoachElapsed(s) then
  return false,"No reminder within the remaining time."
 end
 s.coachReturns=s.coachReturns or {}
 s.coachReturns[i]={run=run,due=due,revision=s.reportRevision}
 return true,"Reminder set for "..name(run.legs[i].map).."."
end
function ns:CoachReturnTick(c,s,t)
 local list=s.coachReturns
 if not list then return end
 local run=s.zoneRun
 if not run or not self.db.settings.record or not self.db.settings.bundled or not self:FieldReady()
  or self.fieldIndex.digest~=run.digest or self.CoachElapsed(s)>=c.minutes*60 then
  s.coachReturns=nil;return
 end
 for i,r in pairs(list) do
  local leg=run.legs[i]
  if r.run~=run or not leg or not needed(c,s,leg) then list[i]=nil
  elseif r.revision~=s.reportRevision or (not r.ready and t>=r.due) then
   r.revision=s.reportRevision
   local reports=self.CoachExclusions(s,c.key,leg.map)
   local due=deadline(reports)
   if due>0 then
    r.due=due;r.ready=nil
   elseif not r.ready then
    r.ready=true
    if t>=(s.coachMute or 0) then
     self:Print(fmt("Coach   Exclusions cleared in %s. Review with /fgs coach return %d.",name(leg.map),i))
    end
   end
  end
 end
 if not next(list) then s.coachReturns=nil end
end
function ns:CoachReturnIndex(i)
 local s=self.farmSession
 if not s or not s.zoneRun then return nil,"Track a run first." end
 self:CoachReturnTick(self:FarmProfile().coach,s,GetTime())
 local list=s.coachReturns
 if not list then return nil,"No pending return reminders." end
 local remaining
 for j in ipairs(s.zoneRun.legs) do
  local q=list[j]
  if q and (not i or i==j) then
   if q.ready then return j end
   remaining=math.min(remaining or math.huge,math.ceil(q.due-GetTime()))
  end
 end
 return nil,remaining and fmt("Exclusions still active. Check again in %ds.",remaining) or "No reminder for that zone."
end
