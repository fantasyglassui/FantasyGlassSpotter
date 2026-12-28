-- RC3 regression cases. Use actual event handlers and saved-variable copies.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local function fresh()
 FantasyGlassSpotterDB=nil;FantasyGlassSpotterFarmDB=nil
 return boot("../")
end
local n,cmd,emit,advance,_,frames=fresh()
assert(n.ReforgedBuild=="Reforged" and n.version=="4.0.0")
local function update()
 function Minimap:IsVisible()return false end
 for i=1,#frames do
  local f=frames[i]
  if f:IsShown() and f.scripts.OnUpdate then f.scripts.OnUpdate(f,1) end
 end
 clean(n)
end
-- A two-hour logout and a reload in the same idle window must not
-- reset it, charge offline time, or leave a running panel hidden.
n.db.settings.goldPanel=true;n.db.settings.goldIdle=10
n:GoldStart()
advance(120)
n:GoldAddItem(2589,3,"herb")
advance(65)
logout(n,emit);advance(7200)
n,cmd,emit,advance,_,frames=boot("../")
update()
assert(n:GoldSession().running and n:GoldSession().seconds==210)
assert(FantasyGlassSpotterGold and FantasyGlassSpotterGold:IsShown())
assert(n.Now()-n.db.goldSession.lastLoot==90 and n.db.goldSession.resumeIdle==nil)
advance(360);logout(n,emit);advance(3600)
n,cmd,emit,advance,_,frames=boot("../")
advance(124);update()
assert(n:GoldSession().running and n:GoldSession().seconds==719)
advance(2);update()
local g=n:GoldSession()
assert(not g.running and g.seconds==120 and g.items[1].q==3)
-- The prior build had no idle offset. Resume without fabricating idle time.
n:GoldStart();n:GoldAddItem(2589,2,"herb")
n.db.settings.goldPanel=false
logout(n,emit)
FantasyGlassSpotterDB.goldSession.resumeIdle=nil
advance(86400)
n,cmd,emit,advance,_,frames=boot("../")
update()
assert(n:GoldSession().running and n.Now()-n.db.goldSession.lastLoot==25)
assert(not FantasyGlassSpotterGold or not FantasyGlassSpotterGold:IsShown())
n:GoldPause();logout(n,emit);advance(86400)
n,cmd,emit,advance,_,frames=boot("../");update()
assert(not n:GoldSession().running and n.db.goldSession.manual)

-- Only retry a full load when safe. No hidden polling during combat.
n,cmd,emit,advance=fresh()
local load=C_AddOns.LoadAddOn
local tries,busy=0,true
InCombatLockdown=function()return busy end
C_AddOns.LoadAddOn=function(name)
 tries=tries+1
 if busy then return nil,"IN_COMBAT" end
 return load(name)
end
assert(n:CheckInstallation().title=="Review needed" and n.dataRetry=="combat")
assert(n:CheckInstallation().rows[4].detail:find("combat") and tries==1)
for i=1,1000 do assert(not n:EnsureData()) end
assert(tries==1 and not n.bundled)
busy=false;emit("PLAYER_REGEN_ENABLED");assert(tries==1)
assert(n:EnsureData() and tries==2 and n.foreverPack.version==39 and not n.dataFailure)
assert(n:CheckInstallation().title=="Checks passed" and tries==2)
clean(n)
n,cmd,emit,advance=fresh()
load=C_AddOns.LoadAddOn
tries=0
C_AddOns.LoadAddOn=function(name)
 tries=tries+1
 if tries==1 then error("Temporary refusal") end
 return load(name)
end
assert(not n:EnsureData() and n.dataRetry=="manual")
for i=1,100 do assert(not n:EnsureData()) end
n.db.settings.bundled=false;assert(n:CheckInstallation().title=="Local mode" and tries==1)
n.db.settings.bundled=true;assert(n:CheckInstallation().title=="Checks passed" and tries==2)
clean(n)
for _,reason in ipairs({"DISABLED","MISSING","INCOMPATIBLE"}) do
 n,cmd,emit,advance=fresh()
 tries=0;load=C_AddOns.LoadAddOn
 C_AddOns.LoadAddOn=function()tries=tries+1;return nil,reason end
 for i=1,3 do assert(n:CheckInstallation().title=="Review needed") end
 assert(tries==1 and n.dataFailure==reason and not n.dataRetry)
 load("FantasyGlassSpotter_Data")
 assert(n:CheckInstallation().title=="Checks passed" and not n.dataFailure)
 clean(n)
end

-- During a loading screen or restricted unit access the target can be
-- absent, unreadable, or empty. Never use a previously visible identity.
n,cmd,emit,advance=fresh()
assert(n:EnsureData())
local guid=UnitGUID
local function tryKeys()
 FantasyGlassSpotter_TrackTarget()
 FantasyGlassSpotter_WatchTarget()
 FantasyGlassSpotter_Waypoint()
 cmd("watch");cmd("untrack");cmd("route")
 assert(not next(n.db.tracked) and not next(n.db.watchlist) and not n.route)
 assert(not n:ReportText():find("section unavailable",1,true))
 assert(n:ClientCompatibility().rows[5].status=="Unavailable")
 clean(n)
end
UnitGUID=nil;tryKeys()
UnitGUID=function()error("Client loading")end;tryKeys()
UnitGUID=function()return "" end;tryKeys()
local mob="Creature-0-1-2-3-6-AC"
UnitGUID=function(u)if u=="target" then return mob end;return guid(u)end
FantasyGlassSpotter_TrackTarget();assert(n.db.tracked[6])
FantasyGlassSpotter_WatchTarget();assert(n.db.watchlist[6])
UnitGUID=guid
-- Even clients with combat log reader stubs must never be probed.
local attempts=0
local function forbidden()attempts=attempts+1;error("Unexpected combat reader")end
C_CombatLog={GetCurrentEventInfo=forbidden}
CombatLogGetCurrentEventInfo=forbidden
cmd("farm start")
local s=n.farmSession
for i=1,20 do emit("COMBAT_LOG_EVENT_UNFILTERED") end
emit("PARTY_KILL","Player-1-1",mob)
emit("PARTY_KILL","Player-1-1",mob)
assert(s.personalKills==1 and attempts==0 and n.testRestrictedAttempts==0)
advance(16)
emit("PARTY_KILL","Player-1-1","Creature-0-1-2-3-6-AD")
assert(s.personalKills==2 and attempts==0)
cmd("farm stop");clean(n)
print("RC3 gold idle and panel restore, safe data recovery, unit access and direct kills passed")
