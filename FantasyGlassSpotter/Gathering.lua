-- Fantasy Glass Spotter: herbs, ore and treasure chests (from the bundled database)

local ADDON, ns = ...
-- English display names for community v39. Keys come from the installed Forever
-- QuestieDB 1.1.17 item and object IDs, under the same license as Loot.lua.
-- Item suffixes on randomly enchanted examples are not part of the base name.
do
local locale=GetLocale and GetLocale() or "enUS"
if locale=="enUS" or locale=="enGB" then
local items={
 [727]="Notched Shortsword",
 [1465]="Tigerbane",
 [1522]="Headhunting Spear",
 [1523]="Huge Stone Club",
 [1990]="Ballast Maul",
 [1997]="Pressed Felt Robe",
 [2075]="Priest's Mace",
 [2140]="Carving Knife",
 [2877]="Combatant Claymore",
 [2961]="Burnt Leather Vest",
 [2986]="Inscribed Leather Pants",
 [3000]="Brood Mother Carapace",
 [3058]="Forest Leather Gloves",
 [3186]="Viking Sword",
 [3196]="Edged Bastard Sword",
 [3210]="Brutal War Axe",
 [3282]="Battle Chain Pants",
 [3283]="Battle Chain Tunic",
 [3288]="Tribal Vest",
 [3307]="Barbaric Cloth Boots",
 [3314]="Ceremonial Leather Gloves",
 [3430]="Sniper Rifle",
 [3652]="Hunting Buckler",
 [4037]="Silver-thread Pants",
 [4041]="Aurora Cowl",
 [4047]="Mistscape Boots",
 [4059]="Glyphed Bracers",
 [4088]="Dreadblade",
 [4567]="Merc Sword",
 [4569]="Staunch Hammer",
 [4575]="Medicine Staff",
 [4661]="Bright Mantle",
 [4718]="Nightsky Mantle",
 [4737]="Imperial Leather Spaulders",
 [4738]="Imperial Leather Belt",
 [4998]="Blood Ring",
 [6412]="Chief Brigadier Boots",
 [6417]="Aurora Cloak",
 [6420]="Glyphed Boots",
 [6432]="Imperial Cloak",
 [6552]="Bard's Tunic",
 [6569]="Shimmering Robe",
 [6570]="Shimmering Sash",
 [7356]="Elder's Cloak",
 [7369]="Elder's Robe",
 [7412]="Infiltrator Gloves",
 [7414]="Infiltrator Pants",
 [7418]="Phalanx Breastplate",
 [7435]="Twilight Mantle",
 [7443]="Sentinel Gloves",
 [7444]="Sentinel Boots",
 [7446]="Sentinel Cloak",
 [7448]="Sentinel Girdle",
 [7463]="Sentinel Buckler",
 [7465]="Knight's Crest",
 [7475]="Regal Cuffs",
 [7480]="Ranger Gloves",
 [7488]="Captain's Circlet",
 [7526]="Gossamer Belt",
 [7527]="Cabalist Chestpiece",
 [7530]="Cabalist Gloves",
 [7611]="Mistscape Stave",
 [8111]="Hibernal Mantle",
 [8112]="Hibernal Pants",
 [8121]="Heraldic Gloves",
 [8161]="Jouster's Visor",
 [8178]="Training Sword",
 [8180]="Hunting Bow",
 [8194]="Goblin Nutcracker",
 [9287]="Field Plate Gauntlets",
 [9288]="Field Plate Girdle",
 [9753]="Nomad Buckler",
 [9792]="Ivycloth Boots",
 [9815]="Fortified Leggings",
 [9824]="Durable Shoulders",
 [9825]="Durable Pants",
 [9826]="Durable Robe",
 [9828]="Scaled Leather Boots",
 [9829]="Scaled Leather Bracers",
 [9839]="Banded Gauntlets",
 [9845]="Conjurer's Shoes",
 [9848]="Conjurer's Gloves",
 [9849]="Conjurer's Hood",
 [9854]="Archer's Jerkin",
 [9877]="Sorcerer Cloak",
 [9879]="Sorcerer Bracelets",
 [9885]="Huntsman's Boots",
 [9895]="Jazeraint Boots",
 [9896]="Jazeraint Bracers",
 [9898]="Jazeraint Cloak",
 [9907]="Royal Boots",
 [9910]="Royal Gloves",
 [9924]="Tracker's Tunic",
 [9939]="Abjurer's Gloves",
 [9949]="Chieftain's Bracers",
 [9964]="Warmonger's Leggings",
 [9966]="Embossed Plate Armor",
 [10058]="Duskwoven Sandals",
 [10079]="Lord's Cape",
 [10088]="Gothic Plate Girdle",
 [10089]="Gothic Sabatons",
 [10094]="Gothic Plate Vambraces",
 [10119]="Ornate Greaves",
 [10124]="Ornate Legguards",
 [10127]="Revenant Bracers",
 [10223]="Nightshade Armguards",
 [10228]="Nightshade Spaulders",
 [10365]="Emerald Shield",
 [11973]="Hematite Link",
 [12022]="Iridium Chain",
 [12030]="Jet Chain",
 [12031]="Lodestone Necklace",
 [13017]="Hellslayer Battle Axe",
 [13022]="Gryphonwing Long Bow",
 [13041]="Guardian Blade",
 [13089]="Skibi's Pendant",
 [14090]="Beaded Britches",
 [14091]="Beaded Robe",
 [14094]="Beaded Wraps",
 [14114]="Aboriginal Footwraps",
 [14119]="Aboriginal Loincloth",
 [14122]="Ritual Bands",
 [14160]="Pagan Bands",
 [14179]="Watcher's Cape",
 [14209]="Vital Sash",
 [14210]="Vital Cape",
 [14233]="Embersilk Leggings",
 [14243]="Darkmist Mantle",
 [14248]="Lunar Bindings",
 [14285]="Opulent Boots",
 [14321]="Resplendent Cloak",
 [14322]="Resplendent Circlet",
 [14364]="Mystic's Slippers",
 [14366]="Mystic's Bracelets",
 [14374]="Sanguine Sandals",
 [14424]="Silksand Legwraps",
 [14448]="Highborne Bracelets",
 [14561]="Prospector's Cuffs",
 [14722]="War Paint Anklewraps",
 [14723]="War Paint Bindings",
 [14724]="War Paint Cloak",
 [14759]="Enduring Bracers",
 [14855]="Vanguard Gauntlets",
 [14906]="Brutish Belt",
 [14911]="Brutish Boots",
 [14923]="Lofty Armguards",
 [14939]="Warbringer's Chestguard",
 [15011]="Lupine Cord",
 [15012]="Lupine Slippers",
 [15132]="Cutthroat's Armguards",
 [15157]="Nocturnal Leggings",
 [15161]="Imposing Belt",
 [15210]="Raider Shortsword",
 [15215]="Furious Falchion",
 [15223]="Jagged Star",
 [15226]="Giant Club",
 [15227]="Diamond-Tip Bludgeon",
 [15228]="Smashing Star",
 [15231]="Splitting Hatchet",
 [15234]="Greater Scythe",
 [15235]="Crescent Edge",
 [15240]="Demon's Claw",
 [15268]="Twin-bladed Axe",
 [15274]="Diviner Long Staff",
 [15306]="Feral Bindings",
 [15322]="Smoothbore Gun",
 [15348]="Pathfinder Bracers",
 [15366]="Trickster's Leggings",
 [15369]="Wolf Rider's Belt",
 [15379]="Rageclaw Boots",
 [15391]="Jadefire Cap",
 [15486]="War Torn Shield",
 [15492]="Bloodspattered Sash",
 [15494]="Bloodspattered Shield",
 [15500]="Outrunner's Chestguard",
 [15503]="Outrunner's Legguards",
 [15510]="Grunt's Belt",
 [15549]="Thick Scale Belt",
 [15584]="Sparkleshell Shield",
 [15674]="Magnificent Greaves",
 [15693]="Grand Shoulders",
 [216483]="Witherbark Mallet",
 [282716]="Imbued Scaled Cuffs",
 [285264]="Skyseer's Slippers",
}
local aliases={
 ["Doulourante"]="Bruiseweed",
 ["Feuillargent rabougri"]="Stunted Silverleaf",
 ["Filon d'argent"]="Silver Vein",
 ["Filon d'étain"]="Tin Vein",
 ["Filon de cuivre appauvri"]="Poor Copper Vein",
 ["Moustache de Khadgar"]="Khadgar's Whisker",
 ["Object #123848"]="Ooze Covered Thorium Vein",
 ["Object #165658"]="Dark Iron Deposit",
 ["Object #175404"]="Rich Thorium Vein",
 ["Object #176645"]="Mithril Deposit",
 ["Object #181108"]="Truesilver Deposit",
 ["Object #2047"]="Truesilver Deposit",
 ["Object #656160"]="Wilted Peacebloom",
 ["Petit filon de thorium"]="Small Thorium Vein",
 ["Terrestrine"]="Earthroot",
}

-- Keep older clients able to read the few nodes with no original English key.
local legacy={["Poor Copper Vein"]="Filon de cuivre appauvri",
 ["Stunted Silverleaf"]="Feuillargent rabougri",["Wilted Peacebloom"]="Object #656160"}
function ns.WireNode(name) return legacy[name] or name end
function ns.ResourceKey(name) return aliases[name] or name end

-- Merge only the named pieces of a saved record. Route titles, custom names,
-- notes, coordinates, preferences outside gathering and other fields stay put.
local function settings(s)
 local t=type(s)=="table" and s.nodes
 if type(t)~="table" then return end
 for from,to in pairs(aliases) do
  if t[from]~=nil then t[to]=t[to] or t[from];t[from]=nil end
 end
end
local function route(r)
 if type(r)~="table" then return end
 if type(r.node)=="table" then
  for i,name in ipairs(r.node) do r.node[i]=aliases[name] or name end
 elseif aliases[r.node] then
  if r.label==r.node then r.label=aliases[r.node] end
  r.node=aliases[r.node]
 end
end
local function append(a,b)
 for _,v in ipairs(b) do a[#a+1]=v end
end
local function merge(tableByName,from,to,mode)
 if type(tableByName)~="table" then return end
 local src,dst=tableByName[from],tableByName[to]
 if type(src)~="table" or src==dst then return end
 if dst==nil then tableByName[to],tableByName[from]=src,nil;return end
 if type(dst)~="table" then return end
 if mode=="times" then
  append(dst,src)
 else
  for key,row in pairs(src) do
   local old=dst[key]
   if not old then dst[key]=row
   elseif type(old)=="table" and type(row)=="table" and row~=old then
    if mode=="peers" then
     if (tonumber(row[3]) or 0)>(tonumber(old[3]) or 0) then dst[key]=row end
    else append(old,row) end
   end
  end
 end
 tableByName[from]=nil
end
local function keyed(t)
 if type(t)~="table" then return end
 local move={}
 for key in pairs(t) do
  local name=type(key)=="string" and key:match("^([^|]+)|")
  if aliases[name] then move[key]=aliases[name]..key:sub(#name+1) end
 end
 for old,new in pairs(move) do
  local a,b=t[old],t[new]
  if b==nil then t[new]=a
  elseif type(a)=="number" and type(b)=="number" then t[new]=math.max(a,b)
  elseif type(a)=="table" and type(b)=="table" then
   b.t=math.max(tonumber(b.t) or 0,tonumber(a.t) or 0)
   b.n=(tonumber(a.n) or 0)+(tonumber(b.n) or 0)
   if type(a.from)=="table" and type(b.from)=="table" then
    for k in pairs(a.from) do b.from[k]=true end
   end
  else t[old]=a end
  if b==nil or type(a)==type(b) then t[old]=nil end
 end
end
local function saved(self)
 local db=self.db
 if type(db)~="table" then return end
 settings(db.settings)
 if self.OtherSettings then settings(self:OtherSettings()) end
 if type(db.charSettings)=="table" then for _,s in pairs(db.charSettings) do settings(s) end end
 local net=type(db.net)=="table" and db.net or {}
 for from,to in pairs(aliases) do
  merge(db.nodeSpots,from,to,"spots")
  merge(db.nodeRespawn,from,to,"times")
  merge(net.nodeRespawn,from,to,"peers")
 end
 keyed(db.picked);keyed(db.pickedLast);keyed(db.nodeConfirm);keyed(net.nodeConfirm)
 route(db.farmResume);route(self.route)
 if type(db.savedRoutes)=="table" then for _,r in pairs(db.savedRoutes) do route(r) end end
 local p=FantasyGlassSpotterFarmDB
 if type(p)=="table" then
  for _,k in ipairs({"finds","presets"}) do
   if type(p[k])=="table" then for _,q in ipairs(p[k]) do route(q) end end
  end
 end
end
-- Keep the native community layer separate. For the map overlay, apply the
-- same 0.2 percent preference for a measured point as the v39 importer.
local function overlay(new,old)
 local out={}
 append(out,new)
 for j=1,#old-1,2 do
  local near=false
  for k=1,#new-1,2 do
   if (old[j]-new[k])^2+(old[j+1]-new[k+1])^2<=.04 then near=true;break end
  end
  if not near then out[#out+1]=old[j];out[#out+1]=old[j+1] end
 end
 return out
end
function ns:ApplyResourceNames()
 if not self.FieldReady or not self:FieldReady() then return end
 -- English labels from QuestieDB for Forever, GPLv3. Match both the
 -- ID and old display string so updated packs and player names win.
 local english={
  [2757]={"Cinglenoir","Blacklash"},
  [3395]={"Verog le Derviche","Verog the Dervish"},
  [4490]={"Grenka Hurlesang","Grenka Bloodscreech"},
  [7808]={"Chouettard maraudeur","Marauding Owlbeast"},
  [7809]={"Embusquée Vilebranche","Vilebranch Ambusher"},
  [9522]={"Embusqué rochenoire","Blackrock Ambusher"},
  [12940]={"Vorsha la Flagellante","Vorsha the Lasher"},
  [13136]={"Bourdon de la Ruche'Ashi","Hive'Ashi Drone"},
  [239966]={"Mande-flots de la baie des tempêtes","Storm Bay Tidecaller"},
  [243509]={"Gelée nocive","Noxious Slime"},
  [244525]={"Ours d'Hyjal","Hyjal Bear"},
  [244530]={"Ours d'Hyjal corrompu","Tainted Hyjal Bear"},
  [248041]={"Cerf d'Hyjal","Hyjal Stag"},
  [248299]={"Ormepatte","Elmpaw"},
  [248395]={"Massif corrompu","Tainted Shrubbery"},
  [248474]={"Géosculpteur Yip","Geosculptor Yip"},
  [249053]={"Chouette d'Hyjal","Hyjal Owl"},
  [249219]={"Protecteur peau-d'écorce","Barkskin Den Watcher"},
  [249220]={"Harpie aile-de-ver","Wormwing Harpy"},
  [249221]={"Sorcière du vent aile-de-ver","Wormwing Windwitch"},
  [249222]={"Embusquée aile-de-ver","Wormwing Ambusher"},
  [249228]={"Vorace écorcheur","Fleshflay Ravener"},
  [249229]={"Gangregarde sentinelle","Felguard Sentinel"},
  [249230]={"Molosse profanateur","Defiling Hound"},
  [249238]={"Mastodonte de la Légion","Legion Hulk"},
  [249247]={"Soldat oublié","Forgotten Soldier"},
  [249490]={"Chimaerok soufflevif","Wildbreath Chimaerok"},
  [249491]={"Saute-vents des montagnes","Mountain Squallclimber"},
  [249551]={"Sectateur noirépine","Blackthorne Cultist"},
  [250282]={"Oracle aileron noir","Vile Fin Seer"},
  [250868]={"Vuldrène","Vuldren"},
  [250873]={"Jeune vuldrène","Juvenile Vuldren"},
  [250874]={"Alpha vuldrène","Vuldren Alpha"},
  [250926]={"Ursera famélique","Scrawny Ursera"},
  [250927]={"Ursera trombenoire","Shadowgale Ursera"},
  [250928]={"Ursera des hautes-terres","Highlands Ursera"},
  [250937]={"Charognard ursera","Ursera Scavenger"},
  [251143]={"Vents tourbillonnants","Roiling Winds"},
  [251145]={"Brute al'aketh","Al'Aketh Brute"},
  [251160]={"Convertie al'aketh","Al'Aketh Convert"},
  [251169]={"Mouche-cirrus agaçante","Pesky Cirrusfly"},
  [251245]={"Fièregriffe","Prideclaw"},
  [251261]={"Matriarche hippogriffe","Hippogryph Matriarch"},
  [251284]={"Protecteur hippogriffe","Hippogryph Protector"},
  [251291]={"Jeune hippogriffe","Hippogryph Youth"},
  [251448]={"Néophyte al'aketh","Al'Aketh Neophyte"},
  [251451]={"Embusquée al'aketh","Al'Aketh Ambusher"},
  [251622]={"Voltemouche","Flutterfly"},
  [251661]={"Trotteur des trombes","Galestrider"},
  [251662]={"Foudre vivante","Living Lightning"},
  [251676]={"Creux du vent","Wind Hollow"},
  [251707]={"Trotteur des trombes hargneux","Ornery Galestrider"},
  [251918]={"Bandit des hautes-terres","Highlands Bandit"},
  [252063]={"Garde-tanière mort-bois","Deadwood Den Guardian"},
  [252068]={"Mande-foudre al'aketh","Al'Aketh Stormcaller"},
  [252096]={"Soigne-gangrène mort-bois","Deadwood Fel-Tender"},
  [252116]={"Totémique mort-bois","Deadwood Totemic"},
  [252664]={"Chasse-tempêtes al'aketh","Al'Aketh Stormchaser"},
  [252665]={"Fantassin al'aketh","Al'Aketh Footsoldier"},
  [252802]={"Bandite affamée","Hungry Bandit"},
  [252820]={"Bandite de grand chemin","Bandit Highwayman"},
  [253282]={"Jeune criailleuse","Shriekling Fledgling"},
  [254588]={"Clampant chantevent","Windsong Crawler"},
  [254589]={"Vulgara l'Insatiable","Vulgara the Insatiable"},
  [255534]={"Bennic « Mauvais vent »","\"Badwind\" Bennic"},
  [256092]={"Criailleuse trombenoire","Shadowgale Shriekling"},
  [256966]={"Prêtre céleste Aanders","Skypriest Aanders"},
  [256996]={"Guerrier al'aketh","Al'Aketh Warrior"},
  [257521]={"Apprentie de l'Ordre suprême","High Order Apprentice"},
  [259394]={"Claquerostre le Rapide","Snapbeak the Quick"},
  [259874]={"Gardien mort-bois","Deadwood Warden"},
  [260148]={"Réanimateur du Fléau","Scourge Reanimator"},
  [260422]={"Acolyte des cendres","Ashen Acolyte"},
  [260440]={"Brashann Mornesombre","Brashann Grimdark"},
  [260443]={"Dazka Noirsommeil","Dazka Shadowsleep"},
  [260444]={"Tyaeha Noirserment","Tyaeha Darkoath"},
  [260803]={"Araignée des hautes-terres","Highland Spider"},
  [260818]={"Frezzlie Popsiffle","Frezzlie Popwhiz"},
  [261914]={"Chouette d'Hyjal corrompue","Tainted Hyjal Owl"},
  [264570]={"Adepte noirépine","Blackthorne Adept"},
  [267308]={"Dévoreuse tranchecrin","Razormane Flesheater"},
  [267314]={"Berserker tranchecrin","Razormane Berserker"},
  [268530]={"Matriarche griffesang","Bloodtalon Matriarch"},
  [268624]={"Pillard tranchecrin","Razormane Raider"},
  [271712]={"Cours-les-nuages","Cloudrunner"},
  [276020]={"Fendécorche","Riptear"},
  [280422]={"Champion noiregueule","Blackmaw Champion"},
  [280425]={"Berserker noiregueule","Blackmaw Berserker"},
  [280426]={"Tueur legashi","Legashi Slayer"},
 }
 local replaced={}
 for id,pair in pairs(english) do
  local row=self.bundled and self.bundled[id]
  if row and row[1]==pair[1] then
   row[1]=pair[2]
   replaced[id]=pair[1]
  end
 end
 self.oldCommunityLabel=replaced
 local names=self.foreverItemNames
 if type(names)=="table" then
  for id,title in pairs(items) do if names[id] then names[id]=title end end
 end
 local affected={}
 for from,to in pairs(aliases) do
  local row=self.nodes[from]
  local d=self.nodes[to]
  if row and self.foreverNodes[from] and (not d or (d[1]==row[1] and d[3]==row[3])) then
   if not d then self.nodes[to]={row[1],row[2],row[3],{}} end
   self.nodes[from]=nil
   merge(self.foreverNodes,from,to,"maps")
   affected[to]=true
  end
 end
 for to in pairs(affected) do
  local map=self.nodes[to][4]
  for zone,points in pairs(self.foreverNodes[to]) do map[zone]=overlay(points,map[zone] or {}) end
 end
 for id,name in pairs(self.fieldIndex.objects) do
  local label=aliases[name]
  if label and affected[label] then self.fieldIndex.objects[id]=label end
 end
 saved(self)
 self.ApplyResourceNames=nil
end
end
end


local L = ns.L

local KIND_LABEL = { herb = L["Herbs"], ore = L["Ore"], chest = L["Treasure chests"] }
local KIND_SKILL = { herb = L["Herbalism"], ore = L["Mining"] }
local KIND_ICON = {
	herb = "Interface\\Icons\\INV_Misc_Flower_02",
	ore = "Interface\\Icons\\INV_Ore_Copper_01",
	chest = "Interface\\Icons\\INV_Box_01",
}
ns.NODE_KIND_LABEL = KIND_LABEL

function ns:NodeData(name)
	if not self:EnsureData() or not self.nodes then return nil end
	return self.nodes[name]
end

-- node types sorted: herbs, then ore, then chests; each by required skill
function ns:NodeTypes(kind)
	if not self:EnsureData() or not self.nodes then return {} end
	local order = { herb = 1, ore = 2, chest = 3 }
	local out = {}
	for name, d in pairs(self.nodes) do
		if not kind or d[1] == kind then out[#out + 1] = name end
	end
	table.sort(out, function(a, b)
		local da, db = self.nodes[a], self.nodes[b]
		if da[1] ~= db[1] then return order[da[1]] < order[db[1]] end
		if da[2] ~= db[2] then return da[2] < db[2] end
		return a < b
	end)
	return out
end

function ns:NodeIcon(name)
	local d = self.nodes and self.nodes[name]
	if not d then return KIND_ICON.herb end
	if d[3] and d[3] > 0 and self.ItemIcon then
		local icon = self.ItemIcon(d[3])
		if icon and icon ~= "Interface\\Icons\\INV_Misc_QuestionMark" then return icon end
	end
	return KIND_ICON[d[1]] or KIND_ICON.herb
end

function ns:NodeSkillText(name)
	local d = self.nodes and self.nodes[name]
	if not d then return "" end
	if d[1] == "chest" then return L["Treasure chest (may need a key or lockpicking)"] end
	return KIND_SKILL[d[1]] .. " " .. d[2]
end

-- In-memory invalidation for the visible gathering browser only.
function ns:GatherChanged()
 self.gatherRevision=(self.gatherRevision or 0)+1
end
local cache,slots,cursor = {},{},0
local grids = {}
-- spots you (or other Spotter players) gathered where the database has none: [name][mapID] = { {x,y,n,t,mine,others} }
local function recorded(name, mapID)
	local s = ns.db and ns.db.nodeSpots and ns.db.nodeSpots[name]
	return s and s[mapID]
end
-- { {x=,y=}, ... } on one map (0..1): the database's spots, then recorded ones (rec = true)
function ns:NodePoints(name, mapID)
	local d = self:NodeData(name)
	local rec = recorded(name, mapID)
	if not d or (not d[4][mapID] and not rec) then return {} end
	local key = name .. "@" .. mapID
	local list = cache[key] and cache[key].list
	if not list then
		list = {}
		local flat = d[4][mapID] or {}
		for i = 1, #flat - 1, 2 do list[#list + 1] = { x = flat[i] / 100, y = flat[i + 1] / 100, node = name } end
		for _, p in ipairs(rec or {}) do list[#list + 1] = { x = p.x, y = p.y, node = name, rec = p } end
		cursor=cursor%256+1
  local evicted=slots[cursor]
  if evicted and cache[evicted.key]==evicted then cache[evicted.key]=nil end
  local entry={key=key,list=list}
  slots[cursor],cache[key]=entry,entry
	end
	return list
end

-- the database spot of a node type a point belongs to (within yards), or nil
function ns:KnownNodeNear(name, mapID, x, y, yards)
	local d = self:NodeData(name)
	if not d or not d[4][mapID] then return nil end
	local w, h = self.MapYards(mapID)
	w, h = w or 1000, h or 667
	local flat, best, bestD = d[4][mapID], nil, nil
	for i = 1, #flat - 1, 2 do
		local qx, qy = flat[i] / 100, flat[i + 1] / 100
		local dx, dy = (qx - x) * w, (qy - y) * h
		local dd = dx * dx + dy * dy
		if dd <= yards * yards and (not bestD or dd < bestD) then best, bestD = { x = qx, y = qy }, dd end
	end
	return best
end

-- keep a node spot the database doesn't have (merged with one within 25 yards). opts: { others = true }
-- returns the spot and whether it's new
local NODE_MERGE = 25
local MAX_NODE_SPOTS = 4000
function ns:AddNodeSpot(name, mapID, x, y, opts)
	opts = opts or {}
	if not (self.nodes and self.nodes[name]) or not ns.IsSpotMap(mapID) then return nil end
	if type(x) ~= "number" or type(y) ~= "number" or x <= 0 or y <= 0 or x >= 1 or y >= 1 then return nil end
	if self:KnownNodeNear(name, mapID, x, y, NODE_MERGE) then return nil end
	self.db.nodeSpots = self.db.nodeSpots or {}
	local byMap = self.db.nodeSpots[name] or {}
	self.db.nodeSpots[name] = byMap
	local list = byMap[mapID] or {}
	byMap[mapID] = list
	local w, h = self.MapYards(mapID)
	w, h = w or 1000, h or 667
	for _, p in ipairs(list) do
		local dx, dy = (p.x - x) * w, (p.y - y) * h
		if dx * dx + dy * dy <= NODE_MERGE * NODE_MERGE then
			if not opts.others then p.n = (p.n or 1) + 1; p.mine = true end
			if opts.others then p.others = true end
			p.t = time()
			self:GatherChanged()
			return p, false
		end
	end
	self.db.nodeSpotCount = (self.db.nodeSpotCount or 0) + 1
	if self.db.nodeSpotCount > MAX_NODE_SPOTS then return nil end
	local p = { x = x, y = y, n = opts.others and 0 or 1, t = time(), mine = (not opts.others) or nil, others = opts.others or nil }
	list[#list + 1] = p
	cache[name .. "@" .. mapID] = nil
	grids[mapID] = nil
	self:GatherChanged()
	if self.MarkMapDirty then self:MarkMapDirty() end
	if self.MarkMinimapDirty then self:MarkMinimapDirty() end
	return p, true
end

-- you gathered at a database spot: remember it (once a day), so the spot counts as confirmed on WoW: Forever
-- returns the key the first time today (worth telling the network)
function ns:ConfirmNodeSpot(name, mapID, q)
	self.db.nodeConfirm = self.db.nodeConfirm or {}
	local key = name .. "|" .. mapID .. "|" .. math.floor(q.x * 1000 + 0.5) .. "|" .. math.floor(q.y * 1000 + 0.5)
	local e, now = self.db.nodeConfirm[key], time()
	if e and now - (e.t or 0) < 86400 then return nil end
	if e then e.n, e.t = (e.n or 1) + 1, now else self.db.nodeConfirm[key] = { t = now, n = 1 } end
	return key
end

-- the node type a looted item comes from (Peacebloom from Peacebloom, Copper Ore from a Copper Vein)
local byItem
function ns.NodeForItem(itemID, kind)
	if not ns.nodes then return nil end
	if not byItem then
		byItem = {}
		for name, d in pairs(ns.nodes) do
			if d[1] ~= "chest" and d[3] and d[3] > 0 then
				-- several veins can give the same ore: the one needing the least skill wins (it's the common one);
				-- a node with no known skill (one only the community pack lists) never beats a known one
				local cur = byItem[d[3]]
				local rank=d[2]>0 and d[2] or math.huge
				local prev=cur and ns.nodes[cur][2] or 0
				if prev==0 then prev=math.huge end
				if not cur or rank<prev or (rank==prev and name<cur) then byItem[d[3]]=name end
			end
		end
	end
	local name = byItem[itemID]
	if name and (not kind or ns.nodes[name][1] == kind) then return name end
	return nil
end

-- every node spot on a map in 100-yard cells, so "what's near me" doesn't scan the whole zone
local CELL = 100
function ns:NodesNear(mapID, px, py, radius,buffer)
 local out=buffer or {}
 if buffer then wipe(out) end
	local w, h = self.MapYards(mapID)
	if not w or not self.nodes then return out end
	local g = grids[mapID]
	if not g then
		g = {}
		for name, d in pairs(self.nodes) do
			if d[4][mapID] or recorded(name, mapID) then
				for _, p in ipairs(self:NodePoints(name, mapID)) do
					local key = math.floor(p.x * w / CELL) * 4096 + math.floor(p.y * h / CELL)
					local cell = g[key]
					if not cell then cell = {}; g[key] = cell end
					cell[#cell + 1] = p
				end
			end
		end
		grids={[mapID]=g}
	end
	local cx0, cx1 = math.floor((px * w - radius) / CELL), math.floor((px * w + radius) / CELL)
	local cy0, cy1 = math.floor((py * h - radius) / CELL), math.floor((py * h + radius) / CELL)
	for cx = cx0, cx1 do
		for cy = cy0, cy1 do
			local cell = g[cx * 4096 + cy]
			if cell then for _, p in ipairs(cell) do out[#out + 1] = p end end
		end
	end
	return out
end

function ns:NodeMaps(name)
	local d = self:NodeData(name)
	return d and d[4] or {}
end

function ns:NodeCount(name, mapID)
	local d = self:NodeData(name)
	if not d then return 0 end
	if mapID then return d[4][mapID] and math.floor(#d[4][mapID] / 2) or 0 end
	local n = 0
	for _, flat in pairs(d[4]) do n = n + #flat / 2 end
	return math.floor(n)
end

function ns:NodeShown(name) return self.db.settings.nodes[name] and true or false end

function ns:SetNodeShown(name, on)
	self:GatherChanged()
	self.db.settings.nodes[name] = on and true or nil
	self:Notify()
end

-- kind: "herb", "ore", "chest", or "none"
function ns:ShowNodeKind(kind)
	self:GatherChanged()
	if kind == "none" then
		wipe(self.db.settings.nodes)
	else
		for _, name in ipairs(self:NodeTypes(kind)) do self.db.settings.nodes[name] = true end
	end
	self:Notify()
end

function ns:AnyNodesShown() return next(self.db.settings.nodes) ~= nil end

-- nearest node of a type to the player (on the current map)
function ns:NearestNode(name)
	local mapID, px, py = self.PlayerMapPos()
	if not mapID then return nil end
	local w, h = self.MapYards(mapID)
	w, h = w or 1, h or 1
	local best, bestD
	for _, p in ipairs(self:NodePoints(name, mapID)) do
		local d = ((p.x - px) * w) ^ 2 + ((p.y - py) * h) ^ 2
		if not bestD or d < bestD then best, bestD = p, d end
	end
	if best then return mapID, best.x, best.y, math.sqrt(bestD) end
end

---------------------------------------------------------------------------
-- Picked nodes: a herb, vein or chest you just gathered disappears from your maps until it's
-- likely back, and farming routes skip it
---------------------------------------------------------------------------
local PICK_YARDS = 30            -- you stand this close to a node to gather it
local PICK_BACK = 15 * 60        -- herbs and veins take about this long to come back, until learned
local LEARN_MIN, LEARN_MAX = 5 * 60, 45 * 60   -- learned times are kept within these
local REMEMBER = 2 * 3600        -- a spot's last pick is remembered this long, to time the next one
local SAMPLES = 20

-- how long a node type takes to come back: learned from the shortest gaps between picks of the
-- same spot (yours and other Spotter players'), else 15 minutes
function ns:NodeRespawnEvidence(name)
	local list = self.db.nodeRespawn[name]
	if not list or #list < 3 then
		-- what other Spotter players learned (the middle of their times), then the community data, then 15 minutes
		local net = self.db.net and self.db.net.nodeRespawn and self.db.net.nodeRespawn[name]
		if type(net)=="table" then
			local vals = {}
			for _, v in pairs(net) do
				if type(v)=="table" and type(v[1])=="number" and v[1]>0 and v[1]<math.huge then vals[#vals+1]=v[1] end
			end
			if #vals > 0 then
				table.sort(vals)
				return math.max(LEARN_MIN, math.min(LEARN_MAX, vals[math.floor((#vals + 1) / 2)])), true, "Peer median", #vals
			end
		end
		local c = self.communityNodeRespawn and self.communityNodeRespawn[name]
		if c then return math.max(LEARN_MIN, math.min(LEARN_MAX, c)), true, "Community" end
		return PICK_BACK, false, "Default"
	end
	local s = {}
	for i, v in ipairs(list) do s[i] = v end
	table.sort(s)
	local v = s[math.max(1, math.floor(#s * 0.25 + 0.5))]
	return math.max(LEARN_MIN, math.min(LEARN_MAX, v)), true, "Pick intervals", #s
end

function ns:NodeRespawn(name)
 local seconds,learned=self:NodeRespawnEvidence(name)
 return seconds,learned
end

local function learn(name, key)
	local db = ns.db
	local last = db.pickedLast[key]
	local now = time()
	if type(last)=="number" and now - last >= 3 * 60 and now - last <= REMEMBER then
		local list = db.nodeRespawn[name] or {}
		db.nodeRespawn[name] = list
		list[#list + 1] = now - last
		while #list > SAMPLES do table.remove(list, 1) end
	end
	db.pickedLast[key] = now
end

-- gathering casts: spell -> kind (other ranks and Forever's own spells match by name)
local CAST_KIND = {
	[2366] = "herb", [2368] = "herb", [3570] = "herb", [11993] = "herb", [1235236] = "herb",
	[2575] = "ore", [2576] = "ore", [3564] = "ore", [10248] = "ore", [1235230] = "ore",
	[8613] = "skin", [8617] = "skin", [8618] = "skin", [10768] = "skin",
}
local castNames
function ns.GatherCastKind(spellID)
	local k = CAST_KIND[spellID]
	if k then return k end
	if not (C_Spell and C_Spell.GetSpellName) then return nil end
	if not castNames then
		castNames = {}
		for id, kind in pairs(CAST_KIND) do
			local ok, n = pcall(C_Spell.GetSpellName, id)
			if ok and type(n) == "string" and n ~= "" then castNames[n] = kind end
		end
	end
	local ok, n = pcall(C_Spell.GetSpellName, spellID)
	return ok and n and castNames[n] or nil
end

local function pickKey(name, mapID, x, y)
	return name .. "|" .. mapID .. "|" .. math.floor(x * 10000 + 0.5) .. ":" .. math.floor(y * 10000 + 0.5)
end

function ns:GatherPickedAt(name, mapID, x, y)
 local t=self.db.picked[pickKey(name,mapID,x,y)]
 if type(t)=="number" and t>=0 and t<=time() then return t end
end

function ns:IsPicked(name, mapID, x, y)
	if not next(self.db.picked) then return false end
 local t=self:GatherPickedAt(name,mapID,x,y)
	return t and time() - t < (self:NodeRespawn(name)) or false
end

-- mark one node spot picked (yours, or one another Spotter player gathered)
function ns:PickSpot(name, mapID, p, fromOthers)
	local key = pickKey(name, mapID, p.x, p.y)
	learn(name, key) -- anyone's pick shows the node was back: the gap between two picks of a spot is a respawn time
	self.db.picked[key] = time()
	self:GatherChanged()
	if self.MarkMapDirty then self:MarkMapDirty() end
	if self.MarkMinimapDirty then self:MarkMinimapDirty() end
	local back = self:NodeRespawn(name)
	ns.After(back + 1, function()
		if ns.MarkMapDirty then ns:MarkMapDirty() end
		if ns.MarkMinimapDirty then ns:MarkMinimapDirty() end
	end)
end

-- the node of this name nearest a point on a map, within yards
function ns:NodeNear(name, mapID, x, y, yards)
	if not (self.nodes and self.nodes[name]) then return nil end
	local w, h = self.MapYards(mapID)
	w, h = w or 1000, h or 667
	local best, bestD
	for _, p in ipairs(self:NodePoints(name, mapID)) do
		local dx, dy = (p.x - x) * w, (p.y - y) * h
		local d = dx * dx + dy * dy
		if d <= yards * yards and (not bestD or d < bestD) then best, bestD = p, d end
	end
	return best
end

-- is any node of this route stop picked? (stops stand for nodes within 25 yards)
function ns:StopPicked(names, mapID, stop)
	local w, h = self.MapYards(mapID)
	w, h = w or 1000, h or 667
	if type(names) == "string" then names = { names } end
	local any = false
	for _, name in ipairs(names) do
		for _, p in ipairs(self:NodePoints(name, mapID)) do
			local dx, dy = (p.x - stop.x) * w, (p.y - stop.y) * h
			if dx * dx + dy * dy <= 30 * 30 then
				any = true
				if not self:IsPicked(name, mapID, p.x, p.y) then return false end
			end
		end
	end
	return any
end

-- the node of this kind you're standing at: hide it for a while
function ns:MarkPicked(kind)
	local mapID, px, py = self.PlayerMapPos()
	if not mapID or not self:EnsureData() then return nil end
	local w, h = self.MapYards(mapID)
	w, h = w or 1000, h or 667
	local best, bestD
	for _, name in ipairs(self:NodeTypes(kind)) do
		for _, p in ipairs(self:NodePoints(name, mapID)) do
			local dx, dy = (p.x - px) * w, (p.y - py) * h
			local d = dx * dx + dy * dy
			if d <= PICK_YARDS * PICK_YARDS and (not bestD or d < bestD) then best, bestD = p, d end
		end
	end
	if not best then
		-- nothing known here: the loot will tell which node it was, and it becomes a new spot
		self.pendingNode = { kind = kind, mapID = mapID, x = px, y = py, t = GetTime() }
		return nil
	end
	self.pendingNode = nil
	self:PickSpot(best.node, mapID, best)
	if self.Network and self.Network.SharePick then self.Network.SharePick(best.node, mapID, best.x, best.y) end
	if best.rec then
		-- one of the recorded spots: another pick of it (five of yours keep it in the community data)
		self:AddNodeSpot(best.node, mapID, best.x, best.y)
	elseif kind ~= "chest" then
		local key = self:ConfirmNodeSpot(best.node, mapID, best)
		if key and self.Network and self.Network.ShareNodeConfirm then self.Network.ShareNodeConfirm(best.node, mapID, best.x, best.y) end
	end
	return best.node, best
end

-- the loot of a herb or vein nothing was known for: which node it was, kept as a new spot
function ns:NewNodeFromLoot()
	local pend = self.pendingNode
	self.pendingNode = nil
	if not pend or GetTime() - pend.t > 8 or not (GetNumLootItems and GetLootSlotLink) then return nil end
	local guid = GetLootSourceInfo and ns.clean(GetLootSourceInfo(1))
	if type(guid) == "string" and not guid:match("^GameObject") then return nil end
	for slot = 1, GetNumLootItems() do
		local link = GetLootSlotLink(slot)
		local itemID = link and tonumber(link:match("item:(%d+)"))
		local name = itemID and ns.NodeForItem(itemID, pend.kind)
  local index=self.fieldIndex
  local object=type(guid)=="string" and tonumber(guid:match("^GameObject%-%d+%-%d+%-%d+%-%d+%-(%d+)%-%x+$") or "")
  local exact=object and index and index.objects and index.objects[object]
  local d=exact and self.nodes and self.nodes[exact]
  if d and d[1]==pend.kind and d[3]==itemID then name=exact end
		if name then
			local p, new = self:AddNodeSpot(name, pend.mapID, pend.x, pend.y)
			if p then
				self:PickSpot(name, pend.mapID, p)
				if new and self.Network and self.Network.ShareNodeSpot then self.Network.ShareNodeSpot(name, pend.mapID, pend.x, pend.y) end
			end
			return name
		end
	end
	return nil
end

-- forget picks once their nodes are back
function ns:PrunePicked()
	local now = time()
	for k, t in pairs(self.db.picked) do
		if type(t)~="number" or not (t<=now and now-t<LEARN_MAX) then self.db.picked[k]=nil end
	end
	for k, t in pairs(self.db.pickedLast) do
		if type(t)~="number" or not (t<=now and now-t<REMEMBER) then self.db.pickedLast[k]=nil end
	end
end

---------------------------------------------------------------------------
-- Your gathering skill: herbs and ore above it can be left off the maps
---------------------------------------------------------------------------
local SKILL_LINE = { herb = 182, ore = 186, skin = 393 }
local function professionRank(i,line)
 if not ns.clean(i) then return end
 local valid, _, _, level, _, _, _, id = pcall(GetProfessionInfo, i)
 level = ns.clean(level)
 if valid and ns.clean(id)==line and type(level)=="number" and level>=0 and level<1e6 then return level end
end
-- Gathering rank, or nil if the character lacks it or the client cannot report it.
function ns:GatherSkill(kind)
	local line = SKILL_LINE[kind]
	if not line or not (GetProfessions and GetProfessionInfo) then return nil end
	local ok, a, b = pcall(GetProfessions)
	if not ok then return nil end
	-- A character can have an empty first slot. Do not stop there.
	return professionRank(a,line) or professionRank(b,line) or nil
end

-- can you gather this node type? (true when the game doesn't say)
function ns:CanGather(name)
	local d = self.nodes and self.nodes[name]
	if not d then return false end
	local skill = self:GatherSkill(d[1])
	return not skill or (d[2] or 0) <= skill
end

-- the node types to draw right now
function ns:NodesShownNow()
	local out = {}
	for name in pairs(self.db.settings.nodes) do
		if self:NodeShownNow(name) then out[#out + 1] = name end
	end
	return out
end

-- is this node type shown on the maps right now? (picked by you, and within your skill)
function ns:NodeShownNow(name)
	if not self.db.settings.nodes[name] then return false end
	if self.db.settings.nodesMySkill and not self:CanGather(name) then return false end
	return true
end

local pickEv = CreateFrame("Frame")
ns.OptionalEvent(pickEv,"UNIT_SPELLCAST_SUCCEEDED")
ns.OptionalEvent(pickEv,"LOOT_READY")
local lastGatherCast = 0
pickEv:SetScript("OnEvent", function(_, event, unit, _, spellID)
	if not ns.db then return end
	local ok, err = pcall(function()
		if event == "UNIT_SPELLCAST_SUCCEEDED" then
			if unit ~= "player" then return end
			local kind = ns.GatherCastKind(spellID)
			if kind == "herb" or kind == "ore" then
				lastGatherCast = GetTime()
				ns:MarkPicked(kind)
			end
		elseif event == "LOOT_READY" and ns.pendingNode then
			ns:NewNodeFromLoot()
		elseif event == "LOOT_READY" and GetTime() - lastGatherCast > 5 then
			-- opening a chest: loot from an object with no gathering cast before it
			local guid = GetLootSourceInfo and GetNumLootItems and GetNumLootItems() > 0 and GetLootSourceInfo(1)
			if type(guid) == "string" and guid:match("^GameObject") then ns:MarkPicked("chest") end
		end
	end)
	if not ok then ns:LogError("picked " .. event, err) end
end)
