local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
for _,mode in ipairs({"enUS","enGB","frFR"}) do
 FantasyGlassSpotterDB=nil;FantasyGlassSpotterFarmDB=nil
 local n,cmd,emit,advance,click=boot("../",mode)
 assert(n:EnsureData())
 assert(n:ResolveFarmItem("|cffffffff|Hitem:2589:0:0:0|h[Linen Cloth]|h|r")==2589)
 assert(n:ResolveFarmItem(" item:2589 ")==2589 and not n:ResolveFarmItem("item:0"))
 local plan=n.CoachPlan
 n.CoachPlan=function(_,raw,minutes,mode)return raw=="2589x4" and minutes=="30" and mode=="Loot" end
 assert(n:SetRunPlan("|cffffffff|Hitem:2589:0|h[Cloth, Fine]|h|rx4","30","Loot"))
 assert(not n:SetRunPlan("|Hitem:2589|h[Cloth]|h,727","30","Loot"))
 assert(not n:SetRunPlan("|Hspell:2589|h[Cloth]|h","30","Loot"))
 assert(not n:SetRunPlan("|cffffffff|Hitem:2589|h[Cloth]|h","30","Loot"))
 n.CoachPlan=plan
 local names=n.oldCommunityLabel
 if mode=="frFR" then
  assert(not names and n.bundled[2757][1]=="Cinglenoir")
 else
  local count=0
  for id,old in pairs(names) do assert(n:NpcName(id)~=old);count=count+1 end
  -- up to 89: the pack and players' data can already carry the English name
  assert(count>0 and count<=89 and n:NpcName(2757)=="Blacklash" and n:NpcName(244525)=="Hyjal Bear")
  local mob={name="Cinglenoir",maps={}}
  n.db.mobs[2757]=mob
  assert(n:MobInfo(2757).name=="Blacklash" and mob.name=="Cinglenoir")
  mob.name="Observed"
  assert(n:MobInfo(2757).name=="Observed")
 end
 local s=n.db.settings
 s.shareParty=false;s.shareGuild=true;s.network=false;s.acceptShared=true
 assert(n:SharingSummary()=="Party off   /   Guild on   /   Network off   /   Receive on")
 cmd("welcome");click("Review sharing")
 assert(not FantasyGlassSpotterWelcome:IsShown() and FantasyGlassSpotterFarmDashboard:IsShown())
 assert(not s.network and not s.shareParty and s.shareGuild and s.acceptShared)
 assert(n.testRestrictedAttempts==0)
 clean(n)
end
print("4.0.1 name coverage, observed name precedence, sharing shortcut and link lookup passed")
