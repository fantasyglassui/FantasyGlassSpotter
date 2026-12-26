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
cmd("coach 30 gather 8838x5,13464x5")
click("Zones");click("Start session");click("Track run")
local s=n.farmSession
local original=s.zoneRun
local profile=n:FarmProfile()
local saved={}
for name,maps in pairs(n.foreverNodes) do
 local id=n.nodes[name] and n.nodes[name][3]
 if id==8838 or id==13464 then
  saved[name]={maps[map]}
  maps[map]=id==8838 and {20,20} or {80,80}
 end
end
local function sweep(avoid) return n:CoachLoops(1,avoid,true) end
local function first() return assert(sweep()[1]) end
assert(#n:CoachLoops()==0 and #sweep(true)==0)
local row=first()
local speed=profile.mounted and 11.2 or 7
assert(row.travel<.01 and math.abs(row.firstPass-3000/speed)<.001)
assert(#row.preview==2 and row.preview[1].x==.2 and row.legs[2].ids[1]==13464)
assert(math.abs(row.lap-2*row.walk)<.001 and row.order==first().order)
local clock=s.start
s.start=GetTime()-1800+row.firstPass-.5
assert(#sweep()==0 and not n:StartCoachLoop(row))
s.start=clock
x=.35;assert(not n:StartCoachLoop(row))
x,y=.8,.8;assert(first().order~=row.order and not n:StartCoachLoop(row))
x,y=.2,.2
map=1435
local far=first()
assert(not far.firstPass and not far.travel and far.walk>0 and #sweep(true)==0)
s.start=GetTime()-1799;assert(#sweep()==0);s.start=clock
assert(n:SetCoachTrip(1425,29,50));assert(#sweep()==0)
assert(n:SetCoachTrip(1425,2,50))
assert(first().firstPass==120+row.walk and not n:StartCoachLoop(far))
map=1425
for name in pairs(saved) do
 if n.nodes[name][3]==13464 then n.foreverNodes[name][map]={20.1,20.1} end
end
local merged=first()
assert(#merged.preview==1 and #merged.points==2 and #merged.legs[1].ids==2)
assert(merged.walk==0 and merged.lap==0 and not n:StartCoachLoop(row))
for name in pairs(saved) do
 if n.nodes[name][3]==13464 then n.foreverNodes[name][map]={80,80} end
end
click("Backups");click("Loops");assert(not button("Switch"))
click("Sweep");assert(button("Switch") and message("To last stop"))
click("Avoid here");assert(not button("Switch"))
click("Avoid here");click("Sweep");assert(not button("Switch"))
profile.heat=true
cmd("coach sweep")
assert(button("Sweep") and button("Switch") and message("To last stop"))
local preview=n:FarmPreview(UIParent)
preview(map,row.preview)
local count=#frames
for i=1,20 do preview(map,row.preview) end
assert(count==#frames)
preview(nil)
local lines={}
GameTooltip={SetOwner=function()end,SetText=function()end,AddLine=function(_,t)lines[#lines+1]=t end,Show=function()end}
local control=button("Switch")
control.scripts.OnEnter(control)
local text=table.concat(lines," ")
assert(text:find("8838") and text:find("13464"))
GameTooltip=nil
local search=n.CoachSweepSets
n.CoachSweepSets=function()error("background sweep search")end
for i=1,30 do tick() end
n.CoachSweepSets=search
click("Switch");assert(not n.route)
click("Refresh");click("Switch");assert(not n.route)
click("Switch")
local route=n.route
assert(route and route.coachSource==row.source and s.zoneRun==original and n.farmSession==s)
for i,p in ipairs(row.preview) do assert(route.stops[i].x==p.x and route.stops[i].y==p.y) end
assert(button("Active") and not n:StartCoachLoop(row))
loot(8838,5)
assert(not n:StartCoachLoop(row) and #first().ids==1 and n.route==route)
click("Back");assert(not button("Sweep"))
for name,v in pairs(saved) do n.foreverNodes[name][map]=v[1] end
cmd("farm stop");n:StopRoute();clean(n)
-- A multi-drop pin removes the need for two separate visits.
local pins={{key=1,u=0,v=0,ids={[1]=true}},{key=2,u=10,v=0,ids={[1]=true,[2]=true}}}
local sets=n:CoachSweepSets(pins,{1,2},{u=0,v=0})
assert(#sets==1 and #sets[1]==1 and sets[1][1].key==2)
assert(#n:CoachSweepSets(pins,{1,2,3},nil)==0)
print("DEV11 sweep preview, budget, coverage, travel uncertainty, controls and route confirmation passed")
