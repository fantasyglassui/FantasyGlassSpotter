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
local function tick()
 local f=FantasyGlassSpotterFarmDashboard
 advance(1);f.scripts.OnUpdate(f,1);clean(n)
end
local function loot(id,amount)
 assert(n:RecordFarmLoot("You receive |Hitem:"..id.."|h[Material]|hx"..amount.."."))
end
local function message(text)
 for _,w in ipairs(frames) do
  if w.kind=="FontString" and tostring(w.text):find(text,1,true) then return true end
 end
end
assert(not n:CoachLiveStops() and not n:PreviewCoachTrim())
cmd("coach 30 gather 8838x5,8839x5,13464x5")
click("Zones");click("Start session");click("Track run")
local s=n.farmSession
local original=s.zoneRun
local saved={}
for name,maps in pairs(n.foreverNodes) do
 local id=n.nodes[name] and n.nodes[name][3]
 if id==8838 or id==13464 then
  saved[name]={maps[map]}
  maps[map]=id==8838 and {20,20} or {80,80}
 end
end
cmd("coach sweep");click("Switch");click("Switch")
local route=n.route
assert(#route.stops==2 and n:CoachLiveStops().removable==0)
assert(not n:PreviewCoachTrim())
click("Live");assert(message("Stop 1/2") and not button("Trim"))
local collect=n.CoachLoopPins
n.CoachLoopPins=function()error("unexpected background scan")end
n:RouteStep(1);tick();assert(message("Stop 2/2"))
loot(8838,3);tick()
assert(not button("Trim") and message("2 left"))
loot(8838,2);tick()
assert(button("Trim") and message("1 pin to trim"))
for i=1,20 do tick() end
n.CoachLoopPins=collect
local model=assert(n:CoachLiveStops())
assert(model.done==1 and model.removable==1 and model.rows[1].left==0)
local candidate=assert(n:PreviewCoachTrim())
assert(math.abs(candidate.trim.before-6000)<.01 and candidate.trim.after==0)
assert(#candidate.points==1 and candidate.points[1].x==.8 and route==n.route)
click("Trim");assert(button("Apply") and button("Cancel"))
click("Apply");assert(n.route==route)
loot(2589,1);tick();assert(button("Apply"))
click("Cancel");assert(n.route==route and button("Trim"))
click("Trim");click("Apply")
n:RouteStep(1)
assert(not n:StartCoachLoop(candidate))
tick();assert(not button("Apply") and button("Trim") and n.route==route)
-- Stop order changes are safe to display. Manual geometry changes are not.
local a=route.stops
a[1],a[2]=a[2],a[1];tick()
assert(n:CoachLiveStops(model.memo).rows[1].left==5)
a[1],a[2]=a[2],a[1];tick()
local px=a[1].x
a[1].x=.4
assert(not n:CoachLiveStops() and not n:StartCoachLoop(candidate))
a[1].x=px
local source=route.coachSource
for _,q in ipairs({"l0,000000001","l3,1","l3,000000001000000001","l3,"..string.rep("9",117),"m1","l31,000000010"}) do
 route.coachSource=q;assert(not n:CoachLiveStops())
end
route.coachSource=source
n.routeEditing=true;assert(not n:PreviewCoachTrim());n.routeEditing=nil
n:PauseFarmRoute();assert(not n:PreviewCoachTrim());n:ResumeFarmRoute()
local stamp=n.ForeverGatheringDigest
n.ForeverGatheringDigest=nil;assert(not n:CoachLiveStops());n.ForeverGatheringDigest=stamp
local t=s.start
s.start=GetTime()-1800;assert(n:CoachLiveStops().expired and not n:PreviewCoachTrim());s.start=t
local start=s.start
cmd("coach live");click("Trim");click("Apply");click("Apply")
assert(n.route~=route and n.route.coachSource==candidate.source and #n.route.stops==1)
assert(n.route.stops[1].x==.8 and not button("Trim"))
assert(n.farmSession==s and s.start==start and s.zoneRun==original and n.CoachHave(s,8838)==5)
local trimmed=n.route
loot(13464,5);tick()
assert(button("Next farm") and n:CoachLiveStops().finished and not n:PreviewCoachTrim())
click("Next farm");assert(n.route==trimmed and button("Switch"))
for name,v in pairs(saved) do n.foreverNodes[name][map]=v[1] end
cmd("farm stop");n:StopRoute()
-- Test a real pack route after reload.
map=1435
cmd("coach 30 gather 8839x5");cmd("farm start");assert(n:TrackCoachRun())
assert(n:StartCoachLoop(n:CoachLoops(1)[1]))
loot(8839,2)
logout(n,emit);advance(30)
n,cmd,emit,advance,_,frames=boot("../")
n.PlayerMapPos=pos
assert(n:CoachResume())
cmd("coach live")
assert(n:CoachLiveStops().rows[1].left==3 and not button("Trim"))
loot(8839,3);tick();assert(n:CoachLiveStops().finished and not button("Next farm"))
cmd("coach untrack");tick()
assert(not n:CoachLiveStops() and not button("Trim"))
clean(n)
print("DEV12 live stop tracking, cache, trimming, expiry, invalidation, next zone and reload passed")
