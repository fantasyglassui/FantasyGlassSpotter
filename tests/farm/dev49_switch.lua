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
local p=n:FarmProfile()
n.db.settings.record=true
cmd("coach decide");clean(n)
assert(#n:YieldSwitchRows()==0 and button("Undo switch"))
cmd("coach 30 gather 8838x10,13464x10")
local function route(m,a,b)
 return {mapID=m,label="Test",kind="item",stops={{x=a,y=.2},{x=b,y=.2}}}
end
local function sample(d,a,b,c,h)
 local v={times={},at=time()}
 for i,num in ipairs({a,b,c}) do
  v.times[i]=600
  n:SaveLapYield({mode="Gather",counts={[8838]=num,[13464]=h or num}},v,600)
 end
 p.lapHistory[n.LapCircuitKey(d,0)]=v
end
local base=route(map,.2,.25)
local better=route(map,.35,.235)
local remote=route(1435,.1,.15)
local function save(d,name)
 assert(n:LoadRoute(d,true))
 assert(n:SaveFarmRoute(name))
end
save(better,"Orchard")
save(remote,"Marsh")
save(base,"Home")
cmd("farm start")
local s=n.farmSession
s.expense=470
local started=s.start
assert(#n:YieldSwitchRows()==0)
sample(base,1,1,1);sample(better,2,2,2);sample(remote,5,5,5)
p.cost=1000
local function byName(name)
 for _,r in ipairs(n:YieldSwitchRows()) do if r.name==name then return r end end
end
local rows=n:YieldSwitchRows()
assert(#rows==3 and rows[1].q.active and rows[1].total==600)
local b=rows[2]
assert(b.eligible and b.entry==2 and math.abs(b.travel-20)<.01 and math.abs(b.fare-140)<.01)
assert(b.total==320 and b.gain==280 and b.safe==280)
assert(not rows[3].eligible and rows[3].reason=="Trip unknown")
-- Learned trips must match the destination source and travel direction.
local dest=n.db.savedRoutes.Marsh
dest.coachPlan,dest.coachSource=p.coach.key,"gMarsh"
p.coach.trips["1425/1435/w/gMarsh"]={times={88,90,92},at=time(),source="gMarsh",origin=1425,dest=1435}
local measured=byName("Marsh")
assert(measured.eligible and measured.basis=="3 trips" and measured.fare==nil and measured.travel==90)
dest.coachPlan=nil;dest.coachSource=nil
assert(not n:ApplyYieldSwitch(measured))
p.coach.trips={}
-- One unusual drop, missing coverage, and saving too little all suppress advice.
sample(better,1,1,12)
assert(byName("Orchard").reason=="Depends on one lap")
sample(better,4,4,4,0)
assert(byName("Orchard").reason=="Too few drops")
sample(better,2,2,2)
cmd("coach trip 1435 7.5 500")
assert(byName("Marsh").reason=="Small saving")
cmd("coach trip 1435 9 500");assert(not byName("Marsh").eligible)
cmd("coach trip 1435 1 500")
local far=byName("Marsh")
assert(far.eligible and far.gain==420 and far.fare==500 and far.basis=="Entered")
cmd("coach trip 1435 1 501")
assert(not n:ApplyYieldSwitch(far))
cmd("coach trip 1435 0")
assert(not n:ApplyYieldSwitch(far))
-- Match exact coordinates. Do not use the saved name alone.
b=byName("Orchard")
local d=n.db.savedRoutes.Orchard
d.stops[2].x=.31
assert(not byName("Orchard") and not n:ApplyYieldSwitch(b))
d.stops[2].x=.235
b=byName("Orchard");x=.34
assert(not n:ApplyYieldSwitch(b))
x=.2;advance(31)
assert(not n:ApplyYieldSwitch(b))
b=byName("Orchard");loot(765,3)
assert(not n:ApplyYieldSwitch(b))
b=byName("Orchard");cmd("coach speed 60")
assert(not n:ApplyYieldSwitch(b));cmd("coach speed 0")
b=byName("Orchard");n:PauseFarmRoute()
assert(not n:ApplyYieldSwitch(b));n:ResumeFarmRoute()
assert(not n:ApplyYieldSwitch(b))
-- Preserve current position in the original order, lap count, loot and session.
n.route.stops[1].avoidUntil=GetTime()+75
local avoided=n.route.stops[1].avoidUntil
n.route.idx=2;n.route.laps=4;n:RefreshFarmGuidance()
cmd("coach yield");click("Decide");draw()
assert(message("Stay on current circuit") and button("Switch"))
click("Switch");assert(n.route.saved=="Home")
advance(9);click("Switch");assert(n.route.saved=="Home")
click("Switch")
assert(n.route.saved=="Orchard" and n.route.idx==2 and n.db.farmResume.idx==2)
assert(n.route.stops~=d.stops and n.route.stops[1].x==.35)
assert(n.farmSession==s and s.start==started and s.loot[765]==3 and s.expense==470)
click("Undo switch")
assert(n.route.saved=="Home" and n.route.idx==2 and n.route.laps==4)
assert(n.route.stops[1].avoidUntil==avoided)
assert(not n:UndoYieldSwitch())
cmd("coach trip 1435 1 500")
assert(n:ApplyYieldSwitch(byName("Marsh")))
assert(n.route.mapID==1435 and n.db.farmResume.mapID==1435)
assert(n:UndoYieldSwitch() and n.route.mapID==1425)
cmd("coach trip 1435 0")
assert(n:StartLapClock())
assert(n:ApplyYieldSwitch(byName("Orchard")))
assert(not n.lapClock and n.farmSession==s)
n:RouteStep(1);assert(not n:UndoYieldSwitch())
assert(n:LoadSavedRoute("Home"))
assert(n:ApplyYieldSwitch(byName("Orchard")))
advance(61);assert(not n:UndoYieldSwitch())
assert(n:LoadSavedRoute("Home"))
-- A nominal gain can miss the deadline after leaving out a strong lap.
advance(1330)
sample(better,1,2,3)
assert(byName("Orchard").reason=="Deadline at risk")
sample(better,2,2,2)
advance(120)
assert(byName("Orchard").reason=="Over budget")
loot(8838,10);loot(13464,10)
assert(#n:YieldSwitchRows()==0)
cmd("farm stop");cmd("coach decide");clean(n)
logout(n,emit)
print("DEV19 switch costs, sensitivity, exact saved pins, cross-zone fares, stale previews, progress and undo passed")
