local ns={L=setmetatable({},{__index=function(_,k)return k end}),db={farmPrices={},farmHistory={},savedRoutes={}},Print=function()end}
local receiver,clock,cash,reads=nil,100,1000,0
local player,pet="Player-1-1","Pet-0-1-2-3-4-0000"
local a="Creature-0-1-2-3-410-00AC"
local b="Creature-0-1-2-3-410-00AD"
function CreateFrame()
 return {RegisterEvent=function()end,SetScript=function(_,_,handler)receiver=handler end}
end
function UnitGUID(unit) if unit=="player" then return player elseif unit=="pet" then return pet end end
function issecretvalue(v)return v=="blocked" end
function GetTime()return clock end
function GetMoney()return cash end
function time()return 1797900000 end
COMBATLOG_OBJECT_TYPE_NPC=2048
bit={band=function(v,k) if v==k then return k end return 0 end}
LOOT_ITEM_SELF="You receive %s."
LOOT_ITEM_PUSHED_SELF_MULTIPLE="You receive %sx%d."
local stacked="You receive |Hitem:2589|h[Linen]|hx3."
local function sendLoot(id)
 receiver(nil,"CHAT_MSG_LOOT",stacked,"","","","","",0,0,"",0,id)
end
Auctionator={API={v1={GetAuctionPriceByItemID=function()reads=reads+1;return 100 end}}}
C_Container={GetContainerNumSlots=function()error("busy")end,GetContainerItemInfo=function()end}
for _,name in ipairs({"Core","FarmTelemetry","Farming"}) do assert(loadfile(name..".lua"))("FGS",ns) end
ns.Print=function()end
ns.PlayerMapPos=function()return 1429,.1,.2 end
local calls=0
C_CombatLog={GetCurrentEventInfo=function()
 calls=calls+1
 return clock,"PARTY_KILL",false,player,"",0,0,a,"",2048
end}
for i=1,10000 do receiver(nil,"COMBAT_LOG_EVENT_UNFILTERED") end
assert(calls==0)
ns:FarmCommand("start")
local s=ns.farmSession; assert(s and not s.bags)
receiver(nil,"PARTY_KILL",player,a)
receiver(nil,"COMBAT_LOG_EVENT_UNFILTERED")
receiver(nil,"PARTY_KILL",player,"Player-1-999")
receiver(nil,"PARTY_KILL","blocked",a)
receiver(nil,"PARTY_KILL","other",b)
receiver(nil,"PARTY_KILL",player,"blocked")
assert(s.personalKills==1 and calls==0) -- the combat log is never read
C_CombatLog=nil
CombatLogGetCurrentEventInfo=function()return clock,"PARTY_KILL",false,pet,"",0,0,b,"",2048 end
receiver(nil,"COMBAT_LOG_EVENT_UNFILTERED")
receiver(nil,"PARTY_KILL",pet,b)
assert(s.personalKills==2 and calls==0)
sendLoot(10);sendLoot(10);sendLoot(11)
assert(s.loot[2589]==6 and s.lootRevision==2)
for i=1,29 do clock=clock+1;assert(ns:FarmSummary(s,true).loot==600) end
assert(reads==1)
clock=clock+3;ns:FarmSummary(s,true);assert(reads==2)
ns:FarmCommand("price 2589 175");assert(ns:FarmSummary(s,true).loot==1050)
ns:FarmCommand("unprice 2589");assert(ns:FarmSummary(s,true).loot==600)
sendLoot(12);assert(ns:FarmSummary(s,true).loot==900)
cash=1100;clock=300;receiver(nil,"PLAYER_LOGOUT");receiver(nil,"PLAYER_LOGOUT")
local h=ns.db.farmHistory[1]
assert(#ns.db.farmHistory==1 and h.auto and h.kills==2 and h.cash==100 and h.estimate==855)
assert(not ns.farmSession and not h.seenKills and not h.loot and not h.displayValue)
ns:FarmCommand("start");receiver(nil,"PLAYER_LOGOUT");assert(#ns.db.farmHistory==1)
ns:FarmCommand("start")
for i=1,2000 do
 receiver(nil,"PARTY_KILL",player,a..i)
 sendLoot(i)
end
s=ns.farmSession
assert(#s.seenKills.ring==256 and #s.seenLootLines.ring==256 and s.personalKills==2000 and s.loot[2589]==6000)
ns:FarmCommand("stop");receiver(nil,"PLAYER_LOGOUT");assert(#ns.db.farmHistory==2 and not ns.db.farmHistory[1].auto)
assert(#ns.errorLog==0)
print("DEV40 direct and combat-log events, deduplication, price caching and reload history passed")
