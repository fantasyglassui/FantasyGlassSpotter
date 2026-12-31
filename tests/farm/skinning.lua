-- Skinning you record, and skinning players sent on the website, fill gaps in the community pack.
local boot,_,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance=boot("../","players")
assert(n:EnsureData() and n:FieldReady())

-- the pack has no Devilsaurs at all: no spawns, no skinning
local DEVILSAUR,LEATHER,TYRANT=6498,15417,6500
assert(n.bundled[DEVILSAUR] and n.bundled[DEVILSAUR][7][1449])
assert(not (n.foreverSkinning[LEATHER] and n.foreverSkinning[LEATHER][DEVILSAUR]))
local before=n:FieldCheck(true)
assert(before.complete,"the pack check passes before anything is recorded")

-- skin a Devilsaur: a Skinning cast, then its loot
local slots={}
GetNumLootItems=function()return #slots end
GetLootSlotLink=function(i)return slots[i] and "|cffffffff|Hitem:"..slots[i][1].."::::::::60:::::|h[x]|h|r" end
GetLootSourceInfo=function(i)return slots[i] and slots[i][2],1 end
IsFishingLoot=function()return false end
local corpse=0
local function skin(npc,items)
 corpse=corpse+1
 local guid="Creature-0-1-2-3-"..npc.."-0000"..corpse
 slots={}
 for _,item in ipairs(items) do slots[#slots+1]={item,guid} end
 emit("UNIT_SPELLCAST_SUCCEEDED","player","Cast-0",10768)
 emit("LOOT_READY",false)
 advance(5)
end
local function loot(npc,items)
 corpse=corpse+1
 local guid="Creature-0-1-2-3-"..npc.."-0000"..corpse
 slots={}
 for _,item in ipairs(items) do slots[#slots+1]={item,guid} end
 emit("LOOT_READY",false)
 advance(5)
end

loot(DEVILSAUR,{11018})                     -- the kill's own loot is a drop, not skinning
skin(DEVILSAUR,{LEATHER})
local k,items=n:OwnSkins(DEVILSAUR)
assert(k==1 and items[LEATHER]==1,"one skinned Devilsaur")
assert(n.db.drops[DEVILSAUR].k==1 and not n.db.drops[DEVILSAUR].i[LEATHER],"the leather isn't counted as a drop")
emit("LOOT_READY",false)                     -- reopening the same skinning loot doesn't count again
assert((n:OwnSkins(DEVILSAUR))==1)
loot(DEVILSAUR,{4304})                       -- a later ordinary loot isn't skinning
assert((n:OwnSkins(DEVILSAUR))==1)
for _=1,4 do skin(DEVILSAUR,{LEATHER}) end
skin(DEVILSAUR,{LEATHER,15419})
k,items=n:OwnSkins(DEVILSAUR)
assert(k==6 and items[LEATHER]==6 and items[15419]==1)

-- the spawn book, the planner's skinning list and the library show it, with the mob's database spots
local found
for _,e in ipairs(n:SkinsOf(DEVILSAUR)) do if e[1]==LEATHER then found=e end end
assert(found and found[2]==1 and found[3]==6,"spawn book: Devilsaur Leather from 6 of 6 skins")
local rows=n:SpawnDrops(DEVILSAUR,true)
assert(rows[1].item==LEATHER and rows[1].mode=="Skin","spawn book rows can plan a skinning run")
assert(n.foreverSpawns[DEVILSAUR] and n.foreverSpawns[DEVILSAUR][1449],"the planner uses the database's Devilsaur spots")
local listed
for _,r in ipairs(n:FarmBrowse(tostring(LEATHER),true)) do if r.id==LEATHER then listed=r end end
assert(listed and listed.count==1,"the planner's skinning list has Devilsaur Leather")
local lib
for _,r in ipairs((n:LibrarySearch(tostring(LEATHER),"All"))) do if r.id==LEATHER and r.kind=="Skin" then lib=r end end
assert(lib and lib.plan=="Skin" and lib.maps[1449],"the library lists it, plannable in Un'Goro")

-- the pack check still sees the pack alone
local after=n:FieldCheck(true)
for _,f in ipairs({"mapped","mobs","loot","skins","flags","duplicates"}) do assert(after[f]==before[f],f) end
assert(after.complete)

-- the website code carries it in the drops block, with the ID moved up
local code=n:ContributionCode()
assert(code:find(";D"..(90000000+DEVILSAUR).."=6:15417.6,15419.1",1,true),"skinning in the code: "..(code:match(";(D9%d+=[^;]*)") or "none"))
assert(code:find(";D"..DEVILSAUR.."=2:",1,true),"drops stay in their own block")
-- a row the pack has, for the next part
local packItem,packNpc,packRow
for item,list in pairs(n.foreverSkinning) do
 for npc,r in pairs(list) do
  if not n:IsPlayerRow("skins",item,npc) then packItem,packNpc,packRow=item,npc,{r[1],r[2],r[3]};break end
 end
 if packItem then break end
end
clean(n)

-- skinning other players sent (Community.lua) fills a gap; where the pack has a row, the pack's numbers stay
n=boot("../","players")
local load=C_AddOns.LoadAddOn
C_AddOns.LoadAddOn=function(name)
 local ok,why=load(name)
 n.communitySkins={[TYRANT]={12,LEATHER,12},[packNpc]={50,packItem,50}}
 n.communityLoot={}
 return ok,why
end
assert(n:EnsureData())
assert(n.foreverSkinning[LEATHER][TYRANT][1]==12 and n:IsPlayerRow("skins",LEATHER,TYRANT),"players' Tyrant Devilsaur skinning added")
local r=n.foreverSkinning[packItem][packNpc]
assert(r[1]==packRow[1] and r[2]==packRow[2] and r[3]==packRow[3] and not n:IsPlayerRow("skins",packItem,packNpc),"a pack row keeps the pack's numbers")
assert(n:FieldCheck(true).complete)
clean(n)
print("skinning recorded, shared and planned")
