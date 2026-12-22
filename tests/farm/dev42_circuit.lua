local ns={L=setmetatable({},{__index=function(_,k)return k end})}
local now,map=100,10
GetTime=function()return now end
CreateFrame=function()return {RegisterEvent=function()end,SetScript=function()end}end
for _,m in ipairs({"Core","Route","RouteControl","FarmNavigation","FarmLearning","FarmCircuit","FarmPlanner"})do
 assert(loadfile(m..".lua"))("test",ns)
end
ns.db={settings={routeAutoAdvance=true},kills={}}
ns.MapYards=function()return 1000,1000 end
ns.PlayerMapPos=function()return map,.1,.1 end
ns.Now=GetTime
ns.Notify=function()end;ns.ShowRouteBar=ns.Notify;ns.FarmWaypoint=ns.Notify;ns.Print=ns.Notify
ns.GetMapName=tostring;ns.FormatDuration=tostring
local a,b,c={x=.1,y=.1},{x=.3,y=.1},{x=.5,y=.1}
local r={idx=1,mapID=10,npc=11,kind="mob",label="test",stops={a,b,c},length=800}
ns.route=r
local samples=3
ns.LastKillNear=function(_,_,_,x) if x==.1 then return {t=90,verified=true} end end
ns.LocalRespawnEstimate=function()return 170,samples end
local p=ns:FarmProfile();p.cost=1000
local stats=ns:FarmCircuitStats(r)
assert(math.abs(stats.cost-800)<.01 and stats.delayed==1 and stats.seconds>290)
assert(not ns:AdaptFarmStop(r,"auto"));ns:CircuitAction("adaptive")
samples=2;assert(not ns:AdaptFarmStop(r,"auto"));samples=3
assert(ns:AdaptFarmStop(r,"auto") and r.stops[1]==b and r.stops[2]==a)
ns:CheckpointFarmRoute();assert(ns.db.farmResume.stops[1].x==b.x)
r.stops={a,b,c}
AetherGuide={ReferenceWorld={Zone=function()return {}end},TerrainNavigation={
 Locate=function(_,z,x)return x end, Search=function(_,z,i,j)return {yards=math.abs(i-j)*1500,ids={1}} end}}
ns:RequestFarmLoop()
for i=1,40 do ns:TickFarmLoop() end
assert(r.edges and math.abs(ns:FarmCircuitStats(r).yards-1200)<.01 and r.stops[1]~=a)
local first=r.stops[1]
ns:CircuitAction("empty");assert(first.avoidUntil==400 and r.idx==2)
r.idx=1;r.stops={b,c,a};r.arrivalLock=nil;r.bestDistance=nil
ns:CheckFarmArrival(10,.1,.1);now=150;ns:CheckFarmArrival(10,.1,.1)
assert(r.lastRecovery==b and r.recoveryMessage)
ns.foreverNodes={Copper={[10]={90,90,91,90}}}
local old=ns.route
ns:MixFarmRoute({node="Copper",map=11});assert(ns.route==old)
ns:MixFarmRoute({node="Copper",map=10});assert(ns.route~=old and #ns.route.stops==4)
assert(ns.db.farmResume and #ns.db.farmResume.stops==4)
print("DEV42 cooldown thresholds, adaptive order, terrain costs, stall recovery, mixed loop and checkpoint passed")
