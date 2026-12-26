-- Real addon TOCs with mock client events and the v36 community tables.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,_,frames=boot("../")
local map=1425
local function pos()return map,.4,.5 end
n.PlayerMapPos=pos
local function button(label)
 for _,b in ipairs(frames) do
  if b.kind=="Button" and b.shown and b.parent and b.parent.shown and b:GetText()==label and b.scripts.OnClick then
   return b
  end
 end
end
local function click(label)
 local b=assert(button(label),label)
 b.scripts.OnClick(b);clean(n)
end
local function tick()
 local f=FantasyGlassSpotterFarmDashboard
 advance(1);f.scripts.OnUpdate(f,1);clean(n)
end
local function loot(id,amount,line)
 return n:RecordFarmLoot("You receive |Hitem:"..id.."|h[Material]|hx"..amount..".",line)
end
local function says(t)
 for _,w in ipairs(frames) do
  if w.kind=="FontString" and tostring(w.text):find(t,1,true) then return true end
 end
end
local herbs="8838x5,8839x5,13464x5"
cmd("coach 30 gather "..herbs)
click("Zones")
assert(not n:TrackCoachRun())
click("Start session")
local s=n.farmSession
local c=n:FarmProfile().coach
local preview=n:CoachZones()
map=1435
assert(not n:TrackCoachRun(preview) and not s.zoneRun)
map=1425
click("Refresh");click("Track run")
assert(s.zoneRun and #s.zoneRun.legs==2 and s.zoneStep==1 and not n.route)
assert(button("Next farm") and button("Untrack"))
local run=s.zoneRun
assert(run.legs[1].map==1425 and run.legs[2].map==1435 and not run.legs[1].route)
assert(not n:TrackCoachRun())
click("Next farm")
assert(not n.route)
click("Switch");assert(not n.route);click("Switch")
local old=n.route
assert(old and old.mapID==1425 and n.farmSession==s)
click("Zones")
local lines={}
local out=n.Print
n.Print=function(_,t)lines[#lines+1]=t end
local compare,solve=n.CoachCompare,n.CoachZoneOrder
n.CoachCompare=function()error("background route search")end
n.CoachZoneOrder=function()error("background zone search")end
assert(loot(8838,3,101));assert(not loot(8838,3,101))
assert(loot(13464,6,102));tick()
assert(s.zoneStep==1 and #lines==0 and s.loot[8838]==3 and says("2 left"))
assert(loot(8838,2,103))
for i=1,15 do tick() end
assert(#lines==1 and lines[1]:find("/fgs coach next") and s.zoneStep==2)
assert(s.zoneRun==run and n.route==old and n:CoachRunHint(c,s):find("2/2"))
assert(loot(8838,7,104) and #lines==1)
n.CoachCompare=compare;n.CoachZoneOrder=solve
n.Print=out
local r,_,at=n:CoachRunRows()
assert(at==2 and r[1].done and not r[2].done)
assert(not n:CoachRunChoice(n:CoachCompare(),1))
assert(n:SetCoachTrip(1435,120,0))
assert(not n:CoachRunChoice(n:CoachCompare()))
click("Next farm")
assert(button("Untrack") and not button("Switch") and n.route==old)
assert(n:SetCoachTrip(1435,2,0))
local rows=n:CoachCompare()
assert(rows[n:CoachRunChoice(rows)].map==1435)
-- Clean logout from the completed zone must not restore obsolete waypoints.
logout(n,emit)
assert(c.checkpoint and c.checkpoint.zones and not c.checkpoint.route)
advance(90)
n,cmd,emit,advance,_,frames=boot("../")
n.PlayerMapPos=pos
c=n:FarmProfile().coach
assert(not n.route and not n.farmSession and c.checkpoint.zones)
cmd("coach resume")
s=n.farmSession
assert(s and s.zoneRun and s.zoneStep==2 and not n.route)
assert(n.CoachHave(s,8838)==12 and not s.loot[8838])
cmd("coach next");assert(not n.route)
click("Switch");assert(not n.route);click("Switch")
assert(n.route and n.route.mapID==1435 and s.coachTrip)
local route=n.route
local output={}
n.Print=function(_,t)output[#output+1]=t end
assert(loot(8839,5,105))
assert(s.zoneStep==3 and #output==1 and output[1]:find("All zone targets met"))
assert(n.route==route and n.farmSession==s and not n:CoachRunChoice({}))
click("Zones");assert(not button("Next farm"))
click("Untrack");assert(not s.zoneRun and s==n.farmSession and n.route==route)
cmd("farm stop");cmd("route stop")
clean(n)
-- Out-of-order loot must skip a completed later zone without steering.
cmd("coach 30 gather "..herbs);cmd("farm start");cmd("coach track")
s=n.farmSession
assert(s.zoneRun and not n.route)
assert(loot(8839,5,201))
assert(s.zoneStep==1 and n:CoachRunRows()[2].done)
cmd("coach stay")
local before=#output
assert(loot(8838,5,202));assert(loot(13464,5,203))
assert(s.zoneStep==3 and #output==before)
cmd("coach untrack");assert(not s.zoneRun)
cmd("farm stop")
-- A duration-only change preserves assignments. Target edits invalidate them.
for _,m in ipairs({{"Loot","2589,2592,4306,4338,14047"},{"Skin","2318,2319"},{"Gather",herbs}}) do
 assert(n:CoachPlan(m[2],30,m[1]))
 cmd("farm start")
 assert(n:TrackCoachRun())
 s=n.farmSession
 local list=s.zoneRun
 assert(n:CoachPlan(m[2],40,m[1]) and list==s.zoneRun)
 local current=n:CoachCompare()
 for i,leg in ipairs(list.legs) do
  local j=n:CoachRunChoice(current,i)
  assert(j and current[j].map==leg.map)
 end
 n.db.settings.record=false
 assert(not n:CoachRunChoice(current));n.db.settings.record=true
 s.start=GetTime()-2400
 assert(not n:CoachRunChoice(current));s.start=GetTime()
 assert(n:CoachPlan("8839x11",40,"Gather") and not s.zoneRun)
 cmd("farm stop")
end
assert(n:CoachPlan(herbs,30,"Gather"))
cmd("farm start");assert(n:TrackCoachRun())
s=n.farmSession
local have={[8838]=0,[8839]=0,[13464]=0}
local function invalid(legs)
 assert(not n:CopyCoachRun(c,{digest=n.fieldIndex.digest,legs=legs},have,true))
end
invalid(false)
invalid({{map=1425,ids={8838,13464}}})
invalid({{map=1425,ids={8838,13464,8839}}})
invalid({{map=1425,ids={8838,13464}},{map=1435,ids={8839,8839}}})
invalid({{map=1425,ids={8838,13464}},{map=1425,ids={8839}}})
invalid({[2]={map=1425,ids={8838,13464}}})
invalid({{map=1435,ids={"bad"}}})
assert(not n:CopyCoachRun(c,{digest=string.rep("a",64),legs=s.zoneRun.legs},have,true))
cmd("coach off");assert(not s.zoneRun)
cmd("farm stop")
cmd("coach 30 gather "..herbs);cmd("farm start");click("Zones");click("Track run")
cmd("farm stop");tick();assert(not button("Next farm") and not button("Untrack"))
-- A stale pack drops only assignments. A new session retains the saved counts.
cmd("farm start");cmd("coach track");assert(loot(8839,1,301))
logout(n,emit)
assert(c.checkpoint and c.checkpoint.zones)
c.checkpoint.zones.digest=string.rep("b",64)
FantasyGlassSpotterFarmDB.coach.checkpoint.zones.digest=c.checkpoint.zones.digest
n,cmd,emit,advance,_,frames=boot("../");n.PlayerMapPos=pos
assert(n:CoachResume())
assert(n.CoachHave(n.farmSession,8839)==1 and not n.farmSession.zoneRun)
clean(n)
print("DEV07 zone checklist, progress, notifications, reload, route consent, source checks and invalidation passed")
