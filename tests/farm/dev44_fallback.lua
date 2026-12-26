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
cmd("coach 30 gather 8838x5,8839x5,13464x5")
click("Zones");click("Start session");click("Track run")
local s=n.farmSession
local run=s.zoneRun
assert(#run.legs==2 and run.legs[1].map==1425 and run.legs[2].map==1435)
local saved={}
for name,maps in pairs(n.foreverNodes) do
 local id=n.nodes[name] and n.nodes[name][3]
 if id==8838 or id==13464 then
  saved[name]={maps[map]}
  maps[map]=id==8838 and {20,20} or {80,80}
 end
end
cmd("coach sweep");click("Switch");click("Switch");click("Live")
local original=n.route
click("Empty");click("Empty")
local function choices()
 local localRows,msg,live=n:PreviewCoachDetour()
 assert(#localRows==0 and live,msg)
 return n:CoachFallbacks(live)
end
local rows=choices()
assert(#rows==2 and rows[1].waiting and rows[2].map==1435 and not rows[2].travel)
assert(n:SetCoachTrip(1435,31,0))
assert(#choices()==1 and not n:StartCoachLoop(rows[2]))
assert(n:SetCoachTrip(1435,2,35))
rows=choices()
assert(rows[2].firstPass==120 and rows[2].cost==35)
assert(n:SetCoachTrip(1435,1,45) and not n:StartCoachLoop(rows[2]))
assert(n:SetCoachTrip(1435,0,0))
click("Detour")
assert(button("Remind") and button("Switch") and message("No local detour."))
click("Remind");assert(s.coachReturns[1] and n.route==original)
click("Detour");click("Mute");assert(not s.coachReturns[1])
cmd("coach detour");click("Switch");assert(n.route==original and message("Travel unknown"))
click("Cancel");assert(n.route==original)
local stale=choices()[2]
loot(8839,1);assert(not n:StartCoachLoop(stale))
cmd("coach detour");click("Switch");click("Switch")
assert(n.route~=original and n.route.mapID==1435 and s.coachTrip and run==s.zoneRun and s.coachReturns[1])
local other=n.route
assert(n:CoachRunHint(n:FarmProfile().coach,s):find("Farming 2/2"))
assert(not n:CoachReturnIndex(1))
local lines,printFn={},n.Print
n.Print=function(_,m)lines[#lines+1]=m end
local search=n.CoachLoopPins
n.CoachLoopPins=function()error("background pin search")end
advance(299);n:CoachTick(s,true)
assert(not n:CoachReturnIndex() and #lines==0)
advance(2);n:CoachTick(s,true);n:CoachTick(s,true)
assert(#lines==1 and lines[1]:find("/fgs coach return 1") and n:CoachReturnIndex()==1)
n.Print=printFn;n.CoachLoopPins=search
cmd("coach return 1")
assert(button("Switch") and n.route==other and n.CoachHave(s,8839)==1)
click("Switch");assert(n.route==other)
click("Switch");assert(n.route.mapID==1425 and s.zoneRun==run)
assert(not n:CoachReturnIndex())
cmd("coach return off");assert(not s.coachReturns)
assert(n:CoachEmpty():find("recorded"))
cmd("coach detour");click("Remind")
assert(s.coachReturns and s.coachReturns[1])
loot(8838,5);loot(13464,5);n:CoachTick(s,true)
assert(not n:CoachReturnIndex())
for name,v in pairs(saved) do n.foreverNodes[name][map]=v[1] end
cmd("farm stop");n:StopRoute();clean(n)
print("DEV14 fallback preview, budget, stale travel, mute, transit, reminder, return review and completion passed")
