-- Simulated farming at five seconds per kill. No wall clock or game client required.
local ns={L=setmetatable({},{__index=function(_,k)return k end})}
local now,receiver,guid=0,nil,nil
function CreateFrame()
 return {RegisterEvent=function()end,SetScript=function(_,key,fn)if key=="OnEvent" then receiver=fn end end}
end
local link="|Hitem:2589|h[Linen Cloth]|h"
LOOT_ITEM_SELF_MULTIPLE="You receive %sx%d."
function GetLootSlotLink()return link end
function GetNumLootItems()return 1 end
function GetLootSourceInfo()return guid,3 end
function UnitGUID(unit)if unit=="player" then return "Player-1-1" end end
function GetTime()return now end
function time()return 1797900000+now end
function GetMoney()return 100+now end
for _,file in ipairs({"Core","FarmTelemetry","Farming","FarmLearning","FarmEconomy","FarmField"}) do
 assert(loadfile(file..".lua"))("FantasyGlassSpotter",ns)
end
ns.Print=function()end
ns.FormatDuration=tostring
ns.PlayerMapPos=function()return 1429,.45,.38 end
ns.db={settings={record=true,bundled=true},farmPrices={[2589]=100},savedRoutes={},farmHistory={}}
ns.bundled={}
ns.foreverSpawns={[6]={[1429]={45,38}}}
ns.foreverLoot={[2589]={[6]={17,49,17}}}
ns.foreverSkinning={}
local function send(...)receiver(nil,...)end
local function heap()collectgarbage("collect");return collectgarbage("count")end
local function count(t)local n=0;for _ in pairs(t) do n=n+1 end;return n end
local function kill()
 send("PARTY_KILL","Player-1-1",guid)
end
local function chat(id)
 send("CHAT_MSG_LOOT","You receive "..link.."x3.","","","","","",0,0,"",0,id)
end
local warm
ns:FarmCommand("start")
local s=ns.farmSession
for i=1,8640 do
 now=now+5
 guid="Creature-0-1-2-3-6-"..i
 kill();kill()
 if i==1 then
  for _,k in ipairs({"record","bundled"}) do
   ns.db.settings[k]=false
   send("LOOT_OPENED",true,false)
   assert(not s.observed)
   ns.db.settings[k]=true
  end
 end
 send("LOOT_OPENED",true,false);send("LOOT_OPENED",true,false)
 chat(i);chat(i)
 local q=ns:FarmSummary(s,true)
 assert(q.kills==i and q.elapsed==5*i and q.loot==300*i and q.unknown==0)
 assert(s.observed==i and s.lootRevision==i)
 if i==1024 then warm=heap() end
end
local delta=heap()-warm
assert(delta<512,"Unexpected retained heap increase in KiB "..delta)
assert(count(s.seenKills.keys)==256 and count(s.seenLootLines.keys)==256 and count(s.sourceKeys)==256)
assert(ns.farmMatched==8640 and ns.farmSkipped==8640)
send("PLAYER_LOGOUT");send("PLAYER_LOGOUT")
local h=ns.db.farmHistory
assert(#h==1 and h[1].kills==8640 and h[1].elapsed==43200 and h[1].cash==43200)
assert(h[1].estimate==8640*285 and not h[1].loot and not h[1].seenKills)
local p=ns:FarmProfile()
assert(#p.runs==1 and p.runs[1].samples==8640 and p.runs[1].value==h[1].estimate)
assert(count(p.sources)==1)
local _,source=next(p.sources)
assert(source.n==8640 and source.items[2589].hits==8640 and source.items[2589].units==25920)
for i=1,25 do
 ns:FarmCommand("start")
 now=now+65
 ns:FarmCommand("stop")
end
assert(#ns.db.farmHistory==20 and #p.runs==20 and p.runs[20].at==time()-19*65)
assert(not ns.farmSession and #ns.errorLog==0)
print(string.format("DEV47 12 simulated hours, 8640 kills, 25920 items, 20 retained histories. Heap change %.1f KiB",delta))
-- A changing Auctionator provider is sampled once on close.
local reads=0
Auctionator={API={v1={GetAuctionPriceByItemID=function()
 reads=reads+1;return 100*reads
end}}}
ns:FarmCommand("unprice 2589")
ns:FarmCommand("start");chat(99999);now=now+10
send("PLAYER_LOGOUT")
assert(reads==1 and p.runs[1].value==285 and ns.db.farmHistory[1].estimate==285)
assert(not p.runs[1].quotes and not ns.db.farmHistory[1].quotes)
-- An optional detailed archive failure must never duplicate the main summary.
ns.db.farmHistory={}
ns.ArchiveFarmRun=function()error("simulated archive failure")end
ns:FarmCommand("start");chat(100000);now=now+10
send("PLAYER_LOGOUT");send("PLAYER_LOGOUT")
assert(not ns.farmSession and #ns.db.farmHistory==1 and ns.db.farmHistory[1].estimate==570)
assert(#ns.errorLog==1 and ns.errorLog[1].msg:find("simulated archive failure",1,true))
print("DEV47 changing price provider and failed run archive recovery passed")
