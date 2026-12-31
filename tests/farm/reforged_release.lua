-- Confirm that both the runtime report and each TOC identify the final build.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local main="FantasyGlassSpotter"
local data=main.."_Data"
local n,cmd,emit,advance=boot("../")
assert(n.version=="4.3.0" and n.ReforgedBuild=="Reforged")
assert(n.CHANGES[1].version==n.version and n.db.seenVersion=="4.3.0")
local saved=n:FarmProfile().lastPack
local report=n:CheckInstallation()
assert(report.title=="Checks passed" and report.issues==0 and #report.rows==6)
for i=1,2 do
 assert(report.rows[i].status=="Match" and report.rows[i].detail=="4.3.0  /  Reforged")
end
assert(report.rows[3].detail=="79 functions found")
assert(report.rows[4].status=="Verified" and report.rows[5].detail=="127 of 127 checks passed")
local diag=n:ReportText()
assert(diag:find("4.3.0 Reforged",1,true) and not diag:find("Reforged DEV",1,true))
-- A file from an earlier build can be readable but lack an essential function.
for _,key in ipairs({"ReadUnitGUID","RetryDataLoad","After","SetFarmLogoutHandler","ValidateGoldData"}) do
 local fn=assert(n[key])
 n[key]=nil
 local partial=n:CheckInstallation()
 assert(partial.title=="Review needed" and partial.rows[3].status=="Missing")
 assert(partial.rows[3].detail=="Missing "..key and partial.action:find("Reinstall both 4.3 folders",1,true))
 n[key]=fn
end
local get=C_AddOns.GetAddOnMetadata
for i,folder in ipairs({main,data}) do
 for _,tag in ipairs({"Reforged DEV12","Reforged DEV11","Reforged DEV10","Reforged DEV09","Reforged DEV08","Reforged DEV07","Reforged DEV06","Reforged DEV05","Reforged DEV04","Reforged DEV03","Reforged DEV02","Reforged DEV01","Reforged RC1","Reforged RC3","Reforged DEV14"}) do
  C_AddOns.GetAddOnMetadata=function(f,k)
   if f==folder and k=="X-Build" then return tag end
   return get(f,k)
  end
  local mismatch=n:CheckInstallation()
  assert(mismatch.title=="Review needed" and mismatch.rows[i].status=="Mismatch")
  assert(mismatch.rows[3-i].status=="Match")
 end
end
C_AddOns.GetAddOnMetadata=get
assert(n:CheckInstallation().title=="Checks passed")
assert(n:FarmProfile().lastPack==saved and not n.farmSession)
-- Local mode must remain local and keep existing sharing choices.
n.db.settings.bundled=false
n.db.settings.network=false;n.db.settings.shareParty=false;n.db.settings.shareGuild=false
n.db.settings.acceptShared=false
n.db.welcomed=true
logout(n,emit)
n,cmd,emit,advance=boot("../","legacy")
assert(n.version=="4.3.0" and n.ReforgedBuild=="Reforged")
assert(not FantasyGlassSpotterWhatsNew and not FantasyGlassSpotterWelcome)
assert(n:CheckInstallation().title=="Local mode" and not n.dataTried)
local ok,total=n:SelfTest(true)
assert(ok==120 and total==120)
local s=n.db.settings
assert(not s.network and not s.shareParty and not s.shareGuild and not s.acceptShared)
s.bundled=true
assert(n:CheckInstallation().title=="Checks passed" and n.foreverPack.version==42)
-- Explicit start and resume both enable the panel before the refresh.
-- Calling the underlying timer alone must still respect a hidden panel.
s.goldPanel=false
n:GoldStart()
assert(not FantasyGlassSpotterGold or not FantasyGlassSpotterGold:IsShown())
n:GoldPause()
for _,action in ipairs({"start","resume"}) do
 cmd("gold "..action)
 assert(s.goldPanel and n:GoldSession().running and FantasyGlassSpotterGold:IsShown())
 cmd("gold")
 assert(not s.goldPanel and not FantasyGlassSpotterGold:IsShown() and n:GoldSession().running)
 cmd("gold pause")
 assert(not n:GoldSession().running)
end
cmd("check");cmd("compat");cmd("live");clean(n)
print("4.3 release identity, stale build detection, partial installs, local mode and saved consent passed")

-- Hotfix 1. Count attempts at the API boundary so pcall cannot mask regressions.
for _,mode in ipairs({"normal","legacy","disabled","no-direct-kills"}) do
 local calls=0
 local function read() calls=calls+1;error("Restricted") end
 C_CombatLog={GetCurrentEventInfo=read}
 CombatLogGetCurrentEventInfo=read
 FantasyGlassSpotterDB=nil;FantasyGlassSpotterFarmDB=nil
 local n,cmd,emit,advance=boot("../",mode)
 assert(n.testRestrictedAttempts==0 and n:ReportText():find("4.3.0 Reforged",1,true))
 local direct=mode~="no-direct-kills"
 assert(n.farmPartyKillAvailable==direct)
 assert(n:ClientCompatibility().rows[5].status==(direct and "Registered" or "Unavailable"))
 cmd("farm start")
 local a,b="Creature-0-1-2-3-6-AC","Creature-0-1-2-3-6-AD"
 local unit=UnitGUID
 UnitGUID=function(u)if u=="pet" then return "Pet-1-2" end;return unit(u)end
 emit("PARTY_KILL","Player-1-2",a)
 emit("PARTY_KILL","Player-1-1",a)
 emit("PARTY_KILL","Player-1-1",a)
 emit("PARTY_KILL","Pet-1-2",b)
 assert((n.farmSession.personalKills or 0)==(direct and 2 or 0))
 emit("CHAT_MSG_LOOT","You receive |Hitem:2589|h[Linen]|hx3.")
 assert(n.farmSession.loot[2589]==3)
 cmd("farm stop");advance(60);logout(n,emit)
 local again=boot("../",mode)
 assert(again.testRestrictedAttempts==0 and n.testRestrictedAttempts==0 and calls==0)
 clean(again)
end
print("HF1 first login and reload, no protected registration, direct player and pet kills, duplicates, absent event and loot passed")

-- Hotfix 2. Exercise ID and text lookup on the real bundled TOCs and v42 data.
do
 local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
 local old="Filon d'étain"
 for _,mode in ipairs({"enUS","enGB","frFR"}) do
  FantasyGlassSpotterDB=nil;FantasyGlassSpotterFarmDB=nil
  local n,cmd,emit=boot("../",mode)
  assert(n:EnsureData())
  local fi=n.fieldIndex
  if mode=="frFR" then
   -- Spotter ships English herb and ore names on every client (saved node data uses them since 3.2.0)
   assert(fi.objects[1732]=="Tin Vein" and n.nodes["Tin Vein"] and not n.nodes[old] and not n.ResourceKey)
  else
   local a=n:FieldCheck(true)
   assert(a.complete and a.nodes==1121 and a.materials==47 and a.duplicates==0)
   assert(n:ReportText():find("4.3.0 Reforged",1,true))
   assert(fi.objects[1732]=="Tin Vein" and fi.objects[3764]=="Tin Vein" and fi.objects[1733]=="Silver Vein")
   assert(fi.objects[1619]=="Earthroot" and fi.objects[1622]=="Bruiseweed" and fi.objects[2043]=="Khadgar's Whisker")
   assert(fi.objects[656160]=="Wilted Peacebloom" and fi.objects[656161]=="Stunted Silverleaf")
   assert(fi.objects[2047]=="Truesilver Deposit" and fi.objects[181108]==fi.objects[2047])
   assert(n.nodes["Tin Vein"][2]==65 and n.nodes["Tin Vein"][3]==2771)
   assert(not n.nodes[old] and not n.foreverNodes[old] and n.foreverNodes["Tin Vein"])
   for _,key in pairs(fi.objects) do assert(not key:find("Object #") and n.nodes[key]) end
   assert(n:ItemName(727)=="Notched Shortsword" and n:ItemName(285264)=="Skyseer's Slippers")
   assert(n:ItemName(1465)=="Tigerbane" and n:ItemName(2771)=="Tin Ore")
   assert(n:LibrarySearch("Tigerbane","Loot")[1].id==1465)
   assert(n:FindItems("Witherbark Mallet")[1]==216483)
   assert(n:LibrarySearch("1732","Gather")[1].node=="Tin Vein")
   assert(n:LibrarySearch("earthroot","Gather")[1].plan=="Gather")
   assert(n:GatherCatalog("herb","terrestrine")[1]==nil)
   assert(n:GatherCatalog("ore","tin vein")[1].name=="Tin Vein")
   assert(n.NodeForItem(2770,"ore")=="Copper Vein" and n.NodeForItem(765,"herb")=="Silverleaf")
   cmd("nodes off");cmd("nodes copper vein")
   assert(n:NodeShown("Copper Vein") and not n:NodeShown("Poor Copper Vein"))
   assert(n.ResourceKey(old)=="Tin Vein" and n.ResourceKey(n.WireNode("Poor Copper Vein"))=="Poor Copper Vein")
   local p=n:FarmProfile()
   p.presets={{node=old,map=1413}}
   p.finds={{node=old,map=1413,x=.4,y=.51,at=time(),n=2,gaps={320}}}
   local db=n.db
   db.settings.nodes[old]=true
   db.nodeSpots={[old]={[1413]={{x=.31,y=.3,t=time(),n=2,mine=true}}},["Tin Vein"]={[1413]={{x=.7,y=.3,t=time(),n=1,others=true}}}}
   db.nodeRespawn={[old]={190,250},["Tin Vein"]={270}}
   db.picked={[old.."|1413|3100:3000"]=time()}
   db.savedRoutes.Custom={node={old,"Terrestrine"},mapID=1413,label="My custom title",kind="node",stops={{x=.1,y=.2},{x=.3,y=.4}}}
   logout(n,emit)
   n,cmd,emit=boot("../",mode)
   assert(n:EnsureData() and n:NodeShown("Tin Vein"))
   assert(#n.db.nodeSpots["Tin Vein"][1413]==2 and #n.db.nodeRespawn["Tin Vein"]==3)
   assert(n.db.savedRoutes.Custom.label=="My custom title" and n.db.savedRoutes.Custom.node[2]=="Earthroot")
   assert(n:FarmProfile().presets[1].node=="Tin Vein" and n:FarmProfile().finds[1].node=="Tin Vein")
   assert(n.db.picked["Tin Vein|1413|3100:3000"])
   assert(n:SelfTest()==127)
   assert(n:EnsureData() and #n.db.nodeSpots["Tin Vein"][1413]==2)
  end
  clean(n)
 end
 print("HF2 English client names, skill data, loot, French locale, saved references, search and community verification passed")
end

