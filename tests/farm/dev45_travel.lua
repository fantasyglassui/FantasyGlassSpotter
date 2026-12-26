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
local p=n:FarmProfile()
local c=p.coach
cmd("coach travel");clean(n)
assert(button("Cycle") and button("Bypass") and not n:FarmTravelReport())
click("Cycle");assert(n.FarmSpeed(p)==11.2)
click("Cycle");assert(n.FarmSpeed(p)==14)
click("Cycle");assert(n.FarmSpeed(p)==7)
cmd("coach speed 201");assert(not p.mounted)
cmd("coach speed 75");assert(n.FarmSpeed(p)==12.25)
cmd("coach speed 0")
cmd("coach 30 gather 8838x5,13464x5")
cmd("farm start")
local s=assert(n.farmSession)
n.db.settings.record=true
n.db.settings.routeAutoAdvance=true
local function start(points)
 n:StartRoute({[map]=points},"Timing",{mapID=map,wholeZone=true,kind="item"})
 return assert(n.route)
end
local r=start({{x=.2,y=.2},{x=.27,y=.2}})
assert(#r.stops==2 and r.idx==1)
local a,b=r.stops[1],r.stops[2]
local function arrive() n:CheckFarmArrival(map,x,y) end
local q=n:FarmTravelReport()
assert(q.score==17 and q.confidence=="Low" and not q.remainingNet)
r.terrainMap=map;r.terrainCursor=1;r.terrainPath={{x=.2,y=.3},{x=.2,y=.2}}
q=n:FarmTravelReport()
assert(q.source=="Terrain" and math.abs(q.yards-600)<.01)
r.terrainCursor=2;assert(n:FarmTravelReport().yards<.01)
n:CacheFarmTerrain(map,a,b,420)
assert(n:FarmTravelReport().stats.graph==1)
arrive();assert(r.idx==2 and r.travelSample)
for i=1,6 do
 local target=r.idx
 local goal=r.stops[target].x
 local origin=x
 for j=1,40 do
  x=origin+(goal-origin)*j/40
  advance(1);arrive()
  if r.idx~=target then break end
 end
 assert(target~=r.idx)
end
q=n:FarmTravelReport()
assert(q.stats.learned==2 and q.confidence=="Measured")
local v,yd,kind,count=n:TravelEdge(map,a,b,280)
assert(count==3 and kind=="Learned" and v>=30 and v<=40 and yd==420)
p.cost=1000
s.expense=500
cmd("farm price 8838 10000");loot(8838,3)
assert(not n:FarmTravelReport().remainingNet)
advance(300);arrive()
assert(not r.travelSample)
q=n:FarmTravelReport()
assert(q.remainingNet and q.left>0 and q.proceeds>0)
assert(math.abs(q.finalNet-(q.proceeds-500+q.proceeds*q.left/q.elapsed-q.stats.cost*q.left/q.stats.seconds))<.001)
cmd("coach travel");clean(n)
assert(message("Remaining net") and message("Route efficiency"))
n.db.settings.record=false
assert(n:FarmTravelReport().stats.learned==0 and not n:FarmTravelReport().remainingNet)
n.db.settings.record=true
cmd("coach speed 100")
assert(n:FarmTravelReport().stats.learned==0)
n:BeginTravelLeg(r,a,a,GetTime())
assert(r.travelSample)
UnitAffectingCombat=function()return true end
arrive();assert(not r.travelSample);UnitAffectingCombat=nil
n:BeginTravelLeg(r,a,a,GetTime())
n:PauseFarmRoute();assert(not r.travelSample and not n:DeferFarmStop(r,true))
n:ResumeFarmRoute()
n:BeginTravelLeg(r,a,a,GetTime())
n:RouteStep(1);assert(not r.travelSample)
cmd("coach speed 0")
assert(n:FarmTravelReport().stats.learned==2)
-- Cross-zone speed partitions, legacy key, zone-only low confidence and manual override.
map=1435
r.coachPlan,r.coachSource=c.key,"gTest"
for _,id in ipairs({"gOne","gTwo"}) do
 c.trips["1435/1425/w/"..id]={origin=1435,dest=1425,source=id,mounted=false,times={55,65},at=time()}
end
assert(not n:DeferFarmStop(r,true))
assert(n:FarmTravelReport().source=="Zone estimate" and n:FarmTravelReport().approach==60)
assert(not n:CoachTripEstimate(map,{map=1425,source="gTest"}))
cmd("coach speed 100");assert(not n:FarmTravelReport().approach)
for i=1,3 do
 map=1435;n:BeginCoachTrip(s);assert(s.coachTrip)
 for j=1,4 do advance(10);if j==4 then map=1425;x=.2 end;n:CoachInTransit(s,GetTime()) end
 assert(not s.coachTrip)
end
map=1435;assert(n:FarmTravelReport().approach==40)
cmd("coach speed 60");assert(not n:FarmTravelReport().approach)
cmd("coach trip 1425 1.5 50");assert(n:FarmTravelReport().approach==90)
cmd("coach trip 1425 0")
map=1425
r=start({{x=.32,y=.2},{x=.5,y=.2},{x=.72,y=.2}})
local old=r.stops[1]
p.adaptive=true
r.terrainStatus="no path"
arrive();advance(46);arrive()
assert(r.stops[1]~=old and r.stops[3]==old and old.avoidUntil>GetTime() and #r.stops==3)
assert(r.recoveryMessage=="Path blocked. Stop deferred.")
cmd("coach travel");click("Bypass")
assert(#r.stops==3 and r.stops[1].x==.72)
assert(not n:DeferFarmStop(r,true))
advance(121);r.idx=3
cmd("coach bypass");assert(r.idx==1 and #r.stops==3)
r=start({{x=.3,y=.4}})
assert(not n:DeferFarmStop(r,true))
assert(not n:FarmTravelReport().score)
local function probe()
 local oldSale=n.FarmSale
 n.FarmSale=function()return {}end
 local report=n:FarmTravelReport()
 assert(not report.remainingNet and report.unknown>0)
 n.FarmSale=oldSale
end
probe()
r=start({{x=.32,y=.2},{x=.41,y=.2},{x=.62,y=.2}})
old=r.stops[1]
r.terrainStatus="unavailable"
arrive();advance(46);arrive()
assert(r.stops[1]==old and not old.avoidUntil)
cmd("coach travel")
n:RouteStep(1)
local target=r.stops[r.idx]
click("Bypass");assert(target==r.stops[r.idx] and not target.avoidUntil)
cmd("coach speed 0")
for _,leg in pairs(p.legs) do
 local original=leg.times
 leg.times={5,30,50}
 assert(select(3,n:TravelEdge(1425,a,b,280))~="Learned" or select(3,n:TravelEdge(1425,b,a,280))~="Learned")
 leg.times=original
end
p.legs.bad={times={0/0},at=time()}
local scratch={}
local raw={legs={}}
for i=1,300 do
 raw.legs[i.."/0/0.20000,0.20000/0.27000,0.20000"]={at=time(),times={30,0/0,32,33,34,35,36,37,38}}
end
n:CleanFarmTravel(scratch,raw)
local total=0
for _,leg in pairs(scratch.legs) do total=total+1;assert(#leg.times==6) end
assert(total==256)

cmd("coach speed 100")
logout(n,emit)
n,cmd,emit,advance=boot("../")
p=n:FarmProfile()
assert(not p.legs.bad and n.FarmSpeed(p)==14)
assert(n:CoachTripEstimate(1435,{map=1425,source="gTest"})==40)
cmd("coach speed 0")
assert(select(3,n:TravelEdge(1425,a,b,280))=="Learned")
assert(n:ZoneTravelEstimate(1435,1425)==60)
clean(n)
print("DEV15 travel learning, confidence, terrain, speed, costs, bypass, cross-zone estimates and reload passed")
