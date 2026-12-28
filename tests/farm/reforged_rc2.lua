-- RC2 stability checks on the live TOCs with simulated login, loot and bag calls.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local function reset()
 FantasyGlassSpotterDB=nil;FantasyGlassSpotterFarmDB=nil
end
local n,cmd,emit,advance,_,frames=boot("../")
assert(n.ReforgedBuild=="Reforged" and n:CheckInstallation().title=="Checks passed")
local settings=n.db.settings
settings.goldPanel=false;settings.goldIdle=0
settings.goldCount.money=true;settings.goldCount.mob=true
n.db.market[n.MarketKey()]={prices={[2589]=500},t=time()}
n:GoldStart();n:GoldAddItem(2589,1,"herb");advance(75)
n:GoldPause()
n:GoldAddItem(2589,3,"herb");n:GoldAddMoney(100);advance(300)
local g=n:GoldSession()
assert(g.seconds==75 and g.value==500 and not g.running)
logout(n,emit);advance(3600)
n,cmd,emit,advance=boot("../")
assert(not n:GoldSession().running and n:GoldSession().seconds==75 and n.db.goldSession.manual)
n:GoldStart();advance(50);n:GoldAddMoney(100);logout(n,emit);advance(3600)
n,cmd,emit,advance=boot("../")
g=n:GoldSession()
-- Test client advances 25s between login and the first command.
assert(g.running and g.value==600 and g.seconds==150,g.seconds)
-- Legacy, missing, unreadable, specialized, and genuinely full bags.
C_Container={GetContainerNumFreeSlots=function()error("busy")end}
assert(n:FreeBagSlots()==nil)
emit("BAG_UPDATE_DELAYED");assert(n:GoldSession().running)
GetContainerNumFreeSlots=function(bag)if bag==4 then return 6,8 end;return 2,0 end
assert(n:FreeBagSlots()==8)
GetContainerNumFreeSlots=nil
C_Container.GetContainerNumFreeSlots=function(bag)if bag==3 then return nil end;return 0,0 end
emit("BAG_UPDATE_DELAYED");assert(n:GoldSession().running)
local alerts=0
n.Alert=function()alerts=alerts+1 end
C_Container.GetContainerNumFreeSlots=function()return 0,0 end
emit("BAG_UPDATE_DELAYED");emit("BAG_UPDATE_DELAYED")
assert(not n:GoldSession().running and alerts==1)
n.db.settings.goldAutoStart=false
n:GoldAddMoney(200);assert(n:GoldSession().value==600)
n:GoldStart();n:GoldAddMoney(200);assert(n:GoldSession().value==800)
n:GoldReset();assert(n.db.goldHistory[1].v==800 and n.db.goldHistory[1].s==150)
local qty=2
GetContainerNumSlots=function(bag)return bag==0 and 3 or 0 end
GetContainerItemInfo=function(bag,slot)
 if slot==1 then return 1,qty,nil,nil,nil,nil,"|Hitem:2589:0|h[Linen]|h" end
 if slot==2 then return 1,3,nil,nil,nil,nil,nil,nil,nil,2592 end
end
C_Container.GetContainerNumSlots=function()error("not ready")end
C_Container.GetContainerItemInfo=function()return nil end
cmd("farm start");assert(n.farmSession.bags[2589]==2)
qty=5
assert(n:FarmBagGains()[2589]==3 and not n:FarmBagGains()[2592])
GetContainerNumSlots=function(bag)if bag==4 then error("busy")end;return 2 end
assert(n:FarmBagGains()==nil and not next(n.farmSession.loot))
cmd("farm stop")
C_Container=nil;GetContainerNumSlots=nil;GetContainerItemInfo=nil
clean(n)
-- One corrupt row cannot hide valid history, prices or gathering evidence.
reset()
FantasyGlassSpotterDB={
 settings={network=false,goldPanel=false,goldCount={herb=true,money=true}},nodesCleared201=true,
 goldSession={items={['herb:2589']=2,['herb:19']="invalid",[42]=1},elapsed=120,running=true,
  started="stale",money=20,byRoute={good={s=70,items={['herb:2589']=1}},broken=4},future="keep"},
 routeStats={good={s=100,v=200,runs=1,t="old"},broken="bad"},
 goldHistory={{s=180,v=320,t=1797500000},{v=false,t="bad"},false,{s=90,v=125,t=1797400000}},
 picked={a="bad"},pickedLast={b="bad"},nodeRespawn={Silverleaf={400,500,"bad",600},other="bad"},
 net={nodeRespawn={Peacebloom={a=false,b={460}}}},market={bad={t="broken"}},absent={bad={v=1,t="bad"}}}
n,cmd,emit,advance=boot("../")
n.db.market[n.MarketKey()]={prices={[2589]=500},t=time()}
g=n:GoldSession()
assert(g.value==1020 and g.seconds==120 and not g.running and n.db.goldSession.future=="keep")
assert(n:RouteGoldRate("good")==700*3600/170 and #n.db.goldHistory==2)
assert(n:GoldCSV():find("good",1,true) and n:NodeRespawn("Silverleaf")==400 and n:NodeRespawn("Peacebloom")==460)
assert(not n:ReportText():find("section unavailable",1,true))
clean(n)
-- A missing close event cannot leave an unlimited wallet or slot listener.
reset()
n,cmd,emit,advance=boot("../","rc-limited")
n.db.settings.goldPanel=false;n.db.settings.goldCount.money=true;n.db.settings.goldCount.mob=true
local wallet=100
GetMoney=function()return wallet end
GetNumLootItems=function()return 2 end
GetLootSlotType=function(i)return i==1 and 2 or 1 end
GetLootSlotLink=function()return "|Hitem:2589|h[Linen]|h" end
GetLootSlotInfo=function()return nil,"Linen",3,nil,1 end
n:GoldStart()
emit("LOOT_READY");wallet=130;emit("PLAYER_MONEY")
emit("LOOT_SLOT_CLEARED",2);emit("LOOT_SLOT_CLEARED",2)
assert(n:GoldSession().money==30 and n:GoldSession().items[1].q==3)
emit("LOOT_READY");advance(900);wallet=10130;emit("PLAYER_MONEY");emit("LOOT_SLOT_CLEARED",2)
assert(n:GoldSession().money==30 and n:GoldSession().items[1].q==3)
clean(n)
reset()
n,cmd,emit,advance=boot("../")
n.db.settings.goldPanel=false;n.db.settings.goldCount.money=true
local start=GetMoney()
GetMoney=function()return start end
emit("LOOT_READY");emit("LOOT_CLOSED");start=start+30;emit("PLAYER_MONEY")
advance(2);emit("LOOT_CLOSED");start=start+5000;emit("PLAYER_MONEY")
assert(n:GoldSession().money==30)
clean(n)
-- Simulate a client without native delayed calls and one that throws.
for _,mode in ipairs({"rc2-limited","timer-stub"}) do
 reset()
 n,cmd,emit,advance,_,frames=boot("../",mode)
 function Minimap:IsVisible()return true end
 function Minimap:GetZoom()return 0 end
 local function tick(time)
  advance(time)
  for i=1,#frames do
   local f=frames[i]
   if f:IsShown() and f.scripts.OnUpdate then f.scripts.OnUpdate(f,time) end
  end
 end
 n.db.settings.network=false
 local done=0
 n.After(1,function()done=done+1;n.After(0,function()done=done+10 end)end)
 tick(.25);assert(done==0)
 if mode=="rc2-limited" then
  assert(not C_Timer and n.missingEvents.PLAYER_REGEN_ENABLED and not FantasyGlassSpotterWelcome)
  InCombatLockdown=function()return false end
 end
 tick(1);assert(done==1)
 tick(1);assert(done==11 and FantasyGlassSpotterWelcome:IsShown())
 FantasyGlassSpotterWelcome:Hide()
 for i=1,3 do tick(2) end
 clean(n);assert(done==11 and n:CheckInstallation().title=="Checks passed")
 cmd("live");cmd("review");cmd("compat");clean(n)
end
print("RC2 gold pause, offline clocks, legacy bags, damaged history, stale loot and fallback timers passed")
