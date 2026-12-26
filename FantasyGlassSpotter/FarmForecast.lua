-- Per-character checks for systematic underestimates. Only the 12 retained
-- switch outcomes are consulted. Use the unadjusted times for every sample.
local _,ns=...
local fmt=string.format
local modes={Gather=true,Skin=true,Loot=true}
local function seconds(t)
 return type(t)=="number" and t>=0 and t<=10800
end
local function method(row)
 if row.basis=="Direct" or row.basis=="Entered" then return row.basis end
 return "Learned"
end
function ns:SwitchSample(row)
 local needs={}
 for _,f in ipairs(row.q.items) do needs[f.id]=f.need end
 return {key=row.q.key,entry=row.entry,mode=self:FarmProfile().coach.mode,needs=needs,
  trip=row.travel,farm=row.q.eta,method=method(row)}
end

-- Corrupt, incomplete or old sample metadata must never discard the result.
function ns:CleanSwitchSample(d)
 local a=d.sample
 if type(a)~="table" or not self.ValidLapCircuitKey(a.key) or not modes[a.mode] or
    type(a.needs)~="table" or not seconds(a.trip) or not seconds(a.farm) or a.farm<1 then return end
 local map,points=a.key:match("^(%d+)/%d+/(%d+)$")
 if tonumber(map)~=d.map or not self.FarmUInt(a.entry,#points/12) or a.entry<1 then return end
 if d.map==d.origin then
  if a.method~="Direct" then return end
 elseif a.method~="Entered" and a.method~="Learned" then return end
 local needs,count,open={},0,0
 for id,n in pairs(a.needs) do
  count=count+1
  if count>d.count or not self.ValidID(id) or not self.FarmUInt(n,1000000) then return end
  needs[id]=n
  if n>0 then open=open+1 end
 end
 if count~=d.count or open==0 then return end
 local farm=d.total-d.travel
 if a.trip>d.travel+.01 or a.farm>farm+.01 or d.travel>a.trip*1.5+.01 or farm>a.farm*1.5+.01 then return end
 return {key=a.key,entry=a.entry,mode=a.mode,needs=needs,trip=a.trip,farm=a.farm,method=a.method}
end

local function median(values)
 local n=#values
 if n==0 then return 0 end
 table.sort(values)
 return (values[math.floor((n+1)/2)]+values[math.ceil((n+1)/2)])/2
end
local function comparable(x,y)
 return x>0 and y>0 and math.max(x,y)<=1.5*math.min(x,y)
end
local function matchFarm(a,q,mode)
 if mode~=a.mode or not comparable(q.eta,a.farm) then return false end
 for _,f in ipairs(q.items) do
  local n=a.needs[f.id]
  if not n or (n~=f.need and not comparable(n,f.need)) then return false end
 end
 return true
end
local function observe(t,actual,raw)
 if #t>=5 then return end
 local drift=actual-raw
 t[#t+1]=drift/raw
 if drift>=math.max(10,.1*raw) then t.late=t.late+1 end
end
local function allowance(t,estimate)
 if #t<3 or 3*t.late<2*#t then return 0 end
 return math.min(.5,median(t))*estimate
end
function ns:SwitchForecast(row)
 local p=self:FarmProfile()
 local trip,farm={late=0},{late=0}
 local now=time()
 for _,d in ipairs(p.results) do
  local a=d.sample
  if d.state=="done" and a and now>=d.at and now-d.at<=2592000 and
     a.key==row.q.key and a.entry==row.entry then
   if self:SampleAllowed(d,"trip") and d.origin==row.ctx.map and method(row)==a.method and comparable(row.travel,a.trip) then
    observe(trip,d.entry,a.trip)
   end
   if self:SampleAllowed(d,"farm") and d.count==#row.q.items and matchFarm(a,row.q,p.coach.mode) then
    observe(farm,d.elapsed-d.entry,a.farm)
   end
   if #trip==5 and #farm==5 then break end
  end
 end
 local t,f=allowance(trip,row.travel),allowance(farm,row.q.eta)
 return {trips=#trip,farms=#farm,lateTrips=trip.late,lateFarms=farm.late,
  trip=t,farm=f,added=p.switchBuffer and t+f or 0,enabled=p.switchBuffer}
end

-- Measure the forecast shown at confirmation, including any buffer. The
-- hypothetical time for staying cannot be validated by a completed switch.
function ns:SwitchAccuracy()
 local rows={{label="Total time"},{label="Travel"},{label="Farming"}}
 local list=self:FarmProfile().results
 for i,row in ipairs(rows) do
  local diffs,absolute={},{}
  local late,early,skipped=0,0,0
  local part=({ "total","trip","farm" })[i]
  for _,d in ipairs(list) do
   if self:SampleAllowed(d,part) then
    local actual,planned=d.elapsed,d.total
    if i==2 then actual,planned=d.entry,d.travel
    elseif i==3 then actual,planned=d.elapsed-d.entry,d.total-d.travel end
    local diff=actual-planned
    diffs[#diffs+1]=diff
    absolute[#absolute+1]=math.abs(diff)
    if diff>=math.max(10,.1*planned) then late=late+1
    elseif -diff>=math.max(10,.1*planned) then early=early+1 end
   elseif d.state=="done" then skipped=skipped+1 end
  end
  row.skipped=skipped
  row.n,row.late,row.early=#diffs,late,early
  row.drift,row.error=median(diffs),median(absolute)
 end
 return rows
end
local function clock(n)
 n=math.floor(math.abs(n)+.5)
 return fmt("%d:%02d",math.floor(n/60),n%60)
end
local function drift(n)
 if math.abs(n)<.5 then return "On time" end
 return clock(n)..(n>0 and " late" or " early")
end
local function show(ui,r)
 if r.q then
  local f=r.forecast
  return ui:detail(r.label,r.reason,{
   fmt("Travel   %d of %d late",f.lateTrips,f.trips),
   fmt("Farming   %d of %d late",f.lateFarms,f.farms),
   "Travel buffer   +"..clock(f.trip),
   "Farm buffer   +"..clock(f.farm),
   "Original   "..clock(r.travel+r.q.eta),
   "With both   "..clock(r.travel+r.q.eta+f.trip+f.farm),
   "In use   "..clock(r.total),
   f.enabled and "Buffers on   /   min:sec" or "Buffers off   /   min:sec"})
 end
 if r.n==0 and r.skipped>0 then
  return ui:detail(r.label,"All samples filtered",{
   r.skipped.." filtered out of accuracy.","Open Results and choose","Samples to review each run."})
 end
 if r.n==0 then
  return ui:detail(r.label,"No completed switches",{"Choose Decide to compare routes.",
   "Complete the targets after a","switch to check your estimates.",
   "Three similar runs are needed","before a buffer can apply."})
 end
 ui:detail(r.label,"Completed switches   /   min:sec",{
  "Median   "..drift(r.drift),"Median absolute error   "..clock(r.error),
  fmt("%d late   /   %d early",r.late,r.early),
  fmt("%d close to plan",r.n-r.late-r.early),
  "Late or early by at least","10 seconds and 10%.",
  r.skipped.." filtered out of accuracy.","Review samples in Results."})
end
function ns:DrawSwitchForecast(ui,v)
 local p=self:FarmProfile()
 local rows=self:SwitchAccuracy()
 local options=self:YieldSwitchRows()
 for _,r in ipairs(rows) do
  r.metric=r.n>0 and clock(r.error) or "--"
  r.sub=r.n>0 and fmt("%d completed   /   median %s",r.n,drift(r.drift)) or (r.skipped>0 and "All samples filtered" or "Waiting for a completed switch")
 end
 for _,r in ipairs(options) do
  local f=r.forecast
  if f then
   r.label=r.name
   r.metric="+"..clock(f.added)
   r.sub=fmt("%d trips   /   %d farm runs   /   %s",f.trips,f.farms,r.reason)
   rows[#rows+1]=r
  end
 end
 v.forecastRev=self.sampleRevision
 v.forecastList,v.forecastHead,v.forecastOn=p.results,p.results[1],p.switchBuffer
 v.forecastState=p.results[1] and p.results[1].state
 local msg=#rows>3 and "Median errors above, current route buffers below. Refresh after travel or loot." or
  "Median absolute errors. Start a session with comparable circuits for route buffers."
 local function describe(r) show(ui,r) end
 ui:list(rows,msg,"View",describe,describe)
end
