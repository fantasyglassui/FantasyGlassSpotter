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
assert(#n:PreviewCoachDetour()==0)
cmd("coach 30 gather 8838x5,13464x5")
click("Zones");click("Start session");click("Track run")
local s=n.farmSession
local run=s.zoneRun
local saved={}
for name,maps in pairs(n.foreverNodes) do
 local id=n.nodes[name] and n.nodes[name][3]
 if id==8838 or id==13464 then
  saved[name]={maps[map]}
  maps[map]=id==8838 and {20,20,21,20,30,20,40,20} or {80,80}
 end
end
cmd("coach sweep");click("Switch");click("Switch");click("Live")
local original=n.route
assert(original.stops[1].x==.2 and #original.stops==2)
assert(not button("Detour") and #n:PreviewCoachDetour()==0)
click("Empty",2);click("Empty",2)
assert(message("within 60 yards") and not s.stopReports)
-- Auto-advance can put the player on top of the previous stop.
n:RouteStep(1);tick()
click("Empty");assert(not s.stopReports)
click("Empty");assert(#s.stopReports==1 and button("Allow") and button("Detour"))
local stamp=s.stopReports[1].t
assert(n:CoachLiveStops().rows[1].untilTime==stamp+300)
local lines={}
GameTooltip={SetOwner=function()end,SetText=function()end,AddLine=function(_,line)lines[#lines+1]=line end,Show=function()end}
local b=button("Allow");b.scripts.OnEnter(b)
assert(table.concat(lines," "):find("300s left"));GameTooltip=nil
local function check()
 local choices=assert(n:PreviewCoachDetour())
 assert(#choices>0 and #choices<=3)
 for _,r in ipairs(choices) do
  assert(#r.ids==2 and r.firstPass and r.firstPass<1800)
  for _,p in ipairs(r.points) do assert(p.x>=.30) end
 end
 return choices[1]
end
local old=check()
assert(n:CoachEmpty(1):find("Already") and #s.stopReports==1)
click("Allow");assert(not button("Detour") and not n:StartCoachLoop(old))
click("Empty");click("Empty")
assert(s.stopReports[1].t==stamp and #s.stopReports==1 and #s.coach.empty==1)
click("Detour");click("Apply");click("Cancel");assert(n.route==original)
old=check()
n.db.settings.record=false;assert(#n:PreviewCoachDetour()==0);n.db.settings.record=true
local stampData=n.ForeverGatheringDigest
n.ForeverGatheringDigest=nil;assert(#n:PreviewCoachDetour()==0);n.ForeverGatheringDigest=stampData
map=1435
assert(#n:PreviewCoachDetour()==0 and not n:StartCoachLoop(old))
map=1425
local clock=s.start
s.start=GetTime()-1799
assert(#n:PreviewCoachDetour()==0 and not n:StartCoachLoop(old))
s.start=clock
cmd("coach detour");assert(button("Apply"))
loot(8838,2);assert(not n:StartCoachLoop(old))
tick();assert(not button("Apply") and n.route==original)
click("Detour");old=check()
local collector=n.CoachLoopPins
n.CoachLoopPins=function()error("no background source lookup")end
advance(301);tick()
assert(not button("Apply") and not button("Detour"))
n.CoachLoopPins=collector
assert(not n:StartCoachLoop(old) and n.route==original)
cmd("coach live");click("Empty");click("Empty")
old=check()
n:RouteStep(1);assert(not n:StartCoachLoop(old));tick()
click("Detour");click("Apply");assert(n.route==original)
click("Apply");assert(n.route~=original and n.farmSession==s and s.zoneRun==run)
assert(n.CoachHave(s,8838)==2 and s.start==clock and n.route.stops[1].x>=.30)
local active=n.route
x,y=active.stops[1].x,active.stops[1].y
cmd("coach empty");tick()
assert(button("Detour"))
for _,r in ipairs(n:PreviewCoachDetour()) do
 for _,p in ipairs(r.points) do assert(p.x>=.30 and p.x~=x) end
end
-- Every item is mandatory, even when the only remaining source is empty.
x,y=.8,.8
assert(n:CoachEmpty(2):find("recorded"))
local rows,note=n:PreviewCoachDetour()
assert(#rows==0 and note:find("13464") and n.route==active)
for name,v in pairs(saved) do n.foreverNodes[name][map]=v[1] end
cmd("farm stop");n:StopRoute();clean(n)
-- Independently check every v36 assignment after a simulated empty first stop.
local catalog={}
for _,v in pairs(n.fieldIndex.materials) do catalog[v]=true end
local alternatives,optionsSeen,unknown=0,0,0
local total,found,blocked,choices=0,0,0,0
for _,mode in ipairs({"Loot","Skin","Gather"}) do
 local ids={}
 local items=mode=="Gather" and catalog or mode=="Skin" and n.foreverSkinning or n.foreverLoot
 for id in pairs(items) do ids[#ids+1]=id end
 table.sort(ids)
 for start=1,#ids,5 do
  local group={}
  for j=start,math.min(start+4,#ids) do group[#group+1]=ids[j] end
  map,x,y=1425,.2,.2
  assert(n:CoachPlan(table.concat(group,","),60,mode))
  cmd("farm start");assert(n:TrackCoachRun())
  local session=n.farmSession
  local tracked=session.zoneRun
  assert(not session.stopReports)
  for i,leg in ipairs(tracked.legs) do
   map,x,y=leg.map,.4,.5
   local first=assert(n:CoachLoops(i,false,true)[1])
   assert(n:StartCoachLoop(first))
   local r=n.route
   x,y=r.stops[1].x,r.stops[1].y
   assert(n:CoachEmpty():find("recorded"))
   local options,msg,live=n:PreviewCoachDetour()
   assert(#options<=3 and n.route==r and msg)
   total=total+1
   if #options==0 then
    blocked=blocked+1
    local offers=n:CoachFallbacks(assert(live))
    assert(offers[1].waiting and #offers<=#tracked.legs)
    local seen={}
    for j=2,#offers do
     local alt=offers[j]
     assert(alt.map~=map and not seen[alt.map] and alt.run==tracked and alt.fallback.from==i)
     seen[alt.map]=true
     local covered={}
     for _,stop in ipairs(alt.legs) do
      for _,id in ipairs(stop.ids) do covered[id]=true end
     end
     for _,id in ipairs(tracked.legs[alt.index].ids) do assert(covered[id]) end
     for _,report in ipairs(session.stopReports) do
      if report.map==alt.map then
       for _,list in ipairs({alt.points,alt.preview}) do
        for _,p in ipairs(list) do assert(((p.x-report.x)*4000)^2+((p.y-report.y)*3000)^2>60^2) end
       end
      end
     end
     optionsSeen=optionsSeen+1
     if not alt.firstPass then unknown=unknown+1;assert(alt.metric=="Trip unknown") end
    end
    if #offers>1 then
     alternatives=alternatives+1
     assert(n:StartCoachLoop(offers[2]) and n.route~=r and n.route.mapID==offers[2].map)
     assert(session.zoneRun==tracked and n.farmSession==session and session.coachReturns[i])
    else assert(n.route==r) end
    assert(msg:find("No unmarked pin") or msg:find("No replacement outside") or msg:find("No sweep fits"))
   else
    found=found+1
    for _,opt in ipairs(options) do
     local covered={}
     for _,stop in ipairs(opt.legs) do
      for _,id in ipairs(stop.ids) do covered[id]=true end
     end
     for _,id in ipairs(leg.ids) do assert(covered[id]) end
     for _,list in ipairs({opt.points,opt.preview}) do
      for _,p in ipairs(list) do assert(((p.x-x)*4000)^2+((p.y-y)*3000)^2>60^2) end
     end
     choices=choices+1
    end
    assert(n:StartCoachLoop(options[1]) and n.route~=r)
    assert(n.route.coachSource==options[1].source and n.farmSession==session and session.zoneRun==tracked)
   end
   n:StopRoute()
  end
  cmd("farm stop")
 end
end
assert(total==715 and total==found+blocked and found>0 and blocked>0)
clean(n)
print("DEV14",alternatives,"other zones",blocked-alternatives,"wait only",optionsSeen,"offers",unknown,"unmeasured trips")
assert(alternatives>0 and alternatives<=blocked)
print("DEV13 detours",total,"reports",found,"with replacements",blocked,"unchanged",choices,"options")
