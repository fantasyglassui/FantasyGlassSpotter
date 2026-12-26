-- Use the full client harness, real v36 routes and synthetic loot events.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,_,frames=boot("../")
local map,x,y=1435,.5734,.5652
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
assert(#n:CoachLoops()==0)
cmd("coach 30 gather 8839x5")
click("Zones");click("Start session");click("Track run")
local s=n.farmSession
local old=s.zoneRun
local rows=n:CoachLoops()
assert(#rows==2 and rows[1].travel<.01 and #rows[1].points==1)
local far=n:CoachLoops(1,true)
assert(#far==1 and far[1].key==rows[2].key)
click("Backups");click("Loops");click("Avoid here")
assert(message("150 yd") and not button("Switch",2) and not n.route)
local search=n.CoachLoops
n.CoachLoops=function()error("unexpected loop search")end
for i=1,31 do tick() end
n.CoachLoops=search
click("Switch");assert(not n.route)
x,y=.7266,.673
click("Switch");assert(not n.route)
x,y=.5734,.5652
click("Refresh");click("Switch");advance(9);click("Switch");assert(not n.route)
click("Switch")
assert(n.route and n.route.coachSource==far[1].source and old==s.zoneRun and s==n.farmSession)
local first=n.route
assert(button("Active") and not n:StartCoachLoop(far[1]) and n.route==first)
local lines=0
GameTooltip={SetOwner=function()end,SetText=function()end,AddLine=function()lines=lines+1 end,Show=function()end}
local control=button("Active")
control.scripts.OnEnter(control);assert(lines>=2)
GameTooltip=nil
loot(8839,2)
click("Back");assert(button("Loops") and not button("Avoid here"))
cmd("coach loops");assert(button("Avoid here"))
n.routeEditing=true;assert(not n:StartCoachLoop(rows[1]));n.routeEditing=nil
local scale=n.MapYards;n.MapYards=function()end
assert(#n:CoachLoops()==0);n.MapYards=scale
local digest=n.ForeverGatheringDigest
n.ForeverGatheringDigest=nil;assert(#n:CoachLoops()==0);n.ForeverGatheringDigest=digest
n.db.settings.record=false;assert(#n:CoachLoops()==0);n.db.settings.record=true
map=1425
assert(not n:StartCoachLoop(rows[1]) and #n:CoachLoops(1,true)==0)
local unknown=n:CoachLoops()
assert(#unknown>0 and not unknown[1].travel)
assert(n:SetCoachTrip(1435,40,100))
assert(#n:CoachLoops()==0 and not n:StartCoachLoop(unknown[1]))
assert(n:SetCoachTrip(1435,1,100))
assert(not n:StartCoachLoop(unknown[1]) and n:CoachLoops()[1].travel==60)
map=1435
local original=s.start
s.start=GetTime()-1799
assert(not n:StartCoachLoop(far[1]) and not n:CoachLoops(1,true)[1])
s.start=GetTime()-1800;assert(#n:CoachLoops()==0)
s.start=original
assert(n.route==first)
logout(n,emit);advance(90)
n,cmd,emit,advance,_,frames=boot("../");n.PlayerMapPos=pos
assert(n:CoachResume())
s=n.farmSession
assert(s.zoneRun and n.CoachHave(s,8839)==2 and n.route and n.route.coachSource==far[1].source)
cmd("coach loops")
loot(8839,3)
assert(#n:CoachLoops()==0)
cmd("farm stop");tick();assert(not button("Avoid here"))
n:StopRoute()
-- Two targets and a shared coordinate with different sources.
map=1425
cmd("coach 30 gather 8838x5,13464x5")
cmd("farm start");assert(n:TrackCoachRun())
local saved={}
for name,maps in pairs(n.foreverNodes) do
 local id=n.nodes[name] and n.nodes[name][3]
 if id==8838 or id==13464 then
  saved[name]={maps[map]}
  maps[map]=id==8838 and {20,20,20,20,21,21} or {20,20,22,22}
 end
end
local pair=n:CoachLoops()
assert(#pair==1 and #pair[1].points==3 and #pair[1].ids==2)
for name in pairs(saved) do
 if n.nodes[name][3]==13464 then n.foreverNodes[name][map]={80,80} end
end
assert(#n:CoachLoops()==0)
loot(13464,5)
assert(not n:StartCoachLoop(pair[1]) and #n:CoachLoops()[1].ids==1)
for name,v in pairs(saved) do n.foreverNodes[name][map]=v[1] end
cmd("farm stop")
clean(n)
-- Check membership independently against the installed v36 tables.
local function validate(r,leg,mode,seen)
 assert(#r.points>=1 and #r.points<=12 and #r.info<=8)
 assert(r.map==leg.map and #r.ids==#leg.ids and #r.source<=165)
 assert(n.CopyCoachTags({coachPlan=n:FarmProfile().coach.key,coachSource=r.source},{}).coachSource==r.source)
 local indexes,covered={},{}
 local function add(id,flat)
  for i=1,#flat,2 do
   local k=string.format("%.7f,%.7f",flat[i]/100,flat[i+1]/100)
   indexes[k]=indexes[k] or {}
   indexes[k][id]=true
  end
 end
 if mode=="Gather" then
  for _,name in ipairs(r.nodes) do add(n.nodes[name][3],n.foreverNodes[name][r.map]) end
 else
  local data=mode=="Skin" and n.foreverSkinning or n.foreverLoot
  for _,npc in ipairs(r.npcs) do
   for _,id in ipairs(leg.ids) do
    if data[id][npc] and data[id][npc][1]>0 then add(id,n.foreverSpawns[npc][r.map]) end
   end
  end
 end
 for _,p in ipairs(r.points) do
  local k=string.format("%.7f,%.7f",p.x,p.y)
  assert(p.nativeForever and not seen[k] and indexes[k])
  seen[k]=true
  for id in pairs(indexes[k]) do covered[id]=true end
 end
 for _,id in ipairs(leg.ids) do assert(covered[id]) end
end
local multiple,wide,singles=0,0,0
local liveCount,trimCount,sharedCount=0,0,0
local matched,recovered,sweeps,visits,multi=0,0,0,0,0
local plans,legs,offered,pins,loops,blocked,helped=0,0,0,0,0,0,0
local catalog={}
for _,v in pairs(n.fieldIndex.materials) do catalog[v]=true end
for _,mode in ipairs({"Loot","Skin","Gather"}) do
 local ids={}
 local items=mode=="Gather" and catalog or mode=="Skin" and n.foreverSkinning or n.foreverLoot
 for id in pairs(items) do ids[#ids+1]=id end
 table.sort(ids)
 local launched=false
 for start=1,#ids,5 do
  local group={}
  for j=start,math.min(start+4,#ids) do group[#group+1]=ids[j] end
  assert(n:CoachPlan(table.concat(group,","),60,mode))
  cmd("farm start");assert(n:TrackCoachRun())
  local session=n.farmSession
  local tracked=session.zoneRun
  local alternatives=n:CoachBackups()
  for _,a in ipairs(alternatives) do
   local i=a.index
   local leg=tracked.legs[i]
   local list,msg=n:CoachLoops(i)
   assert(#list<=3 and msg)
   if not a.possible then blocked=blocked+1 end
   if #list>0 then
    offered=offered+1
    if #list>1 then multiple=multiple+1 end
    if not a.possible and #list>1 then wide=wide+1 end
    for _,r in ipairs(list) do if #r.points==1 then singles=singles+1 end end
    if not a.possible then helped=helped+1 end
    local seen={}
    for j,r in ipairs(list) do
     validate(r,leg,mode,seen)
     loops=loops+1;pins=pins+#r.points
    end
    if not launched and #list[1].points>1 then
     assert(n:StartCoachLoop(list[1]))
     assert(n.route.coachSource==list[1].source and n.route.mapID==leg.map and #n.route.stops>0)
     n:StopRoute();launched=true
    end
   end
   -- Compare DEV11 to exactly the same v36 checklist and pin tables.
   local options=n:CoachLoops(i,false,true)
   assert(#options<=3)
   if #options>0 then
    matched=matched+1
    if #list==0 then recovered=recovered+1 end
    if #options>1 then multi=multi+1 end
    local keys={}
    for j,r in ipairs(options) do
     validate(r,leg,mode,{})
     assert(not keys[r.key] and r.preview.sweep and #r.preview<=#leg.ids)
     keys[r.key]=true
     assert(#r.legs==#r.preview and r.walk<=r.lap and r.walk<3600)
     assert(not r.travel or (r.firstPass==r.travel+r.walk and r.firstPass<3600))
     local covered={}
     for _,stop in ipairs(r.legs) do
      assert(#stop.sources>0 and #stop.ids>0)
      for _,id in ipairs(stop.ids) do covered[id]=true end
     end
     for _,id in ipairs(leg.ids) do assert(covered[id]) end
     if j>1 and r.firstPass then assert(options[j-1].firstPass<=r.firstPass) end
     sweeps=sweeps+1;visits=visits+#r.preview
    end
    -- Replay the top result in each zone through the real route builder.
    local pick=options[1]
    assert(n:StartCoachLoop(pick))
    local active=n.route
    assert(#active.stops==#pick.preview and active.coachSource==pick.source)
    for j,p in ipairs(pick.preview) do
     assert(p.x==active.stops[j].x and p.y==active.stops[j].y)
    end
    local live=assert(n:CoachLiveStops())
    assert(live.index==i and live.removable==0 and #live.rows==#active.stops)
    liveCount=liveCount+1
    if #pick.ids>=2 then
     local id=pick.ids[1]
     local before=session.loot[id]
     session.loot[id]=1000000
     local updated=assert(n:CoachLiveStops(live.memo))
     local reduced=n:PreviewCoachTrim()
     if updated.removable>0 then
      assert(reduced and #reduced.points==#pick.points-updated.removable)
      local oldPins={}
      for _,p in ipairs(pick.points) do oldPins[p.x.."/"..p.y]=true end
      for _,p in ipairs(reduced.points) do assert(oldPins[p.x.."/"..p.y]) end
      assert(n:StartCoachLoop(reduced) and session.zoneRun==tracked)
      assert(n:CoachLiveStops().removable==0)
      trimCount=trimCount+1
     else
      assert(not reduced and n.route==active)
      sharedCount=sharedCount+1
     end
     session.loot[id]=before
    end
    n:StopRoute()
   end
   legs=legs+1
  end
  assert(tracked==session.zoneRun and not n.route)
  cmd("farm stop");plans=plans+1
 end
 assert(launched)
end
assert(plans==230 and legs==715 and offered>0 and helped>0)
clean(n)
print("DEV12",liveCount,"active routes",trimCount,"trimmed",sharedCount,"shared sources kept")
assert(liveCount==715 and trimCount>0 and sharedCount>0)
print("DEV11",matched,"matched",recovered,"recovered",sweeps,"sweeps",visits,"visits",multi,"multiple")
assert(matched==legs and recovered==legs-offered)
print("DEV10",multiple,"multiple choices",wide,"multiple in blocked",singles,"single-pin choices")
print("DEV10 local farms passed",plans,"plans",legs,"legs",offered,"matched",loops,"choices",pins,"pins",helped,"of",blocked,"blocked zones")
