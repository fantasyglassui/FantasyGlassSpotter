-- Forever community observations, CC BY 4.0. See ForeverCommunityNotice.txt.
local ns=FantasyGlassSpotter
if not ns then return end
ns.fieldIndex={version="44",digest="89c53a863fd11e65077e584cdfc96ce329d957fa38be2e1554c33ac4c8fd7d2d",
rare={[596]=true,[1425]=true,[1531]=true,[3270]=true,[3295]=true,[3398]=true,[5346]=true,[5350]=true,[5798]=true,[5835]=true,[5836]=true,[8201]=true,[8202]=true,[8208]=true,[8278]=true,[10356]=true,[10358]=true,[10559]=true,[10639]=true,[10826]=true,[14229]=true,[14275]=true,[14276]=true,[14278]=true,[14427]=true,[14445]=true,[249238]=true,[259394]=true,[276189]=true},objects={
[324]="Small Thorium Vein",
[1617]="Silverleaf",
[1618]="Peacebloom",
[1619]="Earthroot",
[1620]="Mageroyal",
[1621]="Briarthorn",
[1622]="Bruiseweed",
[1623]="Wild Steelbloom",
[1624]="Kingsblood",
[1628]="Grave Moss",
[1731]="Copper Vein",
[1732]="Tin Vein",
[1733]="Silver Vein",
[1734]="Gold Vein",
[1735]="Iron Deposit",
[2040]="Mithril Deposit",
[2041]="Liferoot",
[2042]="Fadeleaf",
[2043]="Khadgar's Whisker",
[2045]="Stranglekelp",
[2046]="Goldthorn",
[2047]="Truesilver Deposit",
[2849]="Battered Chest",
[2855]="Solid Chest",
[2857]="Solid Chest",
[2866]="Firebloom",
[3724]="Peacebloom",
[3725]="Silverleaf",
[3726]="Earthroot",
[3727]="Mageroyal",
[3729]="Briarthorn",
[3730]="Bruiseweed",
[3763]="Copper Vein",
[3764]="Tin Vein",
[4149]="Solid Chest",
[106318]="Battered Chest",
[106319]="Battered Chest",
[123848]="Ooze Covered Thorium Vein",
[142140]="Purple Lotus",
[142141]="Arthas' Tears",
[142142]="Sungrass",
[142143]="Blindweed",
[142145]="Gromsblood",
[153451]="Solid Chest",
[153453]="Solid Chest",
[165658]="Dark Iron Deposit",
[175404]="Rich Thorium Vein",
[176583]="Golden Sansam",
[176584]="Dreamfoil",
[176643]="Small Thorium Vein",
[176645]="Mithril Deposit",
[181108]="Truesilver Deposit",
[562111]="Filon de cuivre appauvri",
[656160]="Object #656160",
[656161]="Feuillargent rabougri",
},materials={[324]=10620,[1617]=765,[1618]=2447,[1619]=2449,[1620]=785,[1621]=2450,[1622]=2453,[1623]=3355,[1624]=3356,[1628]=3369,[1731]=2770,[1732]=2771,[1733]=2775,[1734]=2776,[1735]=2772,[2040]=3858,[2041]=3357,[2042]=3818,[2043]=3358,[2045]=3820,[2046]=3821,[2047]=7911,[2866]=4625,[3724]=2447,[3725]=765,[3726]=2449,[3727]=785,[3729]=2450,[3730]=2453,[3763]=2770,[3764]=2771,[123848]=10620,[142140]=8831,[142141]=8836,[142142]=8838,[142143]=8839,[142145]=8846,[165658]=11370,[175404]=10620,[176583]=13464,[176584]=13463,[176643]=10620,[176645]=3858,[181108]=7911,[562111]=2770,[656160]=2447,[656161]=765}}
for id,item in pairs(ns.fieldIndex.materials) do
 local node=ns.nodes[ns.fieldIndex.objects[id]]
 if node and node[3]==0 then node[3]=item end
end
local maps={[1411]={43.04,39.4,49.14,48.37,51.43,23.65,52.13,10.47,54.04,22.43,59.25,58.05},[1412]={36.52,64.96},[1413]={53.9,43.0,55.95,27.0,59.96,3.94,63.89,49.19,64.27,47.26},[1420]={34.6,41.0},[1421]={56.08,27.51,78.3,30.7},[1426]={26.79,36.24,42.8,47.03},[1429]={38.36,81.98,40.29,77.53,56.66,66.83,61.05,49.18,62.25,48.11,65.1,56.17,73.96,50.28,77.3,85.2,79.4,57.25,79.68,54.97},[1432]={24.86,30.71,35.52,24.81,35.71,16.37,73.38,64.37,76.96,14.53,77.65,18.36},[1433]={11.71,63.32},[1436]={38.76,69.82,42.69,12.36,48.58,60.85},[1440]={22.44,36.24}}
ns.foreverNodes["Battered Chest"]=maps
local entry=ns.nodes["Battered Chest"] or {"chest",0,0,{}}
ns.nodes["Battered Chest"]=entry
for z,flat in pairs(maps) do
 local out={}; for i,v in ipairs(flat) do out[i]=v end
 local old=entry[4][z] or {}
 for j=1,#old-1,2 do
  local near=false
  for k=1,#flat-1,2 do if (flat[k]-old[j])^2+(flat[k+1]-old[j+1])^2<=.04 then near=true; break end end
  if not near then out[#out+1]=old[j]; out[#out+1]=old[j+1] end
 end
 entry[4][z]=out
end
