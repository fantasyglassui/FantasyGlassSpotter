-- Compare automatic arrivals against one frozen plan. Only complete laps
-- enter the character's history. The route and its live splits stay in memory.
local _,ns=...
local fmt=string.format
local function clock(t)
 t=math.max(0,math.floor(t+.5))
 return fmt("%d:%02d",math.floor(t/60),t%60)
end
local function delta(t)
 if math.abs(t)<.5 then return "On time" end
 return clock(math.abs(t))..(t>0 and " behind" or " ahead")
end
local function key(r,bonus)
 local pts={}
 for i,q in ipairs(r.stops) do
  pts[i]=fmt("%06d%06d",math.floor(q.x*1e5+.5),math.floor(q.y*1e5+.5))
 end
 return r.mapID.."/"..bonus.."/"..table.concat(pts)
end
ns.LapCircuitKey=key
local function validKey(k)
 if type(k)~="string" or #k>4820 then return false end
 local map,bonus,pts=k:match("^(%d+)/(%d+)/(%d+)$")
 if not map or not ns.ValidID(tonumber(map)) or not ns.FarmUInt(tonumber(bonus),200) or
    #pts<24 or #pts>4800 or #pts%12~=0 then return false end
 for i=1,#pts,6 do if tonumber(pts:sub(i,i+5))>100000 then return false end end
 return true
end
ns.ValidLapCircuitKey=validKey
function ns:CleanLapHistory(p,old)
 p.lapHistory={}
 local n,now=0,math.floor(time())
 for k,v in pairs(type(old.lapHistory)=="table" and old.lapHistory or {}) do
  if validKey(k) and type(v)=="table" and self.FarmUInt(v.at,now) and now-v.at<=2592000 and type(v.times)=="table" then
   local list={}
   for i=1,7 do
    local t=v.times[i]
    if self.FarmUInt(t,216000) and t>=10 then list[#list+1]=t end
   end
   if #list>0 then
    p.lapHistory[k]={times=list,at=v.at,yields=self:CleanLapYields(v.yields,now)}
    n=n+1;if n==16 then break end
   end
  end
 end
end
local function record(p,k)
 local v=p.lapHistory[k]
 if v and time()-v.at<=2592000 then return v end
end
function ns:FarmLapHistory()
 local r=self.route
 if not r or not self.db.settings.record then return end
 local p=self:FarmProfile()
 local v=record(p,key(r,self.FarmBonus(p)))
 if not v then return end
 local sorted={}
 for i,t in ipairs(v.times) do sorted[i]=t/10 end
 table.sort(sorted)
 local n=#sorted
 local median=(sorted[math.floor((n+1)/2)]+sorted[math.ceil((n+1)/2)])/2
 return {n=n,best=sorted[1],last=v.times[1]/10,median=median,
  stable=n>=3 and sorted[n]-sorted[1]<=median*.60}
end

function ns:LapBudget(model)
 if not model or not model.left or model.route~=self.route or model.stops~=self.route.stops or
   model.speed~=self.FarmSpeed(self:FarmProfile()) then return end
 local h=self:FarmLapHistory()
 if not h or not h.stable then return end
 local available=math.max(0,model.left-model.approach)
 local laps=math.floor(available/h.median)
 return {laps=laps,median=h.median,n=h.n,slack=available-laps*h.median,
  shortfall=model.approach+(laps+1)*h.median-model.left}
end

function ns:StopLapClock(reason)
 local a=self.lapClock
 if not a then return false,"No lap timer running." end
 self.lapClock=nil
 self.lapNotice=reason or "Timer stopped. Incomplete lap discarded."
 self:UpdateRouteBar()
 return true,self.lapNotice
end

function ns:StartLapClock()
 if self.lapClock then return false,"Already timing this circuit." end
 local s=self.farmSession
 if not s or s.closed then return false,"Start a farming session first." end
 if not self.db.settings.record or not self.db.settings.routeAutoAdvance then
  return false,"Enable recording and automatic route advancement first."
 end
 if s.coachTrip then return false,"Reach your farm before timing a lap." end
 if self:CheckFarmBreak(s) then return false,"Return from AFK or revive before timing a lap." end
 local m,why=self:PreviewFarmLap(true)
 if not m then return false,why end
 if m.n<2 then return false,"Timing needs at least two stops." end
 local p=self:FarmProfile()
 local c=p.coach
 local a={route=m.route,stops=m.stops,map=m.map,session=s,speed=m.speed,plan=c.key,
  startIndex=m.idx,expected=m.idx,n=m.n,planned=m.current.seconds-m.approach,
  key=key(m.route,self.FarmBonus(p)),parts={},splits={},units=0,count=0,last=GetTime()}
 if c.key then
  a.targets,a.counts,a.mode={},{},c.mode
  for _,q in ipairs(c.items) do a.targets[q.id]=true;a.counts[q.id]=0 end
 end
 local dist=self.RouteSolver.yardsFn(m.map)
 for i,q in ipairs(m.current.steps) do
  local nextStep=m.current.steps[i+1]
  local to=nextStep or m.current.steps[1]
  local travel=nextStep and nextStep.inbound or m.current.back
  local d=dist(q.point,to.point)
  if d<12 then return false,"Separate adjacent stops by at least 12 yards first." end
  a.parts[i]={from=q.original,to=to.original,expected=travel.time+q.wait+8,
   due=(nextStep and nextStep.arrival or m.current.seconds)-m.approach,
   kind=travel.kind,wait=q.wait,distance=d,x=to.point.x,y=to.point.y}
 end
 self.lapClock=a
 self.lapNotice=nil
 self:UpdateRouteBar()
 return true,"Timer armed. Reach stop "..m.idx.." to begin."
end

-- Called on the existing half-second route poll. Manual steps and route
-- edits also invalidate the timer synchronously in RefreshFarmGuidance.
function ns:CheckLapClock(map,x,y,now)
 local a=self.lapClock
 if not a then return end
 local r,p=self.route,self:FarmProfile()
 local msg
 if not r or r~=a.route or r.stops~=a.stops or #r.stops~=a.n or r.idx~=a.expected or r.paused or self.routeEditing then
  msg="Route changed. Start a new timer."
 elseif a.session~=self.farmSession or a.session.closed or not self.db.settings.record or not self.db.settings.routeAutoAdvance then
  msg="Session or recording settings changed."
 elseif map~=a.map or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) then
  msg="Route position lost. Time laps again when back on the map."
 elseif self.FarmSpeed(p)~=a.speed or a.plan~=p.coach.key then
  msg="Travel speed or targets changed. Start a new timer."
 elseif now<a.last or now-a.last>10 or (a.start and now-a.start>21600) then
  msg="Timing interrupted. Incomplete lap discarded."
 end
 if msg then self:StopLapClock(msg);return end
 a.last=now
end

local function finish(self,a,elapsed)
 local p=self:FarmProfile()
 local v=record(p,a.key) or {times={}}
 local t=math.floor(elapsed*10+.5)
 local best
 for _,prev in ipairs(v.times) do best=math.min(best or prev,prev) end
 table.insert(v.times,1,t);v.times[8]=nil;v.at=math.floor(time())
 self:SaveLapYield(a,v,t)
 self.FarmKeep(p.lapHistory,a.key,16)
 p.lapHistory[a.key]=v
 a.count=a.count+1
 self.lastTimedLap={map=a.map,key=a.key,parts=a.parts,splits=a.splits,elapsed=elapsed,
  planned=a.planned,units=a.units,targets=a.targets~=nil,slow=a.slow,count=a.count,
  improved=best and t<best or false}
 a.splits={};a.slow=nil;a.units=0
end

function ns:LapClockArrival(r,now)
 local a=self.lapClock
 if not a then return end
 if a.start then
  local i=#a.splits+1
  local q=a.parts[i]
  local seconds=now-a.at
  if not q or r.idx~=q.to or seconds<.25 or seconds<(q.distance-70)/(2*a.speed) then
   self:StopLapClock("Arrival too fast for this circuit. Timing stopped.")
   return
  end
  local diff=seconds-q.expected
  a.splits[i]={seconds=seconds,diff=diff,total=now-a.start,units=a.units-a.before}
  if diff>.5 and (not a.slow or diff>a.splits[a.slow].diff+.001) then a.slow=i end
  if i==a.n then
   if now-a.start<1 then self:StopLapClock("Circuit too short to time.");return end
   finish(self,a,now-a.start)
   a.start=now
  end
 else a.start=now end
 a.at,a.before=now,a.units
 a.expected=r.idx%a.n+1
 return a
end

-- The projected return preserves the plan for unvisited legs. Once a leg
-- overruns its allowance the projected return slips by that overrun too.
function ns:LapClockPace()
 local a=self.lapClock
 if not a then return end
 if not a.start then return "Timing armed   /   Reach stop "..a.startIndex end
 local i=#a.splits+1
 local elapsed=math.max(0,GetTime()-a.start)
 local shift=math.max(elapsed-a.parts[i].due,i>1 and a.splits[i-1].total-a.parts[i-1].due or 0)
 local remaining=math.max(0,a.planned+shift-elapsed)
 local budget
 if a.plan then budget=math.max(0,self:FarmProfile().coach.minutes*60-self.CoachElapsed(a.session)) end
 local hint=budget and remaining>budget and "   /   Over budget" or ""
 return fmt("Timed %d   /   %d of %d   /   %s   /   %s%s",a.count+1,i,a.n,clock(elapsed),delta(shift),hint),
  remaining,shift,budget
end

local function liveInfo(self,a)
 if not a then
  return {"Start a session and follow a loop.","Enable recording and auto-advance.",
    "Timing starts at the next stop.","Each return completes one lap.",
    "The timer follows the active order.","Changing stops ends the timer.",
    "Loot counts use the active targets","or all items without a Coach plan."}
 end
 if not a.start then
  return {"Reach stop "..a.startIndex.." to begin.","Approach time is excluded.",
    "Plan   "..clock(a.planned),"Repeat laps use this same plan.",
    "Timing follows automatic arrivals.","Manual steps stop the timer."}
 end
 if self.lapClock~=a then return {"Timer changed. Reopen Splits."} end
 local _,left,shift,budget=self:LapClockPace()
 local i=#a.splits+1
 local part=a.parts[i]
 return {"Leg "..i.." of "..a.n.."   /   stop "..part.from.." to "..part.to,
  "Elapsed   "..clock(GetTime()-a.start),"Return in ~"..clock(left),
  "Against plan   "..delta(shift),
  budget and (budget>=left and ("Time to spare   "..clock(budget-left)) or ("Over budget by   "..clock(left-budget))) or "No Coach deadline.",
  (a.targets and "Target units   " or "Loot units   ")..a.units,
  "Leg estimate   "..clock(part.expected),"Includes waits and time at stops."}
end
function ns:DrawLapClock(ui,v)
 local a,last=self.lapClock,self.lastTimedLap
 if not self.db.settings.record then last=nil end
 local h=self:FarmLapHistory()
 local rows={{label=a and "Live lap" or "Lap timer",sub=a and
  ("Plan   "..clock(a.planned).."   /   Each return starts the next lap") or "Time the current order from the next automatic arrival",
  metric=a and (a.count.." finished") or "Off",rowAction=a and "Stop timer" or "Time laps",live=true}}
 if last then
  local slow=last.slow
  local rate=last.units*3600/last.elapsed
  rows[#rows+1]={label="Last completed lap",sub=self.GetMapName(last.map).."   /   "..delta(last.elapsed-last.planned),
   metric=clock(last.elapsed),info={"Timed   "..clock(last.elapsed).."   /   Plan   "..clock(last.planned),
    delta(last.elapsed-last.planned),last.improved and "New best among retained times." or "Includes all time between arrivals.",
    (last.targets and "Target units   " or "Loot units   ")..last.units,fmt("Pace   %.1f units/hour",rate),
    slow and ("Largest delay   Leg "..slow) or "No significant leg delays.",
    slow and delta(last.splits[slow].diff) or "Check individual splits below.",
    "Loot is counted by time only."}}
 end
 if h then
  rows[#rows+1]={label="Current circuit history",sub="Recent times for this order and speed",metric=h.n.." saved",
   info={"Best   "..clock(h.best),"Median   "..clock(h.median),"Latest   "..clock(h.last),
    "Last seven completed circuits.","This character and map only.",
    "Times include farming and waits.","Different loot goals can vary."}}
 end
 local view=v.previousLap and last or (a and #a.splits>0 and a or last)
 if view then
  local prefix=view==last and "Last" or "Live"
  for i=#view.splits,1,-1 do
   local q,b=view.parts[i],view.splits[i]
   rows[#rows+1]={label=fmt("%s   /   Leg %d   /   %d to %d",prefix,i,q.from,q.to),
    sub=fmt("Plan %s   /   %s   /   %d units",clock(q.expected),delta(b.diff),b.units),
    metric=clock(b.seconds),index=i,info={"Leg   "..delta(b.diff),"Cumulative   "..delta(b.total-q.due),
     "Elapsed   "..clock(b.total),"Travel basis   "..q.kind,"Planned wait   "..clock(q.wait),
     fmt("Arrival   %.1f, %.1f",q.x*100,q.y*100),"Includes time at the prior stop.",
     "Loot is not attributed to a spawn."}}
  end
 end
 v.splitClock,v.splitCount,v.splitLast,v.splitRoute,v.splitRecord=a,a and #a.splits,self.lastTimedLap,self.route,self.db.settings.record
 v.splitSpeed=self.FarmBonus(self:FarmProfile())
 v.splitStops=self.route and self.route.stops
 local function show(row)
  if row.live then return ui:detail(row.label,"Automatic arrivals",liveInfo(self,a)) end
  if row.index then
   local q=view.parts[row.index]
   local prev=view.parts[(row.index-2)%#view.parts+1]
   return ui:detail(row.label,"1   From      2   To",row.info,view.map,{sweep=true,selected=2,prev,q})
  end
  ui:detail(row.label,row.metric,row.info)
 end
 local function choose(row)
  if not row.live then return show(row) end
  if a~=self.lapClock or v.splitRoute~=self.route or v.splitStops~=(self.route and self.route.stops) then
   v:refresh();return ui:message("Route or timer changed. Check the current lap first.")
  end
  local ok,note
  if a then ok,note=self:StopLapClock() else ok,note=self:StartLapClock() end
  v.previousLap=false;v:refresh();ui:message(note)
 end
 ui:list(rows,self:LapClockPace() or self.lapNotice or "Choose Time laps to start comparing automatic arrivals.","View",choose,show)
end
function ns:TickLapView(ui,v)
 local a=self.lapClock
 if v.splitClock~=a or v.splitLast~=self.lastTimedLap or v.splitRoute~=self.route or
   v.splitSpeed~=self.FarmBonus(self:FarmProfile()) or v.splitStops~=(self.route and self.route.stops) or
   v.splitRecord~=self.db.settings.record or (a and #a.splits~=v.splitCount and not v.previousLap) then
  return v:refresh()
 end
 if not a then return end
 ui:message((self:LapClockPace()))
 if ui.selected==1 then ui.describe(ui.rows[1]) end
end
