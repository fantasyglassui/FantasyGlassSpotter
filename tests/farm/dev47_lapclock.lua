-- Use the full client harness, real v36 routes and synthetic loot events.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,_,frames=boot("../")
local map,x,y=1425,.2,.2
local function pos() return map,x,y end
n.PlayerMapPos=pos
local function button(label,which)
 local found=0
 for _,b in ipairs(frames) do
  if b.kind=="Button" and b.shown and b.parent and b.parent.shown and b:GetText()==label and b.scripts.OnClick then
   found=found+1
   if found==(which or 1) then return b end
  end
 end
end
local function click(label,which)
 local b=assert(button(label,which),label)
 b.scripts.OnClick(b);clean(n)
end
local function loot(id,amount)
 assert(n:RecordFarmLoot("You receive |Hitem:"..id.."|h[Material]|hx"..amount.."."))
end
local function message(text)
 for _,w in ipairs(frames) do
  if w.kind=="FontString" and tostring(w.text):find(text,1,true) then return true end
 end
end
n.MapYards=function()return 4000,3000 end
local function draw()
 local f=FantasyGlassSpotterFarmDashboard
 f.scripts.OnUpdate(f,1)
 clean(n)
end
local function check()
 n:CheckFarmArrival(map,x,y)
 clean(n)
end
local function step(t)
 for i=1,t do advance(1);check() end
end
local function visit(q,t)
 step(t-1);x,y=q.x,q.y
 advance(1);check()
end
local function near(a,b)assert(math.abs(a-b)<.001,tostring(a).." vs "..b)end
local function load(stops)
 assert(n:LoadRoute({mapID=1425,label="Lap timer",kind="item",stops=stops},true))
 return n.route
end
local pts={{x=.2,y=.2},{x=.235,y=.2},{x=.235,y=.235}}
local p=n:FarmProfile()
n.db.settings.routeAutoAdvance=true
n.db.settings.record=true
cmd("coach laps");clean(n)
assert(button("Time laps") and not n:StartLapClock())
cmd("coach 5 gather 8838x4,13464x4")
cmd("farm start")
assert(not n:StartLapClock())
load({pts[1]});assert(not n:StartLapClock())
load({pts[1],pts[1]});assert(not n:StartLapClock())
local r=load(pts)
assert(n:SaveFarmRoute("Clock"))
n.db.settings.routeAutoAdvance=false;assert(not n:StartLapClock())
n.db.settings.routeAutoAdvance=true
cmd("coach lap");click("Splits")
click("Time laps")
local a=assert(n.lapClock)
assert(not n:StartLapClock() and not a.start and button("Stop timer"))
loot(8838,6)
check()
assert(a.start and a.units==0 and a.expected==2 and r.idx==2)
near(a.planned,84)
loot(8838,3);loot(765,12)
visit(pts[2],30)
assert(#a.splits==1 and a.splits[1].units==3)
local msg,left,shift,budget=n:LapClockPace()
near(shift,2);near(left,56);near(budget,270)
assert(msg:find("behind"))
draw();assert(message("Live   /   Leg 1"))
loot(13464,1)
visit(pts[3],20)
assert(not n.lastTimedLap and r.idx==1)
visit(pts[1],35)
local last=assert(n.lastTimedLap)
assert(last.elapsed==85 and last.count==1 and last.slow==1 and last.units==4 and a.units==0)
assert(a.count==1 and #a.splits==0 and r.idx==2 and r.laps==1)
draw();click("Last lap")
assert(message("Last completed lap") and message("Last   /   Leg 3"))
local h=n:FarmLapHistory()
assert(h.best==85 and h.median==85 and h.n==1)
visit(pts[2],25);visit(pts[3],18);visit(pts[1],31)
last=n.lastTimedLap
assert(last.elapsed==74 and last.improved and last.units==0 and last.count==2)
h=n:FarmLapHistory()
assert(h.n==2 and h.best==74 and h.last==74 and h.median==79.5)
draw();click("Stop timer")
assert(not n.lapClock and n:FarmLapHistory().n==2)
assert(n.db.savedRoutes.Clock.stops[2].x==pts[2].x and n.db.farmResume.idx==r.idx)
cmd("coach speed 60");assert(not n:FarmLapHistory())
cmd("coach speed 0");assert(n:FarmLapHistory().last==74)
load({pts[1],pts[3],pts[2]});assert(not n:FarmLapHistory())
-- Interruptions must neither credit a partial lap nor block the route action.
local function arm()
 x,y=.2,.2;r=load(pts)
 cmd("coach laps start")
 assert(n.lapClock);check();assert(n.lapClock.start)
end
local function interrupted()
 assert(not n.lapClock and n.lastTimedLap==last)
end
arm();n:RouteStep(1);interrupted()
arm();n:PauseFarmRoute();interrupted()
arm();n:EditRoute(true);interrupted();n:EditRoute(false)
arm();cmd("coach speed 100");interrupted();cmd("coach speed 0")
arm();n:StopRoute();interrupted()
arm();map=1435;check();interrupted();map=1425
arm();advance(11);check();interrupted()
arm();visit(pts[2],1);interrupted()
arm();cmd("coach bypass");interrupted()
arm();n.db.settings.record=false;check();interrupted();assert(not n:FarmLapHistory());n.db.settings.record=true
arm();n.db.settings.routeAutoAdvance=false;check();interrupted();n.db.settings.routeAutoAdvance=true
arm();n:LoadRoute({mapID=map,stops=pts},true);interrupted()
arm();cmd("coach off");check();interrupted()
arm();cmd("farm stop");interrupted()
cmd("farm start")
-- A skipped depleted gathering point cancels a timer even without a manual click.
arm()
local old=n.StopPicked
r.node="Test"
n.StopPicked=function(_,_,_,point)return point==r.stops[3] end
visit(pts[2],23);interrupted();assert(r.idx==1)
n.StopPicked=old
-- Enforce the rolling window, verify all-loot mode and deadline warnings.
arm()
for i=1,9 do
 loot(765,2)
 visit(pts[2],20+i);visit(pts[3],15);visit(pts[1],25)
 assert(n.lastTimedLap.units==2 and not n.lastTimedLap.targets)
end
h=n:FarmLapHistory()
assert(h.n==7 and h.best==63 and h.last==69 and h.median==66)
cmd("coach laps stop")
cmd("coach 5 gather 8838x4,13464x4")
arm()
assert(n:LapClockPace():find("Over budget"))
cmd("coach laps stop")
cmd("farm stop");cmd("farm start")
x,y=.2,.2
r=load(pts)
local m=n:PreviewFarmLap()
local b=assert(n:LapBudget(m))
assert(b.laps==4 and b.n==7 and b.median==66)
near(b.slack,36);near(b.shortfall,30)
cmd("coach lap");clean(n);assert(message("Full laps at recent pace"))
local v=p.lapHistory[n.lastTimedLap.key]
local keep=v.times;v.times={600,640}
assert(not n:LapBudget(m))
v.times={600,640,1800};assert(not n:LapBudget(m));v.times=keep
n.db.settings.record=false;assert(not n:LapBudget(m));n.db.settings.record=true
x=.13
local travel=n:PreviewFarmLap()
b=n:LapBudget(travel);near(travel.approach,40);assert(b.laps==3)
cmd("coach laps start")
x=.2;check();cmd("coach laps");clean(n)
cmd("coach laps stop")
-- The view can still receive a click before the next dashboard tick.
click("Stop timer");assert(not n.lapClock)
local savedKey=n.lastTimedLap.key
p.lapHistory.bad={at=time(),times={40}}
p.lapHistory["12/0/"..string.rep("0",24)]={at=time()-2592001,times={40}}
p.lapHistory["12/10/"..string.rep("0",24)]={at=time(),times={-1,0/0,math.huge}}
logout(n,emit)
n,cmd,emit,advance=boot("../");n.PlayerMapPos=pos
p=n:FarmProfile()
local k=0
for id in pairs(p.lapHistory) do k=k+1;assert(id==savedKey) end
assert(k==1 and not n.lapClock and not n.lastTimedLap)
local raw={lapHistory={}}
for i=1,30 do
 raw.lapHistory[i.."/60/"..string.rep("001000",4)]={at=time(),times={15,23,25,32,41,55,68,72}}
end
local scratch={};n:CleanLapHistory(scratch,raw)
local retained=0
for _,value in pairs(scratch.lapHistory) do retained=retained+1;assert(#value.times==7)end
assert(retained==16)
load(pts)
assert(n:FarmLapHistory().best==63)
clean(n)
print("DEV17 automatic splits, baseline, personal loot, interruptions, history cap, route safety and reload passed")
