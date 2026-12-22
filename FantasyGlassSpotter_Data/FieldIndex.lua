-- Forever community observations, CC BY 4.0. See DEV44-46.txt.
local ns=FantasyGlassSpotter
if not ns then return end
ns.fieldIndex={version="33",digest="68a7ce0b0e87f2d8d423d56847f635d1b77894d160d608e6c9a9a2aa36936e9d",
rare={[1425]=true,[1531]=true,[3270]=true,[3295]=true,[3398]=true,[5346]=true,[5350]=true,[5798]=true,[5835]=true,[5836]=true,[8208]=true,[10356]=true,[10358]=true,[10559]=true,[10639]=true,[10826]=true,[14229]=true,[14275]=true,[14276]=true,[14278]=true,[14427]=true,[14445]=true,[249238]=true,[259394]=true},objects={
[324]="Petit filon de thorium",
[1617]="Silverleaf",
[1618]="Peacebloom",
[1619]="Terrestrine",
[1620]="Mageroyal",
[1621]="Eglantine",
[1622]="Doulourante",
[1623]="Wild Steelbloom",
[1624]="Kingsblood",
[1628]="Grave Moss",
[1731]="Copper Vein",
[1732]="Filon d'étain",
[1733]="Filon d'argent",
[1734]="Filon d'or",
[1735]="Iron Deposit",
[2040]="Mithril Deposit",
[2041]="Liferoot",
[2042]="Fadeleaf",
[2043]="Moustache de Khadgar",
[2045]="Stranglekelp",
[2046]="Goldthorn",
[2047]="Object #2047",
[2849]="Battered Chest",
[2855]="Solid Chest",
[2857]="Solid Chest",
[2866]="Firebloom",
[3724]="Peacebloom",
[3725]="Silverleaf",
[3726]="Terrestrine",
[3727]="Mageroyal",
[3729]="Eglantine",
[3730]="Doulourante",
[3763]="Copper Vein",
[3764]="Filon d'étain",
[4149]="Solid Chest",
[106318]="Battered Chest",
[106319]="Battered Chest",
[123848]="Object #123848",
[142140]="Purple Lotus",
[153451]="Solid Chest",
[153453]="Solid Chest",
[165658]="Object #165658",
[175404]="Object #175404",
[176643]="Petit filon de thorium",
[176645]="Object #176645",
[181108]="Object #181108",
[562111]="Filon de cuivre appauvri",
[656160]="Object #656160",
[656161]="Feuillargent rabougri",
}}
local maps={[1411]={43.04,39.4,49.14,48.37,51.43,23.65,52.13,10.47,54.04,22.43,59.25,58.05},[1413]={53.9,43.0,55.95,27.0,59.96,3.94,63.89,49.19,64.27,47.26},[1420]={34.6,41.0},[1421]={56.08,27.51,78.3,30.7},[1426]={26.79,36.24,42.8,47.03},[1429]={38.36,81.98,40.29,77.53,56.66,66.83,62.25,48.11,65.1,56.17,79.68,54.97},[1432]={35.52,24.81,35.71,16.37},[1436]={42.69,12.36},[1440]={22.44,36.24}}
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
