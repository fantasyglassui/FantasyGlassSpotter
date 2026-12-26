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
local function message(text)
 for _,w in ipairs(frames) do
  if w.kind=="FontString" and tostring(w.text):find(text,1,true) then return true end
 end
end
n.MapYards=function()return 4000,3000 end
local function near(a,b) assert(math.abs(a-b)<.001,tostring(a).." vs "..tostring(b)) end
cmd("coach lap");clean(n)
assert(button("Undo lap") and not n:PreviewFarmLap())
cmd("coach 5 gather 8838x5,13464x5")
cmd("farm start")
local p=n:FarmProfile()
local s=assert(n.farmSession)
advance(30)
n.db.settings.record=true
p.cost=250
local function loadRoute(stops,extra)
 local def=extra or {}
 def.stops=stops;def.mapID=map;def.label="Lap"
 assert(n:LoadRoute(def,true))
 return n.route
end
local function crossed()
 return loadRoute({{x=.2,y=.2},{x=.4,y=.4},{x=.2,y=.4},{x=.4,y=.2}})
end
local r=crossed()
assert(n:SaveFarmRoute("Crossed"))
local old=r.stops
local a=n:PreviewFarmLap()
assert(a.change and a.gain>100 and a.change[1]==old[1])
near(a.current.seconds,3600/7+32)
near(a.proposal.seconds,2800/7+32)
near(a.current.cost,900);near(a.proposal.cost,700)
assert(a.current.fit==2 and a.proposal.fit==3)
local function intact()
 assert(n.db.savedRoutes["Crossed"].stops[2].x==.4 and n.db.savedRoutes["Crossed"].stops[2].y==.4)
 assert(n.farmSession==s and r.idx==1 and not r.laps)
end
cmd("coach travel")
click("Lap plan")
assert(message("Session cutoff") and message("Suggested order") and button("Apply"))
assert(r.stops==old)
click("Apply");assert(r.stops==old)
advance(9);click("Apply");assert(r.stops==old)
click("Apply")
assert(r.stops~=old and r.stops[1]==old[1] and r.stops[2]==a.change[2])
assert(n.db.farmResume.stops[2].x==a.change[2].x)
intact()
click("Undo lap");assert(r.stops==old and not n:UndoFarmLap())
intact()
local function reject(change,restore)
 local before=assert(n:PreviewFarmLap())
 assert(before.proposal)
 change()
 assert(not n:ApplyFarmLap(before) and r.stops==old)
 restore()
end
reject(function()cmd("coach speed 60")end,function()cmd("coach speed 0")end)
reject(function()p.cost=255 end,function()p.cost=250 end)
reject(function()r.stops[4].x=.44 end,function()r.stops[4].x=.4 end)
reject(function()map=1435 end,function()map=1425 end)
reject(function()n.routeEditing=true end,function()n.routeEditing=nil end)
reject(function()n:PauseFarmRoute()end,function()n:ResumeFarmRoute()end)
reject(function()n.farmLoop={}end,function()n.farmLoop=nil end)
reject(function()advance(31)end,function()end)
local fresh=n:PreviewFarmLap()
assert(n:ApplyFarmLap(fresh))
n:RouteStep(1);n:RouteStep(-1)
assert(not n:UndoFarmLap() and not n:ApplyFarmLap(fresh))
-- A speed-matched learned edge can outweigh the geometric shortcut.
r=crossed()
p.legs["1425/0/0.20000,0.20000/0.40000,0.40000"]={at=time(),times={145,150,155}}
a=n:PreviewFarmLap()
near(a.current.steps[2].inbound.time,150)
assert(a.current.learned==1 and not a.change)
p.legs={}
-- Terrain confidence cannot fall just because unmeasured diagonals look cheap.
r=crossed()
r.edgeIndex={};r.edges={}
for i,u in ipairs(r.stops) do
 r.edgeIndex[u]=i
 r.edges[i]={[i%4+1]=1200}
end
a=n:PreviewFarmLap()
assert(a.current.direct==0 and not a.change)
for i=1,4 do for j=1,4 do r.edges[i][j]=r.edges[i][j] or 800 end end
a=n:PreviewFarmLap()
assert(a.proposal and a.proposal.direct==0)
assert(n:ApplyFarmLap(a) and n:UndoFarmLap())
-- Every visit includes the approach and only unexpired waiting time.
r=loadRoute({{x=.27,y=.2},{x=.30,y=.2}},{node="Silverleaf",kind="node"})
p.finds={{map=map,node="Silverleaf",x=.27,y=.2,at=time(),gaps={120,118,122}}}
a=n:PreviewFarmLap()
near(a.approach,40);near(a.current.wait,80)
near(a.current.steps[1].finish,128)
assert(a.current.steps[1].reason=="Revisit" and not a.change)
p.finds[1].gaps={60,120,500}
near(n:PreviewFarmLap().current.wait,0)
r.stops[1].avoidUntil=GetTime()+150
near(n:PreviewFarmLap().current.wait,110)
n.db.settings.record=false
near(n:PreviewFarmLap().current.wait,110)
n.db.settings.record=true
-- A sufficiently long cooldown can make reordering profitable even on a short loop.
r=loadRoute({{x=.2,y=.2},{x=.24,y=.2},{x=.24,y=.24},{x=.2,y=.24}},{npc=117,kind="mob"})
local origKill,origRespawn=n.LastKillNear,n.LocalRespawnEstimate
n.LastKillNear=function(_,_,_,xx,yy)if xx==.24 and yy==.2 then return {verified=true,t=n.Now()} end end
n.LocalRespawnEstimate=function()return 90,4,2 end
a=n:PreviewFarmLap()
assert(a.proposal and a.proposal.wait<a.current.wait and a.current.steps[2].reason=="Respawn")
n.LastKillNear,n.LocalRespawnEstimate=origKill,origRespawn
advance(305)
a=n:PreviewFarmLap()
assert(a.left==0 and a.current.fit==0 and not a.change)
cmd("farm stop")
a=n:PreviewFarmLap()
assert(not a.left and a.current.fit==4)
-- Test the full stop limit with a completed prefix, and page the actual UI.
local pts={}
for i=1,400 do
 local j=(i*173)%400
 pts[i]={x=.02+(j%20)*.045,y=.02+math.floor(j/20)*.045}
end
r=loadRoute(pts)
r.idx=100;r.laps=2
old=r.stops
local calls=0
local edge=n.TravelEdge
n.TravelEdge=function(...)calls=calls+1;return edge(...)end
a=n:PreviewFarmLap()
n.TravelEdge=edge
assert(calls<600 and #a.current.steps==400 and a.current.steps[301].original==400 and a.current.steps[302].original==1)
assert(a.change and n:ApplyFarmLap(a) and r.idx==100 and r.laps==2)
local seen={}
for i,pt in ipairs(r.stops) do
 assert(not seen[pt]);seen[pt]=true
 if i<=100 or i>112 then assert(old[i]==pt) end
end
for _,pt in ipairs(old) do assert(seen[pt]) end
assert(n:UndoFarmLap() and r.stops==old)
cmd("coach lap");clean(n);click("Next");click("Prev")
-- A short remaining budget hides savings that only apply on the return.
r=crossed()
cmd("farm start")
advance(136)
a=n:PreviewFarmLap()
assert(a.left==164 and a.current.fit==2)
if a.proposal then
 assert(a.proposal.fit>2 or a.proposal.steps[2].finish<=a.current.steps[2].finish-5)
end
advance(161)
assert(not n:PreviewFarmLap().change)
cmd("farm stop")
r=loadRoute({{x=.2,y=.2}})
a=n:PreviewFarmLap()
assert(a.current.seconds==8 and not a.change)
cmd("coach lap");clean(n)
logout(n,emit)
print("DEV16 cutoff, cooldowns, cost and evidence guards, two-click apply, undo, stale actions and 400-stop circuit passed")
