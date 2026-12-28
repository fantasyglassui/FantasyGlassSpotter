-- Personal travel samples are directional and specific to the speed setting.
-- Only use auto-arrivals in recorded sessions. Never infer a missing map link.
local _,ns=...
local fmt=string.format
local function coord(p) return fmt("%.5f,%.5f",p.x,p.y) end
local function key(map,a,b,bonus)
 return map.."/"..bonus.."/"..coord(a).."/"..coord(b)
end
local function valid(n,lo,hi)
 return type(n)=="number" and n>=lo and n<=hi and n%1==0
end
local function median(t)
 local a={}
 for i,v in ipairs(t) do a[i]=v end
 local n=#a
 if n<3 then return end
 table.sort(a)
 local m=(a[math.floor((n+1)/2)]+a[math.ceil((n+1)/2)])/2
 if a[n]-a[1]<=m*.60 then return m end
end
function ns:CleanFarmTravel(p,old)
 p.legs={}
 local n,now=0,time()
 for k,v in pairs(type(old.legs)=="table" and old.legs or {}) do
  if type(k)=="string" and #k<=60 and k:match("^%d+/%d+/[01]%.%d+,[01]%.%d+/[01]%.%d+,[01]%.%d+$")
    and type(v)=="table" and valid(v.at,now-2592000,now) and type(v.times)=="table" then
   local t={}
   for i=1,7 do
    local x=v.times[i]
    if valid(x,2,1800) then t[#t+1]=x end
   end
   if #t>0 then p.legs[k]={at=v.at,times=t};n=n+1 end
   if n>=256 then break end
  end
 end
end

function ns:SetTravelSpeed(percent)
 if not valid(percent,0,200) then return false,"Use a whole speed bonus from 0 to 200 percent." end
 local p=self:FarmProfile()
 if self.lapClock and self.FarmBonus(p)~=percent then self:StopLapClock("Speed changed. Start a new timer.") end
 p.mounted=percent>0
 if p.mounted then p.mountBonus=percent end
 if self.farmSession and self.farmSession.switchTrial then self:UpdateSwitchResult(self.farmSession) end
 if self.route then self.route.travelSample=nil;self:UpdateRouteBar() end
 if self.farmSession and self.farmSession.coachTrip then self.farmSession.coachTrip.interrupted=true end
 return true,fmt("Travel estimate   +%d%%   /   %.2f yd/s",percent,self.FarmSpeed(p))
end

-- Start at the first observed movement after an arrival, excluding time
-- spent harvesting. Discard interrupted, stalled, edited or manually skipped legs.
function ns:BeginTravelLeg(r,from,here,now)
 local s=self.farmSession
 if not s or s.closed or s.breakActive or not self.db.settings.record or self.routeEditing or r.paused or
   not self.MapYards(r.mapID) or not self.db.settings.routeAutoAdvance then return end
 local to=r.stops[r.idx]
 local d=self.RouteSolver.yardsFn(r.mapID)
 if d(from,to)<90 or (UnitAffectingCombat and UnitAffectingCombat("player")) then return end
 r.travelSample={session=s,from=from,to=to,bonus=self.FarmBonus(self:FarmProfile()),
  last=now,here=here,progress=now,best=d(here,to)}
end
function ns:ObserveTravelLeg(r,here,remaining,now,dist)
 local q=r.travelSample
 if not q then return end
 local p=self:FarmProfile()
 if self.farmSession~=q.session or q.session.closed or self.routeEditing or r.paused or r.stalled or
  r.stops[r.idx]~=q.to or self.FarmBonus(p)~=q.bonus or not self.db.settings.record or
  not self.db.settings.routeAutoAdvance or now<q.last or now-q.last>5 or
  (UnitAffectingCombat and UnitAffectingCombat("player")) then r.travelSample=nil;return end
 if not q.start and dist(q.here,here)>=5 then q.start=q.last;q.progress=now end
 q.last=now
 if not q.start then return end
 if remaining<q.best-4 then q.best=remaining;q.progress=now end
 local elapsed=now-q.start
 if elapsed>1800 or now-q.progress>15 then r.travelSample=nil;return end
 if remaining>35 then return end
 r.travelSample=nil
 local length=dist(q.from,q.to)
 if elapsed<2 or elapsed<(length-70)/(self.FarmSpeed(p)*1.35) then return end
 local k=key(r.mapID,q.from,q.to,q.bonus)
 self.FarmKeep(p.legs,k,256)
 local v=p.legs[k]
 if not v or time()-v.at>2592000 then v={times={}} end
 table.insert(v.times,1,math.floor(elapsed+.5));v.times[8]=nil
 v.at=math.floor(time());p.legs[k]=v
end

-- Cache only completed reference costs. The current route owns the full
-- matrix. Previews can reuse recently resolved edges without running searches.
local terrain={}
function ns:CacheFarmTerrain(map,a,b,yards)
 if type(yards)~="number" or not (yards>0 and yards<1e6) then return end
 local k=key(map,a,b,0)
 if not terrain[k] then self.FarmKeep(terrain,k,256) end
 terrain[k]={yards=yards,at=GetTime()}
end
function ns:TravelEdge(map,a,b,direct,graph)
 local p=self:FarmProfile()
 local yards=direct
 local source="Direct"
 if not graph then
  local t=terrain[key(map,a,b,0)]
  if t and GetTime()-t.at<=900 then graph=t.yards end
 end
 if graph and graph>=0 and graph<1e6 then yards=math.max(yards,graph);source="Terrain" end
 local sample=self.db.settings.record and p.legs[key(map,a,b,self.FarmBonus(p))]
 if sample and time()-sample.at>2592000 then sample=nil end
 if sample then
  local seconds=median(sample.times)
  if seconds then return seconds,yards,"Learned",#sample.times end
 end
 return yards/self.FarmSpeed(p),yards,source,sample and #sample.times or 0
end

-- Estimate the current approach using only the unvisited path, including
-- the connectors from player and to the waypoint. No repeated graph searches.
function ns:TravelApproach(r)
 local map,x,y=self.PlayerMapPos()
 if map~=r.mapID or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) or not self.MapYards(map) then return end
 local d=self.RouteSolver.yardsFn(map)
 local here,target={x=x,y=y},r.stops[r.idx]
 local yards=d(here,target)
 local source="Direct"
 if r.terrainPath and r.terrainMap==map and r.terrainPath[r.terrainCursor or 1] then
  local sum,prev=0,here
  for i=r.terrainCursor or 1,#r.terrainPath do
   local p=r.terrainPath[i]
   sum=sum+d(prev,p);prev=p
  end
  yards=math.max(yards,sum+d(prev,target));source="Terrain"
 end
 return yards/self.FarmSpeed(self:FarmProfile()),yards,source
end

function ns:FarmTravelReport()
 local r,s,p=self.route,self.farmSession,self:FarmProfile()
 if not r then return nil,"Start a route to see travel estimates." end
 if not self.MapYards(r.mapID) then return nil,"Map scale unavailable." end
 local stats=self:FarmCircuitStats(r)
 local seconds,yards,source=self:TravelApproach(r)
 local q={stats=stats,approach=seconds,yards=yards,source=source,stops=#r.stops}
 local from=self.PlayerMapPos()
 if not seconds and from and from~=r.mapID and r.coachSource then
  local fare
  seconds,fare,source=self:CoachTripEstimate(from,{map=r.mapID,source=r.coachSource})
  q.approach,q.source,q.fare=seconds,source,fare
  if not seconds and source=="Unknown" then
   q.approach=self:ZoneTravelEstimate(from,r.mapID)
   if q.approach then q.source="Zone estimate" end
  end
 end
 q.confidence=stats.learned==q.stops and "Measured" or stats.learned>0 and "Mixed" or
  stats.graph==q.stops and "Terrain" or stats.graph>0 and "Mixed" or "Low"
 if q.stops>1 then
  q.score=math.floor(100*8*q.stops/stats.seconds+.5)
  local a,b=r.stops[r.idx],r.stops[r.idx%q.stops+1]
  local i=r.edgeIndex
  local graph=i and r.edges and r.edges[i[a]] and r.edges[i[a]][i[b]]
  q.legTime,q.legYards,q.legSource,q.samples=self:TravelEdge(r.mapID,a,b,self.RouteSolver.yardsFn(r.mapID)(a,b),graph)
 end
 if not s or s.closed or not p.coach.key then return q end
 q.left=math.max(0,p.coach.minutes*60-self.CoachElapsed(s))
 q.proceeds,q.unknown=self:FarmRunValue(s)
 q.expense=s.expense or 0
 q.elapsed=math.max(0,GetTime()-s.start)
 if r.paused or self.routeEditing then q.reason="Route paused or being edited."
 elseif not self.db.settings.record then q.reason="Recording is off."
 elseif r.stalled then q.reason="Resume progress to forecast net."
 elseif s.coachTrip or not yards then q.reason="Reach this farm first."
 elseif q.elapsed<300 then q.reason="Collect five minutes of data."
 elseif q.unknown>0 then q.reason="Price all loot to estimate net."
 elseif q.proceeds<=0 then q.reason="Waiting for priced loot."
 else
  -- Observed pace already includes movement and waits. Charge future
  -- travel only once, proportional to the expected fraction of a lap.
  q.futureValue=q.proceeds*q.left/q.elapsed
  q.futureCost=stats.cost*q.left/stats.seconds
  q.remainingNet=q.futureValue-q.futureCost
  q.finalNet=q.proceeds-q.expense+q.remainingNet
 end
 return q
end

-- The destination farm matters. A zone-wide fallback is informational only.
-- It must never promote an unknown trip in the Coach ranking.
function ns:ZoneTravelEstimate(origin,dest)
 if not self.db.settings.record then return end
 local p=self:FarmProfile()
 local seen,times,count={}, {},0
 local now=time()
 for _,v in pairs(p.coach.trips) do
  if v.origin==origin and v.dest==dest and v.source and now-v.at<=2592000 and
      (v.bonus or (v.mounted and 60 or 0))==self.FarmBonus(p) then
   if not seen[v.source] then seen[v.source]=true;count=count+1 end
   for _,x in ipairs(v.times) do times[#times+1]=x end
  end
 end
 if count>=2 and #times>=4 then return median(times) end
end

function ns:DeferFarmStop(r,manual)
 if not r or self.route~=r or self.routeEditing or r.paused or #r.stops<2 then
  return false,"Resume a route with at least two stops first."
 end
 local map,x,y=self.PlayerMapPos()
 if map~=r.mapID or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) or not self.MapYards(map) then
  return false,"Bypass needs a position on this route's map."
 end
 local d=self.RouteSolver.yardsFn(map)
 local here,now={x=x,y=y},GetTime()
 local idx,n=r.idx,#r.stops
 local skipped=r.stops[idx]
 local first=idx==n and 1 or idx+1
 local best,distance=nil,math.huge
 for i=first,math.min(first+11,idx==n and n-1 or n) do
  local p=r.stops[i]
  if (p.avoidUntil or 0)<=now and not (r.node and self.StopPicked and self:StopPicked(r.node,map,p)) then
   local yards=d(here,p)
   if yards<distance then best,distance=i,yards end
  end
 end
 if not best then return false,"No available stop ahead. Route unchanged." end
 local stops={}
 for i,p in ipairs(r.stops) do stops[i]=p end
 -- Keep the completed prefix. Wrapping a bypass does not earn a completed lap.
 local nextIndex=idx==n and 1 or idx
 local chosen=table.remove(stops,best)
 if idx<n then table.insert(stops,table.remove(stops,idx)) end
 table.insert(stops,nextIndex,chosen)
 skipped.avoidUntil=math.max(skipped.avoidUntil or 0,now+120)
 r.idx,r.stops=nextIndex,stops
 r.length=self.RouteSolver.loopLength(stops,function(a,b)
  local k=r.edgeIndex
  return k and r.edges and r.edges[k[a]] and r.edges[k[a]][k[b]] or d(a,b)
 end)
 r.lastRecovery=chosen
 self:RefreshFarmGuidance()
 r.recoveryStart=distance
 r.recoveryMessage=manual and "Stop deferred. Route retained." or "Path blocked. Stop deferred."
 self:UpdateRouteBar()
 return true,r.recoveryMessage
end

local function duration(seconds)
 if not seconds then return "Unknown" end
 local t=math.floor(seconds+.5)
 if t>=60 and t<3600 then return fmt("%dm %02ds",math.floor(t/60),t%60) end
 return ns.FormatDuration(t)
end
local function gold(amount) return fmt("%.3fg",amount/10000) end
function ns:DrawFarmTravel(ui,v)
 local p,r=self:FarmProfile(),self.route
 local bonus=self.FarmBonus(p)
 local q,msg=self:FarmTravelReport()
 v.travelRoute,v.travelTarget=r,r and r.stops[r.idx]
 local rows={}
 local function add(label,sub,metric,info,action)
  rows[#rows+1]={label=label,sub=sub,metric=metric,info=info,rowAction=action}
 end
 if q then
  local a=q.stats
  local direct=q.stops-a.learned-a.graph
  local approach=q.source or "Unknown"
  add("Next destination",q.yards and fmt("%s   /   %.0f yd to stop %d",approach,q.yards,r.idx) or
   (approach.."   /   to farm area"),duration(q.approach),{
    r.paused and "Paused" or ("Stop "..r.idx.." of "..q.stops),
    "Estimate   "..approach,
    q.yards and fmt("Distance   %.0f yd",q.yards) or "Cross-zone times end near a farm.",
    not q.approach and "Check position or set Trip." or q.yards and (q.source=="Terrain" and "Remaining reference path" or "Straight line from your position") or
      (q.source=="Entered" and ("Entered fare   "..gold(q.fare)) or "No known fare"),
    q.source=="Zone estimate" and "Low confidence across farms." or "Travel only, excluding stops.",
    r.stalled and "Progress stalled. Check the route." or "Bypass defers the current stop.",
    "Saved loops stay unchanged."})
  if q.stops>1 then
   local timing=q.legSource=="Learned" and (q.samples.." stable samples") or
    not self.db.settings.record and "Recording is off." or q.samples<3 and (q.samples.."/3 samples collected") or "Timings vary too much."
   add("Following leg",fmt("Stop %d to %d   /   %s",r.idx,r.idx%q.stops+1,q.legSource),duration(q.legTime),{
    timing,fmt("Distance   %.0f yd",q.legYards),"Uses the selected speed profile.",
    "Three consistent trips unlock","a personal median for this leg.",
    "Trips under 90 yd are excluded.","Travel only, excluding stops."})
   add("Lap confidence",fmt("%d learned   /   %d terrain   /   %d direct",a.learned,a.graph,direct),q.confidence,{
    "One lap   ~"..duration(a.seconds),fmt("%.0f yards   /   %d stops",a.yards,q.stops),
    "Learned   "..a.learned.." stable timings","Terrain   "..a.graph.." reference legs",
    "Direct   "..direct.." straight lines","Approach excluded from lap.",
    "No live obstacle detection."})
   add("Route efficiency","Share of lap time spent farming",q.score.."%",{
    "Assumes 8 seconds per stop.",fmt("%.2f stops per minute",a.efficiency),
    a.delayed.." potential waits","Est. cost per lap   "..gold(a.cost),
    "Set cost in Tools > Route settings.","Higher means less time in transit.",
    "This score excludes loot value."})
  end
  if q.remainingNet then
   add("Remaining net",duration(q.left).." left at this session's pace",gold(q.remainingNet),{
    "Projected total   "..gold(q.finalNet),"Session loot   "..gold(q.proceeds),
    "Costs entered   "..gold(q.expense),"Future loot   "..gold(q.futureValue),
    "Future travel   "..gold(q.futureCost),"All priced loot at current quotes.",
    "Excludes cash and unlisted costs.","Assumes repeated laps."})
  else
   add("Remaining net",q.reason or "Set a Coach plan and start a session.","Pending",{
    q.reason or "Needs an active plan and session.", "Minimum sample   5 minutes",
    "Requires prices for all loot.","Enter trip costs in Tools > Run costs.",
    "Set rate in Tools > Route settings."})
  end
 end
 add("Travel speed","Cycle through on foot, +60% and +100%",bonus==0 and "On foot" or ("+"..bonus.."%"),{
  fmt("Planning speed   %.2f yd/s",self.FarmSpeed(p)),"Set this to match your mount.",
  "Custom   /fgs coach speed 80","Range   0 to 200 percent bonus",
  "Timings are separate per speed.","Learning needs auto-advance,",
  "recording and an active session.","Use Refresh for current estimates."},"Cycle")
 local function show(row) ui:detail(row.label,"Travel   /   "..row.metric,row.info) end
 ui:list(rows,msg or "Refresh for current estimates. Bypass defers a stop on this run.","View",function(row)
  if row.rowAction then self:SetTravelSpeed(bonus==0 and 60 or bonus==60 and 100 or 0);v:refresh()
  else show(row) end
 end,show)
end
