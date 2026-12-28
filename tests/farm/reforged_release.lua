-- Confirm that both the runtime report and each TOC identify the final build.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local main="FantasyGlassSpotter"
local data=main.."_Data"
local n,cmd,emit,advance=boot("../")
assert(n.version=="4.0.0" and n.ReforgedBuild=="Reforged")
assert(n.CHANGES[1].version==n.version and n.db.seenVersion=="4.0.0")
local saved=n:FarmProfile().lastPack
local report=n:CheckInstallation()
assert(report.title=="Checks passed" and report.issues==0 and #report.rows==6)
for i=1,2 do
 assert(report.rows[i].status=="Match" and report.rows[i].detail=="4.0.0  /  Reforged")
end
assert(report.rows[3].detail=="45 functions found")
assert(report.rows[4].status=="Verified" and report.rows[5].detail=="127 of 127 checks passed")
local diag=n:ReportText()
assert(diag:find("4.0.0 Reforged",1,true) and not diag:find("Reforged RC",1,true))
-- A file from an earlier build can be readable but lack an essential function.
for _,key in ipairs({"ReadUnitGUID","RetryDataLoad","After","SetFarmLogoutHandler","ValidateGoldData"}) do
 local fn=assert(n[key])
 n[key]=nil
 local partial=n:CheckInstallation()
 assert(partial.title=="Review needed" and partial.rows[3].status=="Missing")
 assert(partial.rows[3].detail=="Missing "..key and partial.action:find("Reinstall both 4.0 folders",1,true))
 n[key]=fn
end
local get=C_AddOns.GetAddOnMetadata
for i,folder in ipairs({main,data}) do
 for _,tag in ipairs({"Reforged RC1","Reforged RC2","Reforged RC3","Reforged DEV14"}) do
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
assert(n.version=="4.0.0" and n.ReforgedBuild=="Reforged")
assert(not FantasyGlassSpotterWhatsNew and not FantasyGlassSpotterWelcome)
assert(n:CheckInstallation().title=="Local mode" and not n.dataTried)
local ok,total=n:SelfTest(true)
assert(ok==120 and total==120)
local s=n.db.settings
assert(not s.network and not s.shareParty and not s.shareGuild and not s.acceptShared)
s.bundled=true
assert(n:CheckInstallation().title=="Checks passed" and n.foreverPack.version==39)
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
print("4.0 release identity, stale build detection, partial installs, local mode and saved consent passed")

-- Hotfix 1. Count attempts at the API boundary so pcall cannot mask regressions.
for _,mode in ipairs({"normal","legacy","disabled","no-direct-kills"}) do
 local calls=0
 local function read() calls=calls+1;error("Restricted") end
 C_CombatLog={GetCurrentEventInfo=read}
 CombatLogGetCurrentEventInfo=read
 FantasyGlassSpotterDB=nil;FantasyGlassSpotterFarmDB=nil
 local n,cmd,emit,advance=boot("../",mode)
 assert(n.testRestrictedAttempts==0 and n:ReportText():find("4.0.0 Reforged",1,true))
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
