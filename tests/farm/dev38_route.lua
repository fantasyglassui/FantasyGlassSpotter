time=function()return 10000 end
local ns={L=setmetatable({},{__index=function(_,k)return k end})}
local now,map,x,y=0,10,.1,.2
GetTime=function()return now end
CreateFrame=function()return {SetScript=function(t,k,f)t[k]=f end,RegisterEvent=function()end}end
for _,name in ipairs({"Core","Route","RouteControl","FarmNavigation","Integrity","Farming"}) do
 assert(loadfile(name..".lua"))("test",ns)
end
ns.db={mobs={},tracked={},settings={routeAutoAdvance=true}}
ns:ValidateSavedData()
local noop=function()end
ns.GetMapName=function()return "Zone" end
ns.FormatDuration=tostring
ns.PlayerMapPos=function() return map,x,y end
ns.MapYards=function()return 1000,1000 end
ns.ShowRouteBar=noop; ns.Notify=noop; ns.Print=noop
local pin
UiMapPoint={CreateFromCoordinates=function(m,a,b)
 return {uiMapID=m,position={GetXY=function()return a,b end}}
end}
C_Map={CanSetUserWaypointOnMap=function()return true end,
 SetUserWaypoint=function(p)pin=p;return true end,GetUserWaypoint=function()return pin end,
 ClearUserWaypoint=function()pin=nil end,HasUserWaypoint=function()return pin~=nil end}
local function route(stops)
 ns:StartRoute({[10]=stops},"Test",{mapID=10,wholeZone=true,kind="mob",npc=7})
 return ns.route
end
local r=route({{x=.1,y=.2}})
assert(pin and ns.db.farmResume.idx==1)
for i=1,100 do now=i;ns:CheckFarmArrival(map,x,y) end
assert(r.idx==1 and (r.laps or 0)==0)
ns:StopRoute(); assert(not pin and not ns.db.farmResume)
r=route({{x=.10,y=.2},{x=.13,y=.2},{x=.17,y=.2}})
assert(#r.stops==3)
ns:CheckFarmArrival(map,x,y)
assert(r.idx==2)
for i=1,200 do ns:CheckFarmArrival(map,x,y) end
assert(r.idx==2)
ns:PauseFarmRoute()
assert(r.paused and not pin and not ns.farmLeg and not ns.farmLoop)
x=r.stops[2].x; ns:CheckFarmArrival(map,x,y);assert(r.idx==2)
ns:RouteStep(1);assert(r.idx==3 and not pin)
ns:ResumeFarmRoute();assert(not r.paused and pin)
ns:RouteStep(1);assert(r.laps==1)
ns:RouteStep(-1);assert(r.laps==0 and r.idx==3)
assert(ns.db.farmResume.idx==3 and ns.db.farmResume.stops~=r.stops)
ns:PauseFarmRoute(); ns.route=nil;ns:ValidateSavedData();ns:ResumeFarmRoute()
assert(ns.route.idx==3 and ns.route.npc==7 and pin)
r=ns.route
map=11; ns:MonitorFarmLeg(); assert(not pin and r.offMap)
ns:RejoinFarmRoute(); assert(r.idx==3)
map=10; ns:MonitorFarmLeg(); assert(pin and not r.offMap)
ns:RejoinFarmRoute();assert(r.idx==2 and ns.db.farmResume.idx==2)
x=.9; ns:CheckFarmArrival(map,x,y);now=now+46;ns:CheckFarmArrival(map,x,y)
assert(r.stalled and r.idx==2)
x=.7; ns:CheckFarmArrival(map,x,y);assert(not r.stalled)
local user=UiMapPoint.CreateFromCoordinates(10,.3,.4)
pin=user;ns:RouteStep(1);assert(pin==user)
assert(ns:SaveFarmRoute("order"))
ns:StopRoute();assert(pin==user)
assert(ns:LoadFarmRoute("order"))
assert(ns.route.stops[1].x==r.stops[1].x and ns.route.npc==7)
ns:StopRoute();pin=nil
local handles={}
TomTom={AddWaypoint=function(_,m,a,b) local key={};handles[key]=true;return key end,
 RemoveWaypoint=function(_,key)assert(handles[key]);handles[key]=nil end}
r=route({{x=.1,y=.2},{x=.3,y=.2}})
for i=1,100 do ns:RouteStep(1) end
local k=assert(next(handles));assert(not next(handles,k))
ns:StopRoute();assert(not next(handles)); TomTom=nil
AetherGuide={ReferenceWorld={Zone=function()return {} end},TerrainNavigation={
 Locate=function(_,z,a,b)return a end, Search=function()while true do coroutine.yield() end end}}
r=route({{x=.1,y=.2},{x=.3,y=.2}})
ns:TickFarmLeg();assert(ns.farmLeg)
now=now+9;ns:TickFarmLeg();assert(not ns.farmLeg and r.terrainStatus=="timed out")
ns:RequestFarmLeg();x=r.stops[1].x
ns:CheckFarmArrival(map,x,y);assert(r.idx==2 and ns.farmLeg.idx==2)
AetherGuide.TerrainNavigation.Search=function()return {ids={1}} end
AetherGuide.TerrainNavigation.XY=function()return 0/0,.9 end
ns:TickFarmLeg(); assert(not r.terrainPath and r.terrainStatus=="invalid path")
ns:StopRoute()
for _,bad in ipairs({{idx=1,mapID=1,stops={{x=0/0,y=.2}}},{idx=2,mapID=1,stops={{x=.2,y=.2}}},
 {mapID=1,stops={},idx=1},false,"bad"}) do
 ns.db.farmResume=bad; ns:ValidateSavedData(); assert(ns.db.farmResume==nil)
end
print("DEV38 route progress, terrain recovery, reload, pin ownership and invalid data passed")
