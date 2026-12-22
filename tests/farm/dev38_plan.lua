local ns={L=setmetatable({},{__index=function(_,k)return k end})}
CreateFrame=function()return {RegisterEvent=function()end,SetScript=function()end} end
local now=0
GetTime=function()return now end
GetMoney=function()return 4000 end
for _,name in ipairs({"Core","FarmTelemetry","Farming","FarmPlanner","FarmDashboard"}) do
 assert(loadfile(name..".lua"))("test",ns)
end
ns.db={mobs={},farmPrices={[1]=100,[2]=200},farmAuctionFee=10}
ns.bundled={}; ns.items={}
ns.foreverSpawns={[11]={[10]={10,10,20,20},[20]={20,30}},[12]={[10]={30,30,20,20}},[13]={[11]={30,30}}}
ns.foreverLoot={[1]={[11]={5,10,10},[13]={8,10,10}},[2]={[12]={10,10,20},[11]={1,10,1}}}
ns.foreverSkinning={[3]={[12]={6,25,12}}}
ns.PlayerMapPos=function()return 10,.31,.3 end
ns.MapYards=function()return 1000,1000 end
local rows=ns:BuildFarmPlan("1,2,1",false,"Value")
assert(#rows==3 and rows[1].map==10 and rows[1].targets==2)
local a=rows[1]; assert(a.coverage==2 and #a.npcs==2 and a.samples==10)
-- Equal attempts on 11 and 12. 50 of item 1, 105 of item 2.
assert(math.abs(a.units-155)<.00001 and math.abs(a.net-23400)<.00001)
local routed
ns.StartRoute=function(_,byMap,label,opts) routed=byMap[opts.mapID] end
ns:RouteForFarmPlan(a);assert(#routed==3)
local near=ns:BuildFarmPlan("2",false,"Nearby")
assert(#near==2 and near[1].npc==12 and math.abs(near[1].range-10)<.001)
ns.db.mobs={[11]={maps={[10]={{x=.1,y=.1,mine=true},{x=.2,y=.2,mine=true}},
 [20]={{x=.2,y=.3,others=true}}}},[12]={maps={[10]={{x=.3,y=.3,others=true}}}}}
local mine=ns:BuildFarmPlan("1,2",false,"My spots")
assert(#mine==1 and mine[1].map==10 and mine[1].localCount==2 and #mine[1].npcs==1)
local skin=ns:BuildFarmPlan("3",true,"Yield")
assert(#skin==1 and skin[1].units==48 and skin[1].net==nil)
local failed,why=ns:BuildFarmPlan("3",true,"Value")
assert(#failed==0 and why:find("price"))
ns.db.farmPrices[3]=0;assert(ns:BuildFarmPlan("3",true,"Value")[1].net==0)
for _,bad in ipairs({"1,,2",",1","1,","3","-5","",string.rep("1",257)}) do
 local result,msg=ns:BuildFarmPlan(bad,false,"Yield");assert(#result==0 and msg)
end
ns.PlayerMapPos=function()return nil end
assert(#ns:BuildFarmPlan("1",false,"Nearby")==0)
ns.Print=function()end
ns.db.farmHistory={false,{elapsed=0/0},"bad"}
ns:ValidateFarmHistory();assert(#ns.db.farmHistory==0)
for i=1,25 do
 ns:FarmCommand("start")
 ns.farmSession.loot={[1]=i,[999]=2};now=now+60
 ns:FarmCommand("stop")
end
assert(#ns.db.farmHistory==20 and ns.db.farmHistory[1].estimate==2250 and ns.db.farmHistory[20].estimate==540)
ns:ShowFarmHistory()
print("DEV38 yield, price coverage, fees, nearby, combined routes and session history passed")
