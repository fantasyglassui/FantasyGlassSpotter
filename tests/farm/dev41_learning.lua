local ns={L=setmetatable({},{__index=function(_,k)return k end})}
local handler,now,map=nil,5,10
function CreateFrame()return {RegisterEvent=function()end,SetScript=function(_,_,f)handler=f end} end
function UnitGUID(unit)if unit=="player" then return "me" end end
function time() return 100+now end
function GetTime()return now end
function GetMoney()return 1000 end
for _,m in ipairs({"Core","FarmTelemetry","Farming","FarmLearning","FarmPlanner","FarmDashboard"}) do
 assert(loadfile(m..".lua"))("test",ns)
end
ns.db={settings={},mobs={},farmPrices={}};ns.Print=function()end
ns.PlayerMapPos=function()return map,.4,.4 end
ns.MapYards=function()return 1000,1000 end
ns.bundled={}
ns.foreverSpawns={[11]={[10]={40,40},[20]={30,30}},[12]={[10]={25,25}}}
ns.foreverLoot={[1]={[11]={90,100,100},[12]={60,100,65}},[2]={[11]={10,100,30}}}
ns.foreverSkinning={[3]={[11]={20,100,40}}}
local id,guid,other=2
GetNumLootItems=function()return 1 end
GetLootSlotLink=function()return "|Hitem:"..id.."|h[x]|h" end
GetLootSourceInfo=function()return guid,3,other end
local function kill(i)
 guid="Creature-0-1-2-3-11-"..i
 handler(nil,"PARTY_KILL","me",guid)
end
local function loot()handler(nil,"LOOT_OPENED",true,false)end
ns:FarmCommand("start")
ns.farmSession.comparison={npc=11,mapID=10}
guid="Creature-0-1-2-3-11-9";loot()
kill(1);other="another";loot();other=nil;map=20;loot();map=10
handler(nil,"LOOT_OPENED",true,true)
assert(not ns.farmMatched)
loot();loot();id=3;loot();loot()
assert(ns.farmMatched==2 and ns.farmSession.routeKills==1)
id=2
for i=2,20 do kill(i);loot() end
local rows=ns:BuildFarmPlan("1",false,"Smart")
assert(rows[1].map==20 and rows[3].npc==11 and rows[3].weak)
local e=rows[3].evidence[1]
assert(e.n==20 and e.hits==0 and e.personalHigh<e.low and e.blend==.5)
local skin=ns:FarmEvidence(10,11,3,true,ns.foreverSkinning[3][11])
assert(skin.n==1 and skin.hits==1 and skin.units==3)
local p=ns:FarmProfile()
assert(p.sources["10/11/l"].items[2].units==60)
kill(25);now=now+181;loot();assert(ns.farmMatched==21)
GetLootSourceInfo=function()error("restricted") end
kill(26);loot();assert(ns.farmMatched==21 and #ns.errorLog==0)
p.sources.bad={map=1,npc=2,n=-4};p.smart=true
local function reload(data)
 FantasyGlassSpotterFarmDB=data
 assert(loadfile("FarmLearning.lua"))("test",ns)
 return ns:FarmProfile()
end
assert(not next(reload(nil).sources))
local migrated=reload(p)
assert(migrated.smart and migrated.sources["10/11/l"].n==20 and not migrated.sources.bad)
assert(not migrated.sourceKeys and not migrated.seenKills)
print("DEV41 matched windows, ambiguous sources, skins, recommendation ranking and character isolation passed")
