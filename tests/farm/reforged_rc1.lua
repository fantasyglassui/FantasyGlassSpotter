-- RC1 release gates. Exercise the shipped TOCs with both directions of
-- account/character disagreement, including a duplicate logout signal.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local id="Tester-Test"
local function reset()
 FantasyGlassSpotterDB=nil;FantasyGlassSpotterFarmDB=nil
end
local function receipt(n)
 assert(n:RecordFarmLoot("You receive |Hitem:2589|h[Linen]|hx3.",123))
end
local function run(account,record,change)
 reset()
 local n,cmd,emit,advance=boot("../")
 assert(n.version=="4.0.1" and n.ReforgedBuild=="Reforged")
 assert(n:CheckInstallation().title=="Checks passed" and n.foreverPack.version==39)
 local shared=n.db.settings
 shared.record=account
 shared.network=false;shared.shareParty=false;shared.shareGuild=false
 shared.priceSource="market"
 n:UseCharacterSettings(true)
 local own=n.db.settings
 own.record=record;own.priceSource="vendor"
 n.db.market[n.MarketKey()]={prices={[2589]=1000},t=time()}
 local p=n:FarmProfile()
 cmd("farm start")
 receipt(n)
 if change then own.record=not record end
 local allow=own.record
 advance(72)
 local expected=n:ReviewSnapshot(nil,n.farmSession).earn
 local snapshots=0
 local orig=n.ArchiveFarmRun
 n.ArchiveFarmRun=function(self,...)
  snapshots=snapshots+1
  assert(self.db.settings==own and self:UsesCharacterSettings())
  return orig(self,...)
 end
 logout(n,emit)
 assert(n.db.settings==shared and shared.record==account and not n.farmSession and snapshots==1)
 assert(#p.runs==1 and p.runs[1].auto and p.runs[1].value==expected and #n.db.farmHistory==1)
 assert((p.runs[1].detail~=nil)==allow)
 if allow then assert((p.runs[1].detail.sales~=nil)==record) end
 assert(FantasyGlassSpotterDB.settings.record==account)
 assert(FantasyGlassSpotterDB.charSettings[id].record==allow)
 n,cmd,emit,advance=boot("../")
 assert(n:UsesCharacterSettings() and n.db.settings.record==allow and n.db.settings.priceSource=="vendor")
 p=n:FarmProfile()
 assert(#p.runs==1 and (p.runs[1].detail~=nil)==allow)
 assert(n.db.settings.shareParty==false and not n.db.settings.network)
 n:UseCharacterSettings(false)
 assert(n.db.settings.record==account and n.db.settings.priceSource=="market")
 clean(n)
end
for _,account in ipairs({true,false}) do
 for _,record in ipairs({true,false}) do
  run(account,record,false)
  run(account,record,true)
 end
end
-- Fault injection must never leave character settings in the account slot.
reset()
local n,cmd,emit,advance=boot("../")
local original=n.db.settings
original.network=false
n:UseCharacterSettings(true)
local own=n.db.settings
own.record=false
cmd("farm start");receipt(n)
n.FarmSummary=function()error("forced close failure")end
emit("PLAYER_LOGOUT");emit("PLAYER_LOGOUT")
assert(n.db.settings==original and not n:UsesCharacterSettings() and not n.farmSession)
assert(n.db.charSettings[id]==own and not own.record and not original.network)
assert(#n.errorLog==1 and n.errorLog[1].count==1 and n.errorLog[1].msg:find("forced close failure",1,true))
-- An optional registration failure must not interrupt startup or the tracker.
reset()
n,cmd,emit,advance=boot("../","rc-limited")
for _,e in ipairs({"PLAYER_TARGET_CHANGED","LOOT_CLOSED","DISPLAY_SIZE_CHANGED","UI_SCALE_CHANGED"}) do
 assert(n.missingEvents[e] and n:ReportText():find(e,1,true),e)
end
assert(FantasyGlassSpotterWelcome and FantasyGlassSpotterWelcome:IsShown())
FantasyGlassSpotterWelcome:Hide()
cmd("check");cmd("compat");cmd("live")
assert(FantasyGlassSpotterFarmDashboard:IsShown())
assert(n:LoadRoute({mapID=1429,label="Foothills",kind="item",stops={{x=.41,y=.42},{x=.39,y=.45}}},true))
assert(FantasyGlassSpotterRouteBar:IsShown())
cmd("farm start");receipt(n);advance(65);cmd("farm stop")
assert(n:FarmProfile().runs[1].detail.sales.units==3 and n:SelfTest()==127)
clean(n)
print("RC1 eight recording and reload combinations, active price source, failed close recovery and optional event guards passed")
