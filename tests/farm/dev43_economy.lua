local ns={L=setmetatable({},{__index=function(_,k)return k end})}
local now=10
time=function()return now end
GetTime=time
GetMoney=function()return 100 end
CreateFrame=function()return {RegisterEvent=function()end,SetScript=function()end}end
for _,m in ipairs({"Core","FarmTelemetry","Farming","FarmLearning","FarmEconomy","FarmPlanner","FarmDashboard"})do
 assert(loadfile(m..".lua"))("test",ns)
end
ns.db={settings={},mobs={},farmPrices={[1]=100},farmAuctionFee=10}
ns.bundled={}
ns.foreverSpawns={[11]={[10]={10,10}},[12]={[10]={40,40}}}
ns.foreverLoot={[1]={[11]={5,10,10},[12]={80,100,200}}}
ns.PlayerMapPos=function()return 10,.1,.1 end
ns.MapYards=function()return 1000,1000 end
ns.Print=function()end;ns.FormatDuration=tostring
C_Item={GetItemInfo=function(id)if id==1 then return "x",nil,nil,nil,nil,nil,nil,nil,nil,nil,95 end end}
local p=ns:FarmProfile()
p.cost=1000
local q=ns:FarmSale(1)
assert(q.vendor==95 and q.auction==90 and q.best==95 and q.choice=="Vendor")
local rows=ns:BuildFarmPlan("1",false,"Sale")
assert(rows[1].npc==12 and rows[1].proceeds==19000 and rows[1].afterTrip<19000)
ns:FarmSetGoal(1,12)
local function run(id,cost)
 ns.route={mapID=10,npc=id}
 ns:FarmCommand("start")
 local s=ns.farmSession;s.loot[1]=6;s.expense=cost;s.personalKills=2;s.routeKills=2
 now=now+120;assert(ns:FarmGoalStatus():find("left"))
 s.loot[1]=12;assert(ns:FarmGoalStatus():find("reached"))
 ns:FarmCommand("stop")
end
run(11,100);run(12,10);run(11,20)
local top=ns:FarmBestRuns()
assert(top[1].npc==12 and top[2].n==2 and top[2].net==2160)
assert(p.runs[1].value==1140 and ns.db.farmHistory[1].estimate==1080)
ns:FarmCommand("start");ns.farmSession.loot[2]=3;ns.route={};ns:FarmCommand("stop")
assert(not p.runs[1].npc and p.runs[1].unknown==3)
for i=1,40 do now=now+1;ns:FarmCommand("price 1 "..i) end
assert(#p.markets[1]==12 and p.markets[1][1].price==40)
ns:FarmCommand("unprice 1")
Auctionator={API={v1={GetAuctionPriceByItemID=function()return 200 end}}}
assert(ns:FarmSale(1).freshness=="Auction scan age unknown" and ns:FarmSale(1).best==180)
for i=2,200 do ns:FarmSale(i) end
local n=0;for _ in pairs(p.markets) do n=n+1 end;assert(n==128)
p.runs[5]={value=0/0};p.markets[301]=false;p.cost=math.huge
assert(loadfile("FarmLearning.lua"))("test",ns)
local saved=ns:FarmProfile()
assert(saved.cost==0 and #saved.runs==4 and not saved.markets[301] and saved.goal==1)
print("DEV43 sale mix, quote retention, ETA, trip costs, ranked routes, run history and migration passed")
