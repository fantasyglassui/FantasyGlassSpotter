-- WoW Forever community observations, CC BY 4.0. See ForeverCommunityNotice.txt.
local ns=FantasyGlassSpotter
if not ns then return end
ns.ForeverCommunityDigest="89c53a863fd11e65077e584cdfc96ce329d957fa38be2e1554c33ac4c8fd7d2d"
local function addPoints(native,bundled,maps,radius2)
 for zone,flat in pairs(maps) do
  local observed=native[zone] or {}
  native[zone]=observed
  for j=1,#flat,2 do
   local duplicate=false
   for k=1,#observed,2 do
    if observed[k]==flat[j] and observed[k+1]==flat[j+1] then duplicate=true; break end
   end
   if not duplicate then
    observed[#observed+1]=flat[j]; observed[#observed+1]=flat[j+1]
   end
  end
  local dst={}
  for j=1,#observed do dst[j]=observed[j] end
  local old=bundled[zone] or {}
  for j=1,#old,2 do
   local near=false
   for k=1,#observed,2 do
    if (old[j]-observed[k])^2+(old[j+1]-observed[k+1])^2<=radius2 then near=true; break end
   end
   if not near then dst[#dst+1]=old[j]; dst[#dst+1]=old[j+1] end
  end
  bundled[zone]=dst
 end
end
ns.foreverSpawns={}
ns.foreverLoot={}
ns.foreverSkinning={}
local function link(item,npc)
 local entry=ns.items[item] or {false,{}}
 ns.items[item]=entry
 for _,id in ipairs(entry[2]) do if id==npc then return end end
 entry[2][#entry[2]+1]=npc
end
local function add(i,name,lo,hi,rank,maps)
 local b=ns.bundled[i]
 if not b then
  b={name,lo,hi,rank,nil,nil,{}}; ns.bundled[i]=b
 else
  if lo>0 and (b[2]==0 or lo<b[2]) then b[2]=lo end
  if hi>b[3] then b[3]=hi end
  if rank>0 then b[4]=rank end
 end
 ns.foreverSpawns[i]={}
 addPoints(ns.foreverSpawns[i],b[7],maps,0.25)
end
add(3,"Flesh Eater",24,25,0,{[1431]={23.88,39.18,25.26,37.95}})
ns.foreverLoot[887]=ns.foreverLoot[887] or {}; ns.foreverLoot[887][3]={1,3,1}
link(887,3)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][3]={2,3,3}
link(2592,3)
add(6,"Kobold Vermin",1,2,0,{[1429]={47.31,35.96,47.46,37.13,48.87,34.91,49.07,36.42,49.15,37.63,49.77,35.21,51.02,35.64,51.29,36.76}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][6]={4,49,4}
link(159,6)
ns.foreverLoot[755]=ns.foreverLoot[755] or {}; ns.foreverLoot[755][6]={11,49,11}
link(755,6)
ns.foreverLoot[1366]=ns.foreverLoot[1366] or {}; ns.foreverLoot[1366][6]={2,49,2}
link(1366,6)
ns.foreverLoot[1369]=ns.foreverLoot[1369] or {}; ns.foreverLoot[1369][6]={1,49,1}
link(1369,6)
ns.foreverLoot[1376]=ns.foreverLoot[1376] or {}; ns.foreverLoot[1376][6]={1,49,1}
link(1376,6)
ns.foreverLoot[1377]=ns.foreverLoot[1377] or {}; ns.foreverLoot[1377][6]={1,49,1}
link(1377,6)
ns.foreverLoot[1378]=ns.foreverLoot[1378] or {}; ns.foreverLoot[1378][6]={2,49,2}
link(1378,6)
ns.foreverLoot[1380]=ns.foreverLoot[1380] or {}; ns.foreverLoot[1380][6]={2,49,2}
link(1380,6)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][6]={17,49,17}
link(2589,6)
ns.foreverLoot[2652]=ns.foreverLoot[2652] or {}; ns.foreverLoot[2652][6]={2,49,2}
link(2652,6)
ns.foreverLoot[2653]=ns.foreverLoot[2653] or {}; ns.foreverLoot[2653][6]={2,49,2}
link(2653,6)
ns.foreverLoot[2656]=ns.foreverLoot[2656] or {}; ns.foreverLoot[2656][6]={1,49,1}
link(2656,6)
ns.foreverLoot[3365]=ns.foreverLoot[3365] or {}; ns.foreverLoot[3365][6]={1,49,1}
link(3365,6)
ns.foreverLoot[4536]=ns.foreverLoot[4536] or {}; ns.foreverLoot[4536][6]={8,49,8}
link(4536,6)
add(30,"Forest Spider",4,6,0,{[1429]={28.12,66.24,35.86,55.21,38.37,73.96,43.54,60.79,44.08,72.13}})
ns.foreverLoot[1476]=ns.foreverLoot[1476] or {}; ns.foreverLoot[1476][30]={1,2,1}
link(1476,30)
ns.foreverLoot[2590]=ns.foreverLoot[2590] or {}; ns.foreverLoot[2590][30]={2,2,2}
link(2590,30)
ns.foreverLoot[5465]=ns.foreverLoot[5465] or {}; ns.foreverLoot[5465][30]={1,2,1}
link(5465,30)
add(38,"Defias Thug",3,4,0,{[1429]={51.08,49.46,51.33,50.85,52.28,47.15,52.32,49.41,52.33,51.61,52.36,48.17,53.18,45.54,53.35,48.16,53.57,49.75,54.0,46.88,54.18,47.85,54.64,42.01,54.75,46.03,54.77,44.66,54.95,47.13,54.98,48.9,55.14,43.02,55.54,48.18,57.27,48.21}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][38]={5,73,5}
link(159,38)
ns.foreverLoot[1367]=ns.foreverLoot[1367] or {}; ns.foreverLoot[1367][38]={2,73,2}
link(1367,38)
ns.foreverLoot[1368]=ns.foreverLoot[1368] or {}; ns.foreverLoot[1368][38]={1,73,1}
link(1368,38)
ns.foreverLoot[1369]=ns.foreverLoot[1369] or {}; ns.foreverLoot[1369][38]={1,73,1}
link(1369,38)
ns.foreverLoot[1374]=ns.foreverLoot[1374] or {}; ns.foreverLoot[1374][38]={2,73,2}
link(1374,38)
ns.foreverLoot[1376]=ns.foreverLoot[1376] or {}; ns.foreverLoot[1376][38]={2,73,2}
link(1376,38)
ns.foreverLoot[1378]=ns.foreverLoot[1378] or {}; ns.foreverLoot[1378][38]={2,73,2}
link(1378,38)
ns.foreverLoot[1380]=ns.foreverLoot[1380] or {}; ns.foreverLoot[1380][38]={1,73,1}
link(1380,38)
ns.foreverLoot[2057]=ns.foreverLoot[2057] or {}; ns.foreverLoot[2057][38]={1,73,1}
link(2057,38)
ns.foreverLoot[2070]=ns.foreverLoot[2070] or {}; ns.foreverLoot[2070][38]={16,73,16}
link(2070,38)
ns.foreverLoot[2211]=ns.foreverLoot[2211] or {}; ns.foreverLoot[2211][38]={1,73,1}
link(2211,38)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][38]={18,73,18}
link(2589,38)
ns.foreverLoot[2649]=ns.foreverLoot[2649] or {}; ns.foreverLoot[2649][38]={1,73,1}
link(2649,38)
ns.foreverLoot[2650]=ns.foreverLoot[2650] or {}; ns.foreverLoot[2650][38]={1,73,1}
link(2650,38)
ns.foreverLoot[2651]=ns.foreverLoot[2651] or {}; ns.foreverLoot[2651][38]={1,73,1}
link(2651,38)
ns.foreverLoot[2652]=ns.foreverLoot[2652] or {}; ns.foreverLoot[2652][38]={3,73,3}
link(2652,38)
ns.foreverLoot[2653]=ns.foreverLoot[2653] or {}; ns.foreverLoot[2653][38]={1,73,1}
link(2653,38)
ns.foreverLoot[2656]=ns.foreverLoot[2656] or {}; ns.foreverLoot[2656][38]={2,73,2}
link(2656,38)
ns.foreverLoot[3363]=ns.foreverLoot[3363] or {}; ns.foreverLoot[3363][38]={1,73,1}
link(3363,38)
ns.foreverLoot[3365]=ns.foreverLoot[3365] or {}; ns.foreverLoot[3365][38]={1,73,1}
link(3365,38)
add(40,"Kobold Miner",6,7,0,{[1429]={39.86,79.35,40.6,82.05,40.75,80.77,41.62,78.82,58.5,59.1,60.02,57.92,60.64,61.16,60.77,49.6,61.2,51.44,61.32,52.52,61.43,48.51,61.76,54.14,62.81,54.38}})
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][40]={1,46,1}
link(118,40)
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][40]={2,46,2}
link(159,40)
ns.foreverLoot[1389]=ns.foreverLoot[1389] or {}; ns.foreverLoot[1389][40]={3,46,3}
link(1389,40)
ns.foreverLoot[1412]=ns.foreverLoot[1412] or {}; ns.foreverLoot[1412][40]={1,46,1}
link(1412,40)
ns.foreverLoot[1413]=ns.foreverLoot[1413] or {}; ns.foreverLoot[1413][40]={3,46,3}
link(1413,40)
ns.foreverLoot[1416]=ns.foreverLoot[1416] or {}; ns.foreverLoot[1416][40]={2,46,2}
link(1416,40)
ns.foreverLoot[1417]=ns.foreverLoot[1417] or {}; ns.foreverLoot[1417][40]={1,46,1}
link(1417,40)
ns.foreverLoot[1418]=ns.foreverLoot[1418] or {}; ns.foreverLoot[1418][40]={1,46,1}
link(1418,40)
ns.foreverLoot[1422]=ns.foreverLoot[1422] or {}; ns.foreverLoot[1422][40]={1,46,1}
link(1422,40)
ns.foreverLoot[1430]=ns.foreverLoot[1430] or {}; ns.foreverLoot[1430][40]={2,46,2}
link(1430,40)
ns.foreverLoot[1433]=ns.foreverLoot[1433] or {}; ns.foreverLoot[1433][40]={1,46,1}
link(1433,40)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][40]={14,46,22}
link(2589,40)
ns.foreverLoot[2635]=ns.foreverLoot[2635] or {}; ns.foreverLoot[2635][40]={1,46,1}
link(2635,40)
ns.foreverLoot[2774]=ns.foreverLoot[2774] or {}; ns.foreverLoot[2774][40]={1,46,1}
link(2774,40)
ns.foreverLoot[2835]=ns.foreverLoot[2835] or {}; ns.foreverLoot[2835][40]={1,46,1}
link(2835,40)
ns.foreverLoot[4536]=ns.foreverLoot[4536] or {}; ns.foreverLoot[4536][40]={4,46,4}
link(4536,40)
add(43,"Mine Spider",7,7,1,{[1429]={60.03,48.9}})
ns.foreverLoot[1476]=ns.foreverLoot[1476] or {}; ns.foreverLoot[1476][43]={1,1,1}
link(1476,43)
add(46,"Murloc Forager",9,10,0,{[1429]={75.26,85.91,76.63,82.31,78.11,85.09,79.88,54.03}})
ns.foreverLoot[779]=ns.foreverLoot[779] or {}; ns.foreverLoot[779][46]={4,9,4}
link(779,46)
ns.foreverLoot[3373]=ns.foreverLoot[3373] or {}; ns.foreverLoot[3373][46]={1,9,1}
link(3373,46)
ns.foreverLoot[6303]=ns.foreverLoot[6303] or {}; ns.foreverLoot[6303][46]={2,9,5}
link(6303,46)
ns.foreverLoot[9753]=ns.foreverLoot[9753] or {}; ns.foreverLoot[9753][46]={1,9,1}
link(9753,46)
add(48,"Skeletal Warrior",21,22,0,{[1431]={76.97,72.16,77.82,73.55,77.84,71.38,78.21,67.0,78.64,69.68,78.95,71.76,80.01,71.07,80.31,73.03,80.59,66.72,81.14,68.58}})
ns.foreverLoot[789]=ns.foreverLoot[789] or {}; ns.foreverLoot[789][48]={1,22,1}
link(789,48)
ns.foreverLoot[1796]=ns.foreverLoot[1796] or {}; ns.foreverLoot[1796][48]={1,22,1}
link(1796,48)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][48]={1,22,1}
link(2589,48)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][48]={8,22,11}
link(2592,48)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][48]={3,22,3}
link(4306,48)
ns.foreverLoot[4606]=ns.foreverLoot[4606] or {}; ns.foreverLoot[4606][48]={1,22,1}
link(4606,48)
ns.foreverLoot[248687]=ns.foreverLoot[248687] or {}; ns.foreverLoot[248687][48]={1,22,1}
link(248687,48)
ns.foreverLoot[248689]=ns.foreverLoot[248689] or {}; ns.foreverLoot[248689][48]={1,22,1}
link(248689,48)
add(60,"Ruklar le trappeur",8,8,0,{[1429]={65.15,56.2}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][60]={1,2,1}
link(2589,60)
add(69,"Timber Wolf",2,2,0,{[1429]={46.09,37.35,46.42,40.63,46.79,35.78,47.26,34.64,47.46,39.95,48.22,37.44,48.39,35.22,49.02,38.31,50.58,35.42,50.67,44.26,51.24,40.73,51.37,45.52,52.17,38.98}})
ns.foreverLoot[1366]=ns.foreverLoot[1366] or {}; ns.foreverLoot[1366][69]={1,13,1}
link(1366,69)
ns.foreverLoot[1374]=ns.foreverLoot[1374] or {}; ns.foreverLoot[1374][69]={1,13,1}
link(1374,69)
ns.foreverLoot[2650]=ns.foreverLoot[2650] or {}; ns.foreverLoot[2650][69]={1,13,1}
link(2650,69)
ns.foreverLoot[2651]=ns.foreverLoot[2651] or {}; ns.foreverLoot[2651][69]={1,13,1}
link(2651,69)
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][69]={3,13,3}
link(2672,69)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][69]={8,8,8}
ns.foreverLoot[3365]=ns.foreverLoot[3365] or {}; ns.foreverLoot[3365][69]={1,13,1}
link(3365,69)
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][69]={7,13,7}
link(4865,69)
ns.foreverLoot[7073]=ns.foreverLoot[7073] or {}; ns.foreverLoot[7073][69]={4,13,4}
link(7073,69)
ns.foreverLoot[7074]=ns.foreverLoot[7074] or {}; ns.foreverLoot[7074][69]={6,13,6}
link(7074,69)
add(80,"Kobold Laborer",3,4,0,{[1429]={47.63,32.0,48.0,30.65,48.3,28.74,48.44,29.96,48.94,27.82,49.11,29.02,49.19,26.0,50.2,26.48}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][80]={3,39,3}
link(159,80)
ns.foreverLoot[755]=ns.foreverLoot[755] or {}; ns.foreverLoot[755][80]={9,39,9}
link(755,80)
ns.foreverLoot[1364]=ns.foreverLoot[1364] or {}; ns.foreverLoot[1364][80]={1,39,1}
link(1364,80)
ns.foreverLoot[1370]=ns.foreverLoot[1370] or {}; ns.foreverLoot[1370][80]={1,39,1}
link(1370,80)
ns.foreverLoot[1372]=ns.foreverLoot[1372] or {}; ns.foreverLoot[1372][80]={2,39,2}
link(1372,80)
ns.foreverLoot[2211]=ns.foreverLoot[2211] or {}; ns.foreverLoot[2211][80]={1,39,1}
link(2211,80)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][80]={11,39,11}
link(2589,80)
ns.foreverLoot[2650]=ns.foreverLoot[2650] or {}; ns.foreverLoot[2650][80]={1,39,1}
link(2650,80)
ns.foreverLoot[2651]=ns.foreverLoot[2651] or {}; ns.foreverLoot[2651][80]={1,39,1}
link(2651,80)
ns.foreverLoot[2652]=ns.foreverLoot[2652] or {}; ns.foreverLoot[2652][80]={1,39,1}
link(2652,80)
ns.foreverLoot[2653]=ns.foreverLoot[2653] or {}; ns.foreverLoot[2653][80]={1,39,1}
link(2653,80)
ns.foreverLoot[2654]=ns.foreverLoot[2654] or {}; ns.foreverLoot[2654][80]={1,39,1}
link(2654,80)
ns.foreverLoot[2656]=ns.foreverLoot[2656] or {}; ns.foreverLoot[2656][80]={1,39,1}
link(2656,80)
ns.foreverLoot[3363]=ns.foreverLoot[3363] or {}; ns.foreverLoot[3363][80]={2,39,2}
link(3363,80)
ns.foreverLoot[4536]=ns.foreverLoot[4536] or {}; ns.foreverLoot[4536][80]={3,39,3}
link(4536,80)
add(92,"Elémentaire de roche",39,40,0,{[1418]={15.0,33.8,15.2,35.4,15.8,32.6,36.07,73.42,36.93,74.66,37.9,76.42,39.53,77.86,40.81,77.32,41.01,80.66,41.03,78.46,42.0,79.0,42.05,82.88,44.08,84.17,44.48,82.05}})
ns.foreverLoot[4552]=ns.foreverLoot[4552] or {}; ns.foreverLoot[4552][92]={3,27,3}
link(4552,92)
ns.foreverLoot[4553]=ns.foreverLoot[4553] or {}; ns.foreverLoot[4553][92]={11,27,11}
link(4553,92)
ns.foreverLoot[4784]=ns.foreverLoot[4784] or {}; ns.foreverLoot[4784][92]={14,27,14}
link(4784,92)
ns.foreverLoot[7067]=ns.foreverLoot[7067] or {}; ns.foreverLoot[7067][92]={4,27,4}
link(7067,92)
ns.foreverLoot[7912]=ns.foreverLoot[7912] or {}; ns.foreverLoot[7912][92]={5,27,9}
link(7912,92)
ns.foreverLoot[8150]=ns.foreverLoot[8150] or {}; ns.foreverLoot[8150][92]={7,27,7}
link(8150,92)
ns.foreverLoot[213544]=ns.foreverLoot[213544] or {}; ns.foreverLoot[213544][92]={1,27,1}
link(213544,92)
ns.foreverLoot[248691]=ns.foreverLoot[248691] or {}; ns.foreverLoot[248691][92]={1,27,1}
link(248691,92)
ns.foreverLoot[248693]=ns.foreverLoot[248693] or {}; ns.foreverLoot[248693][92]={1,27,1}
link(248693,92)
add(95,"Defias Smuggler",11,12,0,{[1436]={45.31,39.67,46.44,46.79,46.66,53.9,46.87,26.3,47.49,45.9,47.77,47.42,48.31,50.45,48.54,45.59,48.88,41.41,50.27,47.69}})
ns.foreverLoot[414]=ns.foreverLoot[414] or {}; ns.foreverLoot[414][95]={2,22,2}
link(414,95)
ns.foreverLoot[818]=ns.foreverLoot[818] or {}; ns.foreverLoot[818][95]={1,22,1}
link(818,95)
ns.foreverLoot[1180]=ns.foreverLoot[1180] or {}; ns.foreverLoot[1180][95]={1,22,1}
link(1180,95)
ns.foreverLoot[2455]=ns.foreverLoot[2455] or {}; ns.foreverLoot[2455][95]={1,22,1}
link(2455,95)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][95]={4,22,11}
link(2589,95)
ns.foreverLoot[2763]=ns.foreverLoot[2763] or {}; ns.foreverLoot[2763][95]={1,22,1}
link(2763,95)
ns.foreverLoot[6507]=ns.foreverLoot[6507] or {}; ns.foreverLoot[6507][95]={1,22,1}
link(6507,95)
ns.foreverLoot[7997]=ns.foreverLoot[7997] or {}; ns.foreverLoot[7997][95]={2,22,2}
link(7997,95)
ns.foreverLoot[9746]=ns.foreverLoot[9746] or {}; ns.foreverLoot[9746][95]={1,22,1}
link(9746,95)
add(97,"Riverpaw Runt",8,9,0,{[1429]={25.25,88.95,27.5,88.01,27.78,86.49,30.24,82.99,66.91,45.92}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][97]={2,9,2}
link(117,97)
ns.foreverLoot[1412]=ns.foreverLoot[1412] or {}; ns.foreverLoot[1412][97]={1,9,1}
link(1412,97)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][97]={1,9,2}
link(2589,97)
add(103,"Garrick Padfoot",5,5,0,{[1429]={57.17,48.08}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][103]={1,4,1}
link(159,103)
ns.foreverLoot[2070]=ns.foreverLoot[2070] or {}; ns.foreverLoot[2070][103]={1,4,1}
link(2070,103)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][103]={3,4,3}
link(2589,103)
ns.foreverLoot[2650]=ns.foreverLoot[2650] or {}; ns.foreverLoot[2650][103]={1,4,1}
link(2650,103)
add(113,"Stonetusk Boar",4,6,0,{[1429]={31.64,85.65,33.05,85.18,33.2,80.37,33.4,86.44,38.37,73.96,38.89,74.82,39.0,86.4,39.2,77.1,40.19,69.37,40.63,72.45,41.29,78.54,41.42,87.88,41.53,85.68,41.86,69.31,41.91,74.75,42.85,70.91}})
ns.foreverLoot[769]=ns.foreverLoot[769] or {}; ns.foreverLoot[769][113]={15,21,15}
link(769,113)
ns.foreverLoot[771]=ns.foreverLoot[771] or {}; ns.foreverLoot[771][113]={5,21,5}
link(771,113)
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][113]={6,13,6}
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][113]={7,13,7}
ns.foreverLoot[3171]=ns.foreverLoot[3171] or {}; ns.foreverLoot[3171][113]={7,21,7}
link(3171,113)
add(114,"Harvest Watcher",14,15,0,{[1436]={36.46,52.94,37.4,50.9,40.07,54.23,43.27,36.4,43.56,35.27,44.4,33.76,45.0,37.46,45.61,35.82,45.95,33.05,46.64,34.4,46.64,35.41,52.24,30.6,54.35,35.22,55.35,33.24}})
ns.foreverLoot[814]=ns.foreverLoot[814] or {}; ns.foreverLoot[814][114]={13,24,13}
link(814,114)
ns.foreverLoot[1505]=ns.foreverLoot[1505] or {}; ns.foreverLoot[1505][114]={1,24,1}
link(1505,114)
ns.foreverLoot[1513]=ns.foreverLoot[1513] or {}; ns.foreverLoot[1513][114]={1,24,1}
link(1513,114)
ns.foreverLoot[1733]=ns.foreverLoot[1733] or {}; ns.foreverLoot[1733][114]={1,24,1}
link(1733,114)
ns.foreverLoot[1735]=ns.foreverLoot[1735] or {}; ns.foreverLoot[1735][114]={1,24,1}
link(1735,114)
ns.foreverLoot[2763]=ns.foreverLoot[2763] or {}; ns.foreverLoot[2763][114]={1,24,1}
link(2763,114)
ns.foreverLoot[4359]=ns.foreverLoot[4359] or {}; ns.foreverLoot[4359][114]={2,24,2}
link(4359,114)
ns.foreverLoot[4567]=ns.foreverLoot[4567] or {}; ns.foreverLoot[4567][114]={1,24,1}
link(4567,114)
ns.foreverLoot[255007]=ns.foreverLoot[255007] or {}; ns.foreverLoot[255007][114]={8,24,8}
link(255007,114)
add(115,"Harvest Reaper",17,18,0,{[1436]={62.67,57.91,65.17,59.95}})
ns.foreverLoot[814]=ns.foreverLoot[814] or {}; ns.foreverLoot[814][115]={2,3,2}
link(814,115)
ns.foreverLoot[1815]=ns.foreverLoot[1815] or {}; ns.foreverLoot[1815][115]={1,3,1}
link(1815,115)
add(116,"Defias Bandit",8,9,0,{[1429]={24.72,58.59,26.35,58.61,30.66,58.65,31.22,57.34,45.49,76.26,52.4,59.62,55.16,59.32,69.24,78.17,70.39,79.2,70.69,80.7,88.89,80.04,89.21,76.8,89.4,77.83,89.5,78.84}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][116]={4,39,4}
link(159,116)
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][116]={1,39,1}
link(774,116)
ns.foreverLoot[1414]=ns.foreverLoot[1414] or {}; ns.foreverLoot[1414][116]={1,39,1}
link(1414,116)
ns.foreverLoot[1415]=ns.foreverLoot[1415] or {}; ns.foreverLoot[1415][116]={1,39,1}
link(1415,116)
ns.foreverLoot[1416]=ns.foreverLoot[1416] or {}; ns.foreverLoot[1416][116]={1,39,1}
link(1416,116)
ns.foreverLoot[2070]=ns.foreverLoot[2070] or {}; ns.foreverLoot[2070][116]={1,39,1}
link(2070,116)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][116]={10,39,15}
link(2589,116)
ns.foreverLoot[2644]=ns.foreverLoot[2644] or {}; ns.foreverLoot[2644][116]={1,39,1}
link(2644,116)
ns.foreverLoot[2774]=ns.foreverLoot[2774] or {}; ns.foreverLoot[2774][116]={1,39,1}
link(2774,116)
ns.foreverLoot[3370]=ns.foreverLoot[3370] or {}; ns.foreverLoot[3370][116]={1,39,1}
link(3370,116)
ns.foreverLoot[3373]=ns.foreverLoot[3373] or {}; ns.foreverLoot[3373][116]={1,39,1}
link(3373,116)
add(117,"Gnoll Rivepatte",11,12,0,{[1436]={40.77,19.0,40.91,20.37,41.95,21.85,42.5,15.17,43.44,16.23}})
ns.foreverLoot[1495]=ns.foreverLoot[1495] or {}; ns.foreverLoot[1495][117]={1,13,1}
link(1495,117)
ns.foreverLoot[1514]=ns.foreverLoot[1514] or {}; ns.foreverLoot[1514][117]={1,13,1}
link(1514,117)
ns.foreverLoot[1734]=ns.foreverLoot[1734] or {}; ns.foreverLoot[1734][117]={1,13,1}
link(1734,117)
ns.foreverLoot[2287]=ns.foreverLoot[2287] or {}; ns.foreverLoot[2287][117]={1,13,1}
link(2287,117)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][117]={5,13,9}
link(2589,117)
add(118,"Prowler",9,10,0,{[1429]={72.91,41.06,75.42,77.05,76.08,37.48,76.39,74.51,76.44,75.96,76.5,73.38,76.62,77.42,77.38,74.43,77.89,79.3,78.67,64.5,78.76,76.01,80.38,60.17,83.63,60.45,85.1,60.9,87.39,72.23,89.09,78.0,89.21,76.8}})
ns.foreverLoot[777]=ns.foreverLoot[777] or {}; ns.foreverLoot[777][118]={1,20,1}
link(777,118)
ns.foreverLoot[2075]=ns.foreverLoot[2075] or {}; ns.foreverLoot[2075][118]={1,20,1}
link(2075,118)
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][118]={6,18,6}
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][118]={18,20,18}
link(2672,118)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][118]={12,18,12}
ns.foreverLoot[2959]=ns.foreverLoot[2959] or {}; ns.foreverLoot[2959][118]={1,20,1}
link(2959,118)
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][118]={1,20,1}
link(3299,118)
ns.foreverLoot[3300]=ns.foreverLoot[3300] or {}; ns.foreverLoot[3300][118]={3,20,3}
link(3300,118)
add(124,"Riverpaw Brute",15,16,0,{[1436]={48.48,63.53,49.47,60.43}})
ns.foreverLoot[826]=ns.foreverLoot[826] or {}; ns.foreverLoot[826][124]={1,10,1}
link(826,124)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][124]={3,10,4}
link(2589,124)
ns.foreverLoot[2777]=ns.foreverLoot[2777] or {}; ns.foreverLoot[2777][124]={1,10,1}
link(2777,124)
add(126,"Cours-la-côte murloc",12,13,0,{[1436]={41.02,9.67,42.52,8.8,42.81,12.37}})
ns.foreverLoot[730]=ns.foreverLoot[730] or {}; ns.foreverLoot[730][126]={1,6,1}
link(730,126)
ns.foreverLoot[2976]=ns.foreverLoot[2976] or {}; ns.foreverLoot[2976][126]={1,6,1}
link(2976,126)
ns.foreverLoot[5523]=ns.foreverLoot[5523] or {}; ns.foreverLoot[5523][126]={1,6,1}
link(5523,126)
add(154,"Greater Fleshripper",16,17,0,{[1436]={27.15,45.07,64.02,56.68}})
ns.foreverLoot[729]=ns.foreverLoot[729] or {}; ns.foreverLoot[729][154]={2,3,2}
link(729,154)
ns.foreverLoot[5114]=ns.foreverLoot[5114] or {}; ns.foreverLoot[5114][154]={1,3,1}
link(5114,154)
ns.foreverLoot[6889]=ns.foreverLoot[6889] or {}; ns.foreverLoot[6889][154]={1,3,1}
link(6889,154)
add(157,"Goretusk",14,15,0,{[1436]={35.25,70.59,36.4,56.5,37.2,63.98,42.28,36.96,43.77,61.18,44.58,44.46,45.47,47.13,46.39,44.77,47.7,50.04,48.67,52.38,54.8,66.08}})
ns.foreverLoot[723]=ns.foreverLoot[723] or {}; ns.foreverLoot[723][157]={3,7,3}
link(723,157)
ns.foreverLoot[731]=ns.foreverLoot[731] or {}; ns.foreverLoot[731][157]={2,7,2}
link(731,157)
ns.foreverLoot[769]=ns.foreverLoot[769] or {}; ns.foreverLoot[769][157]={5,7,8}
link(769,157)
ns.foreverLoot[771]=ns.foreverLoot[771] or {}; ns.foreverLoot[771][157]={1,7,1}
link(771,157)
ns.foreverSkinning[783]=ns.foreverSkinning[783] or {}; ns.foreverSkinning[783][157]={1,6,1}
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][157]={3,6,5}
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][157]={2,6,2}
ns.foreverLoot[3172]=ns.foreverLoot[3172] or {}; ns.foreverLoot[3172][157]={4,7,4}
link(3172,157)
add(199,"Young Fleshripper",10,11,0,{[1436]={48.42,36.02,54.56,38.7,56.25,23.4}})
ns.foreverLoot[555]=ns.foreverLoot[555] or {}; ns.foreverLoot[555][199]={2,3,2}
link(555,199)
ns.foreverLoot[729]=ns.foreverLoot[729] or {}; ns.foreverLoot[729][199]={1,3,1}
link(729,199)
ns.foreverLoot[4757]=ns.foreverLoot[4757] or {}; ns.foreverLoot[4757][199]={1,3,1}
link(4757,199)
ns.foreverLoot[7096]=ns.foreverLoot[7096] or {}; ns.foreverLoot[7096][199]={1,3,1}
link(7096,199)
add(202,"Skeletal Horror",23,24,0,{[1431]={14.74,47.62,16.22,45.84,20.71,47.3,21.73,48.67,22.61,40.86,23.33,43.68,24.49,42.53}})
ns.foreverLoot[1750]=ns.foreverLoot[1750] or {}; ns.foreverLoot[1750][202]={1,7,1}
link(1750,202)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][202]={3,7,5}
link(2592,202)
ns.foreverLoot[4998]=ns.foreverLoot[4998] or {}; ns.foreverLoot[4998][202]={1,7,1}
link(4998,202)
add(203,"Skeletal Mage",22,23,0,{[1431]={78.17,75.6,78.68,72.92,79.06,71.82,79.54,74.26,79.95,65.43,80.67,72.61}})
ns.foreverLoot[929]=ns.foreverLoot[929] or {}; ns.foreverLoot[929][203]={1,18,1}
link(929,203)
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][203]={1,18,1}
link(1205,203)
ns.foreverLoot[1795]=ns.foreverLoot[1795] or {}; ns.foreverLoot[1795][203]={1,18,1}
link(1795,203)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][203]={1,18,1}
link(2589,203)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][203]={4,18,5}
link(2592,203)
ns.foreverLoot[2765]=ns.foreverLoot[2765] or {}; ns.foreverLoot[2765][203]={1,18,1}
link(2765,203)
ns.foreverLoot[4606]=ns.foreverLoot[4606] or {}; ns.foreverLoot[4606][203]={1,18,1}
link(4606,203)
ns.foreverLoot[211853]=ns.foreverLoot[211853] or {}; ns.foreverLoot[211853][203]={1,18,1}
link(211853,203)
add(213,"Starving Dire Wolf",19,20,0,{[1431]={20.35,25.63,35.82,21.1,36.25,20.1,37.55,19.08,40.39,19.6,43.07,20.31,44.08,17.93,48.76,15.96,49.58,14.56,60.9,16.8,88.09,15.61}})
ns.foreverLoot[893]=ns.foreverLoot[893] or {}; ns.foreverLoot[893][213]={2,11,2}
link(893,213)
ns.foreverLoot[1015]=ns.foreverLoot[1015] or {}; ns.foreverLoot[1015][213]={7,11,7}
link(1015,213)
ns.foreverLoot[3301]=ns.foreverLoot[3301] or {}; ns.foreverLoot[3301][213]={1,11,1}
link(3301,213)
ns.foreverLoot[3402]=ns.foreverLoot[3402] or {}; ns.foreverLoot[3402][213]={1,11,1}
link(3402,213)
add(215,"Defias Night Runner",24,24,0,{[1431]={51.61,78.1}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][215]={1,1,2}
link(2592,215)
add(217,"Venom Web Spider",19,20,0,{[1431]={10.79,45.1,11.06,47.0,14.54,26.69,49.62,17.07,50.8,15.6,52.68,15.46,56.75,15.87,58.54,16.94,63.43,17.76,66.9,18.99}})
ns.foreverLoot[1081]=ns.foreverLoot[1081] or {}; ns.foreverLoot[1081][217]={5,10,5}
link(1081,217)
ns.foreverLoot[1475]=ns.foreverLoot[1475] or {}; ns.foreverLoot[1475][217]={1,10,1}
link(1475,217)
ns.foreverLoot[2251]=ns.foreverLoot[2251] or {}; ns.foreverLoot[2251][217]={2,10,2}
link(2251,217)
ns.foreverLoot[3174]=ns.foreverLoot[3174] or {}; ns.foreverLoot[3174][217]={7,10,7}
link(3174,217)
ns.foreverLoot[3182]=ns.foreverLoot[3182] or {}; ns.foreverLoot[3182][217]={1,10,1}
link(3182,217)
ns.foreverLoot[4428]=ns.foreverLoot[4428] or {}; ns.foreverLoot[4428][217]={1,10,1}
link(4428,217)
add(232,"Ray le fermier",23,23,0,{[1424]={33.31,36.38}})
ns.foreverLoot[1485]=ns.foreverLoot[1485] or {}; ns.foreverLoot[1485][232]={1,4,1}
link(1485,232)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][232]={1,4,2}
link(2589,232)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][232]={1,4,2}
link(2592,232)
ns.foreverLoot[3647]=ns.foreverLoot[3647] or {}; ns.foreverLoot[3647][232]={1,4,1}
link(3647,232)
ns.foreverLoot[4538]=ns.foreverLoot[4538] or {}; ns.foreverLoot[4538][232]={2,4,2}
link(4538,232)
add(257,"Kobold Worker",3,3,0,{[1429]={47.19,33.39,47.29,36.85,47.36,32.21,47.54,35.73,47.83,31.23,49.11,35.22,50.39,35.27,51.4,35.92,51.49,37.39}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][257]={4,40,4}
link(159,257)
ns.foreverLoot[755]=ns.foreverLoot[755] or {}; ns.foreverLoot[755][257]={14,40,14}
link(755,257)
ns.foreverLoot[1364]=ns.foreverLoot[1364] or {}; ns.foreverLoot[1364][257]={4,40,4}
link(1364,257)
ns.foreverLoot[1368]=ns.foreverLoot[1368] or {}; ns.foreverLoot[1368][257]={1,40,1}
link(1368,257)
ns.foreverLoot[1370]=ns.foreverLoot[1370] or {}; ns.foreverLoot[1370][257]={1,40,1}
link(1370,257)
ns.foreverLoot[1376]=ns.foreverLoot[1376] or {}; ns.foreverLoot[1376][257]={2,40,2}
link(1376,257)
ns.foreverLoot[1378]=ns.foreverLoot[1378] or {}; ns.foreverLoot[1378][257]={1,40,1}
link(1378,257)
ns.foreverLoot[1380]=ns.foreverLoot[1380] or {}; ns.foreverLoot[1380][257]={1,40,1}
link(1380,257)
ns.foreverLoot[2210]=ns.foreverLoot[2210] or {}; ns.foreverLoot[2210][257]={1,40,1}
link(2210,257)
ns.foreverLoot[2211]=ns.foreverLoot[2211] or {}; ns.foreverLoot[2211][257]={2,40,2}
link(2211,257)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][257]={19,40,19}
link(2589,257)
ns.foreverLoot[2649]=ns.foreverLoot[2649] or {}; ns.foreverLoot[2649][257]={1,40,1}
link(2649,257)
ns.foreverLoot[2652]=ns.foreverLoot[2652] or {}; ns.foreverLoot[2652][257]={1,40,1}
link(2652,257)
ns.foreverLoot[2656]=ns.foreverLoot[2656] or {}; ns.foreverLoot[2656][257]={2,40,2}
link(2656,257)
ns.foreverLoot[4536]=ns.foreverLoot[4536] or {}; ns.foreverLoot[4536][257]={2,40,2}
link(4536,257)
add(285,"Murloc",6,7,0,{[1429]={49.48,65.65,50.2,66.9,50.67,68.48,50.75,65.19,51.71,66.04,52.59,64.9,54.15,66.61,55.92,65.87,55.93,67.03,56.63,67.35}})
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][285]={1,28,1}
link(118,285)
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][285]={1,28,1}
link(159,285)
ns.foreverLoot[779]=ns.foreverLoot[779] or {}; ns.foreverLoot[779][285]={2,28,2}
link(779,285)
ns.foreverLoot[818]=ns.foreverLoot[818] or {}; ns.foreverLoot[818][285]={1,28,1}
link(818,285)
ns.foreverLoot[1413]=ns.foreverLoot[1413] or {}; ns.foreverLoot[1413][285]={2,28,2}
link(1413,285)
ns.foreverLoot[2774]=ns.foreverLoot[2774] or {}; ns.foreverLoot[2774][285]={1,28,1}
link(2774,285)
ns.foreverLoot[3373]=ns.foreverLoot[3373] or {}; ns.foreverLoot[3373][285]={1,28,1}
link(3373,285)
ns.foreverLoot[6303]=ns.foreverLoot[6303] or {}; ns.foreverLoot[6303][285]={1,28,3}
link(6303,285)
add(299,"Young Wolf",1,1,0,{[1429]={42.34,62.04,42.48,55.31,43.22,60.74,45.16,57.63,45.85,38.55,46.24,37.23,46.41,40.59,47.04,37.77,47.18,41.41,47.28,42.35,47.29,39.02,47.86,40.38,48.22,45.75,48.46,38.97,48.77,37.39,49.28,38.26}})
ns.foreverLoot[1366]=ns.foreverLoot[1366] or {}; ns.foreverLoot[1366][299]={3,40,3}
link(1366,299)
ns.foreverLoot[1367]=ns.foreverLoot[1367] or {}; ns.foreverLoot[1367][299]={1,40,1}
link(1367,299)
ns.foreverLoot[1369]=ns.foreverLoot[1369] or {}; ns.foreverLoot[1369][299]={2,40,2}
link(1369,299)
ns.foreverLoot[1376]=ns.foreverLoot[1376] or {}; ns.foreverLoot[1376][299]={1,40,1}
link(1376,299)
ns.foreverLoot[1377]=ns.foreverLoot[1377] or {}; ns.foreverLoot[1377][299]={1,40,1}
link(1377,299)
ns.foreverLoot[1380]=ns.foreverLoot[1380] or {}; ns.foreverLoot[1380][299]={2,40,2}
link(1380,299)
ns.foreverLoot[2211]=ns.foreverLoot[2211] or {}; ns.foreverLoot[2211][299]={1,40,1}
link(2211,299)
ns.foreverLoot[2649]=ns.foreverLoot[2649] or {}; ns.foreverLoot[2649][299]={2,40,2}
link(2649,299)
ns.foreverLoot[2653]=ns.foreverLoot[2653] or {}; ns.foreverLoot[2653][299]={1,40,1}
link(2653,299)
ns.foreverLoot[2656]=ns.foreverLoot[2656] or {}; ns.foreverLoot[2656][299]={2,40,2}
link(2656,299)
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][299]={11,40,11}
link(2672,299)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][299]={26,26,26}
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][299]={18,40,18}
link(4865,299)
ns.foreverLoot[7073]=ns.foreverLoot[7073] or {}; ns.foreverLoot[7073][299]={20,40,20}
link(7073,299)
ns.foreverLoot[7074]=ns.foreverLoot[7074] or {}; ns.foreverLoot[7074][299]={6,40,6}
link(7074,299)
add(330,"Princess",9,9,0,{[1429]={70.17,79.32}})
ns.foreverLoot[769]=ns.foreverLoot[769] or {}; ns.foreverLoot[769][330]={1,2,1}
link(769,330)
ns.foreverLoot[771]=ns.foreverLoot[771] or {}; ns.foreverLoot[771][330]={1,2,1}
link(771,330)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][330]={1,1,1}
add(345,"Bellygrub",24,24,0,{[1433]={11.28,49.74,12.44,49.9}})
ns.foreverLoot[723]=ns.foreverLoot[723] or {}; ns.foreverLoot[723][345]={1,2,1}
link(723,345)
ns.foreverLoot[2295]=ns.foreverLoot[2295] or {}; ns.foreverLoot[2295][345]={2,2,2}
link(2295,345)
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][345]={1,1,1}
ns.foreverLoot[2677]=ns.foreverLoot[2677] or {}; ns.foreverLoot[2677][345]={1,2,1}
link(2677,345)
ns.foreverLoot[3172]=ns.foreverLoot[3172] or {}; ns.foreverLoot[3172][345]={1,2,1}
link(3172,345)
add(390,"Porcine Entourage",7,7,0,{[1429]={70.1,79.54}})
ns.foreverLoot[769]=ns.foreverLoot[769] or {}; ns.foreverLoot[769][390]={1,3,1}
link(769,390)
ns.foreverLoot[771]=ns.foreverLoot[771] or {}; ns.foreverLoot[771][390]={1,3,1}
link(771,390)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][390]={1,1,1}
ns.foreverLoot[3171]=ns.foreverLoot[3171] or {}; ns.foreverLoot[3171][390]={1,3,1}
link(3171,390)
ns.foreverLoot[211786]=ns.foreverLoot[211786] or {}; ns.foreverLoot[211786][390]={1,3,1}
link(211786,390)
add(422,"Murloc Flesheater",18,19,0,{[1433]={35.29,54.97,35.4,47.2,35.5,45.65,37.87,51.02,38.2,49.01,38.35,53.81}})
ns.foreverLoot[730]=ns.foreverLoot[730] or {}; ns.foreverLoot[730][422]={4,9,4}
link(730,422)
ns.foreverLoot[1180]=ns.foreverLoot[1180] or {}; ns.foreverLoot[1180][422]={1,9,1}
link(1180,422)
ns.foreverLoot[1468]=ns.foreverLoot[1468] or {}; ns.foreverLoot[1468][422]={2,9,2}
link(1468,422)
ns.foreverLoot[5523]=ns.foreverLoot[5523] or {}; ns.foreverLoot[5523][422]={4,9,4}
link(5523,422)
ns.foreverLoot[5784]=ns.foreverLoot[5784] or {}; ns.foreverLoot[5784][422]={2,9,2}
link(5784,422)
ns.foreverLoot[6289]=ns.foreverLoot[6289] or {}; ns.foreverLoot[6289][422]={1,9,3}
link(6289,422)
ns.foreverLoot[14167]=ns.foreverLoot[14167] or {}; ns.foreverLoot[14167][422]={1,9,1}
link(14167,422)
add(423,"Redridge Mongrel",15,16,0,{[1433]={11.55,63.52,12.66,63.52,24.39,84.1,37.95,72.26,38.63,70.85}})
ns.foreverLoot[858]=ns.foreverLoot[858] or {}; ns.foreverLoot[858][423]={1,17,1}
link(858,423)
ns.foreverLoot[1179]=ns.foreverLoot[1179] or {}; ns.foreverLoot[1179][423]={1,17,1}
link(1179,423)
ns.foreverLoot[1212]=ns.foreverLoot[1212] or {}; ns.foreverLoot[1212][423]={1,17,1}
link(1212,423)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][423]={2,17,3}
link(2589,423)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][423]={5,17,7}
link(2592,423)
ns.foreverLoot[2764]=ns.foreverLoot[2764] or {}; ns.foreverLoot[2764][423]={1,17,1}
link(2764,423)
add(424,"Redridge Poacher",16,17,0,{[1433]={25.43,81.59,38.42,71.99,38.6,70.76}})
ns.foreverLoot[1212]=ns.foreverLoot[1212] or {}; ns.foreverLoot[1212][424]={1,3,1}
link(1212,424)
ns.foreverLoot[15268]=ns.foreverLoot[15268] or {}; ns.foreverLoot[15268][424]={1,3,1}
link(15268,424)
add(440,"Blackrock Grunt",19,20,0,{[1433]={32.24,43.3,35.46,41.19,71.34,84.15}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][440]={2,4,3}
link(2592,440)
add(442,"Tarantula",15,16,0,{[1433]={3.68,86.5,4.32,73.49,5.25,80.56,6.3,79.81,13.53,71.69,17.52,69.02,30.84,75.01}})
ns.foreverLoot[1081]=ns.foreverLoot[1081] or {}; ns.foreverLoot[1081][442]={1,2,1}
link(1081,442)
ns.foreverLoot[3167]=ns.foreverLoot[3167] or {}; ns.foreverLoot[3167][442]={1,2,1}
link(3167,442)
ns.foreverLoot[3174]=ns.foreverLoot[3174] or {}; ns.foreverLoot[3174][442]={2,2,2}
link(3174,442)
add(452,"Riverpaw Bandit",16,17,0,{[1436]={48.53,59.77,49.49,63.62,49.56,60.77,49.88,62.6}})
ns.foreverLoot[858]=ns.foreverLoot[858] or {}; ns.foreverLoot[858][452]={1,9,1}
link(858,452)
ns.foreverLoot[1813]=ns.foreverLoot[1813] or {}; ns.foreverLoot[1813][452]={1,9,1}
link(1813,452)
ns.foreverLoot[2455]=ns.foreverLoot[2455] or {}; ns.foreverLoot[2455][452]={1,9,1}
link(2455,452)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][452]={2,9,3}
link(2589,452)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][452]={2,9,3}
link(2592,452)
add(454,"Young Goretusk",12,13,0,{[1436]={46.65,41.96,48.05,41.99,49.05,41.47,52.06,38.73,52.65,45.03,52.94,40.09,53.91,45.68,55.01,42.85,55.1,43.57}})
ns.foreverLoot[723]=ns.foreverLoot[723] or {}; ns.foreverLoot[723][454]={7,12,7}
link(723,454)
ns.foreverLoot[731]=ns.foreverLoot[731] or {}; ns.foreverLoot[731][454]={5,12,5}
link(731,454)
ns.foreverLoot[769]=ns.foreverLoot[769] or {}; ns.foreverLoot[769][454]={8,12,8}
link(769,454)
ns.foreverLoot[771]=ns.foreverLoot[771] or {}; ns.foreverLoot[771][454]={3,12,3}
link(771,454)
ns.foreverSkinning[783]=ns.foreverSkinning[783] or {}; ns.foreverSkinning[783][454]={1,10,1}
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][454]={5,10,7}
ns.foreverLoot[2677]=ns.foreverLoot[2677] or {}; ns.foreverLoot[2677][454]={4,12,4}
link(2677,454)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][454]={4,10,4}
ns.foreverLoot[3171]=ns.foreverLoot[3171] or {}; ns.foreverLoot[3171][454]={2,12,2}
link(3171,454)
ns.foreverLoot[3172]=ns.foreverLoot[3172] or {}; ns.foreverLoot[3172][454]={3,12,3}
link(3172,454)
add(456,"Oracle mineur murloc",13,14,0,{[1436]={42.98,9.15,43.08,11.36}})
ns.foreverLoot[730]=ns.foreverLoot[730] or {}; ns.foreverLoot[730][456]={3,7,3}
link(730,456)
ns.foreverLoot[1180]=ns.foreverLoot[1180] or {}; ns.foreverLoot[1180][456]={1,7,1}
link(1180,456)
ns.foreverLoot[5523]=ns.foreverLoot[5523] or {}; ns.foreverLoot[5523][456]={3,7,3}
link(5523,456)
add(471,"Mother Fang",7,7,1,{[1429]={61.95,47.9}})
ns.foreverLoot[3000]=ns.foreverLoot[3000] or {}; ns.foreverLoot[3000][471]={2,3,2}
link(3000,471)
ns.foreverLoot[3174]=ns.foreverLoot[3174] or {}; ns.foreverLoot[3174][471]={2,3,2}
link(3174,471)
ns.foreverLoot[5465]=ns.foreverLoot[5465] or {}; ns.foreverLoot[5465][471]={2,3,7}
link(5465,471)
ns.foreverLoot[6148]=ns.foreverLoot[6148] or {}; ns.foreverLoot[6148][471]={2,3,2}
link(6148,471)
add(474,"Defias Rogue Wizard",9,10,0,{[1429]={28.9,62.16,29.72,60.7,71.63,52.12,72.36,54.82,72.49,56.56,72.53,46.44,73.19,54.18,73.59,52.21,73.97,55.56,74.12,51.39,74.42,49.79,75.38,52.84,75.46,50.52,76.1,47.55,76.49,49.54,76.66,53.14,77.23,51.74}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][474]={1,45,1}
link(159,474)
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][474]={1,45,1}
link(1181,474)
ns.foreverLoot[1417]=ns.foreverLoot[1417] or {}; ns.foreverLoot[1417][474]={1,45,1}
link(1417,474)
ns.foreverLoot[1422]=ns.foreverLoot[1422] or {}; ns.foreverLoot[1422][474]={1,45,1}
link(1422,474)
ns.foreverLoot[1433]=ns.foreverLoot[1433] or {}; ns.foreverLoot[1433][474]={1,45,1}
link(1433,474)
ns.foreverLoot[2070]=ns.foreverLoot[2070] or {}; ns.foreverLoot[2070][474]={4,45,4}
link(2070,474)
ns.foreverLoot[2138]=ns.foreverLoot[2138] or {}; ns.foreverLoot[2138][474]={1,45,1}
link(2138,474)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][474]={8,45,10}
link(2589,474)
ns.foreverLoot[2773]=ns.foreverLoot[2773] or {}; ns.foreverLoot[2773][474]={1,45,1}
link(2773,474)
ns.foreverLoot[3373]=ns.foreverLoot[3373] or {}; ns.foreverLoot[3373][474]={1,45,1}
link(3373,474)
ns.foreverLoot[4562]=ns.foreverLoot[4562] or {}; ns.foreverLoot[4562][474]={1,45,1}
link(4562,474)
ns.foreverLoot[6520]=ns.foreverLoot[6520] or {}; ns.foreverLoot[6520][474]={1,45,1}
link(6520,474)
ns.foreverLoot[9743]=ns.foreverLoot[9743] or {}; ns.foreverLoot[9743][474]={1,45,1}
link(9743,474)
ns.foreverLoot[9752]=ns.foreverLoot[9752] or {}; ns.foreverLoot[9752][474]={1,45,1}
link(9752,474)
add(475,"Kobold Tunneler",5,6,0,{[1429]={36.77,83.26,36.83,84.63,37.12,79.23,37.47,86.59,37.79,81.55,39.24,81.65,39.54,82.67,39.77,80.17,40.3,78.49,40.54,81.9,41.05,80.19,41.44,78.08}})
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][475]={1,48,1}
link(118,475)
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][475]={1,48,1}
link(159,475)
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][475]={1,48,1}
link(774,475)
ns.foreverLoot[805]=ns.foreverLoot[805] or {}; ns.foreverLoot[805][475]={1,48,1}
link(805,475)
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][475]={1,48,1}
link(1181,475)
ns.foreverLoot[1195]=ns.foreverLoot[1195] or {}; ns.foreverLoot[1195][475]={4,48,4}
link(1195,475)
ns.foreverLoot[1372]=ns.foreverLoot[1372] or {}; ns.foreverLoot[1372][475]={1,48,1}
link(1372,475)
ns.foreverLoot[1376]=ns.foreverLoot[1376] or {}; ns.foreverLoot[1376][475]={1,48,1}
link(1376,475)
ns.foreverLoot[1419]=ns.foreverLoot[1419] or {}; ns.foreverLoot[1419][475]={1,48,1}
link(1419,475)
ns.foreverLoot[1421]=ns.foreverLoot[1421] or {}; ns.foreverLoot[1421][475]={1,48,1}
link(1421,475)
ns.foreverLoot[2138]=ns.foreverLoot[2138] or {}; ns.foreverLoot[2138][475]={1,48,1}
link(2138,475)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][475]={17,48,26}
link(2589,475)
ns.foreverLoot[2651]=ns.foreverLoot[2651] or {}; ns.foreverLoot[2651][475]={1,48,1}
link(2651,475)
ns.foreverLoot[3363]=ns.foreverLoot[3363] or {}; ns.foreverLoot[3363][475]={1,48,1}
link(3363,475)
ns.foreverLoot[3373]=ns.foreverLoot[3373] or {}; ns.foreverLoot[3373][475]={1,48,1}
link(3373,475)
ns.foreverLoot[4536]=ns.foreverLoot[4536] or {}; ns.foreverLoot[4536][475]={2,48,2}
link(4536,475)
add(476,"Kobold Geomancer",7,8,0,{[1429]={60.13,56.68,61.03,49.28,61.12,55.23,61.38,51.95,61.63,57.41,61.68,53.39,62.58,55.47,62.62,58.11,62.81,54.05,64.45,54.68,64.55,56.44,64.97,58.04}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][476]={1,18,1}
link(159,476)
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][476]={1,18,1}
link(774,476)
ns.foreverLoot[1399]=ns.foreverLoot[1399] or {}; ns.foreverLoot[1399][476]={6,18,6}
link(1399,476)
ns.foreverLoot[1419]=ns.foreverLoot[1419] or {}; ns.foreverLoot[1419][476]={1,18,1}
link(1419,476)
ns.foreverLoot[1431]=ns.foreverLoot[1431] or {}; ns.foreverLoot[1431][476]={1,18,1}
link(1431,476)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][476]={4,18,4}
link(2589,476)
ns.foreverLoot[4561]=ns.foreverLoot[4561] or {}; ns.foreverLoot[4561][476]={1,18,1}
link(4561,476)
ns.foreverLoot[247883]=ns.foreverLoot[247883] or {}; ns.foreverLoot[247883][476]={6,18,6}
link(247883,476)
add(478,"Riverpaw Outrunner",9,10,0,{[1429]={25.26,88.89,25.82,91.37,26.38,88.5,26.9,80.96,27.0,90.92,27.1,85.14,27.58,88.09,28.45,92.3,66.28,43.23,67.58,45.18,73.8,38.16}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][478]={4,24,4}
link(117,478)
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][478]={1,24,1}
link(118,478)
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][478]={1,24,1}
link(159,478)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][478]={7,24,11}
link(2589,478)
ns.foreverLoot[2635]=ns.foreverLoot[2635] or {}; ns.foreverLoot[2635][478]={1,24,1}
link(2635,478)
ns.foreverLoot[6519]=ns.foreverLoot[6519] or {}; ns.foreverLoot[6519][478]={1,24,1}
link(6519,478)
ns.foreverLoot[8178]=ns.foreverLoot[8178] or {}; ns.foreverLoot[8178][478]={2,24,2}
link(8178,478)
add(485,"Blackrock Outrunner",20,21,0,{[1433]={33.13,41.93,71.34,84.15,71.84,82.63,72.12,64.38,72.51,68.17}})
ns.foreverLoot[1751]=ns.foreverLoot[1751] or {}; ns.foreverLoot[1751][485]={1,5,1}
link(1751,485)
ns.foreverLoot[2287]=ns.foreverLoot[2287] or {}; ns.foreverLoot[2287][485]={1,5,1}
link(2287,485)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][485]={1,5,1}
link(2589,485)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][485]={1,5,1}
link(2592,485)
add(500,"Riverpaw Scout",12,13,0,{[1436]={41.37,19.32,43.63,16.26}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][500]={1,7,1}
link(2589,500)
ns.foreverLoot[6267]=ns.foreverLoot[6267] or {}; ns.foreverLoot[6267][500]={1,7,1}
link(6267,500)
add(504,"Defias Trapper",12,13,0,{[1436]={45.45,39.77,45.7,36.34,45.89,40.97,47.53,46.75,47.68,45.73,47.71,44.38,48.65,47.17,49.11,46.13}})
ns.foreverLoot[414]=ns.foreverLoot[414] or {}; ns.foreverLoot[414][504]={1,20,1}
link(414,504)
ns.foreverLoot[955]=ns.foreverLoot[955] or {}; ns.foreverLoot[955][504]={1,20,1}
link(955,504)
ns.foreverLoot[1210]=ns.foreverLoot[1210] or {}; ns.foreverLoot[1210][504]={1,20,1}
link(1210,504)
ns.foreverLoot[1505]=ns.foreverLoot[1505] or {}; ns.foreverLoot[1505][504]={1,20,1}
link(1505,504)
ns.foreverLoot[1511]=ns.foreverLoot[1511] or {}; ns.foreverLoot[1511][504]={1,20,1}
link(1511,504)
ns.foreverLoot[1737]=ns.foreverLoot[1737] or {}; ns.foreverLoot[1737][504]={1,20,1}
link(1737,504)
ns.foreverLoot[2455]=ns.foreverLoot[2455] or {}; ns.foreverLoot[2455][504]={1,20,1}
link(2455,504)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][504]={6,20,8}
link(2589,504)
ns.foreverLoot[2778]=ns.foreverLoot[2778] or {}; ns.foreverLoot[2778][504]={1,20,1}
link(2778,504)
add(511,"Insane Ghoul",26,26,0,{[1431]={80.23,71.0}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][511]={1,1,1}
link(4306,511)
add(524,"Rockhide Boar",7,8,0,{[1429]={43.93,79.57,44.24,88.87,51.56,83.98,62.23,79.98,64.23,79.64,65.46,78.66}})
ns.foreverLoot[769]=ns.foreverLoot[769] or {}; ns.foreverLoot[769][524]={4,5,4}
link(769,524)
ns.foreverLoot[771]=ns.foreverLoot[771] or {}; ns.foreverLoot[771][524]={2,5,2}
link(771,524)
add(525,"Mangy Wolf",4,6,0,{[1429]={26.38,75.21,28.12,66.24,29.68,72.01,33.71,74.87,34.18,72.33,35.34,71.34,37.11,61.03,37.23,63.75,38.24,64.25,42.43,62.25,42.8,55.05,43.4,60.38,45.16,57.63,47.49,67.38,49.15,58.32,50.06,60.7,50.41,62.48,50.68,60.67,51.82,61.79,52.22,64.08,53.48,60.92,56.6,59.24,56.77,60.35}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][525]={15,34,15}
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][525]={17,23,17}
link(2672,525)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][525]={19,34,19}
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][525]={4,23,4}
link(3299,525)
ns.foreverLoot[3300]=ns.foreverLoot[3300] or {}; ns.foreverLoot[3300][525]={8,23,8}
link(3300,525)
add(531,"Skeletal Fiend",24,25,0,{[1431]={14.78,46.28,16.73,46.8,20.45,46.35,22.13,42.73,23.85,44.01}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][531]={2,5,2}
link(2592,531)
add(539,"Pygmy Venom Web Spider",18,19,0,{[1431]={8.77,39.62,10.38,42.67,47.17,16.83,51.49,13.04,53.69,13.28,55.41,14.92,57.98,15.69,59.76,17.53,65.78,17.22,67.07,18.25}})
ns.foreverLoot[878]=ns.foreverLoot[878] or {}; ns.foreverLoot[878][539]={2,15,2}
link(878,539)
ns.foreverLoot[1081]=ns.foreverLoot[1081] or {}; ns.foreverLoot[1081][539]={5,15,5}
link(1081,539)
ns.foreverLoot[1475]=ns.foreverLoot[1475] or {}; ns.foreverLoot[1475][539]={1,15,1}
link(1475,539)
ns.foreverLoot[2020]=ns.foreverLoot[2020] or {}; ns.foreverLoot[2020][539]={1,15,1}
link(2020,539)
ns.foreverLoot[2251]=ns.foreverLoot[2251] or {}; ns.foreverLoot[2251][539]={2,15,2}
link(2251,539)
ns.foreverLoot[3174]=ns.foreverLoot[3174] or {}; ns.foreverLoot[3174][539]={7,15,7}
link(3174,539)
ns.foreverLoot[3182]=ns.foreverLoot[3182] or {}; ns.foreverLoot[3182][539]={2,15,2}
link(3182,539)
ns.foreverLoot[4428]=ns.foreverLoot[4428] or {}; ns.foreverLoot[4428][539]={4,15,4}
link(4428,539)
add(547,"Great Goretusk",16,17,0,{[1433]={3.71,86.54,6.31,80.01,11.74,52.46,27.5,74.53,28.2,66.11,28.46,70.47,28.77,61.35,33.75,73.91}})
ns.foreverLoot[723]=ns.foreverLoot[723] or {}; ns.foreverLoot[723][547]={1,7,1}
link(723,547)
ns.foreverLoot[769]=ns.foreverLoot[769] or {}; ns.foreverLoot[769][547]={6,7,11}
link(769,547)
ns.foreverLoot[2677]=ns.foreverLoot[2677] or {}; ns.foreverLoot[2677][547]={3,7,3}
link(2677,547)
ns.foreverLoot[3172]=ns.foreverLoot[3172] or {}; ns.foreverLoot[3172][547]={3,7,3}
link(3172,547)
add(550,"Defias Messenger",14,15,0,{[1436]={42.72,53.05,43.16,58.3,44.88,69.62}})
ns.foreverLoot[414]=ns.foreverLoot[414] or {}; ns.foreverLoot[414][550]={1,3,1}
link(414,550)
ns.foreverLoot[1507]=ns.foreverLoot[1507] or {}; ns.foreverLoot[1507][550]={1,3,1}
link(1507,550)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][550]={1,3,2}
link(2589,550)
ns.foreverLoot[3375]=ns.foreverLoot[3375] or {}; ns.foreverLoot[3375][550]={1,3,1}
link(3375,550)
add(565,"Rabid Dire Wolf",20,21,0,{[1431]={8.77,39.62,11.74,31.88,13.67,30.01,14.42,26.83,16.26,26.79,51.15,19.68,52.56,14.5,59.66,17.69,70.65,26.4,71.22,23.99}})
ns.foreverLoot[893]=ns.foreverLoot[893] or {}; ns.foreverLoot[893][565]={4,18,4}
link(893,565)
ns.foreverLoot[1015]=ns.foreverLoot[1015] or {}; ns.foreverLoot[1015][565]={13,18,13}
link(1015,565)
ns.foreverLoot[3301]=ns.foreverLoot[3301] or {}; ns.foreverLoot[3301][565]={3,18,3}
link(3301,565)
ns.foreverLoot[3402]=ns.foreverLoot[3402] or {}; ns.foreverLoot[3402][565]={2,18,2}
link(3402,565)
ns.foreverLoot[6562]=ns.foreverLoot[6562] or {}; ns.foreverLoot[6562][565]={1,18,1}
link(6562,565)
ns.foreverLoot[12978]=ns.foreverLoot[12978] or {}; ns.foreverLoot[12978][565]={1,18,1}
link(12978,565)
ns.foreverLoot[211784]=ns.foreverLoot[211784] or {}; ns.foreverLoot[211784][565]={1,18,1}
link(211784,565)
ns.foreverLoot[248685]=ns.foreverLoot[248685] or {}; ns.foreverLoot[248685][565]={1,18,1}
link(248685,565)
ns.foreverLoot[248702]=ns.foreverLoot[248702] or {}; ns.foreverLoot[248702][565]={1,18,1}
link(248702,565)
add(569,"Green Recluse",21,22,0,{[1431]={9.4,38.23,63.05,20.61,64.27,22.42,67.11,22.12,74.48,22.84}})
ns.foreverLoot[1081]=ns.foreverLoot[1081] or {}; ns.foreverLoot[1081][569]={1,3,1}
link(1081,569)
ns.foreverLoot[2989]=ns.foreverLoot[2989] or {}; ns.foreverLoot[2989][569]={1,3,1}
link(2989,569)
ns.foreverLoot[3174]=ns.foreverLoot[3174] or {}; ns.foreverLoot[3174][569]={3,3,3}
link(3174,569)
ns.foreverLoot[4428]=ns.foreverLoot[4428] or {}; ns.foreverLoot[4428][569]={1,3,1}
link(4428,569)
add(578,"Murloc Scout",19,20,0,{[1433]={33.38,55.54,35.19,47.02,35.33,45.99,35.37,48.27,35.48,44.19,36.46,47.91}})
ns.foreverLoot[730]=ns.foreverLoot[730] or {}; ns.foreverLoot[730][578]={4,9,4}
link(730,578)
ns.foreverLoot[1468]=ns.foreverLoot[1468] or {}; ns.foreverLoot[1468][578]={4,9,4}
link(1468,578)
ns.foreverLoot[3040]=ns.foreverLoot[3040] or {}; ns.foreverLoot[3040][578]={1,9,1}
link(3040,578)
ns.foreverLoot[5523]=ns.foreverLoot[5523] or {}; ns.foreverLoot[5523][578]={5,9,5}
link(5523,578)
ns.foreverLoot[5784]=ns.foreverLoot[5784] or {}; ns.foreverLoot[5784][578]={4,9,4}
link(5784,578)
add(587,"Bloodscalp Warrior",33,34,0,{[1434]={28.66,19.91,29.46,20.52,30.41,17.88,30.5,20.77,30.52,19.05,30.85,19.83,32.7,14.3,33.56,15.67,33.74,17.05,34.34,13.96,34.7,16.2}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][587]={2,27,2}
link(1520,587)
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][587]={1,27,1}
link(1710,587)
ns.foreverLoot[2289]=ns.foreverLoot[2289] or {}; ns.foreverLoot[2289][587]={1,27,1}
link(2289,587)
ns.foreverLoot[2290]=ns.foreverLoot[2290] or {}; ns.foreverLoot[2290][587]={1,27,1}
link(2290,587)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][587]={1,27,1}
link(3771,587)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][587]={5,27,7}
link(4306,587)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][587]={1,27,1}
link(4338,587)
ns.foreverLoot[8748]=ns.foreverLoot[8748] or {}; ns.foreverLoot[8748][587]={1,27,1}
link(8748,587)
ns.foreverLoot[213543]=ns.foreverLoot[213543] or {}; ns.foreverLoot[213543][587]={1,27,1}
link(213543,587)
add(588,"Bloodscalp Scout",34,35,0,{[1434]={22.6,12.3,22.8,13.42,24.01,12.81,24.05,11.73,24.2,14.3,25.21,13.0,25.44,9.9,25.67,11.59,25.7,10.7,26.0,14.8,26.1,9.0,26.7,13.1}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][588]={1,60,1}
link(1708,588)
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][588]={1,60,1}
link(1710,588)
ns.foreverLoot[2289]=ns.foreverLoot[2289] or {}; ns.foreverLoot[2289][588]={1,60,1}
link(2289,588)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][588]={1,60,1}
link(2592,588)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][588]={4,60,4}
link(3771,588)
ns.foreverLoot[3786]=ns.foreverLoot[3786] or {}; ns.foreverLoot[3786][588]={2,60,2}
link(3786,588)
ns.foreverLoot[3810]=ns.foreverLoot[3810] or {}; ns.foreverLoot[3810][588]={1,60,1}
link(3810,588)
ns.foreverLoot[3869]=ns.foreverLoot[3869] or {}; ns.foreverLoot[3869][588]={1,60,1}
link(3869,588)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][588]={23,60,37}
link(4306,588)
ns.foreverLoot[4718]=ns.foreverLoot[4718] or {}; ns.foreverLoot[4718][588]={1,60,1}
link(4718,588)
ns.foreverLoot[6408]=ns.foreverLoot[6408] or {}; ns.foreverLoot[6408][588]={1,60,1}
link(6408,588)
ns.foreverLoot[7369]=ns.foreverLoot[7369] or {}; ns.foreverLoot[7369][588]={1,60,1}
link(7369,588)
ns.foreverLoot[7450]=ns.foreverLoot[7450] or {}; ns.foreverLoot[7450][588]={1,60,1}
link(7450,588)
ns.foreverLoot[8746]=ns.foreverLoot[8746] or {}; ns.foreverLoot[8746][588]={1,60,1}
link(8746,588)
ns.foreverLoot[8748]=ns.foreverLoot[8748] or {}; ns.foreverLoot[8748][588]={1,60,1}
link(8748,588)
ns.foreverLoot[9826]=ns.foreverLoot[9826] or {}; ns.foreverLoot[9826][588]={1,60,1}
link(9826,588)
add(589,"Defias Pillager",14,15,0,{[1436]={37.86,57.35,38.78,69.88,42.93,69.63,43.21,70.52,43.42,68.07,44.27,68.96,45.47,69.69}})
ns.foreverLoot[1505]=ns.foreverLoot[1505] or {}; ns.foreverLoot[1505][589]={1,10,1}
link(1505,589)
ns.foreverLoot[1512]=ns.foreverLoot[1512] or {}; ns.foreverLoot[1512][589]={1,10,1}
link(1512,589)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][589]={1,10,1}
link(2589,589)
ns.foreverLoot[3374]=ns.foreverLoot[3374] or {}; ns.foreverLoot[3374][589]={1,10,1}
link(3374,589)
ns.foreverLoot[4570]=ns.foreverLoot[4570] or {}; ns.foreverLoot[4570][589]={1,10,1}
link(4570,589)
ns.foreverLoot[7997]=ns.foreverLoot[7997] or {}; ns.foreverLoot[7997][589]={1,10,1}
link(7997,589)
add(590,"Defias Looter",13,14,0,{[1436]={36.9,54.8,37.23,51.57,42.33,71.02,43.15,69.69,43.65,69.34,43.66,67.84,45.54,69.23,45.76,67.38}})
ns.foreverLoot[1733]=ns.foreverLoot[1733] or {}; ns.foreverLoot[1733][590]={1,9,1}
link(1733,590)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][590]={3,9,9}
link(2589,590)
add(594,"Defias Henchman",15,16,1,{[1415]={41.19,79.32}})
ns.foreverLoot[1210]=ns.foreverLoot[1210] or {}; ns.foreverLoot[1210][594]={1,3,1}
link(1210,594)
ns.foreverLoot[15933]=ns.foreverLoot[15933] or {}; ns.foreverLoot[15933][594]={1,3,1}
link(15933,594)
add(595,"Bloodscalp Hunter",34,35,0,{[1434]={22.56,12.12,22.7,13.27,23.96,12.2,24.92,13.03,24.93,11.34,25.61,10.02,25.9,8.5,25.96,11.23,26.1,14.2,26.3,13.0,27.56,11.35,28.1,12.8}})
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][595]={2,56,2}
link(1710,595)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][595]={3,56,8}
link(2592,595)
ns.foreverLoot[3385]=ns.foreverLoot[3385] or {}; ns.foreverLoot[3385][595]={1,56,1}
link(3385,595)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][595]={4,56,4}
link(3771,595)
ns.foreverLoot[3780]=ns.foreverLoot[3780] or {}; ns.foreverLoot[3780][595]={1,56,1}
link(3780,595)
ns.foreverLoot[3782]=ns.foreverLoot[3782] or {}; ns.foreverLoot[3782][595]={1,56,1}
link(3782,595)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][595]={14,56,24}
link(4306,595)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][595]={2,56,2}
link(4338,595)
ns.foreverLoot[7414]=ns.foreverLoot[7414] or {}; ns.foreverLoot[7414][595]={1,56,1}
link(7414,595)
ns.foreverLoot[7609]=ns.foreverLoot[7609] or {}; ns.foreverLoot[7609][595]={1,56,1}
link(7609,595)
ns.foreverLoot[9825]=ns.foreverLoot[9825] or {}; ns.foreverLoot[9825][595]={1,56,1}
link(9825,595)
add(596,"Brainwashed Noble",18,18,2,{[1415]={41.26,79.66}})
ns.foreverLoot[2984]=ns.foreverLoot[2984] or {}; ns.foreverLoot[2984][596]={1,1,1}
link(2984,596)
add(597,"Bloodscalp Berserker",36,37,0,{[1434]={21.6,14.2,22.96,9.77,23.77,8.77,24.26,10.8,24.62,10.1,24.7,8.77,24.92,13.2}})
ns.foreverLoot[1207]=ns.foreverLoot[1207] or {}; ns.foreverLoot[1207][597]={1,15,1}
link(1207,597)
ns.foreverLoot[1523]=ns.foreverLoot[1523] or {}; ns.foreverLoot[1523][597]={1,15,1}
link(1523,597)
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][597]={1,15,1}
link(1710,597)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][597]={5,15,11}
link(4306,597)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][597]={1,15,1}
link(4338,597)
ns.foreverLoot[7085]=ns.foreverLoot[7085] or {}; ns.foreverLoot[7085][597]={1,15,1}
link(7085,597)
ns.foreverLoot[7444]=ns.foreverLoot[7444] or {}; ns.foreverLoot[7444][597]={1,15,1}
link(7444,597)
add(623,"Skeletal Miner",17,18,1,{[1415]={41.03,80.04}})
ns.foreverLoot[1791]=ns.foreverLoot[1791] or {}; ns.foreverLoot[1791][623]={1,12,1}
link(1791,623)
ns.foreverLoot[1959]=ns.foreverLoot[1959] or {}; ns.foreverLoot[1959][623]={1,12,1}
link(1959,623)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][623]={1,12,4}
link(2589,623)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][623]={1,12,1}
link(2592,623)
ns.foreverLoot[2771]=ns.foreverLoot[2771] or {}; ns.foreverLoot[2771][623]={1,12,2}
link(2771,623)
ns.foreverLoot[2780]=ns.foreverLoot[2780] or {}; ns.foreverLoot[2780][623]={1,12,1}
link(2780,623)
ns.foreverLoot[2836]=ns.foreverLoot[2836] or {}; ns.foreverLoot[2836][623]={1,12,3}
link(2836,623)
ns.foreverLoot[2838]=ns.foreverLoot[2838] or {}; ns.foreverLoot[2838][623]={1,12,1}
link(2838,623)
ns.foreverLoot[4605]=ns.foreverLoot[4605] or {}; ns.foreverLoot[4605][623]={1,12,1}
link(4605,623)
add(624,"Undead Excavator",17,18,1,{[1415]={41.04,80.04}})
ns.foreverLoot[1816]=ns.foreverLoot[1816] or {}; ns.foreverLoot[1816][624]={1,6,1}
link(1816,624)
ns.foreverLoot[4676]=ns.foreverLoot[4676] or {}; ns.foreverLoot[4676][624]={1,6,1}
link(4676,624)
ns.foreverLoot[6540]=ns.foreverLoot[6540] or {}; ns.foreverLoot[6540][624]={1,6,1}
link(6540,624)
add(625,"Undead Dynamiter",17,18,1,{[1415]={41.05,80.08}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][625]={1,7,1}
link(2589,625)
ns.foreverLoot[2973]=ns.foreverLoot[2973] or {}; ns.foreverLoot[2973][625]={1,7,1}
link(2973,625)
ns.foreverLoot[4571]=ns.foreverLoot[4571] or {}; ns.foreverLoot[4571][625]={1,7,1}
link(4571,625)
ns.foreverLoot[248704]=ns.foreverLoot[248704] or {}; ns.foreverLoot[248704][625]={1,7,1}
link(248704,625)
add(626,"Foreman Thistlenettle",20,20,1,{[1415]={41.05,80.13}})
ns.foreverLoot[1815]=ns.foreverLoot[1815] or {}; ns.foreverLoot[1815][626]={1,3,1}
link(1815,626)
ns.foreverLoot[3377]=ns.foreverLoot[3377] or {}; ns.foreverLoot[3377][626]={1,3,1}
link(3377,626)
ns.foreverLoot[248683]=ns.foreverLoot[248683] or {}; ns.foreverLoot[248683][626]={1,3,1}
link(248683,626)
add(628,"Black Ravager",24,25,0,{[1431]={51.57,60.6,52.64,63.17,54.15,59.16,54.17,62.44,67.08,30.69,67.14,33.53,69.86,37.32}})
ns.foreverLoot[1015]=ns.foreverLoot[1015] or {}; ns.foreverLoot[1015][628]={3,6,3}
link(1015,628)
ns.foreverLoot[3301]=ns.foreverLoot[3301] or {}; ns.foreverLoot[3301][628]={2,6,2}
link(3301,628)
ns.foreverLoot[3402]=ns.foreverLoot[3402] or {}; ns.foreverLoot[3402][628]={3,6,3}
link(3402,628)
ns.foreverLoot[5635]=ns.foreverLoot[5635] or {}; ns.foreverLoot[5635][628]={1,6,1}
link(5635,628)
add(660,"Bloodscalp Witch Doctor",37,37,0,{[1434]={23.55,8.57,24.25,10.53,24.63,9.48,25.65,10.71}})
ns.foreverLoot[863]=ns.foreverLoot[863] or {}; ns.foreverLoot[863][660]={1,19,1}
link(863,660)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][660]={1,19,1}
link(3771,660)
ns.foreverLoot[3807]=ns.foreverLoot[3807] or {}; ns.foreverLoot[3807][660]={1,19,1}
link(3807,660)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][660]={2,19,3}
link(4306,660)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][660]={2,19,2}
link(4338,660)
ns.foreverLoot[7437]=ns.foreverLoot[7437] or {}; ns.foreverLoot[7437][660]={1,19,1}
link(7437,660)
ns.foreverLoot[7443]=ns.foreverLoot[7443] or {}; ns.foreverLoot[7443][660]={1,19,1}
link(7443,660)
ns.foreverLoot[15226]=ns.foreverLoot[15226] or {}; ns.foreverLoot[15226][660]={1,19,1}
link(15226,660)
ns.foreverLoot[213543]=ns.foreverLoot[213543] or {}; ns.foreverLoot[213543][660]={1,19,1}
link(213543,660)
add(667,"Skullsplitter Warrior",39,40,0,{[1434]={41.94,39.42,42.16,35.58,42.42,36.53,42.78,33.26,43.09,34.67,43.45,37.98,43.68,39.5,43.98,35.2,44.4,37.76,45.14,40.35,45.49,41.52,46.02,32.92,46.62,32.18,47.42,39.82,47.76,41.14,48.7,38.6}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][667]={3,27,3}
link(1520,667)
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][667]={1,27,1}
link(1708,667)
ns.foreverLoot[3385]=ns.foreverLoot[3385] or {}; ns.foreverLoot[3385][667]={1,27,1}
link(3385,667)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][667]={1,27,1}
link(3771,667)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][667]={7,27,14}
link(4306,667)
ns.foreverLoot[8151]=ns.foreverLoot[8151] or {}; ns.foreverLoot[8151][667]={2,27,2}
link(8151,667)
ns.foreverLoot[8153]=ns.foreverLoot[8153] or {}; ns.foreverLoot[8153][667]={1,27,2}
link(8153,667)
ns.foreverLoot[9879]=ns.foreverLoot[9879] or {}; ns.foreverLoot[9879][667]={1,27,1}
link(9879,667)
ns.foreverLoot[248708]=ns.foreverLoot[248708] or {}; ns.foreverLoot[248708][667]={1,27,1}
link(248708,667)
add(669,"Skullsplitter Hunter",41,42,0,{[1434]={43.77,39.93,44.74,41.23,44.95,43.04,45.13,39.68,45.13,44.54,46.09,42.16,46.85,43.65,47.68,39.4}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][669]={6,28,6}
link(1520,669)
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][669]={1,28,1}
link(1645,669)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][669]={2,28,3}
link(4306,669)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][669]={6,28,9}
link(4338,669)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][669]={2,28,2}
link(4599,669)
ns.foreverLoot[8151]=ns.foreverLoot[8151] or {}; ns.foreverLoot[8151][669]={2,28,2}
link(8151,669)
ns.foreverLoot[8153]=ns.foreverLoot[8153] or {}; ns.foreverLoot[8153][669]={2,28,4}
link(8153,669)
add(670,"Skullsplitter Witch Doctor",41,42,0,{[1434]={45.49,42.58,45.63,41.57,46.26,42.66}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][670]={4,11,4}
link(1520,670)
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][670]={1,11,1}
link(1645,670)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][670]={1,11,2}
link(4338,670)
ns.foreverLoot[8151]=ns.foreverLoot[8151] or {}; ns.foreverLoot[8151][670]={1,11,1}
link(8151,670)
ns.foreverLoot[8153]=ns.foreverLoot[8153] or {}; ns.foreverLoot[8153][670]={3,11,7}
link(8153,670)
add(671,"Bloodscalp Headhunter",36,37,0,{[1434]={19.2,11.3,19.5,13.0,21.05,11.35,21.1,12.7,21.45,10.35,22.53,8.25,22.95,10.5,23.15,9.05,23.62,12.31,24.03,10.8,24.25,8.87,24.5,10.05}})
ns.foreverLoot[1522]=ns.foreverLoot[1522] or {}; ns.foreverLoot[1522][671]={1,48,1}
link(1522,671)
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][671]={3,48,3}
link(1708,671)
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][671]={1,48,1}
link(1710,671)
ns.foreverLoot[3385]=ns.foreverLoot[3385] or {}; ns.foreverLoot[3385][671]={1,48,1}
link(3385,671)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][671]={2,48,2}
link(3771,671)
ns.foreverLoot[3779]=ns.foreverLoot[3779] or {}; ns.foreverLoot[3779][671]={1,48,1}
link(3779,671)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][671]={15,48,31}
link(4306,671)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][671]={4,48,4}
link(4338,671)
ns.foreverLoot[213543]=ns.foreverLoot[213543] or {}; ns.foreverLoot[213543][671]={1,48,1}
link(213543,671)
add(672,"Skullsplitter Spiritchaser",44,44,0,{[1434]={44.56,44.38,45.18,42.56,46.68,45.0,47.43,43.58,47.63,42.15}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][672]={2,8,2}
link(1520,672)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][672]={1,8,1}
link(4306,672)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][672]={1,8,2}
link(4338,672)
ns.foreverLoot[248710]=ns.foreverLoot[248710] or {}; ns.foreverLoot[248710][672]={2,8,2}
link(248710,672)
add(674,"Venture Co. Strip Miner",40,41,0,{[1434]={40.64,43.06,41.01,41.77,41.38,43.48,41.62,44.48,41.96,42.37,42.09,45.95}})
ns.foreverLoot[1630]=ns.foreverLoot[1630] or {}; ns.foreverLoot[1630][674]={8,24,8}
link(1630,674)
ns.foreverLoot[2289]=ns.foreverLoot[2289] or {}; ns.foreverLoot[2289][674]={1,24,1}
link(2289,674)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][674]={1,24,1}
link(3771,674)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][674]={10,24,19}
link(4306,674)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][674]={1,24,1}
link(4338,674)
ns.foreverLoot[11203]=ns.foreverLoot[11203] or {}; ns.foreverLoot[11203][674]={1,24,1}
link(11203,674)
add(675,"Venture Co. Foreman",42,42,0,{[1434]={41.36,43.11}})
ns.foreverLoot[4021]=ns.foreverLoot[4021] or {}; ns.foreverLoot[4021][675]={1,3,1}
link(4021,675)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][675]={1,3,1}
link(4338,675)
add(676,"Venture Co. Surveyor",41,42,0,{[1434]={40.9,43.52,41.44,44.37,42.13,45.2}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][676]={1,5,2}
link(4306,676)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][676]={1,5,2}
link(4338,676)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][676]={1,5,1}
link(4599,676)
add(681,"Young Stranglethorn Tiger",30,31,0,{[1434]={30.7,7.7,32.11,9.67,33.25,11.04,33.43,9.82,33.77,12.63,34.54,11.38,34.63,13.93,34.89,16.94,35.2,15.51,35.53,12.49,35.8,11.0,35.94,14.52,36.1,7.2,36.39,13.42,36.95,11.57,38.28,14.54,38.67,13.21,39.0,6.81,39.83,9.85}})
ns.foreverLoot[1686]=ns.foreverLoot[1686] or {}; ns.foreverLoot[1686][681]={11,29,11}
link(1686,681)
ns.foreverLoot[1687]=ns.foreverLoot[1687] or {}; ns.foreverLoot[1687][681]={5,29,5}
link(1687,681)
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][681]={18,28,18}
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][681]={9,28,9}
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][681]={2,29,2}
link(5637,681)
ns.foreverLoot[12202]=ns.foreverLoot[12202] or {}; ns.foreverLoot[12202][681]={19,29,19}
link(12202,681)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][681]={1,28,3}
add(682,"Stranglethorn Tiger",32,33,0,{[1434]={28.2,9.3,28.89,10.18,29.96,8.23,30.02,16.21,30.1,9.6,30.18,13.53,30.22,11.47,30.56,12.39,31.17,16.1,31.24,14.41,35.03,14.58,35.61,10.81,36.41,13.7,38.01,12.8,39.9,9.9,43.5,14.3,44.5,13.75,45.75,14.85,47.1,18.7}})
ns.foreverLoot[1686]=ns.foreverLoot[1686] or {}; ns.foreverLoot[1686][682]={8,19,8}
link(1686,682)
ns.foreverLoot[1687]=ns.foreverLoot[1687] or {}; ns.foreverLoot[1687][682]={3,19,3}
link(1687,682)
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][682]={3,13,3}
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][682]={10,13,10}
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][682]={2,19,2}
link(5637,682)
ns.foreverLoot[12202]=ns.foreverLoot[12202] or {}; ns.foreverLoot[12202][682]={13,19,13}
link(12202,682)
add(683,"Young Panther",30,31,0,{[1434]={34.82,17.11,35.2,15.5,36.1,7.3,36.1,10.4,36.31,13.92,37.85,12.73,37.9,14.5,38.81,13.45,39.0,15.21,40.42,10.26,40.53,12.03,40.78,8.38,41.71,10.45,43.04,12.13}})
ns.foreverLoot[1686]=ns.foreverLoot[1686] or {}; ns.foreverLoot[1686][683]={11,12,11}
link(1686,683)
ns.foreverLoot[1687]=ns.foreverLoot[1687] or {}; ns.foreverLoot[1687][683]={1,12,1}
link(1687,683)
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][683]={9,11,9}
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][683]={2,11,2}
add(684,"Shadowmaw Panther",37,38,0,{[1434]={35.81,34.3,36.23,37.63,36.75,36.18,37.28,45.35,37.68,34.77,38.5,38.5,38.8,32.2,39.93,34.26,39.94,35.73,40.83,38.89,41.12,36.38,41.27,34.8,41.27,41.2,44.95,24.81,45.59,26.53,46.09,27.66,46.3,29.4,46.85,22.45,47.59,27.99,47.6,24.15,47.7,22.3,47.8,20.5,48.7,22.2,49.2,24.85,49.53,25.76,49.54,20.83,49.85,22.25,50.25,24.7,50.3,23.4,50.7,20.4}})
ns.foreverLoot[1686]=ns.foreverLoot[1686] or {}; ns.foreverLoot[1686][684]={5,39,5}
link(1686,684)
ns.foreverLoot[1688]=ns.foreverLoot[1688] or {}; ns.foreverLoot[1688][684]={12,39,12}
link(1688,684)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][684]={10,13,10}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][684]={2,13,2}
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][684]={6,39,6}
link(5637,684)
ns.foreverSkinning[7428]=ns.foreverSkinning[7428] or {}; ns.foreverSkinning[7428][684]={1,13,1}
ns.foreverLoot[7435]=ns.foreverLoot[7435] or {}; ns.foreverLoot[7435][684]={1,39,1}
link(7435,684)
ns.foreverLoot[12022]=ns.foreverLoot[12022] or {}; ns.foreverLoot[12022][684]={1,39,1}
link(12022,684)
add(685,"Stranglethorn Raptor",33,34,0,{[1434]={24.12,15.5,25.46,15.85,26.49,17.34,27.21,15.63,27.88,17.41,28.05,14.9,28.14,16.08,28.2,13.6}})
ns.foreverLoot[1696]=ns.foreverLoot[1696] or {}; ns.foreverLoot[1696][685]={8,28,8}
link(1696,685)
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][685]={4,22,4}
ns.foreverLoot[3685]=ns.foreverLoot[3685] or {}; ns.foreverLoot[3685][685]={11,28,11}
link(3685,685)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][685]={16,22,16}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][685]={1,22,1}
ns.foreverLoot[4461]=ns.foreverLoot[4461] or {}; ns.foreverLoot[4461][685]={8,28,8}
link(4461,685)
ns.foreverLoot[4586]=ns.foreverLoot[4586] or {}; ns.foreverLoot[4586][685]={4,28,4}
link(4586,685)
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][685]={2,28,2}
link(5637,685)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][685]={3,28,3}
link(8146,685)
ns.foreverLoot[12184]=ns.foreverLoot[12184] or {}; ns.foreverLoot[12184][685]={12,28,12}
link(12184,685)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][685]={1,22,2}
add(686,"Lashtail Raptor",35,36,0,{[1434]={30.24,22.34,30.39,23.87,30.45,24.91,31.54,24.13,31.84,21.3,32.02,27.24,32.16,22.2,32.37,25.15,32.62,23.76,32.75,21.65,33.42,25.06,33.5,26.8,34.24,25.68,35.21,26.4,36.08,27.16,36.69,24.79,37.2,24.2,37.5,23.0,37.92,19.45,38.15,20.85,39.2,19.1,39.45,22.05}})
ns.foreverLoot[1696]=ns.foreverLoot[1696] or {}; ns.foreverLoot[1696][686]={15,73,15}
link(1696,686)
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][686]={14,41,14}
ns.foreverLoot[3685]=ns.foreverLoot[3685] or {}; ns.foreverLoot[3685][686]={39,73,39}
link(3685,686)
ns.foreverSkinning[4232]=ns.foreverSkinning[4232] or {}; ns.foreverSkinning[4232][686]={5,41,5}
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][686]={22,41,22}
ns.foreverLoot[4461]=ns.foreverLoot[4461] or {}; ns.foreverLoot[4461][686]={31,73,31}
link(4461,686)
ns.foreverLoot[4586]=ns.foreverLoot[4586] or {}; ns.foreverLoot[4586][686]={6,73,6}
link(4586,686)
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][686]={2,73,2}
link(5637,686)
ns.foreverLoot[6417]=ns.foreverLoot[6417] or {}; ns.foreverLoot[6417][686]={1,73,1}
link(6417,686)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][686]={1,73,1}
link(8146,686)
ns.foreverLoot[12184]=ns.foreverLoot[12184] or {}; ns.foreverLoot[12184][686]={30,73,30}
link(12184,686)
add(687,"Jungle Stalker",40,41,0,{[1434]={26.34,49.96,26.63,48.82,27.52,43.5,27.61,47.53,27.75,50.64,28.67,42.7,28.75,46.3,30.61,42.09,30.77,43.38,31.92,41.43,31.95,39.43,32.56,40.48,32.68,36.41,32.73,38.1,33.19,39.07,33.46,37.11,34.4,40.4,34.6,38.8}})
ns.foreverLoot[4461]=ns.foreverLoot[4461] or {}; ns.foreverLoot[4461][687]={22,47,22}
link(4461,687)
ns.foreverLoot[4586]=ns.foreverLoot[4586] or {}; ns.foreverLoot[4586][687]={10,47,10}
link(4586,687)
ns.foreverLoot[4587]=ns.foreverLoot[4587] or {}; ns.foreverLoot[4587][687]={7,47,7}
link(4587,687)
ns.foreverLoot[4734]=ns.foreverLoot[4734] or {}; ns.foreverLoot[4734][687]={1,47,1}
link(4734,687)
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][687]={2,47,2}
link(5637,687)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][687]={2,47,2}
link(8146,687)
ns.foreverLoot[9287]=ns.foreverLoot[9287] or {}; ns.foreverLoot[9287][687]={1,47,1}
link(9287,687)
ns.foreverLoot[12184]=ns.foreverLoot[12184] or {}; ns.foreverLoot[12184][687]={28,47,28}
link(12184,687)
ns.foreverLoot[213545]=ns.foreverLoot[213545] or {}; ns.foreverLoot[213545][687]={1,47,1}
link(213545,687)
add(688,"Stone Maw Basilisk",31,32,0,{[1434]={33.9,6.37,35.17,6.98,35.7,6.9,36.5,8.3}})
ns.foreverLoot[1701]=ns.foreverLoot[1701] or {}; ns.foreverLoot[1701][688]={3,10,3}
link(1701,688)
ns.foreverLoot[1702]=ns.foreverLoot[1702] or {}; ns.foreverLoot[1702][688]={3,10,3}
link(1702,688)
ns.foreverLoot[11386]=ns.foreverLoot[11386] or {}; ns.foreverLoot[11386][688]={1,10,1}
link(11386,688)
ns.foreverLoot[248689]=ns.foreverLoot[248689] or {}; ns.foreverLoot[248689][688]={1,10,1}
link(248689,688)
add(689,"Crystal Spine Basilisk",34,35,0,{[1434]={23.3,17.31,24.04,17.06,24.55,18.3,25.0,17.16,25.85,18.03,26.86,18.82}})
ns.foreverLoot[1701]=ns.foreverLoot[1701] or {}; ns.foreverLoot[1701][689]={17,59,17}
link(1701,689)
ns.foreverLoot[1702]=ns.foreverLoot[1702] or {}; ns.foreverLoot[1702][689]={21,59,21}
link(1702,689)
ns.foreverLoot[1703]=ns.foreverLoot[1703] or {}; ns.foreverLoot[1703][689]={9,59,9}
link(1703,689)
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][689]={21,45,21}
ns.foreverLoot[4093]=ns.foreverLoot[4093] or {}; ns.foreverLoot[4093][689]={8,59,8}
link(4093,689)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][689]={23,45,23}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][689]={1,45,1}
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][689]={1,59,1}
link(5637,689)
ns.foreverLoot[11386]=ns.foreverLoot[11386] or {}; ns.foreverLoot[11386][689]={6,59,6}
link(11386,689)
ns.foreverLoot[213544]=ns.foreverLoot[213544] or {}; ns.foreverLoot[213544][689]={1,59,1}
link(213544,689)
add(690,"Cold Eye Basilisk",39,40,0,{[1434]={35.0,38.8,36.1,40.1,36.2,41.9,37.2,40.3,38.2,40.4}})
ns.foreverLoot[1701]=ns.foreverLoot[1701] or {}; ns.foreverLoot[1701][690]={2,5,2}
link(1701,690)
ns.foreverLoot[1702]=ns.foreverLoot[1702] or {}; ns.foreverLoot[1702][690]={1,5,1}
link(1702,690)
ns.foreverLoot[11386]=ns.foreverLoot[11386] or {}; ns.foreverLoot[11386][690]={2,5,2}
link(11386,690)
add(694,"Bloodscalp Axe Thrower",33,34,0,{[1434]={28.28,19.11,29.09,20.01,29.57,21.53,30.26,16.73,30.56,19.11,30.57,18.21,33.2,13.63,33.4,17.0,33.45,15.73,34.3,14.72,34.6,16.03}})
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][694]={2,24,2}
link(1710,694)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][694]={2,24,3}
link(2592,694)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][694]={1,24,1}
link(3771,694)
ns.foreverLoot[3803]=ns.foreverLoot[3803] or {}; ns.foreverLoot[3803][694]={1,24,1}
link(3803,694)
ns.foreverLoot[3811]=ns.foreverLoot[3811] or {}; ns.foreverLoot[3811][694]={1,24,1}
link(3811,694)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][694]={11,24,18}
link(4306,694)
ns.foreverLoot[7418]=ns.foreverLoot[7418] or {}; ns.foreverLoot[7418][694]={1,24,1}
link(7418,694)
ns.foreverLoot[248710]=ns.foreverLoot[248710] or {}; ns.foreverLoot[248710][694]={1,24,1}
link(248710,694)
add(696,"Skullsplitter Axe Thrower",39,40,0,{[1434]={42.15,35.04,42.19,36.25,43.16,34.24,43.42,37.38,43.76,39.29,45.49,41.48,46.13,32.36,46.64,33.57,47.1,41.81,47.37,40.12,47.69,38.98,48.3,41.64}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][696]={8,28,8}
link(1520,696)
ns.foreverLoot[3787]=ns.foreverLoot[3787] or {}; ns.foreverLoot[3787][696]={1,28,1}
link(3787,696)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][696]={4,28,9}
link(4306,696)
ns.foreverLoot[8151]=ns.foreverLoot[8151] or {}; ns.foreverLoot[8151][696]={1,28,1}
link(8151,696)
ns.foreverLoot[8153]=ns.foreverLoot[8153] or {}; ns.foreverLoot[8153][696]={1,28,2}
link(8153,696)
add(697,"Bloodscalp Shaman",33,34,0,{[1434]={28.86,20.24,29.32,21.28,30.31,16.59,30.44,19.01,30.6,17.93,33.51,15.55,33.52,13.84,34.29,14.45,34.38,16.2}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][697]={1,37,1}
link(1520,697)
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][697]={2,37,2}
link(1708,697)
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][697]={3,37,3}
link(1710,697)
ns.foreverLoot[1998]=ns.foreverLoot[1998] or {}; ns.foreverLoot[1998][697]={1,37,1}
link(1998,697)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][697]={1,37,1}
link(2592,697)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][697]={2,37,2}
link(3771,697)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][697]={11,37,16}
link(4306,697)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][697]={2,37,2}
link(4338,697)
add(699,"Bloodscalp Beastmaster",34,35,0,{[1434]={22.53,8.25,22.8,10.21,22.9,11.3,24.3,14.4,25.4,13.7,25.49,9.01,26.6,13.2,27.63,11.29}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][699]={1,11,1}
link(2592,699)
ns.foreverLoot[3786]=ns.foreverLoot[3786] or {}; ns.foreverLoot[3786][699]={1,11,1}
link(3786,699)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][699]={3,11,5}
link(4306,699)
add(701,"Bloodscalp Mystic",34,35,0,{[1434]={22.57,12.12,23.0,10.9,23.34,13.06,23.99,12.81,24.11,11.73,24.93,13.47,24.96,11.21,25.44,9.88,25.45,11.99,25.94,11.22,25.95,8.41,26.2,12.8,27.38,11.23}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][701]={1,49,1}
link(1708,701)
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][701]={1,49,1}
link(1710,701)
ns.foreverLoot[1725]=ns.foreverLoot[1725] or {}; ns.foreverLoot[1725][701]={1,49,1}
link(1725,701)
ns.foreverLoot[1997]=ns.foreverLoot[1997] or {}; ns.foreverLoot[1997][701]={1,49,1}
link(1997,701)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][701]={1,49,2}
link(2592,701)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][701]={1,49,1}
link(3771,701)
ns.foreverLoot[3784]=ns.foreverLoot[3784] or {}; ns.foreverLoot[3784][701]={1,49,1}
link(3784,701)
ns.foreverLoot[3785]=ns.foreverLoot[3785] or {}; ns.foreverLoot[3785][701]={1,49,1}
link(3785,701)
ns.foreverLoot[3799]=ns.foreverLoot[3799] or {}; ns.foreverLoot[3799][701]={1,49,1}
link(3799,701)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][701]={12,49,19}
link(4306,701)
ns.foreverLoot[9866]=ns.foreverLoot[9866] or {}; ns.foreverLoot[9866][701]={1,49,1}
link(9866,701)
ns.foreverLoot[213544]=ns.foreverLoot[213544] or {}; ns.foreverLoot[213544][701]={1,49,1}
link(213544,701)
ns.foreverLoot[248690]=ns.foreverLoot[248690] or {}; ns.foreverLoot[248690][701]={1,49,1}
link(248690,701)
ns.foreverLoot[248692]=ns.foreverLoot[248692] or {}; ns.foreverLoot[248692][701]={1,49,1}
link(248692,701)
ns.foreverLoot[254018]=ns.foreverLoot[254018] or {}; ns.foreverLoot[254018][701]={1,49,1}
link(254018,701)
add(702,"Bloodscalp Scavenger",33,34,0,{[1434]={31.41,12.52,31.42,14.12,32.45,13.45,32.72,12.37,33.16,13.78}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][702]={6,57,6}
link(1520,702)
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][702]={3,57,3}
link(1708,702)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][702]={2,57,4}
link(2592,702)
ns.foreverLoot[3385]=ns.foreverLoot[3385] or {}; ns.foreverLoot[3385][702]={2,57,2}
link(3385,702)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][702]={1,57,1}
link(3771,702)
ns.foreverLoot[3785]=ns.foreverLoot[3785] or {}; ns.foreverLoot[3785][702]={1,57,1}
link(3785,702)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][702]={15,57,24}
link(4306,702)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][702]={1,57,1}
link(4338,702)
ns.foreverLoot[9845]=ns.foreverLoot[9845] or {}; ns.foreverLoot[9845][702]={1,57,1}
link(9845,702)
add(705,"Ragged Young Wolf",1,1,0,{[1426]={23.9,78.16,25.7,77.96,26.74,75.15,27.02,70.82,28.01,74.74,28.18,70.9,28.56,72.25,28.58,73.46,29.68,75.03}})
ns.foreverLoot[1367]=ns.foreverLoot[1367] or {}; ns.foreverLoot[1367][705]={1,11,1}
link(1367,705)
ns.foreverLoot[1377]=ns.foreverLoot[1377] or {}; ns.foreverLoot[1377][705]={1,11,1}
link(1377,705)
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][705]={5,11,5}
link(4865,705)
ns.foreverLoot[7073]=ns.foreverLoot[7073] or {}; ns.foreverLoot[7073][705]={4,11,4}
link(7073,705)
ns.foreverLoot[7074]=ns.foreverLoot[7074] or {}; ns.foreverLoot[7074][705]={3,11,3}
link(7074,705)
add(706,"Frostmane Troll Whelp",3,4,0,{[1426]={20.68,77.43,21.05,76.24,22.35,78.4,22.78,79.8,23.36,78.61,25.77,78.05,25.93,79.74,26.94,79.1,27.53,80.86,28.33,79.76}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][706]={2,24,2}
link(117,706)
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][706]={4,24,4}
link(159,706)
ns.foreverLoot[1367]=ns.foreverLoot[1367] or {}; ns.foreverLoot[1367][706]={2,24,2}
link(1367,706)
ns.foreverLoot[1368]=ns.foreverLoot[1368] or {}; ns.foreverLoot[1368][706]={1,24,1}
link(1368,706)
ns.foreverLoot[1372]=ns.foreverLoot[1372] or {}; ns.foreverLoot[1372][706]={1,24,1}
link(1372,706)
ns.foreverLoot[1374]=ns.foreverLoot[1374] or {}; ns.foreverLoot[1374][706]={1,24,1}
link(1374,706)
ns.foreverLoot[2210]=ns.foreverLoot[2210] or {}; ns.foreverLoot[2210][706]={1,24,1}
link(2210,706)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][706]={5,24,5}
link(2589,706)
ns.foreverLoot[2649]=ns.foreverLoot[2649] or {}; ns.foreverLoot[2649][706]={1,24,1}
link(2649,706)
ns.foreverLoot[2650]=ns.foreverLoot[2650] or {}; ns.foreverLoot[2650][706]={1,24,1}
link(2650,706)
ns.foreverLoot[3363]=ns.foreverLoot[3363] or {}; ns.foreverLoot[3363][706]={1,24,1}
link(3363,706)
add(707,"Rockjaw Trogg",1,2,0,{[1426]={28.86,77.21,29.92,75.09}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][707]={1,6,1}
link(159,707)
ns.foreverLoot[1377]=ns.foreverLoot[1377] or {}; ns.foreverLoot[1377][707]={1,6,1}
link(1377,707)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][707]={2,6,2}
link(2589,707)
ns.foreverLoot[3365]=ns.foreverLoot[3365] or {}; ns.foreverLoot[3365][707]={1,6,1}
link(3365,707)
add(708,"Small Crag Boar",3,3,0,{[1426]={19.98,74.32,20.02,76.11,20.54,72.09,21.87,78.09,23.29,77.8,23.8,72.7,24.34,76.1,25.13,71.48,26.17,71.04,27.66,71.13}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][708]={1,14,1}
link(117,708)
ns.foreverLoot[1364]=ns.foreverLoot[1364] or {}; ns.foreverLoot[1364][708]={1,14,1}
link(1364,708)
ns.foreverLoot[1370]=ns.foreverLoot[1370] or {}; ns.foreverLoot[1370][708]={1,14,1}
link(1370,708)
ns.foreverLoot[1376]=ns.foreverLoot[1376] or {}; ns.foreverLoot[1376][708]={1,14,1}
link(1376,708)
ns.foreverLoot[1377]=ns.foreverLoot[1377] or {}; ns.foreverLoot[1377][708]={1,14,1}
link(1377,708)
ns.foreverLoot[2210]=ns.foreverLoot[2210] or {}; ns.foreverLoot[2210][708]={1,14,1}
link(2210,708)
ns.foreverLoot[3363]=ns.foreverLoot[3363] or {}; ns.foreverLoot[3363][708]={1,14,1}
link(3363,708)
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][708]={8,14,8}
link(4865,708)
ns.foreverLoot[7098]=ns.foreverLoot[7098] or {}; ns.foreverLoot[7098][708]={6,14,6}
link(7098,708)
add(709,"Mosh'Ogg Warmonger",41,42,1,{[1434]={46.58,24.56,48.64,29.95,48.69,28.58,49.7,31.68,49.71,29.39,50.05,27.46,50.5,26.35}})
ns.foreverLoot[1986]=ns.foreverLoot[1986] or {}; ns.foreverLoot[1986][709]={2,10,2}
link(1986,709)
ns.foreverLoot[3940]=ns.foreverLoot[3940] or {}; ns.foreverLoot[3940][709]={2,10,2}
link(3940,709)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][709]={2,10,4}
link(4338,709)
add(712,"Redridge Thrasher",14,15,0,{[1433]={11.68,63.56,11.95,65.48}})
ns.foreverLoot[1212]=ns.foreverLoot[1212] or {}; ns.foreverLoot[1212][712]={1,8,1}
link(1212,712)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][712]={1,8,1}
link(2592,712)
ns.foreverLoot[6546]=ns.foreverLoot[6546] or {}; ns.foreverLoot[6546][712]={1,8,1}
link(6546,712)
ns.foreverLoot[15210]=ns.foreverLoot[15210] or {}; ns.foreverLoot[15210][712]={1,8,1}
link(15210,712)
add(721,"Rabbit",1,1,0,{[1426]={28.63,73.58,30.2,44.52,81.51,54.77},[1429]={38.09,58.9,47.03,47.22,48.15,42.87},[1433]={21.83,65.83},[1442]={66.9,85.8,72.69,94.63,79.7,95.6},[1450]={51.45,37.97,58.47,71.79},[2548]={29.5,59.9,32.53,62.77,39.59,62.55,49.95,39.98}})
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][721]={2,2,2}
add(724,"Burly Rockjaw Trogg",2,2,0,{[1426]={19.84,75.73,23.41,76.2,24.3,73.66,26.76,73.78,27.37,71.44,28.7,77.51,29.52,74.88}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][724]={1,9,1}
link(117,724)
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][724]={1,9,1}
link(159,724)
ns.foreverLoot[1366]=ns.foreverLoot[1366] or {}; ns.foreverLoot[1366][724]={1,9,1}
link(1366,724)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][724]={4,9,4}
link(2589,724)
ns.foreverLoot[2649]=ns.foreverLoot[2649] or {}; ns.foreverLoot[2649][724]={1,9,1}
link(2649,724)
add(728,"Bhag'thera",40,40,1,{[1434]={46.88,28.08,48.84,19.98,50.1,24.1}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][728]={1,2,1}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][728]={1,2,1}
add(729,"Sin'Dall",37,37,0,{[1434]={32.3,17.35}})
ns.foreverLoot[1688]=ns.foreverLoot[1688] or {}; ns.foreverLoot[1688][729]={1,3,1}
link(1688,729)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][729]={2,2,2}
ns.foreverLoot[12202]=ns.foreverLoot[12202] or {}; ns.foreverLoot[12202][729]={1,3,1}
link(12202,729)
add(732,"Murloc Lurker",9,10,0,{[1429]={76.62,82.29,77.78,82.97,78.01,85.14,78.92,58.93,79.86,54.74,79.87,53.68}})
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][732]={1,11,1}
link(118,732)
ns.foreverLoot[779]=ns.foreverLoot[779] or {}; ns.foreverLoot[779][732]={4,11,4}
link(779,732)
ns.foreverLoot[2212]=ns.foreverLoot[2212] or {}; ns.foreverLoot[2212][732]={1,11,1}
link(2212,732)
ns.foreverLoot[2646]=ns.foreverLoot[2646] or {}; ns.foreverLoot[2646][732]={1,11,1}
link(2646,732)
ns.foreverLoot[6303]=ns.foreverLoot[6303] or {}; ns.foreverLoot[6303][732]={2,11,4}
link(6303,732)
add(735,"Murloc Streamrunner",6,7,0,{[1429]={50.3,62.64,51.19,64.81,51.56,65.97,52.43,64.7,53.73,63.46,56.23,63.68,57.16,67.92,57.27,61.6}})
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][735]={2,26,2}
link(118,735)
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][735]={1,26,1}
link(159,735)
ns.foreverLoot[779]=ns.foreverLoot[779] or {}; ns.foreverLoot[779][735]={4,26,4}
link(779,735)
ns.foreverLoot[1411]=ns.foreverLoot[1411] or {}; ns.foreverLoot[1411][735]={1,26,1}
link(1411,735)
ns.foreverLoot[1416]=ns.foreverLoot[1416] or {}; ns.foreverLoot[1416][735]={1,26,1}
link(1416,735)
ns.foreverLoot[1417]=ns.foreverLoot[1417] or {}; ns.foreverLoot[1417][735]={1,26,1}
link(1417,735)
ns.foreverLoot[2774]=ns.foreverLoot[2774] or {}; ns.foreverLoot[2774][735]={1,26,1}
link(2774,735)
ns.foreverLoot[6303]=ns.foreverLoot[6303] or {}; ns.foreverLoot[6303][735]={2,26,4}
link(6303,735)
add(736,"Panther",32,43,0,{[1434]={28.43,11.82,28.43,16.48,28.49,9.24,28.8,13.0,29.13,14.67,29.51,15.46,29.8,7.9,30.26,9.52,30.3,16.9,30.58,15.32,30.75,14.05,30.9,11.3,31.11,12.76,31.5,14.0,37.58,35.97,38.6,35.7}})
ns.foreverLoot[1686]=ns.foreverLoot[1686] or {}; ns.foreverLoot[1686][736]={12,13,12}
link(1686,736)
ns.foreverLoot[1687]=ns.foreverLoot[1687] or {}; ns.foreverLoot[1687][736]={1,13,1}
link(1687,736)
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][736]={4,14,4}
ns.foreverSkinning[4232]=ns.foreverSkinning[4232] or {}; ns.foreverSkinning[4232][736]={1,14,1}
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][736]={8,14,8}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][736]={1,14,1}
add(743,"Wyrmkin Dreamwalker",42,43,0,{[1435]={61.3,50.56}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][743]={1,2,2}
ns.foreverSkinning[15412]=ns.foreverSkinning[15412] or {}; ns.foreverSkinning[15412][743]={1,2,1}
add(745,"Scalebane Captain",43,44,0,{[1435]={60.81,43.06,64.03,44.0}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][745]={1,1,2}
add(746,"Ancien draconien",45,45,0,{[1435]={77.86,54.58}})
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][746]={1,1,3}
add(750,"Marsh Inkspewer",42,43,0,{[1435]={85.27,86.96,85.77,83.92,86.54,80.44,86.78,78.94,87.73,76.39,91.01,70.96,91.12,69.53,94.05,59.85,95.22,55.12,95.52,47.96}})
ns.foreverLoot[3968]=ns.foreverLoot[3968] or {}; ns.foreverLoot[3968][750]={1,6,1}
link(3968,750)
ns.foreverLoot[4000]=ns.foreverLoot[4000] or {}; ns.foreverLoot[4000][750]={1,6,1}
link(4000,750)
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][750]={3,6,3}
link(7973,750)
ns.foreverLoot[213546]=ns.foreverLoot[213546] or {}; ns.foreverLoot[213546][750]={1,6,1}
link(213546,750)
add(751,"Marsh Flesheater",43,44,0,{[1435]={88.98,74.9,91.19,69.67,93.37,29.59,94.23,20.88,94.32,50.03,94.4,69.57,94.46,53.31,94.69,25.28,95.76,27.54,97.11,30.26}})
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][751]={2,2,2}
link(7973,751)
add(760,"Lost One Muckdweller",36,37,0,{[1435]={63.57,21.45,64.32,25.96,64.69,17.74,66.62,18.12,67.57,21.31}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][760]={2,5,4}
link(4306,760)
ns.foreverLoot[15322]=ns.foreverLoot[15322] or {}; ns.foreverLoot[15322][760]={1,5,1}
link(15322,760)
ns.foreverLoot[255728]=ns.foreverLoot[255728] or {}; ns.foreverLoot[255728][760]={2,5,2}
link(255728,760)
add(772,"Stranglethorn Tigress",37,38,0,{[1434]={35.91,34.15,36.42,37.29,37.39,35.48,37.6,33.26,38.72,38.99,38.9,35.3,39.2,33.5,39.51,42.57,39.66,38.63,39.97,36.67,39.99,31.27,40.78,34.02,40.8,38.6,45.12,25.49,46.13,26.35,46.29,27.9,46.63,21.92,46.65,30.12,46.85,23.22,47.26,29.04,48.0,21.5,48.12,23.33,48.34,27.74,48.5,20.5,49.78,20.93}})
ns.foreverLoot[1465]=ns.foreverLoot[1465] or {}; ns.foreverLoot[1465][772]={1,32,1}
link(1465,772)
ns.foreverLoot[1686]=ns.foreverLoot[1686] or {}; ns.foreverLoot[1686][772]={6,32,6}
link(1686,772)
ns.foreverLoot[1688]=ns.foreverLoot[1688] or {}; ns.foreverLoot[1688][772]={13,32,13}
link(1688,772)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][772]={26,33,26}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][772]={2,33,2}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][772]={4,33,4}
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][772]={5,32,5}
link(5637,772)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][772]={1,32,1}
link(8146,772)
ns.foreverLoot[9877]=ns.foreverLoot[9877] or {}; ns.foreverLoot[9877][772]={2,32,2}
link(9877,772)
ns.foreverLoot[12202]=ns.foreverLoot[12202] or {}; ns.foreverLoot[12202][772]={16,32,16}
link(12202,772)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][772]={1,33,3}
add(780,"Skullsplitter Mystic",39,40,0,{[1434]={42.28,36.33,42.81,33.29,43.89,35.61,44.5,40.23,45.0,34.1,45.57,41.25,46.25,32.24,46.53,30.7,47.49,39.88,47.55,41.17,49.5,38.0}})
ns.foreverLoot[1477]=ns.foreverLoot[1477] or {}; ns.foreverLoot[1477][780]={1,20,1}
link(1477,780)
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][780]={3,20,3}
link(1520,780)
ns.foreverLoot[3812]=ns.foreverLoot[3812] or {}; ns.foreverLoot[3812][780]={1,20,1}
link(3812,780)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][780]={5,20,11}
link(4306,780)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][780]={2,20,2}
link(4338,780)
ns.foreverLoot[8153]=ns.foreverLoot[8153] or {}; ns.foreverLoot[8153][780]={1,20,3}
link(8153,780)
ns.foreverLoot[11973]=ns.foreverLoot[11973] or {}; ns.foreverLoot[11973][780]={1,20,1}
link(11973,780)
ns.foreverLoot[13020]=ns.foreverLoot[13020] or {}; ns.foreverLoot[13020][780]={1,20,1}
link(13020,780)
add(781,"Skullsplitter Headhunter",43,44,0,{[1434]={46.19,44.76,47.31,43.66,47.4,42.13}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][781]={6,14,6}
link(1520,781)
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][781]={2,14,2}
link(1645,781)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][781]={1,14,2}
link(4306,781)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][781]={5,14,5}
link(4338,781)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][781]={2,14,2}
link(6149,781)
ns.foreverLoot[8151]=ns.foreverLoot[8151] or {}; ns.foreverLoot[8151][781]={3,14,3}
link(8151,781)
ns.foreverLoot[8387]=ns.foreverLoot[8387] or {}; ns.foreverLoot[8387][781]={1,14,1}
link(8387,781)
add(782,"Skullsplitter Scout",41,42,0,{[1434]={43.83,39.47,44.66,41.11,45.0,42.83,45.44,41.94,45.66,43.94,46.05,40.83,46.87,43.63}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][782]={7,19,7}
link(1520,782)
ns.foreverLoot[4019]=ns.foreverLoot[4019] or {}; ns.foreverLoot[4019][782]={1,19,1}
link(4019,782)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][782]={2,19,3}
link(4306,782)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][782]={4,19,5}
link(4338,782)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][782]={1,19,1}
link(6149,782)
add(784,"Skullsplitter Beastmaster",41,42,0,{[1434]={44.51,41.48,45.86,42.86}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][784]={2,6,2}
link(1520,784)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][784]={1,6,1}
link(4599,784)
ns.foreverLoot[8153]=ns.foreverLoot[8153] or {}; ns.foreverLoot[8153][784]={1,6,1}
link(8153,784)
add(822,"Young Forest Bear",8,9,0,{[1429]={20.83,74.79,25.4,91.18,41.92,67.21,42.52,89.89,43.9,79.78,62.6,79.94,63.35,65.57,64.99,79.25,69.26,64.33,73.41,81.25,76.62,77.42,77.89,79.29,78.39,61.05,78.44,62.67,80.1,76.4,81.68,59.02,87.34,69.1,87.36,70.77,88.86,75.36}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][822]={4,7,4}
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][822]={3,7,3}
ns.foreverLoot[2960]=ns.foreverLoot[2960] or {}; ns.foreverLoot[2960][822]={1,16,1}
link(2960,822)
ns.foreverLoot[3169]=ns.foreverLoot[3169] or {}; ns.foreverLoot[3169][822]={3,16,3}
link(3169,822)
ns.foreverLoot[3170]=ns.foreverLoot[3170] or {}; ns.foreverLoot[3170][822]={3,16,3}
link(3170,822)
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][822]={1,16,1}
link(4865,822)
ns.foreverLoot[7073]=ns.foreverLoot[7073] or {}; ns.foreverLoot[7073][822]={10,16,10}
link(7073,822)
ns.foreverLoot[7074]=ns.foreverLoot[7074] or {}; ns.foreverLoot[7074][822]={5,16,5}
link(7074,822)
add(824,"Defias Digger",15,16,0,{[1415]={41.1,79.43}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][824]={1,6,1}
link(2589,824)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][824]={1,6,2}
link(2592,824)
add(833,"Coyote Packleader",11,11,0,{[1436]={40.69,17.48,46.12,21.87}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][833]={2,2,2}
ns.foreverLoot[2961]=ns.foreverLoot[2961] or {}; ns.foreverLoot[2961][833]={1,1,1}
link(2961,833)
add(834,"Coyote",10,11,0,{[1436]={40.69,17.48,46.12,21.87,46.37,28.68,50.31,44.55}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][834]={3,4,3}
ns.foreverLoot[2673]=ns.foreverLoot[2673] or {}; ns.foreverLoot[2673][834]={1,4,1}
link(2673,834)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][834]={1,4,1}
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][834]={1,4,1}
link(3299,834)
ns.foreverLoot[3300]=ns.foreverLoot[3300] or {}; ns.foreverLoot[3300][834]={2,4,2}
link(3300,834)
ns.foreverLoot[6509]=ns.foreverLoot[6509] or {}; ns.foreverLoot[6509][834]={1,4,1}
link(6509,834)
add(854,"Young Jungle Stalker",36,37,0,{[1434]={31.48,43.18,32.2,41.7}})
ns.foreverLoot[3685]=ns.foreverLoot[3685] or {}; ns.foreverLoot[3685][854]={1,1,1}
link(3685,854)
ns.foreverLoot[248693]=ns.foreverLoot[248693] or {}; ns.foreverLoot[248693][854]={1,1,1}
link(248693,854)
add(856,"Young Lashtail Raptor",33,34,0,{[1434]={30.6,23.78,31.0,23.1}})
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][856]={2,3,2}
ns.foreverLoot[3685]=ns.foreverLoot[3685] or {}; ns.foreverLoot[3685][856]={1,1,1}
link(3685,856)
ns.foreverSkinning[4232]=ns.foreverSkinning[4232] or {}; ns.foreverSkinning[4232][856]={1,3,1}
add(871,"Saltscale Warrior",35,36,1,{[1434]={23.7,26.0}})
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][871]={1,1,1}
link(17057,871)
ns.foreverLoot[17058]=ns.foreverLoot[17058] or {}; ns.foreverLoot[17058][871]={1,1,1}
link(17058,871)
add(879,"Chasseur Selécaille",35,36,1,{[1434]={23.3,28.2}})
ns.foreverLoot[17058]=ns.foreverLoot[17058] or {}; ns.foreverLoot[17058][879]={1,1,1}
link(17058,879)
add(880,"Erlan Drudgemoor",8,8,0,{[1429]={70.75,80.6}})
ns.foreverLoot[1427]=ns.foreverLoot[1427] or {}; ns.foreverLoot[1427][880]={1,1,1}
link(1427,880)
add(881,"Surena Caledon",9,9,0,{[1429]={70.68,80.71}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][881]={1,1,1}
link(2589,881)
ns.foreverLoot[6514]=ns.foreverLoot[6514] or {}; ns.foreverLoot[6514][881]={1,1,1}
link(6514,881)
add(883,"Deer",5,5,0,{[1416]={80.26,38.68},[1429]={36.61,56.26,40.54,62.23},[1440]={66.9,50.9},[1450]={35.21,63.39,41.6,33.4,44.23,52.37,51.66,38.83,52.24,40.52,54.63,32.2,56.27,32.41},[2482]={10.85,48.52,14.78,55.63,21.34,70.49,24.58,77.15,30.59,74.12,71.49,80.97,71.6,78.91,78.75,69.37}})
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][883]={1,1,1}
add(905,"Sharptooth Frenzy",31,32,0,{[1434]={35.38,9.11,39.42,29.58,39.68,25.76,40.5,15.3,41.0,17.2}})
ns.foreverLoot[4860]=ns.foreverLoot[4860] or {}; ns.foreverLoot[4860][905]={2,3,2}
link(4860,905)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][905]={2,3,2}
link(17057,905)
ns.foreverSkinning[17057]=ns.foreverSkinning[17057] or {}; ns.foreverSkinning[17057][905]={2,2,2}
add(909,"Defias Night Blade",25,26,0,{[1431]={47.67,74.88,49.24,75.41,50.97,77.87}})
ns.foreverLoot[929]=ns.foreverLoot[929] or {}; ns.foreverLoot[929][909]={1,10,1}
link(929,909)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][909]={1,10,1}
link(2589,909)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][909]={5,10,7}
link(2592,909)
ns.foreverLoot[7997]=ns.foreverLoot[7997] or {}; ns.foreverLoot[7997][909]={1,10,1}
link(7997,909)
add(923,"Young Black Ravager",23,24,0,{[1431]={25.43,64.82,25.88,66.39,27.08,70.34,27.31,63.95,28.38,66.05,30.29,62.29,38.45,65.53,42.95,70.99,47.33,73.55,48.61,66.25}})
ns.foreverLoot[1015]=ns.foreverLoot[1015] or {}; ns.foreverLoot[1015][923]={4,9,4}
link(1015,923)
ns.foreverLoot[3301]=ns.foreverLoot[3301] or {}; ns.foreverLoot[3301][923]={3,9,3}
link(3301,923)
ns.foreverLoot[3402]=ns.foreverLoot[3402] or {}; ns.foreverLoot[3402][923]={1,9,1}
link(3402,923)
ns.foreverLoot[4709]=ns.foreverLoot[4709] or {}; ns.foreverLoot[4709][923]={1,9,1}
link(4709,923)
ns.foreverLoot[211853]=ns.foreverLoot[211853] or {}; ns.foreverLoot[211853][923]={1,9,1}
link(211853,923)
add(930,"Black Widow Hatchling",24,25,0,{[1431]={31.03,58.69,33.71,57.8,34.28,58.86,80.69,62.62}})
ns.foreverLoot[878]=ns.foreverLoot[878] or {}; ns.foreverLoot[878][930]={2,6,2}
link(878,930)
ns.foreverLoot[1081]=ns.foreverLoot[1081] or {}; ns.foreverLoot[1081][930]={2,6,2}
link(1081,930)
ns.foreverLoot[1288]=ns.foreverLoot[1288] or {}; ns.foreverLoot[1288][930]={1,6,1}
link(1288,930)
ns.foreverLoot[2251]=ns.foreverLoot[2251] or {}; ns.foreverLoot[2251][930]={2,6,2}
link(2251,930)
ns.foreverLoot[3174]=ns.foreverLoot[3174] or {}; ns.foreverLoot[3174][930]={4,6,4}
link(3174,930)
add(948,"Rotted One",25,26,0,{[1431]={25.26,37.95,25.27,33.67,25.88,36.81}})
ns.foreverLoot[887]=ns.foreverLoot[887] or {}; ns.foreverLoot[887][948]={1,6,1}
link(887,948)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][948]={2,6,2}
link(2592,948)
ns.foreverLoot[4606]=ns.foreverLoot[4606] or {}; ns.foreverLoot[4606][948]={1,6,1}
link(4606,948)
add(1007,"Mosshide Gnoll",20,21,0,{[1437]={57.65,71.85,59.53,72.54}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][1007]={1,2,1}
link(2592,1007)
add(1008,"Mosshide Mongrel",21,22,0,{[1437]={60.59,72.98}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][1008]={2,3,4}
link(2592,1008)
add(1010,"Mosshide Fenrunner",22,23,0,{[1437]={62.06,58.21}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1010]={1,1,2}
link(2589,1010)
add(1038,"Veilleur des ombres Dragonmaw",28,29,0,{[1437]={49.7,46.2}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][1038]={1,1,2}
link(4306,1038)
add(1059,"Ana'thek the Cruel",45,45,0,{[1434]={44.56,44.35}})
ns.foreverLoot[4024]=ns.foreverLoot[4024] or {}; ns.foreverLoot[4024][1059]={1,2,1}
link(4024,1059)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][1059]={1,2,2}
link(4338,1059)
add(1060,"Mogh the Undying",44,44,1,{[1434]={47.61,44.24}})
ns.foreverLoot[8152]=ns.foreverLoot[8152] or {}; ns.foreverLoot[8152][1060]={1,1,1}
link(8152,1060)
add(1061,"Gan'zulah",41,41,0,{[1434]={23.5,8.92}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][1061]={1,2,1}
link(1520,1061)
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][1061]={1,2,1}
link(1645,1061)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][1061]={1,2,1}
link(4338,1061)
add(1082,"Sawtooth Crocolisk",38,39,0,{[1435]={52.62,55.01,53.5,47.16,56.15,38.77,57.48,37.71,57.77,38.79,61.1,31.75,71.37,15.75}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][1082]={1,2,1}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][1082]={1,2,1}
add(1085,"Elder Stranglethorn Tiger",34,35,0,{[1434]={30.64,17.61,31.35,20.14,32.0,14.5,32.01,15.57,32.07,18.33,32.47,19.13,32.55,20.47,32.62,17.74,32.73,15.59,33.59,19.14,33.73,17.67,34.1,19.2,34.67,17.05,34.86,22.01,35.6,20.0,35.65,18.45}})
ns.foreverLoot[1686]=ns.foreverLoot[1686] or {}; ns.foreverLoot[1686][1085]={11,35,11}
link(1686,1085)
ns.foreverLoot[1687]=ns.foreverLoot[1687] or {}; ns.foreverLoot[1687][1085]={9,35,9}
link(1687,1085)
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][1085]={11,25,11}
ns.foreverSkinning[4232]=ns.foreverSkinning[4232] or {}; ns.foreverSkinning[4232][1085]={2,25,2}
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][1085]={12,25,12}
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][1085]={2,35,2}
link(5637,1085)
ns.foreverLoot[7448]=ns.foreverLoot[7448] or {}; ns.foreverLoot[7448][1085]={1,35,1}
link(7448,1085)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][1085]={2,35,2}
link(8146,1085)
ns.foreverLoot[12202]=ns.foreverLoot[12202] or {}; ns.foreverLoot[12202][1085]={20,35,20}
link(12202,1085)
add(1088,"Monstrous Crawler",43,44,0,{[1435]={90.96,30.34,91.12,98.28,91.85,69.16,92.38,34.94,92.39,33.7,92.54,89.46,93.19,37.11,93.23,61.05,93.57,46.49,93.65,40.91,93.8,59.03,95.47,44.74},[2548]={47.86,92.66}})
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][1088]={1,1,1}
link(7973,1088)
add(1094,"Mineur de la KapitalRisk",34,35,0,{[1434]={29.4,7.4}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][1094]={1,2,2}
link(4306,1094)
add(1096,"Venture Co. Geologist",35,36,0,{[1434]={27.6,8.6,42.55,22.0,42.59,18.64,42.83,23.54,43.77,22.58,44.2,18.8,44.23,20.97,44.25,16.65,44.66,20.07,45.1,21.6,45.17,23.61,45.3,17.75,45.39,20.05,46.3,19.2,46.31,23.79,46.4,22.6,46.51,21.51,46.98,20.12,47.17,18.7}})
ns.foreverLoot[1630]=ns.foreverLoot[1630] or {}; ns.foreverLoot[1630][1096]={14,110,14}
link(1630,1096)
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][1096]={6,110,6}
link(1708,1096)
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][1096]={2,110,2}
link(1710,1096)
ns.foreverLoot[1711]=ns.foreverLoot[1711] or {}; ns.foreverLoot[1711][1096]={1,110,1}
link(1711,1096)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][1096]={6,110,10}
link(2592,1096)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][1096]={5,110,5}
link(3771,1096)
ns.foreverLoot[3805]=ns.foreverLoot[3805] or {}; ns.foreverLoot[3805][1096]={1,110,1}
link(3805,1096)
ns.foreverLoot[3817]=ns.foreverLoot[3817] or {}; ns.foreverLoot[3817][1096]={1,110,1}
link(3817,1096)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][1096]={33,110,45}
link(4306,1096)
ns.foreverLoot[4634]=ns.foreverLoot[4634] or {}; ns.foreverLoot[4634][1096]={1,110,1}
link(4634,1096)
ns.foreverLoot[6404]=ns.foreverLoot[6404] or {}; ns.foreverLoot[6404][1096]={1,110,1}
link(6404,1096)
ns.foreverLoot[248692]=ns.foreverLoot[248692] or {}; ns.foreverLoot[248692][1096]={1,110,1}
link(248692,1096)
ns.foreverLoot[262889]=ns.foreverLoot[262889] or {}; ns.foreverLoot[262889][1096]={1,110,1}
link(262889,1096)
add(1097,"Venture Co. Mechanic",34,35,0,{[1434]={42.34,18.55}})
ns.foreverLoot[4377]=ns.foreverLoot[4377] or {}; ns.foreverLoot[4377][1097]={1,3,1}
link(4377,1097)
add(1109,"Fleshripper",13,14,0,{[1436]={44.58,44.24,44.62,47.16,45.33,63.91,47.16,50.66,48.28,49.79}})
ns.foreverLoot[555]=ns.foreverLoot[555] or {}; ns.foreverLoot[555][1109]={4,10,4}
link(555,1109)
ns.foreverLoot[729]=ns.foreverLoot[729] or {}; ns.foreverLoot[729][1109]={4,10,4}
link(729,1109)
ns.foreverLoot[3399]=ns.foreverLoot[3399] or {}; ns.foreverLoot[3399][1109]={2,10,2}
link(3399,1109)
ns.foreverLoot[5114]=ns.foreverLoot[5114] or {}; ns.foreverLoot[5114][1109]={1,10,1}
link(5114,1109)
ns.foreverLoot[5115]=ns.foreverLoot[5115] or {}; ns.foreverLoot[5115][1109]={1,10,1}
link(5115,1109)
ns.foreverLoot[6889]=ns.foreverLoot[6889] or {}; ns.foreverLoot[6889][1109]={7,10,7}
link(6889,1109)
ns.foreverLoot[17056]=ns.foreverLoot[17056] or {}; ns.foreverLoot[17056][1109]={3,10,3}
link(17056,1109)
add(1114,"Jungle Thunderer",37,38,0,{[1434]={40.83,27.73,41.95,32.58,42.24,27.45,42.78,30.75,44.57,33.11,44.99,35.41,46.4,34.77,46.8,32.79,47.45,35.31,48.7,33.91}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][1114]={1,1,1}
add(1115,"Rockjaw Skullthumper",8,9,0,{[1426]={69.96,57.34,70.67,52.72,70.93,55.34,72.0,50.48,72.65,53.46,73.2,52.21}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][1115]={2,17,2}
link(117,1115)
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][1115]={2,17,2}
link(118,1115)
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][1115]={1,17,1}
link(1181,1115)
ns.foreverLoot[1423]=ns.foreverLoot[1423] or {}; ns.foreverLoot[1423][1115]={1,17,1}
link(1423,1115)
ns.foreverLoot[1430]=ns.foreverLoot[1430] or {}; ns.foreverLoot[1430][1115]={1,17,1}
link(1430,1115)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1115]={1,17,2}
link(2589,1115)
ns.foreverLoot[2591]=ns.foreverLoot[2591] or {}; ns.foreverLoot[2591][1115]={4,17,4}
link(2591,1115)
ns.foreverLoot[2645]=ns.foreverLoot[2645] or {}; ns.foreverLoot[2645][1115]={1,17,1}
link(2645,1115)
add(1116,"Rockjaw Ambusher",9,10,0,{[1426]={70.3,52.57,71.44,53.62,71.86,55.91,72.27,54.18,73.46,54.88,75.55,57.65,76.84,58.03,77.49,59.67}})
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][1116]={1,21,1}
link(118,1116)
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][1116]={2,21,2}
link(159,1116)
ns.foreverLoot[1416]=ns.foreverLoot[1416] or {}; ns.foreverLoot[1416][1116]={1,21,1}
link(1416,1116)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1116]={9,21,16}
link(2589,1116)
ns.foreverLoot[2591]=ns.foreverLoot[2591] or {}; ns.foreverLoot[2591][1116]={6,21,6}
link(2591,1116)
ns.foreverLoot[2773]=ns.foreverLoot[2773] or {}; ns.foreverLoot[2773][1116]={1,21,1}
link(2773,1116)
ns.foreverLoot[2958]=ns.foreverLoot[2958] or {}; ns.foreverLoot[2958][1116]={1,21,1}
link(2958,1116)
ns.foreverLoot[2960]=ns.foreverLoot[2960] or {}; ns.foreverLoot[2960][1116]={1,21,1}
link(2960,1116)
ns.foreverLoot[6508]=ns.foreverLoot[6508] or {}; ns.foreverLoot[6508][1116]={1,21,1}
link(6508,1116)
add(1117,"Rockjaw Bonesnapper",9,10,0,{[1426]={70.6,53.02,70.95,54.55,71.92,51.24,72.81,52.87,74.51,55.85,76.43,58.09,77.45,61.41,77.99,59.41}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][1117]={4,25,4}
link(117,1117)
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][1117]={1,25,1}
link(118,1117)
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][1117]={1,25,1}
link(774,1117)
ns.foreverLoot[1418]=ns.foreverLoot[1418] or {}; ns.foreverLoot[1418][1117]={1,25,1}
link(1418,1117)
ns.foreverLoot[1421]=ns.foreverLoot[1421] or {}; ns.foreverLoot[1421][1117]={1,25,1}
link(1421,1117)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1117]={9,25,13}
link(2589,1117)
ns.foreverLoot[2591]=ns.foreverLoot[2591] or {}; ns.foreverLoot[2591][1117]={5,25,5}
link(2591,1117)
ns.foreverLoot[2645]=ns.foreverLoot[2645] or {}; ns.foreverLoot[2645][1117]={1,25,1}
link(2645,1117)
ns.foreverLoot[2960]=ns.foreverLoot[2960] or {}; ns.foreverLoot[2960][1117]={1,25,1}
link(2960,1117)
ns.foreverLoot[6269]=ns.foreverLoot[6269] or {}; ns.foreverLoot[6269][1117]={1,25,1}
link(6269,1117)
add(1118,"Rockjaw Backbreaker",11,12,0,{[1426]={79.29,57.43}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][1118]={1,2,1}
link(117,1118)
ns.foreverLoot[1737]=ns.foreverLoot[1737] or {}; ns.foreverLoot[1737][1118]={1,2,1}
link(1737,1118)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1118]={1,2,2}
link(2589,1118)
add(1121,"Frostmane Snowstrider",8,9,0,{[1426]={22.28,50.3,22.9,54.52,23.88,51.06,40.74,34.91,40.99,36.56,41.16,44.25,41.8,35.64}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][1121]={1,8,1}
link(117,1121)
ns.foreverLoot[1417]=ns.foreverLoot[1417] or {}; ns.foreverLoot[1417][1121]={1,8,1}
link(1417,1121)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1121]={1,8,1}
link(2589,1121)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][1121]={1,8,1}
link(3013,1121)
ns.foreverLoot[3609]=ns.foreverLoot[3609] or {}; ns.foreverLoot[3609][1121]={1,8,1}
link(3609,1121)
add(1122,"Frostmane Hideskinner",9,10,0,{[1426]={21.36,53.02,22.25,50.27,23.47,54.51}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1122]={1,2,2}
link(2589,1122)
add(1123,"Frostmane Headhunter",8,9,0,{[1426]={21.28,54.25,23.36,51.33,40.89,43.59}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][1123]={1,2,1}
link(159,1123)
ns.foreverLoot[2260]=ns.foreverLoot[2260] or {}; ns.foreverLoot[2260][1123]={1,2,1}
link(2260,1123)
add(1125,"Crag Boar",5,6,0,{[1426]={36.06,63.79,38.95,63.13,40.58,61.57,41.75,65.52,42.02,60.03,44.25,55.23,44.26,57.44,48.85,50.47,50.12,50.62,51.65,50.38}})
ns.foreverLoot[769]=ns.foreverLoot[769] or {}; ns.foreverLoot[769][1125]={6,13,6}
link(769,1125)
ns.foreverLoot[771]=ns.foreverLoot[771] or {}; ns.foreverLoot[771][1125]={2,13,2}
link(771,1125)
ns.foreverLoot[2886]=ns.foreverLoot[2886] or {}; ns.foreverLoot[2886][1125]={5,13,5}
link(2886,1125)
ns.foreverLoot[3171]=ns.foreverLoot[3171] or {}; ns.foreverLoot[3171][1125]={3,13,3}
link(3171,1125)
add(1126,"Large Crag Boar",6,7,0,{[1426]={36.29,51.91,37.95,50.95,46.55,53.72,51.15,50.94,53.28,46.9,55.07,48.14,56.13,47.38,57.26,52.84,58.61,54.16,61.71,55.79,66.84,50.68}})
ns.foreverLoot[769]=ns.foreverLoot[769] or {}; ns.foreverLoot[769][1126]={5,14,5}
link(769,1126)
ns.foreverLoot[771]=ns.foreverLoot[771] or {}; ns.foreverLoot[771][1126]={1,14,1}
link(771,1126)
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][1126]={1,1,1}
ns.foreverLoot[2886]=ns.foreverLoot[2886] or {}; ns.foreverLoot[2886][1126]={7,14,7}
link(2886,1126)
ns.foreverLoot[3171]=ns.foreverLoot[3171] or {}; ns.foreverLoot[3171][1126]={4,14,4}
link(3171,1126)
ns.foreverLoot[211780]=ns.foreverLoot[211780] or {}; ns.foreverLoot[211780][1126]={1,14,1}
link(211780,1126)
ns.foreverLoot[211787]=ns.foreverLoot[211787] or {}; ns.foreverLoot[211787][1126]={1,14,1}
link(211787,1126)
add(1127,"Elder Crag Boar",7,8,0,{[1426]={28.58,43.62,55.09,47.56,55.26,55.34,56.47,55.56,56.59,54.36,57.44,52.08,57.67,50.91,58.63,58.34,58.79,51.15,58.94,56.7,60.65,55.67,62.37,56.74,62.68,58.93}})
ns.foreverLoot[769]=ns.foreverLoot[769] or {}; ns.foreverLoot[769][1127]={6,11,6}
link(769,1127)
ns.foreverLoot[771]=ns.foreverLoot[771] or {}; ns.foreverLoot[771][1127]={1,11,1}
link(771,1127)
ns.foreverLoot[2886]=ns.foreverLoot[2886] or {}; ns.foreverLoot[2886][1127]={4,11,4}
link(2886,1127)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][1127]={1,1,1}
ns.foreverLoot[3171]=ns.foreverLoot[3171] or {}; ns.foreverLoot[3171][1127]={1,11,1}
link(3171,1127)
ns.foreverLoot[3172]=ns.foreverLoot[3172] or {}; ns.foreverLoot[3172][1127]={4,11,4}
link(3172,1127)
add(1128,"Young Black Bear",5,6,0,{[1426]={39.33,61.38,40.48,67.57,41.19,60.41,43.74,58.65,44.31,50.86,45.13,55.36,48.0,50.13,49.77,50.83}})
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][1128]={1,3,1}
link(4865,1128)
ns.foreverLoot[7073]=ns.foreverLoot[7073] or {}; ns.foreverLoot[7073][1128]={1,3,1}
link(7073,1128)
add(1131,"Winter Wolf",7,8,0,{[1426]={33.36,43.77,51.37,46.23,51.55,48.25,52.57,45.84,53.27,46.61}})
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][1131]={6,9,6}
link(2672,1131)
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][1131]={1,9,1}
link(3299,1131)
ns.foreverLoot[3300]=ns.foreverLoot[3300] or {}; ns.foreverLoot[3300][1131]={3,9,3}
link(3300,1131)
add(1133,"Starving Winter Wolf",8,9,0,{[1426]={34.76,42.79}})
ns.foreverLoot[3300]=ns.foreverLoot[3300] or {}; ns.foreverLoot[3300][1133]={1,1,1}
link(3300,1133)
ns.foreverLoot[4561]=ns.foreverLoot[4561] or {}; ns.foreverLoot[4561][1133]={1,1,1}
link(4561,1133)
add(1134,"Young Wendigo",5,6,0,{[1426]={41.99,54.17,42.27,55.96}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][1134]={2,4,2}
link(117,1134)
ns.foreverLoot[1416]=ns.foreverLoot[1416] or {}; ns.foreverLoot[1416][1134]={1,4,1}
link(1416,1134)
ns.foreverLoot[2653]=ns.foreverLoot[2653] or {}; ns.foreverLoot[2653][1134]={1,4,1}
link(2653,1134)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][1134]={1,4,1}
link(3013,1134)
add(1135,"Wendigo",6,7,0,{[1426]={41.18,50.74,41.73,48.73,41.89,51.55,42.03,45.95,42.06,46.99,42.22,53.83,43.18,49.95}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][1135]={2,15,2}
link(117,1135)
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][1135]={1,15,1}
link(118,1135)
ns.foreverLoot[1421]=ns.foreverLoot[1421] or {}; ns.foreverLoot[1421][1135]={1,15,1}
link(1421,1135)
ns.foreverLoot[1433]=ns.foreverLoot[1433] or {}; ns.foreverLoot[1433][1135]={1,15,1}
link(1433,1135)
ns.foreverLoot[2644]=ns.foreverLoot[2644] or {}; ns.foreverLoot[2644][1135]={1,15,1}
link(2644,1135)
ns.foreverLoot[2646]=ns.foreverLoot[2646] or {}; ns.foreverLoot[2646][1135]={1,15,1}
link(2646,1135)
ns.foreverLoot[2773]=ns.foreverLoot[2773] or {}; ns.foreverLoot[2773][1135]={1,15,1}
link(2773,1135)
add(1138,"Snow Tracker Wolf",6,7,0,{[1426]={49.96,44.42,51.41,45.61}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][1138]={1,2,1}
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][1138]={4,5,4}
link(2672,1138)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][1138]={1,2,1}
ns.foreverLoot[3300]=ns.foreverLoot[3300] or {}; ns.foreverLoot[3300][1138]={1,5,1}
link(3300,1138)
add(1142,"Mosh'Ogg Brute",36,37,0,{[1434]={36.45,31.05,36.88,29.8,36.95,28.9}})
ns.foreverLoot[1465]=ns.foreverLoot[1465] or {}; ns.foreverLoot[1465][1142]={1,39,1}
link(1465,1142)
ns.foreverLoot[1477]=ns.foreverLoot[1477] or {}; ns.foreverLoot[1477][1142]={1,39,1}
link(1477,1142)
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][1142]={1,39,1}
link(1708,1142)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][1142]={16,39,27}
link(4306,1142)
ns.foreverLoot[248708]=ns.foreverLoot[248708] or {}; ns.foreverLoot[248708][1142]={1,39,1}
link(248708,1142)
ns.foreverLoot[248709]=ns.foreverLoot[248709] or {}; ns.foreverLoot[248709][1142]={1,39,1}
link(248709,1142)
add(1144,"Mosh'Ogg Witch Doctor",36,37,0,{[1434]={35.85,31.36,36.7,31.8,37.36,29.96,37.4,29.23,38.2,29.1}})
ns.foreverLoot[1477]=ns.foreverLoot[1477] or {}; ns.foreverLoot[1477][1144]={1,15,1}
link(1477,1144)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][1144]={2,15,6}
link(4306,1144)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][1144]={3,15,3}
link(4338,1144)
add(1150,"River Crocolisk",30,31,0,{[1434]={32.67,8.99,34.32,8.8,34.72,10.67,34.95,8.4,35.65,8.2,36.71,10.5,39.83,14.54,40.06,11.85,40.93,13.91}})
ns.foreverLoot[770]=ns.foreverLoot[770] or {}; ns.foreverLoot[770][1150]={14,29,14}
link(770,1150)
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][1150]={7,9,7}
ns.foreverLoot[3667]=ns.foreverLoot[3667] or {}; ns.foreverLoot[3667][1150]={11,29,11}
link(3667,1150)
ns.foreverSkinning[4232]=ns.foreverSkinning[4232] or {}; ns.foreverSkinning[4232][1150]={2,9,2}
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][1150]={12,29,12}
link(12037,1150)
ns.foreverLoot[211854]=ns.foreverLoot[211854] or {}; ns.foreverLoot[211854][1150]={1,29,1}
link(211854,1150)
ns.foreverLoot[248691]=ns.foreverLoot[248691] or {}; ns.foreverLoot[248691][1150]={1,29,1}
link(248691,1150)
add(1151,"Saltwater Crocolisk",35,36,0,{[1434]={21.3,18.3,21.45,15.85,23.05,18.42,24.64,19.03,26.2,19.1,27.78,20.89,28.9,21.97,29.53,26.53,29.56,22.68,29.63,24.9,29.88,23.77,30.15,27.18}})
ns.foreverLoot[770]=ns.foreverLoot[770] or {}; ns.foreverLoot[770][1151]={6,14,6}
link(770,1151)
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][1151]={9,15,9}
ns.foreverLoot[3667]=ns.foreverLoot[3667] or {}; ns.foreverLoot[3667][1151]={8,14,8}
link(3667,1151)
ns.foreverSkinning[4232]=ns.foreverSkinning[4232] or {}; ns.foreverSkinning[4232][1151]={1,15,1}
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][1151]={4,15,4}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][1151]={1,15,1}
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][1151]={10,14,10}
link(12037,1151)
ns.foreverLoot[213547]=ns.foreverLoot[213547] or {}; ns.foreverLoot[213547][1151]={1,14,1}
link(213547,1151)
add(1152,"Snapjaw Crocolisk",35,36,0,{[1434]={37.8,32.4,38.65,29.9,38.78,28.62,39.05,31.7,39.24,24.83,39.56,17.87,39.72,21.42,39.79,30.41,39.8,16.77,39.95,28.46,40.1,29.5,40.11,19.49,40.36,24.96,40.8,22.19,41.03,15.44,41.83,21.65,42.22,16.23}})
ns.foreverLoot[770]=ns.foreverLoot[770] or {}; ns.foreverLoot[770][1152]={23,42,23}
link(770,1152)
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][1152]={8,18,8}
ns.foreverLoot[3667]=ns.foreverLoot[3667] or {}; ns.foreverLoot[3667][1152]={27,42,27}
link(3667,1152)
ns.foreverSkinning[4232]=ns.foreverSkinning[4232] or {}; ns.foreverSkinning[4232][1152]={2,18,2}
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][1152]={7,18,7}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][1152]={1,18,1}
ns.foreverLoot[7458]=ns.foreverLoot[7458] or {}; ns.foreverLoot[7458][1152]={1,42,1}
link(7458,1152)
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][1152]={14,42,14}
link(12037,1152)
add(1161,"Stonesplinter Trogg",11,12,0,{[1432]={31.12,78.59,31.69,72.08,32.4,74.59,32.96,77.73,33.29,76.29}})
ns.foreverLoot[2287]=ns.foreverLoot[2287] or {}; ns.foreverLoot[2287][1161]={1,10,1}
link(2287,1161)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1161]={3,10,8}
link(2589,1161)
ns.foreverLoot[4561]=ns.foreverLoot[4561] or {}; ns.foreverLoot[4561][1161]={1,10,1}
link(4561,1161)
ns.foreverLoot[9754]=ns.foreverLoot[9754] or {}; ns.foreverLoot[9754][1161]={1,10,1}
link(9754,1161)
add(1162,"Stonesplinter Scout",11,12,0,{[1432]={31.71,77.18,32.37,73.15,32.49,74.41,33.22,71.28,33.81,73.97,35.91,74.57}})
ns.foreverLoot[1735]=ns.foreverLoot[1735] or {}; ns.foreverLoot[1735][1162]={1,11,1}
link(1735,1162)
ns.foreverLoot[2287]=ns.foreverLoot[2287] or {}; ns.foreverLoot[2287][1162]={1,11,1}
link(2287,1162)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1162]={2,11,5}
link(2589,1162)
add(1163,"Stonesplinter Skullthumper",13,14,0,{[1432]={29.91,81.05}})
ns.foreverLoot[1512]=ns.foreverLoot[1512] or {}; ns.foreverLoot[1512][1163]={1,1,1}
link(1512,1163)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1163]={1,1,3}
link(2589,1163)
add(1165,"Stonesplinter Geomancer",17,18,0,{[1432]={67.47,59.76,68.31,62.54,69.6,67.49,70.04,59.94,70.23,62.52,70.57,64.39,70.71,66.47,70.74,65.47,71.19,60.94,73.23,64.4}})
ns.foreverLoot[955]=ns.foreverLoot[955] or {}; ns.foreverLoot[955][1165]={1,16,1}
link(955,1165)
ns.foreverLoot[1815]=ns.foreverLoot[1815] or {}; ns.foreverLoot[1815][1165]={1,16,1}
link(1815,1165)
ns.foreverLoot[2287]=ns.foreverLoot[2287] or {}; ns.foreverLoot[2287][1165]={1,16,1}
link(2287,1165)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1165]={3,16,6}
link(2589,1165)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][1165]={5,16,7}
link(2592,1165)
add(1166,"Stonesplinter Seer",13,14,0,{[1432]={29.98,80.2}})
ns.foreverLoot[1506]=ns.foreverLoot[1506] or {}; ns.foreverLoot[1506][1166]={1,2,1}
link(1506,1166)
ns.foreverLoot[1516]=ns.foreverLoot[1516] or {}; ns.foreverLoot[1516][1166]={1,2,1}
link(1516,1166)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1166]={1,2,2}
link(2589,1166)
add(1167,"Stonesplinter Digger",18,19,0,{[1432]={66.6,60.51,69.1,59.26,69.96,62.7,70.26,59.86,70.37,61.62,70.62,64.1,70.72,67.26,73.21,64.45}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1167]={5,13,10}
link(2589,1167)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][1167]={1,13,2}
link(2592,1167)
add(1172,"Tunnel Rat Vermin",10,11,0,{[1432]={33.35,12.46,36.21,18.36,37.01,17.28,38.48,19.01}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1172]={1,3,3}
link(2589,1172)
ns.foreverLoot[4537]=ns.foreverLoot[4537] or {}; ns.foreverLoot[4537][1172]={1,3,1}
link(4537,1172)
add(1173,"Tunnel Rat Scout",10,11,0,{[1432]={24.88,30.61,35.09,16.17}})
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][1173]={1,2,1}
link(1181,1173)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1173]={1,2,2}
link(2589,1173)
ns.foreverLoot[6506]=ns.foreverLoot[6506] or {}; ns.foreverLoot[6506][1173]={1,2,1}
link(6506,1173)
add(1174,"Tunnel Rat Geomancer",12,13,0,{[1432]={35.55,21.89,35.77,20.23,36.21,26.83,36.32,24.75}})
ns.foreverLoot[1514]=ns.foreverLoot[1514] or {}; ns.foreverLoot[1514][1174]={1,9,1}
link(1514,1174)
ns.foreverLoot[1737]=ns.foreverLoot[1737] or {}; ns.foreverLoot[1737][1174]={1,9,1}
link(1737,1174)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1174]={5,9,8}
link(2589,1174)
ns.foreverLoot[6267]=ns.foreverLoot[6267] or {}; ns.foreverLoot[6267][1174]={1,9,1}
link(6267,1174)
add(1175,"Tunnel Rat Digger",12,13,0,{[1432]={35.97,22.69,36.04,27.19,36.15,24.16,36.16,20.3,36.7,25.38}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1175]={2,8,4}
link(2589,1175)
add(1176,"Tunnel Rat Forager",11,12,0,{[1432]={35.13,17.53,35.71,16.43}})
ns.foreverLoot[1506]=ns.foreverLoot[1506] or {}; ns.foreverLoot[1506][1176]={1,8,1}
link(1506,1176)
ns.foreverLoot[2455]=ns.foreverLoot[2455] or {}; ns.foreverLoot[2455][1176]={1,8,1}
link(2455,1176)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1176]={4,8,8}
link(2589,1176)
add(1177,"Tunnel Rat Surveyor",14,14,0,{[1432]={35.34,27.84}})
ns.foreverLoot[1734]=ns.foreverLoot[1734] or {}; ns.foreverLoot[1734][1177]={1,5,1}
link(1734,1177)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1177]={2,5,5}
link(2589,1177)
ns.foreverLoot[4537]=ns.foreverLoot[4537] or {}; ns.foreverLoot[4537][1177]={1,5,1}
link(4537,1177)
add(1178,"Mo'grosh Ogre",18,18,1,{[1432]={66.99,21.3,70.6,24.61,71.83,23.85,73.2,19.82,74.26,20.0}})
ns.foreverLoot[1794]=ns.foreverLoot[1794] or {}; ns.foreverLoot[1794][1178]={1,4,1}
link(1794,1178)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1178]={1,4,3}
link(2589,1178)
ns.foreverLoot[2822]=ns.foreverLoot[2822] or {}; ns.foreverLoot[2822][1178]={1,4,1}
link(2822,1178)
add(1179,"Mo'grosh Enforcer",18,19,1,{[1432]={68.3,23.09,71.06,23.52,71.26,21.48,71.77,19.74,73.24,24.99,74.13,20.71,75.06,19.76}})
ns.foreverLoot[858]=ns.foreverLoot[858] or {}; ns.foreverLoot[858][1179]={1,4,1}
link(858,1179)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][1179]={3,4,4}
link(2592,1179)
add(1180,"Mo'grosh Brute",19,20,1,{[1432]={72.14,24.3,73.53,25.23,75.66,17.63,76.35,15.86,77.51,17.54,78.27,15.75}})
ns.foreverLoot[1812]=ns.foreverLoot[1812] or {}; ns.foreverLoot[1812][1180]={1,9,1}
link(1812,1180)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1180]={2,9,7}
link(2589,1180)
ns.foreverLoot[2988]=ns.foreverLoot[2988] or {}; ns.foreverLoot[2988][1180]={1,9,1}
link(2988,1180)
add(1181,"Mo'grosh Shaman",18,19,1,{[1432]={64.77,19.99,72.74,23.34,73.37,19.86,74.13,20.7,75.06,19.75}})
ns.foreverLoot[1206]=ns.foreverLoot[1206] or {}; ns.foreverLoot[1206][1181]={1,2,1}
link(1206,1181)
ns.foreverLoot[2216]=ns.foreverLoot[2216] or {}; ns.foreverLoot[2216][1181]={1,2,1}
link(2216,1181)
add(1183,"Mo'grosh Mystic",19,20,1,{[1432]={75.57,17.56,76.41,16.1,78.44,15.62}})
ns.foreverLoot[1741]=ns.foreverLoot[1741] or {}; ns.foreverLoot[1741][1183]={1,2,1}
link(1741,1183)
add(1186,"Elder Black Bear",11,12,0,{[1432]={21.91,72.02,29.54,13.84,29.65,32.46}})
ns.foreverLoot[3170]=ns.foreverLoot[3170] or {}; ns.foreverLoot[3170][1186]={2,2,2}
link(3170,1186)
ns.foreverLoot[3173]=ns.foreverLoot[3173] or {}; ns.foreverLoot[3173][1186]={1,2,1}
link(3173,1186)
add(1189,"Black Bear Patriarch",16,17,0,{[1432]={64.13,29.29}})
ns.foreverLoot[11406]=ns.foreverLoot[11406] or {}; ns.foreverLoot[11406][1189]={1,1,1}
link(11406,1189)
add(1190,"Mountain Boar",10,11,0,{[1432]={29.65,32.46,29.67,17.23,30.33,36.3,31.01,15.82,35.12,35.34}})
ns.foreverLoot[769]=ns.foreverLoot[769] or {}; ns.foreverLoot[769][1190]={4,4,4}
link(769,1190)
ns.foreverLoot[771]=ns.foreverLoot[771] or {}; ns.foreverLoot[771][1190]={1,4,1}
link(771,1190)
ns.foreverLoot[2677]=ns.foreverLoot[2677] or {}; ns.foreverLoot[2677][1190]={1,4,1}
link(2677,1190)
ns.foreverLoot[3172]=ns.foreverLoot[3172] or {}; ns.foreverLoot[3172][1190]={1,4,1}
link(3172,1190)
add(1191,"Mangy Mountain Boar",14,15,0,{[1432]={64.54,66.03,64.95,62.46,65.2,63.84}})
ns.foreverLoot[769]=ns.foreverLoot[769] or {}; ns.foreverLoot[769][1191]={1,1,1}
link(769,1191)
ns.foreverLoot[3172]=ns.foreverLoot[3172] or {}; ns.foreverLoot[3172][1191]={1,1,1}
link(3172,1191)
add(1195,"Forest Lurker",10,11,0,{[1432]={27.39,21.58,31.86,17.05,32.8,38.85,34.57,54.61}})
ns.foreverLoot[1081]=ns.foreverLoot[1081] or {}; ns.foreverLoot[1081][1195]={2,6,2}
link(1081,1195)
ns.foreverLoot[3167]=ns.foreverLoot[3167] or {}; ns.foreverLoot[3167][1195]={1,6,1}
link(3167,1195)
ns.foreverLoot[3174]=ns.foreverLoot[3174] or {}; ns.foreverLoot[3174][1195]={3,6,3}
link(3174,1195)
ns.foreverLoot[5465]=ns.foreverLoot[5465] or {}; ns.foreverLoot[5465][1195]={3,6,6}
link(5465,1195)
ns.foreverLoot[15932]=ns.foreverLoot[15932] or {}; ns.foreverLoot[15932][1195]={1,6,1}
link(15932,1195)
add(1196,"Ice Claw Bear",7,8,0,{[1426]={28.32,43.35,29.69,41.6,30.68,35.08,31.51,38.12,32.05,50.52,32.76,37.61}})
ns.foreverLoot[3169]=ns.foreverLoot[3169] or {}; ns.foreverLoot[3169][1196]={1,3,1}
link(3169,1196)
ns.foreverLoot[3170]=ns.foreverLoot[3170] or {}; ns.foreverLoot[3170][1196]={1,3,1}
link(3170,1196)
ns.foreverLoot[7073]=ns.foreverLoot[7073] or {}; ns.foreverLoot[7073][1196]={2,3,2}
link(7073,1196)
add(1199,"Juvenile Snow Leopard",5,6,0,{[1426]={39.01,61.16,40.58,61.57,41.89,60.59,42.79,59.27,44.84,58.81}})
ns.foreverLoot[4813]=ns.foreverLoot[4813] or {}; ns.foreverLoot[4813][1199]={3,5,3}
link(4813,1199)
ns.foreverLoot[4814]=ns.foreverLoot[4814] or {}; ns.foreverLoot[4814][1199]={2,5,2}
link(4814,1199)
add(1201,"Snow Leopard",7,8,0,{[1426]={28.5,40.08,28.68,43.45,30.47,40.78,31.16,39.11,32.78,37.61,48.71,57.91,54.22,57.35,56.19,53.32,56.6,54.34,57.54,55.83,58.43,59.54,58.84,56.87,62.27,58.56}})
ns.foreverLoot[4813]=ns.foreverLoot[4813] or {}; ns.foreverLoot[4813][1201]={1,5,1}
link(4813,1201)
ns.foreverLoot[4814]=ns.foreverLoot[4814] or {}; ns.foreverLoot[4814][1201]={4,5,4}
link(4814,1201)
add(1202,"Tunnel Rat Kobold",11,12,0,{[1432]={35.72,16.76}})
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][1202]={1,5,1}
link(1181,1202)
ns.foreverLoot[1505]=ns.foreverLoot[1505] or {}; ns.foreverLoot[1505][1202]={1,5,1}
link(1505,1202)
ns.foreverLoot[1516]=ns.foreverLoot[1516] or {}; ns.foreverLoot[1516][1202]={1,5,1}
link(1516,1202)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1202]={3,5,4}
link(2589,1202)
add(1211,"Leper Gnome",8,10,0,{[1426]={25.89,42.04,26.12,43.56,27.16,37.0}})
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][1211]={1,12,1}
link(1181,1211)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1211]={2,12,4}
link(2589,1211)
ns.foreverLoot[3370]=ns.foreverLoot[3370] or {}; ns.foreverLoot[3370][1211]={1,12,1}
link(3370,1211)
add(1258,"Black Ravager Mastiff",25,26,0,{[1431]={66.86,33.54,68.06,35.6}})
ns.foreverLoot[3402]=ns.foreverLoot[3402] or {}; ns.foreverLoot[3402][1258]={1,1,1}
link(3402,1258)
add(1271,"Old Icebeard",11,11,1,{[1426]={37.27,51.92,37.94,53.79}})
ns.foreverLoot[1497]=ns.foreverLoot[1497] or {}; ns.foreverLoot[1497][1271]={1,2,1}
link(1497,1271)
ns.foreverLoot[1515]=ns.foreverLoot[1515] or {}; ns.foreverLoot[1515][1271]={1,2,1}
link(1515,1271)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][1271]={1,2,1}
link(3013,1271)
add(1388,"Vagash",11,11,1,{[1426]={62.33,46.62}})
ns.foreverLoot[6513]=ns.foreverLoot[6513] or {}; ns.foreverLoot[6513][1388]={1,1,1}
link(6513,1388)
add(1393,"Berserk Trogg",19,20,0,{[1432]={70.24,62.71,70.79,64.65}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1393]={1,4,1}
link(2589,1393)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][1393]={1,4,2}
link(2592,1393)
ns.foreverLoot[5109]=ns.foreverLoot[5109] or {}; ns.foreverLoot[5109][1393]={1,4,1}
link(5109,1393)
add(1397,"Frostmane Seer",8,9,0,{[1426]={40.96,34.64,41.58,43.81,41.75,35.66,42.57,33.85,42.97,35.81}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][1397]={1,24,1}
link(117,1397)
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][1397]={1,24,1}
link(159,1397)
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][1397]={1,24,1}
link(774,1397)
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][1397]={1,24,1}
link(1181,1397)
ns.foreverLoot[1419]=ns.foreverLoot[1419] or {}; ns.foreverLoot[1419][1397]={1,24,1}
link(1419,1397)
ns.foreverLoot[2212]=ns.foreverLoot[2212] or {}; ns.foreverLoot[2212][1397]={1,24,1}
link(2212,1397)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1397]={6,24,6}
link(2589,1397)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][1397]={1,24,1}
link(3013,1397)
add(1417,"Young Wetlands Crocolisk",21,22,0,{[1437]={14.31,48.02,18.44,45.41,19.49,44.88,20.95,44.44,58.08,49.69,58.57,51.34,59.18,52.36,61.96,57.16,63.36,65.18,63.92,75.33}})
ns.foreverLoot[770]=ns.foreverLoot[770] or {}; ns.foreverLoot[770][1417]={2,6,2}
link(770,1417)
ns.foreverLoot[3667]=ns.foreverLoot[3667] or {}; ns.foreverLoot[3667][1417]={3,6,3}
link(3667,1417)
add(1425,"Grizlak",15,15,4,{[1432]={35.09,27.65}})
ns.foreverLoot[2284]=ns.foreverLoot[2284] or {}; ns.foreverLoot[2284][1425]={1,1,1}
link(2284,1425)
add(1488,"Zanzil Zombie",43,44,0,{[1434]={34.27,52.48,34.56,51.21,35.39,52.14,39.19,59.25,40.1,59.4,40.25,58.08}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][1488]={2,15,2}
link(1645,1488)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][1488]={1,15,1}
link(4306,1488)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][1488]={3,15,3}
link(4338,1488)
ns.foreverLoot[4608]=ns.foreverLoot[4608] or {}; ns.foreverLoot[4608][1488]={2,15,2}
link(4608,1488)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][1488]={2,15,2}
link(6149,1488)
ns.foreverLoot[6530]=ns.foreverLoot[6530] or {}; ns.foreverLoot[6530][1488]={2,15,2}
link(6530,1488)
ns.foreverLoot[7972]=ns.foreverLoot[7972] or {}; ns.foreverLoot[7972][1488]={1,15,1}
link(7972,1488)
add(1489,"Zanzil Hunter",43,44,0,{[1434]={34.66,51.18,38.65,58.7,39.03,59.98,40.51,58.85}})
ns.foreverLoot[3963]=ns.foreverLoot[3963] or {}; ns.foreverLoot[3963][1489]={1,16,1}
link(3963,1489)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][1489]={3,16,6}
link(4306,1489)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][1489]={2,16,3}
link(4338,1489)
ns.foreverLoot[4608]=ns.foreverLoot[4608] or {}; ns.foreverLoot[4608][1489]={1,16,1}
link(4608,1489)
ns.foreverLoot[262889]=ns.foreverLoot[262889] or {}; ns.foreverLoot[262889][1489]={1,16,1}
link(262889,1489)
add(1490,"Zanzil Witch Doctor",44,44,0,{[1434]={34.73,51.96,35.03,50.79,38.92,58.47,39.59,57.68,40.54,58.81,40.68,59.98,41.19,57.35}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][1490]={5,22,8}
link(4338,1490)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][1490]={1,22,1}
link(4599,1490)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][1490]={1,22,1}
link(6149,1490)
ns.foreverLoot[7909]=ns.foreverLoot[7909] or {}; ns.foreverLoot[7909][1490]={1,22,1}
link(7909,1490)
ns.foreverLoot[8152]=ns.foreverLoot[8152] or {}; ns.foreverLoot[8152][1490]={2,22,2}
link(8152,1490)
ns.foreverLoot[8153]=ns.foreverLoot[8153] or {}; ns.foreverLoot[8153][1490]={1,22,1}
link(8153,1490)
ns.foreverLoot[248691]=ns.foreverLoot[248691] or {}; ns.foreverLoot[248691][1490]={1,22,1}
link(248691,1490)
add(1491,"Zanzil Naga",44,44,0,{[1434]={34.61,51.18,34.76,50.34,34.79,52.37,39.14,59.69,39.43,57.76,40.44,59.03}})
ns.foreverLoot[4603]=ns.foreverLoot[4603] or {}; ns.foreverLoot[4603][1491]={1,17,1}
link(4603,1491)
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][1491]={5,17,5}
link(7973,1491)
ns.foreverLoot[17058]=ns.foreverLoot[17058] or {}; ns.foreverLoot[17058][1491]={5,17,5}
link(17058,1491)
add(1492,"Gorlash",47,47,1,{[1434]={35.13,72.16,36.0,70.37}})
ns.foreverLoot[3937]=ns.foreverLoot[3937] or {}; ns.foreverLoot[3937][1492]={1,2,1}
link(3937,1492)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][1492]={1,2,3}
link(4338,1492)
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][1492]={2,2,2}
link(7973,1492)
ns.foreverLoot[248694]=ns.foreverLoot[248694] or {}; ns.foreverLoot[248694][1492]={1,2,1}
link(248694,1492)
add(1501,"Zombie lunatique",1,1,0,{[1420]={30.9,62.2,31.24,63.52,31.86,64.42,32.24,62.92,33.1,63.62,33.66,64.45,34.69,62.95,34.8,64.4}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][1501]={1,27,1}
link(159,1501)
ns.foreverLoot[1370]=ns.foreverLoot[1370] or {}; ns.foreverLoot[1370][1501]={1,27,1}
link(1370,1501)
ns.foreverLoot[1374]=ns.foreverLoot[1374] or {}; ns.foreverLoot[1374][1501]={1,27,1}
link(1374,1501)
ns.foreverLoot[1377]=ns.foreverLoot[1377] or {}; ns.foreverLoot[1377][1501]={1,27,1}
link(1377,1501)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1501]={7,27,7}
link(2589,1501)
ns.foreverLoot[2650]=ns.foreverLoot[2650] or {}; ns.foreverLoot[2650][1501]={1,27,1}
link(2650,1501)
ns.foreverLoot[2652]=ns.foreverLoot[2652] or {}; ns.foreverLoot[2652][1501]={2,27,2}
link(2652,1501)
ns.foreverLoot[2656]=ns.foreverLoot[2656] or {}; ns.foreverLoot[2656][1501]={1,27,1}
link(2656,1501)
ns.foreverLoot[3363]=ns.foreverLoot[3363] or {}; ns.foreverLoot[3363][1501]={1,27,1}
link(3363,1501)
ns.foreverLoot[4604]=ns.foreverLoot[4604] or {}; ns.foreverLoot[4604][1501]={4,27,4}
link(4604,1501)
add(1502,"Zombie décharné",1,2,0,{[1420]={30.59,63.59,31.5,61.64,31.8,58.1,31.89,63.82,32.11,59.98,32.12,62.85,32.2,60.7,32.9,63.7,33.28,62.56,33.31,65.08,33.75,64.24,34.0,66.4,34.05,62.91,34.55,61.79}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][1502]={1,22,1}
link(159,1502)
ns.foreverLoot[1364]=ns.foreverLoot[1364] or {}; ns.foreverLoot[1364][1502]={1,22,1}
link(1364,1502)
ns.foreverLoot[1377]=ns.foreverLoot[1377] or {}; ns.foreverLoot[1377][1502]={1,22,1}
link(1377,1502)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1502]={4,22,4}
link(2589,1502)
ns.foreverLoot[3363]=ns.foreverLoot[3363] or {}; ns.foreverLoot[3363][1502]={1,22,1}
link(3363,1502)
ns.foreverLoot[3365]=ns.foreverLoot[3365] or {}; ns.foreverLoot[3365][1502]={1,22,1}
link(3365,1502)
ns.foreverLoot[4604]=ns.foreverLoot[4604] or {}; ns.foreverLoot[4604][1502]={3,22,3}
link(4604,1502)
add(1504,"Jeune Tisse-nuit",2,3,0,{[1420]={26.5,59.5,27.97,59.36,28.79,59.45,29.02,58.44}})
ns.foreverLoot[1368]=ns.foreverLoot[1368] or {}; ns.foreverLoot[1368][1504]={1,11,1}
link(1368,1504)
ns.foreverLoot[1369]=ns.foreverLoot[1369] or {}; ns.foreverLoot[1369][1504]={1,11,1}
link(1369,1504)
ns.foreverLoot[1370]=ns.foreverLoot[1370] or {}; ns.foreverLoot[1370][1504]={1,11,1}
link(1370,1504)
ns.foreverLoot[1372]=ns.foreverLoot[1372] or {}; ns.foreverLoot[1372][1504]={1,11,1}
link(1372,1504)
ns.foreverLoot[1380]=ns.foreverLoot[1380] or {}; ns.foreverLoot[1380][1504]={1,11,1}
link(1380,1504)
ns.foreverLoot[1476]=ns.foreverLoot[1476] or {}; ns.foreverLoot[1476][1504]={3,11,3}
link(1476,1504)
ns.foreverLoot[2210]=ns.foreverLoot[2210] or {}; ns.foreverLoot[2210][1504]={1,11,1}
link(2210,1504)
ns.foreverLoot[7100]=ns.foreverLoot[7100] or {}; ns.foreverLoot[7100][1504]={3,11,3}
link(7100,1504)
ns.foreverLoot[7101]=ns.foreverLoot[7101] or {}; ns.foreverLoot[7101][1504]={5,11,5}
link(7101,1504)
add(1505,"Araignée Tisse-nuit",3,4,0,{[1420]={24.52,60.29,26.1,59.53,27.15,59.21}})
ns.foreverLoot[1364]=ns.foreverLoot[1364] or {}; ns.foreverLoot[1364][1505]={1,16,1}
link(1364,1505)
ns.foreverLoot[1366]=ns.foreverLoot[1366] or {}; ns.foreverLoot[1366][1505]={1,16,1}
link(1366,1505)
ns.foreverLoot[1368]=ns.foreverLoot[1368] or {}; ns.foreverLoot[1368][1505]={1,16,1}
link(1368,1505)
ns.foreverLoot[1374]=ns.foreverLoot[1374] or {}; ns.foreverLoot[1374][1505]={1,16,1}
link(1374,1505)
ns.foreverLoot[1380]=ns.foreverLoot[1380] or {}; ns.foreverLoot[1380][1505]={1,16,1}
link(1380,1505)
ns.foreverLoot[1476]=ns.foreverLoot[1476] or {}; ns.foreverLoot[1476][1505]={7,16,7}
link(1476,1505)
ns.foreverLoot[3365]=ns.foreverLoot[3365] or {}; ns.foreverLoot[3365][1505]={1,16,1}
link(3365,1505)
ns.foreverLoot[7100]=ns.foreverLoot[7100] or {}; ns.foreverLoot[7100][1505]={6,16,6}
link(7100,1505)
ns.foreverLoot[7101]=ns.foreverLoot[7101] or {}; ns.foreverLoot[7101][1505]={7,16,7}
link(7101,1505)
add(1506,"Converti écarlate",3,3,0,{[1420]={32.2,66.1,35.6,67.0,36.43,68.75,36.6,64.9,36.85,67.35,37.4,68.7}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][1506]={2,29,2}
link(159,1506)
ns.foreverLoot[1374]=ns.foreverLoot[1374] or {}; ns.foreverLoot[1374][1506]={1,29,1}
link(1374,1506)
ns.foreverLoot[2070]=ns.foreverLoot[2070] or {}; ns.foreverLoot[2070][1506]={1,29,1}
link(2070,1506)
ns.foreverLoot[2210]=ns.foreverLoot[2210] or {}; ns.foreverLoot[2210][1506]={1,29,1}
link(2210,1506)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1506]={5,29,5}
link(2589,1506)
ns.foreverLoot[2649]=ns.foreverLoot[2649] or {}; ns.foreverLoot[2649][1506]={1,29,1}
link(2649,1506)
ns.foreverLoot[2652]=ns.foreverLoot[2652] or {}; ns.foreverLoot[2652][1506]={1,29,1}
link(2652,1506)
ns.foreverLoot[2654]=ns.foreverLoot[2654] or {}; ns.foreverLoot[2654][1506]={1,29,1}
link(2654,1506)
ns.foreverLoot[2656]=ns.foreverLoot[2656] or {}; ns.foreverLoot[2656][1506]={1,29,1}
link(2656,1506)
ns.foreverLoot[3363]=ns.foreverLoot[3363] or {}; ns.foreverLoot[3363][1506]={3,29,3}
link(3363,1506)
add(1507,"Initié écarlate",3,4,0,{[1420]={37.04,68.76,37.3,67.7}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][1507]={1,12,1}
link(159,1507)
ns.foreverLoot[2070]=ns.foreverLoot[2070] or {}; ns.foreverLoot[2070][1507]={2,12,2}
link(2070,1507)
ns.foreverLoot[2211]=ns.foreverLoot[2211] or {}; ns.foreverLoot[2211][1507]={1,12,1}
link(2211,1507)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1507]={2,12,2}
link(2589,1507)
ns.foreverLoot[3365]=ns.foreverLoot[3365] or {}; ns.foreverLoot[3365][1507]={1,12,1}
link(3365,1507)
add(1508,"Jeune charognard",1,1,0,{[1420]={29.3,59.9,30.9,62.25,31.7,58.9,32.1,59.9,32.5,57.6,32.8,58.8,33.1,67.3,34.2,67.2,34.9,56.8,35.07,57.9}})
ns.foreverLoot[1376]=ns.foreverLoot[1376] or {}; ns.foreverLoot[1376][1508]={1,9,1}
link(1376,1508)
ns.foreverLoot[2210]=ns.foreverLoot[2210] or {}; ns.foreverLoot[2210][1508]={1,9,1}
link(2210,1508)
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][1508]={3,9,3}
link(4865,1508)
ns.foreverLoot[7073]=ns.foreverLoot[7073] or {}; ns.foreverLoot[7073][1508]={5,9,5}
link(7073,1508)
ns.foreverLoot[7074]=ns.foreverLoot[7074] or {}; ns.foreverLoot[7074][1508]={1,9,1}
link(7074,1508)
add(1509,"Charognard pouilleux",2,3,0,{[1420]={34.11,57.95,34.48,65.01,35.2,57.4,35.4,58.5,35.71,62.26,36.2,63.4,36.69,57.09,36.7,65.0,37.59,58.87}})
ns.foreverLoot[1367]=ns.foreverLoot[1367] or {}; ns.foreverLoot[1367][1509]={1,16,1}
link(1367,1509)
ns.foreverLoot[1370]=ns.foreverLoot[1370] or {}; ns.foreverLoot[1370][1509]={1,16,1}
link(1370,1509)
ns.foreverLoot[2211]=ns.foreverLoot[2211] or {}; ns.foreverLoot[2211][1509]={1,16,1}
link(2211,1509)
ns.foreverLoot[2651]=ns.foreverLoot[2651] or {}; ns.foreverLoot[2651][1509]={1,16,1}
link(2651,1509)
ns.foreverLoot[2656]=ns.foreverLoot[2656] or {}; ns.foreverLoot[2656][1509]={1,16,1}
link(2656,1509)
ns.foreverLoot[3363]=ns.foreverLoot[3363] or {}; ns.foreverLoot[3363][1509]={1,16,1}
link(3363,1509)
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][1509]={3,16,3}
link(4865,1509)
ns.foreverLoot[7073]=ns.foreverLoot[7073] or {}; ns.foreverLoot[7073][1509]={1,16,1}
link(7073,1509)
ns.foreverLoot[7074]=ns.foreverLoot[7074] or {}; ns.foreverLoot[7074][1509]={1,16,1}
link(7074,1509)
add(1511,"Enraged Silverback Gorilla",41,42,0,{[1434]={34.74,62.15,35.14,60.57}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][1511]={10,27,10}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][1511]={13,27,13}
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][1511]={3,27,3}
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][1511]={1,27,3}
add(1512,"Chauve-souris du crépuscule",1,2,0,{[1420]={27.7,63.8,29.6,60.8,30.1,65.6,31.5,58.2,31.7,59.4,32.7,57.3,32.9,58.7,33.7,57.0,33.78,67.04,35.0,57.4}})
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][1512]={1,7,1}
link(4865,1512)
ns.foreverLoot[7073]=ns.foreverLoot[7073] or {}; ns.foreverLoot[7073][1512]={2,7,2}
link(7073,1512)
ns.foreverLoot[7074]=ns.foreverLoot[7074] or {}; ns.foreverLoot[7074][1512]={2,7,2}
link(7074,1512)
add(1513,"Chauve-souris du crépuscule galeuse",3,4,0,{[1420]={33.9,57.1,34.23,61.88,35.0,58.6,35.2,64.3,35.25,57.15,35.3,56.6,35.4,67.0,35.46,61.29,35.49,63.0,36.53,56.48,36.8,64.1,37.19,57.81,37.78,59.17}})
ns.foreverLoot[1366]=ns.foreverLoot[1366] or {}; ns.foreverLoot[1366][1513]={1,12,1}
link(1366,1513)
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][1513]={4,12,4}
link(4865,1513)
ns.foreverLoot[7073]=ns.foreverLoot[7073] or {}; ns.foreverLoot[7073][1513]={1,12,1}
link(7073,1513)
ns.foreverLoot[7074]=ns.foreverLoot[7074] or {}; ns.foreverLoot[7074][1513]={5,12,5}
link(7074,1513)
add(1514,"Mokk the Savage",44,44,0,{[1434]={34.69,61.92,35.11,60.64}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][1514]={1,2,1}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][1514]={1,2,1}
add(1520,"Soldat Cliquethorax",6,7,0,{[1420]={44.0,39.5,45.4,41.8,46.0,36.4,46.2,38.8,46.3,34.3,46.85,43.92,47.7,36.9,49.1,36.1,49.1,38.2,49.2,42.9,50.7,43.8}})
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][1520]={1,4,1}
link(118,1520)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1520]={2,4,3}
link(2589,1520)
add(1522,"Ossomancien Sombroeil",7,8,0,{[1420]={45.4,30.7,46.1,29.4,47.0,37.2,47.2,40.5,47.3,30.1,47.6,34.4,47.7,31.1,49.0,35.1,49.1,36.1,49.3,42.8}})
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][1522]={1,17,1}
link(1181,1522)
ns.foreverLoot[1416]=ns.foreverLoot[1416] or {}; ns.foreverLoot[1416][1522]={1,17,1}
link(1416,1522)
ns.foreverLoot[2212]=ns.foreverLoot[2212] or {}; ns.foreverLoot[2212][1522]={1,17,1}
link(2212,1522)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1522]={4,17,6}
link(2589,1522)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][1522]={1,17,1}
link(3013,1522)
add(1523,"Soldat Squelette",8,9,0,{[1420]={44.6,33.4,44.7,31.3,45.5,28.7,46.9,30.7,47.1,28.9,48.4,28.4,48.4,32.8,48.8,35.1,48.9,33.9,49.6,32.4}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][1523]={1,15,1}
link(159,1523)
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][1523]={1,15,1}
link(774,1523)
ns.foreverLoot[1427]=ns.foreverLoot[1427] or {}; ns.foreverLoot[1427][1523]={1,15,1}
link(1427,1523)
ns.foreverLoot[2138]=ns.foreverLoot[2138] or {}; ns.foreverLoot[2138][1523]={1,15,1}
link(2138,1523)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1523]={3,15,6}
link(2589,1523)
ns.foreverLoot[2644]=ns.foreverLoot[2644] or {}; ns.foreverLoot[2644][1523]={1,15,1}
link(2644,1523)
ns.foreverLoot[4604]=ns.foreverLoot[4604] or {}; ns.foreverLoot[4604][1523]={1,15,1}
link(4604,1523)
ns.foreverLoot[6269]=ns.foreverLoot[6269] or {}; ns.foreverLoot[6269][1523]={1,15,1}
link(6269,1523)
add(1525,"Mort pourrissant",5,6,0,{[1420]={51.35,51.67,51.7,50.4,51.8,54.0,52.1,46.8,52.9,52.9,53.09,50.18,53.5,46.08,53.5,51.2,53.63,47.39,53.63,57.12,55.0,49.8,55.3,51.3,55.93,47.6,56.36,46.51}})
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][1525]={1,25,1}
link(1181,1525)
ns.foreverLoot[1376]=ns.foreverLoot[1376] or {}; ns.foreverLoot[1376][1525]={1,25,1}
link(1376,1525)
ns.foreverLoot[1377]=ns.foreverLoot[1377] or {}; ns.foreverLoot[1377][1525]={1,25,1}
link(1377,1525)
ns.foreverLoot[1431]=ns.foreverLoot[1431] or {}; ns.foreverLoot[1431][1525]={1,25,1}
link(1431,1525)
ns.foreverLoot[1433]=ns.foreverLoot[1433] or {}; ns.foreverLoot[1433][1525]={1,25,1}
link(1433,1525)
ns.foreverLoot[2210]=ns.foreverLoot[2210] or {}; ns.foreverLoot[2210][1525]={1,25,1}
link(2210,1525)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1525]={6,25,10}
link(2589,1525)
ns.foreverLoot[2642]=ns.foreverLoot[2642] or {}; ns.foreverLoot[2642][1525]={1,25,1}
link(2642,1525)
ns.foreverLoot[2645]=ns.foreverLoot[2645] or {}; ns.foreverLoot[2645][1525]={1,25,1}
link(2645,1525)
ns.foreverLoot[3370]=ns.foreverLoot[3370] or {}; ns.foreverLoot[3370][1525]={1,25,1}
link(3370,1525)
ns.foreverLoot[4604]=ns.foreverLoot[4604] or {}; ns.foreverLoot[4604][1525]={6,25,6}
link(4604,1525)
ns.foreverLoot[5571]=ns.foreverLoot[5571] or {}; ns.foreverLoot[5571][1525]={1,25,1}
link(5571,1525)
add(1526,"Cadavre décomposé",6,7,0,{[1420]={49.3,55.9,51.55,53.01,51.9,54.1,52.48,50.29,52.5,56.9,52.9,53.1,53.2,46.0,53.61,57.14,53.7,45.0,53.82,51.31,54.0,48.54,54.6,50.1}})
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][1526]={2,20,2}
link(774,1526)
ns.foreverLoot[1423]=ns.foreverLoot[1423] or {}; ns.foreverLoot[1423][1526]={1,20,1}
link(1423,1526)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1526]={8,20,11}
link(2589,1526)
ns.foreverLoot[2774]=ns.foreverLoot[2774] or {}; ns.foreverLoot[2774][1526]={1,20,1}
link(2774,1526)
ns.foreverLoot[4604]=ns.foreverLoot[4604] or {}; ns.foreverLoot[4604][1526]={1,20,1}
link(4604,1526)
add(1529,"Bleeding Horror",9,10,0,{[1420]={74.19,62.69,74.9,59.63,74.9,61.53,76.51,62.21,76.55,59.8,76.8,61.26,77.88,59.39}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][1529]={1,24,1}
link(159,1529)
ns.foreverLoot[1416]=ns.foreverLoot[1416] or {}; ns.foreverLoot[1416][1529]={1,24,1}
link(1416,1529)
ns.foreverLoot[1419]=ns.foreverLoot[1419] or {}; ns.foreverLoot[1419][1529]={1,24,1}
link(1419,1529)
ns.foreverLoot[1423]=ns.foreverLoot[1423] or {}; ns.foreverLoot[1423][1529]={1,24,1}
link(1423,1529)
ns.foreverLoot[1427]=ns.foreverLoot[1427] or {}; ns.foreverLoot[1427][1529]={1,24,1}
link(1427,1529)
ns.foreverLoot[1429]=ns.foreverLoot[1429] or {}; ns.foreverLoot[1429][1529]={1,24,1}
link(1429,1529)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1529]={6,24,8}
link(2589,1529)
ns.foreverLoot[2644]=ns.foreverLoot[2644] or {}; ns.foreverLoot[2644][1529]={1,24,1}
link(2644,1529)
ns.foreverLoot[4604]=ns.foreverLoot[4604] or {}; ns.foreverLoot[4604][1529]={2,24,2}
link(4604,1529)
ns.foreverLoot[6514]=ns.foreverLoot[6514] or {}; ns.foreverLoot[6514][1529]={1,24,1}
link(6514,1529)
add(1531,"Ame égarée",7,7,4,{[1420]={53.4,45.51}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1531]={1,1,2}
link(2589,1531)
ns.foreverLoot[5572]=ns.foreverLoot[5572] or {}; ns.foreverLoot[5572][1531]={1,1,1}
link(5572,1531)
add(1532,"Wandering Spirit",10,11,0,{[1420]={74.29,61.34,75.16,58.5,75.19,59.75,75.92,61.46,76.54,60.95,77.45,58.97,77.62,61.3}})
ns.foreverLoot[1514]=ns.foreverLoot[1514] or {}; ns.foreverLoot[1514][1532]={1,23,1}
link(1514,1532)
ns.foreverLoot[1515]=ns.foreverLoot[1515] or {}; ns.foreverLoot[1515][1532]={1,23,1}
link(1515,1532)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1532]={9,23,15}
link(2589,1532)
ns.foreverLoot[2958]=ns.foreverLoot[2958] or {}; ns.foreverLoot[2958][1532]={1,23,1}
link(2958,1532)
ns.foreverLoot[4604]=ns.foreverLoot[4604] or {}; ns.foreverLoot[4604][1532]={2,23,2}
link(4604,1532)
add(1535,"Guerrière écarlate",6,7,0,{[1420]={31.7,46.1,31.9,47.2,32.9,46.5,33.5,48.8,35.0,49.1}})
ns.foreverLoot[2774]=ns.foreverLoot[2774] or {}; ns.foreverLoot[2774][1535]={1,3,1}
link(2774,1535)
add(1537,"Zélote écarlate",8,9,0,{[1420]={75.58,54.61,77.14,56.44,80.06,55.41,80.2,56.98,81.54,54.77}})
ns.foreverLoot[2213]=ns.foreverLoot[2213] or {}; ns.foreverLoot[2213][1537]={1,15,1}
link(2213,1537)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1537]={3,15,3}
link(2589,1537)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][1537]={1,15,1}
link(3013,1537)
ns.foreverLoot[3190]=ns.foreverLoot[3190] or {}; ns.foreverLoot[3190][1537]={1,15,1}
link(3190,1537)
ns.foreverLoot[6271]=ns.foreverLoot[6271] or {}; ns.foreverLoot[6271][1537]={1,15,1}
link(6271,1537)
ns.foreverLoot[15925]=ns.foreverLoot[15925] or {}; ns.foreverLoot[15925][1537]={1,15,1}
link(15925,1537)
add(1538,"Frère écarlate",9,10,0,{[1420]={79.4,55.26,79.59,56.28,81.56,52.62}})
ns.foreverLoot[1414]=ns.foreverLoot[1414] or {}; ns.foreverLoot[1414][1538]={1,10,1}
link(1414,1538)
ns.foreverLoot[2070]=ns.foreverLoot[2070] or {}; ns.foreverLoot[2070][1538]={1,10,1}
link(2070,1538)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1538]={3,10,4}
link(2589,1538)
add(1543,"Bondisseur Aileron noir",7,8,0,{[1420]={34.8,41.6,35.8,42.6,35.9,41.6,36.2,44.7}})
ns.foreverLoot[779]=ns.foreverLoot[779] or {}; ns.foreverLoot[779][1543]={1,1,1}
link(779,1543)
add(1544,"Oracle mineur Aileron noir",8,9,0,{[1420]={34.5,43.6,34.8,41.7,35.0,45.0,35.9,43.5,36.5,41.7}})
ns.foreverLoot[779]=ns.foreverLoot[779] or {}; ns.foreverLoot[779][1544]={1,5,1}
link(779,1544)
ns.foreverLoot[818]=ns.foreverLoot[818] or {}; ns.foreverLoot[818][1544]={1,5,1}
link(818,1544)
ns.foreverLoot[1427]=ns.foreverLoot[1427] or {}; ns.foreverLoot[1427][1544]={1,5,1}
link(1427,1544)
add(1545,"Marche-boue Aileron noir",9,10,0,{[1420]={35.9,41.6}})
ns.foreverLoot[779]=ns.foreverLoot[779] or {}; ns.foreverLoot[779][1545]={1,1,1}
link(779,1545)
ns.foreverLoot[3325]=ns.foreverLoot[3325] or {}; ns.foreverLoot[3325][1545]={1,1,1}
link(3325,1545)
add(1547,"Decrepit Darkhound",5,6,0,{[1420]={40.36,45.04,40.5,41.2,49.5,49.5,51.0,51.5,55.5,53.7,56.7,53.4,58.2,51.4,60.0,55.8,60.9,36.8,62.71,54.41,63.0,50.7,64.8,53.0,67.33,53.25,69.08,55.3,69.1,63.61}})
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][1547]={7,12,7}
link(2672,1547)
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][1547]={1,12,1}
link(3299,1547)
ns.foreverLoot[3300]=ns.foreverLoot[3300] or {}; ns.foreverLoot[3300][1547]={4,12,4}
link(3300,1547)
add(1548,"Cursed Darkhound",7,8,0,{[1420]={40.5,42.2,44.78,48.56,46.41,46.18,47.11,47.07,47.16,50.18,47.3,48.1,47.5,45.4,47.77,49.08,48.37,50.52,49.8,49.4,53.51,73.41,53.71,62.71,55.13,70.53,59.13,62.5,59.9,59.8,67.08,58.13,70.57,56.22,71.17,52.79,71.61,61.67,74.27,54.01,75.03,51.11,75.58,54.61,77.9,68.6,81.9,72.1}})
ns.foreverLoot[818]=ns.foreverLoot[818] or {}; ns.foreverLoot[818][1548]={1,17,1}
link(818,1548)
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][1548]={12,17,12}
link(2672,1548)
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][1548]={3,17,3}
link(3299,1548)
ns.foreverLoot[3300]=ns.foreverLoot[3300] or {}; ns.foreverLoot[3300][1548]={1,17,1}
link(3300,1548)
ns.foreverLoot[8178]=ns.foreverLoot[8178] or {}; ns.foreverLoot[8178][1548]={1,17,1}
link(8178,1548)
add(1551,"Ironjaw Basilisk",43,44,0,{[1434]={41.87,47.84,42.06,49.68}})
ns.foreverLoot[4093]=ns.foreverLoot[4093] or {}; ns.foreverLoot[4093][1551]={2,7,2}
link(4093,1551)
ns.foreverLoot[11386]=ns.foreverLoot[11386] or {}; ns.foreverLoot[11386][1551]={3,7,3}
link(11386,1551)
ns.foreverLoot[11387]=ns.foreverLoot[11387] or {}; ns.foreverLoot[11387][1551]={1,7,1}
link(11387,1551)
add(1553,"Greater Duskbat",6,7,0,{[1420]={41.68,42.07,43.35,46.29,44.19,48.98,44.52,47.03,46.95,50.94,46.96,57.23,47.49,46.45,47.74,55.5,47.75,49.71,47.83,45.14,48.1,44.2,49.4,48.8,51.61,49.98,52.2,48.5,52.5,63.63,56.7,53.4,57.7,56.2,60.0,55.8,62.8,57.2,64.32,52.91,65.66,52.72,66.98,57.54,67.7,56.4,67.96,53.97,69.76,54.32,71.5,64.1}})
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][1553]={5,23,5}
link(4865,1553)
ns.foreverLoot[6293]=ns.foreverLoot[6293] or {}; ns.foreverLoot[6293][1553]={2,23,2}
link(6293,1553)
ns.foreverLoot[6296]=ns.foreverLoot[6296] or {}; ns.foreverLoot[6296][1553]={2,23,2}
link(6296,1553)
ns.foreverLoot[7073]=ns.foreverLoot[7073] or {}; ns.foreverLoot[7073][1553]={2,23,2}
link(7073,1553)
ns.foreverLoot[7074]=ns.foreverLoot[7074] or {}; ns.foreverLoot[7074][1553]={7,23,7}
link(7074,1553)
ns.foreverLoot[12223]=ns.foreverLoot[12223] or {}; ns.foreverLoot[12223][1553]={9,23,9}
link(12223,1553)
add(1554,"Vampiric Duskbat",8,9,0,{[1420]={53.2,63.1,68.19,60.31,71.17,52.79,73.46,62.38,74.0,65.56,74.37,51.71,74.93,53.11,77.1,48.32,77.72,70.15,78.97,71.4,79.45,70.91,83.37,51.14}})
ns.foreverLoot[6296]=ns.foreverLoot[6296] or {}; ns.foreverLoot[6296][1554]={1,3,1}
link(6296,1554)
ns.foreverLoot[12223]=ns.foreverLoot[12223] or {}; ns.foreverLoot[12223][1554]={1,3,1}
link(12223,1554)
add(1557,"Elder Mistvale Gorilla",40,41,0,{[1434]={30.9,60.0,31.8,67.94,32.0,59.9,32.46,66.37,32.78,61.1,32.95,62.15,33.07,65.16,33.22,63.13,33.62,67.08,33.79,64.52,33.93,66.13,34.29,62.78,34.79,64.37}})
ns.foreverLoot[4096]=ns.foreverLoot[4096] or {}; ns.foreverLoot[4096][1557]={48,92,48}
link(4096,1557)
ns.foreverLoot[4097]=ns.foreverLoot[4097] or {}; ns.foreverLoot[4097][1557]={21,92,21}
link(4097,1557)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][1557]={30,42,30}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][1557]={4,42,4}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][1557]={8,42,8}
ns.foreverLoot[4636]=ns.foreverLoot[4636] or {}; ns.foreverLoot[4636][1557]={1,92,1}
link(4636,1557)
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][1557]={7,92,7}
link(5637,1557)
ns.foreverLoot[8161]=ns.foreverLoot[8161] or {}; ns.foreverLoot[8161][1557]={1,92,1}
link(8161,1557)
ns.foreverLoot[9291]=ns.foreverLoot[9291] or {}; ns.foreverLoot[9291][1557]={1,92,1}
link(9291,1557)
ns.foreverLoot[9881]=ns.foreverLoot[9881] or {}; ns.foreverLoot[9881][1557]={1,92,1}
link(9881,1557)
ns.foreverLoot[9889]=ns.foreverLoot[9889] or {}; ns.foreverLoot[9889][1557]={1,92,1}
link(9889,1557)
add(1558,"Silverback Patriarch",42,43,0,{[1434]={34.38,63.21,36.33,63.95,36.75,62.24,38.23,60.28}})
ns.foreverLoot[4096]=ns.foreverLoot[4096] or {}; ns.foreverLoot[4096][1558]={5,12,5}
link(4096,1558)
ns.foreverLoot[4099]=ns.foreverLoot[4099] or {}; ns.foreverLoot[4099][1558]={2,12,2}
link(4099,1558)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][1558]={7,18,7}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][1558]={11,18,11}
add(1561,"Bloodsail Raider",40,41,0,{[1434]={25.65,66.16,28.02,69.62,28.39,70.66,32.2,71.93,32.9,73.95,33.81,73.38}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][1561]={3,7,7}
link(4306,1561)
ns.foreverLoot[9260]=ns.foreverLoot[9260] or {}; ns.foreverLoot[9260][1561]={1,7,1}
link(9260,1561)
add(1562,"Bloodsail Mage",40,41,0,{[1434]={25.7,66.52,26.75,67.41,27.47,69.51,29.3,71.7,31.96,72.27,33.06,73.63}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][1562]={1,6,1}
link(1708,1562)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][1562]={3,6,6}
link(4306,1562)
add(1563,"Bloodsail Swashbuckler",42,43,0,{[1434]={22.77,55.01,23.55,53.57,23.86,54.83,27.11,83.79,27.9,82.56,29.19,81.12,29.66,87.3,29.84,81.88,30.03,80.54,32.05,79.52,33.74,86.01}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][1563]={1,18,1}
link(1645,1563)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][1563]={4,18,5}
link(4306,1563)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][1563]={2,18,4}
link(4338,1563)
ns.foreverLoot[9260]=ns.foreverLoot[9260] or {}; ns.foreverLoot[9260][1563]={1,18,1}
link(9260,1563)
add(1564,"Bloodsail Warlock",42,43,0,{[1434]={23.16,54.86,26.59,83.46,27.34,82.45,29.78,87.41,29.85,80.58,31.95,79.1,33.1,77.44,33.68,86.3}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][1564]={2,21,4}
link(4306,1564)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][1564]={5,21,9}
link(4338,1564)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][1564]={1,21,1}
link(6149,1564)
add(1565,"Bloodsail Sea Dog",44,45,0,{[1434]={29.46,89.13,30.65,90.35,31.57,53.74,32.0,55.51,32.61,56.41,33.29,88.34,33.91,87.39}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][1565]={1,32,1}
link(1645,1565)
ns.foreverLoot[3927]=ns.foreverLoot[3927] or {}; ns.foreverLoot[3927][1565]={2,32,2}
link(3927,1565)
ns.foreverLoot[4002]=ns.foreverLoot[4002] or {}; ns.foreverLoot[4002][1565]={1,32,1}
link(4002,1565)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][1565]={2,32,2}
link(4306,1565)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][1565]={7,32,10}
link(4338,1565)
ns.foreverLoot[4421]=ns.foreverLoot[4421] or {}; ns.foreverLoot[4421][1565]={1,32,1}
link(4421,1565)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][1565]={1,32,1}
link(6149,1565)
ns.foreverLoot[7529]=ns.foreverLoot[7529] or {}; ns.foreverLoot[7529][1565]={1,32,1}
link(7529,1565)
ns.foreverLoot[9260]=ns.foreverLoot[9260] or {}; ns.foreverLoot[9260][1565]={1,32,1}
link(9260,1565)
ns.foreverLoot[12682]=ns.foreverLoot[12682] or {}; ns.foreverLoot[12682][1565]={1,32,1}
link(12682,1565)
add(1653,"Bloodsail Elder Magus",44,45,0,{[1434]={29.41,89.03,30.64,89.73,31.77,54.0,31.98,55.18,32.61,56.4,33.54,88.11}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][1653]={1,40,1}
link(1645,1653)
ns.foreverLoot[3927]=ns.foreverLoot[3927] or {}; ns.foreverLoot[3927][1653]={4,40,4}
link(3927,1653)
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][1653]={1,40,1}
link(3928,1653)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][1653]={4,40,7}
link(4306,1653)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][1653]={8,40,14}
link(4338,1653)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][1653]={1,40,1}
link(6149,1653)
ns.foreverLoot[9260]=ns.foreverLoot[9260] or {}; ns.foreverLoot[9260][1653]={2,40,2}
link(9260,1653)
ns.foreverLoot[10320]=ns.foreverLoot[10320] or {}; ns.foreverLoot[10320][1653]={1,40,1}
link(10320,1653)
ns.foreverLoot[262889]=ns.foreverLoot[262889] or {}; ns.foreverLoot[262889][1653]={1,40,1}
link(262889,1653)
add(1655,"Nissa Agamand",10,10,0,{[1420]={49.5,35.7}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1655]={1,1,1}
link(2589,1655)
add(1667,"Meven Korgal",5,5,0,{[1420]={36.51,68.72,37.44,68.67}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][1667]={1,6,1}
link(159,1667)
ns.foreverLoot[1370]=ns.foreverLoot[1370] or {}; ns.foreverLoot[1370][1667]={1,6,1}
link(1370,1667)
ns.foreverLoot[1378]=ns.foreverLoot[1378] or {}; ns.foreverLoot[1378][1667]={1,6,1}
link(1378,1667)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1667]={1,6,1}
link(2589,1667)
ns.foreverLoot[2654]=ns.foreverLoot[2654] or {}; ns.foreverLoot[2654][1667]={1,6,1}
link(2654,1667)
ns.foreverLoot[4496]=ns.foreverLoot[4496] or {}; ns.foreverLoot[4496][1667]={1,6,1}
link(4496,1667)
add(1674,"Gnoll Poil-Putride",6,7,0,{[1420]={57.2,36.2,57.84,39.06,58.5,41.7,58.8,35.9,59.0,44.2,59.2,39.3,59.7,34.7}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][1674]={1,6,1}
link(159,1674)
ns.foreverLoot[1422]=ns.foreverLoot[1422] or {}; ns.foreverLoot[1422][1674]={1,6,1}
link(1422,1674)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1674]={3,6,4}
link(2589,1674)
add(1675,"Bâtard Poil-Putride",7,8,0,{[1420]={57.02,35.69,57.94,34.92,58.02,32.21,58.2,33.7,58.36,30.98,58.7,35.9,59.2,39.3,59.6,34.4,59.9,36.1}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][1675]={1,14,1}
link(159,1675)
ns.foreverLoot[1417]=ns.foreverLoot[1417] or {}; ns.foreverLoot[1417][1675]={1,14,1}
link(1417,1675)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1675]={3,14,5}
link(2589,1675)
ns.foreverLoot[2773]=ns.foreverLoot[2773] or {}; ns.foreverLoot[2773][1675]={1,14,1}
link(2773,1675)
ns.foreverLoot[4604]=ns.foreverLoot[4604] or {}; ns.foreverLoot[4604][1675]={1,14,1}
link(4604,1675)
add(1689,"Scarred Crag Boar",9,10,0,{[1426]={71.35,54.46,73.54,55.42,85.41,50.21,86.54,50.06,86.86,46.95}})
ns.foreverLoot[768]=ns.foreverLoot[768] or {}; ns.foreverLoot[768][1689]={1,5,1}
link(768,1689)
ns.foreverLoot[769]=ns.foreverLoot[769] or {}; ns.foreverLoot[769][1689]={2,5,2}
link(769,1689)
ns.foreverLoot[771]=ns.foreverLoot[771] or {}; ns.foreverLoot[771][1689]={1,5,1}
link(771,1689)
ns.foreverLoot[2886]=ns.foreverLoot[2886] or {}; ns.foreverLoot[2886][1689]={4,5,4}
link(2886,1689)
ns.foreverLoot[3171]=ns.foreverLoot[3171] or {}; ns.foreverLoot[3171][1689]={2,5,2}
link(3171,1689)
add(1713,"Elder Shadowmaw Panther",42,42,0,{[1434]={31.66,59.2,36.49,55.58}})
ns.foreverLoot[1688]=ns.foreverLoot[1688] or {}; ns.foreverLoot[1688][1713]={1,1,1}
link(1688,1713)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][1713]={1,1,1}
add(1725,"Defias Watchman",17,18,1,{[1415]={41.04,79.68}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1725]={1,4,4}
link(2589,1725)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][1725]={1,4,3}
link(2592,1725)
ns.foreverLoot[7997]=ns.foreverLoot[7997] or {}; ns.foreverLoot[7997][1725]={1,4,1}
link(7997,1725)
add(1727,"Defias Worker",16,17,0,{[1415]={41.07,79.76}})
ns.foreverLoot[414]=ns.foreverLoot[414] or {}; ns.foreverLoot[414][1727]={1,12,1}
link(414,1727)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1727]={1,12,2}
link(2589,1727)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][1727]={1,12,1}
link(2592,1727)
ns.foreverLoot[2771]=ns.foreverLoot[2771] or {}; ns.foreverLoot[2771][1727]={1,12,5}
link(2771,1727)
ns.foreverLoot[2974]=ns.foreverLoot[2974] or {}; ns.foreverLoot[2974][1727]={1,12,1}
link(2974,1727)
add(1753,"Œil-de-ver",10,10,0,{[1420]={58.58,31.14}})
ns.foreverLoot[1412]=ns.foreverLoot[1412] or {}; ns.foreverLoot[1412][1753]={1,2,1}
link(1412,1753)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1753]={1,2,2}
link(2589,1753)
add(1756,"Stormwind Royal Guard",60,60,1,{[1453]={73.33,46.36,74.12,45.4,75.18,30.41,75.84,43.34,79.77,38.02,79.88,39.7}})
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][1756]={5,8,6}
ns.foreverSkinning[15416]=ns.foreverSkinning[15416] or {}; ns.foreverSkinning[15416][1756]={3,8,3}
add(1765,"Worg",10,11,0,{[1421]={46.32,44.54,46.75,45.52,48.06,48.03,65.48,5.22,67.93,4.84,68.3,6.7,68.9,8.1}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][1765]={2,4,2}
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][1765]={5,5,5}
link(2672,1765)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][1765]={2,4,2}
add(1766,"Mottled Worg",11,12,0,{[1421]={59.5,8.8,60.62,11.25}})
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][1766]={4,4,4}
link(2672,1766)
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][1766]={1,4,1}
link(3299,1766)
add(1767,"Vile Fin Shredder",12,13,0,{[1421]={55.55,26.93,56.94,22.69,57.32,24.44,57.43,21.24,57.8,18.46,59.03,17.92,59.79,16.75,60.72,14.67,61.64,13.54,63.68,12.45,64.91,11.54}})
ns.foreverLoot[730]=ns.foreverLoot[730] or {}; ns.foreverLoot[730][1767]={19,44,19}
link(730,1767)
ns.foreverLoot[1179]=ns.foreverLoot[1179] or {}; ns.foreverLoot[1179][1767]={2,44,2}
link(1179,1767)
ns.foreverLoot[1731]=ns.foreverLoot[1731] or {}; ns.foreverLoot[1731][1767]={1,44,1}
link(1731,1767)
ns.foreverLoot[1733]=ns.foreverLoot[1733] or {}; ns.foreverLoot[1733][1767]={1,44,1}
link(1733,1767)
ns.foreverLoot[2215]=ns.foreverLoot[2215] or {}; ns.foreverLoot[2215][1767]={1,44,1}
link(2215,1767)
ns.foreverLoot[3652]=ns.foreverLoot[3652] or {}; ns.foreverLoot[3652][1767]={1,44,1}
link(3652,1767)
ns.foreverLoot[5523]=ns.foreverLoot[5523] or {}; ns.foreverLoot[5523][1767]={11,44,11}
link(5523,1767)
ns.foreverLoot[6289]=ns.foreverLoot[6289] or {}; ns.foreverLoot[6289][1767]={2,44,3}
link(6289,1767)
add(1768,"Chasse-marée Aileron noir",13,14,0,{[1421]={56.01,26.83,56.15,28.5,57.06,25.73,57.37,22.49,57.38,19.1,57.38,24.55,58.92,17.9,60.35,17.52,60.87,16.44,61.45,14.43}})
ns.foreverLoot[730]=ns.foreverLoot[730] or {}; ns.foreverLoot[730][1768]={16,44,16}
link(730,1768)
ns.foreverLoot[1179]=ns.foreverLoot[1179] or {}; ns.foreverLoot[1179][1768]={1,44,1}
link(1179,1768)
ns.foreverLoot[1498]=ns.foreverLoot[1498] or {}; ns.foreverLoot[1498][1768]={1,44,1}
link(1498,1768)
ns.foreverLoot[1499]=ns.foreverLoot[1499] or {}; ns.foreverLoot[1499][1768]={1,44,1}
link(1499,1768)
ns.foreverLoot[1504]=ns.foreverLoot[1504] or {}; ns.foreverLoot[1504][1768]={1,44,1}
link(1504,1768)
ns.foreverLoot[1509]=ns.foreverLoot[1509] or {}; ns.foreverLoot[1509][1768]={1,44,1}
link(1509,1768)
ns.foreverLoot[1511]=ns.foreverLoot[1511] or {}; ns.foreverLoot[1511][1768]={1,44,1}
link(1511,1768)
ns.foreverLoot[1512]=ns.foreverLoot[1512] or {}; ns.foreverLoot[1512][1768]={1,44,1}
link(1512,1768)
ns.foreverLoot[1734]=ns.foreverLoot[1734] or {}; ns.foreverLoot[1734][1768]={1,44,1}
link(1734,1768)
ns.foreverLoot[2763]=ns.foreverLoot[2763] or {}; ns.foreverLoot[2763][1768]={1,44,1}
link(2763,1768)
ns.foreverLoot[3375]=ns.foreverLoot[3375] or {}; ns.foreverLoot[3375][1768]={1,44,1}
link(3375,1768)
ns.foreverLoot[3643]=ns.foreverLoot[3643] or {}; ns.foreverLoot[3643][1768]={1,44,1}
link(3643,1768)
ns.foreverLoot[4567]=ns.foreverLoot[4567] or {}; ns.foreverLoot[4567][1768]={1,44,1}
link(4567,1768)
ns.foreverLoot[5523]=ns.foreverLoot[5523] or {}; ns.foreverLoot[5523][1768]={19,44,19}
link(5523,1768)
ns.foreverLoot[6289]=ns.foreverLoot[6289] or {}; ns.foreverLoot[6289][1768]={2,44,4}
link(6289,1768)
add(1769,"Moonrage Whitescalp",10,11,0,{[1421]={48.27,40.52,49.24,34.08,49.25,36.9,50.1,40.28,50.29,39.08,51.5,42.49,51.56,25.22,51.72,44.56,54.57,45.19}})
ns.foreverLoot[1416]=ns.foreverLoot[1416] or {}; ns.foreverLoot[1416][1769]={1,10,1}
link(1416,1769)
ns.foreverLoot[2214]=ns.foreverLoot[2214] or {}; ns.foreverLoot[2214][1769]={1,10,1}
link(2214,1769)
ns.foreverLoot[2773]=ns.foreverLoot[2773] or {}; ns.foreverLoot[2773][1769]={1,10,1}
link(2773,1769)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][1769]={2,2,2}
ns.foreverLoot[3643]=ns.foreverLoot[3643] or {}; ns.foreverLoot[3643][1769]={1,10,1}
link(3643,1769)
ns.foreverLoot[6519]=ns.foreverLoot[6519] or {}; ns.foreverLoot[6519][1769]={1,10,1}
link(6519,1769)
add(1770,"Moonrage Darkrunner",11,12,0,{[1421]={52.79,28.58}})
ns.foreverLoot[2287]=ns.foreverLoot[2287] or {}; ns.foreverLoot[2287][1770]={1,2,1}
link(2287,1770)
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][1770]={4,4,4}
add(1778,"Ferocious Grizzled Bear",11,12,0,{[1421]={44.97,47.82,46.18,26.13,46.89,45.53,46.97,32.28,47.16,19.27,47.35,23.98,50.1,36.47,50.3,42.69,51.01,38.19,51.02,45.93,51.31,42.87,51.72,47.88,53.38,46.86,53.58,39.33,54.71,44.19}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][1778]={1,1,1}
ns.foreverLoot[2940]=ns.foreverLoot[2940] or {}; ns.foreverLoot[2940][1778]={2,19,2}
link(2940,1778)
ns.foreverLoot[2967]=ns.foreverLoot[2967] or {}; ns.foreverLoot[2967][1778]={1,19,1}
link(2967,1778)
ns.foreverLoot[3169]=ns.foreverLoot[3169] or {}; ns.foreverLoot[3169][1778]={3,19,3}
link(3169,1778)
ns.foreverLoot[3170]=ns.foreverLoot[3170] or {}; ns.foreverLoot[3170][1778]={4,19,4}
link(3170,1778)
ns.foreverLoot[3173]=ns.foreverLoot[3173] or {}; ns.foreverLoot[3173][1778]={13,19,13}
link(3173,1778)
ns.foreverLoot[5635]=ns.foreverLoot[5635] or {}; ns.foreverLoot[5635][1778]={1,19,1}
link(5635,1778)
ns.foreverLoot[11406]=ns.foreverLoot[11406] or {}; ns.foreverLoot[11406][1778]={1,19,1}
link(11406,1778)
add(1780,"Rôdeuse des sous-bois",12,13,0,{[1421]={35.36,12.24,35.65,14.2,37.02,15.34}})
ns.foreverLoot[3167]=ns.foreverLoot[3167] or {}; ns.foreverLoot[3167][1780]={4,8,4}
link(3167,1780)
ns.foreverLoot[3174]=ns.foreverLoot[3174] or {}; ns.foreverLoot[3174][1780]={1,8,1}
link(3174,1780)
ns.foreverLoot[5465]=ns.foreverLoot[5465] or {}; ns.foreverLoot[5465][1780]={4,8,7}
link(5465,1780)
add(1781,"Rampant des brumes",13,14,0,{[1421]={35.42,10.6}})
ns.foreverLoot[3167]=ns.foreverLoot[3167] or {}; ns.foreverLoot[3167][1781]={3,8,3}
link(3167,1781)
ns.foreverLoot[3174]=ns.foreverLoot[3174] or {}; ns.foreverLoot[3174][1781]={2,8,2}
link(3174,1781)
ns.foreverLoot[4293]=ns.foreverLoot[4293] or {}; ns.foreverLoot[4293][1781]={1,8,1}
link(4293,1781)
ns.foreverLoot[5465]=ns.foreverLoot[5465] or {}; ns.foreverLoot[5465][1781]={5,8,7}
link(5465,1781)
add(1783,"Skeletal Flayer",50,51,0,{[1422]={38.4,53.63,38.49,55.04,46.82,80.43,47.08,81.75,48.27,82.34,48.97,80.51,49.81,76.78,49.9,75.58,50.3,80.26,50.85,75.67,50.97,77.06}})
ns.foreverLoot[7972]=ns.foreverLoot[7972] or {}; ns.foreverLoot[7972][1783]={2,16,2}
link(7972,1783)
ns.foreverLoot[9296]=ns.foreverLoot[9296] or {}; ns.foreverLoot[9296][1783]={1,16,1}
link(9296,1783)
ns.foreverLoot[13816]=ns.foreverLoot[13816] or {}; ns.foreverLoot[13816][1783]={1,16,1}
link(13816,1783)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][1783]={5,16,8}
link(14047,1783)
add(1784,"Skeletal Sorcerer",51,52,0,{[1422]={36.03,58.58,37.6,57.33,38.52,53.88,38.76,55.23,53.94,79.71}})
ns.foreverLoot[7972]=ns.foreverLoot[7972] or {}; ns.foreverLoot[7972][1784]={1,9,1}
link(7972,1784)
ns.foreverLoot[8948]=ns.foreverLoot[8948] or {}; ns.foreverLoot[8948][1784]={1,9,1}
link(8948,1784)
ns.foreverLoot[13443]=ns.foreverLoot[13443] or {}; ns.foreverLoot[13443][1784]={1,9,1}
link(13443,1784)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][1784]={3,9,4}
link(14047,1784)
ns.foreverLoot[252930]=ns.foreverLoot[252930] or {}; ns.foreverLoot[252930][1784]={1,9,1}
link(252930,1784)
ns.foreverLoot[281016]=ns.foreverLoot[281016] or {}; ns.foreverLoot[281016][1784]={1,9,1}
link(281016,1784)
add(1787,"Skeletal Executioner",54,55,0,{[1422]={39.62,67.25,43.02,63.52,44.3,62.78,46.88,70.94,48.52,70.2,49.63,66.46}})
ns.foreverLoot[13819]=ns.foreverLoot[13819] or {}; ns.foreverLoot[13819][1787]={1,7,1}
link(13819,1787)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][1787]={3,7,3}
link(14047,1787)
add(1789,"Skeletal Acolyte",55,56,0,{[1422]={39.68,69.02,39.71,67.83,44.49,70.99,46.63,69.08,46.63,70.66,48.17,71.42,48.65,70.25}})
ns.foreverLoot[7972]=ns.foreverLoot[7972] or {}; ns.foreverLoot[7972][1789]={1,9,1}
link(7972,1789)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][1789]={3,9,6}
link(14047,1789)
add(1791,"Slavering Ghoul",50,52,0,{[1422]={38.48,54.64,48.31,82.31,50.03,75.47,50.3,77.52,50.85,75.67,54.57,79.52}})
ns.foreverLoot[3974]=ns.foreverLoot[3974] or {}; ns.foreverLoot[3974][1791]={1,11,1}
link(3974,1791)
ns.foreverLoot[6530]=ns.foreverLoot[6530] or {}; ns.foreverLoot[6530][1791]={2,11,2}
link(6530,1791)
ns.foreverLoot[7972]=ns.foreverLoot[7972] or {}; ns.foreverLoot[7972][1791]={1,11,1}
link(7972,1791)
ns.foreverLoot[8948]=ns.foreverLoot[8948] or {}; ns.foreverLoot[8948][1791]={1,11,1}
link(8948,1791)
ns.foreverLoot[10067]=ns.foreverLoot[10067] or {}; ns.foreverLoot[10067][1791]={1,11,1}
link(10067,1791)
ns.foreverLoot[13816]=ns.foreverLoot[13816] or {}; ns.foreverLoot[13816][1791]={1,11,1}
link(13816,1791)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][1791]={2,11,4}
link(14047,1791)
add(1793,"Rotting Ghoul",54,55,0,{[1422]={50.29,60.68,52.82,63.27}})
ns.foreverLoot[6530]=ns.foreverLoot[6530] or {}; ns.foreverLoot[6530][1793]={1,5,1}
link(6530,1793)
ns.foreverLoot[7972]=ns.foreverLoot[7972] or {}; ns.foreverLoot[7972][1793]={1,5,1}
link(7972,1793)
add(1794,"Soulless Ghoul",54,55,0,{[1422]={40.48,67.83,40.78,66.13,42.4,68.42,44.33,62.9,47.77,70.96,48.23,68.41,49.58,67.31,49.61,68.91}})
ns.foreverLoot[6530]=ns.foreverLoot[6530] or {}; ns.foreverLoot[6530][1794]={3,11,3}
link(6530,1794)
ns.foreverLoot[8948]=ns.foreverLoot[8948] or {}; ns.foreverLoot[8948][1794]={1,11,1}
link(8948,1794)
ns.foreverLoot[13443]=ns.foreverLoot[13443] or {}; ns.foreverLoot[13443][1794]={1,11,1}
link(13443,1794)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][1794]={2,11,4}
link(14047,1794)
add(1795,"Searing Ghoul",55,56,0,{[1422]={38.52,68.7,39.48,66.83,41.15,66.8,42.32,68.66,45.92,71.45,47.03,65.54,48.01,70.8,48.89,68.75,49.3,70.07,49.51,65.52}})
ns.foreverLoot[3992]=ns.foreverLoot[3992] or {}; ns.foreverLoot[3992][1795]={1,15,1}
link(3992,1795)
ns.foreverLoot[6530]=ns.foreverLoot[6530] or {}; ns.foreverLoot[6530][1795]={6,15,6}
link(6530,1795)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][1795]={4,15,5}
link(14047,1795)
add(1796,"Freezing Ghoul",55,56,0,{[1422]={50.29,60.68,51.11,62.03}})
ns.foreverLoot[6530]=ns.foreverLoot[6530] or {}; ns.foreverLoot[6530][1796]={1,2,1}
link(6530,1796)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][1796]={1,2,2}
link(14047,1796)
add(1797,"Giant Grizzled Bear",12,13,0,{[1421]={47.43,19.86,50.58,66.64,51.06,62.16,51.34,68.53,51.61,53.97,52.28,58.44,52.55,50.85,52.85,58.51,52.85,61.71,54.03,56.42,54.95,66.06,55.34,52.06}})
ns.foreverSkinning[783]=ns.foreverSkinning[783] or {}; ns.foreverSkinning[783][1797]={1,5,1}
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][1797]={4,5,4}
ns.foreverLoot[3169]=ns.foreverLoot[3169] or {}; ns.foreverLoot[3169][1797]={4,13,4}
link(3169,1797)
ns.foreverLoot[3170]=ns.foreverLoot[3170] or {}; ns.foreverLoot[3170][1797]={5,13,5}
link(3170,1797)
ns.foreverLoot[3173]=ns.foreverLoot[3173] or {}; ns.foreverLoot[3173][1797]={7,13,7}
link(3173,1797)
ns.foreverLoot[4577]=ns.foreverLoot[4577] or {}; ns.foreverLoot[4577][1797]={1,13,1}
link(4577,1797)
ns.foreverLoot[11406]=ns.foreverLoot[11406] or {}; ns.foreverLoot[11406][1797]={1,13,1}
link(11406,1797)
add(1815,"Diseased Black Bear",51,52,0,{[1422]={29.7,55.39,29.82,59.28,30.5,60.3,31.14,54.93,32.43,55.54,33.91,53.41,34.28,55.31,34.43,56.31}})
ns.foreverLoot[11408]=ns.foreverLoot[11408] or {}; ns.foreverLoot[11408][1815]={2,11,2}
link(11408,1815)
ns.foreverLoot[11409]=ns.foreverLoot[11409] or {}; ns.foreverLoot[11409][1815]={4,11,4}
link(11409,1815)
ns.foreverLoot[11410]=ns.foreverLoot[11410] or {}; ns.foreverLoot[11410][1815]={3,11,3}
link(11410,1815)
ns.foreverLoot[11411]=ns.foreverLoot[11411] or {}; ns.foreverLoot[11411][1815]={2,11,2}
link(11411,1815)
add(1817,"Diseased Wolf",53,54,0,{[1422]={43.07,46.5,43.89,57.81,44.14,46.48,45.15,46.88,45.74,45.34,45.85,48.24,48.15,44.28,49.44,47.31,50.93,58.29}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][1817]={2,11,2}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][1817]={3,7,3}
link(4583,1817)
ns.foreverLoot[4584]=ns.foreverLoot[4584] or {}; ns.foreverLoot[4584][1817]={1,7,1}
link(4584,1817)
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][1817]={1,11,1}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][1817]={7,11,7}
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][1817]={4,7,4}
link(12203,1817)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][1817]={1,11,3}
add(1821,"Carrion Lurker",52,53,0,{[1422]={42.87,48.44,45.04,46.9,46.68,47.81,47.84,43.46,50.33,37.3}})
ns.foreverLoot[1074]=ns.foreverLoot[1074] or {}; ns.foreverLoot[1074][1821]={1,6,1}
link(1074,1821)
ns.foreverLoot[4337]=ns.foreverLoot[4337] or {}; ns.foreverLoot[4337][1821]={1,6,1}
link(4337,1821)
ns.foreverLoot[4585]=ns.foreverLoot[4585] or {}; ns.foreverLoot[4585][1821]={3,6,3}
link(4585,1821)
ns.foreverLoot[12205]=ns.foreverLoot[12205] or {}; ns.foreverLoot[12205][1821]={1,6,1}
link(12205,1821)
ns.foreverLoot[14227]=ns.foreverLoot[14227] or {}; ns.foreverLoot[14227][1821]={2,6,5}
link(14227,1821)
add(1822,"Venom Mist Lurker",50,51,0,{[1422]={30.11,56.53,31.34,54.65,31.56,56.74,32.45,55.65,33.66,55.83,33.76,60.58,35.22,53.1}})
ns.foreverLoot[1074]=ns.foreverLoot[1074] or {}; ns.foreverLoot[1074][1822]={3,15,3}
link(1074,1822)
ns.foreverLoot[4337]=ns.foreverLoot[4337] or {}; ns.foreverLoot[4337][1822]={2,15,2}
link(4337,1822)
ns.foreverLoot[4585]=ns.foreverLoot[4585] or {}; ns.foreverLoot[4585][1822]={5,15,5}
link(4585,1822)
ns.foreverLoot[10285]=ns.foreverLoot[10285] or {}; ns.foreverLoot[10285][1822]={2,15,2}
link(10285,1822)
ns.foreverLoot[12205]=ns.foreverLoot[12205] or {}; ns.foreverLoot[12205][1822]={8,15,8}
link(12205,1822)
ns.foreverLoot[14227]=ns.foreverLoot[14227] or {}; ns.foreverLoot[14227][1822]={1,15,2}
link(14227,1822)
ns.foreverLoot[248698]=ns.foreverLoot[248698] or {}; ns.foreverLoot[248698][1822]={1,15,1}
link(248698,1822)
add(1826,"Mage écarlate",55,56,0,{[1422]={53.56,36.84}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][1826]={2,2,2}
link(14047,1826)
add(1831,"Chasseresse écarlate",52,53,0,{[1422]={40.58,51.36,42.0,50.79}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][1831]={3,9,4}
link(14047,1831)
add(1833,"Chevalier écarlate",54,55,0,{[1422]={47.65,34.06,47.95,33.08,48.27,31.7,51.05,39.67}})
ns.foreverLoot[8932]=ns.foreverLoot[8932] or {}; ns.foreverLoot[8932][1833]={1,6,1}
link(8932,1833)
ns.foreverLoot[13443]=ns.foreverLoot[13443] or {}; ns.foreverLoot[13443][1833]={1,6,1}
link(13443,1833)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][1833]={4,6,6}
link(14047,1833)
ns.foreverLoot[248697]=ns.foreverLoot[248697] or {}; ns.foreverLoot[248697][1833]={1,6,1}
link(248697,1833)
add(1835,"Conjureur écarlate",53,54,0,{[1422]={39.9,53.41,40.1,50.79,40.73,52.44}})
ns.foreverLoot[8932]=ns.foreverLoot[8932] or {}; ns.foreverLoot[8932][1835]={1,17,1}
link(8932,1835)
ns.foreverLoot[13443]=ns.foreverLoot[13443] or {}; ns.foreverLoot[13443][1835]={1,17,1}
link(13443,1835)
ns.foreverLoot[13821]=ns.foreverLoot[13821] or {}; ns.foreverLoot[13821][1835]={1,17,1}
link(13821,1835)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][1835]={3,17,4}
link(14047,1835)
add(1867,"Dalaran Apprentice",13,14,0,{[1421]={49.18,68.99,50.43,60.64,51.98,65.35,52.21,68.38,52.28,64.26,52.45,56.45,54.71,61.95,55.98,75.52}})
ns.foreverLoot[414]=ns.foreverLoot[414] or {}; ns.foreverLoot[414][1867]={1,8,1}
link(414,1867)
ns.foreverLoot[1731]=ns.foreverLoot[1731] or {}; ns.foreverLoot[1731][1867]={1,8,1}
link(1731,1867)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1867]={2,8,3}
link(2589,1867)
add(1868,"Serviteur Ravenclaw",13,14,0,{[1421]={52.33,33.26,52.6,35.0}})
ns.foreverLoot[1735]=ns.foreverLoot[1735] or {}; ns.foreverLoot[1735][1868]={1,1,1}
link(1735,1868)
ns.foreverLoot[9742]=ns.foreverLoot[9742] or {}; ns.foreverLoot[9742][1868]={1,1,1}
link(9742,1868)
add(1884,"Bûcheronne écarlate",54,56,0,{[1422]={46.08,32.65,47.9,33.39,48.23,31.81}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][1884]={2,8,3}
link(14047,1884)
ns.foreverLoot[248699]=ns.foreverLoot[248699] or {}; ns.foreverLoot[248699][1884]={1,8,1}
link(248699,1884)
add(1888,"Dalaran Watcher",18,19,0,{[1421]={56.19,78.3,60.05,75.89,61.26,76.18}})
ns.foreverLoot[1738]=ns.foreverLoot[1738] or {}; ns.foreverLoot[1738][1888]={1,4,1}
link(1738,1888)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1888]={1,4,3}
link(2589,1888)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][1888]={1,4,2}
link(2592,1888)
add(1890,"Squelette Cliquethorax",2,3,0,{[1420]={31.59,60.45,31.7,63.3,32.57,61.66,32.86,60.01,33.01,63.16,33.66,60.69,34.05,63.03,34.15,61.85,34.51,64.69,35.6,64.3}})
ns.foreverLoot[1366]=ns.foreverLoot[1366] or {}; ns.foreverLoot[1366][1890]={1,15,1}
link(1366,1890)
ns.foreverLoot[1369]=ns.foreverLoot[1369] or {}; ns.foreverLoot[1369][1890]={1,15,1}
link(1369,1890)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1890]={5,15,5}
link(2589,1890)
ns.foreverLoot[2653]=ns.foreverLoot[2653] or {}; ns.foreverLoot[2653][1890]={1,15,1}
link(2653,1890)
add(1907,"Naga Explorer",43,44,0,{[1434]={24.22,62.45,24.57,64.66,24.6,63.64,24.82,59.89,24.86,61.01,25.81,63.26,25.94,61.06,26.11,62.12,26.22,59.81,26.93,61.16,27.04,59.13,27.31,63.06,28.13,64.18}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][1907]={1,81,1}
link(1645,1907)
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][1907]={2,81,2}
link(3928,1907)
ns.foreverLoot[4019]=ns.foreverLoot[4019] or {}; ns.foreverLoot[4019][1907]={1,81,1}
link(4019,1907)
ns.foreverLoot[4419]=ns.foreverLoot[4419] or {}; ns.foreverLoot[4419][1907]={1,81,1}
link(4419,1907)
ns.foreverLoot[4603]=ns.foreverLoot[4603] or {}; ns.foreverLoot[4603][1907]={3,81,8}
link(4603,1907)
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][1907]={28,81,28}
link(7973,1907)
ns.foreverLoot[17058]=ns.foreverLoot[17058] or {}; ns.foreverLoot[17058][1907]={30,81,30}
link(17058,1907)
ns.foreverLoot[248692]=ns.foreverLoot[248692] or {}; ns.foreverLoot[248692][1907]={1,81,1}
link(248692,1907)
ns.foreverLoot[251395]=ns.foreverLoot[251395] or {}; ns.foreverLoot[251395][1907]={5,81,5}
link(251395,1907)
add(1912,"Dalaran Protector",14,15,0,{[1421]={56.28,58.97}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1912]={2,4,4}
link(2589,1912)
ns.foreverLoot[4569]=ns.foreverLoot[4569] or {}; ns.foreverLoot[4569][1912]={1,4,1}
link(4569,1912)
ns.foreverLoot[5110]=ns.foreverLoot[5110] or {}; ns.foreverLoot[5110][1912]={1,4,1}
link(5110,1912)
add(1919,"Samuel Fipps",5,5,0,{[1420]={36.67,61.65}})
ns.foreverLoot[2651]=ns.foreverLoot[2651] or {}; ns.foreverLoot[2651][1919]={1,2,1}
link(2651,1919)
add(1922,"Gray Forest Wolf",7,8,0,{[1429]={41.92,67.21,58.67,62.59,59.18,64.29,59.29,65.75,60.82,62.82,61.54,66.4,63.04,63.55,63.42,64.71,66.29,68.96,69.41,67.92,74.44,63.13}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][1922]={8,14,8}
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][1922]={12,16,12}
link(2672,1922)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][1922]={6,14,6}
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][1922]={3,16,3}
link(3299,1922)
ns.foreverLoot[3300]=ns.foreverLoot[3300] or {}; ns.foreverLoot[3300][1922]={3,16,3}
link(3300,1922)
add(1941,"Profanateur Poil-Putride",6,7,0,{[1420]={52.96,41.94,53.8,44.8,53.9,43.8,54.37,42.4,55.52,42.63,55.6,39.2,55.72,40.61,56.36,46.43,56.72,44.28,58.0,42.3,58.1,41.3}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][1941]={1,26,1}
link(159,1941)
ns.foreverLoot[1411]=ns.foreverLoot[1411] or {}; ns.foreverLoot[1411][1941]={1,26,1}
link(1411,1941)
ns.foreverLoot[1415]=ns.foreverLoot[1415] or {}; ns.foreverLoot[1415][1941]={1,26,1}
link(1415,1941)
ns.foreverLoot[1425]=ns.foreverLoot[1425] or {}; ns.foreverLoot[1425][1941]={2,26,2}
link(1425,1941)
ns.foreverLoot[2213]=ns.foreverLoot[2213] or {}; ns.foreverLoot[2213][1941]={1,26,1}
link(2213,1941)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1941]={6,26,9}
link(2589,1941)
ns.foreverLoot[2642]=ns.foreverLoot[2642] or {}; ns.foreverLoot[2642][1941]={1,26,1}
link(2642,1941)
ns.foreverLoot[2646]=ns.foreverLoot[2646] or {}; ns.foreverLoot[2646][1941]={1,26,1}
link(2646,1941)
ns.foreverLoot[2648]=ns.foreverLoot[2648] or {}; ns.foreverLoot[2648][1941]={1,26,1}
link(2648,1941)
ns.foreverLoot[4604]=ns.foreverLoot[4604] or {}; ns.foreverLoot[4604][1941]={3,26,3}
link(4604,1941)
add(1953,"Furtif lacustre",15,16,0,{[1421]={69.98,33.61,70.52,37.11,71.23,34.28,71.48,35.58,72.1,37.13,72.96,34.42}})
ns.foreverLoot[785]=ns.foreverLoot[785] or {}; ns.foreverLoot[785][1953]={1,14,1}
link(785,1953)
ns.foreverLoot[1512]=ns.foreverLoot[1512] or {}; ns.foreverLoot[1512][1953]={1,14,1}
link(1512,1953)
ns.foreverLoot[1514]=ns.foreverLoot[1514] or {}; ns.foreverLoot[1514][1953]={1,14,1}
link(1514,1953)
ns.foreverLoot[1732]=ns.foreverLoot[1732] or {}; ns.foreverLoot[1732][1953]={1,14,1}
link(1732,1953)
ns.foreverLoot[2452]=ns.foreverLoot[2452] or {}; ns.foreverLoot[2452][1953]={1,14,1}
link(2452,1953)
ns.foreverLoot[2455]=ns.foreverLoot[2455] or {}; ns.foreverLoot[2455][1953]={1,14,1}
link(2455,1953)
add(1954,"Ancien Furtif lacustre",16,17,0,{[1421]={71.55,36.33,72.81,36.01}})
ns.foreverLoot[1741]=ns.foreverLoot[1741] or {}; ns.foreverLoot[1741][1954]={1,5,1}
link(1741,1954)
ns.foreverLoot[2409]=ns.foreverLoot[2409] or {}; ns.foreverLoot[2409][1954]={1,5,1}
link(2409,1954)
ns.foreverLoot[2453]=ns.foreverLoot[2453] or {}; ns.foreverLoot[2453][1954]={1,5,1}
link(2453,1954)
ns.foreverLoot[4605]=ns.foreverLoot[4605] or {}; ns.foreverLoot[4605][1954]={2,5,2}
link(4605,1954)
add(1958,"Vile Fin Tidecaller",17,18,0,{[1421]={75.7,31.4,77.7,31.8,78.0,33.0,78.4,30.8,79.2,32.1,80.1,27.8,80.3,30.8,80.8,29.4}})
ns.foreverLoot[730]=ns.foreverLoot[730] or {}; ns.foreverLoot[730][1958]={1,1,1}
link(730,1958)
add(1973,"Ravenclaw Guardian",20,21,0,{[1421]={58.05,71.86,59.62,69.95,59.66,71.88}})
ns.foreverLoot[858]=ns.foreverLoot[858] or {}; ns.foreverLoot[858][1973]={1,12,1}
link(858,1973)
ns.foreverLoot[1210]=ns.foreverLoot[1210] or {}; ns.foreverLoot[1210][1973]={1,12,1}
link(1210,1973)
ns.foreverLoot[1820]=ns.foreverLoot[1820] or {}; ns.foreverLoot[1820][1973]={1,12,1}
link(1820,1973)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1973]={4,12,7}
link(2589,1973)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][1973]={3,12,5}
link(2592,1973)
ns.foreverLoot[4605]=ns.foreverLoot[4605] or {}; ns.foreverLoot[4605][1973]={1,12,1}
link(4605,1973)
add(1974,"Ravenclaw Drudger",19,20,0,{[1421]={57.85,71.71,59.74,70.98,60.36,72.23}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][1974]={1,10,3}
link(2589,1974)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][1974]={2,10,2}
link(2592,1974)
ns.foreverLoot[6530]=ns.foreverLoot[6530] or {}; ns.foreverLoot[6530][1974]={1,10,1}
link(6530,1974)
add(2069,"Moonstalker",14,15,0,{[1439]={49.94,32.67,50.42,36.31,53.19,29.61}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][2069]={3,5,5}
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][2069]={2,5,2}
add(2070,"Moonstalker Runt",10,17,0,{[1439]={44.39,33.41}})
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][2070]={1,1,1}
add(2102,"Dragonmaw Grunt",20,21,0,{[1437]={47.92,74.62,49.38,79.15,50.22,69.97}})
ns.foreverLoot[1772]=ns.foreverLoot[1772] or {}; ns.foreverLoot[1772][2102]={1,7,1}
link(1772,2102)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2102]={2,7,3}
link(2592,2102)
ns.foreverLoot[6572]=ns.foreverLoot[6572] or {}; ns.foreverLoot[6572][2102]={1,7,1}
link(6572,2102)
ns.foreverLoot[15248]=ns.foreverLoot[15248] or {}; ns.foreverLoot[15248][2102]={1,7,1}
link(15248,2102)
add(2103,"Dragonmaw Scout",19,20,0,{[1437]={48.0,74.1,48.04,77.32,48.11,75.93,48.35,78.51,49.54,78.79}})
ns.foreverLoot[1210]=ns.foreverLoot[1210] or {}; ns.foreverLoot[1210][2103]={1,19,1}
link(1210,2103)
ns.foreverLoot[1790]=ns.foreverLoot[1790] or {}; ns.foreverLoot[1790][2103]={1,19,1}
link(1790,2103)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2103]={2,19,2}
link(2592,2103)
ns.foreverLoot[3770]=ns.foreverLoot[3770] or {}; ns.foreverLoot[3770][2103]={1,19,1}
link(3770,2103)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2103]={1,19,1}
link(4306,2103)
add(2163,"Thistle Bear",11,12,0,{[1439]={39.98,40.66,40.64,36.11,43.17,24.97,43.82,28.37,43.84,42.55}})
ns.foreverSkinning[783]=ns.foreverSkinning[783] or {}; ns.foreverSkinning[783][2163]={1,5,1}
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][2163]={2,5,2}
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][2163]={2,5,2}
ns.foreverLoot[3173]=ns.foreverLoot[3173] or {}; ns.foreverLoot[3173][2163]={1,2,1}
link(3173,2163)
ns.foreverLoot[11406]=ns.foreverLoot[11406] or {}; ns.foreverLoot[11406][2163]={1,2,1}
link(11406,2163)
ns.foreverLoot[15301]=ns.foreverLoot[15301] or {}; ns.foreverLoot[15301][2163]={1,2,1}
link(15301,2163)
add(2164,"Rabid Thistle Bear",13,14,0,{[1439]={46.14,23.99,50.12,35.63,50.25,32.93,51.32,34.08}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][2164]={6,6,8}
ns.foreverLoot[3169]=ns.foreverLoot[3169] or {}; ns.foreverLoot[3169][2164]={2,2,2}
link(3169,2164)
add(2168,"Blackwood Warrior",16,17,0,{[1439]={51.28,33.95}})
ns.foreverLoot[1787]=ns.foreverLoot[1787] or {}; ns.foreverLoot[1787][2168]={1,1,1}
link(1787,2168)
add(2205,"Greymist Warrior",15,16,0,{[1439]={36.26,76.41}})
ns.foreverLoot[730]=ns.foreverLoot[730] or {}; ns.foreverLoot[730][2205]={1,1,1}
link(730,2205)
add(2236,"Raging Reef Crawler",20,21,0,{[1439]={33.43,89.41}})
ns.foreverLoot[3010]=ns.foreverLoot[3010] or {}; ns.foreverLoot[3010][2236]={1,1,1}
link(3010,2236)
ns.foreverLoot[5523]=ns.foreverLoot[5523] or {}; ns.foreverLoot[5523][2236]={1,1,1}
link(5523,2236)
add(2240,"Détrousseur du Syndicat",32,33,0,{[1416]={47.5,79.7,47.8,81.4,48.9,81.2,56.33,65.92}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][2240]={1,6,1}
link(1708,2240)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2240]={1,6,2}
link(4306,2240)
ns.foreverLoot[6986]=ns.foreverLoot[6986] or {}; ns.foreverLoot[6986][2240]={1,6,1}
link(6986,2240)
add(2241,"Larron du Syndicat",33,34,0,{[1416]={46.4,81.2,47.7,80.6,47.9,81.7,58.33,70.37}})
ns.foreverLoot[3782]=ns.foreverLoot[3782] or {}; ns.foreverLoot[3782][2241]={1,4,1}
link(3782,2241)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2241]={1,4,1}
link(4306,2241)
ns.foreverLoot[5113]=ns.foreverLoot[5113] or {}; ns.foreverLoot[5113][2241]={1,4,1}
link(5113,2241)
add(2242,"Espionne du Syndicat",35,36,0,{[1416]={58.84,42.9,59.88,43.52,60.92,43.5,62.19,44.36,62.29,41.61}})
ns.foreverLoot[1707]=ns.foreverLoot[1707] or {}; ns.foreverLoot[1707][2242]={1,18,1}
link(1707,2242)
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][2242]={1,18,1}
link(1710,2242)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2242]={5,18,8}
link(4306,2242)
ns.foreverLoot[5113]=ns.foreverLoot[5113] or {}; ns.foreverLoot[5113][2242]={2,18,2}
link(5113,2242)
ns.foreverLoot[5775]=ns.foreverLoot[5775] or {}; ns.foreverLoot[5775][2242]={1,18,1}
link(5775,2242)
add(2244,"Syndicate Shadow Mage",21,22,0,{[1424]={65.43,48.62,75.22,40.22,75.82,42.51,76.77,41.94,76.85,43.23,78.71,43.5,78.72,45.79,79.26,42.09,79.36,46.98,79.94,39.66,79.96,43.48,80.32,44.82,80.79,46.76,81.76,45.67,81.84,39.7}})
ns.foreverLoot[422]=ns.foreverLoot[422] or {}; ns.foreverLoot[422][2244]={1,32,1}
link(422,2244)
ns.foreverLoot[789]=ns.foreverLoot[789] or {}; ns.foreverLoot[789][2244]={1,32,1}
link(789,2244)
ns.foreverLoot[929]=ns.foreverLoot[929] or {}; ns.foreverLoot[929][2244]={1,32,1}
link(929,2244)
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][2244]={1,32,1}
link(1205,2244)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2244]={5,32,8}
link(2592,2244)
ns.foreverLoot[3385]=ns.foreverLoot[3385] or {}; ns.foreverLoot[3385][2244]={1,32,1}
link(3385,2244)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2244]={2,32,2}
link(4306,2244)
ns.foreverLoot[7363]=ns.foreverLoot[7363] or {}; ns.foreverLoot[7363][2244]={1,32,1}
link(7363,2244)
ns.foreverLoot[9805]=ns.foreverLoot[9805] or {}; ns.foreverLoot[9805][2244]={1,32,1}
link(9805,2244)
ns.foreverLoot[14175]=ns.foreverLoot[14175] or {}; ns.foreverLoot[14175][2244]={1,32,1}
link(14175,2244)
ns.foreverLoot[211784]=ns.foreverLoot[211784] or {}; ns.foreverLoot[211784][2244]={1,32,1}
link(211784,2244)
ns.foreverLoot[248683]=ns.foreverLoot[248683] or {}; ns.foreverLoot[248683][2244]={1,32,1}
link(248683,2244)
add(2248,"Cave Yeti",30,31,0,{[1424]={36.54,43.07,42.8,31.7,43.5,25.5,43.65,30.75,43.8,27.0,44.5,27.8,44.9,25.2,45.0,26.8,45.18,28.96,45.27,31.21,45.33,30.08,46.3,31.9,47.4,30.8,47.52,31.96,47.68,34.35}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][2248]={2,22,2}
link(1708,2248)
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][2248]={2,22,2}
link(1710,2248)
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][2248]={3,3,3}
ns.foreverLoot[3385]=ns.foreverLoot[3385] or {}; ns.foreverLoot[3385][2248]={1,22,1}
link(3385,2248)
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][2248]={3,22,3}
link(5637,2248)
add(2249,"Yéti féroce",31,32,0,{[1424]={43.95,27.21,43.95,29.6,44.2,28.55,44.6,25.2,44.89,31.27,45.0,29.85,45.01,27.61}})
ns.foreverLoot[1477]=ns.foreverLoot[1477] or {}; ns.foreverLoot[1477][2249]={1,19,1}
link(1477,2249)
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][2249]={1,19,1}
link(1708,2249)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][2249]={1,19,1}
link(3771,2249)
add(2250,"Yéti des montagnes",32,33,0,{[1416]={34.6,68.3,38.2,67.3,39.3,72.5}})
ns.foreverLoot[3385]=ns.foreverLoot[3385] or {}; ns.foreverLoot[3385][2250]={1,3,1}
link(3385,2250)
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][2250]={1,3,1}
link(5637,2250)
add(2252,"Crushridge Ogre",34,35,0,{[1416]={48.45,54.32,49.91,59.63,51.1,55.7}})
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][2252]={1,2,1}
link(3771,2252)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2252]={1,2,2}
link(4306,2252)
add(2254,"Crushridge Mauler",36,37,1,{[1416]={39.49,40.11,40.23,44.66,41.84,47.42,43.1,46.8,44.19,46.8,45.74,46.87,46.28,49.26,47.05,47.74,47.59,48.75}})
ns.foreverLoot[2289]=ns.foreverLoot[2289] or {}; ns.foreverLoot[2289][2254]={1,16,1}
link(2289,2254)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][2254]={1,16,1}
link(3771,2254)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2254]={6,16,14}
link(4306,2254)
ns.foreverLoot[9848]=ns.foreverLoot[9848] or {}; ns.foreverLoot[9848][2254]={1,16,1}
link(9848,2254)
add(2260,"Syndicate Rogue",21,22,0,{[1424]={75.2,40.3,76.03,42.45,76.77,41.94,77.94,43.04,77.95,44.64,79.14,42.0,80.14,45.62,80.18,43.43,80.72,47.2,81.9,46.04,82.05,43.2}})
ns.foreverLoot[929]=ns.foreverLoot[929] or {}; ns.foreverLoot[929][2260]={1,18,1}
link(929,2260)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2260]={6,18,9}
link(2592,2260)
ns.foreverLoot[3193]=ns.foreverLoot[3193] or {}; ns.foreverLoot[3193][2260]={1,18,1}
link(3193,2260)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2260]={2,18,2}
link(4306,2260)
add(2261,"Syndicate Watchman",20,21,0,{[1424]={65.58,48.61,67.04,46.33,75.22,40.22,75.62,42.48,75.96,41.49,76.3,46.82,77.01,45.27,77.93,40.48,77.94,43.04,78.44,41.75,79.46,44.43,79.52,40.34,79.65,46.84,79.84,42.53,80.15,45.59,80.37,41.34,80.99,43.76,81.92,44.65,81.99,43.44,82.26,41.78}})
ns.foreverLoot[422]=ns.foreverLoot[422] or {}; ns.foreverLoot[422][2261]={2,73,2}
link(422,2261)
ns.foreverLoot[929]=ns.foreverLoot[929] or {}; ns.foreverLoot[929][2261]={1,73,1}
link(929,2261)
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][2261]={1,73,1}
link(1205,2261)
ns.foreverLoot[1206]=ns.foreverLoot[1206] or {}; ns.foreverLoot[1206][2261]={2,73,2}
link(1206,2261)
ns.foreverLoot[1753]=ns.foreverLoot[1753] or {}; ns.foreverLoot[1753][2261]={1,73,1}
link(1753,2261)
ns.foreverLoot[1766]=ns.foreverLoot[1766] or {}; ns.foreverLoot[1766][2261]={1,73,1}
link(1766,2261)
ns.foreverLoot[1767]=ns.foreverLoot[1767] or {}; ns.foreverLoot[1767][2261]={1,73,1}
link(1767,2261)
ns.foreverLoot[1769]=ns.foreverLoot[1769] or {}; ns.foreverLoot[1769][2261]={1,73,1}
link(1769,2261)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2261]={5,73,14}
link(2589,2261)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2261]={16,73,23}
link(2592,2261)
ns.foreverLoot[3385]=ns.foreverLoot[3385] or {}; ns.foreverLoot[3385][2261]={1,73,1}
link(3385,2261)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2261]={6,73,6}
link(4306,2261)
ns.foreverLoot[6570]=ns.foreverLoot[6570] or {}; ns.foreverLoot[6570][2261]={1,73,1}
link(6570,2261)
ns.foreverLoot[9778]=ns.foreverLoot[9778] or {}; ns.foreverLoot[9778][2261]={1,73,1}
link(9778,2261)
ns.foreverLoot[9780]=ns.foreverLoot[9780] or {}; ns.foreverLoot[9780][2261]={1,73,1}
link(9780,2261)
ns.foreverLoot[211784]=ns.foreverLoot[211784] or {}; ns.foreverLoot[211784][2261]={1,73,1}
link(211784,2261)
ns.foreverLoot[211853]=ns.foreverLoot[211853] or {}; ns.foreverLoot[211853][2261]={1,73,1}
link(211853,2261)
ns.foreverLoot[248683]=ns.foreverLoot[248683] or {}; ns.foreverLoot[248683][2261]={1,73,1}
link(248683,2261)
ns.foreverLoot[251335]=ns.foreverLoot[251335] or {}; ns.foreverLoot[251335][2261]={2,73,2}
link(251335,2261)
add(2264,"Tailleur d'Hillsbrad",24,25,0,{[1424]={36.72,43.86}})
ns.foreverLoot[1777]=ns.foreverLoot[1777] or {}; ns.foreverLoot[1777][2264]={1,9,1}
link(1777,2264)
ns.foreverLoot[3058]=ns.foreverLoot[3058] or {}; ns.foreverLoot[3058][2264]={1,9,1}
link(3058,2264)
ns.foreverLoot[211784]=ns.foreverLoot[211784] or {}; ns.foreverLoot[211784][2264]={1,9,1}
link(211784,2264)
ns.foreverLoot[211854]=ns.foreverLoot[211854] or {}; ns.foreverLoot[211854][2264]={1,9,1}
link(211854,2264)
add(2265,"Hillsbrad Apprentice Blacksmith",24,25,0,{[1424]={32.25,46.4,32.62,44.9,33.24,43.13,33.56,46.02}})
ns.foreverLoot[1778]=ns.foreverLoot[1778] or {}; ns.foreverLoot[1778][2265]={1,13,1}
link(1778,2265)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2265]={3,13,4}
link(2592,2265)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2265]={1,13,1}
link(4306,2265)
ns.foreverLoot[9815]=ns.foreverLoot[9815] or {}; ns.foreverLoot[9815][2265]={1,13,1}
link(9815,2265)
add(2266,"Hillsbrad Farmer",23,24,0,{[1424]={30.42,38.03,30.84,36.64,32.27,39.56,33.34,36.41,33.46,43.31,33.73,40.75,33.93,45.95,34.98,41.45,35.02,46.71,35.08,40.01,35.22,42.74,36.15,44.44,36.34,45.87,37.18,39.76}})
ns.foreverLoot[422]=ns.foreverLoot[422] or {}; ns.foreverLoot[422][2266]={1,51,1}
link(422,2266)
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][2266]={1,51,1}
link(1205,2266)
ns.foreverLoot[1485]=ns.foreverLoot[1485] or {}; ns.foreverLoot[1485][2266]={1,51,1}
link(1485,2266)
ns.foreverLoot[1797]=ns.foreverLoot[1797] or {}; ns.foreverLoot[1797][2266]={1,51,1}
link(1797,2266)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2266]={1,51,1}
link(2589,2266)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2266]={7,51,10}
link(2592,2266)
ns.foreverLoot[2783]=ns.foreverLoot[2783] or {}; ns.foreverLoot[2783][2266]={1,51,1}
link(2783,2266)
ns.foreverLoot[3012]=ns.foreverLoot[3012] or {}; ns.foreverLoot[3012][2266]={1,51,1}
link(3012,2266)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2266]={2,51,2}
link(4306,2266)
ns.foreverLoot[4538]=ns.foreverLoot[4538] or {}; ns.foreverLoot[4538][2266]={15,51,15}
link(4538,2266)
ns.foreverLoot[4661]=ns.foreverLoot[4661] or {}; ns.foreverLoot[4661][2266]={1,51,1}
link(4661,2266)
ns.foreverLoot[4998]=ns.foreverLoot[4998] or {}; ns.foreverLoot[4998][2266]={1,51,1}
link(4998,2266)
ns.foreverLoot[6573]=ns.foreverLoot[6573] or {}; ns.foreverLoot[6573][2266]={1,51,1}
link(6573,2266)
ns.foreverLoot[248689]=ns.foreverLoot[248689] or {}; ns.foreverLoot[248689][2266]={1,51,1}
link(248689,2266)
ns.foreverLoot[262888]=ns.foreverLoot[262888] or {}; ns.foreverLoot[262888][2266]={1,51,1}
link(262888,2266)
add(2267,"Hillsbrad Peasant",24,25,0,{[1424]={29.91,42.02,29.93,40.57,30.08,42.72,30.79,41.78,32.2,46.79,33.25,44.47,33.83,45.92,34.1,43.13,34.39,47.68,34.93,39.8,34.98,44.44,35.28,41.54,35.38,46.95,35.72,42.53,35.97,45.79,36.43,43.56}})
ns.foreverLoot[422]=ns.foreverLoot[422] or {}; ns.foreverLoot[422][2267]={4,48,4}
link(422,2267)
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][2267]={4,48,4}
link(1205,2267)
ns.foreverLoot[1752]=ns.foreverLoot[1752] or {}; ns.foreverLoot[1752][2267]={1,48,1}
link(1752,2267)
ns.foreverLoot[1800]=ns.foreverLoot[1800] or {}; ns.foreverLoot[1800][2267]={1,48,1}
link(1800,2267)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2267]={4,48,6}
link(2589,2267)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2267]={5,48,7}
link(2592,2267)
ns.foreverLoot[3385]=ns.foreverLoot[3385] or {}; ns.foreverLoot[3385][2267]={1,48,1}
link(3385,2267)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2267]={1,48,1}
link(4306,2267)
ns.foreverLoot[4713]=ns.foreverLoot[4713] or {}; ns.foreverLoot[4713][2267]={1,48,1}
link(4713,2267)
ns.foreverLoot[4998]=ns.foreverLoot[4998] or {}; ns.foreverLoot[4998][2267]={1,48,1}
link(4998,2267)
ns.foreverLoot[6614]=ns.foreverLoot[6614] or {}; ns.foreverLoot[6614][2267]={1,48,1}
link(6614,2267)
ns.foreverLoot[13041]=ns.foreverLoot[13041] or {}; ns.foreverLoot[13041][2267]={1,48,1}
link(13041,2267)
ns.foreverLoot[15224]=ns.foreverLoot[15224] or {}; ns.foreverLoot[15224][2267]={1,48,1}
link(15224,2267)
ns.foreverLoot[211853]=ns.foreverLoot[211853] or {}; ns.foreverLoot[211853][2267]={1,48,1}
link(211853,2267)
ns.foreverLoot[248687]=ns.foreverLoot[248687] or {}; ns.foreverLoot[248687][2267]={1,48,1}
link(248687,2267)
add(2268,"Hillsbrad Footman",25,26,0,{[1424]={29.71,40.34,30.28,42.04,31.25,42.32,32.12,42.64,32.78,35.21,32.85,44.72,32.87,46.7,33.21,38.19,33.45,36.66,33.55,46.04,34.38,42.35,34.43,47.98,34.6,46.09,35.64,48.24,35.91,46.27}})
ns.foreverLoot[422]=ns.foreverLoot[422] or {}; ns.foreverLoot[422][2268]={1,53,1}
link(422,2268)
ns.foreverLoot[720]=ns.foreverLoot[720] or {}; ns.foreverLoot[720][2268]={1,53,1}
link(720,2268)
ns.foreverLoot[929]=ns.foreverLoot[929] or {}; ns.foreverLoot[929][2268]={1,53,1}
link(929,2268)
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][2268]={1,53,1}
link(1205,2268)
ns.foreverLoot[1712]=ns.foreverLoot[1712] or {}; ns.foreverLoot[1712][2268]={1,53,1}
link(1712,2268)
ns.foreverLoot[1749]=ns.foreverLoot[1749] or {}; ns.foreverLoot[1749][2268]={1,53,1}
link(1749,2268)
ns.foreverLoot[1818]=ns.foreverLoot[1818] or {}; ns.foreverLoot[1818][2268]={1,53,1}
link(1818,2268)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2268]={2,53,3}
link(2589,2268)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2268]={14,53,24}
link(2592,2268)
ns.foreverLoot[2785]=ns.foreverLoot[2785] or {}; ns.foreverLoot[2785][2268]={1,53,1}
link(2785,2268)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2268]={3,53,3}
link(4306,2268)
ns.foreverLoot[4632]=ns.foreverLoot[4632] or {}; ns.foreverLoot[4632][2268]={1,53,1}
link(4632,2268)
ns.foreverLoot[9813]=ns.foreverLoot[9813] or {}; ns.foreverLoot[9813][2268]={1,53,1}
link(9813,2268)
ns.foreverLoot[248688]=ns.foreverLoot[248688] or {}; ns.foreverLoot[248688][2268]={1,53,1}
link(248688,2268)
add(2269,"Mineur d'Hillsbrad",26,27,0,{[1424]={27.49,57.28,28.19,54.93,28.47,53.25,30.04,53.44,30.46,55.73}})
ns.foreverLoot[422]=ns.foreverLoot[422] or {}; ns.foreverLoot[422][2269]={1,15,1}
link(422,2269)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2269]={2,15,2}
link(2592,2269)
ns.foreverLoot[2772]=ns.foreverLoot[2772] or {}; ns.foreverLoot[2772][2269]={1,15,1}
link(2772,2269)
ns.foreverLoot[2838]=ns.foreverLoot[2838] or {}; ns.foreverLoot[2838][2269]={1,15,1}
link(2838,2269)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2269]={3,15,4}
link(4306,2269)
ns.foreverLoot[6454]=ns.foreverLoot[6454] or {}; ns.foreverLoot[6454][2269]={1,15,1}
link(6454,2269)
ns.foreverLoot[262888]=ns.foreverLoot[262888] or {}; ns.foreverLoot[262888][2269]={1,15,1}
link(262888,2269)
add(2270,"Sentinelle d'Hillsbrad",27,28,0,{[1424]={26.68,62.01,27.63,59.27}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2270]={1,7,1}
link(4306,2270)
add(2271,"Défenseur de Dalaran",31,32,0,{[1416]={16.6,87.8,16.74,92.29,16.85,90.65,17.8,88.03,17.95,89.36,19.4,88.78,19.5,93.57,19.77,90.47,20.6,50.5,20.78,90.08,21.7,87.6,27.0,61.2},[1424]={26.4,29.8,28.36,32.21,29.8,28.2}})
ns.foreverLoot[1707]=ns.foreverLoot[1707] or {}; ns.foreverLoot[1707][2271]={1,32,1}
link(1707,2271)
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][2271]={1,32,1}
link(1708,2271)
ns.foreverLoot[2289]=ns.foreverLoot[2289] or {}; ns.foreverLoot[2289][2271]={1,32,1}
link(2289,2271)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2271]={1,32,3}
link(2592,2271)
ns.foreverLoot[3801]=ns.foreverLoot[3801] or {}; ns.foreverLoot[3801][2271]={1,32,1}
link(3801,2271)
ns.foreverLoot[3808]=ns.foreverLoot[3808] or {}; ns.foreverLoot[3808][2271]={1,32,1}
link(3808,2271)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2271]={7,32,10}
link(4306,2271)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2271]={1,32,1}
link(4338,2271)
ns.foreverLoot[8747]=ns.foreverLoot[8747] or {}; ns.foreverLoot[8747][2271]={1,32,1}
link(8747,2271)
add(2272,"Théurge de Dalaran",32,33,0,{[1416]={19.6,88.8,20.6,90.97,21.71,89.96,22.2,51.1},[1424]={26.88,31.58}})
ns.foreverLoot[1707]=ns.foreverLoot[1707] or {}; ns.foreverLoot[1707][2272]={1,8,1}
link(1707,2272)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2272]={1,8,3}
link(2592,2272)
add(2319,"Sorcière du Syndicat",34,35,0,{[1416]={61.99,45.38,62.99,44.52}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][2319]={1,3,1}
link(1708,2319)
ns.foreverLoot[3792]=ns.foreverLoot[3792] or {}; ns.foreverLoot[3792][2319]={1,3,1}
link(3792,2319)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2319]={1,3,2}
link(4306,2319)
add(2322,"Foreststrider",14,16,0,{[1439]={51.17,33.85}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][2322]={1,1,2}
ns.foreverLoot[5115]=ns.foreverLoot[5115] or {}; ns.foreverLoot[5115][2322]={1,1,1}
link(5115,2322)
add(2335,"Magistrat Burnside",30,30,0,{[1424]={29.59,41.64,30.39,42.52}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2335]={1,2,1}
link(2592,2335)
add(2344,"Montagnard de Dun Garok",28,29,1,{[1424]={68.94,77.64,69.89,73.33,69.92,76.62,70.93,79.24,71.11,80.57,72.18,79.71}})
ns.foreverLoot[1759]=ns.foreverLoot[1759] or {}; ns.foreverLoot[1759][2344]={1,16,1}
link(1759,2344)
ns.foreverLoot[1829]=ns.foreverLoot[1829] or {}; ns.foreverLoot[1829][2344]={1,16,1}
link(1829,2344)
ns.foreverLoot[1831]=ns.foreverLoot[1831] or {}; ns.foreverLoot[1831][2344]={1,16,1}
link(1831,2344)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2344]={2,16,3}
link(2592,2344)
ns.foreverLoot[3186]=ns.foreverLoot[3186] or {}; ns.foreverLoot[3186][2344]={1,16,1}
link(3186,2344)
ns.foreverLoot[4037]=ns.foreverLoot[4037] or {}; ns.foreverLoot[4037][2344]={1,16,1}
link(4037,2344)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2344]={3,16,6}
link(4306,2344)
ns.foreverLoot[4542]=ns.foreverLoot[4542] or {}; ns.foreverLoot[4542][2344]={3,16,3}
link(4542,2344)
add(2345,"Fusilier de Dun Garok",29,30,1,{[1424]={61.25,64.61,66.82,73.87,68.51,76.0,70.88,78.1,71.57,80.9,72.46,79.4}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2345]={2,4,3}
link(2592,2345)
ns.foreverLoot[3381]=ns.foreverLoot[3381] or {}; ns.foreverLoot[3381][2345]={1,4,1}
link(3381,2345)
ns.foreverLoot[4542]=ns.foreverLoot[4542] or {}; ns.foreverLoot[4542][2345]={1,4,1}
link(4542,2345)
add(2346,"Prêtre de Dun Garok",29,30,1,{[1424]={66.82,73.87,71.17,78.78}})
ns.foreverLoot[1826]=ns.foreverLoot[1826] or {}; ns.foreverLoot[1826][2346]={1,3,1}
link(1826,2346)
ns.foreverLoot[9842]=ns.foreverLoot[9842] or {}; ns.foreverLoot[9842][2346]={1,3,1}
link(9842,2346)
add(2348,"Elder Moss Creeper",26,27,0,{[1424]={58.83,51.58,63.1,67.77,65.19,70.29,66.56,73.35,69.77,69.8}})
ns.foreverLoot[878]=ns.foreverLoot[878] or {}; ns.foreverLoot[878][2348]={1,1,1}
link(878,2348)
ns.foreverLoot[1074]=ns.foreverLoot[1074] or {}; ns.foreverLoot[1074][2348]={1,1,1}
link(1074,2348)
ns.foreverLoot[1081]=ns.foreverLoot[1081] or {}; ns.foreverLoot[1081][2348]={1,1,1}
link(1081,2348)
add(2349,"Giant Moss Creeper",24,25,0,{[1416]={16.75,92.47},[1421]={68.62,50.06},[1424]={29.78,56.71,29.99,59.29,31.51,58.85,32.8,56.49,33.2,29.1,33.52,52.53,38.14,53.26,38.67,31.86,63.83,59.7,64.28,50.04,64.54,51.11,66.02,55.56,67.74,54.8,69.89,51.68,80.16,31.99,84.56,36.33}})
ns.foreverLoot[878]=ns.foreverLoot[878] or {}; ns.foreverLoot[878][2349]={1,9,1}
link(878,2349)
ns.foreverLoot[1081]=ns.foreverLoot[1081] or {}; ns.foreverLoot[1081][2349]={2,9,2}
link(1081,2349)
ns.foreverLoot[1288]=ns.foreverLoot[1288] or {}; ns.foreverLoot[1288][2349]={1,9,1}
link(1288,2349)
ns.foreverLoot[2251]=ns.foreverLoot[2251] or {}; ns.foreverLoot[2251][2349]={7,9,7}
link(2251,2349)
ns.foreverLoot[4428]=ns.foreverLoot[4428] or {}; ns.foreverLoot[4428][2349]={2,9,2}
link(4428,2349)
ns.foreverLoot[12007]=ns.foreverLoot[12007] or {}; ns.foreverLoot[12007][2349]={1,9,1}
link(12007,2349)
add(2350,"Forest Moss Creeper",20,21,0,{[1424]={56.89,9.79,57.21,13.99,57.31,25.35,58.18,26.99,58.57,25.42,58.72,28.03,59.15,26.3,59.5,14.28,60.54,14.55,63.32,12.6,64.44,15.25,64.58,6.25,64.91,4.91,66.59,14.77,67.14,9.78,71.66,37.9}})
ns.foreverLoot[878]=ns.foreverLoot[878] or {}; ns.foreverLoot[878][2350]={1,13,1}
link(878,2350)
ns.foreverLoot[1081]=ns.foreverLoot[1081] or {}; ns.foreverLoot[1081][2350]={5,13,5}
link(1081,2350)
ns.foreverLoot[1288]=ns.foreverLoot[1288] or {}; ns.foreverLoot[1288][2350]={1,13,1}
link(1288,2350)
ns.foreverLoot[2251]=ns.foreverLoot[2251] or {}; ns.foreverLoot[2251][2350]={4,13,4}
link(2251,2350)
ns.foreverLoot[4428]=ns.foreverLoot[4428] or {}; ns.foreverLoot[4428][2350]={6,13,6}
link(4428,2350)
ns.foreverLoot[248702]=ns.foreverLoot[248702] or {}; ns.foreverLoot[248702][2350]={1,13,1}
link(248702,2350)
add(2351,"Gray Bear",21,22,0,{[1424]={21.43,46.38,54.44,18.3,54.86,12.55,55.25,18.97,56.07,29.03,56.89,22.48,56.93,25.96,56.96,10.19,57.36,23.48,57.43,28.61,57.62,26.94,57.85,22.78,57.89,33.81,57.96,15.53,59.45,26.21,59.55,31.02,62.49,30.14,63.05,28.84,63.08,15.32,64.03,27.52,64.3,38.38,64.56,34.25,64.7,16.9,65.14,35.83,65.67,8.18,66.53,34.9,66.61,22.86,66.79,28.89,67.22,26.12,67.41,16.34,67.63,19.61,70.43,10.16}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][2351]={5,10,8}
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][2351]={5,10,5}
ns.foreverLoot[2940]=ns.foreverLoot[2940] or {}; ns.foreverLoot[2940][2351]={13,44,13}
link(2940,2351)
ns.foreverLoot[3702]=ns.foreverLoot[3702] or {}; ns.foreverLoot[3702][2351]={2,44,2}
link(3702,2351)
ns.foreverLoot[3730]=ns.foreverLoot[3730] or {}; ns.foreverLoot[3730][2351]={18,44,18}
link(3730,2351)
ns.foreverLoot[5635]=ns.foreverLoot[5635] or {}; ns.foreverLoot[5635][2351]={1,44,1}
link(5635,2351)
ns.foreverLoot[11406]=ns.foreverLoot[11406] or {}; ns.foreverLoot[11406][2351]={14,44,14}
link(11406,2351)
add(2354,"Vicious Gray Bear",22,23,0,{[1424]={38.81,37.73,39.2,33.0,39.45,42.14,40.08,45.16,40.85,43.54,41.0,34.33,41.25,42.72,43.32,35.49,43.98,38.98,44.87,44.33,45.01,40.2,45.19,42.54,45.53,37.25,46.36,42.77,46.44,41.26,46.94,38.13,47.52,39.89,47.95,36.4,48.12,35.39,49.05,33.44,49.17,45.62,49.63,37.12,50.47,31.1,50.79,29.48,51.06,31.63,51.11,33.37,51.78,33.6,51.9,30.22,52.02,36.43,54.93,52.14,56.13,43.76,70.73,32.89,71.65,37.1}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][2354]={3,9,5}
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][2354]={5,9,5}
ns.foreverLoot[2879]=ns.foreverLoot[2879] or {}; ns.foreverLoot[2879][2354]={1,36,1}
link(2879,2354)
ns.foreverLoot[2940]=ns.foreverLoot[2940] or {}; ns.foreverLoot[2940][2354]={11,36,11}
link(2940,2354)
ns.foreverLoot[3702]=ns.foreverLoot[3702] or {}; ns.foreverLoot[3702][2354]={3,36,3}
link(3702,2354)
ns.foreverLoot[3730]=ns.foreverLoot[3730] or {}; ns.foreverLoot[3730][2354]={11,36,11}
link(3730,2354)
ns.foreverLoot[5635]=ns.foreverLoot[5635] or {}; ns.foreverLoot[5635][2354]={2,36,2}
link(5635,2354)
ns.foreverLoot[11406]=ns.foreverLoot[11406] or {}; ns.foreverLoot[11406][2354]={7,36,7}
link(11406,2354)
ns.foreverLoot[211855]=ns.foreverLoot[211855] or {}; ns.foreverLoot[211855][2354]={1,36,1}
link(211855,2354)
ns.foreverLoot[248689]=ns.foreverLoot[248689] or {}; ns.foreverLoot[248689][2354]={1,36,1}
link(248689,2354)
ns.foreverSkinning[249427]=ns.foreverSkinning[249427] or {}; ns.foreverSkinning[249427][2354]={1,9,2}
add(2356,"Elder Gray Bear",25,26,0,{[1416]={25.59,87.17},[1424]={27.72,59.55,30.34,32.36,32.2,56.41,33.68,58.58,34.21,55.56,34.85,57.09,35.49,49.25,37.1,50.84,37.28,48.81,38.14,53.26,38.59,50.26,38.67,31.86,39.14,30.37,41.49,46.6,62.72,51.42,68.51,46.06,68.77,22.14,68.81,25.56,69.81,29.53,75.1,51.62,80.77,36.52,82.5,52.18,82.71,34.04,84.56,36.33,85.86,36.97,86.25,40.49,87.45,36.71,87.54,40.09,88.54,42.09,89.97,42.85}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][2356]={3,10,3}
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][2356]={7,10,7}
ns.foreverLoot[2940]=ns.foreverLoot[2940] or {}; ns.foreverLoot[2940][2356]={9,28,9}
link(2940,2356)
ns.foreverLoot[3730]=ns.foreverLoot[3730] or {}; ns.foreverLoot[3730][2356]={9,28,9}
link(3730,2356)
ns.foreverLoot[5635]=ns.foreverLoot[5635] or {}; ns.foreverLoot[5635][2356]={1,28,1}
link(5635,2356)
ns.foreverLoot[11406]=ns.foreverLoot[11406] or {}; ns.foreverLoot[11406][2356]={7,28,7}
link(11406,2356)
ns.foreverLoot[11983]=ns.foreverLoot[11983] or {}; ns.foreverLoot[11983][2356]={1,28,1}
link(11983,2356)
add(2358,"Invocateur de Dalaran",32,33,0,{[1416]={19.6,52.6,20.15,55.1,20.7,50.4,22.22,51.09,22.8,57.1,23.45,58.6,23.93,57.0,24.1,53.9,24.65,55.91,24.8,61.2,25.2,57.5,25.8,54.89,27.0,61.2}})
ns.foreverLoot[1707]=ns.foreverLoot[1707] or {}; ns.foreverLoot[1707][2358]={4,27,4}
link(1707,2358)
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][2358]={2,27,2}
link(1710,2358)
ns.foreverLoot[1711]=ns.foreverLoot[1711] or {}; ns.foreverLoot[1711][2358]={1,27,1}
link(1711,2358)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2358]={3,27,6}
link(2592,2358)
ns.foreverLoot[3817]=ns.foreverLoot[3817] or {}; ns.foreverLoot[3817][2358]={1,27,1}
link(3817,2358)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2358]={9,27,14}
link(4306,2358)
ns.foreverLoot[4414]=ns.foreverLoot[4414] or {}; ns.foreverLoot[4414][2358]={1,27,1}
link(4414,2358)
ns.foreverLoot[262889]=ns.foreverLoot[262889] or {}; ns.foreverLoot[262889][2358]={1,27,1}
link(262889,2358)
add(2359,"Elémentaire asservi",32,33,0,{[1416]={19.72,52.51,19.9,51.4,20.4,53.8,20.55,54.7,22.42,51.65,22.6,52.8,22.7,57.2,23.43,50.51,23.83,56.4,24.6,58.5,24.65,51.75,24.8,49.7,25.32,52.85,25.4,59.5,25.6,55.1,25.7,61.3,26.2,58.0,26.2,60.2}})
ns.foreverLoot[2838]=ns.foreverLoot[2838] or {}; ns.foreverLoot[2838][2359]={6,23,8}
link(2838,2359)
ns.foreverLoot[4553]=ns.foreverLoot[4553] or {}; ns.foreverLoot[4553][2359]={3,23,3}
link(4553,2359)
ns.foreverLoot[4784]=ns.foreverLoot[4784] or {}; ns.foreverLoot[4784][2359]={12,23,12}
link(4784,2359)
ns.foreverLoot[5741]=ns.foreverLoot[5741] or {}; ns.foreverLoot[5741][2359]={4,23,10}
link(5741,2359)
ns.foreverLoot[7067]=ns.foreverLoot[7067] or {}; ns.foreverLoot[7067][2359]={1,23,1}
link(7067,2359)
ns.foreverLoot[8150]=ns.foreverLoot[8150] or {}; ns.foreverLoot[8150][2359]={6,23,6}
link(8150,2359)
add(2360,"Hillsbrad Farmhand",22,23,0,{[1424]={29.66,37.88,31.08,36.54,31.48,38.43,32.27,39.56,33.39,36.36,33.43,35.48,33.43,39.56,33.83,40.74,34.34,42.24,34.76,38.66,35.2,39.89,35.25,42.87,35.89,41.27,36.55,38.41}})
ns.foreverLoot[422]=ns.foreverLoot[422] or {}; ns.foreverLoot[422][2360]={3,49,3}
link(422,2360)
ns.foreverLoot[929]=ns.foreverLoot[929] or {}; ns.foreverLoot[929][2360]={1,49,1}
link(929,2360)
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][2360]={1,49,1}
link(1205,2360)
ns.foreverLoot[1746]=ns.foreverLoot[1746] or {}; ns.foreverLoot[1746][2360]={1,49,1}
link(1746,2360)
ns.foreverLoot[1747]=ns.foreverLoot[1747] or {}; ns.foreverLoot[1747][2360]={1,49,1}
link(1747,2360)
ns.foreverLoot[1818]=ns.foreverLoot[1818] or {}; ns.foreverLoot[1818][2360]={1,49,1}
link(1818,2360)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2360]={11,49,18}
link(2592,2360)
ns.foreverLoot[3012]=ns.foreverLoot[3012] or {}; ns.foreverLoot[3012][2360]={1,49,1}
link(3012,2360)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2360]={3,49,3}
link(4306,2360)
ns.foreverLoot[248686]=ns.foreverLoot[248686] or {}; ns.foreverLoot[248686][2360]={1,49,1}
link(248686,2360)
ns.foreverLoot[248688]=ns.foreverLoot[248688] or {}; ns.foreverLoot[248688][2360]={1,49,1}
link(248688,2360)
add(2369,"Daggerspine Shorehunter",30,31,0,{[1424]={53.79,63.09,55.54,66.64}})
ns.foreverLoot[5524]=ns.foreverLoot[5524] or {}; ns.foreverLoot[5524][2369]={4,7,4}
link(5524,2369)
ns.foreverLoot[6308]=ns.foreverLoot[6308] or {}; ns.foreverLoot[6308][2369]={2,7,5}
link(6308,2369)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][2369]={1,7,1}
link(17057,2369)
ns.foreverLoot[17058]=ns.foreverLoot[17058] or {}; ns.foreverLoot[17058][2369]={1,7,1}
link(17058,2369)
add(2371,"Daggerspine Siren",31,32,0,{[1424]={54.96,63.62,55.45,61.55,56.81,66.73,58.25,67.81}})
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][2371]={1,8,1}
link(1205,2371)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][2371]={3,8,3}
link(17057,2371)
ns.foreverLoot[17058]=ns.foreverLoot[17058] or {}; ns.foreverLoot[17058][2371]={3,8,3}
link(17058,2371)
add(2372,"Gnoll Fangemufle",26,27,0,{[1424]={63.8,61.95,63.84,59.66}})
ns.foreverLoot[3770]=ns.foreverLoot[3770] or {}; ns.foreverLoot[3770][2372]={1,2,1}
link(3770,2372)
add(2373,"Chaman Fangemufle",27,28,0,{[1424]={63.52,61.9,63.84,59.66,64.19,60.9}})
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][2373]={1,3,1}
link(1205,2373)
ns.foreverLoot[3770]=ns.foreverLoot[3770] or {}; ns.foreverLoot[3770][2373]={1,3,1}
link(3770,2373)
add(2374,"Marche-boue Aileron déchiré",28,29,0,{[1424]={28.6,72.5,34.25,70.06}})
ns.foreverLoot[5524]=ns.foreverLoot[5524] or {}; ns.foreverLoot[5524][2374]={1,3,1}
link(5524,2374)
ns.foreverLoot[6308]=ns.foreverLoot[6308] or {}; ns.foreverLoot[6308][2374]={1,3,3}
link(6308,2374)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][2374]={2,3,2}
link(17057,2374)
add(2375,"Cours-la-côte Aileron déchiré",29,30,0,{[1424]={28.6,72.4,34.81,69.61}})
ns.foreverLoot[1478]=ns.foreverLoot[1478] or {}; ns.foreverLoot[1478][2375]={1,5,1}
link(1478,2375)
ns.foreverLoot[1828]=ns.foreverLoot[1828] or {}; ns.foreverLoot[1828][2375]={1,5,1}
link(1828,2375)
ns.foreverLoot[5524]=ns.foreverLoot[5524] or {}; ns.foreverLoot[5524][2375]={2,5,2}
link(5524,2375)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][2375]={3,5,3}
link(17057,2375)
ns.foreverLoot[17058]=ns.foreverLoot[17058] or {}; ns.foreverLoot[17058][2375]={2,5,2}
link(17058,2375)
add(2376,"Oracle Aileron déchiré",30,31,0,{[1424]={38.33,68.6,39.79,68.29}})
ns.foreverLoot[5524]=ns.foreverLoot[5524] or {}; ns.foreverLoot[5524][2376]={2,4,2}
link(5524,2376)
ns.foreverLoot[6308]=ns.foreverLoot[6308] or {}; ns.foreverLoot[6308][2376]={1,4,2}
link(6308,2376)
ns.foreverLoot[17058]=ns.foreverLoot[17058] or {}; ns.foreverLoot[17058][2376]={2,4,2}
link(17058,2376)
add(2377,"Chasse-marée Aileron déchiré",31,32,0,{[1424]={34.5,67.52,36.71,66.49,38.78,69.31,39.72,68.08}})
ns.foreverLoot[5524]=ns.foreverLoot[5524] or {}; ns.foreverLoot[5524][2377]={2,5,2}
link(5524,2377)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][2377]={1,5,1}
link(17057,2377)
add(2384,"Starving Mountain Lion",23,24,0,{[1424]={34.65,43.06,38.15,47.28,38.45,44.85,38.83,37.94,38.87,46.32,39.2,33.0,39.35,46.81,40.15,40.69,40.4,35.14,40.96,43.42,41.11,45.51,42.03,44.8,42.11,41.59,43.84,35.58,44.76,43.47,44.99,39.27,45.84,38.41,46.36,42.77,47.29,40.27,48.13,46.65,48.23,36.32,48.89,33.83,49.64,30.97,51.25,32.91,51.26,41.53,52.1,44.9,52.23,43.78,52.31,34.71,52.78,31.12,52.83,35.7,53.14,31.55,53.15,29.66,53.66,31.18,53.71,37.26,54.12,41.87,54.81,29.99,54.91,28.9,55.38,44.6,55.64,26.2,55.8,25.24,56.16,43.74,56.97,41.88,59.45,26.21}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][2384]={4,13,6}
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][2384]={7,13,7}
ns.foreverLoot[3058]=ns.foreverLoot[3058] or {}; ns.foreverLoot[3058][2384]={1,59,1}
link(3058,2384)
ns.foreverLoot[3731]=ns.foreverLoot[3731] or {}; ns.foreverLoot[3731][2384]={16,59,16}
link(3731,2384)
ns.foreverSkinning[4232]=ns.foreverSkinning[4232] or {}; ns.foreverSkinning[4232][2384]={2,13,2}
ns.foreverLoot[4706]=ns.foreverLoot[4706] or {}; ns.foreverLoot[4706][2384]={1,59,1}
link(4706,2384)
ns.foreverLoot[5135]=ns.foreverLoot[5135] or {}; ns.foreverLoot[5135][2384]={11,59,11}
link(5135,2384)
ns.foreverLoot[5136]=ns.foreverLoot[5136] or {}; ns.foreverLoot[5136][2384]={29,59,29}
link(5136,2384)
ns.foreverLoot[5635]=ns.foreverLoot[5635] or {}; ns.foreverLoot[5635][2384]={2,59,2}
link(5635,2384)
ns.foreverLoot[6577]=ns.foreverLoot[6577] or {}; ns.foreverLoot[6577][2384]={1,59,1}
link(6577,2384)
ns.foreverLoot[6579]=ns.foreverLoot[6579] or {}; ns.foreverLoot[6579][2384]={1,59,1}
link(6579,2384)
ns.foreverLoot[248688]=ns.foreverLoot[248688] or {}; ns.foreverLoot[248688][2384]={1,59,1}
link(248688,2384)
add(2385,"Feral Mountain Lion",27,28,0,{[1424]={59.24,58.89,60.56,63.6,65.16,69.34,65.89,72.77,67.78,64.47}})
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][2385]={1,4,1}
ns.foreverLoot[3069]=ns.foreverLoot[3069] or {}; ns.foreverLoot[3069][2385]={1,4,1}
link(3069,2385)
ns.foreverLoot[3731]=ns.foreverLoot[3731] or {}; ns.foreverLoot[3731][2385]={1,4,1}
link(3731,2385)
ns.foreverSkinning[4232]=ns.foreverSkinning[4232] or {}; ns.foreverSkinning[4232][2385]={1,4,1}
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][2385]={2,4,2}
ns.foreverLoot[5635]=ns.foreverLoot[5635] or {}; ns.foreverLoot[5635][2385]={1,4,1}
link(5635,2385)
add(2387,"Hillsbrad Councilman",25,26,0,{[1424]={29.53,40.04,29.96,42.7,30.48,41.32,31.96,42.71,32.89,45.6,34.57,46.48}})
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][2387]={1,16,1}
link(1205,2387)
ns.foreverLoot[1749]=ns.foreverLoot[1749] or {}; ns.foreverLoot[1749][2387]={1,16,1}
link(1749,2387)
ns.foreverLoot[1761]=ns.foreverLoot[1761] or {}; ns.foreverLoot[1761][2387]={1,16,1}
link(1761,2387)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2387]={1,16,1}
link(2589,2387)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2387]={2,16,2}
link(2592,2387)
ns.foreverLoot[2785]=ns.foreverLoot[2785] or {}; ns.foreverLoot[2785][2387]={1,16,1}
link(2785,2387)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2387]={2,16,2}
link(4306,2387)
add(2404,"Forgeron Verringtan",26,26,0,{[1424]={32.6,44.94,32.95,43.7}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2404]={1,5,1}
link(2592,2404)
ns.foreverLoot[4633]=ns.foreverLoot[4633] or {}; ns.foreverLoot[4633][2404]={1,5,1}
link(4633,2404)
add(2406,"Lion des montagnes",32,33,0,{[1416]={35.66,85.36,40.1,84.2,43.6,79.9}})
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][2406]={2,2,2}
ns.foreverLoot[3731]=ns.foreverLoot[3731] or {}; ns.foreverLoot[3731][2406]={2,2,2}
link(3731,2406)
add(2407,"Hulking Mountain Lion",33,34,0,{[1416]={35.62,84.91,43.1,78.8,45.43,19.26}})
ns.foreverLoot[1686]=ns.foreverLoot[1686] or {}; ns.foreverLoot[1686][2407]={1,2,1}
link(1686,2407)
ns.foreverLoot[3731]=ns.foreverLoot[3731] or {}; ns.foreverLoot[3731][2407]={1,2,1}
link(3731,2407)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][2407]={1,1,1}
add(2408,"Snapjaw",30,31,0,{[1416]={16.8,52.6,17.8,49.2,20.8,50.5,23.6,45.7,29.88,38.12,30.75,36.56,31.05,34.1,31.35,32.55,72.2,67.67,74.28,65.36,76.84,62.74,79.42,61.63,80.28,59.29},[1424]={57.3,46.93,59.28,44.67,62.0,43.27,63.81,39.79,65.94,37.35,67.19,35.29,68.3,29.29,68.84,16.58,68.96,25.2}})
ns.foreverLoot[3712]=ns.foreverLoot[3712] or {}; ns.foreverLoot[3712][2408]={7,22,10}
link(3712,2408)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][2408]={1,1,1}
ns.foreverLoot[4555]=ns.foreverLoot[4555] or {}; ns.foreverLoot[4555][2408]={2,22,2}
link(4555,2408)
ns.foreverLoot[4556]=ns.foreverLoot[4556] or {}; ns.foreverLoot[4556][2408]={3,22,3}
link(4556,2408)
ns.foreverLoot[5524]=ns.foreverLoot[5524] or {}; ns.foreverLoot[5524][2408]={14,22,14}
link(5524,2408)
ns.foreverLoot[6308]=ns.foreverLoot[6308] or {}; ns.foreverLoot[6308][2408]={5,22,7}
link(6308,2408)
ns.foreverLoot[15231]=ns.foreverLoot[15231] or {}; ns.foreverLoot[15231][2408]={1,22,1}
link(15231,2408)
add(2412,"Alina",33,33,0,{[1416]={19.05,91.73,19.7,90.6}})
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][2412]={1,2,1}
link(1710,2412)
add(2413,"Dermot",33,33,0,{[1416]={17.9,91.5,18.9,91.6}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2413]={1,2,1}
link(4306,2413)
add(2415,"Gardienne Belamoore",33,33,0,{[1416]={16.63,89.19}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2415]={2,2,4}
link(4306,2415)
add(2417,"Grel'borg the Miser",39,39,1,{[1416]={41.18,46.21}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2417]={1,1,1}
link(4306,2417)
add(2427,"Jailor Eston",24,24,0,{[1424]={75.56,42.29}})
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][2427]={1,3,1}
link(1205,2427)
add(2428,"Jailor Marlgen",24,24,0,{[1424]={77.96,40.07,79.66,40.59}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2428]={1,4,1}
link(2592,2428)
ns.foreverLoot[3385]=ns.foreverLoot[3385] or {}; ns.foreverLoot[3385][2428]={1,4,1}
link(3385,2428)
add(2442,"Cow",5,5,0,{[1417]={32.7,29.0},[1424]={32.88,36.42},[1429]={37.01,56.56},[2548]={46.22,82.23}})
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][2442]={1,1,1}
add(2448,"Commis Horrace Whitesteed",26,26,0,{[1424]={30.06,42.6}})
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][2448]={1,2,1}
link(1205,2448)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2448]={1,2,1}
link(4306,2448)
add(2449,"Citizen Wilkes",25,25,0,{[1424]={29.67,40.27,31.11,41.95,32.13,42.29,32.66,44.84,33.18,36.58,34.51,40.82}})
ns.foreverLoot[422]=ns.foreverLoot[422] or {}; ns.foreverLoot[422][2449]={1,10,1}
link(422,2449)
ns.foreverLoot[1820]=ns.foreverLoot[1820] or {}; ns.foreverLoot[1820][2449]={1,10,1}
link(1820,2449)
ns.foreverLoot[2219]=ns.foreverLoot[2219] or {}; ns.foreverLoot[2219][2449]={1,10,1}
link(2219,2449)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2449]={2,10,3}
link(2592,2449)
add(2451,"Farmer Kalaba",25,25,0,{[1424]={35.72,47.17,35.77,44.6,35.99,46.0}})
ns.foreverLoot[929]=ns.foreverLoot[929] or {}; ns.foreverLoot[929][2451]={1,9,1}
link(929,2451)
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][2451]={1,9,1}
link(1205,2451)
ns.foreverLoot[1206]=ns.foreverLoot[1206] or {}; ns.foreverLoot[1206][2451]={1,9,1}
link(1206,2451)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2451]={2,9,3}
link(2592,2451)
ns.foreverLoot[4538]=ns.foreverLoot[4538] or {}; ns.foreverLoot[4538][2451]={5,9,5}
link(4538,2451)
add(2503,"Contremaître d'Hillsbrad",27,28,0,{[1424]={27.82,59.21,28.02,53.2,29.86,54.27,30.2,58.1,30.84,54.18}})
ns.foreverLoot[1756]=ns.foreverLoot[1756] or {}; ns.foreverLoot[1756][2503]={1,6,1}
link(1756,2503)
ns.foreverLoot[2077]=ns.foreverLoot[2077] or {}; ns.foreverLoot[2077][2503]={1,6,1}
link(2077,2503)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2503]={1,6,2}
link(4306,2503)
add(2505,"Saltwater Snapjaw",49,50,0,{[1425]={74.76,71.25,75.58,66.91,75.74,72.25,76.25,73.45,76.39,71.58,76.52,68.15,76.64,65.13,76.64,82.9,76.7,66.23,76.93,69.67,77.41,63.77,77.68,62.3,78.09,66.2,78.2,70.5,78.35,68.79,78.66,63.03,78.8,61.37,79.19,59.2,79.41,61.07,80.54,60.19,81.49,44.59,81.53,55.58,81.78,50.22,82.12,52.07,83.18,42.1}})
ns.foreverLoot[3712]=ns.foreverLoot[3712] or {}; ns.foreverLoot[3712][2505]={11,23,11}
link(3712,2505)
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][2505]={22,28,22}
ns.foreverLoot[4555]=ns.foreverLoot[4555] or {}; ns.foreverLoot[4555][2505]={14,23,14}
link(4555,2505)
ns.foreverLoot[4556]=ns.foreverLoot[4556] or {}; ns.foreverLoot[4556][2505]={16,23,16}
link(4556,2505)
ns.foreverLoot[4603]=ns.foreverLoot[4603] or {}; ns.foreverLoot[4603][2505]={2,23,3}
link(4603,2505)
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][2505]={9,23,9}
link(7973,2505)
ns.foreverSkinning[8167]=ns.foreverSkinning[8167] or {}; ns.foreverSkinning[8167][2505]={14,28,21}
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][2505]={1,28,1}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][2505]={4,28,4}
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][2505]={1,28,3}
add(2521,"Gorille Crins-de-ciel",50,50,0,{[1434]={39.04,80.73,39.76,82.27}})
ns.foreverLoot[4096]=ns.foreverLoot[4096] or {}; ns.foreverLoot[4096][2521]={1,1,1}
link(4096,2521)
add(2522,"Traqueur jaguero",50,50,0,{[1434]={38.26,81.32}})
ns.foreverLoot[4580]=ns.foreverLoot[4580] or {}; ns.foreverLoot[4580][2522]={1,2,1}
link(4580,2522)
ns.foreverLoot[4581]=ns.foreverLoot[4581] or {}; ns.foreverLoot[4581][2522]={1,2,1}
link(4581,2522)
add(2535,"Maury \"Club Foot\" Wilkins",43,44,0,{[1434]={34.85,50.97}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2535]={1,4,1}
link(4306,2535)
ns.foreverLoot[6530]=ns.foreverLoot[6530] or {}; ns.foreverLoot[6530][2535]={2,4,2}
link(6530,2535)
ns.foreverLoot[248690]=ns.foreverLoot[248690] or {}; ns.foreverLoot[248690][2535]={1,4,1}
link(248690,2535)
add(2536,"Jon-Jon the Crow",43,44,0,{[1434]={34.66,52.52,34.77,51.17}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2536]={2,5,3}
link(4338,2536)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][2536]={1,5,1}
link(6149,2536)
ns.foreverLoot[6530]=ns.foreverLoot[6530] or {}; ns.foreverLoot[6530][2536]={1,5,1}
link(6530,2536)
ns.foreverLoot[9969]=ns.foreverLoot[9969] or {}; ns.foreverLoot[9969][2536]={1,5,1}
link(9969,2536)
add(2537,"Chucky \"Ten Thumbs\"",43,44,0,{[1434]={40.21,58.23,40.43,59.41}})
ns.foreverLoot[6530]=ns.foreverLoot[6530] or {}; ns.foreverLoot[6530][2537]={1,3,1}
link(6530,2537)
ns.foreverLoot[7469]=ns.foreverLoot[7469] or {}; ns.foreverLoot[7469][2537]={1,3,1}
link(7469,2537)
add(2545,"\"Pretty Boy\" Duncan",39,39,0,{[1434]={27.46,69.44,28.0,70.4}})
ns.foreverLoot[1707]=ns.foreverLoot[1707] or {}; ns.foreverLoot[1707][2545]={1,2,1}
link(1707,2545)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2545]={1,2,1}
link(4306,2545)
add(2546,"Fleet Master Firallon",48,48,0,{[1434]={30.68,90.38}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2546]={1,1,1}
link(4306,2546)
add(2548,"Capitaine Keelhaul",47,47,0,{[1434]={29.22,88.93}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2548]={1,2,2}
link(4306,2548)
add(2549,"Garr Salthoof",43,43,0,{[1434]={29.32,88.69}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2549]={1,2,1}
link(4338,2549)
add(2554,"Lanceur de haches Witherbark",32,33,0,{[1417]={59.7,74.1,63.1,73.2,64.0,68.3,64.1,72.2,64.1,73.7,65.4,64.5,66.6,63.8,70.7,60.6,72.0,61.4,73.6,64.2}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2554]={2,10,3}
link(4306,2554)
ns.foreverLoot[216483]=ns.foreverLoot[216483] or {}; ns.foreverLoot[216483][2554]={1,10,1}
link(216483,2554)
add(2555,"Sorcier-docteur Witherbark",33,34,0,{[1417]={60.3,71.3,64.1,73.8,64.2,71.8,65.1,69.0,66.7,63.8,68.1,71.5,69.8,66.8,71.2,66.7,72.0,61.6,72.7,67.1}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][2555]={1,10,1}
link(1708,2555)
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][2555]={1,10,1}
link(1710,2555)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2555]={5,10,10}
link(4306,2555)
add(2556,"Chasseuse de têtes Fânécorce",34,35,0,{[1417]={59.55,71.6,62.6,72.8,62.7,71.3,63.9,71.7,64.4,68.9,67.0,70.2,70.7,68.4,70.9,67.3,72.4,64.6}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2556]={4,11,7}
link(4306,2556)
ns.foreverLoot[216483]=ns.foreverLoot[216483] or {}; ns.foreverLoot[216483][2556]={1,11,1}
link(216483,2556)
ns.foreverLoot[262889]=ns.foreverLoot[262889] or {}; ns.foreverLoot[262889][2556]={1,11,1}
link(262889,2556)
add(2559,"Highland Strider",30,31,0,{[1417]={24.6,36.6,27.2,36.6,37.9,48.3,40.4,46.0,40.8,43.6,41.8,42.8,41.9,46.1,42.2,40.9,44.1,41.3,46.7,39.3,47.2,40.4,47.3,41.5,48.1,34.8,51.1,40.5,51.6,46.3,52.55,45.45,53.5,45.9,54.8,47.0,55.4,49.2,63.1,47.0}})
ns.foreverLoot[1696]=ns.foreverLoot[1696] or {}; ns.foreverLoot[1696][2559]={4,25,4}
link(1696,2559)
ns.foreverLoot[3685]=ns.foreverLoot[3685] or {}; ns.foreverLoot[3685][2559]={7,25,7}
link(3685,2559)
ns.foreverLoot[4461]=ns.foreverLoot[4461] or {}; ns.foreverLoot[4461][2559]={11,25,11}
link(4461,2559)
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][2559]={1,25,1}
link(5637,2559)
ns.foreverLoot[12184]=ns.foreverLoot[12184] or {}; ns.foreverLoot[12184][2559]={11,25,11}
link(12184,2559)
add(2560,"Highland Thrasher",33,34,0,{[1417]={43.4,36.0,43.6,34.5,46.9,35.3}})
ns.foreverLoot[3685]=ns.foreverLoot[3685] or {}; ns.foreverLoot[3685][2560]={1,3,1}
link(3685,2560)
ns.foreverLoot[4461]=ns.foreverLoot[4461] or {}; ns.foreverLoot[4461][2560]={3,3,3}
link(4461,2560)
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][2560]={1,3,1}
link(5637,2560)
ns.foreverLoot[12184]=ns.foreverLoot[12184] or {}; ns.foreverLoot[12184][2560]={2,3,2}
link(12184,2560)
add(2561,"Highland Fleshstalker",36,37,0,{[1417]={47.07,81.61,49.9,68.2,50.0,65.0,50.1,70.6,50.9,66.5,51.0,68.2,52.3,64.3,52.8,66.3,53.2,68.5,54.4,64.7,54.6,66.4}})
ns.foreverLoot[1696]=ns.foreverLoot[1696] or {}; ns.foreverLoot[1696][2561]={5,31,5}
link(1696,2561)
ns.foreverLoot[3685]=ns.foreverLoot[3685] or {}; ns.foreverLoot[3685][2561]={19,31,19}
link(3685,2561)
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][2561]={1,1,1}
ns.foreverLoot[4461]=ns.foreverLoot[4461] or {}; ns.foreverLoot[4461][2561]={11,31,11}
link(4461,2561)
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][2561]={1,31,1}
link(5637,2561)
ns.foreverLoot[9849]=ns.foreverLoot[9849] or {}; ns.foreverLoot[9849][2561]={1,31,1}
link(9849,2561)
ns.foreverLoot[9896]=ns.foreverLoot[9896] or {}; ns.foreverLoot[9896][2561]={1,31,1}
link(9896,2561)
ns.foreverLoot[12184]=ns.foreverLoot[12184] or {}; ns.foreverLoot[12184][2561]={12,31,12}
link(12184,2561)
add(2562,"Ogre Rochepoing",32,33,0,{[1417]={31.9,41.5,32.95,39.3,33.0,41.0,34.75,47.75,35.5,41.2,35.7,43.9,35.73,45.13,36.6,47.6,37.6,46.6}})
ns.foreverLoot[3813]=ns.foreverLoot[3813] or {}; ns.foreverLoot[3813][2562]={1,11,1}
link(3813,2562)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2562]={6,11,8}
link(4306,2562)
ns.foreverLoot[213544]=ns.foreverLoot[213544] or {}; ns.foreverLoot[213544][2562]={1,11,1}
link(213544,2562)
add(2563,"Plains Creeper",32,33,0,{[1417]={37.2,31.0,39.3,44.5,39.8,51.3,41.6,58.0,45.3,39.0,48.0,38.5,48.3,36.4,49.4,36.5,50.6,36.1,52.3,35.9,69.5,45.3,70.0,48.1,71.1,49.0,71.2,46.8,71.6,47.9,72.2,46.3}})
ns.foreverLoot[878]=ns.foreverLoot[878] or {}; ns.foreverLoot[878][2563]={2,22,2}
link(878,2563)
ns.foreverLoot[1074]=ns.foreverLoot[1074] or {}; ns.foreverLoot[1074][2563]={7,22,7}
link(1074,2563)
ns.foreverLoot[1081]=ns.foreverLoot[1081] or {}; ns.foreverLoot[1081][2563]={8,22,8}
link(1081,2563)
ns.foreverLoot[2251]=ns.foreverLoot[2251] or {}; ns.foreverLoot[2251][2563]={8,22,8}
link(2251,2563)
ns.foreverLoot[4337]=ns.foreverLoot[4337] or {}; ns.foreverLoot[4337][2563]={2,22,2}
link(4337,2563)
ns.foreverLoot[4585]=ns.foreverLoot[4585] or {}; ns.foreverLoot[4585][2563]={2,22,2}
link(4585,2563)
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][2563]={1,22,1}
link(5637,2563)
ns.foreverLoot[7412]=ns.foreverLoot[7412] or {}; ns.foreverLoot[7412][2563]={1,22,1}
link(7412,2563)
add(2564,"Massacreur Rochepoing",33,34,0,{[1417]={33.03,46.5,33.3,43.9,34.6,44.15}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][2564]={1,10,1}
link(1708,2564)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2564]={1,10,1}
link(2592,2564)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][2564]={1,10,1}
link(3771,2564)
ns.foreverLoot[3781]=ns.foreverLoot[3781] or {}; ns.foreverLoot[3781][2564]={1,10,1}
link(3781,2564)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2564]={4,10,5}
link(4306,2564)
add(2565,"Giant Plains Creeper",35,36,0,{[1417]={38.37,28.67,46.02,74.37,52.8,66.3,54.2,61.8,61.6,70.3}})
ns.foreverLoot[1074]=ns.foreverLoot[1074] or {}; ns.foreverLoot[1074][2565]={1,2,1}
link(1074,2565)
ns.foreverLoot[1081]=ns.foreverLoot[1081] or {}; ns.foreverLoot[1081][2565]={1,2,1}
link(1081,2565)
ns.foreverLoot[2251]=ns.foreverLoot[2251] or {}; ns.foreverLoot[2251][2565]={1,2,1}
link(2251,2565)
add(2566,"Brute Rochepoing",35,36,0,{[1417]={49.7,75.5,49.7,78.5,50.5,79.8,51.4,73.0,51.9,77.2,52.3,71.6,53.6,72.8,54.7,73.9,55.2,72.2}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2566]={4,10,7}
link(4306,2566)
add(2569,"Marteleur Rochepoing",37,38,1,{[1417]={20.0,67.6,21.3,67.5,22.5,66.7,24.2,65.7,24.3,64.5,24.6,60.4}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][2569]={1,7,1}
link(1708,2569)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][2569]={1,7,1}
link(3771,2569)
ns.foreverLoot[3811]=ns.foreverLoot[3811] or {}; ns.foreverLoot[3811][2569]={1,7,1}
link(3811,2569)
ns.foreverLoot[3864]=ns.foreverLoot[3864] or {}; ns.foreverLoot[3864][2569]={1,7,1}
link(3864,2569)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2569]={2,7,6}
link(4306,2569)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2569]={1,7,3}
link(4338,2569)
add(2570,"Chaman Rochepoing",38,39,1,{[1417]={18.6,66.3,19.5,64.5,20.0,67.4,21.1,67.4}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][2570]={1,4,1}
link(1708,2570)
ns.foreverLoot[4059]=ns.foreverLoot[4059] or {}; ns.foreverLoot[4059][2570]={1,4,1}
link(4059,2570)
add(2571,"Seigneur Rochepoing",39,40,1,{[1417]={18.6,69.1,19.1,66.0,19.9,67.3,20.1,66.2,21.1,67.7}})
ns.foreverLoot[1207]=ns.foreverLoot[1207] or {}; ns.foreverLoot[1207][2571]={1,5,1}
link(1207,2571)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][2571]={1,5,1}
link(3771,2571)
ns.foreverLoot[7480]=ns.foreverLoot[7480] or {}; ns.foreverLoot[7480][2571]={1,5,1}
link(7480,2571)
add(2579,"Mesa Buzzard",34,35,0,{[1417]={51.7,65.1,55.2,66.7}})
ns.foreverLoot[3404]=ns.foreverLoot[3404] or {}; ns.foreverLoot[3404][2579]={2,2,2}
link(3404,2579)
ns.foreverLoot[5116]=ns.foreverLoot[5116] or {}; ns.foreverLoot[5116][2579]={1,2,1}
link(5116,2579)
ns.foreverLoot[11416]=ns.foreverLoot[11416] or {}; ns.foreverLoot[11416][2579]={1,2,1}
link(11416,2579)
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][2579]={1,2,1}
link(12037,2579)
add(2580,"Elder Mesa Buzzard",37,38,0,{[1417]={45.8,79.3}})
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][2580]={1,1,1}
link(12037,2580)
add(2581,"Milicienne des Dabyrie",31,32,0,{[1417]={54.1,40.5,55.5,36.3}})
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][2581]={1,2,1}
link(1710,2581)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2581]={1,2,1}
link(4306,2581)
add(2582,"Travailleur des Dabyrie",30,31,0,{[1417]={53.8,37.5,54.8,37.8,55.5,36.1}})
ns.foreverLoot[2290]=ns.foreverLoot[2290] or {}; ns.foreverLoot[2290][2582]={1,2,1}
link(2290,2582)
add(2586,"Malandrin du Syndicat",30,31,0,{[1417]={29.0,28.2,29.5,26.6,30.1,29.0,30.4,27.9,31.5,31.1,32.5,31.7,32.9,24.8,34.0,26.8,35.1,30.0}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2586]={1,16,2}
link(2592,2586)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2586]={4,16,6}
link(4306,2586)
ns.foreverLoot[5113]=ns.foreverLoot[5113] or {}; ns.foreverLoot[5113][2586]={2,16,2}
link(5113,2586)
ns.foreverLoot[6986]=ns.foreverLoot[6986] or {}; ns.foreverLoot[6986][2586]={1,16,1}
link(6986,2586)
ns.foreverLoot[9828]=ns.foreverLoot[9828] or {}; ns.foreverLoot[9828][2586]={1,16,1}
link(9828,2586)
add(2587,"Eclaireur du Syndicat",32,33,0,{[1417]={31.3,26.4,31.4,27.6,32.4,30.2,32.7,31.4,33.8,28.1}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2587]={1,3,2}
link(4306,2587)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2587]={1,3,1}
link(4338,2587)
add(2588,"Syndicate Prowler",36,37,1,{[1417]={26.8,62.3,27.9,61.0,29.2,61.1,29.3,62.5}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2588]={1,4,4}
link(4306,2588)
ns.foreverLoot[15234]=ns.foreverLoot[15234] or {}; ns.foreverLoot[15234][2588]={1,4,1}
link(15234,2588)
add(2589,"Mercenaire du Syndicat",31,32,0,{[1417]={31.0,25.1,31.0,28.1,31.3,26.2,31.6,30.0,32.3,31.0,32.4,26.3,33.7,27.3,33.7,29.0}})
ns.foreverLoot[1711]=ns.foreverLoot[1711] or {}; ns.foreverLoot[1711][2589]={1,10,1}
link(1711,2589)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2589]={3,10,3}
link(4306,2589)
ns.foreverLoot[6986]=ns.foreverLoot[6986] or {}; ns.foreverLoot[6986][2589]={1,10,1}
link(6986,2589)
ns.foreverLoot[213544]=ns.foreverLoot[213544] or {}; ns.foreverLoot[213544][2589]={1,10,1}
link(213544,2589)
ns.foreverLoot[255723]=ns.foreverLoot[255723] or {}; ns.foreverLoot[255723][2589]={1,10,1}
link(255723,2589)
add(2590,"Syndicate Conjuror",35,36,1,{[1417]={26.8,62.3,27.1,60.5}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][2590]={1,2,1}
link(2592,2590)
ns.foreverLoot[5113]=ns.foreverLoot[5113] or {}; ns.foreverLoot[5113][2590]={1,2,1}
link(5113,2590)
add(2591,"Magus du Syndicat",37,38,1,{[1417]={28.3,60.5}})
ns.foreverLoot[5113]=ns.foreverLoot[5113] or {}; ns.foreverLoot[5113][2591]={1,2,1}
link(5113,2591)
add(2635,"Elder Saltwater Crocolisk",38,38,1,{[1434]={22.3,19.88,29.23,22.25,29.8,25.75}})
ns.foreverLoot[770]=ns.foreverLoot[770] or {}; ns.foreverLoot[770][2635]={2,3,2}
link(770,2635)
ns.foreverLoot[3667]=ns.foreverLoot[3667] or {}; ns.foreverLoot[3667][2635]={1,3,1}
link(3667,2635)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][2635]={2,2,2}
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][2635]={2,3,2}
link(12037,2635)
add(2639,"Vilebranch Axe Thrower",45,46,0,{[1425]={50.14,64.63}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][2639]={2,3,2}
link(1520,2639)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2639]={1,3,1}
link(4306,2639)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2639]={2,3,4}
link(4338,2639)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][2639]={1,3,1}
link(4599,2639)
ns.foreverLoot[8151]=ns.foreverLoot[8151] or {}; ns.foreverLoot[8151][2639]={1,3,1}
link(8151,2639)
add(2640,"Vilebranch Witch Doctor",46,47,0,{[1425]={65.6,68.52,65.71,70.27,67.14,66.47,67.55,68.7,67.86,70.06}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][2640]={1,7,1}
link(1520,2640)
ns.foreverLoot[3968]=ns.foreverLoot[3968] or {}; ns.foreverLoot[3968][2640]={1,7,1}
link(3968,2640)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2640]={1,7,3}
link(4338,2640)
ns.foreverLoot[4638]=ns.foreverLoot[4638] or {}; ns.foreverLoot[4638][2640]={1,7,1}
link(4638,2640)
ns.foreverLoot[9259]=ns.foreverLoot[9259] or {}; ns.foreverLoot[9259][2640]={1,7,1}
link(9259,2640)
add(2641,"Vilebranch Headhunter",46,47,1,{[1425]={64.11,68.99,65.24,69.5,67.84,70.26}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][2641]={1,3,1}
link(1520,2641)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2641]={1,3,1}
link(4338,2641)
ns.foreverLoot[8152]=ns.foreverLoot[8152] or {}; ns.foreverLoot[8152][2641]={2,3,2}
link(8152,2641)
add(2642,"Vilebranch Shadowcaster",47,48,1,{[1425]={63.7,67.99,64.23,66.23,64.5,71.34,65.19,69.2,65.32,73.26,66.06,72.2,67.95,73.17}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][2642]={3,7,3}
link(1520,2642)
ns.foreverLoot[4007]=ns.foreverLoot[4007] or {}; ns.foreverLoot[4007][2642]={1,7,1}
link(4007,2642)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2642]={2,7,6}
link(4338,2642)
ns.foreverLoot[9259]=ns.foreverLoot[9259] or {}; ns.foreverLoot[9259][2642]={3,7,3}
link(9259,2642)
add(2643,"Vilebranch Berserker",47,48,1,{[1425]={63.79,70.48,63.8,68.7,64.23,66.09,64.29,67.22,64.58,71.35,66.03,72.18,66.25,73.14,67.84,72.36}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][2643]={4,12,4}
link(1520,2643)
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][2643]={1,12,1}
link(1645,2643)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2643]={3,12,11}
link(4338,2643)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][2643]={1,12,1}
link(4599,2643)
ns.foreverLoot[9259]=ns.foreverLoot[9259] or {}; ns.foreverLoot[9259][2643]={5,12,5}
link(9259,2643)
add(2644,"Vilebranch Hideskinner",48,49,1,{[1425]={59.02,72.22,60.46,72.35,62.36,66.16,62.54,68.62,63.05,72.52,63.93,73.98,64.35,80.27,64.89,74.99,66.23,74.62,66.25,75.4,67.07,80.03,67.29,75.3}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][2644]={2,7,2}
link(1520,2644)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2644]={2,7,5}
link(4338,2644)
ns.foreverLoot[8153]=ns.foreverLoot[8153] or {}; ns.foreverLoot[8153][2644]={1,7,2}
link(8153,2644)
ns.foreverLoot[9259]=ns.foreverLoot[9259] or {}; ns.foreverLoot[9259][2644]={3,7,3}
link(9259,2644)
ns.foreverLoot[9964]=ns.foreverLoot[9964] or {}; ns.foreverLoot[9964][2644]={1,7,1}
link(9964,2644)
ns.foreverLoot[10058]=ns.foreverLoot[10058] or {}; ns.foreverLoot[10058][2644]={1,7,1}
link(10058,2644)
add(2645,"Vilebranch Shadow Hunter",48,49,1,{[1425]={57.61,69.73,58.81,69.18,60.35,71.54,62.12,70.76,62.37,66.17,62.47,71.85,62.51,68.51,63.31,72.7,65.2,74.55,66.33,75.24}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][2645]={7,15,7}
link(1520,2645)
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][2645]={1,15,1}
link(3928,2645)
ns.foreverLoot[3962]=ns.foreverLoot[3962] or {}; ns.foreverLoot[3962][2645]={1,15,1}
link(3962,2645)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2645]={9,15,23}
link(4338,2645)
ns.foreverLoot[8153]=ns.foreverLoot[8153] or {}; ns.foreverLoot[8153][2645]={1,15,2}
link(8153,2645)
ns.foreverLoot[9259]=ns.foreverLoot[9259] or {}; ns.foreverLoot[9259][2645]={6,15,6}
link(9259,2645)
add(2646,"Vilebranch Blood Drinker",49,50,1,{[1425]={58.09,70.17,58.12,71.88,58.53,69.15,58.93,67.8,60.42,69.64,60.44,72.33,63.19,82.9,65.16,80.46}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][2646]={3,13,3}
link(1520,2646)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2646]={5,13,11}
link(4338,2646)
ns.foreverLoot[8112]=ns.foreverLoot[8112] or {}; ns.foreverLoot[8112][2646]={1,13,1}
link(8112,2646)
ns.foreverLoot[8152]=ns.foreverLoot[8152] or {}; ns.foreverLoot[8152][2646]={1,13,1}
link(8152,2646)
ns.foreverLoot[8153]=ns.foreverLoot[8153] or {}; ns.foreverLoot[8153][2646]={1,13,1}
link(8153,2646)
ns.foreverLoot[9259]=ns.foreverLoot[9259] or {}; ns.foreverLoot[9259][2646]={4,13,4}
link(9259,2646)
ns.foreverLoot[9939]=ns.foreverLoot[9939] or {}; ns.foreverLoot[9939][2646]={1,13,1}
link(9939,2646)
add(2647,"Vilebranch Soul Eater",49,50,1,{[1425]={58.16,71.22,58.22,72.73,58.63,67.19,60.16,72.33,60.62,68.82,61.27,70.37,65.08,81.07}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][2647]={5,14,5}
link(1520,2647)
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][2647]={1,14,1}
link(1645,2647)
ns.foreverLoot[3938]=ns.foreverLoot[3938] or {}; ns.foreverLoot[3938][2647]={1,14,1}
link(3938,2647)
ns.foreverLoot[3963]=ns.foreverLoot[3963] or {}; ns.foreverLoot[3963][2647]={1,14,1}
link(3963,2647)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2647]={7,14,17}
link(4338,2647)
ns.foreverLoot[4419]=ns.foreverLoot[4419] or {}; ns.foreverLoot[4419][2647]={1,14,1}
link(4419,2647)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][2647]={2,14,2}
link(4599,2647)
ns.foreverLoot[4638]=ns.foreverLoot[4638] or {}; ns.foreverLoot[4638][2647]={1,14,1}
link(4638,2647)
ns.foreverLoot[8153]=ns.foreverLoot[8153] or {}; ns.foreverLoot[8153][2647]={1,14,2}
link(8153,2647)
ns.foreverLoot[9259]=ns.foreverLoot[9259] or {}; ns.foreverLoot[9259][2647]={11,14,11}
link(9259,2647)
add(2648,"Vilebranch Aman'zasi Guard",50,51,1,{[1425]={54.7,83.66,55.52,84.62,55.65,83.34,56.55,85.25,56.9,83.41,57.24,86.3,57.34,84.81,57.37,69.31,57.57,75.19,57.83,80.24,58.12,81.91,58.12,82.67,58.73,76.89,58.8,75.6,58.85,78.83,59.59,77.89,60.36,79.18,61.73,81.0}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][2648]={5,25,5}
link(1520,2648)
ns.foreverLoot[4004]=ns.foreverLoot[4004] or {}; ns.foreverLoot[4004][2648]={1,25,1}
link(4004,2648)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2648]={9,25,25}
link(4338,2648)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][2648]={1,25,1}
link(4599,2648)
ns.foreverLoot[7527]=ns.foreverLoot[7527] or {}; ns.foreverLoot[7527][2648]={1,25,1}
link(7527,2648)
ns.foreverLoot[8152]=ns.foreverLoot[8152] or {}; ns.foreverLoot[8152][2648]={1,25,1}
link(8152,2648)
ns.foreverLoot[8153]=ns.foreverLoot[8153] or {}; ns.foreverLoot[8153][2648]={3,25,7}
link(8153,2648)
ns.foreverLoot[9259]=ns.foreverLoot[9259] or {}; ns.foreverLoot[9259][2648]={2,25,2}
link(9259,2648)
ns.foreverLoot[15227]=ns.foreverLoot[15227] or {}; ns.foreverLoot[15227][2648]={1,25,1}
link(15227,2648)
ns.foreverLoot[213546]=ns.foreverLoot[213546] or {}; ns.foreverLoot[213546][2648]={1,25,1}
link(213546,2648)
add(2649,"Witherbark Scalper",40,41,0,{[1425]={23.14,57.95,24.6,58.86,25.13,57.79,25.16,60.58,25.22,55.97}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][2649]={1,5,1}
link(1520,2649)
ns.foreverLoot[3797]=ns.foreverLoot[3797] or {}; ns.foreverLoot[3797][2649]={1,5,1}
link(3797,2649)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2649]={3,5,4}
link(4338,2649)
ns.foreverLoot[9259]=ns.foreverLoot[9259] or {}; ns.foreverLoot[9259][2649]={3,5,3}
link(9259,2649)
add(2650,"Witherbark Zealot",41,42,0,{[1425]={21.83,56.58,22.84,56.42,23.21,57.96,23.88,58.41,24.85,58.99}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][2650]={2,8,2}
link(1520,2650)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2650]={2,8,3}
link(4338,2650)
add(2651,"Witherbark Hideskinner",42,43,0,{[1425]={28.88,56.49,29.25,57.53,30.52,58.1,31.37,59.19,32.09,56.27,32.87,57.57}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][2651]={1,10,1}
link(1520,2651)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2651]={3,10,4}
link(4338,2651)
ns.foreverLoot[4589]=ns.foreverLoot[4589] or {}; ns.foreverLoot[4589][2651]={1,10,1}
link(4589,2651)
ns.foreverLoot[8151]=ns.foreverLoot[8151] or {}; ns.foreverLoot[8151][2651]={1,10,1}
link(8151,2651)
ns.foreverLoot[9259]=ns.foreverLoot[9259] or {}; ns.foreverLoot[9259][2651]={2,10,2}
link(9259,2651)
add(2652,"Witherbark Venomblood",43,43,0,{[1425]={31.24,58.97,31.95,57.71,32.24,60.99}})
ns.foreverLoot[9259]=ns.foreverLoot[9259] or {}; ns.foreverLoot[9259][2652]={1,1,1}
link(9259,2652)
add(2653,"Witherbark Sadist",44,45,0,{[1425]={31.54,70.34,32.38,67.76,32.86,75.15,34.77,72.13,35.57,66.25,35.89,63.46,40.15,65.7}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][2653]={5,30,5}
link(1520,2653)
ns.foreverLoot[4006]=ns.foreverLoot[4006] or {}; ns.foreverLoot[4006][2653]={1,30,1}
link(4006,2653)
ns.foreverLoot[4018]=ns.foreverLoot[4018] or {}; ns.foreverLoot[4018][2653]={1,30,1}
link(4018,2653)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2653]={3,30,5}
link(4306,2653)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2653]={12,30,16}
link(4338,2653)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][2653]={2,30,2}
link(4599,2653)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][2653]={1,30,1}
link(6149,2653)
ns.foreverLoot[8151]=ns.foreverLoot[8151] or {}; ns.foreverLoot[8151][2653]={1,30,1}
link(8151,2653)
ns.foreverLoot[8153]=ns.foreverLoot[8153] or {}; ns.foreverLoot[8153][2653]={2,30,4}
link(8153,2653)
ns.foreverLoot[9259]=ns.foreverLoot[9259] or {}; ns.foreverLoot[9259][2653]={13,30,13}
link(9259,2653)
ns.foreverLoot[15287]=ns.foreverLoot[15287] or {}; ns.foreverLoot[15287][2653]={1,30,1}
link(15287,2653)
ns.foreverLoot[248694]=ns.foreverLoot[248694] or {}; ns.foreverLoot[248694][2653]={1,30,1}
link(248694,2653)
add(2654,"Witherbark Caller",45,46,0,{[1425]={32.06,67.14,32.67,76.34,40.15,65.7}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][2654]={1,3,1}
link(1520,2654)
ns.foreverLoot[9294]=ns.foreverLoot[9294] or {}; ns.foreverLoot[9294][2654]={1,3,1}
link(9294,2654)
add(2655,"Limace verte",46,47,0,{[1425]={45.13,42.39,46.04,39.46,48.0,41.03,48.2,42.21,48.58,40.67}})
ns.foreverLoot[3671]=ns.foreverLoot[3671] or {}; ns.foreverLoot[3671][2655]={1,4,1}
link(3671,2655)
ns.foreverLoot[3676]=ns.foreverLoot[3676] or {}; ns.foreverLoot[3676][2655]={1,4,1}
link(3676,2655)
ns.foreverLoot[213547]=ns.foreverLoot[213547] or {}; ns.foreverLoot[213547][2655]={1,4,1}
link(213547,2655)
add(2656,"Limon de jade",47,48,0,{[1425]={45.37,42.5,45.68,39.88,46.8,40.27,60.61,43.02}})
ns.foreverLoot[8199]=ns.foreverLoot[8199] or {}; ns.foreverLoot[8199][2656]={1,3,1}
link(8199,2656)
ns.foreverLoot[11975]=ns.foreverLoot[11975] or {}; ns.foreverLoot[11975][2656]={1,3,1}
link(11975,2656)
ns.foreverLoot[12032]=ns.foreverLoot[12032] or {}; ns.foreverLoot[12032][2656]={1,3,1}
link(12032,2656)
add(2658,"Razorbeak Gryphon",43,45,0,{[1425]={26.83,68.57,28.85,64.24,48.04,59.01}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][2658]={1,1,1}
add(2680,"Vilebranch Wolf Pup",46,47,0,{[1425]={45.25,66.75,46.94,65.49,48.19,65.49,49.42,65.34,63.64,69.34,64.11,70.79,64.29,67.4,64.91,72.31,65.63,70.27,65.96,69.07,67.86,68.9}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][2680]={4,4,4}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][2680]={4,12,4}
link(4583,2680)
ns.foreverLoot[4584]=ns.foreverLoot[4584] or {}; ns.foreverLoot[4584][2680]={2,12,2}
link(4584,2680)
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][2680]={2,12,2}
link(12203,2680)
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][2680]={4,12,4}
link(12208,2680)
add(2681,"Vilebranch Raiding Wolf",50,51,1,{[1425]={58.52,66.22,58.67,64.92,59.29,75.08,59.48,78.05,59.59,76.25,60.36,79.19}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][2681]={2,3,4}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][2681]={1,1,1}
link(4583,2681)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][2681]={1,3,1}
add(2686,"Witherbark Broodguard",44,45,0,{[1425]={30.63,69.57,31.0,70.75,31.25,72.28,31.51,73.84,32.23,71.58,32.61,73.06,33.1,70.23,33.2,72.95,34.05,69.06,34.38,73.64,34.69,67.21,34.76,62.5,34.88,69.51,34.89,72.13,34.95,68.02,35.2,70.76,35.33,74.42,35.76,64.53,36.29,68.33,36.75,67.56}})
ns.foreverLoot[1074]=ns.foreverLoot[1074] or {}; ns.foreverLoot[1074][2686]={4,46,4}
link(1074,2686)
ns.foreverLoot[4337]=ns.foreverLoot[4337] or {}; ns.foreverLoot[4337][2686]={7,46,7}
link(4337,2686)
ns.foreverLoot[4585]=ns.foreverLoot[4585] or {}; ns.foreverLoot[4585][2686]={23,46,23}
link(4585,2686)
ns.foreverLoot[10089]=ns.foreverLoot[10089] or {}; ns.foreverLoot[10089][2686]={1,46,1}
link(10089,2686)
ns.foreverLoot[10285]=ns.foreverLoot[10285] or {}; ns.foreverLoot[10285][2686]={3,46,3}
link(10285,2686)
ns.foreverLoot[12205]=ns.foreverLoot[12205] or {}; ns.foreverLoot[12205][2686]={24,46,24}
link(12205,2686)
add(2691,"Highvale Outrunner",43,44,0,{[1425]={30.49,50.86,32.5,50.52,33.07,42.74,33.27,47.41,33.61,54.29,33.62,48.5}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2691]={1,9,1}
link(4306,2691)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2691]={4,9,6}
link(4338,2691)
add(2692,"Highvale Scout",44,45,0,{[1425]={29.39,48.46,29.51,49.67,30.53,49.7,30.53,50.41,32.01,48.72,32.34,49.79,32.86,46.48,32.87,44.14,33.06,42.73,33.19,47.61,33.31,49.97}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2692]={1,11,2}
link(4306,2692)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2692]={2,11,3}
link(4338,2692)
add(2693,"Highvale Marksman",45,46,0,{[1425]={28.09,44.88,28.83,46.59,29.29,49.59,29.59,48.48,31.28,48.42,32.2,46.23,32.3,44.1,32.35,47.34,32.41,43.01}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][2693]={1,15,1}
link(1645,2693)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2693]={2,15,3}
link(4306,2693)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2693]={6,15,8}
link(4338,2693)
ns.foreverLoot[4602]=ns.foreverLoot[4602] or {}; ns.foreverLoot[4602][2693]={1,15,1}
link(4602,2693)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][2693]={1,15,1}
link(6149,2693)
add(2694,"Highvale Ranger",46,47,0,{[1425]={29.72,43.42,29.9,48.86,30.93,47.39,31.12,48.16,32.55,50.57,33.58,54.35}})
ns.foreverLoot[3938]=ns.foreverLoot[3938] or {}; ns.foreverLoot[3938][2694]={1,6,1}
link(3938,2694)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2694]={3,6,7}
link(4338,2694)
ns.foreverLoot[4602]=ns.foreverLoot[4602] or {}; ns.foreverLoot[4602][2694]={1,6,1}
link(4602,2694)
add(2701,"Dustbelcher Ogre",38,39,0,{[1418]={27.85,59.96,29.1,53.4,29.27,62.42}})
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][2701]={1,6,1}
link(1710,2701)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2701]={1,6,1}
link(4306,2701)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2701]={1,6,1}
link(4338,2701)
ns.foreverLoot[213543]=ns.foreverLoot[213543] or {}; ns.foreverLoot[213543][2701]={1,6,1}
link(213543,2701)
add(2715,"Dustbelcher Brute",39,40,0,{[1418]={28.49,61.29,30.3,61.0,31.56,61.16}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2715]={1,4,3}
link(4306,2715)
add(2716,"Chasseur Wyrm Crache-poussières",40,41,0,{[1418]={7.92,78.25,8.0,72.2,10.99,81.9,11.01,74.14,11.24,77.37,12.32,80.28}})
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][2716]={1,9,1}
link(1710,2716)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][2716]={1,9,1}
link(3771,2716)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2716]={3,9,5}
link(4306,2716)
add(2717,"Marteleur Crache-poussières",41,42,0,{[1418]={7.5,73.4,8.3,81.63,9.27,79.91,9.53,81.44,9.55,76.46,10.95,75.21,20.62,58.61}})
ns.foreverLoot[1613]=ns.foreverLoot[1613] or {}; ns.foreverLoot[1613][2717]={1,8,1}
link(1613,2717)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][2717]={1,8,1}
link(4306,2717)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2717]={2,8,4}
link(4338,2717)
add(2718,"Chaman Crache-poussières",42,43,0,{[1418]={8.27,83.86,8.39,76.16,9.77,77.67,10.76,79.88,20.52,58.55}})
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][2718]={1,7,1}
link(4599,2718)
add(2720,"Ogre-mage Crache-poussières",43,44,0,{[1418]={7.61,85.5}})
ns.foreverLoot[249512]=ns.foreverLoot[249512] or {}; ns.foreverLoot[249512][2720]={1,1,1}
link(249512,2720)
add(2725,"Dragonnet flamboyant",41,43,0,{[1418]={69.08,52.69,72.55,65.55,75.42,62.16,80.31,57.61,80.82,61.77,83.43,33.25}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][2725]={3,8,3}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][2725]={3,8,3}
ns.foreverLoot[4460]=ns.foreverLoot[4460] or {}; ns.foreverLoot[4460][2725]={6,11,6}
link(4460,2725)
ns.foreverLoot[6444]=ns.foreverLoot[6444] or {}; ns.foreverLoot[6444][2725]={3,11,3}
link(6444,2725)
ns.foreverSkinning[8165]=ns.foreverSkinning[8165] or {}; ns.foreverSkinning[8165][2725]={1,8,1}
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][2725]={1,8,1}
add(2726,"Gardien des terres brûlées",43,45,1,{[1418]={81.28,56.71,81.43,49.64,81.93,54.25,82.49,48.98}})
ns.foreverLoot[3864]=ns.foreverLoot[3864] or {}; ns.foreverLoot[3864][2726]={1,6,1}
link(3864,2726)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][2726]={2,7,3}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][2726]={5,7,6}
ns.foreverLoot[4402]=ns.foreverLoot[4402] or {}; ns.foreverLoot[4402][2726]={2,6,2}
link(4402,2726)
ns.foreverLoot[4460]=ns.foreverLoot[4460] or {}; ns.foreverLoot[4460][2726]={5,6,5}
link(4460,2726)
add(2729,"Elder Crag Coyote",39,40,0,{[1418]={7.93,61.61,9.34,63.29,11.6,63.6,11.79,66.37,11.9,68.1,12.72,61.94,12.78,64.0,12.8,63.0,13.1,65.6,13.5,70.4,13.8,69.2,14.46,64.2,14.5,67.4,14.67,65.35,17.3,65.1,18.64,58.31,19.02,54.56,19.34,57.16,21.79,56.43,22.62,76.31,23.32,54.93,23.87,59.9,24.53,58.25,24.62,55.37,24.85,74.09,26.4,51.5,26.9,49.9,28.1,47.36,28.1,52.0,28.76,62.95,29.17,52.63,29.61,65.5,30.03,71.94,30.19,61.82,30.92,73.07,31.16,69.59,34.68,62.12,37.58,55.33,38.9,65.7,39.71,69.45}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][2729]={26,36,26}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][2729]={3,36,3}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][2729]={7,36,7}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][2729]={8,85,8}
link(4583,2729)
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][2729]={6,85,6}
link(5637,2729)
ns.foreverLoot[6412]=ns.foreverLoot[6412] or {}; ns.foreverLoot[6412][2729]={1,85,1}
link(6412,2729)
ns.foreverLoot[7463]=ns.foreverLoot[7463] or {}; ns.foreverLoot[7463][2729]={1,85,1}
link(7463,2729)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][2729]={1,85,1}
link(8146,2729)
ns.foreverLoot[10301]=ns.foreverLoot[10301] or {}; ns.foreverLoot[10301][2729]={1,85,1}
link(10301,2729)
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][2729]={34,85,34}
link(12203,2729)
ns.foreverLoot[248710]=ns.foreverLoot[248710] or {}; ns.foreverLoot[248710][2729]={1,85,1}
link(248710,2729)
add(2731,"Traqueur des crêtes",36,37,0,{[1418]={33.93,41.4,37.6,48.3,43.9,39.8,46.3,37.9,54.1,15.4,61.24,45.29}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][2731]={1,1,1}
add(2732,"Ridge Huntress",38,39,0,{[1418]={33.49,53.41,33.6,44.01,35.6,54.3,41.5,68.11,43.4,73.9,43.69,68.51,46.51,71.74,46.88,52.03}})
ns.foreverLoot[1688]=ns.foreverLoot[1688] or {}; ns.foreverLoot[1688][2732]={3,3,3}
link(1688,2732)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][2732]={1,2,1}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][2732]={1,2,1}
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][2732]={1,3,1}
link(8146,2732)
add(2734,"Ridge Stalker Patriarch",40,41,0,{[1418]={6.4,56.2,15.0,49.0,17.97,68.7}})
ns.foreverLoot[1688]=ns.foreverLoot[1688] or {}; ns.foreverLoot[1688][2734]={1,2,1}
link(1688,2734)
ns.foreverLoot[4580]=ns.foreverLoot[4580] or {}; ns.foreverLoot[4580][2734]={1,2,1}
link(4580,2734)
ns.foreverLoot[12202]=ns.foreverLoot[12202] or {}; ns.foreverLoot[12202][2734]={1,2,1}
link(12202,2734)
add(2735,"Elémentaire de roche inférieur",37,39,0,{[1418]={14.3,38.8,15.2,41.65,15.9,42.4,16.8,38.8,17.6,41.2,18.85,45.7,19.13,42.8,20.51,43.62,20.8,47.8,21.04,45.56,22.6,43.3,22.93,47.44,23.7,45.24}})
ns.foreverLoot[4552]=ns.foreverLoot[4552] or {}; ns.foreverLoot[4552][2735]={3,29,3}
link(4552,2735)
ns.foreverLoot[4553]=ns.foreverLoot[4553] or {}; ns.foreverLoot[4553][2735]={10,29,10}
link(4553,2735)
ns.foreverLoot[4784]=ns.foreverLoot[4784] or {}; ns.foreverLoot[4784][2735]={17,29,17}
link(4784,2735)
ns.foreverLoot[7067]=ns.foreverLoot[7067] or {}; ns.foreverLoot[7067][2735]={3,29,3}
link(7067,2735)
ns.foreverLoot[7465]=ns.foreverLoot[7465] or {}; ns.foreverLoot[7465][2735]={1,29,1}
link(7465,2735)
ns.foreverLoot[7912]=ns.foreverLoot[7912] or {}; ns.foreverLoot[7912][2735]={9,29,14}
link(7912,2735)
ns.foreverLoot[8150]=ns.foreverLoot[8150] or {}; ns.foreverLoot[8150][2735]={4,29,4}
link(8150,2735)
ns.foreverLoot[9854]=ns.foreverLoot[9854] or {}; ns.foreverLoot[9854][2735]={1,29,1}
link(9854,2735)
ns.foreverLoot[213543]=ns.foreverLoot[213543] or {}; ns.foreverLoot[213543][2735]={1,29,1}
link(213543,2735)
add(2757,"Cinglenoir",50,50,1,{[1418]={82.84,50.46}})
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][2757]={1,1,2}
add(2759,"Hematus",50,50,1,{[1418]={82.72,50.97}})
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][2759]={1,1,2}
add(2760,"Burning Exile",38,39,0,{[1417]={24.5,29.7,24.9,32.2,25.2,30.7,25.9,29.8}})
ns.foreverLoot[3857]=ns.foreverLoot[3857] or {}; ns.foreverLoot[3857][2760]={2,4,2}
link(3857,2760)
ns.foreverLoot[4479]=ns.foreverLoot[4479] or {}; ns.foreverLoot[4479][2760]={1,4,1}
link(4479,2760)
ns.foreverLoot[4787]=ns.foreverLoot[4787] or {}; ns.foreverLoot[4787][2760]={3,4,3}
link(4787,2760)
add(2791,"Enraged Rock Elemental",42,43,0,{[1418]={54.1,86.4,56.1,82.0}})
ns.foreverLoot[4552]=ns.foreverLoot[4552] or {}; ns.foreverLoot[4552][2791]={1,2,1}
link(4552,2791)
ns.foreverLoot[4784]=ns.foreverLoot[4784] or {}; ns.foreverLoot[4784][2791]={1,2,1}
link(4784,2791)
ns.foreverLoot[7912]=ns.foreverLoot[7912] or {}; ns.foreverLoot[7912][2791]={1,2,1}
link(7912,2791)
add(2829,"Busard affamé",35,36,0,{[1418]={54.5,22.8,65.1,44.46}})
ns.foreverLoot[3404]=ns.foreverLoot[3404] or {}; ns.foreverLoot[3404][2829]={1,1,1}
link(3404,2829)
add(2830,"Buzzard",37,39,0,{[1418]={56.66,49.47,62.8,54.7}})
ns.foreverLoot[3404]=ns.foreverLoot[3404] or {}; ns.foreverLoot[3404][2830]={1,2,1}
link(3404,2830)
ns.foreverLoot[5116]=ns.foreverLoot[5116] or {}; ns.foreverLoot[5116][2830]={1,2,1}
link(5116,2830)
ns.foreverLoot[11416]=ns.foreverLoot[11416] or {}; ns.foreverLoot[11416][2830]={1,2,1}
link(11416,2830)
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][2830]={1,2,1}
link(12037,2830)
add(2831,"Giant Buzzard",39,41,0,{[1418]={8.3,69.4,13.55,70.95,15.37,62.2,15.5,67.3,15.9,58.6,16.98,60.88,17.11,62.11,17.76,64.95,17.78,58.92,19.3,78.4,19.8,49.2,20.5,50.14,21.37,79.27,22.62,76.31,23.55,56.26,25.5,73.1,27.0,50.8,27.02,48.04,30.12,63.05,30.46,67.58,31.16,69.57,31.27,72.5,31.72,63.11,31.9,76.6,32.03,67.2}})
ns.foreverLoot[1464]=ns.foreverLoot[1464] or {}; ns.foreverLoot[1464][2831]={16,33,16}
link(1464,2831)
ns.foreverLoot[3404]=ns.foreverLoot[3404] or {}; ns.foreverLoot[3404][2831]={13,33,13}
link(3404,2831)
ns.foreverLoot[5116]=ns.foreverLoot[5116] or {}; ns.foreverLoot[5116][2831]={6,33,6}
link(5116,2831)
ns.foreverLoot[5636]=ns.foreverLoot[5636] or {}; ns.foreverLoot[5636][2831]={1,33,1}
link(5636,2831)
ns.foreverLoot[5829]=ns.foreverLoot[5829] or {}; ns.foreverLoot[5829][2831]={4,33,4}
link(5829,2831)
ns.foreverLoot[11416]=ns.foreverLoot[11416] or {}; ns.foreverLoot[11416][2831]={15,33,15}
link(11416,2831)
ns.foreverLoot[11418]=ns.foreverLoot[11418] or {}; ns.foreverLoot[11418][2831]={4,33,4}
link(11418,2831)
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][2831]={18,33,18}
link(12037,2831)
add(2923,"Mangy Silvermane",41,42,0,{[1425]={15.8,54.15,16.92,52.25,18.26,55.99,19.22,50.0,20.11,57.26}})
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][2923]={1,2,1}
link(8146,2923)
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][2923]={1,2,1}
link(12203,2923)
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][2923]={1,2,1}
link(12208,2923)
add(2924,"Silvermane Wolf",43,44,0,{[1425]={26.72,68.52,26.79,67.12,27.27,56.57,33.49,57.95,34.08,59.36,36.72,50.31,38.32,53.05,43.65,43.49}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][2924]={1,4,1}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][2924]={3,4,3}
ns.foreverLoot[4584]=ns.foreverLoot[4584] or {}; ns.foreverLoot[4584][2924]={2,3,2}
link(4584,2924)
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][2924]={2,3,2}
link(12203,2924)
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][2924]={2,3,2}
link(12208,2924)
add(2925,"Silvermane Howler",45,46,0,{[1425]={39.43,52.64,42.79,54.47,42.95,55.76,43.64,61.69,44.3,58.16,45.62,54.77,46.0,60.6,46.43,46.9,46.75,56.32,47.31,58.59,48.2,59.6,50.66,43.9,50.86,42.52,50.88,45.44,50.88,50.57,51.02,49.25,51.26,57.69,52.32,47.99}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][2925]={8,11,8}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][2925]={9,21,9}
link(4583,2925)
ns.foreverLoot[4584]=ns.foreverLoot[4584] or {}; ns.foreverLoot[4584][2925]={2,21,2}
link(4584,2925)
ns.foreverLoot[7611]=ns.foreverLoot[7611] or {}; ns.foreverLoot[7611][2925]={1,21,1}
link(7611,2925)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][2925]={3,21,3}
link(8146,2925)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][2925]={2,11,2}
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][2925]={10,21,10}
link(12203,2925)
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][2925]={11,21,11}
link(12208,2925)
ns.foreverLoot[248699]=ns.foreverLoot[248699] or {}; ns.foreverLoot[248699][2925]={1,21,1}
link(248699,2925)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][2925]={1,11,3}
add(2926,"Silvermane Stalker",47,48,0,{[1425]={51.52,47.56,52.38,46.97,53.18,55.41,53.77,56.29,54.01,54.06,54.13,43.87,54.64,51.72,54.77,52.78,55.79,51.52,55.88,46.47,58.42,49.49,58.63,50.9,60.48,55.71,61.37,44.08,61.61,41.75,62.68,45.43,65.27,52.83,66.33,56.98,66.76,60.15,66.88,45.23,68.15,58.14,68.19,61.31,68.2,62.58,68.75,59.93,69.7,62.23,69.77,61.5,70.18,51.66,70.64,62.99,71.14,64.83,71.89,52.76,73.16,52.58,73.23,55.92}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][2926]={13,19,13}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][2926]={11,33,11}
link(4583,2926)
ns.foreverLoot[4584]=ns.foreverLoot[4584] or {}; ns.foreverLoot[4584][2926]={5,33,5}
link(4584,2926)
ns.foreverLoot[7910]=ns.foreverLoot[7910] or {}; ns.foreverLoot[7910][2926]={1,33,1}
link(7910,2926)
ns.foreverLoot[8117]=ns.foreverLoot[8117] or {}; ns.foreverLoot[8117][2926]={1,33,1}
link(8117,2926)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][2926]={4,33,4}
link(8146,2926)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][2926]={4,19,4}
ns.foreverLoot[9949]=ns.foreverLoot[9949] or {}; ns.foreverLoot[9949][2926]={1,33,1}
link(9949,2926)
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][2926]={18,33,18}
link(12203,2926)
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][2926]={14,33,14}
link(12208,2926)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][2926]={2,19,5}
add(2927,"Vicious Owlbeast",42,43,0,{[1425]={25.08,61.17,25.09,53.1,26.89,67.38,27.02,56.84,27.14,68.44,27.24,53.17,27.51,61.87,28.33,53.61,28.69,62.35,28.83,55.09,29.35,65.4,29.49,67.45,31.79,63.34,32.15,55.21,32.93,60.06,33.63,63.36,33.69,53.45,34.16,59.67,35.81,63.54,37.43,49.97}})
ns.foreverLoot[4421]=ns.foreverLoot[4421] or {}; ns.foreverLoot[4421][2927]={1,16,1}
link(4421,2927)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][2927]={1,16,1}
link(4599,2927)
ns.foreverLoot[5636]=ns.foreverLoot[5636] or {}; ns.foreverLoot[5636][2927]={1,16,1}
link(5636,2927)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][2927]={1,16,1}
link(8146,2927)
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][2927]={4,16,4}
link(12207,2927)
add(2928,"Primitive Owlbeast",44,45,0,{[1425]={35.48,59.58,37.03,61.2,38.2,58.91,39.03,63.33,39.3,56.96,39.41,53.09,40.49,54.39,41.05,63.51,41.22,61.01,41.51,56.96,43.35,56.13,44.19,55.35,44.45,53.4,45.65,58.11,45.69,53.27,47.15,59.38,47.54,57.2,47.76,58.29,49.5,58.73,49.6,42.95,49.94,60.37,51.59,59.24,52.0,46.72}})
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][2928]={2,42,2}
link(3928,2928)
ns.foreverLoot[3940]=ns.foreverLoot[3940] or {}; ns.foreverLoot[3940][2928]={1,42,1}
link(3940,2928)
ns.foreverLoot[4020]=ns.foreverLoot[4020] or {}; ns.foreverLoot[4020][2928]={1,42,1}
link(4020,2928)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][2928]={1,42,1}
link(4599,2928)
ns.foreverLoot[5636]=ns.foreverLoot[5636] or {}; ns.foreverLoot[5636][2928]={3,42,3}
link(5636,2928)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][2928]={3,42,3}
link(8146,2928)
ns.foreverLoot[11417]=ns.foreverLoot[11417] or {}; ns.foreverLoot[11417][2928]={3,42,3}
link(11417,2928)
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][2928]={14,42,14}
link(12207,2928)
ns.foreverLoot[248692]=ns.foreverLoot[248692] or {}; ns.foreverLoot[248692][2928]={1,42,1}
link(248692,2928)
ns.foreverLoot[248693]=ns.foreverLoot[248693] or {}; ns.foreverLoot[248693][2928]={1,42,1}
link(248693,2928)
add(2929,"Savage Owlbeast",46,47,0,{[1425]={52.06,47.66,52.14,49.99,52.19,52.56,52.91,49.0,53.24,52.68,53.5,56.78,53.97,54.27,54.2,44.07,54.29,50.88,54.35,45.73,55.2,43.96,55.21,53.12,55.68,52.17,56.02,46.68,59.13,49.8,59.27,52.89,60.63,54.47,61.26,48.26,61.97,44.74,62.08,55.39,62.26,50.52,63.12,52.81,63.25,49.26,63.96,48.11,64.2,51.48,65.55,52.75}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][2929]={1,46,1}
link(1645,2929)
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][2929]={2,46,2}
link(3928,2929)
ns.foreverLoot[4419]=ns.foreverLoot[4419] or {}; ns.foreverLoot[4419][2929]={1,46,1}
link(4419,2929)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][2929]={4,46,4}
link(4599,2929)
ns.foreverLoot[5636]=ns.foreverLoot[5636] or {}; ns.foreverLoot[5636][2929]={1,46,1}
link(5636,2929)
ns.foreverLoot[7530]=ns.foreverLoot[7530] or {}; ns.foreverLoot[7530][2929]={1,46,1}
link(7530,2929)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][2929]={1,46,1}
link(8146,2929)
ns.foreverLoot[10127]=ns.foreverLoot[10127] or {}; ns.foreverLoot[10127][2929]={1,46,1}
link(10127,2929)
ns.foreverLoot[11417]=ns.foreverLoot[11417] or {}; ns.foreverLoot[11417][2929]={4,46,4}
link(11417,2929)
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][2929]={14,46,14}
link(12207,2929)
ns.foreverLoot[213545]=ns.foreverLoot[213545] or {}; ns.foreverLoot[213545][2929]={1,46,1}
link(213545,2929)
ns.foreverLoot[262890]=ns.foreverLoot[262890] or {}; ns.foreverLoot[262890][2929]={1,46,1}
link(262890,2929)
add(2944,"Boss Tho'grun",41,42,0,{[1418]={20.72,58.71,62.0,67.5}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][2944]={1,2,2}
link(4338,2944)
add(2949,"Palemane Tanner",5,6,0,{[1412]={33.55,63.79,34.78,64.67,36.66,65.08,36.77,66.1,47.65,73.41,48.2,72.6}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][2949]={1,20,1}
link(159,2949)
ns.foreverLoot[818]=ns.foreverLoot[818] or {}; ns.foreverLoot[818][2949]={1,20,1}
link(818,2949)
ns.foreverLoot[1380]=ns.foreverLoot[1380] or {}; ns.foreverLoot[1380][2949]={1,20,1}
link(1380,2949)
ns.foreverLoot[1416]=ns.foreverLoot[1416] or {}; ns.foreverLoot[1416][2949]={1,20,1}
link(1416,2949)
ns.foreverLoot[1429]=ns.foreverLoot[1429] or {}; ns.foreverLoot[1429][2949]={1,20,1}
link(1429,2949)
ns.foreverLoot[2212]=ns.foreverLoot[2212] or {}; ns.foreverLoot[2212][2949]={1,20,1}
link(2212,2949)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2949]={5,20,8}
link(2589,2949)
ns.foreverLoot[2653]=ns.foreverLoot[2653] or {}; ns.foreverLoot[2653][2949]={1,20,1}
link(2653,2949)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][2949]={1,20,1}
link(3013,2949)
add(2950,"Palemane Skinner",6,7,0,{[1412]={32.13,63.75,34.14,63.71,36.26,65.4,47.3,72.8,53.3,74.7}})
ns.foreverLoot[1431]=ns.foreverLoot[1431] or {}; ns.foreverLoot[1431][2950]={1,8,1}
link(1431,2950)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2950]={2,8,4}
link(2589,2950)
add(2951,"Palemane Poacher",7,8,0,{[1412]={33.13,64.81,51.0,73.6,53.1,74.5}})
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][2951]={1,5,1}
link(774,2951)
ns.foreverLoot[1429]=ns.foreverLoot[1429] or {}; ns.foreverLoot[1429][2951]={1,5,1}
link(1429,2951)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2951]={1,5,2}
link(2589,2951)
add(2952,"Bristleback Quilboar",3,4,0,{[1412]={56.38,77.52,56.77,82.76,56.78,79.3,57.14,81.73,57.74,77.18,57.8,82.9,58.1,84.2,58.2,80.5,58.8,81.6,59.19,79.92,60.3,78.1,60.45,78.7}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][2952]={3,36,3}
link(159,2952)
ns.foreverLoot[1367]=ns.foreverLoot[1367] or {}; ns.foreverLoot[1367][2952]={1,36,1}
link(1367,2952)
ns.foreverLoot[1370]=ns.foreverLoot[1370] or {}; ns.foreverLoot[1370][2952]={1,36,1}
link(1370,2952)
ns.foreverLoot[1374]=ns.foreverLoot[1374] or {}; ns.foreverLoot[1374][2952]={3,36,3}
link(1374,2952)
ns.foreverLoot[1376]=ns.foreverLoot[1376] or {}; ns.foreverLoot[1376][2952]={3,36,3}
link(1376,2952)
ns.foreverLoot[1377]=ns.foreverLoot[1377] or {}; ns.foreverLoot[1377][2952]={1,36,1}
link(1377,2952)
ns.foreverLoot[1378]=ns.foreverLoot[1378] or {}; ns.foreverLoot[1378][2952]={1,36,1}
link(1378,2952)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2952]={10,36,10}
link(2589,2952)
ns.foreverLoot[3363]=ns.foreverLoot[3363] or {}; ns.foreverLoot[3363][2952]={1,36,1}
link(3363,2952)
ns.foreverLoot[4536]=ns.foreverLoot[4536] or {}; ns.foreverLoot[4536][2952]={4,36,4}
link(4536,2952)
add(2953,"Bristleback Shaman",3,4,0,{[1412]={57.27,76.32,59.89,81.93,60.37,79.94}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][2953]={1,4,1}
link(159,2953)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2953]={2,4,2}
link(2589,2953)
ns.foreverLoot[2653]=ns.foreverLoot[2653] or {}; ns.foreverLoot[2653][2953]={1,4,1}
link(2653,2953)
ns.foreverLoot[4536]=ns.foreverLoot[4536] or {}; ns.foreverLoot[4536][2953]={1,4,1}
link(4536,2953)
add(2954,"Bristleback Battleboar",4,5,0,{[1412]={56.64,78.36,57.15,79.79,57.7,83.36,58.2,84.1,60.18,78.25,60.21,81.32}})
ns.foreverLoot[1364]=ns.foreverLoot[1364] or {}; ns.foreverLoot[1364][2954]={1,10,1}
link(1364,2954)
ns.foreverLoot[1368]=ns.foreverLoot[1368] or {}; ns.foreverLoot[1368][2954]={1,10,1}
link(1368,2954)
ns.foreverLoot[1369]=ns.foreverLoot[1369] or {}; ns.foreverLoot[1369][2954]={1,10,1}
link(1369,2954)
ns.foreverLoot[2654]=ns.foreverLoot[2654] or {}; ns.foreverLoot[2654][2954]={1,10,1}
link(2654,2954)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][2954]={7,7,7}
ns.foreverLoot[4496]=ns.foreverLoot[4496] or {}; ns.foreverLoot[4496][2954]={1,10,1}
link(4496,2954)
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][2954]={4,10,4}
link(4865,2954)
ns.foreverLoot[7098]=ns.foreverLoot[7098] or {}; ns.foreverLoot[7098][2954]={6,10,6}
link(7098,2954)
add(2955,"Plainstrider",1,2,0,{[1412]={42.5,77.5,42.9,76.3,43.3,78.7,43.7,87.1,44.1,75.1,44.6,84.3,45.79,78.65,45.89,80.74,45.9,75.1,45.94,76.63,46.13,81.74,47.24,79.38,47.25,77.71,47.32,80.8,48.78,79.89,49.66,79.54,49.68,81.21,50.45,82.89}})
ns.foreverLoot[1367]=ns.foreverLoot[1367] or {}; ns.foreverLoot[1367][2955]={1,23,1}
link(1367,2955)
ns.foreverLoot[1369]=ns.foreverLoot[1369] or {}; ns.foreverLoot[1369][2955]={1,23,1}
link(1369,2955)
ns.foreverLoot[1376]=ns.foreverLoot[1376] or {}; ns.foreverLoot[1376][2955]={1,23,1}
link(1376,2955)
ns.foreverLoot[1378]=ns.foreverLoot[1378] or {}; ns.foreverLoot[1378][2955]={1,23,1}
link(1378,2955)
ns.foreverLoot[2649]=ns.foreverLoot[2649] or {}; ns.foreverLoot[2649][2955]={1,23,1}
link(2649,2955)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][2955]={29,29,29}
ns.foreverLoot[3363]=ns.foreverLoot[3363] or {}; ns.foreverLoot[3363][2955]={1,23,1}
link(3363,2955)
ns.foreverLoot[3365]=ns.foreverLoot[3365] or {}; ns.foreverLoot[3365][2955]={1,23,1}
link(3365,2955)
ns.foreverLoot[4757]=ns.foreverLoot[4757] or {}; ns.foreverLoot[4757][2955]={11,23,11}
link(4757,2955)
ns.foreverLoot[7096]=ns.foreverLoot[7096] or {}; ns.foreverLoot[7096][2955]={8,23,8}
link(7096,2955)
ns.foreverLoot[7097]=ns.foreverLoot[7097] or {}; ns.foreverLoot[7097][2955]={6,23,6}
link(7097,2955)
add(2956,"Adult Plainstrider",6,7,0,{[1412]={37.71,61.99,38.31,76.89,38.83,66.14,39.85,67.91,40.83,66.6,42.2,68.3,42.77,69.63,43.85,69.95,44.69,54.23,46.04,72.12,47.1,70.1,48.2,68.7,49.0,68.0,49.4,70.6,50.33,41.97,50.7,69.5,50.8,68.3,51.0,65.3,51.1,67.2,51.73,49.38,52.81,66.34,53.6,47.2,53.93,66.95,57.76,67.22}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][2956]={8,22,8}
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][2956]={14,22,14}
ns.foreverLoot[4757]=ns.foreverLoot[4757] or {}; ns.foreverLoot[4757][2956]={4,21,4}
link(4757,2956)
ns.foreverLoot[4775]=ns.foreverLoot[4775] or {}; ns.foreverLoot[4775][2956]={2,21,2}
link(4775,2956)
ns.foreverLoot[4776]=ns.foreverLoot[4776] or {}; ns.foreverLoot[4776][2956]={1,21,1}
link(4776,2956)
ns.foreverLoot[7096]=ns.foreverLoot[7096] or {}; ns.foreverLoot[7096][2956]={9,21,9}
link(7096,2956)
ns.foreverLoot[7097]=ns.foreverLoot[7097] or {}; ns.foreverLoot[7097][2956]={3,21,3}
link(7097,2956)
add(2957,"Elder Plainstrider",8,9,0,{[1412]={34.89,20.79,37.66,15.93,43.27,56.66,48.71,45.22,52.7,46.2,57.59,33.8,58.08,70.56,58.4,67.26}})
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][2957]={3,3,3}
ns.foreverLoot[7096]=ns.foreverLoot[7096] or {}; ns.foreverLoot[7096][2957]={1,2,1}
link(7096,2957)
add(2958,"Prairie Wolf",5,6,0,{[1412]={36.86,62.39,37.63,59.77,38.5,75.98,39.3,62.0,39.33,53.91,40.62,73.72,42.27,71.78,42.98,69.39,44.55,70.45,46.9,70.1,48.0,69.1,48.4,71.7,49.1,70.4,49.61,65.49,50.7,69.5,50.9,65.52,52.81,66.34,53.93,66.95}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][2958]={6,18,6}
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][2958]={16,23,16}
link(2672,2958)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][2958]={12,18,12}
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][2958]={2,23,2}
link(3299,2958)
ns.foreverLoot[3300]=ns.foreverLoot[3300] or {}; ns.foreverLoot[3300][2958]={3,23,3}
link(3300,2958)
add(2959,"Prairie Stalker",7,8,0,{[1412]={35.23,34.27,35.5,49.0,35.8,37.6,38.0,46.7,38.14,53.38,39.37,53.02,42.98,46.46,42.98,58.18,43.0,47.9,44.3,45.9,45.7,48.4,47.0,49.0,47.3,46.4,47.58,47.41,48.26,42.89,49.28,49.32,50.35,49.24,52.21,50.55,53.0,55.4,53.08,47.0,53.25,49.82,53.6,62.8,53.7,59.5,53.86,48.21,53.9,58.1,54.13,45.53,54.3,51.5,54.47,67.65,54.9,66.5,55.42,49.1,55.75,64.27,55.99,65.83,56.79,68.03,57.62,62.7,58.36,71.08},[1456]={28.2,72.3}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][2959]={12,25,12}
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][2959]={27,35,27}
link(2672,2959)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][2959]={13,25,13}
ns.foreverLoot[3190]=ns.foreverLoot[3190] or {}; ns.foreverLoot[3190][2959]={1,35,1}
link(3190,2959)
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][2959]={4,35,4}
link(3299,2959)
ns.foreverLoot[3300]=ns.foreverLoot[3300] or {}; ns.foreverLoot[3300][2959]={7,35,7}
link(3300,2959)
ns.foreverLoot[8182]=ns.foreverLoot[8182] or {}; ns.foreverLoot[8182][2959]={1,35,1}
link(8182,2959)
add(2960,"Prairie Wolf Alpha",9,10,0,{[1412]={38.1,15.8,38.2,28.5,38.78,22.04,39.74,27.95,41.4,29.4,42.9,27.5,50.1,37.0,51.3,37.8,56.0,34.8,58.84,71.93},[1456]={35.92,5.93,44.7,14.7,82.1,16.1}})
ns.foreverLoot[828]=ns.foreverLoot[828] or {}; ns.foreverLoot[828][2960]={1,9,1}
link(828,2960)
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][2960]={7,9,7}
link(2672,2960)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][2960]={1,1,1}
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][2960]={2,9,2}
link(3299,2960)
ns.foreverLoot[3300]=ns.foreverLoot[3300] or {}; ns.foreverLoot[3300][2960]={1,9,1}
link(3300,2960)
ns.foreverLoot[15486]=ns.foreverLoot[15486] or {}; ns.foreverLoot[15486][2960]={1,9,1}
link(15486,2960)
add(2961,"Mountain Cougar",3,3,0,{[1412]={40.87,82.06,42.11,87.74,42.85,85.09,43.06,88.02,43.8,87.1,44.95,89.15,45.44,86.81,45.64,88.01,46.6,87.5,46.67,89.68,47.5,89.0,51.63,88.58,53.21,88.79}})
ns.foreverLoot[1364]=ns.foreverLoot[1364] or {}; ns.foreverLoot[1364][2961]={1,28,1}
link(1364,2961)
ns.foreverLoot[1368]=ns.foreverLoot[1368] or {}; ns.foreverLoot[1368][2961]={1,28,1}
link(1368,2961)
ns.foreverLoot[1374]=ns.foreverLoot[1374] or {}; ns.foreverLoot[1374][2961]={2,28,2}
link(1374,2961)
ns.foreverLoot[2653]=ns.foreverLoot[2653] or {}; ns.foreverLoot[2653][2961]={1,28,1}
link(2653,2961)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][2961]={21,21,21}
ns.foreverLoot[3363]=ns.foreverLoot[3363] or {}; ns.foreverLoot[3363][2961]={1,28,1}
link(3363,2961)
ns.foreverLoot[3365]=ns.foreverLoot[3365] or {}; ns.foreverLoot[3365][2961]={2,28,2}
link(3365,2961)
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][2961]={10,28,10}
link(4865,2961)
ns.foreverLoot[7073]=ns.foreverLoot[7073] or {}; ns.foreverLoot[7073][2961]={11,28,11}
link(7073,2961)
ns.foreverLoot[7074]=ns.foreverLoot[7074] or {}; ns.foreverLoot[7074][2961]={12,28,12}
link(7074,2961)
add(2962,"Windfury Harpy",7,8,0,{[1412]={33.6,47.3,34.1,48.3,35.3,47.5,35.6,48.5,58.44,72.21,59.67,71.91,61.32,70.91,62.43,71.59,63.53,72.96}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][2962]={2,23,2}
link(117,2962)
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][2962]={3,23,3}
link(118,2962)
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][2962]={1,23,1}
link(159,2962)
ns.foreverLoot[1415]=ns.foreverLoot[1415] or {}; ns.foreverLoot[1415][2962]={3,23,3}
link(1415,2962)
ns.foreverLoot[1430]=ns.foreverLoot[1430] or {}; ns.foreverLoot[1430][2962]={1,23,1}
link(1430,2962)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2962]={6,23,10}
link(2589,2962)
ns.foreverLoot[2645]=ns.foreverLoot[2645] or {}; ns.foreverLoot[2645][2962]={1,23,1}
link(2645,2962)
ns.foreverLoot[2646]=ns.foreverLoot[2646] or {}; ns.foreverLoot[2646][2962]={1,23,1}
link(2646,2962)
ns.foreverLoot[4775]=ns.foreverLoot[4775] or {}; ns.foreverLoot[4775][2962]={4,23,4}
link(4775,2962)
ns.foreverLoot[4776]=ns.foreverLoot[4776] or {}; ns.foreverLoot[4776][2962]={1,23,1}
link(4776,2962)
ns.foreverLoot[7288]=ns.foreverLoot[7288] or {}; ns.foreverLoot[7288][2962]={1,23,1}
link(7288,2962)
add(2963,"Windfury Wind Witch",8,9,0,{[1412]={33.9,48.0,34.8,49.1,35.68,47.59,58.48,73.27,59.92,72.56,61.43,71.01,62.87,71.34,63.33,72.53}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][2963]={2,21,2}
link(117,2963)
ns.foreverLoot[1412]=ns.foreverLoot[1412] or {}; ns.foreverLoot[1412][2963]={1,21,1}
link(1412,2963)
ns.foreverLoot[1429]=ns.foreverLoot[1429] or {}; ns.foreverLoot[1429][2963]={1,21,1}
link(1429,2963)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2963]={6,21,10}
link(2589,2963)
ns.foreverLoot[3370]=ns.foreverLoot[3370] or {}; ns.foreverLoot[3370][2963]={1,21,1}
link(3370,2963)
ns.foreverLoot[4775]=ns.foreverLoot[4775] or {}; ns.foreverLoot[4775][2963]={4,21,4}
link(4775,2963)
ns.foreverLoot[4776]=ns.foreverLoot[4776] or {}; ns.foreverLoot[4776][2963]={2,21,2}
link(4776,2963)
add(2966,"Battleboar",3,4,0,{[1412]={51.05,79.96,51.2,79.0,52.61,82.15,53.02,83.54,53.07,79.56,54.29,82.68,54.3,80.6,54.41,83.71,55.08,85.16,55.4,86.1,56.11,88.52,56.19,87.27}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][2966]={3,30,3}
link(117,2966)
ns.foreverLoot[805]=ns.foreverLoot[805] or {}; ns.foreverLoot[805][2966]={1,30,1}
link(805,2966)
ns.foreverLoot[1368]=ns.foreverLoot[1368] or {}; ns.foreverLoot[1368][2966]={1,30,1}
link(1368,2966)
ns.foreverLoot[1369]=ns.foreverLoot[1369] or {}; ns.foreverLoot[1369][2966]={1,30,1}
link(1369,2966)
ns.foreverLoot[2211]=ns.foreverLoot[2211] or {}; ns.foreverLoot[2211][2966]={1,30,1}
link(2211,2966)
ns.foreverLoot[2654]=ns.foreverLoot[2654] or {}; ns.foreverLoot[2654][2966]={1,30,1}
link(2654,2966)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][2966]={24,24,24}
ns.foreverLoot[3363]=ns.foreverLoot[3363] or {}; ns.foreverLoot[3363][2966]={1,30,1}
link(3363,2966)
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][2966]={15,30,15}
link(4865,2966)
ns.foreverLoot[7098]=ns.foreverLoot[7098] or {}; ns.foreverLoot[7098][2966]={16,30,16}
link(7098,2966)
add(2967,"Galak Centaur",8,9,0,{[1412]={57.82,59.77,58.9,58.35,60.24,61.2,61.88,62.26}})
ns.foreverLoot[1417]=ns.foreverLoot[1417] or {}; ns.foreverLoot[1417][2967]={1,10,1}
link(1417,2967)
ns.foreverLoot[1418]=ns.foreverLoot[1418] or {}; ns.foreverLoot[1418][2967]={1,10,1}
link(1418,2967)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2967]={7,10,11}
link(2589,2967)
add(2968,"Galak Outrunner",9,10,0,{[1412]={59.48,59.24,59.9,61.7,60.97,62.8,61.29,61.71}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][2968]={1,5,1}
link(117,2968)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2968]={4,5,6}
link(2589,2968)
add(2969,"Wiry Swoop",5,7,0,{[1412]={37.93,62.32,38.14,59.9,39.25,57.4,39.3,61.6,39.53,60.62,41.7,62.5,44.67,71.7,50.8,70.3,52.63,66.12,53.5,71.9}})
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][2969]={1,10,1}
link(774,2969)
ns.foreverLoot[4757]=ns.foreverLoot[4757] or {}; ns.foreverLoot[4757][2969]={3,10,3}
link(4757,2969)
ns.foreverLoot[4775]=ns.foreverLoot[4775] or {}; ns.foreverLoot[4775][2969]={1,10,1}
link(4775,2969)
ns.foreverLoot[4776]=ns.foreverLoot[4776] or {}; ns.foreverLoot[4776][2969]={1,10,1}
link(4776,2969)
ns.foreverLoot[6889]=ns.foreverLoot[6889] or {}; ns.foreverLoot[6889][2969]={4,10,4}
link(6889,2969)
ns.foreverLoot[7096]=ns.foreverLoot[7096] or {}; ns.foreverLoot[7096][2969]={4,10,4}
link(7096,2969)
ns.foreverLoot[7097]=ns.foreverLoot[7097] or {}; ns.foreverLoot[7097][2969]={1,10,1}
link(7097,2969)
add(2970,"Swoop",7,9,0,{[1412]={35.5,48.8,39.03,48.03,42.2,45.6,44.7,46.1,45.0,47.7,46.73,50.81,46.77,59.46,48.21,43.5,48.73,45.21,48.88,50.86,49.76,49.1,54.45,51.64,55.57,67.49,57.45,59.9}})
ns.foreverLoot[4757]=ns.foreverLoot[4757] or {}; ns.foreverLoot[4757][2970]={2,10,2}
link(4757,2970)
ns.foreverLoot[4775]=ns.foreverLoot[4775] or {}; ns.foreverLoot[4775][2970]={4,10,4}
link(4775,2970)
ns.foreverLoot[6889]=ns.foreverLoot[6889] or {}; ns.foreverLoot[6889][2970]={6,10,6}
link(6889,2970)
ns.foreverLoot[7096]=ns.foreverLoot[7096] or {}; ns.foreverLoot[7096][2970]={2,10,2}
link(7096,2970)
add(2975,"Venture Co. Hireling",5,6,0,{[1412]={51.0,68.9,51.87,68.44}})
ns.foreverLoot[1367]=ns.foreverLoot[1367] or {}; ns.foreverLoot[1367][2975]={1,7,1}
link(1367,2975)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2975]={1,7,1}
link(2589,2975)
ns.foreverLoot[2635]=ns.foreverLoot[2635] or {}; ns.foreverLoot[2635][2975]={1,7,1}
link(2635,2975)
add(2976,"Venture Co. Laborer",6,7,0,{[1412]={44.29,50.73,52.0,54.5}})
ns.foreverLoot[1420]=ns.foreverLoot[1420] or {}; ns.foreverLoot[1420][2976]={1,2,1}
link(1420,2976)
add(2977,"Venture Co. Taskmaster",7,8,0,{[1412]={44.44,51.22}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2977]={1,3,2}
link(2589,2977)
add(2978,"Venture Co. Worker",8,9,0,{[1412]={40.0,25.52,40.0,26.6,41.02,27.13,56.58,52.72,57.05,53.8,57.63,43.59,58.34,53.2,59.07,44.81,59.57,48.91,60.46,45.8,61.7,47.03}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][2978]={1,20,1}
link(117,2978)
ns.foreverLoot[1425]=ns.foreverLoot[1425] or {}; ns.foreverLoot[1425][2978]={1,20,1}
link(1425,2978)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2978]={5,20,7}
link(2589,2978)
ns.foreverLoot[3189]=ns.foreverLoot[3189] or {}; ns.foreverLoot[3189][2978]={1,20,1}
link(3189,2978)
ns.foreverLoot[3373]=ns.foreverLoot[3373] or {}; ns.foreverLoot[3373][2978]={1,20,1}
link(3373,2978)
ns.foreverLoot[4563]=ns.foreverLoot[4563] or {}; ns.foreverLoot[4563][2978]={1,20,1}
link(4563,2978)
add(2979,"Venture Co. Supervisor",9,10,0,{[1412]={56.94,53.25,58.48,52.2,58.99,46.48,59.32,51.05,60.78,49.59,61.06,45.77}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][2979]={1,8,1}
link(159,2979)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2979]={2,8,3}
link(2589,2979)
add(2989,"Bael'dun Digger",7,8,0,{[1412]={33.2,54.8,33.93,53.92}})
ns.foreverLoot[2138]=ns.foreverLoot[2138] or {}; ns.foreverLoot[2138][2989]={1,17,1}
link(2138,2989)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2989]={4,17,5}
link(2589,2989)
ns.foreverLoot[2770]=ns.foreverLoot[2770] or {}; ns.foreverLoot[2770][2989]={1,17,2}
link(2770,2989)
ns.foreverLoot[4540]=ns.foreverLoot[4540] or {}; ns.foreverLoot[4540][2989]={2,17,2}
link(4540,2989)
ns.foreverLoot[8180]=ns.foreverLoot[8180] or {}; ns.foreverLoot[8180][2989]={1,17,1}
link(8180,2989)
add(2990,"Bael'dun Appraiser",8,9,0,{[1412]={33.25,54.71,33.96,53.75}})
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][2990]={2,11,2}
link(774,2990)
ns.foreverLoot[1411]=ns.foreverLoot[1411] or {}; ns.foreverLoot[1411][2990]={1,11,1}
link(1411,2990)
ns.foreverLoot[2213]=ns.foreverLoot[2213] or {}; ns.foreverLoot[2213][2990]={1,11,1}
link(2213,2990)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][2990]={2,11,4}
link(2589,2990)
ns.foreverLoot[2773]=ns.foreverLoot[2773] or {}; ns.foreverLoot[2773][2990]={2,11,2}
link(2773,2990)
ns.foreverLoot[3370]=ns.foreverLoot[3370] or {}; ns.foreverLoot[3370][2990]={1,11,1}
link(3370,2990)
ns.foreverLoot[4540]=ns.foreverLoot[4540] or {}; ns.foreverLoot[4540][2990]={2,11,2}
link(4540,2990)
add(3035,"Flatland Cougar",7,8,0,{[1412]={35.7,56.4,38.12,53.48,38.2,43.9,39.37,53.09,40.32,50.5,41.2,44.0,41.87,54.01,42.4,44.2,42.85,45.68,43.2,47.8,43.4,44.0,44.88,49.37,45.2,46.4,47.2,48.31,48.21,43.5,48.5,45.9,48.57,50.45,48.67,42.17,49.6,53.1,49.8,51.8,51.02,42.91,51.3,48.94,52.29,50.33,53.35,49.82,54.9,70.3,55.1,69.2,55.22,50.75,55.4,65.6,56.02,61.98,56.82,64.38,57.25,60.12,57.64,62.31}})
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][3035]={1,41,1}
link(774,3035)
ns.foreverLoot[2318]=ns.foreverLoot[2318] or {}; ns.foreverLoot[2318][3035]={2,41,2}
link(2318,3035)
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3035]={10,23,10}
ns.foreverLoot[2934]=ns.foreverLoot[2934] or {}; ns.foreverLoot[2934][3035]={1,41,1}
link(2934,3035)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][3035]={13,23,13}
ns.foreverLoot[4346]=ns.foreverLoot[4346] or {}; ns.foreverLoot[4346][3035]={1,41,1}
link(4346,3035)
ns.foreverLoot[4813]=ns.foreverLoot[4813] or {}; ns.foreverLoot[4813][3035]={5,41,5}
link(4813,3035)
ns.foreverLoot[4814]=ns.foreverLoot[4814] or {}; ns.foreverLoot[4814][3035]={23,41,23}
link(4814,3035)
ns.foreverLoot[211780]=ns.foreverLoot[211780] or {}; ns.foreverLoot[211780][3035]={1,41,1}
link(211780,3035)
add(3051,"Supervisor Fizsprocket",12,12,0,{[1412]={60.78,49.59}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][3051]={1,2,1}
link(159,3051)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3051]={2,2,4}
link(2589,3051)
add(3098,"Mottled Boar",1,2,0,{[1411]={42.14,62.48,42.65,65.06,42.75,60.06,42.77,63.75,43.02,72.36,43.64,63.0,43.96,65.93,43.96,71.43,44.2,65.04,44.35,60.33,44.42,61.53,44.69,59.28,45.1,70.22,45.39,69.61,45.71,66.27,45.81,67.4,46.38,64.23,47.38,65.68}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][3098]={8,37,8}
link(117,3098)
ns.foreverLoot[1374]=ns.foreverLoot[1374] or {}; ns.foreverLoot[1374][3098]={1,37,1}
link(1374,3098)
ns.foreverLoot[1376]=ns.foreverLoot[1376] or {}; ns.foreverLoot[1376][3098]={1,37,1}
link(1376,3098)
ns.foreverLoot[1378]=ns.foreverLoot[1378] or {}; ns.foreverLoot[1378][3098]={1,37,1}
link(1378,3098)
ns.foreverLoot[2649]=ns.foreverLoot[2649] or {}; ns.foreverLoot[2649][3098]={1,37,1}
link(2649,3098)
ns.foreverLoot[2652]=ns.foreverLoot[2652] or {}; ns.foreverLoot[2652][3098]={1,37,1}
link(2652,3098)
ns.foreverLoot[2654]=ns.foreverLoot[2654] or {}; ns.foreverLoot[2654][3098]={1,37,1}
link(2654,3098)
ns.foreverLoot[3365]=ns.foreverLoot[3365] or {}; ns.foreverLoot[3365][3098]={1,37,1}
link(3365,3098)
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][3098]={17,37,17}
link(4865,3098)
ns.foreverLoot[7098]=ns.foreverLoot[7098] or {}; ns.foreverLoot[7098][3098]={19,37,19}
link(7098,3098)
add(3099,"Dire Mottled Boar",6,7,0,{[1411]={38.89,47.62,40.27,50.38,40.53,47.94,43.09,49.31,44.7,35.4,44.7,37.0,44.8,39.2,45.85,36.84,47.47,46.3,47.48,44.55,47.97,42.75,52.29,61.08,52.41,45.72,52.44,63.37,52.52,48.35,52.92,49.6,53.31,46.62,54.17,72.65,54.28,32.56,54.39,53.73,55.68,55.77,55.85,36.61,56.9,39.13,59.41,45.5}})
ns.foreverLoot[769]=ns.foreverLoot[769] or {}; ns.foreverLoot[769][3099]={19,19,19}
link(769,3099)
ns.foreverLoot[771]=ns.foreverLoot[771] or {}; ns.foreverLoot[771][3099]={1,19,1}
link(771,3099)
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3099]={1,5,1}
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][3099]={4,5,4}
ns.foreverLoot[3171]=ns.foreverLoot[3171] or {}; ns.foreverLoot[3171][3099]={4,19,4}
link(3171,3099)
add(3100,"Elder Mottled Boar",8,9,0,{[1411]={35.76,51.55,36.32,55.05,37.0,51.91,37.53,54.92,37.55,56.21,39.04,49.41,39.27,19.39,39.58,51.47,40.97,16.78,41.66,18.71,43.31,17.73,43.32,13.66,43.64,15.46,44.09,18.74,44.3,16.55,44.8,17.37,45.8,21.5,45.9,19.9,46.0,16.41,46.27,17.18,46.86,16.58,47.08,17.78,47.1,19.0,47.8,12.5,47.9,14.2,47.9,15.2,49.45,15.04,49.96,14.68,50.65,15.4,51.8,13.1,53.35,10.7,53.7,11.8,55.08,10.7,56.95,18.04}})
ns.foreverLoot[769]=ns.foreverLoot[769] or {}; ns.foreverLoot[769][3100]={42,61,42}
link(769,3100)
ns.foreverLoot[771]=ns.foreverLoot[771] or {}; ns.foreverLoot[771][3100]={16,61,16}
link(771,3100)
ns.foreverLoot[2140]=ns.foreverLoot[2140] or {}; ns.foreverLoot[2140][3100]={1,61,1}
link(2140,3100)
ns.foreverLoot[2318]=ns.foreverLoot[2318] or {}; ns.foreverLoot[2318][3100]={4,61,4}
link(2318,3100)
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3100]={16,33,16}
ns.foreverLoot[2934]=ns.foreverLoot[2934] or {}; ns.foreverLoot[2934][3100]={1,61,1}
link(2934,3100)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][3100]={17,33,17}
ns.foreverLoot[3171]=ns.foreverLoot[3171] or {}; ns.foreverLoot[3171][3100]={23,61,23}
link(3171,3100)
ns.foreverLoot[3190]=ns.foreverLoot[3190] or {}; ns.foreverLoot[3190][3100]={1,61,1}
link(3190,3100)
ns.foreverLoot[3280]=ns.foreverLoot[3280] or {}; ns.foreverLoot[3280][3100]={1,61,1}
link(3280,3100)
ns.foreverLoot[211787]=ns.foreverLoot[211787] or {}; ns.foreverLoot[211787][3100]={1,61,1}
link(211787,3100)
add(3101,"Vil quasit",3,4,0,{[1411]={43.35,52.21,43.83,55.44,43.91,58.48,44.12,59.89,44.52,54.32,44.82,53.09,45.12,56.88,45.17,57.93,45.4,55.38}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][3101]={4,32,4}
link(117,3101)
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][3101]={4,32,4}
link(159,3101)
ns.foreverLoot[1364]=ns.foreverLoot[1364] or {}; ns.foreverLoot[1364][3101]={2,32,2}
link(1364,3101)
ns.foreverLoot[1367]=ns.foreverLoot[1367] or {}; ns.foreverLoot[1367][3101]={1,32,1}
link(1367,3101)
ns.foreverLoot[1369]=ns.foreverLoot[1369] or {}; ns.foreverLoot[1369][3101]={2,32,2}
link(1369,3101)
ns.foreverLoot[1374]=ns.foreverLoot[1374] or {}; ns.foreverLoot[1374][3101]={1,32,1}
link(1374,3101)
ns.foreverLoot[1376]=ns.foreverLoot[1376] or {}; ns.foreverLoot[1376][3101]={2,32,2}
link(1376,3101)
ns.foreverLoot[1377]=ns.foreverLoot[1377] or {}; ns.foreverLoot[1377][3101]={1,32,1}
link(1377,3101)
ns.foreverLoot[1378]=ns.foreverLoot[1378] or {}; ns.foreverLoot[1378][3101]={2,32,2}
link(1378,3101)
ns.foreverLoot[2211]=ns.foreverLoot[2211] or {}; ns.foreverLoot[2211][3101]={1,32,1}
link(2211,3101)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3101]={14,32,14}
link(2589,3101)
ns.foreverLoot[2649]=ns.foreverLoot[2649] or {}; ns.foreverLoot[2649][3101]={1,32,1}
link(2649,3101)
ns.foreverLoot[2651]=ns.foreverLoot[2651] or {}; ns.foreverLoot[2651][3101]={1,32,1}
link(2651,3101)
ns.foreverLoot[3363]=ns.foreverLoot[3363] or {}; ns.foreverLoot[3363][3101]={1,32,1}
link(3363,3101)
ns.foreverLoot[3365]=ns.foreverLoot[3365] or {}; ns.foreverLoot[3365][3101]={1,32,1}
link(3365,3101)
add(3102,"Traqueur corrompu",3,4,0,{[1411]={43.55,52.36,43.72,55.54,44.76,53.18,44.78,53.75,44.9,54.97,45.47,57.18}})
ns.foreverLoot[1367]=ns.foreverLoot[1367] or {}; ns.foreverLoot[1367][3102]={1,11,1}
link(1367,3102)
ns.foreverLoot[1376]=ns.foreverLoot[1376] or {}; ns.foreverLoot[1376][3102]={1,11,1}
link(1376,3102)
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][3102]={1,11,1}
link(4865,3102)
ns.foreverLoot[7073]=ns.foreverLoot[7073] or {}; ns.foreverLoot[7073][3102]={6,11,6}
link(7073,3102)
ns.foreverLoot[7074]=ns.foreverLoot[7074] or {}; ns.foreverLoot[7074][3102]={5,11,5}
link(7074,3102)
add(3103,"Makrura Clacker",6,7,0,{[1411]={55.46,80.67,58.08,78.01,58.49,82.15,58.76,74.52,59.53,73.43,60.63,84.41}})
ns.foreverLoot[4873]=ns.foreverLoot[4873] or {}; ns.foreverLoot[4873][3103]={2,8,2}
link(4873,3103)
ns.foreverLoot[6303]=ns.foreverLoot[6303] or {}; ns.foreverLoot[6303][3103]={1,8,2}
link(6303,3103)
add(3104,"Coquillard makrura",6,7,0,{[1411]={58.07,76.04,59.31,73.54,61.63,44.87,63.25,78.1,68.71,77.15}})
ns.foreverLoot[4873]=ns.foreverLoot[4873] or {}; ns.foreverLoot[4873][3104]={1,3,1}
link(4873,3104)
add(3106,"Clampant de l'écume pygmée",5,6,0,{[1411]={56.12,79.25,57.49,77.64,57.65,76.05,58.73,74.83,59.38,72.87,59.72,71.78}})
ns.foreverLoot[4873]=ns.foreverLoot[4873] or {}; ns.foreverLoot[4873][3106]={6,10,6}
link(4873,3106)
ns.foreverLoot[4874]=ns.foreverLoot[4874] or {}; ns.foreverLoot[4874][3106]={2,10,2}
link(4874,3106)
add(3107,"Surf Crawler",7,8,0,{[1411]={58.63,83.0,60.83,17.8,61.51,84.89,62.93,83.8,67.0,73.05}})
ns.foreverLoot[4873]=ns.foreverLoot[4873] or {}; ns.foreverLoot[4873][3107]={4,5,4}
link(4873,3107)
add(3110,"Dreadmaw Crocolisk",9,11,0,{[1411]={34.77,31.37,34.91,30.01,37.3,21.3},[1413]={63.09,14.33,63.15,16.24,63.86,28.31,64.2,7.9}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3110]={1,1,1}
ns.foreverLoot[4875]=ns.foreverLoot[4875] or {}; ns.foreverLoot[4875][3110]={3,4,3}
link(4875,3110)
ns.foreverLoot[4876]=ns.foreverLoot[4876] or {}; ns.foreverLoot[4876][3110]={1,4,1}
link(4876,3110)
add(3111,"Razormane Quilboar",6,7,0,{[1411]={44.25,49.08,45.32,47.94,49.36,48.42,50.18,50.7}})
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][3111]={1,3,1}
link(774,3111)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3111]={1,3,1}
link(2589,3111)
add(3112,"Razormane Scout",7,8,0,{[1411]={44.09,49.17,49.58,48.17,50.26,50.84}})
ns.foreverLoot[4536]=ns.foreverLoot[4536] or {}; ns.foreverLoot[4536][3112]={2,2,2}
link(4536,3112)
add(3113,"Lève-poussière Tranchecrin",8,9,0,{[1411]={38.09,53.19,38.24,54.46,38.85,51.04,38.99,52.13,42.92,38.63}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3113]={1,1,1}
link(2589,3113)
ns.foreverLoot[2646]=ns.foreverLoot[2646] or {}; ns.foreverLoot[2646][3113]={1,1,1}
link(2646,3113)
add(3114,"Garde de guerre Tranchecrin",9,10,0,{[1411]={38.2,53.87,38.49,52.0,39.13,50.92,43.06,37.99,43.15,39.41}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3114]={1,3,2}
link(2589,3114)
add(3115,"Dustwind Harpy",7,8,0,{[1411]={44.99,29.1,48.58,33.51,49.68,24.17,50.02,27.51,50.51,26.56}})
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][3115]={1,4,1}
link(118,3115)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3115]={1,4,1}
link(2589,3115)
add(3119,"Kolkar Drudge",6,7,0,{[1411]={46.49,80.01,47.66,80.39,48.73,79.1,49.56,79.18,50.71,79.09,52.62,77.85}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][3119]={1,10,1}
link(117,3119)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3119]={1,10,1}
link(2589,3119)
ns.foreverLoot[3189]=ns.foreverLoot[3189] or {}; ns.foreverLoot[3189][3119]={1,10,1}
link(3189,3119)
add(3120,"Kolkar Outrunner",7,8,0,{[1411]={46.32,79.43,47.86,77.72,47.96,78.85}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3120]={1,3,1}
link(2589,3120)
ns.foreverLoot[3189]=ns.foreverLoot[3189] or {}; ns.foreverLoot[3189][3120]={1,3,1}
link(3189,3120)
add(3121,"Durotar Tiger",7,8,0,{[1411]={59.54,82.78,60.04,84.17,61.04,90.16,65.45,81.57,66.92,70.76,67.95,73.54,68.7,79.86,69.02,70.24,70.03,72.84}})
ns.foreverLoot[4813]=ns.foreverLoot[4813] or {}; ns.foreverLoot[4813][3121]={2,8,2}
link(4813,3121)
ns.foreverLoot[4814]=ns.foreverLoot[4814] or {}; ns.foreverLoot[4814][3121]={2,8,2}
link(4814,3121)
add(3122,"Bloodtalon Taillasher",6,8,0,{[1411]={39.29,47.02,39.83,51.26,40.0,37.69,40.31,48.34,44.6,35.1,46.0,45.49,49.4,19.67,50.85,35.03,55.17,36.56,56.29,23.93,63.25,86.54,64.32,73.41,66.84,70.73,69.33,74.3,70.08,70.47}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3122]={1,3,1}
ns.foreverLoot[2934]=ns.foreverLoot[2934] or {}; ns.foreverLoot[2934][3122]={1,3,1}
link(2934,3122)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][3122]={2,3,2}
ns.foreverLoot[4877]=ns.foreverLoot[4877] or {}; ns.foreverLoot[4877][3122]={1,3,1}
link(4877,3122)
ns.foreverLoot[211780]=ns.foreverLoot[211780] or {}; ns.foreverLoot[211780][3122]={1,3,1}
link(211780,3122)
add(3123,"Bloodtalon Scythemaw",8,10,0,{[1411]={36.17,28.65,36.29,54.02,37.35,27.06,37.4,51.11,38.2,19.3,38.2,40.1,38.99,49.39,39.66,19.9,40.47,16.15,41.0,19.2,42.73,18.19,51.7,14.9,52.07,11.3,52.74,13.95,52.9,12.1}})
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][3123]={1,9,1}
link(774,3123)
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3123]={3,6,3}
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][3123]={3,6,3}
ns.foreverLoot[4669]=ns.foreverLoot[4669] or {}; ns.foreverLoot[4669][3123]={1,9,1}
link(4669,3123)
ns.foreverLoot[4877]=ns.foreverLoot[4877] or {}; ns.foreverLoot[4877][3123]={6,9,6}
link(4877,3123)
ns.foreverLoot[4878]=ns.foreverLoot[4878] or {}; ns.foreverLoot[4878][3123]={1,9,1}
link(4878,3123)
ns.foreverLoot[15003]=ns.foreverLoot[15003] or {}; ns.foreverLoot[15003][3123]={1,9,1}
link(15003,3123)
add(3124,"Scorpide ouvrier",3,3,0,{[1411]={40.54,64.56,40.6,65.71,40.85,62.65,41.53,60.16,41.67,61.79,41.95,63.0,42.62,58.92,45.15,59.62,45.15,72.48,46.54,60.43}})
ns.foreverLoot[1367]=ns.foreverLoot[1367] or {}; ns.foreverLoot[1367][3124]={1,16,1}
link(1367,3124)
ns.foreverLoot[1370]=ns.foreverLoot[1370] or {}; ns.foreverLoot[1370][3124]={1,16,1}
link(1370,3124)
ns.foreverLoot[1376]=ns.foreverLoot[1376] or {}; ns.foreverLoot[1376][3124]={1,16,1}
link(1376,3124)
ns.foreverLoot[1377]=ns.foreverLoot[1377] or {}; ns.foreverLoot[1377][3124]={1,16,1}
link(1377,3124)
ns.foreverLoot[4867]=ns.foreverLoot[4867] or {}; ns.foreverLoot[4867][3124]={6,16,6}
link(4867,3124)
ns.foreverLoot[7099]=ns.foreverLoot[7099] or {}; ns.foreverLoot[7099][3124]={1,16,1}
link(7099,3124)
ns.foreverLoot[7100]=ns.foreverLoot[7100] or {}; ns.foreverLoot[7100][3124]={6,16,6}
link(7100,3124)
ns.foreverLoot[7101]=ns.foreverLoot[7101] or {}; ns.foreverLoot[7101][3124]={3,16,3}
link(7101,3124)
add(3125,"Clattering Scorpid",5,6,0,{[1411]={50.47,52.79,51.01,63.46,53.06,60.8,53.11,66.49,53.31,63.8,54.17,65.41,54.4,66.9,54.92,75.25,54.95,63.39,55.35,69.87,56.15,71.93,56.38,76.62,57.31,42.22,59.19,49.13,59.44,46.13}})
ns.foreverLoot[4872]=ns.foreverLoot[4872] or {}; ns.foreverLoot[4872][3125]={3,8,3}
link(4872,3125)
ns.foreverLoot[5466]=ns.foreverLoot[5466] or {}; ns.foreverLoot[5466][3125]={7,8,7}
link(5466,3125)
add(3126,"Armored Scorpid",7,8,0,{[1411]={38.0,34.2,38.81,38.01,39.4,40.6,39.58,48.05,39.77,46.76,41.12,51.48,44.7,35.4,45.4,28.04,49.26,35.46,56.05,22.73,56.29,29.22,57.61,28.41}})
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][3126]={2,2,2}
ns.foreverLoot[5466]=ns.foreverLoot[5466] or {}; ns.foreverLoot[5466][3126]={1,1,1}
link(5466,3126)
add(3127,"Venomtail Scorpid",9,10,0,{[1411]={36.41,56.39,36.9,53.81,36.94,51.06,37.18,55.22,37.53,51.04,38.2,19.3,38.83,51.04,40.55,15.98,41.65,19.7,41.97,18.33,42.56,20.1,44.05,16.36,44.07,18.82,44.41,17.19,52.5,12.3,52.8,13.4,53.9,11.6}})
ns.foreverLoot[727]=ns.foreverLoot[727] or {}; ns.foreverLoot[727][3127]={1,19,1}
link(727,3127)
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3127]={7,15,7}
ns.foreverLoot[2934]=ns.foreverLoot[2934] or {}; ns.foreverLoot[2934][3127]={1,19,1}
link(2934,3127)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][3127]={8,15,8}
ns.foreverLoot[3642]=ns.foreverLoot[3642] or {}; ns.foreverLoot[3642][3127]={1,19,1}
link(3642,3127)
ns.foreverLoot[4867]=ns.foreverLoot[4867] or {}; ns.foreverLoot[4867][3127]={7,19,7}
link(4867,3127)
ns.foreverLoot[4872]=ns.foreverLoot[4872] or {}; ns.foreverLoot[4872][3127]={6,19,6}
link(4872,3127)
ns.foreverLoot[5466]=ns.foreverLoot[5466] or {}; ns.foreverLoot[5466][3127]={8,19,8}
link(5466,3127)
ns.foreverLoot[5571]=ns.foreverLoot[5571] or {}; ns.foreverLoot[5571][3127]={1,19,1}
link(5571,3127)
ns.foreverLoot[8178]=ns.foreverLoot[8178] or {}; ns.foreverLoot[8178][3127]={1,19,1}
link(8178,3127)
add(3128,"Kul Tiras Sailor",5,6,0,{[1411]={56.38,54.56,57.48,52.67,57.48,57.77,57.6,56.74,58.47,58.51,58.64,56.67,61.25,58.69}})
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][3128]={1,14,1}
link(118,3128)
ns.foreverLoot[1427]=ns.foreverLoot[1427] or {}; ns.foreverLoot[1427][3128]={1,14,1}
link(1427,3128)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3128]={4,14,5}
link(2589,3128)
ns.foreverLoot[2654]=ns.foreverLoot[2654] or {}; ns.foreverLoot[2654][3128]={1,14,1}
link(2654,3128)
add(3129,"Kul Tiras Marine",6,7,0,{[1411]={56.77,51.38,57.04,55.05,57.28,52.34,58.46,57.81,59.26,55.66,59.75,58.26}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][3129]={1,13,1}
link(159,3129)
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][3129]={1,13,1}
link(774,3129)
ns.foreverLoot[818]=ns.foreverLoot[818] or {}; ns.foreverLoot[818][3129]={1,13,1}
link(818,3129)
ns.foreverLoot[1412]=ns.foreverLoot[1412] or {}; ns.foreverLoot[1412][3129]={1,13,1}
link(1412,3129)
ns.foreverLoot[1429]=ns.foreverLoot[1429] or {}; ns.foreverLoot[1429][3129]={1,13,1}
link(1429,3129)
ns.foreverLoot[1433]=ns.foreverLoot[1433] or {}; ns.foreverLoot[1433][3129]={1,13,1}
link(1433,3129)
ns.foreverLoot[2773]=ns.foreverLoot[2773] or {}; ns.foreverLoot[2773][3129]={1,13,1}
link(2773,3129)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][3129]={1,13,1}
link(3013,3129)
add(3192,"Lieutenant Benedict",8,8,0,{[1411]={59.52,58.27}})
ns.foreverLoot[4882]=ns.foreverLoot[4882] or {}; ns.foreverLoot[4882][3192]={1,1,1}
link(4882,3192)
add(3195,"Nervi de la Lame ardente",8,9,0,{[1411]={52.78,27.92,52.98,29.21}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][3195]={1,5,1}
link(159,3195)
ns.foreverLoot[1414]=ns.foreverLoot[1414] or {}; ns.foreverLoot[1414][3195]={1,5,1}
link(1414,3195)
add(3196,"Néophyte de la Lame ardente",9,10,0,{[1411]={51.9,26.36,52.81,28.44,53.13,27.21}})
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][3196]={1,4,1}
link(1181,3196)
ns.foreverLoot[1417]=ns.foreverLoot[1417] or {}; ns.foreverLoot[1417][3196]={1,4,1}
link(1417,3196)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3196]={2,4,4}
link(2589,3196)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][3196]={1,4,1}
link(3013,3196)
ns.foreverLoot[14086]=ns.foreverLoot[14086] or {}; ns.foreverLoot[14086][3196]={1,4,1}
link(14086,3196)
add(3197,"Burning Blade Fanatic",9,10,0,{[1411]={41.99,26.38,51.51,8.58,51.61,10.07,52.63,8.12,52.8,7.6,53.36,10.62,53.5,9.05,54.51,9.03,54.95,9.9}})
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][3197]={3,35,3}
link(118,3197)
ns.foreverLoot[1412]=ns.foreverLoot[1412] or {}; ns.foreverLoot[1412][3197]={1,35,1}
link(1412,3197)
ns.foreverLoot[1416]=ns.foreverLoot[1416] or {}; ns.foreverLoot[1416][3197]={1,35,1}
link(1416,3197)
ns.foreverLoot[1418]=ns.foreverLoot[1418] or {}; ns.foreverLoot[1418][3197]={1,35,1}
link(1418,3197)
ns.foreverLoot[1419]=ns.foreverLoot[1419] or {}; ns.foreverLoot[1419][3197]={1,35,1}
link(1419,3197)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3197]={9,35,13}
link(2589,3197)
ns.foreverLoot[2644]=ns.foreverLoot[2644] or {}; ns.foreverLoot[2644][3197]={1,35,1}
link(2644,3197)
ns.foreverLoot[2646]=ns.foreverLoot[2646] or {}; ns.foreverLoot[2646][3197]={1,35,1}
link(2646,3197)
ns.foreverLoot[2648]=ns.foreverLoot[2648] or {}; ns.foreverLoot[2648][3197]={1,35,1}
link(2648,3197)
ns.foreverLoot[2774]=ns.foreverLoot[2774] or {}; ns.foreverLoot[2774][3197]={1,35,1}
link(2774,3197)
ns.foreverLoot[14088]=ns.foreverLoot[14088] or {}; ns.foreverLoot[14088][3197]={1,35,1}
link(14088,3197)
add(3198,"Burning Blade Apprentice",10,11,0,{[1411]={51.65,10.56,52.16,8.17,53.11,7.76,54.29,9.1}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][3198]={2,16,2}
link(117,3198)
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][3198]={1,16,1}
link(118,3198)
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][3198]={1,16,1}
link(1181,3198)
ns.foreverLoot[1413]=ns.foreverLoot[1413] or {}; ns.foreverLoot[1413][3198]={1,16,1}
link(1413,3198)
ns.foreverLoot[1732]=ns.foreverLoot[1732] or {}; ns.foreverLoot[1732][3198]={1,16,1}
link(1732,3198)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3198]={6,16,8}
link(2589,3198)
ns.foreverLoot[4561]=ns.foreverLoot[4561] or {}; ns.foreverLoot[4561][3198]={1,16,1}
link(4561,3198)
add(3199,"Sectatrice de la Lame ardente",10,11,0,{[1411]={52.29,26.82}})
ns.foreverLoot[1506]=ns.foreverLoot[1506] or {}; ns.foreverLoot[1506][3199]={1,2,1}
link(1506,3199)
add(3206,"Troll vaudou",8,9,0,{[1411]={66.05,82.78,67.46,87.77,67.51,82.55,67.68,86.65,67.77,84.0}})
ns.foreverLoot[1411]=ns.foreverLoot[1411] or {}; ns.foreverLoot[1411][3206]={2,4,2}
link(1411,3206)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3206]={1,4,1}
link(2589,3206)
ns.foreverLoot[15007]=ns.foreverLoot[15007] or {}; ns.foreverLoot[15007][3206]={1,4,1}
link(15007,3206)
add(3207,"Trollesse maléficiée",8,9,0,{[1411]={66.32,82.99,66.54,87.04,67.63,82.85,67.74,83.79,67.88,86.12,68.21,81.43}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][3207]={1,4,1}
link(159,3207)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3207]={4,4,5}
link(2589,3207)
add(3227,"Tranche-gueule Griffesang corrompu",10,11,0,{[1411]={36.5,54.03,39.69,19.9}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3227]={1,1,1}
ns.foreverLoot[4878]=ns.foreverLoot[4878] or {}; ns.foreverLoot[4878][3227]={1,1,1}
link(4878,3227)
add(3229,"\"Squealer\" Thornmantle",5,5,0,{[1412]={59.94,81.82}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3229]={1,1,1}
link(2589,3229)
ns.foreverLoot[4951]=ns.foreverLoot[4951] or {}; ns.foreverLoot[4951][3229]={1,1,1}
link(4951,3229)
add(3232,"Bristleback Interloper",9,10,0,{[1412]={57.2,29.8,57.82,33.52,57.84,30.85,57.85,32.06}})
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][3232]={1,18,1}
link(1181,3232)
ns.foreverLoot[1411]=ns.foreverLoot[1411] or {}; ns.foreverLoot[1411][3232]={2,18,2}
link(1411,3232)
ns.foreverLoot[1414]=ns.foreverLoot[1414] or {}; ns.foreverLoot[1414][3232]={1,18,1}
link(1414,3232)
ns.foreverLoot[1418]=ns.foreverLoot[1418] or {}; ns.foreverLoot[1418][3232]={1,18,1}
link(1418,3232)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3232]={8,18,13}
link(2589,3232)
ns.foreverLoot[3373]=ns.foreverLoot[3373] or {}; ns.foreverLoot[3373][3232]={1,18,1}
link(3373,3232)
ns.foreverLoot[4536]=ns.foreverLoot[4536] or {}; ns.foreverLoot[4536][3232]={1,18,1}
link(4536,3232)
ns.foreverLoot[4562]=ns.foreverLoot[4562] or {}; ns.foreverLoot[4562][3232]={1,18,1}
link(4562,3232)
add(3234,"Lost Barrens Kodo",14,15,0,{[1413]={41.64,21.67,44.0,19.3,45.72,43.25,51.34,42.86,54.05,41.06,54.71,39.8}})
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][3234]={1,1,1}
add(3236,"Barrens Kodo",19,20,0,{[1413]={47.4,56.18}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3236]={1,3,1}
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][3236]={2,3,2}
ns.foreverLoot[5082]=ns.foreverLoot[5082] or {}; ns.foreverLoot[5082][3236]={1,1,1}
link(5082,3236)
ns.foreverLoot[5467]=ns.foreverLoot[5467] or {}; ns.foreverLoot[5467][3236]={1,1,1}
link(5467,3236)
add(3238,"Stormhide",22,23,0,{[1413]={44.13,74.78,46.49,77.94}})
ns.foreverLoot[5133]=ns.foreverLoot[5133] or {}; ns.foreverLoot[5133][3238]={1,1,1}
link(5133,3238)
add(3239,"Thunderhead",20,21,0,{[1413]={43.47,60.54,44.05,62.65,45.51,62.68,45.94,66.99,46.14,63.69,46.3,69.1,46.8,61.0,47.43,66.39,48.67,61.52}})
ns.foreverLoot[5125]=ns.foreverLoot[5125] or {}; ns.foreverLoot[5125][3239]={1,2,1}
link(5125,3239)
ns.foreverLoot[5470]=ns.foreverLoot[5470] or {}; ns.foreverLoot[5470][3239]={1,2,1}
link(5470,3239)
add(3240,"Stormsnout",18,19,0,{[1413]={43.49,57.62,44.3,53.5,45.27,45.03,46.59,46.9,47.4,45.42}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3240]={1,1,1}
ns.foreverLoot[5128]=ns.foreverLoot[5128] or {}; ns.foreverLoot[5128][3240]={2,3,2}
link(5128,3240)
ns.foreverLoot[5470]=ns.foreverLoot[5470] or {}; ns.foreverLoot[5470][3240]={1,3,1}
link(5470,3240)
add(3242,"Zhevra Runner",13,14,0,{[1413]={45.03,25.89,45.26,32.16,45.59,27.66,45.96,30.71,46.26,28.71,47.15,28.37,47.77,37.46,49.38,36.65,50.63,37.8,50.84,34.05,51.34,14.24,51.79,16.14,52.11,35.34,52.58,20.98,52.95,19.13,53.03,38.05,53.09,17.48,53.33,36.73,57.12,23.28,58.28,22.32,59.29,21.52,59.52,20.28,60.2,20.62,61.21,22.85,61.59,17.61,62.4,21.7,63.5,30.7}})
ns.foreverLoot[818]=ns.foreverLoot[818] or {}; ns.foreverLoot[818][3242]={1,15,1}
link(818,3242)
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3242]={11,16,12}
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][3242]={4,16,4}
ns.foreverLoot[3036]=ns.foreverLoot[3036] or {}; ns.foreverLoot[3036][3242]={1,15,1}
link(3036,3242)
ns.foreverLoot[3290]=ns.foreverLoot[3290] or {}; ns.foreverLoot[3290][3242]={1,15,1}
link(3290,3242)
ns.foreverLoot[5118]=ns.foreverLoot[5118] or {}; ns.foreverLoot[5118][3242]={8,15,8}
link(5118,3242)
ns.foreverLoot[5119]=ns.foreverLoot[5119] or {}; ns.foreverLoot[5119][3242]={2,15,2}
link(5119,3242)
ns.foreverLoot[14114]=ns.foreverLoot[14114] or {}; ns.foreverLoot[14114][3242]={1,15,1}
link(14114,3242)
ns.foreverLoot[211787]=ns.foreverLoot[211787] or {}; ns.foreverLoot[211787][3242]={1,15,1}
link(211787,3242)
ns.foreverSkinning[249427]=ns.foreverSkinning[249427] or {}; ns.foreverSkinning[249427][3242]={1,16,2}
add(3243,"Grande crinière des savanes",12,13,0,{[1413]={50.04,15.75,51.74,26.02}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3243]={1,1,1}
add(3244,"Greater Plainstrider",11,12,0,{[1413]={47.06,28.16,47.89,13.94,48.68,28.99,49.37,29.84,49.94,13.7,49.95,30.61,51.04,33.21,51.08,31.85,51.41,22.52,51.76,18.44,51.86,28.0,52.27,27.22,52.45,21.49,52.82,28.21,53.13,32.75,53.19,26.37,53.2,31.53,53.42,29.96,53.5,23.1,53.71,27.91,53.73,28.91,54.17,24.73,54.91,23.76,55.71,24.59,56.3,23.6}})
ns.foreverSkinning[783]=ns.foreverSkinning[783] or {}; ns.foreverSkinning[783][3244]={1,59,1}
ns.foreverLoot[2318]=ns.foreverLoot[2318] or {}; ns.foreverLoot[2318][3244]={5,54,5}
link(2318,3244)
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3244]={38,59,51}
ns.foreverLoot[2934]=ns.foreverLoot[2934] or {}; ns.foreverLoot[2934][3244]={2,54,2}
link(2934,3244)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][3244]={20,59,20}
ns.foreverLoot[4775]=ns.foreverLoot[4775] or {}; ns.foreverLoot[4775][3244]={4,54,4}
link(4775,3244)
ns.foreverLoot[4776]=ns.foreverLoot[4776] or {}; ns.foreverLoot[4776][3244]={1,54,1}
link(4776,3244)
ns.foreverLoot[5114]=ns.foreverLoot[5114] or {}; ns.foreverLoot[5114][3244]={5,54,5}
link(5114,3244)
ns.foreverLoot[5115]=ns.foreverLoot[5115] or {}; ns.foreverLoot[5115][3244]={1,54,1}
link(5115,3244)
ns.foreverLoot[5469]=ns.foreverLoot[5469] or {}; ns.foreverLoot[5469][3244]={18,54,18}
link(5469,3244)
ns.foreverLoot[14094]=ns.foreverLoot[14094] or {}; ns.foreverLoot[14094][3244]={1,54,1}
link(14094,3244)
ns.foreverLoot[15480]=ns.foreverLoot[15480] or {}; ns.foreverLoot[15480][3244]={1,54,1}
link(15480,3244)
ns.foreverLoot[17056]=ns.foreverLoot[17056] or {}; ns.foreverLoot[17056][3244]={21,54,21}
link(17056,3244)
add(3245,"Ornery Plainstrider",16,17,0,{[1413]={44.29,17.49,44.42,43.94,44.91,15.8,45.33,13.23,45.79,14.86,45.96,43.8,47.22,45.22,47.79,46.28,48.25,47.3,48.58,49.19,51.97,46.28,53.49,51.07,54.68,51.75,56.07,50.87,59.76,7.54,60.46,31.99}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3245]={5,7,10}
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][3245]={2,7,2}
ns.foreverLoot[4775]=ns.foreverLoot[4775] or {}; ns.foreverLoot[4775][3245]={8,13,8}
link(4775,3245)
ns.foreverLoot[4776]=ns.foreverLoot[4776] or {}; ns.foreverLoot[4776][3245]={2,13,2}
link(4776,3245)
ns.foreverLoot[5114]=ns.foreverLoot[5114] or {}; ns.foreverLoot[5114][3245]={1,13,1}
link(5114,3245)
ns.foreverLoot[5115]=ns.foreverLoot[5115] or {}; ns.foreverLoot[5115][3245]={1,13,1}
link(5115,3245)
ns.foreverLoot[5469]=ns.foreverLoot[5469] or {}; ns.foreverLoot[5469][3245]={1,13,1}
link(5469,3245)
ns.foreverLoot[14724]=ns.foreverLoot[14724] or {}; ns.foreverLoot[14724][3245]={1,13,1}
link(14724,3245)
ns.foreverLoot[17056]=ns.foreverLoot[17056] or {}; ns.foreverLoot[17056][3245]={5,13,5}
link(17056,3245)
add(3246,"Fleeting Plainstrider",12,13,0,{[1413]={42.87,24.03,45.03,25.89,46.42,27.99,46.9,34.0,47.78,37.46,48.08,33.03,48.5,36.5,49.09,33.06,49.38,13.17,49.42,20.62,49.55,34.5,50.26,38.21,51.51,35.04,52.91,37.12,53.12,38.44,53.49,16.9,55.36,34.28,55.4,24.02,57.1,21.6,57.14,30.13,58.07,20.55,59.5,20.95,60.8,20.6}})
ns.foreverLoot[783]=ns.foreverLoot[783] or {}; ns.foreverLoot[783][3246]={1,8,1}
link(783,3246)
ns.foreverSkinning[783]=ns.foreverSkinning[783] or {}; ns.foreverSkinning[783][3246]={1,13,1}
ns.foreverLoot[2318]=ns.foreverLoot[2318] or {}; ns.foreverLoot[2318][3246]={2,8,4}
link(2318,3246)
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3246]={9,13,11}
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][3246]={3,13,3}
ns.foreverLoot[4775]=ns.foreverLoot[4775] or {}; ns.foreverLoot[4775][3246]={1,8,1}
link(4775,3246)
ns.foreverLoot[4776]=ns.foreverLoot[4776] or {}; ns.foreverLoot[4776][3246]={2,8,2}
link(4776,3246)
ns.foreverLoot[17056]=ns.foreverLoot[17056] or {}; ns.foreverLoot[17056][3246]={2,8,2}
link(17056,3246)
add(3248,"Barrens Giraffe",15,16,0,{[1413]={41.91,21.72,42.83,20.07,54.55,40.89,55.11,45.56,55.9,40.8,59.2,36.1,59.96,33.84,62.94,8.08,63.35,6.36,63.82,5.07}})
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][3248]={2,2,2}
add(3254,"Sunscale Lashtail",11,13,0,{[1413]={47.72,14.13,48.91,30.0,50.42,30.89,51.4,18.53,52.89,32.46,53.25,27.65,53.41,28.78,54.67,23.71}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3254]={6,7,7}
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][3254]={1,7,1}
ns.foreverLoot[3282]=ns.foreverLoot[3282] or {}; ns.foreverLoot[3282][3254]={1,11,1}
link(3282,3254)
ns.foreverLoot[4878]=ns.foreverLoot[4878] or {}; ns.foreverLoot[4878][3254]={1,11,1}
link(4878,3254)
ns.foreverLoot[5123]=ns.foreverLoot[5123] or {}; ns.foreverLoot[5123][3254]={3,11,3}
link(5123,3254)
ns.foreverLoot[15302]=ns.foreverLoot[15302] or {}; ns.foreverLoot[15302][3254]={1,11,1}
link(15302,3254)
ns.foreverLoot[15482]=ns.foreverLoot[15482] or {}; ns.foreverLoot[15482][3254]={1,11,1}
link(15482,3254)
add(3255,"Sunscale Screecher",13,15,0,{[1413]={42.99,21.0,43.25,33.26,44.1,18.9,45.2,31.7,45.71,43.29,47.29,42.26,47.84,37.1,49.42,36.28,50.57,13.51,51.05,36.98,51.75,14.61,52.44,35.78,52.55,16.61,52.83,17.88,53.01,19.35,53.24,38.57,53.6,36.2,54.15,41.15,54.32,44.19,54.77,40.04,55.8,40.1,56.19,41.33,56.55,9.75,57.31,12.77,57.8,36.2,58.98,32.99,59.09,40.15,59.2,37.8,59.48,10.58,60.1,21.7}})
ns.foreverSkinning[783]=ns.foreverSkinning[783] or {}; ns.foreverSkinning[783][3255]={2,11,2}
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3255]={5,11,7}
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][3255]={4,11,4}
ns.foreverLoot[4878]=ns.foreverLoot[4878] or {}; ns.foreverLoot[4878][3255]={3,17,3}
link(4878,3255)
ns.foreverLoot[5123]=ns.foreverLoot[5123] or {}; ns.foreverLoot[5123][3255]={4,17,4}
link(5123,3255)
ns.foreverLoot[250187]=ns.foreverLoot[250187] or {}; ns.foreverLoot[250187][3255]={4,17,4}
link(250187,3255)
add(3256,"Sunscale Scytheclaw",16,18,0,{[1413]={37.66,27.24,38.42,26.07,39.64,24.43,42.05,15.1,44.42,43.85,44.73,15.33,45.53,17.34,45.67,43.49,46.17,14.72,46.65,12.33,46.68,43.48,47.65,45.93,47.77,13.68,48.63,47.38,49.05,49.04,51.6,50.52,52.38,46.59,53.02,47.93,53.43,50.4,54.77,51.63,56.29,48.41,56.43,51.27,57.32,51.87,57.38,52.97,58.78,52.29,60.51,50.38,60.53,31.1,60.94,33.41,60.98,34.6,61.4,48.91}})
ns.foreverSkinning[783]=ns.foreverSkinning[783] or {}; ns.foreverSkinning[783][3256]={3,33,3}
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3256]={18,33,30}
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][3256]={8,33,8}
ns.foreverLoot[3180]=ns.foreverLoot[3180] or {}; ns.foreverLoot[3180][3256]={1,49,1}
link(3180,3256)
ns.foreverSkinning[4232]=ns.foreverSkinning[4232] or {}; ns.foreverSkinning[4232][3256]={4,33,4}
ns.foreverLoot[5124]=ns.foreverLoot[5124] or {}; ns.foreverLoot[5124][3256]={13,49,13}
link(5124,3256)
ns.foreverLoot[5635]=ns.foreverLoot[5635] or {}; ns.foreverLoot[5635][3256]={2,49,2}
link(5635,3256)
ns.foreverLoot[14119]=ns.foreverLoot[14119] or {}; ns.foreverLoot[14119][3256]={1,49,1}
link(14119,3256)
ns.foreverLoot[14160]=ns.foreverLoot[14160] or {}; ns.foreverLoot[14160][3256]={1,49,1}
link(14160,3256)
ns.foreverLoot[14364]=ns.foreverLoot[14364] or {}; ns.foreverLoot[14364][3256]={2,49,2}
link(14364,3256)
ns.foreverLoot[15494]=ns.foreverLoot[15494] or {}; ns.foreverLoot[15494][3256]={1,49,1}
link(15494,3256)
add(3260,"Sourcier Dos-hirsute",15,17,0,{[1413]={50.77,54.69,51.49,57.36,52.7,52.66}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][3260]={1,3,2}
link(2592,3260)
ns.foreverLoot[4537]=ns.foreverLoot[4537] or {}; ns.foreverLoot[4537][3260]={1,3,1}
link(4537,3260)
add(3261,"Bristleback Thornweaver",18,19,0,{[1413]={50.43,56.78,50.5,54.92,51.67,57.02,52.26,53.61,53.17,52.67}})
ns.foreverLoot[955]=ns.foreverLoot[955] or {}; ns.foreverLoot[955][3261]={1,6,1}
link(955,3261)
ns.foreverLoot[2455]=ns.foreverLoot[2455] or {}; ns.foreverLoot[2455][3261]={1,6,1}
link(2455,3261)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][3261]={1,6,2}
link(2592,3261)
ns.foreverLoot[4537]=ns.foreverLoot[4537] or {}; ns.foreverLoot[4537][3261]={1,6,1}
link(4537,3261)
add(3265,"Razormane Hunter",11,12,0,{[1413]={54.16,25.64,54.96,25.23,55.2,26.6,56.62,24.28,56.9,25.4,57.97,24.31,59.03,24.47}})
ns.foreverLoot[1503]=ns.foreverLoot[1503] or {}; ns.foreverLoot[1503][3265]={1,11,1}
link(1503,3265)
ns.foreverLoot[1504]=ns.foreverLoot[1504] or {}; ns.foreverLoot[1504][3265]={1,11,1}
link(1504,3265)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3265]={2,11,5}
link(2589,3265)
ns.foreverLoot[4537]=ns.foreverLoot[4537] or {}; ns.foreverLoot[4537][3265]={2,11,2}
link(4537,3265)
add(3266,"Défenseur Tranchecrin",12,13,0,{[1413]={56.5,22.4,56.92,25.13,57.63,24.11,58.49,26.82,59.14,24.88,59.73,24.51}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3266]={10,18,17}
link(2589,3266)
ns.foreverLoot[2632]=ns.foreverLoot[2632] or {}; ns.foreverLoot[2632][3266]={1,18,1}
link(2632,3266)
add(3267,"Razormane Water Seeker",10,11,0,{[1413]={54.25,25.49,54.6,26.85,54.9,25.27,55.5,26.46}})
ns.foreverLoot[858]=ns.foreverLoot[858] or {}; ns.foreverLoot[858][3267]={1,17,1}
link(858,3267)
ns.foreverLoot[1419]=ns.foreverLoot[1419] or {}; ns.foreverLoot[1419][3267]={1,17,1}
link(1419,3267)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3267]={6,17,11}
link(2589,3267)
ns.foreverLoot[2648]=ns.foreverLoot[2648] or {}; ns.foreverLoot[2648][3267]={1,17,1}
link(2648,3267)
ns.foreverLoot[3374]=ns.foreverLoot[3374] or {}; ns.foreverLoot[3374][3267]={1,17,1}
link(3374,3267)
ns.foreverLoot[8181]=ns.foreverLoot[8181] or {}; ns.foreverLoot[8181][3267]={1,17,1}
link(8181,3267)
add(3268,"Razormane Thornweaver",10,11,0,{[1413]={52.92,25.15,54.39,25.13,54.97,27.33,55.01,26.09,55.68,26.39}})
ns.foreverLoot[1498]=ns.foreverLoot[1498] or {}; ns.foreverLoot[1498][3268]={1,20,1}
link(1498,3268)
ns.foreverLoot[1501]=ns.foreverLoot[1501] or {}; ns.foreverLoot[1501][3268]={1,20,1}
link(1501,3268)
ns.foreverLoot[2213]=ns.foreverLoot[2213] or {}; ns.foreverLoot[2213][3268]={1,20,1}
link(2213,3268)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3268]={7,20,12}
link(2589,3268)
ns.foreverLoot[3283]=ns.foreverLoot[3283] or {}; ns.foreverLoot[3283][3268]={1,20,1}
link(3283,3268)
ns.foreverLoot[14090]=ns.foreverLoot[14090] or {}; ns.foreverLoot[14090][3268]={1,20,1}
link(14090,3268)
add(3269,"Géomancienne Tranchecrin",12,13,0,{[1413]={56.75,24.76,56.89,25.43,58.3,24.29,59.25,25.64,59.37,24.4}})
ns.foreverLoot[858]=ns.foreverLoot[858] or {}; ns.foreverLoot[858][3269]={1,10,1}
link(858,3269)
ns.foreverLoot[1499]=ns.foreverLoot[1499] or {}; ns.foreverLoot[1499][3269]={1,10,1}
link(1499,3269)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3269]={6,10,13}
link(2589,3269)
ns.foreverLoot[3644]=ns.foreverLoot[3644] or {}; ns.foreverLoot[3644][3269]={1,10,1}
link(3644,3269)
ns.foreverLoot[4561]=ns.foreverLoot[4561] or {}; ns.foreverLoot[4561][3269]={1,10,1}
link(4561,3269)
ns.foreverLoot[4686]=ns.foreverLoot[4686] or {}; ns.foreverLoot[4686][3269]={1,10,1}
link(4686,3269)
add(3270,"Ancienne mystique Tranchegroin",15,15,2,{[1413]={57.1,21.9,58.24,26.47,59.2,24.6}})
ns.foreverLoot[4771]=ns.foreverLoot[4771] or {}; ns.foreverLoot[4771][3270]={2,2,2}
link(4771,3270)
add(3272,"Kolkar Wrangler",12,13,0,{[1413]={43.94,21.31,44.46,22.85,45.08,20.15,45.33,23.53,45.57,22.15,45.74,25.39,45.82,38.39,46.57,22.81,46.62,37.61,47.38,41.62,47.4,39.1,52.79,36.67,53.8,37.3}})
ns.foreverLoot[2455]=ns.foreverLoot[2455] or {}; ns.foreverLoot[2455][3272]={1,8,1}
link(2455,3272)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3272]={2,8,4}
link(2589,3272)
ns.foreverLoot[5020]=ns.foreverLoot[5020] or {}; ns.foreverLoot[5020][3272]={1,8,1}
link(5020,3272)
add(3273,"Kolkar Stormer",13,14,0,{[1413]={42.23,24.99,43.77,23.18,43.93,21.08,44.78,21.92,44.78,38.5,44.83,19.81,45.12,20.83,45.15,23.95,45.75,22.72,45.75,25.11,46.76,36.34,47.57,38.56,47.58,41.15,47.8,37.4,53.42,40.26,53.71,38.83}})
ns.foreverLoot[1498]=ns.foreverLoot[1498] or {}; ns.foreverLoot[1498][3273]={1,13,1}
link(1498,3273)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3273]={2,13,4}
link(2589,3273)
ns.foreverLoot[2777]=ns.foreverLoot[2777] or {}; ns.foreverLoot[2777][3273]={1,13,1}
link(2777,3273)
ns.foreverLoot[4294]=ns.foreverLoot[4294] or {}; ns.foreverLoot[4294][3273]={1,13,1}
link(4294,3273)
ns.foreverLoot[5020]=ns.foreverLoot[5020] or {}; ns.foreverLoot[5020][3273]={1,13,1}
link(5020,3273)
add(3274,"Kolkar Pack Runner",14,15,0,{[1413]={52.9,45.3,53.44,40.14,53.52,42.29,54.05,41.06,54.71,39.8,56.26,41.42,56.3,45.9}})
ns.foreverLoot[1179]=ns.foreverLoot[1179] or {}; ns.foreverLoot[1179][3274]={1,10,1}
link(1179,3274)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3274]={5,10,7}
link(2589,3274)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][3274]={1,10,1}
link(3013,3274)
ns.foreverLoot[4681]=ns.foreverLoot[4681] or {}; ns.foreverLoot[4681][3274]={1,10,1}
link(4681,3274)
ns.foreverLoot[211785]=ns.foreverLoot[211785] or {}; ns.foreverLoot[211785][3274]={1,10,1}
link(211785,3274)
add(3275,"Kolkar Marauder",15,16,0,{[1413]={52.9,45.5,53.3,44.3,53.34,41.59,53.58,42.66,54.1,46.5,55.8,45.8,56.0,44.1,56.3,42.98}})
ns.foreverLoot[1506]=ns.foreverLoot[1506] or {}; ns.foreverLoot[1506][3275]={1,17,1}
link(1506,3275)
ns.foreverLoot[2287]=ns.foreverLoot[2287] or {}; ns.foreverLoot[2287][3275]={1,17,1}
link(2287,3275)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3275]={7,17,14}
link(2589,3275)
ns.foreverLoot[4570]=ns.foreverLoot[4570] or {}; ns.foreverLoot[4570][3275]={1,17,1}
link(4570,3275)
add(3279,"Embusquée Ensorçaile",17,18,0,{[1413]={38.3,15.75,38.83,14.31,38.89,13.3}})
ns.foreverLoot[17056]=ns.foreverLoot[17056] or {}; ns.foreverLoot[17056][3279]={1,1,1}
link(17056,3279)
add(3281,"Sarkoth",4,4,0,{[1411]={40.66,66.78,40.7,69.24}})
ns.foreverLoot[7101]=ns.foreverLoot[7101] or {}; ns.foreverLoot[7101][3281]={1,1,1}
link(7101,3281)
add(3282,"Mercenaire de la KapitalRisk",15,16,0,{[1413]={55.62,7.04,56.57,8.56,56.93,7.45}})
ns.foreverLoot[1514]=ns.foreverLoot[1514] or {}; ns.foreverLoot[1514][3282]={1,3,1}
link(1514,3282)
ns.foreverLoot[1730]=ns.foreverLoot[1730] or {}; ns.foreverLoot[1730][3282]={1,3,1}
link(1730,3282)
ns.foreverLoot[2780]=ns.foreverLoot[2780] or {}; ns.foreverLoot[2780][3282]={1,3,1}
link(2780,3282)
ns.foreverLoot[248683]=ns.foreverLoot[248683] or {}; ns.foreverLoot[248683][3282]={1,3,1}
link(248683,3282)
add(3284,"Manouvrier de la KapitalRisk",14,15,0,{[1413]={52.42,11.7,52.66,10.47,55.55,8.65,56.54,7.53,56.58,8.57,56.63,10.14,57.65,8.0}})
ns.foreverLoot[2287]=ns.foreverLoot[2287] or {}; ns.foreverLoot[2287][3284]={1,7,1}
link(2287,3284)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3284]={2,7,5}
link(2589,3284)
ns.foreverLoot[4687]=ns.foreverLoot[4687] or {}; ns.foreverLoot[4687][3284]={1,7,1}
link(4687,3284)
add(3285,"Venture Co. Peon",13,14,0,{[1413]={52.39,12.02,52.94,10.92}})
ns.foreverLoot[1505]=ns.foreverLoot[1505] or {}; ns.foreverLoot[1505][3285]={1,11,1}
link(1505,3285)
ns.foreverLoot[2287]=ns.foreverLoot[2287] or {}; ns.foreverLoot[2287][3285]={1,11,1}
link(2287,3285)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3285]={5,11,11}
link(2589,3285)
ns.foreverLoot[2763]=ns.foreverLoot[2763] or {}; ns.foreverLoot[2763][3285]={1,11,1}
link(2763,3285)
ns.foreverLoot[2777]=ns.foreverLoot[2777] or {}; ns.foreverLoot[2777][3285]={1,11,1}
link(2777,3285)
ns.foreverLoot[15492]=ns.foreverLoot[15492] or {}; ns.foreverLoot[15492][3285]={1,11,1}
link(15492,3285)
add(3286,"Surveillant de la KapitalRisk",17,18,0,{[1413]={59.8,2.94,60.99,4.13}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][3286]={1,1,2}
link(2592,3286)
add(3295,"Limace bestiale",19,19,4,{[1413]={56.71,8.55}})
ns.foreverLoot[6552]=ns.foreverLoot[6552] or {}; ns.foreverLoot[6552][3295]={1,1,1}
link(6552,3295)
ns.foreverLoot[15893]=ns.foreverLoot[15893] or {}; ns.foreverLoot[15893][3295]={1,1,1}
link(15893,3295)
add(3381,"Southsea Brigand",12,13,0,{[1413]={62.77,50.04,63.73,48.69,63.79,46.12,64.12,47.7,64.34,44.17}})
ns.foreverLoot[1513]=ns.foreverLoot[1513] or {}; ns.foreverLoot[1513][3381]={1,15,1}
link(1513,3381)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3381]={2,15,5}
link(2589,3381)
ns.foreverLoot[3303]=ns.foreverLoot[3303] or {}; ns.foreverLoot[3303][3381]={1,15,1}
link(3303,3381)
add(3382,"Southsea Cannoneer",13,14,0,{[1413]={62.71,50.26,63.4,43.93,63.55,49.31,63.69,46.14,64.21,47.16}})
ns.foreverLoot[858]=ns.foreverLoot[858] or {}; ns.foreverLoot[858][3382]={1,9,1}
link(858,3382)
ns.foreverLoot[1179]=ns.foreverLoot[1179] or {}; ns.foreverLoot[1179][3382]={2,9,2}
link(1179,3382)
ns.foreverLoot[1501]=ns.foreverLoot[1501] or {}; ns.foreverLoot[1501][3382]={1,9,1}
link(1501,3382)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3382]={2,9,5}
link(2589,3382)
ns.foreverLoot[3288]=ns.foreverLoot[3288] or {}; ns.foreverLoot[3288][3382]={1,9,1}
link(3288,3382)
ns.foreverLoot[14116]=ns.foreverLoot[14116] or {}; ns.foreverLoot[14116][3382]={1,9,1}
link(14116,3382)
ns.foreverLoot[15304]=ns.foreverLoot[15304] or {}; ns.foreverLoot[15304][3382]={1,9,1}
link(15304,3382)
add(3383,"Coupe-gorge des Mers du sud",14,15,0,{[1413]={61.38,48.91,61.84,47.75,62.03,43.48,62.6,46.36}})
ns.foreverLoot[1734]=ns.foreverLoot[1734] or {}; ns.foreverLoot[1734][3383]={1,6,1}
link(1734,3383)
ns.foreverLoot[2455]=ns.foreverLoot[2455] or {}; ns.foreverLoot[2455][3383]={1,6,1}
link(2455,3383)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3383]={1,6,2}
link(2589,3383)
ns.foreverLoot[5107]=ns.foreverLoot[5107] or {}; ns.foreverLoot[5107][3383]={1,6,1}
link(5107,3383)
ns.foreverLoot[5498]=ns.foreverLoot[5498] or {}; ns.foreverLoot[5498][3383]={1,6,1}
link(5498,3383)
add(3385,"Soldat de marine de Theramore",15,16,0,{[1413]={60.83,54.77,61.67,55.09,61.92,53.51,62.31,52.29,62.93,56.66}})
ns.foreverLoot[414]=ns.foreverLoot[414] or {}; ns.foreverLoot[414][3385]={1,39,1}
link(414,3385)
ns.foreverLoot[1516]=ns.foreverLoot[1516] or {}; ns.foreverLoot[1516][3385]={1,39,1}
link(1516,3385)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3385]={8,39,17}
link(2589,3385)
ns.foreverLoot[2632]=ns.foreverLoot[2632] or {}; ns.foreverLoot[2632][3385]={1,39,1}
link(2632,3385)
ns.foreverLoot[5498]=ns.foreverLoot[5498] or {}; ns.foreverLoot[5498][3385]={3,39,3}
link(5498,3385)
ns.foreverLoot[14122]=ns.foreverLoot[14122] or {}; ns.foreverLoot[14122][3385]={1,39,1}
link(14122,3385)
add(3386,"Protectrice de Theramore",16,17,0,{[1413]={60.43,54.88,61.7,55.14,62.99,56.65}})
ns.foreverLoot[1179]=ns.foreverLoot[1179] or {}; ns.foreverLoot[1179][3386]={1,10,1}
link(1179,3386)
ns.foreverLoot[1769]=ns.foreverLoot[1769] or {}; ns.foreverLoot[1769][3386]={1,10,1}
link(1769,3386)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3386]={4,10,10}
link(2589,3386)
add(3393,"Capitaine Fairmount",20,20,0,{[1413]={61.79,54.77}})
ns.foreverLoot[5498]=ns.foreverLoot[5498] or {}; ns.foreverLoot[5498][3393]={1,2,1}
link(5498,3393)
add(3395,"Verog le Derviche",18,18,0,{[1413]={53.13,41.63}})
ns.foreverLoot[14561]=ns.foreverLoot[14561] or {}; ns.foreverLoot[14561][3395]={1,3,1}
link(14561,3395)
add(3397,"Kolkar Bloodcharger",14,15,0,{[1413]={47.12,38.74,47.64,40.84,52.97,41.76,53.1,44.4,53.44,40.43,54.2,41.09,54.88,42.44,55.36,43.8,55.78,41.46,55.9,45.9,56.34,42.33}})
ns.foreverLoot[955]=ns.foreverLoot[955] or {}; ns.foreverLoot[955][3397]={1,12,1}
link(955,3397)
ns.foreverLoot[1509]=ns.foreverLoot[1509] or {}; ns.foreverLoot[1509][3397]={1,12,1}
link(1509,3397)
ns.foreverLoot[1512]=ns.foreverLoot[1512] or {}; ns.foreverLoot[1512][3397]={1,12,1}
link(1512,3397)
ns.foreverLoot[1731]=ns.foreverLoot[1731] or {}; ns.foreverLoot[1731][3397]={1,12,1}
link(1731,3397)
ns.foreverLoot[2287]=ns.foreverLoot[2287] or {}; ns.foreverLoot[2287][3397]={1,12,1}
link(2287,3397)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3397]={5,12,11}
link(2589,3397)
add(3398,"Gesharahan",20,20,2,{[1413]={46.77,39.48}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3398]={1,1,1}
ns.foreverLoot[6564]=ns.foreverLoot[6564] or {}; ns.foreverLoot[6564][3398]={1,1,1}
link(6564,3398)
add(3415,"Savannah Huntress",11,12,0,{[1413]={49.95,15.87,50.36,28.64,50.54,31.48,51.86,25.81,52.1,27.0,53.65,28.38,53.84,30.83,53.9,27.1,54.2,29.2,55.74,17.18}})
ns.foreverSkinning[783]=ns.foreverSkinning[783] or {}; ns.foreverSkinning[783][3415]={1,15,1}
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3415]={12,15,17}
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][3415]={2,15,2}
ns.foreverLoot[3284]=ns.foreverLoot[3284] or {}; ns.foreverLoot[3284][3415]={1,7,1}
link(3284,3415)
ns.foreverLoot[4813]=ns.foreverLoot[4813] or {}; ns.foreverLoot[4813][3415]={1,7,1}
link(4813,3415)
add(3416,"Savannah Matriarch",17,18,0,{[1413]={60.53,31.1,61.66,33.23}})
ns.foreverLoot[5135]=ns.foreverLoot[5135] or {}; ns.foreverLoot[5135][3416]={1,1,1}
link(5135,3416)
add(3425,"Savannah Prowler",14,15,0,{[1413]={41.24,28.38,43.85,32.74,43.93,31.7,58.3,40.66,58.6,36.4,58.85,37.44,59.7,35.5,62.6,27.1,63.14,7.18}})
ns.foreverLoot[4813]=ns.foreverLoot[4813] or {}; ns.foreverLoot[4813][3425]={1,15,1}
link(4813,3425)
ns.foreverLoot[5635]=ns.foreverLoot[5635] or {}; ns.foreverLoot[5635][3425]={1,15,1}
link(5635,3425)
add(3426,"Zhevra Charger",17,18,0,{[1413]={37.5,26.3,39.37,28.98,45.07,15.09,47.4,45.42,48.62,49.26,48.86,46.99,49.27,50.33,52.26,50.34,54.78,51.6,61.34,48.93,61.69,34.76}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3426]={2,3,3}
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][3426]={1,3,1}
ns.foreverLoot[5119]=ns.foreverLoot[5119] or {}; ns.foreverLoot[5119][3426]={1,1,1}
link(5119,3426)
add(3434,"Nak",23,23,0,{[1413]={43.6,83.69}})
ns.foreverLoot[1753]=ns.foreverLoot[1753] or {}; ns.foreverLoot[1753][3434]={1,1,1}
link(1753,3434)
add(3445,"Superviseur Lugwizzle",18,18,0,{[1413]={56.39,8.3}})
ns.foreverLoot[14364]=ns.foreverLoot[14364] or {}; ns.foreverLoot[14364][3445]={1,1,1}
link(14364,3445)
add(3454,"Canonnier Smythe",19,19,0,{[1413]={63.11,56.65}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3454]={1,2,2}
link(2589,3454)
add(3456,"Razormane Pathfinder",20,21,0,{[1413]={43.0,81.34,44.71,80.54,46.1,81.3}})
ns.foreverLoot[1206]=ns.foreverLoot[1206] or {}; ns.foreverLoot[1206][3456]={1,1,1}
link(1206,3456)
add(3457,"Razormane Stalker",22,23,0,{[1413]={41.56,81.2,42.69,82.08,43.66,83.48,43.82,82.39}})
ns.foreverLoot[5093]=ns.foreverLoot[5093] or {}; ns.foreverLoot[5093][3457]={1,1,1}
link(5093,3457)
add(3459,"Frénétique Tranchecrin",24,25,0,{[1413]={41.72,80.07,42.13,81.12}})
ns.foreverLoot[1824]=ns.foreverLoot[1824] or {}; ns.foreverLoot[1824][3459]={1,1,1}
link(1824,3459)
ns.foreverLoot[5094]=ns.foreverLoot[5094] or {}; ns.foreverLoot[5094][3459]={1,1,1}
link(5094,3459)
add(3461,"Oasis Snapjaw",15,16,0,{[1413]={46.02,39.29,46.41,38.35,46.72,40.29,47.07,39.22,47.82,40.14,55.39,41.51,55.61,43.3}})
ns.foreverSkinning[783]=ns.foreverSkinning[783] or {}; ns.foreverSkinning[783][3461]={1,30,1}
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3461]={18,30,22}
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][3461]={10,30,10}
ns.foreverLoot[4555]=ns.foreverLoot[4555] or {}; ns.foreverLoot[4555][3461]={13,43,13}
link(4555,3461)
ns.foreverLoot[5523]=ns.foreverLoot[5523] or {}; ns.foreverLoot[5523][3461]={14,43,14}
link(5523,3461)
ns.foreverLoot[6361]=ns.foreverLoot[6361] or {}; ns.foreverLoot[6361][3461]={1,43,1}
link(6361,3461)
ns.foreverLoot[15011]=ns.foreverLoot[15011] or {}; ns.foreverLoot[15011][3461]={1,43,1}
link(15011,3461)
ns.foreverLoot[15012]=ns.foreverLoot[15012] or {}; ns.foreverLoot[15012][3461]={1,43,1}
link(15012,3461)
ns.foreverLoot[15210]=ns.foreverLoot[15210] or {}; ns.foreverLoot[15210][3461]={1,43,1}
link(15210,3461)
ns.foreverLoot[15492]=ns.foreverLoot[15492] or {}; ns.foreverLoot[15492][3461]={1,43,1}
link(15492,3461)
ns.foreverSkinning[249427]=ns.foreverSkinning[249427] or {}; ns.foreverSkinning[249427][3461]={1,30,2}
add(3467,"Baron de Longrivage",16,16,0,{[1413]={62.57,49.57,63.61,49.11}})
ns.foreverLoot[414]=ns.foreverLoot[414] or {}; ns.foreverLoot[414][3467]={1,2,1}
link(414,3467)
add(3474,"Lakota'mani",22,22,0,{[1413]={49.7,52.88}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3474]={1,1,2}
add(3566,"Flatland Prowler",9,9,0,{[1412]={38.5,26.5,38.7,27.5,38.75,22.26,40.63,21.32,41.9,29.2,43.1,29.0,48.7,39.1,53.1,29.1,54.3,36.1,57.4,33.87},[1456]={44.7,14.6,45.56,13.97}})
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][3566]={1,1,1}
ns.foreverLoot[4813]=ns.foreverLoot[4813] or {}; ns.foreverLoot[4813][3566]={1,8,1}
link(4813,3566)
ns.foreverLoot[4814]=ns.foreverLoot[4814] or {}; ns.foreverLoot[4814][3566]={7,8,7}
link(4814,3566)
add(3630,"Deviate Coiler",15,16,1,{[1414]={51.96,55.11}})
ns.foreverLoot[2073]=ns.foreverLoot[2073] or {}; ns.foreverLoot[2073][3630]={1,6,1}
link(2073,3630)
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3630]={1,2,2}
ns.foreverLoot[6444]=ns.foreverLoot[6444] or {}; ns.foreverLoot[6444][3630]={1,6,1}
link(6444,3630)
ns.foreverSkinning[6471]=ns.foreverSkinning[6471] or {}; ns.foreverSkinning[6471][3630]={1,2,1}
ns.foreverLoot[14161]=ns.foreverLoot[14161] or {}; ns.foreverLoot[14161][3630]={1,6,1}
link(14161,3630)
ns.foreverLoot[15298]=ns.foreverLoot[15298] or {}; ns.foreverLoot[15298][3630]={1,6,1}
link(15298,3630)
ns.foreverLoot[17056]=ns.foreverLoot[17056] or {}; ns.foreverLoot[17056][3630]={1,6,1}
link(17056,3630)
add(3631,"Deviate Stinglash",16,17,1,{[1414]={52.41,54.83}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3631]={4,5,4}
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][3631]={1,5,2}
ns.foreverLoot[3184]=ns.foreverLoot[3184] or {}; ns.foreverLoot[3184][3631]={1,6,1}
link(3184,3631)
ns.foreverLoot[6444]=ns.foreverLoot[6444] or {}; ns.foreverLoot[6444][3631]={2,6,2}
link(6444,3631)
add(3632,"Deviate Creeper",15,16,1,{[1413]={46.68,34.8}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3632]={6,12,9}
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][3632]={4,12,6}
ns.foreverLoot[3180]=ns.foreverLoot[3180] or {}; ns.foreverLoot[3180][3632]={4,15,4}
link(3180,3632)
ns.foreverLoot[3307]=ns.foreverLoot[3307] or {}; ns.foreverLoot[3307][3632]={1,15,1}
link(3307,3632)
ns.foreverLoot[3314]=ns.foreverLoot[3314] or {}; ns.foreverLoot[3314][3632]={1,15,1}
link(3314,3632)
ns.foreverLoot[5124]=ns.foreverLoot[5124] or {}; ns.foreverLoot[5124][3632]={2,15,2}
link(5124,3632)
ns.foreverLoot[6470]=ns.foreverLoot[6470] or {}; ns.foreverLoot[6470][3632]={1,15,1}
link(6470,3632)
ns.foreverSkinning[6470]=ns.foreverSkinning[6470] or {}; ns.foreverSkinning[6470][3632]={1,12,1}
ns.foreverLoot[14722]=ns.foreverLoot[14722] or {}; ns.foreverLoot[14722][3632]={1,15,1}
link(14722,3632)
ns.foreverLoot[15011]=ns.foreverLoot[15011] or {}; ns.foreverLoot[15011][3632]={1,15,1}
link(15011,3632)
ns.foreverLoot[15304]=ns.foreverLoot[15304] or {}; ns.foreverLoot[15304][3632]={1,15,1}
link(15304,3632)
ns.foreverLoot[15492]=ns.foreverLoot[15492] or {}; ns.foreverLoot[15492][3632]={1,15,1}
link(15492,3632)
ns.foreverLoot[211855]=ns.foreverLoot[211855] or {}; ns.foreverLoot[211855][3632]={1,15,1}
link(211855,3632)
ns.foreverSkinning[249427]=ns.foreverSkinning[249427] or {}; ns.foreverSkinning[249427][3632]={1,12,2}
add(3633,"Deviate Slayer",16,17,1,{[1414]={52.46,54.83}})
ns.foreverSkinning[783]=ns.foreverSkinning[783] or {}; ns.foreverSkinning[783][3633]={2,21,2}
ns.foreverLoot[818]=ns.foreverLoot[818] or {}; ns.foreverLoot[818][3633]={1,23,1}
link(818,3633)
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3633]={11,21,18}
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][3633]={5,21,6}
ns.foreverLoot[3180]=ns.foreverLoot[3180] or {}; ns.foreverLoot[3180][3633]={4,23,4}
link(3180,3633)
ns.foreverSkinning[4232]=ns.foreverSkinning[4232] or {}; ns.foreverSkinning[4232][3633]={1,21,1}
ns.foreverLoot[5124]=ns.foreverLoot[5124] or {}; ns.foreverLoot[5124][3633]={13,23,13}
link(5124,3633)
ns.foreverLoot[5635]=ns.foreverLoot[5635] or {}; ns.foreverLoot[5635][3633]={1,23,1}
link(5635,3633)
ns.foreverLoot[6470]=ns.foreverLoot[6470] or {}; ns.foreverLoot[6470][3633]={1,23,1}
link(6470,3633)
ns.foreverSkinning[6470]=ns.foreverSkinning[6470] or {}; ns.foreverSkinning[6470][3633]={2,21,2}
ns.foreverLoot[14114]=ns.foreverLoot[14114] or {}; ns.foreverLoot[14114][3633]={1,23,1}
link(14114,3633)
ns.foreverLoot[15304]=ns.foreverLoot[15304] or {}; ns.foreverLoot[15304][3633]={1,23,1}
link(15304,3633)
add(3634,"Deviate Stalker",15,17,1,{[1414]={52.0,55.0}})
ns.foreverSkinning[783]=ns.foreverSkinning[783] or {}; ns.foreverSkinning[783][3634]={1,5,1}
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3634]={2,5,3}
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][3634]={1,5,1}
ns.foreverSkinning[4232]=ns.foreverSkinning[4232] or {}; ns.foreverSkinning[4232][3634]={1,5,1}
ns.foreverLoot[5124]=ns.foreverLoot[5124] or {}; ns.foreverLoot[5124][3634]={1,2,1}
link(5124,3634)
ns.foreverLoot[6470]=ns.foreverLoot[6470] or {}; ns.foreverLoot[6470][3634]={1,2,1}
link(6470,3634)
add(3638,"Devouring Ectoplasm",16,17,1,{[1414]={52.26,54.92}})
ns.foreverLoot[856]=ns.foreverLoot[856] or {}; ns.foreverLoot[856][3638]={1,17,1}
link(856,3638)
ns.foreverLoot[1741]=ns.foreverLoot[1741] or {}; ns.foreverLoot[1741][3638]={1,17,1}
link(1741,3638)
ns.foreverLoot[1770]=ns.foreverLoot[1770] or {}; ns.foreverLoot[1770][3638]={1,17,1}
link(1770,3638)
ns.foreverLoot[1788]=ns.foreverLoot[1788] or {}; ns.foreverLoot[1788][3638]={1,17,1}
link(1788,3638)
ns.foreverLoot[1790]=ns.foreverLoot[1790] or {}; ns.foreverLoot[1790][3638]={1,17,1}
link(1790,3638)
ns.foreverLoot[1811]=ns.foreverLoot[1811] or {}; ns.foreverLoot[1811][3638]={1,17,1}
link(1811,3638)
ns.foreverLoot[3669]=ns.foreverLoot[3669] or {}; ns.foreverLoot[3669][3638]={4,17,4}
link(3669,3638)
ns.foreverLoot[3670]=ns.foreverLoot[3670] or {}; ns.foreverLoot[3670][3638]={1,17,1}
link(3670,3638)
ns.foreverLoot[3674]=ns.foreverLoot[3674] or {}; ns.foreverLoot[3674][3638]={8,17,8}
link(3674,3638)
ns.foreverLoot[3676]=ns.foreverLoot[3676] or {}; ns.foreverLoot[3676][3638]={3,17,3}
link(3676,3638)
ns.foreverLoot[4575]=ns.foreverLoot[4575] or {}; ns.foreverLoot[4575][3638]={2,17,2}
link(4575,3638)
ns.foreverLoot[14366]=ns.foreverLoot[14366] or {}; ns.foreverLoot[14366][3638]={1,17,1}
link(14366,3638)
add(3641,"Deviate Lurker",16,17,1,{[1414]={52.31,54.73}})
ns.foreverSkinning[783]=ns.foreverSkinning[783] or {}; ns.foreverSkinning[783][3641]={1,10,1}
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3641]={4,10,6}
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][3641]={3,10,5}
ns.foreverLoot[2608]=ns.foreverLoot[2608] or {}; ns.foreverLoot[2608][3641]={13,18,13}
link(2608,3641)
ns.foreverLoot[5516]=ns.foreverLoot[5516] or {}; ns.foreverLoot[5516][3641]={3,18,3}
link(5516,3641)
ns.foreverLoot[5523]=ns.foreverLoot[5523] or {}; ns.foreverLoot[5523][3641]={5,18,5}
link(5523,3641)
ns.foreverLoot[6361]=ns.foreverLoot[6361] or {}; ns.foreverLoot[6361][3641]={2,18,3}
link(6361,3641)
ns.foreverSkinning[6470]=ns.foreverSkinning[6470] or {}; ns.foreverSkinning[6470][3641]={1,10,1}
ns.foreverLoot[6471]=ns.foreverLoot[6471] or {}; ns.foreverLoot[6471][3641]={1,18,1}
link(6471,3641)
ns.foreverSkinning[6471]=ns.foreverSkinning[6471] or {}; ns.foreverSkinning[6471][3641]={1,10,1}
ns.foreverLoot[14723]=ns.foreverLoot[14723] or {}; ns.foreverLoot[14723][3641]={1,18,1}
link(14723,3641)
ns.foreverLoot[15306]=ns.foreverLoot[15306] or {}; ns.foreverLoot[15306][3641]={1,18,1}
link(15306,3641)
add(3655,"Mad Magglish",18,18,1,{[1414]={51.81,54.88}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3655]={1,4,4}
link(2589,3655)
add(3711,"Wrathtail Myrmidon",20,21,0,{[1440]={9.55,27.74,11.67,31.13}})
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][3711]={1,5,1}
link(1205,3711)
ns.foreverLoot[15112]=ns.foreverLoot[15112] or {}; ns.foreverLoot[15112][3711]={1,5,1}
link(15112,3711)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][3711]={3,5,3}
link(17057,3711)
add(3712,"Wrathtail Razortail",19,20,0,{[1440]={9.55,27.77,10.72,26.9,11.22,29.52,11.38,25.49,11.48,27.97,11.78,26.67,12.12,31.03}})
ns.foreverLoot[929]=ns.foreverLoot[929] or {}; ns.foreverLoot[929][3712]={1,12,1}
link(929,3712)
ns.foreverLoot[5523]=ns.foreverLoot[5523] or {}; ns.foreverLoot[5523][3712]={4,12,4}
link(5523,3712)
add(3713,"Wrathtail Wave Rider",18,19,0,{[1440]={9.6,27.89,11.88,25.61,13.13,15.55,13.29,29.51,13.36,25.91,13.81,24.75,13.92,27.44,14.06,20.67,14.1,14.83,14.72,24.15,15.14,22.53,15.27,18.67,15.27,20.85}})
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][3713]={1,30,1}
link(1205,3713)
ns.foreverLoot[1812]=ns.foreverLoot[1812] or {}; ns.foreverLoot[1812][3713]={1,30,1}
link(1812,3713)
ns.foreverLoot[1814]=ns.foreverLoot[1814] or {}; ns.foreverLoot[1814][3713]={1,30,1}
link(1814,3713)
ns.foreverLoot[3196]=ns.foreverLoot[3196] or {}; ns.foreverLoot[3196][3713]={1,30,1}
link(3196,3713)
ns.foreverLoot[5523]=ns.foreverLoot[5523] or {}; ns.foreverLoot[5523][3713]={10,30,10}
link(5523,3713)
ns.foreverLoot[15014]=ns.foreverLoot[15014] or {}; ns.foreverLoot[15014][3713]={1,30,1}
link(15014,3713)
add(3715,"Wrathtail Sea Witch",19,20,0,{[1440]={9.52,27.67,10.56,29.51,11.37,26.79,11.93,32.08,13.58,31.08}})
ns.foreverLoot[1767]=ns.foreverLoot[1767] or {}; ns.foreverLoot[1767][3715]={1,10,1}
link(1767,3715)
ns.foreverLoot[5523]=ns.foreverLoot[5523] or {}; ns.foreverLoot[5523][3715]={2,10,2}
link(5523,3715)
ns.foreverLoot[6308]=ns.foreverLoot[6308] or {}; ns.foreverLoot[6308][3715]={1,10,1}
link(6308,3715)
add(3717,"Wrathtail Sorceress",18,19,0,{[1440]={9.56,27.77,12.37,25.73,12.62,26.92,12.76,28.82,13.04,30.1,13.28,24.6,14.05,25.97,14.1,20.69,14.44,24.05,14.67,24.9,14.69,19.71,14.69,22.97}})
ns.foreverLoot[1817]=ns.foreverLoot[1817] or {}; ns.foreverLoot[1817][3717]={1,27,1}
link(1817,3717)
ns.foreverLoot[2764]=ns.foreverLoot[2764] or {}; ns.foreverLoot[2764][3717]={1,27,1}
link(2764,3717)
ns.foreverLoot[2882]=ns.foreverLoot[2882] or {}; ns.foreverLoot[2882][3717]={1,27,1}
link(2882,3717)
ns.foreverLoot[5523]=ns.foreverLoot[5523] or {}; ns.foreverLoot[5523][3717]={9,27,9}
link(5523,3717)
add(3746,"Foulweald Den Watcher",24,25,0,{[1440]={56.33,64.07}})
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][3746]={1,4,1}
link(1205,3746)
add(3749,"Foulweald Ursa",24,25,0,{[1440]={56.52,63.95}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][3749]={2,4,3}
link(2592,3749)
add(3750,"Foulweald Totemic",23,24,0,{[1440]={50.07,61.24}})
ns.foreverLoot[3039]=ns.foreverLoot[3039] or {}; ns.foreverLoot[3039][3750]={1,2,1}
link(3039,3750)
add(3758,"Satyre Gangremusc",25,26,0,{[1440]={66.4,53.2,66.4,55.4,66.8,50.6,66.9,51.7}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3758]={1,8,1}
link(2589,3758)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][3758]={3,8,4}
link(2592,3758)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][3758]={1,8,1}
link(4306,3758)
add(3759,"Voleur Gangremusc",26,27,0,{[1440]={66.2,53.4,66.8,54.6,67.0,56.5,68.2,54.5}})
ns.foreverLoot[929]=ns.foreverLoot[929] or {}; ns.foreverLoot[929][3759]={1,5,1}
link(929,3759)
ns.foreverLoot[1830]=ns.foreverLoot[1830] or {}; ns.foreverLoot[1830][3759]={1,5,1}
link(1830,3759)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][3759]={2,5,2}
link(2592,3759)
add(3762,"Lige de la corruption Gangremusc",25,26,0,{[1440]={66.2,54.2,66.3,51.6,66.3,52.7,66.7,56.0,67.9,54.4,68.6,53.4}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3762]={2,11,4}
link(2589,3762)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][3762]={2,11,2}
link(2592,3762)
ns.foreverLoot[3770]=ns.foreverLoot[3770] or {}; ns.foreverLoot[3770][3762]={1,11,1}
link(3770,3762)
ns.foreverLoot[15348]=ns.foreverLoot[15348] or {}; ns.foreverLoot[15348][3762]={1,11,1}
link(15348,3762)
add(3763,"Traqueur des ténèbres Gangremusc",26,27,0,{[1440]={66.3,53.5,66.8,56.8,66.9,54.5}})
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][3763]={1,7,1}
link(1205,3763)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][3763]={1,7,2}
link(2592,3763)
add(3799,"Druide austère",28,28,0,{[1440]={76.41,75.25}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][3799]={1,1,1}
link(4306,3799)
add(3809,"Ashenvale Bear",21,22,0,{[1440]={32.87,39.31,38.01,30.85}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][3809]={1,2,1}
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][3809]={1,2,1}
add(3812,"Clattering Crawler",19,20,0,{[1440]={11.78,29.05,13.13,15.55,13.83,18.19}})
ns.foreverLoot[3010]=ns.foreverLoot[3010] or {}; ns.foreverLoot[3010][3812]={1,2,1}
link(3010,3812)
ns.foreverLoot[4874]=ns.foreverLoot[4874] or {}; ns.foreverLoot[4874][3812]={1,2,1}
link(4874,3812)
add(3814,"Spined Crawler",20,21,0,{[1440]={10.88,29.11,12.62,29.23,15.18,20.27}})
ns.foreverLoot[2674]=ns.foreverLoot[2674] or {}; ns.foreverLoot[2674][3814]={1,3,1}
link(2674,3814)
ns.foreverLoot[2675]=ns.foreverLoot[2675] or {}; ns.foreverLoot[2675][3814]={1,3,1}
link(2675,3814)
ns.foreverLoot[5523]=ns.foreverLoot[5523] or {}; ns.foreverLoot[5523][3814]={1,3,1}
link(5523,3814)
ns.foreverLoot[5569]=ns.foreverLoot[5569] or {}; ns.foreverLoot[5569][3814]={3,3,3}
link(5569,3814)
add(3816,"Wild Buck",18,19,0,{[1440]={17.74,30.7,18.05,25.42,18.54,30.37,21.35,31.78,23.32,32.25}})
ns.foreverLoot[5471]=ns.foreverLoot[5471] or {}; ns.foreverLoot[5471][3816]={1,2,1}
link(5471,3816)
ns.foreverLoot[5566]=ns.foreverLoot[5566] or {}; ns.foreverLoot[5566][3816]={1,2,1}
link(5566,3816)
add(3819,"Wildthorn Stalker",20,21,0,{[1440]={26.19,48.62,35.58,56.03,71.97,73.68}})
ns.foreverLoot[1081]=ns.foreverLoot[1081] or {}; ns.foreverLoot[1081][3819]={2,4,2}
link(1081,3819)
ns.foreverLoot[1288]=ns.foreverLoot[1288] or {}; ns.foreverLoot[1288][3819]={1,4,1}
link(1288,3819)
ns.foreverLoot[2251]=ns.foreverLoot[2251] or {}; ns.foreverLoot[2251][3819]={1,4,1}
link(2251,3819)
ns.foreverLoot[3174]=ns.foreverLoot[3174] or {}; ns.foreverLoot[3174][3819]={3,4,3}
link(3174,3819)
add(3823,"Ghostpaw Runner",19,20,0,{[1440]={17.8,30.25,26.95,54.23,27.26,55.64}})
ns.foreverLoot[1015]=ns.foreverLoot[1015] or {}; ns.foreverLoot[1015][3823]={5,6,5}
link(1015,3823)
ns.foreverLoot[3402]=ns.foreverLoot[3402] or {}; ns.foreverLoot[3402][3823]={1,6,1}
link(3402,3823)
ns.foreverLoot[248703]=ns.foreverLoot[248703] or {}; ns.foreverLoot[248703][3823]={1,6,1}
link(248703,3823)
add(3921,"Ursa Crin-de-Chardon",23,24,0,{[1440]={38.11,30.53,39.88,31.86,39.98,32.73,40.34,34.11,41.1,32.71,41.46,34.91,42.05,33.9}})
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][3921]={1,24,1}
link(1205,3921)
ns.foreverLoot[1478]=ns.foreverLoot[1478] or {}; ns.foreverLoot[1478][3921]={1,24,1}
link(1478,3921)
ns.foreverLoot[1818]=ns.foreverLoot[1818] or {}; ns.foreverLoot[1818][3921]={1,24,1}
link(1818,3921)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][3921]={5,24,6}
link(2592,3921)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][3921]={1,24,1}
link(4306,3921)
ns.foreverLoot[4538]=ns.foreverLoot[4538] or {}; ns.foreverLoot[4538][3921]={3,24,3}
link(4538,3921)
add(3922,"Totémique Crin-de-Chardon",23,24,0,{[1440]={38.16,30.52,39.44,30.87,39.88,32.71,40.29,33.96,41.11,32.64,41.47,34.89}})
ns.foreverLoot[929]=ns.foreverLoot[929] or {}; ns.foreverLoot[929][3922]={1,15,1}
link(929,3922)
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][3922]={1,15,1}
link(1205,3922)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][3922]={5,15,8}
link(2592,3922)
ns.foreverLoot[3199]=ns.foreverLoot[3199] or {}; ns.foreverLoot[3199][3922]={1,15,1}
link(3199,3922)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][3922]={1,15,1}
link(4306,3922)
ns.foreverLoot[9766]=ns.foreverLoot[9766] or {}; ns.foreverLoot[9766][3922]={1,15,1}
link(9766,3922)
ns.foreverLoot[14374]=ns.foreverLoot[14374] or {}; ns.foreverLoot[14374][3922]={1,15,1}
link(14374,3922)
ns.foreverLoot[15223]=ns.foreverLoot[15223] or {}; ns.foreverLoot[15223][3922]={1,15,1}
link(15223,3922)
add(3923,"Protecteur Crin-de-Chardon",23,24,0,{[1440]={39.91,31.77,40.47,34.12,41.46,34.91,42.05,33.9}})
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][3923]={1,5,1}
link(1205,3923)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][3923]={1,5,1}
link(2592,3923)
add(3924,"Chaman Crin-de-Chardon",23,24,0,{[1440]={31.01,44.4,31.46,45.66,32.52,42.25,33.68,38.51,35.56,32.72,36.7,35.7,37.25,34.17,38.39,36.11,39.83,31.93}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3924]={1,23,1}
link(2589,3924)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][3924]={2,23,4}
link(2592,3924)
ns.foreverLoot[3385]=ns.foreverLoot[3385] or {}; ns.foreverLoot[3385][3924]={1,23,1}
link(3385,3924)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][3924]={1,23,1}
link(4306,3924)
ns.foreverLoot[4538]=ns.foreverLoot[4538] or {}; ns.foreverLoot[4538][3924]={1,23,1}
link(4538,3924)
ns.foreverLoot[248704]=ns.foreverLoot[248704] or {}; ns.foreverLoot[248704][3924]={1,23,1}
link(248704,3924)
add(3925,"Thistlefur Avenger",23,24,0,{[1440]={30.98,44.4,31.31,39.43,32.52,42.25,33.46,38.64,36.44,33.32,37.28,35.29,37.72,34.04,39.87,31.97}})
ns.foreverLoot[929]=ns.foreverLoot[929] or {}; ns.foreverLoot[929][3925]={2,20,2}
link(929,3925)
ns.foreverLoot[1748]=ns.foreverLoot[1748] or {}; ns.foreverLoot[1748][3925]={1,20,1}
link(1748,3925)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][3925]={5,20,8}
link(2592,3925)
ns.foreverLoot[2765]=ns.foreverLoot[2765] or {}; ns.foreverLoot[2765][3925]={1,20,1}
link(2765,3925)
ns.foreverLoot[3012]=ns.foreverLoot[3012] or {}; ns.foreverLoot[3012][3925]={1,20,1}
link(3012,3925)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][3925]={1,20,1}
link(4306,3925)
ns.foreverLoot[4538]=ns.foreverLoot[4538] or {}; ns.foreverLoot[4538][3925]={1,20,1}
link(4538,3925)
ns.foreverLoot[15330]=ns.foreverLoot[15330] or {}; ns.foreverLoot[15330][3925]={1,20,1}
link(15330,3925)
ns.foreverLoot[211784]=ns.foreverLoot[211784] or {}; ns.foreverLoot[211784][3925]={1,20,1}
link(211784,3925)
add(3926,"Guide Crin-de-Chardon",23,24,0,{[1440]={34.46,35.02,37.26,32.88,37.76,34.05,38.49,36.45,39.85,31.95}})
ns.foreverLoot[929]=ns.foreverLoot[929] or {}; ns.foreverLoot[929][3926]={1,5,1}
link(929,3926)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][3926]={2,5,2}
link(2592,3926)
ns.foreverLoot[6044]=ns.foreverLoot[6044] or {}; ns.foreverLoot[6044][3926]={1,5,1}
link(6044,3926)
add(3928,"Rotting Slime",20,22,0,{[1440]={72.12,74.29,72.15,68.86,72.58,75.38}})
ns.foreverLoot[3669]=ns.foreverLoot[3669] or {}; ns.foreverLoot[3669][3928]={2,7,2}
link(3669,3928)
ns.foreverLoot[3670]=ns.foreverLoot[3670] or {}; ns.foreverLoot[3670][3928]={2,7,2}
link(3670,3928)
ns.foreverLoot[3674]=ns.foreverLoot[3674] or {}; ns.foreverLoot[3674][3928]={1,7,1}
link(3674,3928)
ns.foreverLoot[3676]=ns.foreverLoot[3676] or {}; ns.foreverLoot[3676][3928]={2,7,2}
link(3676,3928)
add(3944,"Wrathtail Priestess",20,20,0,{[1440]={9.58,27.73}})
ns.foreverLoot[954]=ns.foreverLoot[954] or {}; ns.foreverLoot[954][3944]={1,2,1}
link(954,3944)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][3944]={1,2,1}
link(17057,3944)
add(3984,"Nancy Vishas",33,33,1,{[1416]={31.38,34.0,32.15,32.7}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][3984]={1,2,2}
link(4306,3984)
add(3999,"Terrassier des Cisailles",21,22,0,{[1442]={72.2,61.7,72.5,60.7,72.5,62.8,72.9,58.2,73.3,61.7,73.7,59.3,73.8,60.6}})
ns.foreverLoot[929]=ns.foreverLoot[929] or {}; ns.foreverLoot[929][3999]={1,26,1}
link(929,3999)
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][3999]={1,26,1}
link(1205,3999)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][3999]={3,26,5}
link(2589,3999)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][3999]={6,26,10}
link(2592,3999)
ns.foreverLoot[4538]=ns.foreverLoot[4538] or {}; ns.foreverLoot[4538][3999]={1,26,1}
link(4538,3999)
ns.foreverLoot[248685]=ns.foreverLoot[248685] or {}; ns.foreverLoot[248685][3999]={1,26,1}
link(248685,3999)
add(4003,"Géomancien des Cisailles",20,21,0,{[1442]={73.7,60.1,73.8,59.1}})
ns.foreverLoot[1811]=ns.foreverLoot[1811] or {}; ns.foreverLoot[1811][4003]={1,10,1}
link(1811,4003)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4003]={3,10,4}
link(2592,4003)
ns.foreverLoot[9766]=ns.foreverLoot[9766] or {}; ns.foreverLoot[9766][4003]={1,10,1}
link(9766,4003)
ns.foreverLoot[14126]=ns.foreverLoot[14126] or {}; ns.foreverLoot[14126][4003]={1,10,1}
link(14126,4003)
ns.foreverLoot[248704]=ns.foreverLoot[248704] or {}; ns.foreverLoot[248704][4003]={1,10,1}
link(248704,4003)
ns.foreverLoot[249880]=ns.foreverLoot[249880] or {}; ns.foreverLoot[249880][4003]={1,10,1}
link(249880,4003)
add(4007,"Venimeux des mousses profondes",17,18,0,{[1442]={51.9,56.8,52.08,53.67,52.49,60.92,52.56,62.41,53.32,55.6,53.54,74.79,53.83,61.94}})
ns.foreverLoot[1081]=ns.foreverLoot[1081] or {}; ns.foreverLoot[1081][4007]={1,1,1}
link(1081,4007)
ns.foreverLoot[3174]=ns.foreverLoot[3174] or {}; ns.foreverLoot[3174][4007]={1,1,1}
link(3174,4007)
ns.foreverLoot[3931]=ns.foreverLoot[3931] or {}; ns.foreverLoot[3931][4007]={1,1,1}
link(3931,4007)
add(4022,"Harpie Rougefurie",23,24,0,{[1442]={32.9,59.1,33.6,64.3,37.01,49.2}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4022]={1,2,2}
link(2592,4022)
ns.foreverLoot[3770]=ns.foreverLoot[3770] or {}; ns.foreverLoot[3770][4022]={1,2,1}
link(3770,4022)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4022]={1,2,1}
link(4306,4022)
add(4024,"Tueuse Rougefurie",25,26,0,{[1442]={26.83,70.93}})
ns.foreverLoot[5116]=ns.foreverLoot[5116] or {}; ns.foreverLoot[5116][4024]={1,1,1}
link(5116,4024)
ns.foreverLoot[248686]=ns.foreverLoot[248686] or {}; ns.foreverLoot[248686][4024]={1,1,1}
link(248686,4024)
add(4026,"Imploratrice céleste Rougefurie",24,25,0,{[1442]={30.52,62.46,31.08,57.85,32.19,60.24}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4026]={1,3,2}
link(2592,4026)
ns.foreverLoot[2765]=ns.foreverLoot[2765] or {}; ns.foreverLoot[2765][4026]={1,3,1}
link(2765,4026)
ns.foreverLoot[3770]=ns.foreverLoot[3770] or {}; ns.foreverLoot[3770][4026]={1,3,1}
link(3770,4026)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4026]={1,3,1}
link(4306,4026)
add(4027,"Sorcière des tempêtes Rougefurie",26,27,0,{[1442]={26.3,68.01,27.05,69.09,27.4,70.16}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][4027]={1,5,1}
link(2589,4027)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4027]={1,5,2}
link(2592,4027)
ns.foreverLoot[17056]=ns.foreverLoot[17056] or {}; ns.foreverLoot[17056][4027]={1,5,1}
link(17056,4027)
ns.foreverLoot[248707]=ns.foreverLoot[248707] or {}; ns.foreverLoot[248707][4027]={1,5,1}
link(248707,4027)
add(4036,"Rogue Flame Spirit",23,24,0,{[1442]={33.6,65.3,36.64,48.65,44.18,39.87,45.47,44.98}})
ns.foreverLoot[1210]=ns.foreverLoot[1210] or {}; ns.foreverLoot[1210][4036]={1,2,1}
link(1210,4036)
ns.foreverLoot[3857]=ns.foreverLoot[3857] or {}; ns.foreverLoot[3857][4036]={1,2,1}
link(3857,4036)
add(4093,"Galak Wrangler",25,26,0,{[1441]={40.71,36.83,41.1,38.9,42.3,40.5,43.4,40.3,43.6,39.2,44.4,36.5,44.5,41.5,45.7,41.1,45.9,42.5,48.8,41.5}})
ns.foreverLoot[929]=ns.foreverLoot[929] or {}; ns.foreverLoot[929][4093]={1,11,1}
link(929,4093)
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][4093]={1,11,1}
link(1205,4093)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4093]={2,11,2}
link(2592,4093)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4093]={3,11,4}
link(4306,4093)
add(4094,"Galak Scout",24,25,0,{[1441]={41.0,36.3,41.5,38.2,44.3,40.78,44.4,35.85,45.6,44.0,49.09,41.32}})
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][4094]={1,12,1}
link(1205,4094)
ns.foreverLoot[1777]=ns.foreverLoot[1777] or {}; ns.foreverLoot[1777][4094]={1,12,1}
link(1777,4094)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4094]={4,12,5}
link(2592,4094)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4094]={2,12,3}
link(4306,4094)
ns.foreverLoot[14179]=ns.foreverLoot[14179] or {}; ns.foreverLoot[14179][4094]={1,12,1}
link(14179,4094)
ns.foreverLoot[15500]=ns.foreverLoot[15500] or {}; ns.foreverLoot[15500][4094]={1,12,1}
link(15500,4094)
add(4095,"Galak Mauler",27,28,0,{[1441]={16.2,22.7,20.7,22.5,22.4,25.7,22.46,23.84,44.2,34.9,44.4,33.8,44.45,32.7,44.5,36.0}})
ns.foreverLoot[1825]=ns.foreverLoot[1825] or {}; ns.foreverLoot[1825][4095]={1,5,1}
link(1825,4095)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4095]={1,5,1}
link(4306,4095)
add(4096,"Galak Windchaser",24,25,0,{[1441]={41.0,36.2,41.0,41.0,41.3,37.2,42.7,35.7,42.7,37.2,43.0,40.5,44.2,35.5,44.35,36.55,45.1,42.1,45.39,39.93,45.7,41.1,46.88,40.85,48.2,42.8}})
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][4096]={2,17,2}
link(1205,4096)
ns.foreverLoot[1206]=ns.foreverLoot[1206] or {}; ns.foreverLoot[1206][4096]={1,17,1}
link(1206,4096)
ns.foreverLoot[1818]=ns.foreverLoot[1818] or {}; ns.foreverLoot[1818][4096]={1,17,1}
link(1818,4096)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4096]={1,17,1}
link(2592,4096)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4096]={4,17,7}
link(4306,4096)
add(4097,"Galak Stormer",26,27,0,{[1441]={17.05,22.3,22.66,24.26,44.3,34.0,44.45,32.8}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4097]={1,10,1}
link(2592,4097)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4097]={3,10,5}
link(4306,4097)
add(4099,"Galak Marauder",26,27,0,{[1441]={17.1,22.4,22.3,24.6,44.1,35.4,44.35,32.65,44.45,33.85}})
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][4099]={1,10,1}
link(1205,4099)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4099]={3,10,4}
link(2592,4099)
ns.foreverLoot[3770]=ns.foreverLoot[3770] or {}; ns.foreverLoot[3770][4099]={1,10,1}
link(3770,4099)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4099]={5,10,7}
link(4306,4099)
add(4100,"Harpie hurlante",28,29,0,{[1441]={25.99,55.05,26.2,46.5,26.51,53.3,26.7,56.01,26.9,47.9,27.2,54.3,27.92,50.77,29.13,50.74}})
ns.foreverLoot[1808]=ns.foreverLoot[1808] or {}; ns.foreverLoot[1808][4100]={1,10,1}
link(1808,4100)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4100]={1,10,1}
link(2592,4100)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4100]={2,10,2}
link(4306,4100)
ns.foreverLoot[5635]=ns.foreverLoot[5635] or {}; ns.foreverLoot[5635][4100]={1,10,1}
link(5635,4100)
ns.foreverLoot[17056]=ns.foreverLoot[17056] or {}; ns.foreverLoot[17056][4100]={3,10,3}
link(17056,4100)
ns.foreverLoot[248687]=ns.foreverLoot[248687] or {}; ns.foreverLoot[248687][4100]={1,10,1}
link(248687,4100)
add(4101,"Screeching Roguefeather",29,30,0,{[1441]={26.1,54.8,26.15,52.56,26.24,55.93,26.96,53.96,27.0,52.3}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4101]={1,9,1}
link(2592,4101)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4101]={5,9,7}
link(4306,4101)
ns.foreverLoot[5635]=ns.foreverLoot[5635] or {}; ns.foreverLoot[5635][4101]={1,9,1}
link(5635,4101)
ns.foreverLoot[5636]=ns.foreverLoot[5636] or {}; ns.foreverLoot[5636][4101]={1,9,1}
link(5636,4101)
ns.foreverLoot[17056]=ns.foreverLoot[17056] or {}; ns.foreverLoot[17056][4101]={1,9,1}
link(17056,4101)
add(4104,"Imploratrice céleste hurlante",30,30,0,{[1441]={26.38,55.95,26.51,53.31,26.85,52.17}})
ns.foreverLoot[1828]=ns.foreverLoot[1828] or {}; ns.foreverLoot[1828][4104]={1,5,1}
link(1828,4104)
ns.foreverLoot[3770]=ns.foreverLoot[3770] or {}; ns.foreverLoot[3770][4104]={1,5,1}
link(3770,4104)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4104]={2,5,2}
link(4306,4104)
ns.foreverLoot[5635]=ns.foreverLoot[5635] or {}; ns.foreverLoot[5635][4104]={1,5,1}
link(5635,4104)
ns.foreverLoot[17056]=ns.foreverLoot[17056] or {}; ns.foreverLoot[17056][4104]={2,5,2}
link(17056,4104)
add(4107,"Wyverne de Haut-perchoir",28,29,0,{[1441]={9.3,35.3,10.8,31.6,11.3,37.0,11.6,36.0}})
ns.foreverLoot[5136]=ns.foreverLoot[5136] or {}; ns.foreverLoot[5136][4107]={2,3,2}
link(5136,4107)
ns.foreverLoot[5137]=ns.foreverLoot[5137] or {}; ns.foreverLoot[5137][4107]={1,3,1}
link(5137,4107)
add(4109,"Concubine de Haut-perchoir",28,29,0,{[1441]={10.3,33.7,10.6,31.9,11.1,36.6,12.0,33.6,12.6,36.6,12.8,37.6}})
ns.foreverLoot[5136]=ns.foreverLoot[5136] or {}; ns.foreverLoot[5136][4109]={3,5,3}
link(5136,4109)
ns.foreverLoot[5137]=ns.foreverLoot[5137] or {}; ns.foreverLoot[5137][4109]={2,5,2}
link(5137,4109)
add(4114,"Gravelsnout Forager",27,28,0,{[1441]={24.4,35.5,35.33,49.97}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4114]={1,2,2}
link(4306,4114)
add(4117,"Cloud Serpent",25,26,0,{[1441]={37.25,29.74}})
ns.foreverLoot[17056]=ns.foreverLoot[17056] or {}; ns.foreverLoot[17056][4117]={1,1,1}
link(17056,4117)
add(4118,"Venomous Cloud Serpent",26,28,0,{[1441]={37.18,50.18,37.5,55.9}})
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][4118]={1,1,1}
add(4119,"Elder Cloud Serpent",27,29,0,{[1441]={17.48,36.8,18.59,34.09,19.4,38.7,51.71,44.0,55.92,46.65}})
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][4119]={3,3,3}
ns.foreverLoot[6826]=ns.foreverLoot[6826] or {}; ns.foreverLoot[6826][4119]={3,3,3}
link(6826,4119)
ns.foreverLoot[17056]=ns.foreverLoot[17056] or {}; ns.foreverLoot[17056][4119]={1,3,1}
link(17056,4119)
add(4124,"Needles Cougar",27,28,0,{[1441]={15.4,16.6,17.52,28.24,18.39,34.72,19.8,38.4,21.9,34.4,25.7,38.5,29.5,51.2,35.4,54.7,37.22,50.16,50.78,44.95}})
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][4124]={3,4,3}
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][4124]={1,4,1}
ns.foreverLoot[5136]=ns.foreverLoot[5136] or {}; ns.foreverLoot[5136][4124]={2,7,2}
link(5136,4124)
ns.foreverLoot[5137]=ns.foreverLoot[5137] or {}; ns.foreverLoot[5137][4124]={3,7,3}
link(5137,4124)
ns.foreverLoot[5635]=ns.foreverLoot[5635] or {}; ns.foreverLoot[5635][4124]={2,7,2}
link(5635,4124)
add(4126,"Crag Stalker",25,26,0,{[1441]={33.0,25.0,33.09,31.06,33.1,34.6,34.7,29.4,40.85,48.75,49.6,46.75}})
ns.foreverLoot[5137]=ns.foreverLoot[5137] or {}; ns.foreverLoot[5137][4126]={1,1,1}
link(5137,4126)
add(4127,"Hecklefang Hyena",15,16,0,{[1413]={42.47,21.69,42.85,19.61,45.71,43.28,47.21,41.68,54.19,42.6,54.4,40.88,55.06,39.55,55.28,45.22,56.44,39.05,57.79,41.16,61.6,8.5,63.73,5.19}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][4127]={4,6,6}
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][4127]={2,6,2}
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][4127]={2,4,2}
link(3299,4127)
ns.foreverLoot[3301]=ns.foreverLoot[3301] or {}; ns.foreverLoot[3301][4127]={1,4,1}
link(3301,4127)
ns.foreverLoot[15268]=ns.foreverLoot[15268] or {}; ns.foreverLoot[15268][4127]={1,4,1}
link(15268,4127)
add(4128,"Hecklefang Stalker",22,23,0,{[1413]={44.27,77.04,45.5,83.2,46.7,80.3,46.8,72.42}})
ns.foreverLoot[15313]=ns.foreverLoot[15313] or {}; ns.foreverLoot[15313][4128]={1,1,1}
link(15313,4128)
add(4140,"Scorpid Reaver",31,32,0,{[1441]={75.52,70.37}})
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][4140]={1,2,1}
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][4140]={1,2,1}
add(4143,"Sparkleshell Snapper",34,35,0,{[1441]={77.29,69.37}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][4143]={1,1,1}
add(4147,"Saltstone Basilisk",30,31,0,{[1441]={69.5,60.9,78.14,62.2,78.47,65.9,78.95,63.8,79.07,60.58,79.47,62.28}})
ns.foreverLoot[1701]=ns.foreverLoot[1701] or {}; ns.foreverLoot[1701][4147]={6,7,6}
link(1701,4147)
ns.foreverLoot[1702]=ns.foreverLoot[1702] or {}; ns.foreverLoot[1702][4147]={1,7,1}
link(1702,4147)
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][4147]={7,12,7}
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][4147]={5,12,5}
ns.foreverLoot[11384]=ns.foreverLoot[11384] or {}; ns.foreverLoot[11384][4147]={2,7,2}
link(11384,4147)
ns.foreverLoot[11385]=ns.foreverLoot[11385] or {}; ns.foreverLoot[11385][4147]={2,7,2}
link(11385,4147)
add(4150,"Saltstone Gazer",34,35,0,{[1441]={77.49,89.68,78.18,85.54,79.37,84.94}})
ns.foreverLoot[1702]=ns.foreverLoot[1702] or {}; ns.foreverLoot[1702][4150]={2,3,2}
link(1702,4150)
ns.foreverLoot[4093]=ns.foreverLoot[4093] or {}; ns.foreverLoot[4093][4150]={1,3,1}
link(4093,4150)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][4150]={5,6,5}
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][4150]={1,6,3}
add(4151,"Saltstone Crystalhide",32,33,0,{[1441]={75.45,69.14,76.13,70.98,77.05,74.23,77.19,65.07,77.5,88.67,78.72,69.95,79.05,68.65,79.57,62.88,79.63,59.53,80.62,64.62}})
ns.foreverLoot[1701]=ns.foreverLoot[1701] or {}; ns.foreverLoot[1701][4151]={2,5,2}
link(1701,4151)
ns.foreverLoot[1702]=ns.foreverLoot[1702] or {}; ns.foreverLoot[1702][4151]={2,5,2}
link(1702,4151)
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][4151]={7,15,7}
ns.foreverLoot[4093]=ns.foreverLoot[4093] or {}; ns.foreverLoot[4093][4151]={4,5,4}
link(4093,4151)
ns.foreverSkinning[4232]=ns.foreverSkinning[4232] or {}; ns.foreverSkinning[4232][4151]={2,15,2}
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][4151]={6,15,6}
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][4151]={1,5,1}
link(5637,4151)
add(4248,"Pesterhide Hyena",26,27,0,{[1441]={21.7,41.6,24.85,28.96,26.2,40.0,26.7,29.1,33.1,52.1,34.6,54.0,36.2,31.7,37.25,50.14}})
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][4248]={1,1,1}
ns.foreverLoot[3402]=ns.foreverLoot[3402] or {}; ns.foreverLoot[3402][4248]={3,3,3}
link(3402,4248)
add(4249,"Pesterhide Snarler",28,29,0,{[1441]={11.65,24.45,15.84,30.71,16.6,22.5,16.9,35.6,18.1,37.1}})
ns.foreverLoot[3402]=ns.foreverLoot[3402] or {}; ns.foreverLoot[3402][4249]={1,1,1}
link(3402,4249)
ns.foreverLoot[5635]=ns.foreverLoot[5635] or {}; ns.foreverLoot[5635][4249]={1,1,1}
link(5635,4249)
add(4260,"Venture Co. Shredder",37,37,0,{[1434]={44.04,21.69,44.12,19.92,45.04,24.31,45.1,21.6,45.27,18.13,46.22,22.82,46.51,18.99}})
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][4260]={1,9,1}
link(3771,4260)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4260]={3,9,8}
link(4306,4260)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][4260]={1,9,1}
link(4338,4260)
ns.foreverLoot[4382]=ns.foreverLoot[4382] or {}; ns.foreverLoot[4382][4260]={1,9,1}
link(4382,4260)
ns.foreverLoot[6418]=ns.foreverLoot[6418] or {}; ns.foreverLoot[6418][4260]={1,9,1}
link(6418,4260)
add(4280,"Sauveuse écarlate",29,30,1,{[1420]={82.92,34.21}})
ns.foreverLoot[1828]=ns.foreverLoot[1828] or {}; ns.foreverLoot[1828][4280]={1,1,1}
link(1828,4280)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4280]={1,1,4}
link(2592,4280)
add(4281,"Eclaireuse écarlate",29,30,1,{[1420]={82.41,36.98,82.81,34.2,84.3,32.2}})
ns.foreverLoot[3210]=ns.foreverLoot[3210] or {}; ns.foreverLoot[3210][4281]={1,4,1}
link(3210,4281)
ns.foreverLoot[9829]=ns.foreverLoot[9829] or {}; ns.foreverLoot[9829][4281]={1,4,1}
link(9829,4281)
ns.foreverLoot[262888]=ns.foreverLoot[262888] or {}; ns.foreverLoot[262888][4281]={1,4,1}
link(262888,4281)
add(4283,"Sentinelle écarlate",30,31,1,{[1420]={83.95,32.07,84.9,30.61,85.36,31.71}})
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][4283]={1,7,1}
link(1710,4283)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4283]={1,7,3}
link(2592,4283)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4283]={1,7,1}
link(4306,4283)
ns.foreverLoot[9824]=ns.foreverLoot[9824] or {}; ns.foreverLoot[9824][4283]={1,7,1}
link(9824,4283)
add(4316,"Kolkar Packhound",13,13,0,{[1413]={53.0,45.2,53.4,40.45,53.48,42.55,54.05,41.06,54.71,39.8,56.2,45.8,56.28,41.49}})
ns.foreverLoot[1210]=ns.foreverLoot[1210] or {}; ns.foreverLoot[1210][4316]={1,6,1}
link(1210,4316)
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][4316]={5,6,9}
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][4316]={1,6,1}
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][4316]={3,6,3}
link(3299,4316)
ns.foreverLoot[3300]=ns.foreverLoot[3300] or {}; ns.foreverLoot[3300][4316]={2,6,2}
link(3300,4316)
add(4323,"Searing Hatchling",41,42,0,{[1445]={39.21,74.11,40.32,73.55,40.49,71.35,41.19,74.4,42.18,76.3,42.69,66.49,44.94,67.47,45.26,68.51,46.08,77.31,48.7,78.63}})
ns.foreverLoot[4402]=ns.foreverLoot[4402] or {}; ns.foreverLoot[4402][4323]={1,7,1}
link(4402,4323)
ns.foreverLoot[6444]=ns.foreverLoot[6444] or {}; ns.foreverLoot[6444][4323]={1,7,1}
link(6444,4323)
ns.foreverLoot[213544]=ns.foreverLoot[213544] or {}; ns.foreverLoot[213544][4323]={1,7,1}
link(213544,4323)
add(4324,"Searing Whelp",42,43,0,{[1445]={38.14,74.71,40.89,72.71,41.63,74.1,42.25,65.64,43.11,69.44,43.26,77.33,43.49,64.84,44.69,78.94,44.91,64.53,46.26,67.66,46.68,66.41}})
ns.foreverLoot[4402]=ns.foreverLoot[4402] or {}; ns.foreverLoot[4402][4324]={1,5,1}
link(4402,4324)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][4324]={1,5,1}
link(8146,4324)
add(4329,"Firemane Scout",41,42,0,{[1445]={38.26,66.79,38.73,65.63,42.65,76.24,43.66,69.7,44.4,66.19,45.52,65.12,48.5,76.57}})
ns.foreverLoot[4419]=ns.foreverLoot[4419] or {}; ns.foreverLoot[4419][4329]={1,2,1}
link(4419,4329)
add(4331,"Firemane Ash Tail",42,43,0,{[1445]={38.83,65.95,39.23,64.91,40.89,72.71,42.65,76.24,42.67,65.69,44.07,69.16,44.64,67.29,48.49,76.51,48.96,70.2}})
ns.foreverLoot[4006]=ns.foreverLoot[4006] or {}; ns.foreverLoot[4006][4331]={1,3,1}
link(4006,4331)
add(4360,"Mirefin Warrior",37,38,0,{[1445]={57.0,10.44,58.21,9.75,58.84,10.86}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][4360]={1,10,1}
link(1708,4360)
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][4360]={2,10,2}
link(1710,4360)
ns.foreverLoot[5785]=ns.foreverLoot[5785] or {}; ns.foreverLoot[5785][4360]={1,10,1}
link(5785,4360)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][4360]={5,10,5}
link(17057,4360)
ns.foreverLoot[17058]=ns.foreverLoot[17058] or {}; ns.foreverLoot[17058][4360]={3,10,3}
link(17058,4360)
ns.foreverLoot[262889]=ns.foreverLoot[262889] or {}; ns.foreverLoot[262889][4360]={1,10,1}
link(262889,4360)
add(4363,"Mirefin Oracle",37,38,0,{[1445]={57.51,10.11,59.73,8.37}})
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][4363]={1,5,1}
link(17057,4363)
ns.foreverLoot[17058]=ns.foreverLoot[17058] or {}; ns.foreverLoot[17058][4363]={3,5,3}
link(17058,4363)
add(4364,"Guerrier Strashaz",59,60,1,{[1445]={75.43,13.08,75.71,22.09,76.11,18.73,76.57,20.67}})
ns.foreverLoot[14508]=ns.foreverLoot[14508] or {}; ns.foreverLoot[14508][4364]={1,1,1}
link(14508,4364)
add(4366,"Garde-serpent Strashaz",59,61,1,{[1445]={76.47,17.41,76.59,19.47,76.74,21.66,76.89,18.45}})
ns.foreverLoot[13444]=ns.foreverLoot[13444] or {}; ns.foreverLoot[13444][4366]={1,1,1}
link(13444,4366)
add(4370,"Sorcière de Strashaz",60,61,1,{[1445]={74.64,18.05,76.43,22.27,76.5,17.52,76.82,19.33}})
ns.foreverLoot[15674]=ns.foreverLoot[15674] or {}; ns.foreverLoot[15674][4370]={1,1,1}
link(15674,4370)
add(4371,"Sirène Strashaz",59,60,1,{[1445]={75.44,13.7,75.51,21.77,76.58,18.17,76.79,17.1,76.86,20.99}})
ns.foreverLoot[14322]=ns.foreverLoot[14322] or {}; ns.foreverLoot[14322][4371]={1,1,1}
link(14322,4371)
add(4390,"Elder Murk Thresher",43,45,0,{[1445]={67.48,17.75,70.66,24.62}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][4390]={1,1,1}
add(4457,"Murkgill Forager",35,36,0,{[1434]={34.17,21.9}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][4457]={1,3,1}
link(1708,4457)
ns.foreverLoot[5785]=ns.foreverLoot[5785] or {}; ns.foreverLoot[5785][4457]={1,3,1}
link(5785,4457)
add(4458,"Murkgill Hunter",35,36,0,{[1434]={34.9,22.58,35.6,20.0}})
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][4458]={1,1,1}
link(17057,4458)
add(4461,"Murkgill Warrior",35,36,0,{[1434]={34.26,22.48,34.86,21.86}})
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][4461]={1,1,1}
link(17057,4461)
add(4465,"Vilebranch Warrior",45,46,1,{[1425]={65.82,69.35,66.09,67.85,66.13,67.02,66.72,62.45,67.4,67.62,67.41,66.59,68.32,68.89}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][4465]={2,9,2}
link(1520,4465)
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][4465]={1,9,1}
link(1645,4465)
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][4465]={1,9,1}
link(3928,4465)
ns.foreverLoot[4021]=ns.foreverLoot[4021] or {}; ns.foreverLoot[4021][4465]={1,9,1}
link(4021,4465)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][4465]={2,9,5}
link(4338,4465)
ns.foreverLoot[8152]=ns.foreverLoot[8152] or {}; ns.foreverLoot[8152][4465]={2,9,2}
link(8152,4465)
ns.foreverLoot[9259]=ns.foreverLoot[9259] or {}; ns.foreverLoot[9259][4465]={1,9,1}
link(9259,4465)
ns.foreverLoot[213547]=ns.foreverLoot[213547] or {}; ns.foreverLoot[213547][4465]={1,9,1}
link(213547,4465)
add(4466,"Vilebranch Scalper",46,47,0,{[1425]={42.84,60.91,45.25,66.75,45.71,65.32,45.92,63.85,45.96,68.34,46.81,64.25,49.62,65.15,49.83,63.15,50.08,66.45,52.06,39.5,53.18,38.82,53.42,40.14,66.88,45.23,67.96,42.27,70.29,47.52,71.81,49.06}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][4466]={7,25,7}
link(1520,4466)
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][4466]={2,25,2}
link(1645,4466)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][4466]={8,25,19}
link(4338,4466)
ns.foreverLoot[4425]=ns.foreverLoot[4425] or {}; ns.foreverLoot[4425][4466]={1,25,1}
link(4425,4466)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][4466]={2,25,2}
link(4599,4466)
ns.foreverLoot[8151]=ns.foreverLoot[8151] or {}; ns.foreverLoot[8151][4466]={6,25,6}
link(8151,4466)
ns.foreverLoot[8153]=ns.foreverLoot[8153] or {}; ns.foreverLoot[8153][4466]={4,25,7}
link(8153,4466)
ns.foreverLoot[9259]=ns.foreverLoot[9259] or {}; ns.foreverLoot[9259][4466]={7,25,7}
link(9259,4466)
ns.foreverLoot[248695]=ns.foreverLoot[248695] or {}; ns.foreverLoot[248695][4466]={1,25,1}
link(248695,4466)
add(4467,"Vilebranch Soothsayer",46,47,0,{[1425]={44.54,65.59,45.39,66.76,46.14,68.36,47.06,63.31,47.08,67.53,47.7,65.97,48.24,67.5,48.79,69.0,48.89,63.76,53.08,39.01,66.1,44.69,71.27,48.22}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][4467]={2,19,2}
link(1520,4467)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][4467]={5,19,11}
link(4338,4467)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][4467]={1,19,1}
link(6149,4467)
ns.foreverLoot[8151]=ns.foreverLoot[8151] or {}; ns.foreverLoot[8151][4467]={2,19,2}
link(8151,4467)
ns.foreverLoot[8153]=ns.foreverLoot[8153] or {}; ns.foreverLoot[8153][4467]={1,19,1}
link(8153,4467)
ns.foreverLoot[9259]=ns.foreverLoot[9259] or {}; ns.foreverLoot[9259][4467]={5,19,5}
link(9259,4467)
ns.foreverLoot[15235]=ns.foreverLoot[15235] or {}; ns.foreverLoot[15235][4467]={1,19,1}
link(15235,4467)
add(4468,"Jade Sludge",47,48,1,{[1425]={60.36,72.43,61.61,74.35,62.03,75.4}})
ns.foreverLoot[20763]=ns.foreverLoot[20763] or {}; ns.foreverLoot[20763][4468]={1,1,1}
link(20763,4468)
add(4474,"Cadavre pourrissant",53,54,0,{[1422]={46.25,48.09,47.27,50.05,47.34,51.08}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][4474]={4,9,6}
link(14047,4474)
add(4475,"Blighted Zombie",52,53,0,{[1422]={45.37,57.22,46.98,49.82,48.64,49.66}})
ns.foreverLoot[6530]=ns.foreverLoot[6530] or {}; ns.foreverLoot[6530][4475]={1,5,1}
link(6530,4475)
ns.foreverLoot[7972]=ns.foreverLoot[7972] or {}; ns.foreverLoot[7972][4475]={1,5,1}
link(7972,4475)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][4475]={1,5,1}
link(14047,4475)
add(4479,"Fardel Dabyrie",33,33,0,{[1417]={56.0,36.8,56.2,37.8}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4479]={1,1,2}
link(4306,4479)
add(4481,"Marcel Dabyrie",34,34,0,{[1417]={54.3,37.9}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4481]={1,1,2}
link(4306,4481)
add(4490,"Grenka Hurlesang",31,31,0,{[1441]={26.23,56.29}})
ns.foreverLoot[5635]=ns.foreverLoot[5635] or {}; ns.foreverLoot[5635][4490]={1,1,1}
link(5635,4490)
add(4499,"Rok'Alim le Marteleur",30,30,1,{[1441]={13.99,27.54}})
ns.foreverLoot[4784]=ns.foreverLoot[4784] or {}; ns.foreverLoot[4784][4499]={1,1,1}
link(4784,4499)
ns.foreverLoot[5741]=ns.foreverLoot[5741] or {}; ns.foreverLoot[5741][4499]={1,1,1}
link(5741,4499)
add(4505,"Bloodsail Deckhand",43,44,0,{[1434]={29.63,89.38,30.67,90.36,33.55,88.12}})
ns.foreverLoot[3943]=ns.foreverLoot[3943] or {}; ns.foreverLoot[3943][4505]={1,11,1}
link(3943,4505)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4505]={2,11,4}
link(4306,4505)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][4505]={3,11,5}
link(4338,4505)
ns.foreverLoot[8749]=ns.foreverLoot[8749] or {}; ns.foreverLoot[8749][4505]={1,11,1}
link(8749,4505)
ns.foreverLoot[9260]=ns.foreverLoot[9260] or {}; ns.foreverLoot[9260][4505]={1,11,1}
link(9260,4505)
add(4506,"Bloodsail Swabby",43,44,0,{[1434]={29.48,89.28,30.65,90.01,33.91,87.39}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][4506]={1,7,1}
link(4338,4506)
ns.foreverLoot[9260]=ns.foreverLoot[9260] or {}; ns.foreverLoot[9260][4506]={1,7,1}
link(9260,4506)
ns.foreverLoot[10318]=ns.foreverLoot[10318] or {}; ns.foreverLoot[10318][4506]={1,7,1}
link(10318,4506)
add(4633,"Eclaireur kolkar",30,31,0,{[1443]={70.2,50.1}})
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][4633]={1,2,1}
link(3771,4633)
ns.foreverLoot[3781]=ns.foreverLoot[3781] or {}; ns.foreverLoot[3781][4633]={1,2,1}
link(3781,4633)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4633]={1,2,2}
link(4306,4633)
ns.foreverLoot[254432]=ns.foreverLoot[254432] or {}; ns.foreverLoot[254432][4633]={1,2,1}
link(254432,4633)
add(4634,"Marteleur kolkar",31,32,0,{[1443]={72.3,42.1,72.71,44.44,73.2,43.5,73.3,45.6,73.5,49.6,73.55,47.05,73.8,44.6}})
ns.foreverLoot[3385]=ns.foreverLoot[3385] or {}; ns.foreverLoot[3385][4634]={1,10,1}
link(3385,4634)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][4634]={1,10,1}
link(3771,4634)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4634]={5,10,7}
link(4306,4634)
ns.foreverLoot[8746]=ns.foreverLoot[8746] or {}; ns.foreverLoot[8746][4634]={1,10,1}
link(8746,4634)
ns.foreverLoot[213544]=ns.foreverLoot[213544] or {}; ns.foreverLoot[213544][4634]={1,10,1}
link(213544,4634)
ns.foreverLoot[254432]=ns.foreverLoot[254432] or {}; ns.foreverLoot[254432][4634]={1,10,1}
link(254432,4634)
add(4635,"Chasse-vent kolkar",31,32,0,{[1443]={70.8,42.3,72.2,42.1,73.1,44.4,73.6,46.8,73.75,43.3,74.5,45.9}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4635]={3,9,5}
link(2592,4635)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][4635]={2,9,2}
link(3771,4635)
ns.foreverLoot[3814]=ns.foreverLoot[3814] or {}; ns.foreverLoot[3814][4635]={1,9,1}
link(3814,4635)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4635]={1,9,1}
link(4306,4635)
ns.foreverLoot[254432]=ns.foreverLoot[254432] or {}; ns.foreverLoot[254432][4635]={3,9,3}
link(254432,4635)
add(4636,"Seigneur de guerre kolkar",32,33,0,{[1443]={72.3,42.1,73.15,47.45,73.2,43.6,73.8,45.2,73.9,49.5}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4636]={1,10,3}
link(2592,4636)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4636]={1,10,2}
link(4306,4636)
ns.foreverLoot[254432]=ns.foreverLoot[254432] or {}; ns.foreverLoot[254432][4636]={1,10,1}
link(254432,4636)
add(4637,"Destructeur kolkar",32,33,0,{[1443]={73.2,42.2,73.5,49.9,74.1,49.9}})
ns.foreverLoot[2290]=ns.foreverLoot[2290] or {}; ns.foreverLoot[2290][4637]={1,7,1}
link(2290,4637)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][4637]={1,7,1}
link(3771,4637)
ns.foreverLoot[3784]=ns.foreverLoot[3784] or {}; ns.foreverLoot[3784][4637]={1,7,1}
link(3784,4637)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4637]={1,7,2}
link(4306,4637)
ns.foreverLoot[254432]=ns.foreverLoot[254432] or {}; ns.foreverLoot[254432][4637]={1,7,1}
link(254432,4637)
add(4646,"Gelkis Outrunner",32,33,0,{[1443]={34.6,86.0,34.77,82.93,34.87,80.19,35.0,84.8,35.5,83.4,37.78,82.09,40.0,83.3,40.2,85.0}})
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][4646]={1,8,1}
link(3771,4646)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4646]={2,8,3}
link(4306,4646)
ns.foreverLoot[254432]=ns.foreverLoot[254432] or {}; ns.foreverLoot[254432][4646]={2,8,2}
link(254432,4646)
add(4647,"Gelkis Scout",32,33,0,{[1443]={34.8,80.7,35.48,83.49,36.45,82.7,36.77,80.45,39.73,83.38}})
ns.foreverLoot[254432]=ns.foreverLoot[254432] or {}; ns.foreverLoot[254432][4647]={4,5,4}
link(254432,4647)
add(4648,"Gelkis Stamper",33,34,0,{[1443]={34.54,80.13,35.3,82.65,35.3,83.9,36.8,81.7,40.2,84.5,40.6,85.6}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][4648]={1,10,1}
link(1708,4648)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4648]={1,10,2}
link(2592,4648)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4648]={2,10,4}
link(4306,4648)
ns.foreverLoot[254432]=ns.foreverLoot[254432] or {}; ns.foreverLoot[254432][4648]={6,10,6}
link(254432,4648)
add(4649,"Gelkis Windchaser",33,34,0,{[1443]={34.2,80.0,34.5,82.1,34.6,85.6,35.08,88.92,35.4,83.2,35.56,82.05,37.35,82.25,38.7,82.3,40.3,83.32}})
ns.foreverLoot[2289]=ns.foreverLoot[2289] or {}; ns.foreverLoot[2289][4649]={1,7,1}
link(2289,4649)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4649]={1,7,3}
link(2592,4649)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][4649]={1,7,1}
link(3771,4649)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4649]={2,7,2}
link(4306,4649)
ns.foreverLoot[254432]=ns.foreverLoot[254432] or {}; ns.foreverLoot[254432][4649]={2,7,2}
link(254432,4649)
add(4651,"Gelkis Earthcaller",34,35,0,{[1443]={35.1,82.7,36.51,81.38,36.53,82.22}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4651]={2,4,4}
link(4306,4651)
ns.foreverLoot[254432]=ns.foreverLoot[254432] or {}; ns.foreverLoot[254432][4651]={2,4,2}
link(254432,4651)
add(4654,"Maraudine Scout",37,38,0,{[1443]={29.89,66.64,29.99,62.34,31.57,61.26,33.68,53.83,34.39,56.37,35.92,61.37,37.36,61.08}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4654]={2,5,2}
link(4306,4654)
ns.foreverLoot[254432]=ns.foreverLoot[254432] or {}; ns.foreverLoot[254432][4654]={1,5,1}
link(254432,4654)
add(4655,"Maraudine Wrangler",37,38,0,{[1443]={29.15,60.69,30.08,66.35,30.12,61.72,30.16,69.11,30.61,65.25,33.01,65.75,33.88,54.42,34.21,56.25,34.59,57.29,35.43,61.26,35.83,58.67,36.47,59.97,40.22,60.95}})
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][4655]={1,5,1}
link(3771,4655)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4655]={2,5,6}
link(4306,4655)
ns.foreverLoot[254432]=ns.foreverLoot[254432] or {}; ns.foreverLoot[254432][4655]={1,5,1}
link(254432,4655)
add(4663,"Burning Blade Augur",30,31,0,{[1443]={55.4,29.7,55.5,27.25,55.9,31.1}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][4663]={1,5,1}
link(1708,4663)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4663]={1,5,1}
link(2592,4663)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4663]={2,5,4}
link(4306,4663)
ns.foreverLoot[15549]=ns.foreverLoot[15549] or {}; ns.foreverLoot[15549][4663]={1,5,1}
link(15549,4663)
ns.foreverLoot[211247]=ns.foreverLoot[211247] or {}; ns.foreverLoot[211247][4663]={1,5,1}
link(211247,4663)
add(4664,"Burning Blade Reaver",30,31,0,{[1443]={54.4,30.3,55.84,28.84,56.2,29.9}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4664]={1,4,2}
link(4306,4664)
add(4665,"Burning Blade Adept",31,32,0,{[1443]={54.5,27.3,55.0,26.2,56.7,29.8}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][4665]={1,5,1}
link(1708,4665)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4665]={1,5,1}
link(2592,4665)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4665]={2,5,3}
link(4306,4665)
ns.foreverLoot[248688]=ns.foreverLoot[248688] or {}; ns.foreverLoot[248688][4665]={1,5,1}
link(248688,4665)
add(4666,"Burning Blade Felsworn",31,32,0,{[1443]={54.6,26.9,55.75,28.4,55.9,29.2}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][4666]={1,9,1}
link(1708,4666)
ns.foreverLoot[3787]=ns.foreverLoot[3787] or {}; ns.foreverLoot[3787][4666]={1,9,1}
link(3787,4666)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4666]={2,9,3}
link(4306,4666)
ns.foreverLoot[6986]=ns.foreverLoot[6986] or {}; ns.foreverLoot[6986][4666]={1,9,1}
link(6986,4666)
add(4668,"Burning Blade Summoner",38,39,0,{[1443]={50.4,76.6}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4668]={1,1,2}
link(4306,4668)
add(4670,"Voleur Fielfurie",31,32,0,{[1443]={73.9,20.7,74.5,26.6,75.2,16.4,75.4,22.0,78.3,19.0,78.9,20.8,78.9,22.4,79.9,16.3}})
ns.foreverLoot[3385]=ns.foreverLoot[3385] or {}; ns.foreverLoot[3385][4670]={1,9,1}
link(3385,4670)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4670]={4,9,6}
link(4306,4670)
add(4671,"Entourloupeur Fielfurie",31,32,0,{[1443]={73.6,17.8,73.7,25.7,74.7,20.4,74.8,16.2,75.2,23.0,75.9,24.6,76.4,15.8,76.7,21.0,77.2,27.0,77.9,25.0,78.2,23.3,79.1,16.0,80.5,16.8}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4671]={9,14,11}
link(4306,4671)
ns.foreverLoot[248688]=ns.foreverLoot[248688] or {}; ns.foreverLoot[248688][4671]={1,14,1}
link(248688,4671)
add(4672,"Lige de la corruption Fielfurie",31,32,0,{[1443]={73.65,18.9,75.2,23.5,77.1,16.7,78.2,22.2,78.8,17.9,79.8,17.3}})
ns.foreverLoot[2877]=ns.foreverLoot[2877] or {}; ns.foreverLoot[2877][4672]={1,6,1}
link(2877,4672)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4672]={2,6,2}
link(4306,4672)
add(4673,"Traître Fielfurie",32,33,0,{[1443]={74.3,22.2,74.65,16.55,77.6,15.6,78.0,21.3,78.3,24.3,80.3,17.3}})
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][4673]={1,4,1}
link(3771,4673)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4673]={2,4,3}
link(4306,4673)
add(4674,"Traqueur des ténèbres Fielfurie",32,33,0,{[1443]={73.1,19.5,76.0,24.5,76.2,22.3,76.3,26.4,76.5,15.9,77.85,23.55,78.3,21.9,80.1,18.4}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][4674]={1,8,1}
link(1708,4674)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4674]={1,8,2}
link(4306,4674)
ns.foreverLoot[8747]=ns.foreverLoot[8747] or {}; ns.foreverLoot[8747][4674]={1,8,1}
link(8747,4674)
add(4675,"Implorateur de l’enfer Fielfurie",32,33,0,{[1443]={74.3,20.9,75.6,17.6,76.7,21.0,77.0,16.6,77.5,24.7,78.3,18.2,79.0,21.6,79.6,16.6,79.7,19.3}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4675]={1,9,3}
link(2592,4675)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4675]={1,9,1}
link(4306,4675)
add(4676,"Lesser Infernal",36,37,0,{[1443]={53.25,81.87,53.29,79.92,54.7,69.8}})
ns.foreverLoot[4784]=ns.foreverLoot[4784] or {}; ns.foreverLoot[4784][4676]={1,1,1}
link(4784,4676)
add(4692,"Dread Swoop",32,33,0,{[1443]={39.75,72.03,47.04,28.35,49.8,32.55,55.9,33.4,68.1,70.7,69.8,70.2,70.9,56.6,72.9,57.2,73.2,62.3,73.4,55.3,73.8,54.3,74.2,53.0,75.33,34.48}})
ns.foreverLoot[1464]=ns.foreverLoot[1464] or {}; ns.foreverLoot[1464][4692]={2,2,2}
link(1464,4692)
add(4695,"Carrion Horror",35,37,0,{[1443]={49.76,56.24,52.5,58.4,53.42,61.08}})
ns.foreverLoot[1464]=ns.foreverLoot[1464] or {}; ns.foreverLoot[1464][4695]={1,1,1}
link(1464,4695)
ns.foreverLoot[3404]=ns.foreverLoot[3404] or {}; ns.foreverLoot[3404][4695]={1,1,1}
link(3404,4695)
ns.foreverLoot[11416]=ns.foreverLoot[11416] or {}; ns.foreverLoot[11416][4695]={1,1,1}
link(11416,4695)
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][4695]={1,1,1}
link(12037,4695)
add(4696,"Scorpashi Snapper",30,31,0,{[1443]={58.7,26.8,65.3,41.7,81.61,36.16}})
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][4696]={1,1,1}
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][4696]={2,2,2}
link(12037,4696)
add(4697,"Scorpashi Lasher",34,35,0,{[1443]={72.7,58.0,73.0,57.0,73.4,55.1,74.0,53.5,74.2,52.4}})
ns.foreverLoot[19937]=ns.foreverLoot[19937] or {}; ns.foreverLoot[19937][4697]={1,1,1}
link(19937,4697)
add(4701,"Dying Kodo",35,36,0,{[1443]={48.5,56.6,51.0,61.3,52.5,58.4,52.5,62.4,55.7,62.6,60.6,61.8}})
ns.foreverLoot[5121]=ns.foreverLoot[5121] or {}; ns.foreverLoot[5121][4701]={1,1,1}
link(5121,4701)
add(4711,"Slitherblade Naga",32,33,0,{[1443]={35.34,23.21,36.59,22.35,36.72,20.07,36.9,24.0,38.3,20.4,38.6,23.7,39.46,18.47,41.18,20.05}})
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][4711]={1,15,1}
link(1710,4711)
ns.foreverLoot[3807]=ns.foreverLoot[3807] or {}; ns.foreverLoot[3807][4711]={1,15,1}
link(3807,4711)
ns.foreverLoot[6362]=ns.foreverLoot[6362] or {}; ns.foreverLoot[6362][4711]={1,15,1}
link(6362,4711)
ns.foreverLoot[7072]=ns.foreverLoot[7072] or {}; ns.foreverLoot[7072][4711]={3,15,3}
link(7072,4711)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][4711]={4,15,4}
link(17057,4711)
ns.foreverLoot[17058]=ns.foreverLoot[17058] or {}; ns.foreverLoot[17058][4711]={1,15,1}
link(17058,4711)
ns.foreverLoot[251387]=ns.foreverLoot[251387] or {}; ns.foreverLoot[251387][4711]={1,15,1}
link(251387,4711)
add(4712,"Slitherblade Sorceress",32,33,0,{[1443]={31.78,17.12,35.2,21.0,36.1,18.1,37.6,22.7,38.8,19.7,39.16,15.57,39.19,12.55,39.71,10.83,39.8,18.0}})
ns.foreverLoot[1529]=ns.foreverLoot[1529] or {}; ns.foreverLoot[1529][4712]={1,8,1}
link(1529,4712)
ns.foreverLoot[3806]=ns.foreverLoot[3806] or {}; ns.foreverLoot[3806][4712]={1,8,1}
link(3806,4712)
ns.foreverLoot[6362]=ns.foreverLoot[6362] or {}; ns.foreverLoot[6362][4712]={1,8,2}
link(6362,4712)
ns.foreverLoot[15225]=ns.foreverLoot[15225] or {}; ns.foreverLoot[15225][4712]={1,8,1}
link(15225,4712)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][4712]={2,8,2}
link(17057,4712)
ns.foreverLoot[17058]=ns.foreverLoot[17058] or {}; ns.foreverLoot[17058][4712]={1,8,1}
link(17058,4712)
add(4713,"Slitherblade Warrior",33,34,0,{[1443]={34.5,24.1,35.8,24.5,38.63,18.93,39.6,18.0,40.52,18.65}})
ns.foreverLoot[7072]=ns.foreverLoot[7072] or {}; ns.foreverLoot[7072][4713]={2,5,2}
link(7072,4713)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][4713]={1,5,1}
link(17057,4713)
ns.foreverLoot[17058]=ns.foreverLoot[17058] or {}; ns.foreverLoot[17058][4713]={1,5,1}
link(17058,4713)
add(4714,"Slitherblade Myrmidon",34,35,0,{[1443]={30.25,17.46,31.45,17.8,32.11,17.43,33.0,16.1,34.0,17.7,34.6,15.9,34.6,22.5,34.74,15.04,35.96,15.7,36.7,17.9,38.51,15.64,39.32,18.33,39.8,15.4}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][4714]={1,14,1}
link(1708,4714)
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][4714]={1,14,1}
link(1710,4714)
ns.foreverLoot[3783]=ns.foreverLoot[3783] or {}; ns.foreverLoot[3783][4714]={1,14,1}
link(3783,4714)
ns.foreverLoot[3786]=ns.foreverLoot[3786] or {}; ns.foreverLoot[3786][4714]={1,14,1}
link(3786,4714)
ns.foreverLoot[3827]=ns.foreverLoot[3827] or {}; ns.foreverLoot[3827][4714]={1,14,1}
link(3827,4714)
ns.foreverLoot[7072]=ns.foreverLoot[7072] or {}; ns.foreverLoot[7072][4714]={3,14,3}
link(7072,4714)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][4714]={3,14,3}
link(17057,4714)
ns.foreverLoot[17058]=ns.foreverLoot[17058] or {}; ns.foreverLoot[17058][4714]={4,14,4}
link(17058,4714)
ns.foreverLoot[213543]=ns.foreverLoot[213543] or {}; ns.foreverLoot[213543][4714]={1,14,1}
link(213543,4714)
add(4725,"Crazed Sandstrider",37,39,0,{[1443]={26.6,75.1,28.33,77.06,29.2,76.6,32.8,79.1}})
ns.foreverLoot[5116]=ns.foreverLoot[5116] or {}; ns.foreverLoot[5116][4725]={1,1,1}
link(5116,4725)
ns.foreverLoot[5829]=ns.foreverLoot[5829] or {}; ns.foreverLoot[5829][4725]={1,1,1}
link(5829,4725)
add(4726,"Raging Thunder Lizard",33,34,0,{[1443]={37.11,75.01,44.9,75.0,45.77,26.62,51.56,33.89,73.2,56.7}})
ns.foreverLoot[5133]=ns.foreverLoot[5133] or {}; ns.foreverLoot[5133][4726]={3,3,3}
link(5133,4726)
add(4728,"Gritjaw Basilisk",31,32,0,{[1443]={63.11,31.64,65.93,40.55,66.07,26.9,68.7,34.96,71.7,34.0,73.29,34.82}})
ns.foreverLoot[1701]=ns.foreverLoot[1701] or {}; ns.foreverLoot[1701][4728]={1,2,1}
link(1701,4728)
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][4728]={1,1,1}
ns.foreverLoot[4093]=ns.foreverLoot[4093] or {}; ns.foreverLoot[4093][4728]={1,2,1}
link(4093,4728)
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][4728]={1,2,1}
link(5637,4728)
add(4729,"Hulking Gritjaw Basilisk",35,36,0,{[1443]={45.2,49.3,61.8,56.3,61.83,47.48}})
ns.foreverLoot[11386]=ns.foreverLoot[11386] or {}; ns.foreverLoot[11386][4729]={1,1,1}
link(11386,4729)
add(4788,"Fallenroot Satyr",20,21,1,{[1414]={43.88,35.05}})
ns.foreverLoot[1210]=ns.foreverLoot[1210] or {}; ns.foreverLoot[1210][4788]={1,5,1}
link(1210,4788)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][4788]={2,5,5}
link(2592,4788)
add(4789,"Fallenroot Rogue",21,22,1,{[1414]={44.09,34.72}})
ns.foreverLoot[3770]=ns.foreverLoot[3770] or {}; ns.foreverLoot[3770][4789]={1,4,1}
link(3770,4789)
ns.foreverLoot[14569]=ns.foreverLoot[14569] or {}; ns.foreverLoot[14569][4789]={1,4,1}
link(14569,4789)
add(4802,"Blackfathom Tide Priestess",20,21,1,{[1414]={43.9,34.83}})
ns.foreverLoot[1777]=ns.foreverLoot[1777] or {}; ns.foreverLoot[1777][4802]={1,13,1}
link(1777,4802)
ns.foreverLoot[3376]=ns.foreverLoot[3376] or {}; ns.foreverLoot[3376][4802]={1,13,1}
link(3376,4802)
ns.foreverLoot[5524]=ns.foreverLoot[5524] or {}; ns.foreverLoot[5524][4802]={1,13,1}
link(5524,4802)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][4802]={1,13,1}
link(17057,4802)
add(4803,"Blackfathom Oracle",21,22,1,{[1414]={44.0,34.7}})
ns.foreverLoot[1206]=ns.foreverLoot[1206] or {}; ns.foreverLoot[1206][4803]={1,10,1}
link(1206,4803)
ns.foreverLoot[1799]=ns.foreverLoot[1799] or {}; ns.foreverLoot[1799][4803]={1,10,1}
link(1799,4803)
ns.foreverLoot[5524]=ns.foreverLoot[5524] or {}; ns.foreverLoot[5524][4803]={4,10,4}
link(5524,4803)
ns.foreverLoot[9766]=ns.foreverLoot[9766] or {}; ns.foreverLoot[9766][4803]={1,10,1}
link(9766,4803)
ns.foreverLoot[15503]=ns.foreverLoot[15503] or {}; ns.foreverLoot[15503][4803]={1,10,1}
link(15503,4803)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][4803]={3,10,3}
link(17057,4803)
add(4844,"Shadowforge Surveyor",35,36,1,{[1418]={38.84,11.79,39.5,17.84,40.5,10.83,46.01,12.25,46.33,10.5,47.61,12.03,47.83,10.17}})
ns.foreverLoot[3806]=ns.foreverLoot[3806] or {}; ns.foreverLoot[3806][4844]={1,8,1}
link(3806,4844)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4844]={2,8,4}
link(4306,4844)
add(4845,"Forban Ombreforge",36,37,1,{[1418]={39.3,17.39}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4845]={2,3,2}
link(4306,4845)
ns.foreverLoot[4544]=ns.foreverLoot[4544] or {}; ns.foreverLoot[4544][4845]={1,3,1}
link(4544,4845)
add(4846,"Shadowforge Digger",35,36,1,{[1418]={36.78,15.46,37.68,14.12,39.69,17.75,40.96,12.76,45.04,11.23,46.33,10.5,47.82,10.17},[1432]={47.0,81.1}})
ns.foreverLoot[1990]=ns.foreverLoot[1990] or {}; ns.foreverLoot[1990][4846]={1,10,1}
link(1990,4846)
ns.foreverLoot[2838]=ns.foreverLoot[2838] or {}; ns.foreverLoot[2838][4846]={1,10,1}
link(2838,4846)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4846]={2,10,5}
link(4306,4846)
add(4851,"Mange-roches Cavepierre",36,37,1,{[1418]={32.51,15.71}})
ns.foreverLoot[3385]=ns.foreverLoot[3385] or {}; ns.foreverLoot[3385][4851]={1,11,1}
link(3385,4851)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][4851]={1,11,1}
link(3771,4851)
ns.foreverLoot[3816]=ns.foreverLoot[3816] or {}; ns.foreverLoot[3816][4851]={1,11,1}
link(3816,4851)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4851]={5,11,9}
link(4306,4851)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][4851]={1,11,2}
link(4338,4851)
ns.foreverLoot[248690]=ns.foreverLoot[248690] or {}; ns.foreverLoot[248690][4851]={1,11,1}
link(248690,4851)
ns.foreverLoot[248691]=ns.foreverLoot[248691] or {}; ns.foreverLoot[248691][4851]={1,11,1}
link(248691,4851)
add(4856,"Chasseur Cavepierre",36,37,1,{[1418]={32.59,15.89}})
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][4856]={1,1,1}
link(1710,4856)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][4856]={1,1,1}
link(4306,4856)
add(5224,"Murk Slitherer",45,46,1,{[1435]={71.29,45.23,73.44,42.53,73.82,45.07,74.37,42.96,75.61,44.08,78.45,47.02}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][5224]={1,5,2}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][5224]={1,5,1}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5224]={2,5,4}
ns.foreverLoot[6444]=ns.foreverLoot[6444] or {}; ns.foreverLoot[6444][5224]={1,4,1}
link(6444,5224)
ns.foreverLoot[6826]=ns.foreverLoot[6826] or {}; ns.foreverLoot[6826][5224]={2,4,2}
link(6826,5224)
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][5224]={1,5,1}
ns.foreverLoot[9966]=ns.foreverLoot[9966] or {}; ns.foreverLoot[9966][5224]={1,4,1}
link(9966,5224)
add(5225,"Murk Spitter",46,47,1,{[1435]={73.55,46.14,74.96,45.58,75.8,44.96,77.35,40.85,77.39,39.12,78.06,46.86,78.32,38.96,78.42,41.45,79.28,41.75}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5225]={4,6,8}
ns.foreverLoot[4638]=ns.foreverLoot[4638] or {}; ns.foreverLoot[4638][5225]={1,1,1}
link(4638,5225)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][5225]={2,6,3}
add(5229,"Gordunni Ogre",40,41,0,{[1444]={74.63,28.06,74.69,26.53,75.1,32.5,75.21,34.62,75.38,33.53,76.2,34.9,76.71,30.46,77.67,34.56,80.3,35.22}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][5229]={2,10,2}
link(4306,5229)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5229]={1,10,2}
link(4338,5229)
add(5232,"Gordunni Brute",42,43,0,{[1444]={60.7,54.6,60.97,56.52,61.68,55.34,61.99,53.76,74.47,28.05,74.96,25.21,75.11,26.44,75.21,29.89,75.24,32.72,76.51,33.26,76.57,29.62,80.33,34.89}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5232]={3,7,4}
link(4338,5232)
add(5234,"Gordunni Mauler",43,44,0,{[1444]={58.2,66.3,59.72,63.56,59.74,62.42,60.88,55.34,61.0,57.11,61.81,53.78}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][5234]={1,6,2}
link(4306,5234)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5234]={1,6,2}
link(4338,5234)
add(5235,"Fungal Ooze",45,46,1,{[1435]={71.63,43.46,73.95,42.71,74.33,45.33,75.34,44.1,76.33,46.16,78.37,47.06}})
ns.foreverLoot[3671]=ns.foreverLoot[3671] or {}; ns.foreverLoot[3671][5235]={2,2,2}
link(3671,5235)
ns.foreverLoot[3676]=ns.foreverLoot[3676] or {}; ns.foreverLoot[3676][5235]={1,2,1}
link(3676,5235)
ns.foreverLoot[20767]=ns.foreverLoot[20767] or {}; ns.foreverLoot[20767][5235]={2,2,2}
link(20767,5235)
add(5236,"Gordunni Shaman",44,45,0,{[1444]={58.6,69.3,59.78,68.13,59.84,66.12,60.1,64.8,60.43,69.78}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5236]={4,9,6}
link(4338,5236)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][5236]={1,9,1}
link(4599,5236)
ns.foreverLoot[15379]=ns.foreverLoot[15379] or {}; ns.foreverLoot[15379][5236]={1,9,1}
link(15379,5236)
ns.foreverLoot[213547]=ns.foreverLoot[213547] or {}; ns.foreverLoot[213547][5236]={1,9,1}
link(213547,5236)
ns.foreverLoot[255725]=ns.foreverLoot[255725] or {}; ns.foreverLoot[255725][5236]={1,9,1}
link(255725,5236)
add(5237,"Gordunni Ogre Mage",41,42,0,{[1444]={74.71,26.41,74.8,29.2,75.0,25.3,75.13,32.53,75.82,34.1,76.36,30.14,76.49,31.35,78.58,33.77,80.45,35.57}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][5237]={1,11,1}
link(1645,5237)
ns.foreverLoot[3943]=ns.foreverLoot[3943] or {}; ns.foreverLoot[3943][5237]={1,11,1}
link(3943,5237)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][5237]={1,11,2}
link(4306,5237)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5237]={1,11,2}
link(4338,5237)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][5237]={1,11,1}
link(4599,5237)
ns.foreverLoot[5011]=ns.foreverLoot[5011] or {}; ns.foreverLoot[5011][5237]={1,11,1}
link(5011,5237)
ns.foreverLoot[8749]=ns.foreverLoot[8749] or {}; ns.foreverLoot[8749][5237]={1,11,1}
link(8749,5237)
add(5238,"Gordunni Battlemaster",45,46,0,{[1444]={58.69,70.91,58.9,67.0,59.9,67.79,60.74,69.27}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5238]={2,3,4}
link(4338,5238)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][5238]={1,3,1}
link(6149,5238)
add(5239,"Gordunni Mage-Lord",45,46,0,{[1444]={58.31,69.88,58.91,70.92,59.7,68.14,60.7,69.57}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5239]={1,2,1}
link(4338,5239)
add(5240,"Gordunni Warlock",43,44,0,{[1444]={58.2,66.2,58.5,67.2,59.79,62.62,59.9,66.9,60.13,64.97,60.7,54.6,60.9,58.1,60.97,56.52,61.81,55.02}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][5240]={1,10,1}
link(1645,5240)
ns.foreverLoot[4421]=ns.foreverLoot[4421] or {}; ns.foreverLoot[4421][5240]={1,10,1}
link(4421,5240)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][5240]={1,10,1}
link(4599,5240)
ns.foreverLoot[14243]=ns.foreverLoot[14243] or {}; ns.foreverLoot[14243][5240]={1,10,1}
link(14243,5240)
add(5243,"Cursed Atal'ai",45,46,1,{[1435]={73.31,47.69,74.48,47.28,76.86,50.19,77.11,39.46,77.73,48.04,80.41,48.0,81.33,43.08}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][5243]={3,6,3}
link(1520,5243)
ns.foreverLoot[3943]=ns.foreverLoot[3943] or {}; ns.foreverLoot[3943][5243]={1,6,1}
link(3943,5243)
ns.foreverLoot[4018]=ns.foreverLoot[4018] or {}; ns.foreverLoot[4018][5243]={1,6,1}
link(4018,5243)
ns.foreverLoot[10090]=ns.foreverLoot[10090] or {}; ns.foreverLoot[10090][5243]={1,6,1}
link(10090,5243)
add(5244,"Zukk'ash Stinger",45,46,0,{[1444]={73.69,63.9}})
ns.foreverLoot[6300]=ns.foreverLoot[6300] or {}; ns.foreverLoot[6300][5244]={2,6,2}
link(6300,5244)
add(5247,"Zukk'ash Tunneler",45,46,0,{[1444]={72.0,64.1,73.65,63.67,74.2,61.8}})
ns.foreverLoot[6300]=ns.foreverLoot[6300] or {}; ns.foreverLoot[6300][5247]={1,15,1}
link(6300,5247)
ns.foreverLoot[6302]=ns.foreverLoot[6302] or {}; ns.foreverLoot[6302][5247]={2,15,2}
link(6302,5247)
ns.foreverLoot[11226]=ns.foreverLoot[11226] or {}; ns.foreverLoot[11226][5247]={1,15,1}
link(11226,5247)
add(5249,"Woodpaw Mongrel",40,41,0,{[1444]={69.33,51.27,69.44,50.18,70.5,50.7,70.5,54.3,70.7,51.8,70.96,53.0,71.43,54.94,71.9,53.8,72.03,37.68,72.85,39.56,73.49,37.41}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][5249]={1,14,1}
link(1645,5249)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][5249]={2,14,4}
link(4306,5249)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5249]={3,14,5}
link(4338,5249)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][5249]={2,14,2}
link(4599,5249)
add(5251,"Woodpaw Trapper",41,42,0,{[1444]={69.62,50.62,69.8,54.3,70.3,52.6,71.99,55.24,72.13,39.21,72.8,40.0,72.85,36.92}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][5251]={1,10,1}
link(1645,5251)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][5251]={1,10,2}
link(4306,5251)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5251]={3,10,5}
link(4338,5251)
ns.foreverLoot[4424]=ns.foreverLoot[4424] or {}; ns.foreverLoot[4424][5251]={1,10,1}
link(4424,5251)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][5251]={1,10,1}
link(4599,5251)
add(5253,"Woodpaw Brute",41,42,0,{[1444]={47.76,44.65,69.62,50.7,70.0,53.4,70.37,51.93,71.56,54.86,72.53,39.49,72.65,37.93}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][5253]={1,13,2}
link(4306,5253)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5253]={4,13,7}
link(4338,5253)
add(5254,"Woodpaw Mystic",42,43,0,{[1444]={65.85,52.76,67.39,55.74,69.04,54.98,69.46,56.55,71.6,56.04,72.45,55.31,72.54,56.79,74.49,54.85}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][5254]={1,6,2}
link(4306,5254)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5254]={1,6,1}
link(4338,5254)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][5254]={2,6,2}
link(4599,5254)
add(5255,"Woodpaw Reaver",42,43,0,{[1444]={46.98,45.66,47.66,44.69,65.51,52.92,66.76,53.7,68.92,56.34,68.93,54.87,72.0,57.2,72.06,55.84,73.2,57.4,74.44,55.32}})
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][5255]={2,10,2}
link(3928,5255)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5255]={3,10,5}
link(4338,5255)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][5255]={1,10,1}
link(4599,5255)
add(5260,"Groddoc Ape",42,43,0,{[1444]={49.24,47.71,50.06,49.33,55.41,54.22,56.24,59.87,57.5,55.44,57.66,53.41,60.66,61.14,61.06,63.78,73.2,53.2}})
ns.foreverLoot[4096]=ns.foreverLoot[4096] or {}; ns.foreverLoot[4096][5260]={2,3,2}
link(4096,5260)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][5260]={1,3,1}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5260]={2,3,2}
add(5261,"Enthralled Atal'ai",45,46,1,{[1435]={73.6,47.96,74.53,47.16,76.44,50.96,77.11,39.46,77.75,48.79,77.99,47.97,78.29,46.29,78.45,45.11,79.57,49.41,79.77,41.91,80.54,47.69,81.31,43.27}})
ns.foreverLoot[3986]=ns.foreverLoot[3986] or {}; ns.foreverLoot[3986][5261]={1,3,1}
link(3986,5261)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][5261]={1,3,1}
link(4599,5261)
ns.foreverLoot[8152]=ns.foreverLoot[8152] or {}; ns.foreverLoot[8152][5261]={1,3,1}
link(8152,5261)
add(5262,"Groddoc Thunderer",49,50,0,{[1444]={40.24,18.61,40.73,15.5,41.65,21.41,42.74,11.94,43.39,8.53,44.02,23.68,44.74,12.63,45.55,19.78,45.92,22.37,46.38,25.86,49.86,30.45,50.06,28.59}})
ns.foreverLoot[4096]=ns.foreverLoot[4096] or {}; ns.foreverLoot[4096][5262]={3,12,3}
link(4096,5262)
ns.foreverLoot[4099]=ns.foreverLoot[4099] or {}; ns.foreverLoot[4099][5262]={8,12,8}
link(4099,5262)
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5262]={15,19,15}
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][5262]={2,19,2}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][5262]={2,19,2}
add(5263,"Mummified Atal'ai",46,47,1,{[1435]={77.11,39.46,77.24,41.15,77.95,40.27,78.77,49.05,79.72,41.89,80.12,49.41,80.5,47.62,80.82,45.93,81.3,42.8}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][5263]={2,11,2}
link(1520,5263)
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][5263]={1,11,1}
link(1645,5263)
ns.foreverLoot[4007]=ns.foreverLoot[4007] or {}; ns.foreverLoot[4007][5263]={1,11,1}
link(4007,5263)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5263]={3,11,7}
link(4338,5263)
ns.foreverLoot[213544]=ns.foreverLoot[213544] or {}; ns.foreverLoot[213544][5263]={1,11,1}
link(213544,5263)
add(5268,"Ironfur Bear",41,42,0,{[1444]={55.3,52.85,56.7,54.8,59.87,60.59,74.48,39.91,80.63,43.84,82.98,44.0,82.98,45.94,83.13,42.86,84.9,45.77,86.36,45.72}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][5268]={4,6,4}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5268]={2,6,2}
ns.foreverLoot[11408]=ns.foreverLoot[11408] or {}; ns.foreverLoot[11408][5268]={4,8,4}
link(11408,5268)
ns.foreverLoot[11409]=ns.foreverLoot[11409] or {}; ns.foreverLoot[11409][5268]={2,8,2}
link(11409,5268)
ns.foreverLoot[11410]=ns.foreverLoot[11410] or {}; ns.foreverLoot[11410][5268]={1,8,1}
link(11410,5268)
ns.foreverLoot[11411]=ns.foreverLoot[11411] or {}; ns.foreverLoot[11411][5268]={2,8,2}
link(11411,5268)
add(5269,"Atal'ai Priest",46,47,1,{[1435]={74.42,47.31,76.09,50.77,77.46,48.42,78.26,44.38,80.23,49.27,80.56,47.9,80.77,46.14,81.24,43.15}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][5269]={1,5,1}
link(1520,5269)
add(5272,"Grizzled Ironfur Bear",44,45,0,{[1444]={51.54,47.9,51.88,49.24,61.95,51.64}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][5272]={1,5,1}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5272]={3,5,3}
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][5272]={1,5,1}
ns.foreverLoot[11408]=ns.foreverLoot[11408] or {}; ns.foreverLoot[11408][5272]={1,5,1}
link(11408,5272)
ns.foreverLoot[11409]=ns.foreverLoot[11409] or {}; ns.foreverLoot[11409][5272]={4,5,4}
link(11409,5272)
add(5274,"Ironfur Patriarch",48,49,0,{[1444]={41.19,18.98,43.43,23.89,44.65,22.45,45.86,24.32,46.22,25.58,46.63,27.01}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5274]={7,10,7}
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][5274]={1,10,1}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][5274]={1,10,1}
ns.foreverLoot[11408]=ns.foreverLoot[11408] or {}; ns.foreverLoot[11408][5274]={2,8,2}
link(11408,5274)
ns.foreverLoot[11409]=ns.foreverLoot[11409] or {}; ns.foreverLoot[11409][5274]={3,8,3}
link(11409,5274)
ns.foreverLoot[11410]=ns.foreverLoot[11410] or {}; ns.foreverLoot[11410][5274]={2,8,2}
link(11410,5274)
ns.foreverLoot[11411]=ns.foreverLoot[11411] or {}; ns.foreverLoot[11411][5274]={4,8,4}
link(11411,5274)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][5274]={1,10,3}
add(5278,"Sprite Darter",43,45,0,{[1444]={64.2,48.2,65.2,48.0,65.5,47.0,66.45,48.1,67.2,47.1,68.46,48.17,69.08,48.94,69.26,47.95,69.3,45.1,69.82,46.74,70.25,47.68}})
ns.foreverLoot[3864]=ns.foreverLoot[3864] or {}; ns.foreverLoot[3864][5278]={1,24,1}
link(3864,5278)
ns.foreverLoot[4402]=ns.foreverLoot[4402] or {}; ns.foreverLoot[4402][5278]={4,24,4}
link(4402,5278)
ns.foreverLoot[4460]=ns.foreverLoot[4460] or {}; ns.foreverLoot[4460][5278]={5,24,5}
link(4460,5278)
ns.foreverLoot[6444]=ns.foreverLoot[6444] or {}; ns.foreverLoot[6444][5278]={1,24,1}
link(6444,5278)
add(5286,"Longtooth Runner",40,41,0,{[1444]={74.82,38.24}})
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][5286]={1,1,1}
link(4583,5286)
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][5286]={1,1,1}
link(12208,5286)
add(5287,"Longtooth Howler",43,44,0,{[1444]={51.3,48.6,52.14,49.31,54.5,49.3,58.99,50.52,74.0,58.8}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5287]={3,3,3}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][5287]={1,5,1}
link(4583,5287)
ns.foreverLoot[4584]=ns.foreverLoot[4584] or {}; ns.foreverLoot[4584][5287]={1,5,1}
link(4584,5287)
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][5287]={3,5,3}
link(12203,5287)
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][5287]={1,5,1}
link(12208,5287)
add(5288,"Rabid Longtooth",47,48,0,{[1444]={41.92,15.93,42.74,11.94,44.31,22.91,46.37,22.57,46.54,24.67}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5288]={3,4,3}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][5288]={3,4,3}
link(4583,5288)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][5288]={1,4,1}
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][5288]={1,4,1}
link(12203,5288)
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][5288]={2,4,2}
link(12208,5288)
add(5292,"Feral Scar Yeti",43,44,0,{[1444]={52.44,57.84,52.95,56.58,54.97,56.07,55.34,55.24,56.01,58.67,56.11,57.04}})
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][5292]={1,6,1}
link(3928,5292)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][5292]={2,2,2}
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][5292]={1,6,1}
link(4599,5292)
ns.foreverLoot[14942]=ns.foreverLoot[14942] or {}; ns.foreverLoot[14942][5292]={1,6,1}
link(14942,5292)
ns.foreverLoot[15287]=ns.foreverLoot[15287] or {}; ns.foreverLoot[15287][5292]={1,6,1}
link(15287,5292)
add(5293,"Hulking Feral Scar",45,46,0,{[1444]={50.6,58.1,51.8,60.1,52.14,57.93,52.2,61.1,52.57,59.22}})
ns.foreverLoot[3943]=ns.foreverLoot[3943] or {}; ns.foreverLoot[3943][5293]={1,17,1}
link(3943,5293)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][5293]={1,17,1}
link(4599,5293)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][5293]={1,17,1}
link(8146,5293)
ns.foreverLoot[213545]=ns.foreverLoot[213545] or {}; ns.foreverLoot[213545][5293]={2,17,2}
link(213545,5293)
ns.foreverLoot[248694]=ns.foreverLoot[248694] or {}; ns.foreverLoot[248694][5293]={1,17,1}
link(248694,5293)
add(5295,"Enraged Feral Scar",44,45,0,{[1444]={50.81,59.23,51.9,59.8,51.99,58.16,53.4,55.67,54.6,56.0,55.69,56.6}})
ns.foreverLoot[4002]=ns.foreverLoot[4002] or {}; ns.foreverLoot[4002][5295]={1,10,1}
link(4002,5295)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][5295]={1,10,1}
link(8146,5295)
add(5296,"Rage Scar Yeti",46,47,0,{[1444]={51.89,31.89,53.07,30.36,53.44,31.91,54.43,33.08,55.83,33.21}})
ns.foreverLoot[3962]=ns.foreverLoot[3962] or {}; ns.foreverLoot[3962][5296]={1,11,1}
link(3962,5296)
add(5297,"Elder Rage Scar",48,49,0,{[1444]={53.26,31.88,55.43,32.94}})
ns.foreverLoot[248699]=ns.foreverLoot[248699] or {}; ns.foreverLoot[248699][5297]={1,4,1}
link(248699,5297)
ns.foreverLoot[254094]=ns.foreverLoot[254094] or {}; ns.foreverLoot[254094][5297]={1,4,1}
link(254094,5297)
add(5299,"Ferocious Rage Scar",47,48,0,{[1444]={51.86,31.81,52.88,31.74,53.07,30.35,54.44,33.4,54.53,32.32}})
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][5299]={1,10,1}
link(4599,5299)
add(5307,"Vale Screecher",41,43,0,{[1444]={56.7,54.8,57.5,55.44}})
ns.foreverLoot[6826]=ns.foreverLoot[6826] or {}; ns.foreverLoot[6826][5307]={1,1,1}
link(6826,5307)
add(5308,"Rogue Vale Screecher",44,46,0,{[1444]={46.43,40.77,46.76,49.13,47.2,48.01,54.1,47.5,55.43,47.0,60.6,49.1,60.99,50.58}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][5308]={3,5,3}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][5308]={2,5,2}
ns.foreverLoot[6826]=ns.foreverLoot[6826] or {}; ns.foreverLoot[6826][5308]={3,3,3}
link(6826,5308)
add(5346,"Rugissang le Traqueur",48,48,4,{[1444]={51.9,60.5}})
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][5346]={1,1,1}
link(8146,5346)
ns.foreverLoot[10079]=ns.foreverLoot[10079] or {}; ns.foreverLoot[10079][5346]={1,1,1}
link(10079,5346)
add(5350,"Qirot",47,47,4,{[1444]={74.1,64.7}})
ns.foreverLoot[7526]=ns.foreverLoot[7526] or {}; ns.foreverLoot[7526][5350]={1,1,1}
link(7526,5350)
add(5359,"Marcheur des rivages",48,49,1,{[1444]={44.48,61.7,45.29,66.25,46.06,51.74,46.38,58.3,46.52,61.37}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5359]={3,6,8}
link(4338,5359)
add(5360,"Marcheur des profondeurs zappé",47,49,1,{[1444]={42.85,48.91,44.19,64.01,44.41,50.85,45.36,61.85,46.31,59.16,46.99,57.36}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5360]={2,6,4}
link(4338,5360)
ns.foreverLoot[4603]=ns.foreverLoot[4603] or {}; ns.foreverLoot[4603][5360]={1,6,3}
link(4603,5360)
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][5360]={2,6,2}
link(7973,5360)
add(5361,"Wave Strider",47,48,1,{[1444]={44.4,49.2,44.6,50.84,45.01,62.34}})
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][5361]={1,3,1}
link(7973,5361)
add(5362,"Northspring Harpy",48,49,0,{[1444]={38.73,16.51,39.12,11.02,40.72,13.54}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5362]={2,5,3}
link(4338,5362)
add(5363,"Northspring Roguefeather",48,49,0,{[1444]={38.68,16.55,38.74,11.21,40.94,11.42,41.89,14.11,42.08,12.57}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][5363]={1,7,1}
link(1645,5363)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5363]={2,7,3}
link(4338,5363)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][5363]={1,7,1}
link(8146,5363)
add(5364,"Northspring Slayer",49,50,0,{[1444]={39.8,10.13,40.71,13.52,41.4,11.66}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5364]={1,4,2}
link(4338,5364)
ns.foreverLoot[5116]=ns.foreverLoot[5116] or {}; ns.foreverLoot[5116][5364]={1,4,1}
link(5116,5364)
add(5366,"Northspring Windcaller",49,50,0,{[1444]={39.53,10.21,39.59,12.26}})
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][5366]={1,5,1}
link(3928,5366)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5366]={2,5,3}
link(4338,5366)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][5366]={1,5,1}
link(4599,5366)
ns.foreverLoot[14442]=ns.foreverLoot[14442] or {}; ns.foreverLoot[14442][5366]={1,5,1}
link(14442,5366)
add(5419,"Glasshide Basilisk",42,43,0,{[1446]={34.74,32.77,36.42,31.6,41.5,33.87,42.67,30.56,43.21,31.74,43.87,33.13,45.3,33.56,45.96,38.75,47.46,38.44,48.49,38.16,48.51,35.77,49.91,38.01,50.82,35.9,51.47,30.58,54.13,39.01,54.52,37.42,54.56,32.71,55.63,33.45,55.87,25.18,56.32,32.44,56.92,31.12,57.94,24.4,58.89,26.6,66.2,29.0}})
ns.foreverLoot[3430]=ns.foreverLoot[3430] or {}; ns.foreverLoot[3430][5419]={1,28,1}
link(3430,5419)
ns.foreverLoot[4092]=ns.foreverLoot[4092] or {}; ns.foreverLoot[4092][5419]={4,28,4}
link(4092,5419)
ns.foreverLoot[4093]=ns.foreverLoot[4093] or {}; ns.foreverLoot[4093][5419]={5,28,5}
link(4093,5419)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][5419]={11,26,11}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][5419]={2,26,2}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5419]={13,26,13}
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][5419]={1,28,1}
link(8146,5419)
ns.foreverLoot[11386]=ns.foreverLoot[11386] or {}; ns.foreverLoot[11386][5419]={9,28,9}
link(11386,5419)
ns.foreverLoot[11387]=ns.foreverLoot[11387] or {}; ns.foreverLoot[11387][5419]={1,28,1}
link(11387,5419)
add(5420,"Glasshide Gazer",45,46,0,{[1446]={34.74,32.77,35.89,56.28,37.53,65.2,38.99,62.26,43.09,60.55,44.11,54.27,49.43,49.94,52.86,52.64,59.8,50.7,60.53,60.52,60.57,48.88,60.77,59.14,60.91,51.53,61.0,57.26,61.4,54.22,63.07,44.54}})
ns.foreverLoot[4092]=ns.foreverLoot[4092] or {}; ns.foreverLoot[4092][5420]={1,8,1}
link(4092,5420)
ns.foreverLoot[4093]=ns.foreverLoot[4093] or {}; ns.foreverLoot[4093][5420]={3,8,3}
link(4093,5420)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][5420]={3,8,3}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][5420]={1,8,1}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5420]={4,8,4}
ns.foreverLoot[11386]=ns.foreverLoot[11386] or {}; ns.foreverLoot[11386][5420]={3,8,3}
link(11386,5420)
ns.foreverLoot[11387]=ns.foreverLoot[11387] or {}; ns.foreverLoot[11387][5420]={2,8,2}
link(11387,5420)
ns.foreverLoot[14911]=ns.foreverLoot[14911] or {}; ns.foreverLoot[14911][5420]={1,8,1}
link(14911,5420)
add(5421,"Glasshide Petrifier",48,49,0,{[1446]={30.14,59.97,31.18,57.89,31.81,74.41,31.84,73.08,33.56,57.65,33.83,71.0}})
ns.foreverLoot[4093]=ns.foreverLoot[4093] or {}; ns.foreverLoot[4093][5421]={1,3,1}
link(4093,5421)
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5421]={2,2,2}
ns.foreverLoot[11386]=ns.foreverLoot[11386] or {}; ns.foreverLoot[11386][5421]={2,3,2}
link(11386,5421)
ns.foreverLoot[11387]=ns.foreverLoot[11387] or {}; ns.foreverLoot[11387][5421]={1,3,1}
link(11387,5421)
add(5422,"Scorpid Hunter",40,41,0,{[1446]={50.61,31.27,52.05,35.68,52.17,33.47,54.03,25.51,54.54,37.2,54.94,30.23,55.4,25.78,55.55,33.49,56.88,23.39,57.11,31.19,57.54,25.67,61.92,24.78,65.63,27.07,65.7,29.47,66.82,29.3}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][5422]={2,10,2}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5422]={4,10,4}
ns.foreverSkinning[8154]=ns.foreverSkinning[8154] or {}; ns.foreverSkinning[8154][5422]={2,10,2}
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][5422]={2,10,2}
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][5422]={8,16,8}
link(12037,5422)
ns.foreverLoot[19935]=ns.foreverLoot[19935] or {}; ns.foreverLoot[19935][5422]={1,16,1}
link(19935,5422)
ns.foreverLoot[19936]=ns.foreverLoot[19936] or {}; ns.foreverLoot[19936][5422]={3,16,3}
link(19936,5422)
ns.foreverLoot[19937]=ns.foreverLoot[19937] or {}; ns.foreverLoot[19937][5422]={2,16,2}
link(19937,5422)
add(5423,"Scorpid Tail Lasher",43,44,0,{[1446]={42.47,42.93,43.41,34.44,44.48,36.83,45.9,37.82,46.53,36.5,46.72,28.82,47.77,38.08,48.45,35.84,52.02,42.82,52.43,50.59,52.44,40.62,52.51,39.13,52.9,52.61,54.14,39.34,54.17,40.88,54.28,42.36,54.74,45.92}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][5423]={3,12,3}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5423]={5,12,5}
ns.foreverSkinning[8154]=ns.foreverSkinning[8154] or {}; ns.foreverSkinning[8154][5423]={4,12,4}
ns.foreverLoot[12031]=ns.foreverLoot[12031] or {}; ns.foreverLoot[12031][5423]={1,15,1}
link(12031,5423)
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][5423]={9,15,9}
link(12037,5423)
ns.foreverLoot[19936]=ns.foreverLoot[19936] or {}; ns.foreverLoot[19936][5423]={5,15,5}
link(19936,5423)
ns.foreverLoot[255645]=ns.foreverLoot[255645] or {}; ns.foreverLoot[255645][5423]={1,15,1}
link(255645,5423)
add(5424,"Scorpid Dunestalker",46,47,0,{[1446]={33.83,71.0,34.62,69.86,37.99,63.93,38.84,65.86,40.17,60.68,42.18,58.62,50.51,45.94,61.06,57.5,61.21,52.18,61.25,55.84}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5424]={1,2,1}
ns.foreverSkinning[8154]=ns.foreverSkinning[8154] or {}; ns.foreverSkinning[8154][5424]={1,2,2}
ns.foreverLoot[19935]=ns.foreverLoot[19935] or {}; ns.foreverLoot[19935][5424]={2,4,2}
link(19935,5424)
ns.foreverLoot[19936]=ns.foreverLoot[19936] or {}; ns.foreverLoot[19936][5424]={2,4,2}
link(19936,5424)
add(5425,"Starving Blisterpaw",41,42,0,{[1446]={46.66,29.31,49.38,35.9,50.45,30.24,50.68,29.07,51.21,33.3,54.23,26.05,54.48,37.52,55.16,26.11,55.65,24.89,56.0,31.23,56.42,26.0,57.11,31.19,57.4,24.57,58.38,25.77,58.83,27.2,65.42,26.08,65.68,29.09,65.9,30.1}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][5425]={6,15,6}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][5425]={1,15,1}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5425]={8,15,8}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][5425]={2,18,2}
link(4583,5425)
ns.foreverLoot[4584]=ns.foreverLoot[4584] or {}; ns.foreverLoot[4584][5425]={2,18,2}
link(4584,5425)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][5425]={1,18,1}
link(8146,5425)
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][5425]={10,18,10}
link(12037,5425)
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][5425]={9,18,9}
link(12203,5425)
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][5425]={7,18,7}
link(12208,5425)
ns.foreverLoot[248692]=ns.foreverLoot[248692] or {}; ns.foreverLoot[248692][5425]={1,18,1}
link(248692,5425)
add(5426,"Blisterpaw Hyena",44,45,0,{[1446]={39.05,47.95,43.81,41.22,43.94,39.72,44.31,31.12,44.35,53.79,44.48,36.83,45.6,39.05,45.95,37.6,47.34,36.66,47.42,34.98,48.5,61.47,48.67,36.08,49.76,38.01,51.38,41.02,52.08,39.84,52.53,38.93,52.56,50.49,53.05,43.78,53.37,40.85,53.56,39.84,56.07,40.17,57.05,44.65,60.46,60.73,60.86,58.48,60.88,47.89,61.08,51.87,61.4,54.06,62.84,44.67}})
ns.foreverLoot[1994]=ns.foreverLoot[1994] or {}; ns.foreverLoot[1994][5426]={1,31,1}
link(1994,5426)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][5426]={6,17,6}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][5426]={1,17,1}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5426]={8,17,8}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][5426]={6,31,6}
link(4583,5426)
ns.foreverLoot[4584]=ns.foreverLoot[4584] or {}; ns.foreverLoot[4584][5426]={3,31,3}
link(4584,5426)
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][5426]={1,17,1}
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][5426]={11,31,11}
link(12037,5426)
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][5426]={11,31,11}
link(12203,5426)
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][5426]={14,31,14}
link(12208,5426)
ns.foreverLoot[213544]=ns.foreverLoot[213544] or {}; ns.foreverLoot[213544][5426]={1,31,1}
link(213544,5426)
add(5427,"Rabid Blisterpaw",47,48,0,{[1446]={30.85,60.2,31.64,58.73,32.3,72.61,33.12,57.45,34.88,69.48,41.47,63.22,44.5,49.3,48.38,49.1,49.43,49.94}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5427]={2,3,2}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][5427]={1,7,1}
link(4583,5427)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][5427]={1,3,1}
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][5427]={5,7,5}
link(12037,5427)
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][5427]={4,7,4}
link(12203,5427)
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][5427]={1,7,1}
link(12208,5427)
add(5428,"Roc",41,43,0,{[1446]={49.04,37.13,50.62,31.26,54.5,25.76,55.66,26.06,57.76,24.58,57.76,25.96}})
ns.foreverLoot[1464]=ns.foreverLoot[1464] or {}; ns.foreverLoot[1464][5428]={2,3,2}
link(1464,5428)
ns.foreverLoot[3404]=ns.foreverLoot[3404] or {}; ns.foreverLoot[3404][5428]={2,3,2}
link(3404,5428)
ns.foreverLoot[15157]=ns.foreverLoot[15157] or {}; ns.foreverLoot[15157][5428]={1,3,1}
link(15157,5428)
add(5429,"Fire Roc",43,45,0,{[1446]={45.0,40.62,46.37,42.25,53.62,49.99,54.49,42.38,56.63,41.16,61.78,46.15}})
ns.foreverLoot[3404]=ns.foreverLoot[3404] or {}; ns.foreverLoot[3404][5429]={2,5,2}
link(3404,5429)
ns.foreverLoot[5829]=ns.foreverLoot[5829] or {}; ns.foreverLoot[5829][5429]={1,5,1}
link(5829,5429)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][5429]={1,5,1}
link(8146,5429)
ns.foreverLoot[11418]=ns.foreverLoot[11418] or {}; ns.foreverLoot[11418][5429]={2,5,2}
link(11418,5429)
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][5429]={3,5,3}
link(12207,5429)
add(5430,"Searing Roc",47,49,0,{[1446]={30.26,60.15,41.13,61.86,41.84,63.83}})
ns.foreverLoot[3404]=ns.foreverLoot[3404] or {}; ns.foreverLoot[3404][5430]={1,2,1}
link(3404,5430)
ns.foreverLoot[11418]=ns.foreverLoot[11418] or {}; ns.foreverLoot[11418][5430]={2,2,2}
link(11418,5430)
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][5430]={1,2,1}
link(12207,5430)
add(5441,"Guêpe Hazzali",47,48,0,{[1446]={51.47,68.15,54.09,71.95,55.68,72.44,55.99,71.23,57.45,71.21}})
ns.foreverLoot[6302]=ns.foreverLoot[6302] or {}; ns.foreverLoot[6302][5441]={2,2,2}
link(6302,5441)
add(5451,"Traînard Hazzali",49,50,0,{[1446]={55.68,69.08,57.53,70.47}})
ns.foreverLoot[6300]=ns.foreverLoot[6300] or {}; ns.foreverLoot[6300][5451]={2,2,2}
link(6300,5451)
add(5452,"Ouvrier Hazzali",47,48,0,{[1446]={54.22,71.78,55.15,70.19,56.04,68.28,56.26,71.64}})
ns.foreverLoot[6300]=ns.foreverLoot[6300] or {}; ns.foreverLoot[6300][5452]={2,4,2}
link(6300,5452)
ns.foreverLoot[6302]=ns.foreverLoot[6302] or {}; ns.foreverLoot[6302][5452]={2,4,2}
link(6302,5452)
add(5453,"Tunnelière Hazzali",48,49,0,{[1446]={54.27,72.88,55.69,72.43,56.45,71.33,57.02,69.26,57.49,70.53}})
ns.foreverLoot[6302]=ns.foreverLoot[6302] or {}; ns.foreverLoot[6302][5453]={2,2,2}
link(6302,5453)
add(5455,"Centipaar Wasp",47,48,0,{[1446]={33.08,45.83,34.39,46.38,34.42,44.32,34.43,47.59,35.98,48.83,35.99,43.3,36.22,45.67,36.45,47.63}})
ns.foreverLoot[6300]=ns.foreverLoot[6300] or {}; ns.foreverLoot[6300][5455]={3,11,3}
link(6300,5455)
ns.foreverLoot[6302]=ns.foreverLoot[6302] or {}; ns.foreverLoot[6302][5455]={3,11,3}
link(6302,5455)
add(5456,"Centipaar Stinger",48,49,0,{[1446]={32.85,45.8,33.67,44.73,35.36,43.42,35.37,39.85,35.57,44.51,36.21,42.88,36.24,46.32}})
ns.foreverLoot[6300]=ns.foreverLoot[6300] or {}; ns.foreverLoot[6300][5456]={2,8,2}
link(6300,5456)
ns.foreverLoot[6302]=ns.foreverLoot[6302] or {}; ns.foreverLoot[6302][5456]={1,8,1}
link(6302,5456)
add(5457,"Centipaar Swarmer",49,50,0,{[1446]={34.27,44.59,34.42,45.69,35.07,48.03,35.42,43.25,35.55,44.5,36.07,49.05}})
ns.foreverLoot[6300]=ns.foreverLoot[6300] or {}; ns.foreverLoot[6300][5457]={1,4,1}
link(6300,5457)
ns.foreverLoot[6302]=ns.foreverLoot[6302] or {}; ns.foreverLoot[6302][5457]={2,4,2}
link(6302,5457)
ns.foreverLoot[14285]=ns.foreverLoot[14285] or {}; ns.foreverLoot[14285][5457]={1,4,1}
link(14285,5457)
add(5458,"Centipaar Worker",48,49,0,{[1446]={34.42,44.31,36.49,46.51,36.95,42.95}})
ns.foreverLoot[6302]=ns.foreverLoot[6302] or {}; ns.foreverLoot[6302][5458]={1,1,1}
link(6302,5458)
add(5459,"Centipaar Tunneler",47,48,0,{[1446]={35.89,47.86,38.93,29.12}})
ns.foreverLoot[6300]=ns.foreverLoot[6300] or {}; ns.foreverLoot[6300][5459]={1,3,1}
link(6300,5459)
ns.foreverLoot[6302]=ns.foreverLoot[6302] or {}; ns.foreverLoot[6302][5459]={2,3,2}
link(6302,5459)
add(5461,"Sea Elemental",48,49,0,{[1444]={44.45,67.15,46.01,65.0,46.09,63.46,46.26,53.0,46.74,61.04,46.77,56.48,47.02,54.93,47.45,51.25,48.54,52.52}})
ns.foreverLoot[4791]=ns.foreverLoot[4791] or {}; ns.foreverLoot[4791][5461]={2,5,5}
link(4791,5461)
ns.foreverLoot[7079]=ns.foreverLoot[7079] or {}; ns.foreverLoot[7079][5461]={1,5,1}
link(7079,5461)
ns.foreverLoot[13089]=ns.foreverLoot[13089] or {}; ns.foreverLoot[13089][5461]={1,5,1}
link(13089,5461)
add(5462,"Sea Spray",47,48,0,{[1444]={44.46,49.96,44.89,47.88,44.98,52.09,46.37,57.13,46.53,58.48,46.81,53.61,46.96,60.54,47.55,52.54,48.3,51.21,48.55,48.32,49.0,52.43}})
ns.foreverLoot[4791]=ns.foreverLoot[4791] or {}; ns.foreverLoot[4791][5462]={9,14,30}
link(4791,5462)
ns.foreverLoot[7070]=ns.foreverLoot[7070] or {}; ns.foreverLoot[7070][5462]={2,14,2}
link(7070,5462)
ns.foreverLoot[7079]=ns.foreverLoot[7079] or {}; ns.foreverLoot[7079][5462]={1,14,1}
link(7079,5462)
ns.foreverLoot[248699]=ns.foreverLoot[248699] or {}; ns.foreverLoot[248699][5462]={1,14,1}
link(248699,5462)
add(5465,"Land Rager",45,47,0,{[1446]={43.09,60.49,61.25,55.84,61.6,54.36}})
ns.foreverLoot[4552]=ns.foreverLoot[4552] or {}; ns.foreverLoot[4552][5465]={1,1,1}
link(4552,5465)
ns.foreverLoot[7912]=ns.foreverLoot[7912] or {}; ns.foreverLoot[7912][5465]={1,1,1}
link(7912,5465)
add(5471,"Dunemaul Ogre",45,46,0,{[1446]={38.13,57.5,39.28,51.48,39.37,70.63,41.06,70.85,41.09,57.18,41.17,74.77,41.53,55.54,45.46,66.25,45.5,64.38,47.46,63.22,47.68,65.03}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][5471]={1,8,1}
link(1645,5471)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5471]={1,8,3}
link(4338,5471)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][5471]={1,8,1}
link(4599,5471)
add(5472,"Dunemaul Enforcer",46,47,0,{[1446]={37.06,56.68,38.43,53.08,38.55,54.64,38.82,56.56,39.21,51.9,39.37,55.88,40.27,50.53,40.42,55.11,40.53,74.56,40.68,57.38,41.15,71.24,41.29,51.91,41.6,56.54,42.12,53.02,42.14,73.11,42.73,55.63,42.82,54.1,45.38,64.84,46.0,66.3,46.23,63.6,46.99,64.03,47.0,62.89,48.04,67.4}})
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][5472]={1,42,1}
link(3928,5472)
ns.foreverLoot[3968]=ns.foreverLoot[3968] or {}; ns.foreverLoot[3968][5472]={1,42,1}
link(3968,5472)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5472]={16,42,31}
link(4338,5472)
ns.foreverLoot[4638]=ns.foreverLoot[4638] or {}; ns.foreverLoot[4638][5472]={1,42,1}
link(4638,5472)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][5472]={1,42,1}
link(6149,5472)
ns.foreverLoot[8751]=ns.foreverLoot[8751] or {}; ns.foreverLoot[8751][5472]={1,42,1}
link(8751,5472)
add(5473,"Dunemaul Ogre Mage",46,47,0,{[1446]={39.76,56.24,39.95,72.58,40.21,52.03,41.0,72.53,41.44,56.31,42.62,54.43,45.35,65.97,46.34,64.27,46.82,65.33,47.29,67.53,48.07,64.92,48.4,67.75}})
ns.foreverLoot[4026]=ns.foreverLoot[4026] or {}; ns.foreverLoot[4026][5473]={1,12,1}
link(4026,5473)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5473]={6,12,13}
link(4338,5473)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][5473]={1,12,1}
link(4599,5473)
ns.foreverLoot[5216]=ns.foreverLoot[5216] or {}; ns.foreverLoot[5216][5473]={1,12,1}
link(5216,5473)
ns.foreverLoot[213544]=ns.foreverLoot[213544] or {}; ns.foreverLoot[213544][5473]={1,12,1}
link(213544,5473)
ns.foreverLoot[248695]=ns.foreverLoot[248695] or {}; ns.foreverLoot[248695][5473]={1,12,1}
link(248695,5473)
add(5474,"Dunemaul Brute",47,48,0,{[1446]={38.13,57.5,38.48,54.66,38.71,53.09,38.91,56.05,38.96,51.92,39.83,50.85,40.43,55.92,40.81,54.31,40.92,57.02,40.98,51.71,41.95,56.34,42.33,54.93,42.4,52.98,43.3,55.6,45.31,64.89,45.87,64.01,47.68,63.89}})
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][5474]={1,42,1}
link(3928,5474)
ns.foreverLoot[4021]=ns.foreverLoot[4021] or {}; ns.foreverLoot[4021][5474]={1,42,1}
link(4021,5474)
ns.foreverLoot[4023]=ns.foreverLoot[4023] or {}; ns.foreverLoot[4023][5474]={1,42,1}
link(4023,5474)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5474]={19,42,37}
link(4338,5474)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][5474]={3,42,3}
link(4599,5474)
ns.foreverLoot[248692]=ns.foreverLoot[248692] or {}; ns.foreverLoot[248692][5474]={1,42,1}
link(248692,5474)
add(5475,"Dunemaul Warlock",47,48,0,{[1446]={40.06,56.42,41.47,55.66,45.68,64.99,45.83,66.81,46.01,65.52,46.63,63.65,47.98,64.35}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5475]={4,9,6}
link(4338,5475)
add(5481,"Thistleshrub Dew Collector",47,48,0,{[1446]={27.62,67.87,28.33,62.9,28.75,64.41,28.81,66.89,28.99,65.78,29.33,62.56,29.69,66.82,30.31,64.2,31.13,65.08}})
ns.foreverLoot[765]=ns.foreverLoot[765] or {}; ns.foreverLoot[765][5481]={1,55,1}
link(765,5481)
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][5481]={3,55,3}
link(1645,5481)
ns.foreverLoot[2450]=ns.foreverLoot[2450] or {}; ns.foreverLoot[2450][5481]={1,55,1}
link(2450,5481)
ns.foreverLoot[3820]=ns.foreverLoot[3820] or {}; ns.foreverLoot[3820][5481]={1,55,1}
link(3820,5481)
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][5481]={1,55,1}
link(3928,5481)
ns.foreverLoot[3940]=ns.foreverLoot[3940] or {}; ns.foreverLoot[3940][5481]={1,55,1}
link(3940,5481)
ns.foreverLoot[4002]=ns.foreverLoot[4002] or {}; ns.foreverLoot[4002][5481]={1,55,1}
link(4002,5481)
ns.foreverLoot[4007]=ns.foreverLoot[4007] or {}; ns.foreverLoot[4007][5481]={1,55,1}
link(4007,5481)
ns.foreverLoot[4608]=ns.foreverLoot[4608] or {}; ns.foreverLoot[4608][5481]={1,55,1}
link(4608,5481)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][5481]={1,55,1}
link(6149,5481)
ns.foreverLoot[8429]=ns.foreverLoot[8429] or {}; ns.foreverLoot[8429][5481]={24,55,24}
link(8429,5481)
ns.foreverLoot[8430]=ns.foreverLoot[8430] or {}; ns.foreverLoot[8430][5481]={23,55,23}
link(8430,5481)
ns.foreverLoot[8836]=ns.foreverLoot[8836] or {}; ns.foreverLoot[8836][5481]={1,55,1}
link(8836,5481)
ns.foreverLoot[8846]=ns.foreverLoot[8846] or {}; ns.foreverLoot[8846][5481]={1,55,1}
link(8846,5481)
ns.foreverLoot[10286]=ns.foreverLoot[10286] or {}; ns.foreverLoot[10286][5481]={3,55,3}
link(10286,5481)
ns.foreverLoot[14947]=ns.foreverLoot[14947] or {}; ns.foreverLoot[14947][5481]={1,55,1}
link(14947,5481)
add(5485,"Thistleshrub Rootshaper",49,50,0,{[1446]={27.49,65.66,28.47,66.48,28.63,65.24,28.85,63.8,28.91,61.84,29.5,66.57,29.73,67.55,29.86,63.45,30.41,65.29}})
ns.foreverLoot[2449]=ns.foreverLoot[2449] or {}; ns.foreverLoot[2449][5485]={1,17,1}
link(2449,5485)
ns.foreverLoot[4608]=ns.foreverLoot[4608] or {}; ns.foreverLoot[4608][5485]={1,17,1}
link(4608,5485)
ns.foreverLoot[10286]=ns.foreverLoot[10286] or {}; ns.foreverLoot[10286][5485]={4,17,4}
link(10286,5485)
add(5490,"Gnarled Thistleshrub",48,49,0,{[1446]={28.14,65.24,28.33,64.22,28.37,68.84,28.93,67.15,28.96,66.36,29.97,64.24,30.13,62.83,30.44,66.95,30.68,65.78}})
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][5490]={3,24,3}
link(3928,5490)
ns.foreverLoot[4608]=ns.foreverLoot[4608] or {}; ns.foreverLoot[4608][5490]={2,24,2}
link(4608,5490)
ns.foreverLoot[8836]=ns.foreverLoot[8836] or {}; ns.foreverLoot[8836][5490]={1,24,1}
link(8836,5490)
ns.foreverLoot[10286]=ns.foreverLoot[10286] or {}; ns.foreverLoot[10286][5490]={1,24,1}
link(10286,5490)
ns.foreverLoot[15291]=ns.foreverLoot[15291] or {}; ns.foreverLoot[15291][5490]={1,24,1}
link(15291,5490)
add(5600,"Khan Dez'hepah",35,35,0,{[1443]={73.0,46.7}})
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][5600]={1,1,1}
link(1710,5600)
add(5615,"Wastewander Rogue",43,44,0,{[1446]={58.81,38.53,58.83,36.45,59.16,39.54,59.93,36.88,60.64,32.53,61.69,34.78,61.96,35.63,63.68,37.44,63.96,39.42,65.08,40.26,65.14,39.14,65.78,36.14}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][5615]={2,36,2}
link(1645,5615)
ns.foreverLoot[3927]=ns.foreverLoot[3927] or {}; ns.foreverLoot[3927][5615]={2,36,2}
link(3927,5615)
ns.foreverLoot[3968]=ns.foreverLoot[3968] or {}; ns.foreverLoot[3968][5615]={1,36,1}
link(3968,5615)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][5615]={4,36,6}
link(4306,5615)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5615]={11,36,17}
link(4338,5615)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][5615]={1,36,1}
link(6149,5615)
ns.foreverLoot[8399]=ns.foreverLoot[8399] or {}; ns.foreverLoot[8399][5615]={2,36,2}
link(8399,5615)
ns.foreverLoot[9298]=ns.foreverLoot[9298] or {}; ns.foreverLoot[9298][5615]={1,36,1}
link(9298,5615)
ns.foreverLoot[15597]=ns.foreverLoot[15597] or {}; ns.foreverLoot[15597][5615]={1,36,1}
link(15597,5615)
ns.foreverLoot[213547]=ns.foreverLoot[213547] or {}; ns.foreverLoot[213547][5615]={1,36,1}
link(213547,5615)
ns.foreverLoot[248693]=ns.foreverLoot[248693] or {}; ns.foreverLoot[248693][5615]={1,36,1}
link(248693,5615)
add(5616,"Wastewander Thief",40,41,0,{[1446]={59.78,24.35,60.17,22.22,60.33,23.44,60.73,24.4,60.99,23.12,62.91,33.6,63.04,32.63,63.11,29.92,63.91,30.97,64.01,29.43}})
ns.foreverLoot[3927]=ns.foreverLoot[3927] or {}; ns.foreverLoot[3927][5616]={2,22,2}
link(3927,5616)
ns.foreverLoot[4022]=ns.foreverLoot[4022] or {}; ns.foreverLoot[4022][5616]={1,22,1}
link(4022,5616)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][5616]={5,22,7}
link(4306,5616)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5616]={2,22,2}
link(4338,5616)
add(5617,"Wastewander Shadow Mage",42,43,0,{[1446]={59.03,39.23,59.1,36.88,60.09,36.92,60.6,39.1,60.83,22.92,60.93,33.08,61.22,24.69,61.79,35.17,62.74,30.04,62.77,32.81,63.44,39.87,63.54,37.79,63.74,31.0,63.81,28.97,66.2,35.01}})
ns.foreverLoot[3927]=ns.foreverLoot[3927] or {}; ns.foreverLoot[3927][5617]={1,30,1}
link(3927,5617)
ns.foreverLoot[3965]=ns.foreverLoot[3965] or {}; ns.foreverLoot[3965][5617]={1,30,1}
link(3965,5617)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][5617]={2,30,3}
link(4306,5617)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5617]={8,30,12}
link(4338,5617)
ns.foreverLoot[4422]=ns.foreverLoot[4422] or {}; ns.foreverLoot[4422][5617]={1,30,1}
link(4422,5617)
ns.foreverLoot[8397]=ns.foreverLoot[8397] or {}; ns.foreverLoot[8397][5617]={1,30,1}
link(8397,5617)
ns.foreverLoot[8749]=ns.foreverLoot[8749] or {}; ns.foreverLoot[8749][5617]={1,30,1}
link(8749,5617)
add(5618,"Wastewander Bandit",41,42,0,{[1446]={59.18,25.02,60.22,23.19,60.7,24.71,60.9,23.46,62.96,32.63,63.06,30.39,63.66,29.28,63.97,31.48,64.02,30.43,64.42,29.3,64.42,32.74,65.39,32.39}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][5618]={1,31,1}
link(1645,5618)
ns.foreverLoot[3927]=ns.foreverLoot[3927] or {}; ns.foreverLoot[3927][5618]={1,31,1}
link(3927,5618)
ns.foreverLoot[4025]=ns.foreverLoot[4025] or {}; ns.foreverLoot[4025][5618]={1,31,1}
link(4025,5618)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][5618]={6,31,7}
link(4306,5618)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5618]={8,31,10}
link(4338,5618)
ns.foreverLoot[8395]=ns.foreverLoot[8395] or {}; ns.foreverLoot[8395][5618]={2,31,2}
link(8395,5618)
ns.foreverLoot[248692]=ns.foreverLoot[248692] or {}; ns.foreverLoot[248692][5618]={1,31,1}
link(248692,5618)
add(5623,"Wastewander Assassin",44,45,0,{[1446]={58.86,36.64,58.92,38.77,59.51,39.5,60.06,37.26,60.9,31.94,61.13,39.38,61.21,33.94,61.97,35.29,63.45,38.5,64.66,40.0,65.52,37.41,65.96,36.74,66.15,34.98}})
ns.foreverLoot[3927]=ns.foreverLoot[3927] or {}; ns.foreverLoot[3927][5623]={1,23,1}
link(3927,5623)
ns.foreverLoot[4023]=ns.foreverLoot[4023] or {}; ns.foreverLoot[4023][5623]={1,23,1}
link(4023,5623)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][5623]={2,23,2}
link(4306,5623)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5623]={7,23,12}
link(4338,5623)
add(5646,"Sandfury Axe Thrower",42,44,1,{[1446]={38.71,20.41}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5646]={1,1,1}
link(4338,5646)
ns.foreverLoot[8151]=ns.foreverLoot[8151] or {}; ns.foreverLoot[8151][5646]={1,1,1}
link(8151,5646)
add(5683,"Corma Villard",22,22,0,{[1437]={50.3,12.7}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][5683]={1,1,2}
link(2592,5683)
add(5798,"Thora Feathermoon",25,25,2,{[1413]={46.8,62.0}})
ns.foreverLoot[1775]=ns.foreverLoot[1775] or {}; ns.foreverLoot[1775][5798]={1,1,1}
link(1775,5798)
ns.foreverLoot[4538]=ns.foreverLoot[4538] or {}; ns.foreverLoot[4538][5798]={1,1,1}
link(4538,5798)
ns.foreverLoot[6569]=ns.foreverLoot[6569] or {}; ns.foreverLoot[6569][5798]={1,1,1}
link(6569,5798)
add(5835,"Contremaître Grills",19,19,4,{[1413]={56.47,8.52}})
ns.foreverLoot[9768]=ns.foreverLoot[9768] or {}; ns.foreverLoot[9768][5835]={1,1,1}
link(9768,5835)
add(5836,"Ingénieur Whirleygig",19,19,4,{[1413]={56.21,8.62}})
ns.foreverLoot[285366]=ns.foreverLoot[285366] or {}; ns.foreverLoot[285366][5836]={1,1,1}
link(285366,5836)
add(5839,"Géologue Sombrefer",43,44,0,{[1427]={62.41,60.34,62.68,62.1,63.39,58.86,63.71,60.38,70.48,32.13}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][5839]={3,16,6}
link(4306,5839)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5839]={2,16,3}
link(4338,5839)
ns.foreverLoot[4419]=ns.foreverLoot[4419] or {}; ns.foreverLoot[4419][5839]={1,16,1}
link(4419,5839)
ns.foreverLoot[4601]=ns.foreverLoot[4601] or {}; ns.foreverLoot[4601][5839]={1,16,1}
link(4601,5839)
add(5840,"Dark Iron Steamsmith",46,47,0,{[1427]={37.52,47.56,37.62,50.43,38.94,49.28,39.03,50.55,40.21,49.33,40.31,47.94,40.78,44.16,41.32,42.11,42.61,51.39}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][5840]={2,24,2}
link(1645,5840)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5840]={7,24,11}
link(4338,5840)
ns.foreverLoot[4422]=ns.foreverLoot[4422] or {}; ns.foreverLoot[4422][5840]={1,24,1}
link(4422,5840)
ns.foreverLoot[4425]=ns.foreverLoot[4425] or {}; ns.foreverLoot[4425][5840]={1,24,1}
link(4425,5840)
ns.foreverLoot[4601]=ns.foreverLoot[4601] or {}; ns.foreverLoot[4601][5840]={2,24,2}
link(4601,5840)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][5840]={1,24,1}
link(6149,5840)
ns.foreverLoot[9947]=ns.foreverLoot[9947] or {}; ns.foreverLoot[9947][5840]={1,24,1}
link(9947,5840)
add(5843,"Esclave ouvrier",45,47,0,{[1427]={36.79,43.95,37.16,53.24,37.65,39.67,38.09,38.62,38.75,53.77,39.22,37.59,40.06,51.46,40.47,53.75,40.86,52.34,41.75,42.69,42.92,54.15,43.57,26.4,43.61,28.1}})
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][5843]={1,34,1}
link(3928,5843)
ns.foreverLoot[4020]=ns.foreverLoot[4020] or {}; ns.foreverLoot[4020][5843]={1,34,1}
link(4020,5843)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][5843]={9,34,15}
link(4306,5843)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5843]={7,34,12}
link(4338,5843)
ns.foreverLoot[4601]=ns.foreverLoot[4601] or {}; ns.foreverLoot[4601][5843]={2,34,2}
link(4601,5843)
ns.foreverLoot[10060]=ns.foreverLoot[10060] or {}; ns.foreverLoot[10060][5843]={1,34,1}
link(10060,5843)
add(5844,"Dark Iron Slaver",45,46,0,{[1427]={33.26,44.9,35.22,45.26,37.06,44.15,37.6,58.5,37.7,39.7,38.06,47.43,38.26,38.52,38.29,32.09,38.59,37.74,38.81,50.23,39.02,45.03,39.79,50.96,40.53,53.43,40.64,49.47,41.24,28.61,41.26,54.28,41.37,27.2,41.92,41.94,41.92,58.19,42.44,51.13,42.67,33.71,42.94,24.78,42.97,40.93,43.04,39.5,43.35,27.9,44.04,31.25,44.06,24.6,44.34,39.67,45.44,39.56,45.66,30.35,46.58,53.47,48.07,51.73,49.52,49.41}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][5844]={1,60,1}
link(1645,5844)
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][5844]={3,60,3}
link(3928,5844)
ns.foreverLoot[4018]=ns.foreverLoot[4018] or {}; ns.foreverLoot[4018][5844]={1,60,1}
link(4018,5844)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5844]={17,60,34}
link(4338,5844)
ns.foreverLoot[4422]=ns.foreverLoot[4422] or {}; ns.foreverLoot[4422][5844]={1,60,1}
link(4422,5844)
ns.foreverLoot[4601]=ns.foreverLoot[4601] or {}; ns.foreverLoot[4601][5844]={7,60,7}
link(4601,5844)
ns.foreverLoot[8749]=ns.foreverLoot[8749] or {}; ns.foreverLoot[8749][5844]={2,60,2}
link(8749,5844)
ns.foreverLoot[8750]=ns.foreverLoot[8750] or {}; ns.foreverLoot[8750][5844]={1,60,1}
link(8750,5844)
ns.foreverLoot[10088]=ns.foreverLoot[10088] or {}; ns.foreverLoot[10088][5844]={1,60,1}
link(10088,5844)
ns.foreverLoot[21547]=ns.foreverLoot[21547] or {}; ns.foreverLoot[21547][5844]={1,60,1}
link(21547,5844)
ns.foreverLoot[262890]=ns.foreverLoot[262890] or {}; ns.foreverLoot[262890][5844]={1,60,1}
link(262890,5844)
add(5846,"Sous-chef Sombrefer",47,48,0,{[1427]={34.42,46.18,35.88,41.85,37.0,43.86,37.72,39.54,38.07,50.35,38.43,38.27,38.69,45.18,39.06,33.23,39.69,32.45,40.1,50.1,40.34,44.03,40.4,29.88,40.46,53.82,40.67,51.95,40.88,49.66,41.29,28.63,41.37,27.2,41.51,54.46,42.15,41.47,42.15,55.4,42.59,33.36,42.67,35.97,43.37,27.82,43.73,23.77,43.9,31.3,44.66,36.65,44.69,54.27,44.74,51.9,45.08,39.8,45.33,30.55,46.03,37.44,46.06,28.06,47.79,43.88}})
ns.foreverLoot[4000]=ns.foreverLoot[4000] or {}; ns.foreverLoot[4000][5846]={1,56,1}
link(4000,5846)
ns.foreverLoot[4002]=ns.foreverLoot[4002] or {}; ns.foreverLoot[4002][5846]={1,56,1}
link(4002,5846)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5846]={21,56,40}
link(4338,5846)
ns.foreverLoot[4422]=ns.foreverLoot[4422] or {}; ns.foreverLoot[4422][5846]={1,56,1}
link(4422,5846)
ns.foreverLoot[4601]=ns.foreverLoot[4601] or {}; ns.foreverLoot[4601][5846]={1,56,1}
link(4601,5846)
ns.foreverLoot[7910]=ns.foreverLoot[7910] or {}; ns.foreverLoot[7910][5846]={1,56,1}
link(7910,5846)
ns.foreverLoot[8750]=ns.foreverLoot[8750] or {}; ns.foreverLoot[8750][5846]={1,56,1}
link(8750,5846)
ns.foreverLoot[10202]=ns.foreverLoot[10202] or {}; ns.foreverLoot[10202][5846]={1,56,1}
link(10202,5846)
ns.foreverLoot[251439]=ns.foreverLoot[251439] or {}; ns.foreverLoot[251439][5846]={1,56,1}
link(251439,5846)
ns.foreverLoot[252859]=ns.foreverLoot[252859] or {}; ns.foreverLoot[252859][5846]={1,56,1}
link(252859,5846)
add(5850,"Elémentaire flamboyant",45,47,0,{[1427]={43.0,35.51,43.03,39.51,48.07,51.73,58.02,43.81}})
ns.foreverLoot[3857]=ns.foreverLoot[3857] or {}; ns.foreverLoot[3857][5850]={1,4,1}
link(3857,5850)
ns.foreverLoot[4787]=ns.foreverLoot[4787] or {}; ns.foreverLoot[4787][5850]={1,4,1}
link(4787,5850)
ns.foreverLoot[7068]=ns.foreverLoot[7068] or {}; ns.foreverLoot[7068][5850]={1,4,1}
link(7068,5850)
ns.foreverLoot[7077]=ns.foreverLoot[7077] or {}; ns.foreverLoot[7077][5850]={1,4,1}
link(7077,5850)
ns.foreverLoot[7546]=ns.foreverLoot[7546] or {}; ns.foreverLoot[7546][5850]={1,4,1}
link(7546,5850)
add(5853,"Golem de guerre",45,47,0,{[1427]={60.94,61.49,62.1,59.71,62.29,63.51,62.41,60.34,62.72,62.03,63.89,58.56,64.33,57.51,65.48,64.22,65.5,62.81,67.13,34.18,71.61,32.14}})
ns.foreverLoot[4552]=ns.foreverLoot[4552] or {}; ns.foreverLoot[4552][5853]={2,15,2}
link(4552,5853)
ns.foreverLoot[4554]=ns.foreverLoot[4554] or {}; ns.foreverLoot[4554][5853]={1,15,1}
link(4554,5853)
ns.foreverLoot[7912]=ns.foreverLoot[7912] or {}; ns.foreverLoot[7912][5853]={3,15,5}
link(7912,5853)
ns.foreverLoot[8150]=ns.foreverLoot[8150] or {}; ns.foreverLoot[8150][5853]={4,15,4}
link(8150,5853)
ns.foreverLoot[213544]=ns.foreverLoot[213544] or {}; ns.foreverLoot[213544][5853]={1,15,1}
link(213544,5853)
add(5854,"Heavy War Golem",47,49,0,{[1427]={31.74,46.87,31.91,51.88,32.67,46.09,33.01,52.47,33.17,44.8,34.36,49.52,34.78,42.2,35.34,60.13,35.59,44.96,35.65,41.14,36.23,61.11,36.7,63.76,37.09,43.71,37.68,41.19,38.29,46.97,39.28,44.67,39.78,49.78,40.06,43.14,40.56,54.44,40.81,44.04,41.0,42.0,41.42,41.01,41.58,64.37,41.88,54.9,42.49,43.12,44.02,42.22,44.74,39.88,45.14,64.58,45.67,36.42,45.71,56.49,47.2,38.48,47.28,44.12,47.81,41.2,49.4,41.78,50.18,37.97,50.73,38.92,53.19,58.4}})
ns.foreverLoot[3965]=ns.foreverLoot[3965] or {}; ns.foreverLoot[3965][5854]={1,68,1}
link(3965,5854)
ns.foreverLoot[4552]=ns.foreverLoot[4552] or {}; ns.foreverLoot[4552][5854]={18,68,18}
link(4552,5854)
ns.foreverLoot[4554]=ns.foreverLoot[4554] or {}; ns.foreverLoot[4554][5854]={6,68,6}
link(4554,5854)
ns.foreverLoot[4638]=ns.foreverLoot[4638] or {}; ns.foreverLoot[4638][5854]={1,68,1}
link(4638,5854)
ns.foreverLoot[7912]=ns.foreverLoot[7912] or {}; ns.foreverLoot[7912][5854]={22,68,33}
link(7912,5854)
ns.foreverLoot[8111]=ns.foreverLoot[8111] or {}; ns.foreverLoot[8111][5854]={1,68,1}
link(8111,5854)
ns.foreverLoot[8122]=ns.foreverLoot[8122] or {}; ns.foreverLoot[8122][5854]={1,68,1}
link(8122,5854)
ns.foreverLoot[8150]=ns.foreverLoot[8150] or {}; ns.foreverLoot[8150][5854]={22,68,22}
link(8150,5854)
ns.foreverLoot[15227]=ns.foreverLoot[15227] or {}; ns.foreverLoot[15227][5854]={1,68,1}
link(15227,5854)
ns.foreverLoot[248690]=ns.foreverLoot[248690] or {}; ns.foreverLoot[248690][5854]={1,68,1}
link(248690,5854)
ns.foreverLoot[248697]=ns.foreverLoot[248697] or {}; ns.foreverLoot[248697][5854]={1,68,1}
link(248697,5854)
add(5855,"Magma Elemental",46,48,0,{[1427]={24.59,53.85,27.33,54.64,29.13,74.79,30.66,64.2,30.76,74.77,31.39,65.83,31.88,44.91,32.63,70.57,35.44,75.29,37.68,41.19,38.74,40.64,42.4,39.24,46.12,37.42,46.6,61.46,47.23,38.66,47.44,40.63,52.11,72.27,53.46,45.6,56.52,55.03,56.85,81.87,58.58,74.46}})
ns.foreverLoot[4088]=ns.foreverLoot[4088] or {}; ns.foreverLoot[4088][5855]={1,10,1}
link(4088,5855)
ns.foreverLoot[4787]=ns.foreverLoot[4787] or {}; ns.foreverLoot[4787][5855]={4,10,4}
link(4787,5855)
ns.foreverLoot[7077]=ns.foreverLoot[7077] or {}; ns.foreverLoot[7077][5855]={1,10,1}
link(7077,5855)
ns.foreverLoot[262890]=ns.foreverLoot[262890] or {}; ns.foreverLoot[262890][5855]={1,10,1}
link(262890,5855)
add(5856,"Araignée verrière",43,45,0,{[1427]={61.93,51.31,62.41,54.99,63.04,51.35,63.23,52.79,64.04,50.83,65.46,48.89,65.52,45.58,65.58,38.61,65.98,34.2,67.01,51.95,67.81,44.22,68.7,44.96,69.58,50.83}})
ns.foreverLoot[1074]=ns.foreverLoot[1074] or {}; ns.foreverLoot[1074][5856]={1,13,1}
link(1074,5856)
ns.foreverLoot[4337]=ns.foreverLoot[4337] or {}; ns.foreverLoot[4337][5856]={1,13,1}
link(4337,5856)
ns.foreverLoot[4585]=ns.foreverLoot[4585] or {}; ns.foreverLoot[4585][5856]={1,13,1}
link(4585,5856)
ns.foreverLoot[10285]=ns.foreverLoot[10285] or {}; ns.foreverLoot[10285][5856]={1,13,1}
link(10285,5856)
ns.foreverLoot[12205]=ns.foreverLoot[12205] or {}; ns.foreverLoot[12205][5856]={5,13,5}
link(12205,5856)
add(5858,"Searing Lava Spider",47,49,0,{[1427]={22.28,73.05,25.08,77.91,25.87,76.08,25.97,69.34,27.08,51.88,27.29,45.99,27.37,50.07,27.41,54.32,27.47,41.14,27.56,37.98,27.76,65.08,27.87,42.39,27.97,76.86,28.0,63.78,28.1,55.14,28.81,75.48,28.82,65.46,28.98,60.96,29.59,75.17,29.96,56.2,29.99,44.63,30.08,62.2,30.19,41.67,30.34,71.44,31.35,66.02,32.53,40.28,34.26,42.93,37.06,33.66,41.0,67.6,43.37,68.47}})
ns.foreverLoot[1074]=ns.foreverLoot[1074] or {}; ns.foreverLoot[1074][5858]={8,30,8}
link(1074,5858)
ns.foreverLoot[4337]=ns.foreverLoot[4337] or {}; ns.foreverLoot[4337][5858]={6,30,6}
link(4337,5858)
ns.foreverLoot[4585]=ns.foreverLoot[4585] or {}; ns.foreverLoot[4585][5858]={13,30,13}
link(4585,5858)
ns.foreverLoot[10285]=ns.foreverLoot[10285] or {}; ns.foreverLoot[10285][5858]={2,30,2}
link(10285,5858)
ns.foreverLoot[12205]=ns.foreverLoot[12205] or {}; ns.foreverLoot[12205][5858]={12,30,12}
link(12205,5858)
ns.foreverLoot[14227]=ns.foreverLoot[14227] or {}; ns.foreverLoot[14227][5858]={4,30,8}
link(14227,5858)
ns.foreverLoot[248696]=ns.foreverLoot[248696] or {}; ns.foreverLoot[248696][5858]={1,30,1}
link(248696,5858)
add(5860,"Chamane noire du crépuscule",47,48,1,{[1427]={13.65,42.62,21.07,36.01,22.12,36.43,25.05,28.67,25.52,34.46}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5860]={1,4,3}
link(4338,5860)
ns.foreverLoot[4602]=ns.foreverLoot[4602] or {}; ns.foreverLoot[4602][5860]={1,4,1}
link(4602,5860)
add(5861,"Twilight Fire Guard",48,49,1,{[1427]={13.27,40.62,13.63,42.51,14.61,38.99,14.66,36.64,17.17,34.44,18.28,36.43,26.05,26.42,27.18,26.26,28.22,26.28}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][5861]={1,6,1}
link(1645,5861)
ns.foreverLoot[4002]=ns.foreverLoot[4002] or {}; ns.foreverLoot[4002][5861]={1,6,1}
link(4002,5861)
ns.foreverLoot[4022]=ns.foreverLoot[4022] or {}; ns.foreverLoot[4022][5861]={1,6,1}
link(4022,5861)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][5861]={2,6,6}
link(4338,5861)
ns.foreverLoot[14476]=ns.foreverLoot[14476] or {}; ns.foreverLoot[14476][5861]={1,6,1}
link(14476,5861)
add(5982,"Pourfendeur noir",46,48,0,{[1419]={46.22,19.1,50.06,16.99}})
ns.foreverLoot[1464]=ns.foreverLoot[1464] or {}; ns.foreverLoot[1464][5982]={3,4,3}
link(1464,5982)
ns.foreverLoot[3404]=ns.foreverLoot[3404] or {}; ns.foreverLoot[3404][5982]={2,4,2}
link(3404,5982)
ns.foreverLoot[5829]=ns.foreverLoot[5829] or {}; ns.foreverLoot[5829][5982]={2,4,2}
link(5829,5982)
ns.foreverLoot[8168]=ns.foreverLoot[8168] or {}; ns.foreverLoot[8168][5982]={4,4,4}
link(8168,5982)
ns.foreverLoot[8276]=ns.foreverLoot[8276] or {}; ns.foreverLoot[8276][5982]={1,4,1}
link(8276,5982)
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][5982]={1,4,1}
link(12037,5982)
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][5982]={3,4,3}
link(12207,5982)
add(5984,"Raillecroc affamée",45,46,0,{[1419]={44.93,24.14,47.1,16.79,48.4,19.73,48.66,23.76,48.81,17.69,48.91,21.38,51.05,28.98}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][5984]={1,1,1}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][5984]={3,10,3}
link(4583,5984)
ns.foreverLoot[4584]=ns.foreverLoot[4584] or {}; ns.foreverLoot[4584][5984]={3,10,3}
link(4584,5984)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][5984]={1,10,1}
link(8146,5984)
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][5984]={7,10,7}
link(12037,5984)
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][5984]={7,10,7}
link(12203,5984)
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][5984]={4,10,4}
link(12208,5984)
add(5988,"Aiguillonneur scorpok",50,51,0,{[1419]={46.16,18.45,47.42,21.26,47.48,18.59,48.66,23.83,48.73,21.23,48.81,17.69,49.63,16.76,50.92,29.03}})
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][5988]={1,5,1}
link(12037,5988)
ns.foreverLoot[19934]=ns.foreverLoot[19934] or {}; ns.foreverLoot[19934][5988]={1,5,1}
link(19934,5988)
ns.foreverLoot[19935]=ns.foreverLoot[19935] or {}; ns.foreverLoot[19935][5988]={1,5,1}
link(19935,5988)
add(5991,"Peau de cristal Rougepierre",51,52,0,{[1419]={45.01,36.68,45.2,35.67}})
ns.foreverLoot[4092]=ns.foreverLoot[4092] or {}; ns.foreverLoot[4092][5991]={1,2,1}
link(4092,5991)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][5991]={1,2,1}
link(8146,5991)
ns.foreverLoot[11387]=ns.foreverLoot[11387] or {}; ns.foreverLoot[11387][5991]={1,2,1}
link(11387,5991)
ns.foreverLoot[11389]=ns.foreverLoot[11389] or {}; ns.foreverLoot[11389][5991]={1,2,1}
link(11389,5991)
add(5993,"Sanglier infernal",52,53,0,{[1419]={45.64,38.58,45.82,48.39,47.84,37.63,50.64,37.46,51.45,54.88,52.55,41.64}})
ns.foreverLoot[2295]=ns.foreverLoot[2295] or {}; ns.foreverLoot[2295][5993]={1,4,1}
link(2295,5993)
ns.foreverLoot[3403]=ns.foreverLoot[3403] or {}; ns.foreverLoot[3403][5993]={2,4,2}
link(3403,5993)
add(6004,"Sectateur lige d'ombre",51,52,0,{[1419]={62.8,39.69,64.41,33.63,64.48,48.23,65.95,31.59,67.38,29.13,67.51,31.77}})
ns.foreverLoot[3973]=ns.foreverLoot[3973] or {}; ns.foreverLoot[3973][6004]={1,8,1}
link(3973,6004)
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][6004]={1,8,1}
link(8952,6004)
add(6005,"Nervi lige d'ombre",52,53,0,{[1419]={61.75,40.18,61.77,39.0,63.19,48.4,63.45,39.27,63.5,33.67,63.91,42.86,64.49,34.75,65.06,48.15,66.03,31.75,67.77,31.54}})
ns.foreverLoot[13824]=ns.foreverLoot[13824] or {}; ns.foreverLoot[13824][6005]={1,8,1}
link(13824,6005)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][6005]={1,8,1}
link(14047,6005)
add(6006,"Adepte lige d'ombre",52,53,0,{[1419]={61.77,39.84,63.78,39.16,64.37,48.48,65.07,34.76,66.03,31.75,67.1,31.22,67.48,29.32,68.2,30.69,69.21,31.07}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][6006]={4,11,5}
link(14047,6006)
add(6010,"Gangrechien",54,55,0,{[1419]={58.35,49.0}})
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][6010]={1,1,1}
link(4583,6010)
add(6011,"Gangregarde sentinelle",54,55,0,{[1419]={57.9,48.83}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][6011]={1,1,1}
link(14047,6011)
add(6123,"Dark Iron Spy",10,11,0,{[1426]={75.14,59.55,76.85,61.25,77.13,59.27,77.78,60.83,77.85,62.2}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][6123]={4,20,4}
link(159,6123)
ns.foreverLoot[1412]=ns.foreverLoot[1412] or {}; ns.foreverLoot[1412][6123]={1,20,1}
link(1412,6123)
ns.foreverLoot[1731]=ns.foreverLoot[1731] or {}; ns.foreverLoot[1731][6123]={1,20,1}
link(1731,6123)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][6123]={8,20,13}
link(2589,6123)
ns.foreverLoot[2642]=ns.foreverLoot[2642] or {}; ns.foreverLoot[2642][6123]={1,20,1}
link(2642,6123)
ns.foreverLoot[4540]=ns.foreverLoot[4540] or {}; ns.foreverLoot[4540][6123]={1,20,1}
link(4540,6123)
ns.foreverLoot[15925]=ns.foreverLoot[15925] or {}; ns.foreverLoot[15925][6123]={1,20,1}
link(15925,6123)
add(6124,"Captain Beld",11,11,0,{[1426]={77.86,62.36}})
ns.foreverLoot[4561]=ns.foreverLoot[4561] or {}; ns.foreverLoot[4561][6124]={1,2,1}
link(4561,6124)
add(6126,"Haldarr Trickster",45,47,0,{[1447]={19.3,62.56,19.41,60.91,20.09,63.9,20.9,60.36,21.03,62.12}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][6126]={1,3,1}
link(1645,6126)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][6126]={1,3,1}
link(4599,6126)
ns.foreverLoot[254074]=ns.foreverLoot[254074] or {}; ns.foreverLoot[254074][6126]={1,3,1}
link(254074,6126)
add(6132,"Serviteur de Tranchebauge",23,24,1,{[1413]={42.76,90.13,43.67,90.26}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][6132]={1,2,2}
link(2589,6132)
add(6135,"Claqueur Arkkoran",53,54,0,{[1447]={72.89,35.83,78.28,36.61,81.36,36.45}})
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][6135]={2,3,2}
link(7973,6135)
add(6136,"Habitant du bourbier Arkkoran",53,54,0,{[1447]={73.88,36.79,78.08,36.39}})
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][6136]={1,2,1}
link(7973,6136)
add(6167,"Matriarche chimère",28,28,0,{[1442]={31.1,73.5,33.8,74.6}})
ns.foreverLoot[6826]=ns.foreverLoot[6826] or {}; ns.foreverLoot[6826][6167]={1,1,1}
link(6826,6167)
add(6180,"Defias Raider",17,18,0,{[1436]={42.4,88.6}})
ns.foreverLoot[1179]=ns.foreverLoot[1179] or {}; ns.foreverLoot[1179][6180]={1,11,1}
link(1179,6180)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][6180]={6,11,9}
link(2589,6180)
ns.foreverLoot[4350]=ns.foreverLoot[4350] or {}; ns.foreverLoot[4350][6180]={1,11,1}
link(4350,6180)
add(6190,"Spitelash Warrior",46,47,0,{[1447]={25.51,50.85,26.86,49.92,29.08,49.75,33.9,49.92,34.0,58.23}})
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][6190]={2,2,2}
link(7973,6190)
add(6193,"Spitelash Screamer",47,48,0,{[1447]={29.82,55.42,30.69,54.84,31.97,59.22,34.12,50.22}})
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][6193]={1,2,1}
link(7973,6193)
add(6194,"Spitelash Serpent Guard",48,49,0,{[1447]={36.09,47.79,36.41,54.35}})
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][6194]={1,2,1}
link(7973,6194)
add(6195,"Spitelash Siren",51,52,0,{[1447]={34.41,50.57,35.91,47.91,36.47,55.67,37.4,50.65,37.74,49.14,43.08,61.82,44.82,56.48,45.55,54.06,45.74,59.76,45.99,38.76,46.46,39.82,46.76,59.71,48.01,51.85,48.05,57.72,48.08,53.54,48.2,59.86,48.75,49.31}})
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][6195]={5,8,5}
link(7973,6195)
ns.foreverLoot[13824]=ns.foreverLoot[13824] or {}; ns.foreverLoot[13824][6195]={1,8,1}
link(13824,6195)
ns.foreverLoot[16045]=ns.foreverLoot[16045] or {}; ns.foreverLoot[16045][6195]={1,8,1}
link(16045,6195)
add(6196,"Spitelash Myrmidon",50,51,0,{[1447]={44.0,57.96,44.49,52.99,46.04,59.6,46.38,43.71,46.5,40.32,47.33,56.43,47.57,60.02,47.94,57.67,48.35,48.41,48.42,59.0}})
ns.foreverLoot[3947]=ns.foreverLoot[3947] or {}; ns.foreverLoot[3947][6196]={1,6,1}
link(3947,6196)
ns.foreverLoot[4603]=ns.foreverLoot[4603] or {}; ns.foreverLoot[4603][6196]={2,6,6}
link(4603,6196)
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][6196]={4,6,4}
link(7973,6196)
ns.foreverLoot[15216]=ns.foreverLoot[15216] or {}; ns.foreverLoot[15216][6196]={1,6,1}
link(15216,6196)
add(6198,"Blood Elf Surveyor",51,52,0,{[1447]={55.38,29.2,56.46,28.43,56.8,29.98,57.77,27.06,58.14,24.59,58.37,29.69,59.49,30.99}})
ns.foreverLoot[10305]=ns.foreverLoot[10305] or {}; ns.foreverLoot[10305][6198]={1,1,1}
link(10305,6198)
add(6199,"Blood Elf Reclaimer",52,53,0,{[1447]={55.27,28.99,56.11,26.17,56.3,28.94,57.36,26.13,58.07,27.94,58.37,25.76,58.98,30.09}})
ns.foreverLoot[8953]=ns.foreverLoot[8953] or {}; ns.foreverLoot[8953][6199]={1,1,1}
link(8953,6199)
add(6200,"Legashi Satyr",51,52,0,{[1447]={57.32,21.43,58.37,22.57}})
ns.foreverLoot[3998]=ns.foreverLoot[3998] or {}; ns.foreverLoot[3998][6200]={1,4,1}
link(3998,6200)
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][6200]={1,4,1}
link(8952,6200)
ns.foreverLoot[12662]=ns.foreverLoot[12662] or {}; ns.foreverLoot[12662][6200]={1,4,1}
link(12662,6200)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][6200]={1,4,2}
link(14047,6200)
ns.foreverLoot[14256]=ns.foreverLoot[14256] or {}; ns.foreverLoot[14256][6200]={1,4,3}
link(14256,6200)
add(6201,"Legashi Rogue",51,53,0,{[1447]={57.26,20.82}})
ns.foreverLoot[12662]=ns.foreverLoot[12662] or {}; ns.foreverLoot[12662][6201]={1,3,1}
link(12662,6201)
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][6201]={1,3,1}
link(13446,6201)
ns.foreverLoot[13491]=ns.foreverLoot[13491] or {}; ns.foreverLoot[13491][6201]={1,3,1}
link(13491,6201)
add(6202,"Legashi Hellcaller",52,53,0,{[1447]={57.67,21.07,57.69,20.12,59.22,20.51}})
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][6202]={1,2,1}
link(8952,6202)
ns.foreverLoot[12662]=ns.foreverLoot[12662] or {}; ns.foreverLoot[12662][6202]={1,2,1}
link(12662,6202)
ns.foreverLoot[13490]=ns.foreverLoot[13490] or {}; ns.foreverLoot[13490][6202]={1,2,1}
link(13490,6202)
add(6210,"Pilleur des Basses-cavernes",24,25,1,{[1415]={43.1,53.54}})
ns.foreverLoot[1820]=ns.foreverLoot[1820] or {}; ns.foreverLoot[1820][6210]={1,1,1}
link(1820,6210)
add(6348,"Vandale des flots",52,53,0,{[1447]={52.6,41.61,53.61,42.63,61.59,32.87,65.44,35.53,65.52,33.78,67.88,32.76,68.28,38.06,71.99,35.92}})
ns.foreverLoot[3010]=ns.foreverLoot[3010] or {}; ns.foreverLoot[3010][6348]={4,17,4}
link(3010,6348)
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][6348]={4,17,4}
ns.foreverLoot[5569]=ns.foreverLoot[5569] or {}; ns.foreverLoot[5569][6348]={11,17,11}
link(5569,6348)
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][6348]={8,17,8}
link(7973,6348)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][6348]={11,17,11}
ns.foreverSkinning[8171]=ns.foreverSkinning[8171] or {}; ns.foreverSkinning[8171][6348]={1,17,1}
ns.foreverLoot[8959]=ns.foreverLoot[8959] or {}; ns.foreverLoot[8959][6348]={1,17,1}
link(8959,6348)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][6348]={1,17,3}
add(6370,"Fouilleur Makrinni",52,53,0,{[1447]={57.73,36.35,65.34,35.24,65.52,33.78,69.43,34.16}})
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][6370]={1,4,1}
link(7973,6370)
ns.foreverLoot[8959]=ns.foreverLoot[8959] or {}; ns.foreverLoot[8959][6370]={1,4,3}
link(8959,6370)
add(6377,"Thunderhead Stagwing",48,50,0,{[1447]={35.09,44.77,37.77,40.56,39.84,40.14,41.45,37.77,46.1,33.42}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][6377]={1,1,1}
ns.foreverLoot[4590]=ns.foreverLoot[4590] or {}; ns.foreverLoot[4590][6377]={1,3,1}
link(4590,6377)
ns.foreverLoot[5829]=ns.foreverLoot[5829] or {}; ns.foreverLoot[5829][6377]={1,3,1}
link(5829,6377)
add(6378,"Thunderhead Skystormer",51,52,0,{[1447]={46.11,19.93,48.08,19.18,48.65,24.49,49.17,27.56,49.63,29.24,50.84,26.96,50.84,30.4,62.7,21.27}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][6378]={5,8,5}
ns.foreverLoot[4590]=ns.foreverLoot[4590] or {}; ns.foreverLoot[4590][6378]={1,5,1}
link(4590,6378)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][6378]={2,8,2}
ns.foreverLoot[11418]=ns.foreverLoot[11418] or {}; ns.foreverLoot[11418][6378]={1,5,1}
link(11418,6378)
ns.foreverLoot[15420]=ns.foreverLoot[15420] or {}; ns.foreverLoot[15420][6378]={2,5,3}
link(15420,6378)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][6378]={1,8,2}
add(6499,"Ironhide Devilsaur",54,56,1,{[1449]={39.24,43.4,60.74,31.83}})
ns.foreverSkinning[15417]=ns.foreverSkinning[15417] or {}; ns.foreverSkinning[15417][6499]={2,2,5}
ns.foreverLoot[20015]=ns.foreverLoot[20015] or {}; ns.foreverLoot[20015][6499]={1,1,1}
link(20015,6499)
add(6503,"Stégodon à pointes",53,54,1,{[1449]={40.06,54.66}})
ns.foreverLoot[5133]=ns.foreverLoot[5133] or {}; ns.foreverLoot[5133][6503]={1,1,1}
link(5133,6503)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][6503]={1,1,2}
add(6505,"Ravasaur",48,49,0,{[1449]={59.37,80.37,59.43,64.9,60.93,69.71,61.03,72.73,62.2,67.52,62.51,65.9,63.23,75.28,63.34,58.47,63.52,76.55,64.19,74.85,65.29,71.05,66.88,73.42,68.46,72.57,69.0,75.31}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][6505]={9,15,9}
ns.foreverLoot[4587]=ns.foreverLoot[4587] or {}; ns.foreverLoot[4587][6505]={4,7,4}
link(4587,6505)
ns.foreverLoot[4588]=ns.foreverLoot[4588] or {}; ns.foreverLoot[4588][6505]={3,7,3}
link(4588,6505)
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][6505]={2,15,2}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][6505]={4,15,4}
ns.foreverLoot[12184]=ns.foreverLoot[12184] or {}; ns.foreverLoot[12184][6505]={2,7,2}
link(12184,6505)
add(6506,"Ravasaur Runner",49,50,0,{[1449]={60.72,66.64,60.98,68.26,61.12,64.04,61.12,73.0,61.29,69.67,63.08,66.75,63.49,77.05,64.26,74.54}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][6506]={10,12,10}
ns.foreverLoot[4588]=ns.foreverLoot[4588] or {}; ns.foreverLoot[4588][6506]={2,5,2}
link(4588,6506)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][6506]={1,5,1}
link(8146,6506)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][6506]={2,12,2}
ns.foreverLoot[12184]=ns.foreverLoot[12184] or {}; ns.foreverLoot[12184][6506]={4,5,4}
link(12184,6506)
add(6507,"Ravasaur Hunter",49,50,0,{[1449]={61.17,59.21,62.17,57.29,67.13,48.29,69.48,57.6,70.55,53.27,71.09,51.25,71.64,52.39}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][6507]={7,11,7}
ns.foreverLoot[4587]=ns.foreverLoot[4587] or {}; ns.foreverLoot[4587][6507]={1,5,1}
link(4587,6507)
ns.foreverLoot[4588]=ns.foreverLoot[4588] or {}; ns.foreverLoot[4588][6507]={1,5,1}
link(4588,6507)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][6507]={4,11,4}
ns.foreverLoot[12184]=ns.foreverLoot[12184] or {}; ns.foreverLoot[12184][6507]={1,5,1}
link(12184,6507)
add(6508,"Venomhide Ravasaur",50,51,0,{[1449]={62.58,57.01,62.89,58.98,63.94,54.48,64.06,52.69,65.58,46.51,66.44,47.63,67.61,49.01,68.65,57.36,70.2,55.05,70.55,53.27,71.01,51.05,71.17,52.09,71.68,49.43}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][6508]={13,17,13}
ns.foreverLoot[4587]=ns.foreverLoot[4587] or {}; ns.foreverLoot[4587][6508]={2,9,2}
link(4587,6508)
ns.foreverLoot[4588]=ns.foreverLoot[4588] or {}; ns.foreverLoot[4588][6508]={2,9,2}
link(4588,6508)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][6508]={2,9,2}
link(8146,6508)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][6508]={4,17,4}
ns.foreverLoot[12184]=ns.foreverLoot[12184] or {}; ns.foreverLoot[12184][6508]={4,9,4}
link(12184,6508)
ns.foreverLoot[20015]=ns.foreverLoot[20015] or {}; ns.foreverLoot[20015][6508]={1,9,1}
link(20015,6508)
ns.foreverLoot[248697]=ns.foreverLoot[248697] or {}; ns.foreverLoot[248697][6508]={1,9,1}
link(248697,6508)
add(6509,"Bloodpetal Lasher",48,49,0,{[1449]={56.7,37.88,61.06,41.18,63.16,39.02,64.25,31.05,64.47,28.95,65.41,28.04,66.49,28.54,68.17,30.67,73.34,37.01,73.66,69.21}})
ns.foreverLoot[3821]=ns.foreverLoot[3821] or {}; ns.foreverLoot[3821][6509]={2,11,2}
link(3821,6509)
ns.foreverLoot[4606]=ns.foreverLoot[4606] or {}; ns.foreverLoot[4606][6509]={4,11,4}
link(4606,6509)
ns.foreverLoot[4608]=ns.foreverLoot[4608] or {}; ns.foreverLoot[4608][6509]={2,11,2}
link(4608,6509)
ns.foreverLoot[8845]=ns.foreverLoot[8845] or {}; ns.foreverLoot[8845][6509]={1,11,1}
link(8845,6509)
ns.foreverLoot[10286]=ns.foreverLoot[10286] or {}; ns.foreverLoot[10286][6509]={2,11,2}
link(10286,6509)
add(6510,"Bloodpetal Flayer",51,52,0,{[1449]={42.51,26.1,43.34,29.35,44.45,27.0,45.21,24.81,45.37,66.23,45.39,29.47,45.98,22.07,46.26,67.76,48.73,62.36,52.18,21.49,52.43,13.5,53.29,30.59,53.45,15.44,54.09,13.62,55.37,23.36,55.6,24.69,55.87,15.59,57.37,25.96,60.43,45.96}})
ns.foreverLoot[4606]=ns.foreverLoot[4606] or {}; ns.foreverLoot[4606][6510]={3,11,3}
link(4606,6510)
ns.foreverLoot[4607]=ns.foreverLoot[4607] or {}; ns.foreverLoot[4607][6510]={2,11,2}
link(4607,6510)
ns.foreverLoot[4608]=ns.foreverLoot[4608] or {}; ns.foreverLoot[4608][6510]={2,11,2}
link(4608,6510)
add(6511,"Bloodpetal Thresher",49,50,0,{[1449]={57.59,36.97,61.58,27.14,63.16,32.35,63.81,30.88,64.11,29.93,64.28,28.0,64.46,33.22,65.07,26.78,67.02,26.63,67.05,29.05,67.47,30.24,68.26,24.44,68.64,21.78,68.66,29.4,70.79,31.67,71.17,28.63,73.63,32.9}})
ns.foreverLoot[765]=ns.foreverLoot[765] or {}; ns.foreverLoot[765][6511]={1,11,1}
link(765,6511)
ns.foreverLoot[3358]=ns.foreverLoot[3358] or {}; ns.foreverLoot[3358][6511]={1,11,1}
link(3358,6511)
ns.foreverLoot[3819]=ns.foreverLoot[3819] or {}; ns.foreverLoot[3819][6511]={1,11,1}
link(3819,6511)
ns.foreverLoot[4607]=ns.foreverLoot[4607] or {}; ns.foreverLoot[4607][6511]={1,11,1}
link(4607,6511)
ns.foreverLoot[8846]=ns.foreverLoot[8846] or {}; ns.foreverLoot[8846][6511]={1,11,1}
link(8846,6511)
ns.foreverLoot[10286]=ns.foreverLoot[10286] or {}; ns.foreverLoot[10286][6511]={3,11,3}
link(10286,6511)
ns.foreverLoot[12691]=ns.foreverLoot[12691] or {}; ns.foreverLoot[12691][6511]={1,11,1}
link(12691,6511)
ns.foreverLoot[14923]=ns.foreverLoot[14923] or {}; ns.foreverLoot[14923][6511]={1,11,1}
link(14923,6511)
ns.foreverLoot[213543]=ns.foreverLoot[213543] or {}; ns.foreverLoot[213543][6511]={1,11,1}
link(213543,6511)
ns.foreverLoot[262890]=ns.foreverLoot[262890] or {}; ns.foreverLoot[262890][6511]={1,11,1}
link(262890,6511)
add(6512,"Bloodpetal Trapper",52,53,0,{[1449]={27.6,32.01,27.78,42.65,28.09,37.38,28.22,33.24,31.05,31.57,32.42,23.46,33.67,22.37,34.69,22.58,35.58,43.42,36.71,24.24,38.16,28.98,38.24,46.02,39.44,21.96,39.75,24.28,39.84,53.7,39.93,26.12,40.11,23.12,40.49,38.62,40.53,34.98,40.93,21.45,41.04,44.75,41.29,24.32,41.31,31.78,41.43,54.98,41.74,42.08,41.95,48.64,42.54,25.71}})
ns.foreverLoot[765]=ns.foreverLoot[765] or {}; ns.foreverLoot[765][6512]={1,19,1}
link(765,6512)
ns.foreverLoot[785]=ns.foreverLoot[785] or {}; ns.foreverLoot[785][6512]={1,19,1}
link(785,6512)
ns.foreverLoot[4606]=ns.foreverLoot[4606] or {}; ns.foreverLoot[4606][6512]={3,19,3}
link(4606,6512)
ns.foreverLoot[4608]=ns.foreverLoot[4608] or {}; ns.foreverLoot[4608][6512]={3,19,3}
link(4608,6512)
ns.foreverLoot[8838]=ns.foreverLoot[8838] or {}; ns.foreverLoot[8838][6512]={1,19,1}
link(8838,6512)
ns.foreverLoot[8846]=ns.foreverLoot[8846] or {}; ns.foreverLoot[8846][6512]={1,19,1}
link(8846,6512)
ns.foreverLoot[10286]=ns.foreverLoot[10286] or {}; ns.foreverLoot[10286][6512]={2,19,2}
link(10286,6512)
ns.foreverLoot[248696]=ns.foreverLoot[248696] or {}; ns.foreverLoot[248696][6512]={1,19,1}
link(248696,6512)
ns.foreverLoot[281015]=ns.foreverLoot[281015] or {}; ns.foreverLoot[281015][6512]={1,19,1}
link(281015,6512)
ns.foreverLoot[281018]=ns.foreverLoot[281018] or {}; ns.foreverLoot[281018][6512]={1,19,1}
link(281018,6512)
add(6513,"Un'Goro Stomper",51,52,0,{[1449]={59.74,16.72,60.9,17.49,61.9,17.59,62.54,19.34,63.39,18.12,63.7,16.54,65.04,16.67,65.72,14.53,65.81,16.35,66.1,17.44,68.07,15.28,68.27,16.56,69.42,16.96}})
ns.foreverLoot[4099]=ns.foreverLoot[4099] or {}; ns.foreverLoot[4099][6513]={3,9,3}
link(4099,6513)
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][6513]={6,14,6}
ns.foreverLoot[4558]=ns.foreverLoot[4558] or {}; ns.foreverLoot[4558][6513]={2,9,2}
link(4558,6513)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][6513]={7,14,7}
ns.foreverSkinning[8171]=ns.foreverSkinning[8171] or {}; ns.foreverSkinning[8171][6513]={1,14,1}
add(6514,"Un'Goro Gorilla",50,51,0,{[1449]={61.02,17.13,62.45,16.63,62.55,18.07,65.62,16.14,65.64,14.66,66.21,17.48,66.73,14.38,66.78,15.52,67.24,17.35,68.24,16.74,68.48,13.03,69.09,17.56}})
ns.foreverLoot[4099]=ns.foreverLoot[4099] or {}; ns.foreverLoot[4099][6514]={8,15,8}
link(4099,6514)
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][6514]={5,13,5}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][6514]={7,13,7}
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][6514]={1,13,3}
add(6516,"Un'Goro Thunderer",52,53,0,{[1449]={61.23,17.26,62.93,16.58,63.84,16.49,65.56,16.74,66.09,15.74,66.46,17.77,67.48,16.94,67.84,15.28,68.47,16.76,68.59,13.38,68.65,14.61}})
ns.foreverLoot[4099]=ns.foreverLoot[4099] or {}; ns.foreverLoot[4099][6516]={4,5,4}
link(4099,6516)
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][6516]={9,19,9}
ns.foreverLoot[4558]=ns.foreverLoot[4558] or {}; ns.foreverLoot[4558][6516]={1,5,1}
link(4558,6516)
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][6516]={1,19,1}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][6516]={7,19,7}
ns.foreverSkinning[8171]=ns.foreverSkinning[8171] or {}; ns.foreverSkinning[8171][6516]={2,19,2}
add(6517,"Tar Beast",50,51,0,{[1449]={46.9,33.48,48.43,32.39,48.84,28.84,49.26,35.98,49.71,27.35,58.39,30.49,59.8,30.34,60.56,25.43,61.5,31.71,61.85,30.63}})
ns.foreverLoot[785]=ns.foreverLoot[785] or {}; ns.foreverLoot[785][6517]={1,10,1}
link(785,6517)
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][6517]={1,10,1}
link(1645,6517)
ns.foreverLoot[8836]=ns.foreverLoot[8836] or {}; ns.foreverLoot[8836][6517]={1,10,1}
link(8836,6517)
ns.foreverLoot[10286]=ns.foreverLoot[10286] or {}; ns.foreverLoot[10286][6517]={1,10,1}
link(10286,6517)
ns.foreverLoot[12803]=ns.foreverLoot[12803] or {}; ns.foreverLoot[12803][6517]={1,10,1}
link(12803,6517)
add(6518,"Tar Lurker",52,54,0,{[1449]={42.38,16.19,43.54,16.36,43.6,18.29,43.62,19.58,44.99,19.65,45.37,17.74,45.86,19.0,45.95,20.78,46.17,17.34,46.74,16.3,46.76,19.63,46.95,13.29,48.12,20.41,49.37,28.76,49.46,17.03,49.57,18.38,49.71,27.54,50.54,21.67,52.82,21.79}})
ns.foreverLoot[4425]=ns.foreverLoot[4425] or {}; ns.foreverLoot[4425][6518]={1,16,1}
link(4425,6518)
ns.foreverLoot[10286]=ns.foreverLoot[10286] or {}; ns.foreverLoot[10286][6518]={3,16,3}
link(10286,6518)
ns.foreverLoot[12803]=ns.foreverLoot[12803] or {}; ns.foreverLoot[12803][6518]={1,16,1}
link(12803,6518)
ns.foreverLoot[248696]=ns.foreverLoot[248696] or {}; ns.foreverLoot[248696][6518]={1,16,1}
link(248696,6518)
add(6519,"Tar Lord",53,54,0,{[1449]={41.66,20.51,42.95,22.14,43.9,16.33,44.6,20.12,44.73,15.99,44.84,18.33,45.78,15.21,46.14,17.18,46.43,19.87,48.53,13.44,49.88,21.55,50.28,23.0,50.52,19.71,51.91,24.82,52.74,26.0,53.13,21.0}})
ns.foreverLoot[10286]=ns.foreverLoot[10286] or {}; ns.foreverLoot[10286][6519]={4,15,4}
link(10286,6519)
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][6519]={1,15,1}
link(13446,6519)
add(6520,"Scorching Elemental",53,54,0,{[1449]={47.61,50.33,48.53,48.51,49.37,46.21,49.73,43.93,50.87,49.24,51.81,51.82,53.47,50.81,53.84,44.51,54.19,47.11,54.96,45.03,55.03,48.99}})
ns.foreverLoot[3857]=ns.foreverLoot[3857] or {}; ns.foreverLoot[3857][6520]={1,10,1}
link(3857,6520)
ns.foreverLoot[4787]=ns.foreverLoot[4787] or {}; ns.foreverLoot[4787][6520]={2,10,2}
link(4787,6520)
ns.foreverLoot[7068]=ns.foreverLoot[7068] or {}; ns.foreverLoot[7068][6520]={3,10,3}
link(7068,6520)
ns.foreverLoot[7078]=ns.foreverLoot[7078] or {}; ns.foreverLoot[7078][6520]={2,10,2}
link(7078,6520)
add(6521,"Living Blaze",54,55,0,{[1449]={48.23,48.91,49.55,47.93,49.71,54.49,49.85,46.81,51.08,47.45}})
ns.foreverLoot[3857]=ns.foreverLoot[3857] or {}; ns.foreverLoot[3857][6521]={1,2,1}
link(3857,6521)
ns.foreverLoot[4787]=ns.foreverLoot[4787] or {}; ns.foreverLoot[4787][6521]={1,2,1}
link(4787,6521)
ns.foreverLoot[7068]=ns.foreverLoot[7068] or {}; ns.foreverLoot[7068][6521]={1,2,1}
link(7068,6521)
add(6553,"Ravageur Gorishi",51,53,0,{[1449]={48.26,85.06,49.93,80.73,50.39,76.93}})
ns.foreverLoot[6300]=ns.foreverLoot[6300] or {}; ns.foreverLoot[6300][6553]={2,2,2}
link(6300,6553)
add(6554,"Dard Gorishi",52,53,0,{[1449]={43.73,81.18,46.15,82.67,49.92,80.74,50.46,78.23}})
ns.foreverLoot[6300]=ns.foreverLoot[6300] or {}; ns.foreverLoot[6300][6554]={1,2,1}
link(6300,6554)
add(6555,"Tunnelière Gorishi",52,53,0,{[1449]={44.34,81.61,46.81,82.79,49.24,84.95,49.46,82.83,50.2,79.57}})
ns.foreverLoot[6300]=ns.foreverLoot[6300] or {}; ns.foreverLoot[6300][6555]={1,2,1}
link(6300,6555)
add(6557,"Primal Ooze",50,52,0,{[1449]={44.75,66.7,45.84,59.94,46.88,62.62,47.34,27.12,57.72,52.92,61.13,47.51}})
ns.foreverLoot[3671]=ns.foreverLoot[3671] or {}; ns.foreverLoot[3671][6557]={1,6,1}
link(3671,6557)
ns.foreverLoot[3676]=ns.foreverLoot[3676] or {}; ns.foreverLoot[3676][6557]={2,6,2}
link(3676,6557)
ns.foreverLoot[14448]=ns.foreverLoot[14448] or {}; ns.foreverLoot[14448][6557]={1,6,1}
link(14448,6557)
ns.foreverLoot[14478]=ns.foreverLoot[14478] or {}; ns.foreverLoot[14478][6557]={1,6,1}
link(14478,6557)
ns.foreverLoot[20763]=ns.foreverLoot[20763] or {}; ns.foreverLoot[20763][6557]={2,6,2}
link(20763,6557)
ns.foreverLoot[20767]=ns.foreverLoot[20767] or {}; ns.foreverLoot[20767][6557]={1,6,1}
link(20767,6557)
add(6559,"Glutinous Ooze",52,54,0,{[1449]={28.19,37.25,32.56,43.94,33.71,44.69,36.27,40.66,37.37,43.18,38.02,35.59,38.31,65.69,38.34,31.93,38.74,33.06,39.28,38.04,40.97,46.71}})
ns.foreverLoot[3671]=ns.foreverLoot[3671] or {}; ns.foreverLoot[3671][6559]={1,7,1}
link(3671,6559)
ns.foreverLoot[20770]=ns.foreverLoot[20770] or {}; ns.foreverLoot[20770][6559]={2,7,2}
link(20770,6559)
add(7026,"Sorcier rochenoire",55,56,0,{[1428]={40.0,35.87,43.83,36.95}})
ns.foreverLoot[3948]=ns.foreverLoot[3948] or {}; ns.foreverLoot[3948][7026]={1,4,1}
link(3948,7026)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7026]={1,4,1}
link(14047,7026)
add(7028,"Blackrock Warlock",56,57,0,{[1428]={40.52,35.82,41.71,35.24,42.9,38.4}})
ns.foreverLoot[8766]=ns.foreverLoot[8766] or {}; ns.foreverLoot[8766][7028]={1,12,1}
link(8766,7028)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7028]={6,12,10}
link(14047,7028)
ns.foreverLoot[248695]=ns.foreverLoot[248695] or {}; ns.foreverLoot[248695][7028]={1,12,1}
link(248695,7028)
add(7031,"Obsidian Elemental",52,53,0,{[1428]={77.4,68.72}})
ns.foreverLoot[4784]=ns.foreverLoot[4784] or {}; ns.foreverLoot[4784][7031]={1,1,1}
link(4784,7031)
add(7032,"Greater Obsidian Elemental",55,57,0,{[1428]={39.51,45.47,62.21,33.11,64.42,29.17,70.62,32.98}})
ns.foreverLoot[4784]=ns.foreverLoot[4784] or {}; ns.foreverLoot[4784][7032]={2,2,2}
link(4784,7032)
ns.foreverLoot[7912]=ns.foreverLoot[7912] or {}; ns.foreverLoot[7912][7032]={1,2,1}
link(7912,7032)
add(7033,"Firegut Ogre",50,51,0,{[1428]={74.39,38.72,74.72,47.25,74.92,49.21,76.61,44.44,76.69,51.47,76.81,48.02,76.83,49.06,76.87,34.45,77.51,46.57,77.78,42.06,77.88,54.8,78.09,33.98,78.24,45.43,78.9,55.28,79.5,42.61,81.49,40.07,86.73,45.07}})
ns.foreverLoot[7910]=ns.foreverLoot[7910] or {}; ns.foreverLoot[7910][7033]={1,18,1}
link(7910,7033)
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][7033]={1,18,1}
link(8952,7033)
ns.foreverLoot[13055]=ns.foreverLoot[13055] or {}; ns.foreverLoot[13055][7033]={1,18,1}
link(13055,7033)
ns.foreverLoot[13443]=ns.foreverLoot[13443] or {}; ns.foreverLoot[13443][7033]={1,18,1}
link(13443,7033)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7033]={3,18,5}
link(14047,7033)
ns.foreverLoot[248699]=ns.foreverLoot[248699] or {}; ns.foreverLoot[248699][7033]={1,18,1}
link(248699,7033)
add(7034,"Firegut Ogre Mage",51,52,0,{[1428]={74.39,43.95,74.53,38.4,74.99,45.88,76.58,48.31,77.05,33.55,77.59,45.79,77.73,43.52,77.78,42.06,79.32,35.55,79.4,44.33,80.27,45.35,80.28,47.93,81.39,46.43,81.43,40.2,84.07,36.83,86.89,48.2,86.94,47.03}})
ns.foreverLoot[7910]=ns.foreverLoot[7910] or {}; ns.foreverLoot[7910][7034]={1,21,1}
link(7910,7034)
ns.foreverLoot[13443]=ns.foreverLoot[13443] or {}; ns.foreverLoot[13443][7034]={1,21,1}
link(13443,7034)
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][7034]={1,21,1}
link(13446,7034)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7034]={9,21,15}
link(14047,7034)
add(7035,"Firegut Brute",52,53,0,{[1428]={77.59,45.79,77.64,38.11,79.63,41.45,79.68,43.21,80.09,44.81,80.68,42.58,81.03,48.27,81.77,39.5,82.37,48.17,82.93,38.92,83.74,50.86,84.07,37.01,84.93,45.45}})
ns.foreverLoot[10192]=ns.foreverLoot[10192] or {}; ns.foreverLoot[10192][7035]={1,13,1}
link(10192,7035)
ns.foreverLoot[10238]=ns.foreverLoot[10238] or {}; ns.foreverLoot[10238][7035]={1,13,1}
link(10238,7035)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7035]={3,13,5}
link(14047,7035)
add(7036,"Thaurissan Spy",53,54,0,{[1428]={54.03,40.5,57.43,36.44}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7036]={1,2,2}
link(14047,7036)
add(7037,"Thaurissan Firewalker",53,55,0,{[1428]={61.73,40.94,65.77,39.96,66.57,40.65,66.57,44.02}})
ns.foreverLoot[8950]=ns.foreverLoot[8950] or {}; ns.foreverLoot[8950][7037]={1,5,1}
link(8950,7037)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7037]={1,5,1}
link(14047,7037)
ns.foreverLoot[264223]=ns.foreverLoot[264223] or {}; ns.foreverLoot[264223][7037]={1,5,1}
link(264223,7037)
add(7039,"War Reaver",53,55,0,{[1428]={54.82,40.96,55.84,34.63,56.57,40.3,57.43,36.44,58.01,39.46,59.15,36.56,60.0,40.96,61.04,38.52,61.56,40.96,62.37,43.75,63.01,34.14,64.16,42.96,64.54,39.56,65.83,39.0,66.77,40.52,67.11,39.46,67.34,38.22,67.5,43.74,68.38,36.98,70.49,38.25}})
ns.foreverLoot[3975]=ns.foreverLoot[3975] or {}; ns.foreverLoot[3975][7039]={1,30,1}
link(3975,7039)
ns.foreverLoot[4552]=ns.foreverLoot[4552] or {}; ns.foreverLoot[4552][7039]={10,30,10}
link(4552,7039)
ns.foreverLoot[4554]=ns.foreverLoot[4554] or {}; ns.foreverLoot[4554][7039]={2,30,2}
link(4554,7039)
ns.foreverLoot[7912]=ns.foreverLoot[7912] or {}; ns.foreverLoot[7912][7039]={11,30,17}
link(7912,7039)
ns.foreverLoot[8150]=ns.foreverLoot[8150] or {}; ns.foreverLoot[8150][7039]={9,30,9}
link(8150,7039)
ns.foreverLoot[10196]=ns.foreverLoot[10196] or {}; ns.foreverLoot[10196][7039]={1,30,1}
link(10196,7039)
add(7040,"Black Dragonspawn",52,53,1,{[1428]={76.65,62.42,84.0,30.27,84.37,27.06,85.7,28.22,86.45,26.34,86.46,31.6,86.74,28.04,92.01,52.89,92.65,57.71}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][7040]={4,13,6}
ns.foreverLoot[7909]=ns.foreverLoot[7909] or {}; ns.foreverLoot[7909][7040]={1,4,1}
link(7909,7040)
ns.foreverSkinning[8165]=ns.foreverSkinning[8165] or {}; ns.foreverSkinning[8165][7040]={3,13,3}
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][7040]={1,13,1}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][7040]={3,13,6}
ns.foreverSkinning[8171]=ns.foreverSkinning[8171] or {}; ns.foreverSkinning[8171][7040]={1,13,1}
ns.foreverSkinning[15416]=ns.foreverSkinning[15416] or {}; ns.foreverSkinning[15416][7040]={1,13,1}
add(7041,"Black Wyrmkin",53,54,1,{[1428]={82.51,26.97,82.7,28.92,83.74,27.67,85.12,27.38,86.12,26.5,90.0,55.1,90.39,51.99,90.44,36.4,91.03,57.02,91.54,55.14,92.83,53.81,94.01,55.33}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][7041]={2,9,4}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][7041]={4,9,6}
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][7041]={1,9,1}
link(8952,7041)
ns.foreverLoot[13821]=ns.foreverLoot[13821] or {}; ns.foreverLoot[13821][7041]={1,9,1}
link(13821,7041)
ns.foreverSkinning[15416]=ns.foreverSkinning[15416] or {}; ns.foreverSkinning[15416][7041]={3,9,3}
add(7042,"Flamescale Dragonspawn",56,57,1,{[1428]={33.4,51.21,37.98,47.72}})
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][7042]={1,1,1}
add(7044,"Black Drake",50,52,1,{[1428]={84.26,60.31,91.97,32.06}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][7044]={3,6,5}
ns.foreverLoot[4460]=ns.foreverLoot[4460] or {}; ns.foreverLoot[4460][7044]={1,3,1}
link(4460,7044)
ns.foreverLoot[4557]=ns.foreverLoot[4557] or {}; ns.foreverLoot[4557][7044]={1,3,1}
link(4557,7044)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][7044]={2,6,4}
ns.foreverLoot[10129]=ns.foreverLoot[10129] or {}; ns.foreverLoot[10129][7044]={1,3,1}
link(10129,7044)
ns.foreverSkinning[15416]=ns.foreverSkinning[15416] or {}; ns.foreverSkinning[15416][7044]={1,6,1}
add(7046,"Searscale Drake",56,58,1,{[1428]={25.84,26.33,29.26,46.03}})
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][7046]={1,1,1}
link(8146,7046)
ns.foreverSkinning[8165]=ns.foreverSkinning[8165] or {}; ns.foreverSkinning[8165][7046]={1,2,1}
ns.foreverSkinning[15416]=ns.foreverSkinning[15416] or {}; ns.foreverSkinning[15416][7046]={1,2,1}
add(7047,"Black Broodling",51,52,0,{[1428]={79.39,30.35,81.45,26.82,81.64,60.36,81.89,62.05,83.47,61.15,84.38,58.85,84.69,31.61,84.7,62.2,84.98,59.91,86.5,31.94,86.53,61.47,87.72,58.87,87.84,57.7,88.33,30.28,88.38,59.23,88.75,56.74,89.22,49.9,89.51,59.73,89.56,30.87,90.01,54.8,90.19,34.0,90.75,50.21,91.21,31.76,91.81,45.05,91.98,38.61,92.36,44.21,92.44,37.62,94.25,31.83}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][7047]={16,47,16}
ns.foreverLoot[4460]=ns.foreverLoot[4460] or {}; ns.foreverLoot[4460][7047]={3,41,3}
link(4460,7047)
ns.foreverLoot[4557]=ns.foreverLoot[4557] or {}; ns.foreverLoot[4557][7047]={4,41,4}
link(4557,7047)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][7047]={4,41,4}
link(8146,7047)
ns.foreverSkinning[8165]=ns.foreverSkinning[8165] or {}; ns.foreverSkinning[8165][7047]={2,47,2}
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][7047]={3,47,3}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][7047]={20,47,20}
ns.foreverSkinning[8171]=ns.foreverSkinning[8171] or {}; ns.foreverSkinning[8171][7047]={3,47,3}
ns.foreverLoot[10203]=ns.foreverLoot[10203] or {}; ns.foreverLoot[10203][7047]={1,41,1}
link(10203,7047)
ns.foreverLoot[15274]=ns.foreverLoot[15274] or {}; ns.foreverLoot[15274][7047]={1,41,1}
link(15274,7047)
ns.foreverLoot[15280]=ns.foreverLoot[15280] or {}; ns.foreverLoot[15280][7047]={1,41,1}
link(15280,7047)
ns.foreverSkinning[15416]=ns.foreverSkinning[15416] or {}; ns.foreverSkinning[15416][7047]={3,47,3}
ns.foreverLoot[248696]=ns.foreverLoot[248696] or {}; ns.foreverLoot[248696][7047]={1,41,1}
link(248696,7047)
ns.foreverLoot[262890]=ns.foreverLoot[262890] or {}; ns.foreverLoot[262890][7047]={1,41,1}
link(262890,7047)
ns.foreverLoot[281017]=ns.foreverLoot[281017] or {}; ns.foreverLoot[281017][7047]={1,41,1}
link(281017,7047)
add(7048,"Scalding Broodling",53,54,0,{[1428]={72.41,47.28,73.03,28.05,76.38,29.48}})
ns.foreverLoot[5758]=ns.foreverLoot[5758] or {}; ns.foreverLoot[5758][7048]={1,1,1}
link(5758,7048)
add(7069,"Moniale condamnée",58,59,1,{[1424]={13.88,83.61,14.23,79.39,15.97,77.61}})
ns.foreverLoot[262890]=ns.foreverLoot[262890] or {}; ns.foreverLoot[262890][7069]={1,1,1}
link(262890,7069)
add(7070,"Clerc condamné",59,60,1,{[1424]={16.47,81.93}})
ns.foreverLoot[8086]=ns.foreverLoot[8086] or {}; ns.foreverLoot[8086][7070]={1,1,1}
link(8086,7070)
ns.foreverLoot[8932]=ns.foreverLoot[8932] or {}; ns.foreverLoot[8932][7070]={1,1,1}
link(8932,7070)
add(7072,"Justicier maudit",59,60,1,{[1424]={14.13,83.96,15.87,84.79,16.47,81.93}})
ns.foreverLoot[10365]=ns.foreverLoot[10365] or {}; ns.foreverLoot[10365][7072]={1,1,1}
link(10365,7072)
add(7075,"Mage frémissant",58,59,1,{[1424]={13.26,80.66,16.48,82.01,16.81,83.48,17.11,80.68}})
ns.foreverLoot[10228]=ns.foreverLoot[10228] or {}; ns.foreverLoot[10228][7075]={1,2,1}
link(10228,7075)
add(7086,"Cursed Ooze",49,50,0,{[1448]={40.11,66.1,41.18,71.02,41.49,66.25,41.76,72.07,42.15,67.51}})
ns.foreverLoot[20763]=ns.foreverLoot[20763] or {}; ns.foreverLoot[20763][7086]={1,1,1}
link(20763,7086)
add(7092,"Tainted Ooze",51,52,0,{[1448]={39.56,49.32,39.73,53.83,39.8,55.43,40.26,48.28,40.58,45.89,41.03,44.67,41.58,47.05}})
ns.foreverLoot[3671]=ns.foreverLoot[3671] or {}; ns.foreverLoot[3671][7092]={2,13,2}
link(3671,7092)
ns.foreverLoot[13821]=ns.foreverLoot[13821] or {}; ns.foreverLoot[13821][7092]={1,13,1}
link(13821,7092)
ns.foreverLoot[20763]=ns.foreverLoot[20763] or {}; ns.foreverLoot[20763][7092]={2,13,2}
link(20763,7092)
ns.foreverLoot[20768]=ns.foreverLoot[20768] or {}; ns.foreverLoot[20768][7092]={3,13,3}
link(20768,7092)
ns.foreverLoot[248696]=ns.foreverLoot[248696] or {}; ns.foreverLoot[248696][7092]={1,13,1}
link(248696,7092)
add(7093,"Vile Ooze",53,53,0,{[1448]={36.67,52.75,37.51,52.15}})
ns.foreverLoot[20763]=ns.foreverLoot[20763] or {}; ns.foreverLoot[20763][7093]={1,2,1}
link(20763,7093)
ns.foreverLoot[20770]=ns.foreverLoot[20770] or {}; ns.foreverLoot[20770][7093]={1,2,1}
link(20770,7093)
add(7098,"Ironbeak Screecher",52,53,0,{[1448]={56.32,20.78,63.38,21.86}})
ns.foreverLoot[11417]=ns.foreverLoot[11417] or {}; ns.foreverLoot[11417][7098]={1,1,1}
link(11417,7098)
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][7098]={1,1,1}
link(12207,7098)
ns.foreverLoot[15420]=ns.foreverLoot[15420] or {}; ns.foreverLoot[15420][7098]={1,1,2}
link(15420,7098)
add(7099,"Ironbeak Hunter",50,51,0,{[1448]={38.33,55.33,41.37,56.81,41.57,53.38,42.48,64.8,43.15,63.16,51.65,30.1}})
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][7099]={1,1,1}
link(12207,7099)
add(7100,"Warpwood Moss Flayer",52,53,0,{[1448]={54.75,17.38,55.23,16.01,55.92,17.01,56.81,17.54,57.15,21.76,57.3,19.9,58.09,22.31,59.51,19.77}})
ns.foreverLoot[8948]=ns.foreverLoot[8948] or {}; ns.foreverLoot[8948][7100]={1,15,1}
link(8948,7100)
ns.foreverLoot[10286]=ns.foreverLoot[10286] or {}; ns.foreverLoot[10286][7100]={2,15,2}
link(10286,7100)
ns.foreverLoot[281015]=ns.foreverLoot[281015] or {}; ns.foreverLoot[281015][7100]={1,15,1}
link(281015,7100)
add(7101,"Warpwood Shredder",53,54,0,{[1448]={55.0,19.25,55.31,18.02,55.55,16.59,57.15,17.87,57.16,21.8,57.29,19.57,58.49,22.42,58.88,21.18}})
ns.foreverLoot[3821]=ns.foreverLoot[3821] or {}; ns.foreverLoot[3821][7101]={1,19,1}
link(3821,7101)
ns.foreverLoot[10286]=ns.foreverLoot[10286] or {}; ns.foreverLoot[10286][7101]={5,19,5}
link(10286,7101)
ns.foreverLoot[10305]=ns.foreverLoot[10305] or {}; ns.foreverLoot[10305][7101]={1,19,1}
link(10305,7101)
ns.foreverLoot[12803]=ns.foreverLoot[12803] or {}; ns.foreverLoot[12803][7101]={3,19,3}
link(12803,7101)
add(7105,"Jadefire Satyr",49,50,0,{[1448]={40.96,86.12,42.26,86.88,42.62,83.23,42.85,85.99}})
ns.foreverLoot[3940]=ns.foreverLoot[3940] or {}; ns.foreverLoot[3940][7105]={1,9,1}
link(3940,7105)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7105]={4,9,9}
link(4338,7105)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][7105]={1,9,1}
link(4599,7105)
ns.foreverLoot[8750]=ns.foreverLoot[8750] or {}; ns.foreverLoot[8750][7105]={1,9,1}
link(8750,7105)
ns.foreverLoot[12662]=ns.foreverLoot[12662] or {}; ns.foreverLoot[12662][7105]={1,9,1}
link(12662,7105)
add(7106,"Jadefire Rogue",50,51,0,{[1448]={33.05,66.6,33.9,66.59,35.58,66.71,36.98,69.07,37.08,67.98,37.2,65.99}})
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][7106]={1,18,1}
link(3928,7106)
ns.foreverLoot[4024]=ns.foreverLoot[4024] or {}; ns.foreverLoot[4024][7106]={1,18,1}
link(4024,7106)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7106]={5,18,7}
link(4338,7106)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][7106]={1,18,1}
link(4599,7106)
ns.foreverLoot[13491]=ns.foreverLoot[13491] or {}; ns.foreverLoot[13491][7106]={1,18,1}
link(13491,7106)
add(7107,"Jadefire Trickster",52,53,0,{[1448]={36.55,56.03,39.24,22.22,40.79,20.18,41.08,19.11,42.12,19.26,42.18,14.74}})
ns.foreverLoot[12662]=ns.foreverLoot[12662] or {}; ns.foreverLoot[12662][7107]={1,9,1}
link(12662,7107)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7107]={2,9,2}
link(14047,7107)
add(7108,"Jadefire Betrayer",52,53,0,{[1448]={39.27,22.2,40.79,20.18,41.03,19.03,42.2,19.16,42.63,20.33}})
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][7108]={1,11,1}
link(8952,7108)
ns.foreverLoot[12662]=ns.foreverLoot[12662] or {}; ns.foreverLoot[12662][7108]={2,11,2}
link(12662,7108)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7108]={2,11,3}
link(14047,7108)
ns.foreverLoot[14256]=ns.foreverLoot[14256] or {}; ns.foreverLoot[14256][7108]={1,11,2}
link(14256,7108)
add(7109,"Jadefire Felsworn",50,51,0,{[1448]={33.03,66.68,34.87,66.56,36.84,68.49,37.41,66.14,40.04,85.78,41.14,86.11,41.97,86.93,42.87,85.99,42.94,83.82}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][7109]={1,27,1}
link(1645,7109)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7109]={11,27,19}
link(4338,7109)
ns.foreverLoot[4599]=ns.foreverLoot[4599] or {}; ns.foreverLoot[4599][7109]={1,27,1}
link(4599,7109)
ns.foreverLoot[12662]=ns.foreverLoot[12662] or {}; ns.foreverLoot[12662][7109]={1,27,1}
link(12662,7109)
ns.foreverLoot[14256]=ns.foreverLoot[14256] or {}; ns.foreverLoot[14256][7109]={1,27,2}
link(14256,7109)
add(7110,"Jadefire Shadowstalker",51,52,0,{[1448]={31.75,65.47,32.95,66.72,34.78,66.53,36.98,68.8,37.09,67.13,37.28,65.98}})
ns.foreverLoot[3998]=ns.foreverLoot[3998] or {}; ns.foreverLoot[3998][7110]={1,14,1}
link(3998,7110)
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][7110]={1,14,1}
link(8952,7110)
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][7110]={1,14,1}
link(13446,7110)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7110]={4,14,5}
link(14047,7110)
ns.foreverLoot[14915]=ns.foreverLoot[14915] or {}; ns.foreverLoot[14915][7110]={1,14,1}
link(14915,7110)
add(7111,"Jadefire Hellcaller",53,54,0,{[1448]={39.43,20.88,39.76,22.22,41.18,19.03,41.18,20.48,42.26,14.72}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7111]={1,7,2}
link(14047,7111)
add(7112,"Jaedenar Cultist",51,52,0,{[1448]={35.43,60.06,36.29,61.24,38.18,60.44,38.4,61.69,38.67,58.62}})
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][7112]={3,13,3}
link(8952,7112)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7112]={4,13,6}
link(14047,7112)
ns.foreverLoot[248697]=ns.foreverLoot[248697] or {}; ns.foreverLoot[248697][7112]={1,13,1}
link(248697,7112)
add(7113,"Jaedenar Guardian",50,51,0,{[1448]={34.83,60.31,35.39,58.79,35.44,58.12,35.84,60.56,37.03,60.93,38.37,60.29,38.58,58.0,38.8,58.93,39.17,59.83}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7113]={8,21,16}
link(4338,7113)
ns.foreverLoot[4422]=ns.foreverLoot[4422] or {}; ns.foreverLoot[4422][7113]={1,21,1}
link(4422,7113)
ns.foreverLoot[13821]=ns.foreverLoot[13821] or {}; ns.foreverLoot[13821][7113]={1,21,1}
link(13821,7113)
add(7114,"Jaedenar Enforcer",52,53,0,{[1448]={35.54,57.31,36.25,51.89,36.52,55.91,37.16,53.92,37.42,54.82,38.81,49.92}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7114]={5,10,9}
link(14047,7114)
ns.foreverLoot[14962]=ns.foreverLoot[14962] or {}; ns.foreverLoot[14962][7114]={1,10,1}
link(14962,7114)
add(7115,"Jaedenar Adept",51,52,0,{[1448]={34.92,59.1,35.39,60.28,36.66,61.15,38.1,61.04,38.9,58.0,38.9,61.96,39.06,60.2}})
ns.foreverLoot[7909]=ns.foreverLoot[7909] or {}; ns.foreverLoot[7909][7115]={1,13,1}
link(7909,7115)
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][7115]={1,13,1}
link(8952,7115)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7115]={5,13,7}
link(14047,7115)
add(7118,"Jaedenar Darkweaver",53,54,0,{[1448]={35.63,57.18,36.15,56.04,37.0,53.45,37.41,54.67,37.58,52.49,38.02,53.99,38.33,50.57,39.47,47.05,39.8,48.4}})
ns.foreverLoot[8766]=ns.foreverLoot[8766] or {}; ns.foreverLoot[8766][7118]={1,14,1}
link(8766,7118)
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][7118]={2,14,2}
link(8952,7118)
ns.foreverLoot[13443]=ns.foreverLoot[13443] or {}; ns.foreverLoot[13443][7118]={1,14,1}
link(13443,7118)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7118]={6,14,10}
link(14047,7118)
ns.foreverLoot[15237]=ns.foreverLoot[15237] or {}; ns.foreverLoot[15237][7118]={1,14,1}
link(15237,7118)
add(7120,"Jaedenar Warlock",53,54,0,{[1448]={35.52,57.2,35.72,46.2,36.47,55.41,36.91,54.93,37.25,53.07,37.51,50.9,37.85,54.33,38.46,50.18,40.06,47.92}})
ns.foreverLoot[4426]=ns.foreverLoot[4426] or {}; ns.foreverLoot[4426][7120]={1,13,1}
link(4426,7120)
ns.foreverLoot[8753]=ns.foreverLoot[8753] or {}; ns.foreverLoot[8753][7120]={1,13,1}
link(8753,7120)
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][7120]={1,13,1}
link(8952,7120)
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][7120]={1,13,1}
link(13446,7120)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7120]={1,13,2}
link(14047,7120)
add(7125,"Jaedenar Hound",50,51,0,{[1448]={35.09,60.36,35.84,60.77,38.51,61.47,38.92,60.15,39.12,59.2}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][7125]={6,9,6}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][7125]={3,6,3}
link(4583,7125)
ns.foreverLoot[4584]=ns.foreverLoot[4584] or {}; ns.foreverLoot[4584][7125]={2,6,2}
link(4584,7125)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][7125]={2,6,2}
link(8146,7125)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][7125]={3,9,3}
ns.foreverLoot[248712]=ns.foreverLoot[248712] or {}; ns.foreverLoot[248712][7125]={1,6,1}
link(248712,7125)
add(7126,"Jaedenar Hunter",52,53,0,{[1448]={35.37,58.06,35.5,57.37,36.31,56.12,36.84,55.1,36.99,50.81,37.04,53.58,37.9,54.44,38.15,50.63,38.97,49.64}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][7126]={4,13,4}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][7126]={2,6,2}
link(4583,7126)
ns.foreverLoot[4584]=ns.foreverLoot[4584] or {}; ns.foreverLoot[4584][7126]={1,6,1}
link(4584,7126)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][7126]={3,6,3}
link(8146,7126)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][7126]={9,13,9}
add(7132,"Toxic Horror",53,54,0,{[1448]={48.73,24.06,50.9,23.49}})
ns.foreverLoot[4791]=ns.foreverLoot[4791] or {}; ns.foreverLoot[4791][7132]={1,3,5}
link(4791,7132)
ns.foreverLoot[7070]=ns.foreverLoot[7070] or {}; ns.foreverLoot[7070][7132]={1,3,1}
link(7070,7132)
ns.foreverLoot[7079]=ns.foreverLoot[7079] or {}; ns.foreverLoot[7079][7132]={1,3,1}
link(7079,7132)
add(7138,"Irontree Wanderer",52,53,0,{[1448]={46.76,24.13,48.02,22.45,50.46,19.63}})
ns.foreverLoot[3972]=ns.foreverLoot[3972] or {}; ns.foreverLoot[3972][7138]={1,3,1}
link(3972,7138)
add(7139,"Irontree Stomper",52,53,0,{[1448]={44.84,23.49,46.78,24.1,47.12,22.85,48.69,21.53,48.87,20.26,49.1,18.73,50.58,20.46,50.79,19.39,51.51,21.53,53.07,21.94}})
ns.foreverLoot[10286]=ns.foreverLoot[10286] or {}; ns.foreverLoot[10286][7139]={10,28,10}
link(10286,7139)
ns.foreverLoot[12803]=ns.foreverLoot[12803] or {}; ns.foreverLoot[12803][7139]={1,28,1}
link(12803,7139)
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][7139]={1,28,1}
link(13446,7139)
ns.foreverLoot[13463]=ns.foreverLoot[13463] or {}; ns.foreverLoot[13463][7139]={1,28,1}
link(13463,7139)
ns.foreverLoot[13816]=ns.foreverLoot[13816] or {}; ns.foreverLoot[13816][7139]={1,28,1}
link(13816,7139)
ns.foreverLoot[15280]=ns.foreverLoot[15280] or {}; ns.foreverLoot[15280][7139]={1,28,1}
link(15280,7139)
add(7153,"Deadwood Warrior",48,49,0,{[1448]={46.38,90.49,46.69,88.38,46.78,92.19,47.98,92.94,48.23,93.78,48.41,89.26,48.71,91.83,48.72,90.38}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7153]={5,13,6}
link(4338,7153)
ns.foreverLoot[248699]=ns.foreverLoot[248699] or {}; ns.foreverLoot[248699][7153]={1,13,1}
link(248699,7153)
ns.foreverLoot[251440]=ns.foreverLoot[251440] or {}; ns.foreverLoot[251440][7153]={2,13,2}
link(251440,7153)
ns.foreverLoot[252866]=ns.foreverLoot[252866] or {}; ns.foreverLoot[252866][7153]={1,13,1}
link(252866,7153)
add(7154,"Deadwood Gardener",48,49,0,{[1448]={46.38,90.44,46.52,88.9,46.81,91.8,47.91,87.97,47.91,94.03,48.25,89.21,48.34,91.5,48.68,90.19,48.69,92.89}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7154]={4,11,6}
link(4338,7154)
ns.foreverLoot[4602]=ns.foreverLoot[4602] or {}; ns.foreverLoot[4602][7154]={2,11,2}
link(4602,7154)
ns.foreverLoot[4638]=ns.foreverLoot[4638] or {}; ns.foreverLoot[4638][7154]={1,11,1}
link(4638,7154)
ns.foreverLoot[249514]=ns.foreverLoot[249514] or {}; ns.foreverLoot[249514][7154]={1,11,1}
link(249514,7154)
add(7155,"Deadwood Pathfinder",49,50,0,{[1448]={46.62,90.35,47.29,88.28,48.2,94.08,48.28,89.32,48.57,91.6,48.6,93.05}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7155]={3,12,5}
link(4338,7155)
ns.foreverLoot[4602]=ns.foreverLoot[4602] or {}; ns.foreverLoot[4602][7155]={1,12,1}
link(4602,7155)
ns.foreverLoot[15387]=ns.foreverLoot[15387] or {}; ns.foreverLoot[15387][7155]={1,12,1}
link(15387,7155)
add(7156,"Deadwood Den Watcher",53,54,0,{[1448]={61.58,6.33,62.58,8.09,62.69,8.89,63.16,9.83,63.71,8.44,63.82,7.38}})
ns.foreverLoot[8083]=ns.foreverLoot[8083] or {}; ns.foreverLoot[8083][7156]={1,11,1}
link(8083,7156)
ns.foreverLoot[13824]=ns.foreverLoot[13824] or {}; ns.foreverLoot[13824][7156]={1,11,1}
link(13824,7156)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7156]={4,11,5}
link(14047,7156)
add(7157,"Deadwood Avenger",54,55,0,{[1448]={60.85,5.8,61.11,8.89,61.74,7.4,62.59,12.03,63.01,8.8,63.16,9.83,63.6,7.24}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7157]={4,11,7}
link(14047,7157)
add(7158,"Deadwood Shaman",53,54,0,{[1448]={61.5,7.48,61.57,6.3,62.4,8.89,62.77,7.38,62.89,10.39,63.09,11.58,63.57,8.3,63.69,5.96}})
ns.foreverLoot[8766]=ns.foreverLoot[8766] or {}; ns.foreverLoot[8766][7158]={1,11,1}
link(8766,7158)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7158]={3,11,4}
link(14047,7158)
add(7327,"Withered Warrior",34,35,1,{[1414]={52.98,71.18}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][7327]={1,7,1}
link(1708,7327)
ns.foreverLoot[3795]=ns.foreverLoot[3795] or {}; ns.foreverLoot[3795][7327]={1,7,1}
link(3795,7327)
ns.foreverLoot[3801]=ns.foreverLoot[3801] or {}; ns.foreverLoot[3801][7327]={1,7,1}
link(3801,7327)
ns.foreverLoot[3804]=ns.foreverLoot[3804] or {}; ns.foreverLoot[3804][7327]={1,7,1}
link(3804,7327)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][7327]={1,7,2}
link(4306,7327)
ns.foreverLoot[248686]=ns.foreverLoot[248686] or {}; ns.foreverLoot[248686][7327]={1,7,1}
link(248686,7327)
ns.foreverLoot[248710]=ns.foreverLoot[248710] or {}; ns.foreverLoot[248710][7327]={1,7,1}
link(248710,7327)
add(7332,"Withered Spearhide",34,35,1,{[1413]={48.74,93.45}})
ns.foreverLoot[1705]=ns.foreverLoot[1705] or {}; ns.foreverLoot[1705][7332]={1,17,1}
link(1705,7332)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][7332]={2,17,6}
link(2592,7332)
ns.foreverLoot[3801]=ns.foreverLoot[3801] or {}; ns.foreverLoot[3801][7332]={1,17,1}
link(3801,7332)
ns.foreverLoot[3827]=ns.foreverLoot[3827] or {}; ns.foreverLoot[3827][7332]={2,17,2}
link(3827,7332)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][7332]={3,17,6}
link(4306,7332)
ns.foreverLoot[14209]=ns.foreverLoot[14209] or {}; ns.foreverLoot[14209][7332]={1,17,1}
link(14209,7332)
ns.foreverLoot[15140]=ns.foreverLoot[15140] or {}; ns.foreverLoot[15140][7332]={1,17,1}
link(15140,7332)
ns.foreverLoot[15154]=ns.foreverLoot[15154] or {}; ns.foreverLoot[15154][7332]={2,17,2}
link(15154,7332)
add(7335,"Death's Head Geomancer",35,36,1,{[1414]={53.03,71.18}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][7335]={1,23,1}
link(1708,7335)
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][7335]={1,23,1}
link(1710,7335)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][7335]={1,23,5}
link(2592,7335)
ns.foreverLoot[3780]=ns.foreverLoot[3780] or {}; ns.foreverLoot[3780][7335]={1,23,1}
link(3780,7335)
ns.foreverLoot[3795]=ns.foreverLoot[3795] or {}; ns.foreverLoot[3795][7335]={1,23,1}
link(3795,7335)
ns.foreverLoot[3796]=ns.foreverLoot[3796] or {}; ns.foreverLoot[3796][7335]={1,23,1}
link(3796,7335)
ns.foreverLoot[3797]=ns.foreverLoot[3797] or {}; ns.foreverLoot[3797][7335]={1,23,1}
link(3797,7335)
ns.foreverLoot[3811]=ns.foreverLoot[3811] or {}; ns.foreverLoot[3811][7335]={1,23,1}
link(3811,7335)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][7335]={8,23,24}
link(4306,7335)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7335]={1,23,2}
link(4338,7335)
ns.foreverLoot[4539]=ns.foreverLoot[4539] or {}; ns.foreverLoot[4539][7335]={2,23,2}
link(4539,7335)
ns.foreverLoot[14217]=ns.foreverLoot[14217] or {}; ns.foreverLoot[14217][7335]={3,23,3}
link(14217,7335)
ns.foreverLoot[15322]=ns.foreverLoot[15322] or {}; ns.foreverLoot[15322][7335]={1,23,1}
link(15322,7335)
ns.foreverLoot[15570]=ns.foreverLoot[15570] or {}; ns.foreverLoot[15570][7335]={2,23,2}
link(15570,7335)
add(7369,"Deadwind Brute",55,56,0,{[1430]={53.52,59.41,54.44,60.73}})
ns.foreverLoot[13817]=ns.foreverLoot[13817] or {}; ns.foreverLoot[13817][7369]={1,2,1}
link(13817,7369)
add(7376,"Sky Shadow",55,56,0,{[1430]={37.21,41.02,38.49,41.99,40.36,53.48,40.85,49.56,41.78,58.44,41.79,43.09,43.26,46.27,46.23,62.8}})
ns.foreverLoot[556]=ns.foreverLoot[556] or {}; ns.foreverLoot[556][7376]={2,9,2}
link(556,7376)
ns.foreverLoot[3404]=ns.foreverLoot[3404] or {}; ns.foreverLoot[3404][7376]={4,9,6}
link(3404,7376)
ns.foreverLoot[11417]=ns.foreverLoot[11417] or {}; ns.foreverLoot[11417][7376]={1,9,1}
link(11417,7376)
ns.foreverLoot[11419]=ns.foreverLoot[11419] or {}; ns.foreverLoot[11419][7376]={2,9,2}
link(11419,7376)
ns.foreverLoot[11420]=ns.foreverLoot[11420] or {}; ns.foreverLoot[11420][7376]={2,9,2}
link(11420,7376)
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][7376]={5,9,5}
link(12037,7376)
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][7376]={4,9,4}
link(12207,7376)
ns.foreverLoot[15420]=ns.foreverLoot[15420] or {}; ns.foreverLoot[15420][7376]={4,9,6}
link(15420,7376)
ns.foreverLoot[248698]=ns.foreverLoot[248698] or {}; ns.foreverLoot[248698][7376]={1,9,1}
link(248698,7376)
ns.foreverLoot[252889]=ns.foreverLoot[252889] or {}; ns.foreverLoot[252889][7376]={1,9,1}
link(252889,7376)
add(7379,"Deadwind Ogre Mage",55,57,0,{[1430]={57.27,77.2}})
ns.foreverLoot[13821]=ns.foreverLoot[13821] or {}; ns.foreverLoot[13821][7379]={1,1,1}
link(13821,7379)
add(7438,"Winterfall Ursa",57,58,0,{[1452]={65.46,36.93,65.74,38.0,66.8,37.08,67.96,37.98,68.22,36.63,69.64,38.3}})
ns.foreverLoot[12820]=ns.foreverLoot[12820] or {}; ns.foreverLoot[12820][7438]={1,13,1}
link(12820,7438)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7438]={2,13,5}
link(14047,7438)
ns.foreverLoot[15779]=ns.foreverLoot[15779] or {}; ns.foreverLoot[15779][7438]={1,13,1}
link(15779,7438)
add(7439,"Winterfall Shaman",56,57,0,{[1452]={66.82,37.21,67.34,35.93,68.16,36.72,68.38,37.82,69.17,38.28}})
ns.foreverLoot[8766]=ns.foreverLoot[8766] or {}; ns.foreverLoot[8766][7439]={1,14,1}
link(8766,7439)
ns.foreverLoot[12820]=ns.foreverLoot[12820] or {}; ns.foreverLoot[12820][7439]={1,14,1}
link(12820,7439)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7439]={4,14,10}
link(14047,7439)
ns.foreverLoot[262890]=ns.foreverLoot[262890] or {}; ns.foreverLoot[262890][7439]={1,14,1}
link(262890,7439)
add(7440,"Winterfall Den Watcher",55,56,0,{[1452]={30.22,36.41,32.44,37.68,33.28,36.95,40.05,43.69,66.48,34.42,67.07,35.77,67.53,37.02,68.06,34.34}})
ns.foreverLoot[8084]=ns.foreverLoot[8084] or {}; ns.foreverLoot[8084][7440]={1,18,1}
link(8084,7440)
ns.foreverLoot[12820]=ns.foreverLoot[12820] or {}; ns.foreverLoot[12820][7440]={1,18,1}
link(12820,7440)
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][7440]={1,18,1}
link(13446,7440)
ns.foreverLoot[13822]=ns.foreverLoot[13822] or {}; ns.foreverLoot[13822][7440]={1,18,1}
link(13822,7440)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7440]={3,18,5}
link(14047,7440)
add(7441,"Winterfall Totemic",54,55,0,{[1452]={30.77,36.07,33.19,36.94,39.39,44.79,40.05,43.17,41.48,42.65}})
ns.foreverLoot[3998]=ns.foreverLoot[3998] or {}; ns.foreverLoot[3998][7441]={1,14,1}
link(3998,7441)
ns.foreverLoot[12820]=ns.foreverLoot[12820] or {}; ns.foreverLoot[12820][7441]={1,14,1}
link(12820,7441)
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][7441]={1,14,1}
link(13446,7441)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7441]={2,14,2}
link(14047,7441)
add(7442,"Winterfall Pathfinder",53,54,0,{[1452]={30.93,34.77,31.16,35.95,32.09,37.38,33.35,37.7,33.57,36.11,34.61,37.05,39.0,42.83,40.45,42.54,40.72,43.89,41.47,43.02}})
ns.foreverLoot[8766]=ns.foreverLoot[8766] or {}; ns.foreverLoot[8766][7442]={1,22,1}
link(8766,7442)
ns.foreverLoot[8953]=ns.foreverLoot[8953] or {}; ns.foreverLoot[8953][7442]={4,22,4}
link(8953,7442)
ns.foreverLoot[12820]=ns.foreverLoot[12820] or {}; ns.foreverLoot[12820][7442]={1,22,1}
link(12820,7442)
ns.foreverLoot[13443]=ns.foreverLoot[13443] or {}; ns.foreverLoot[13443][7442]={1,22,1}
link(13443,7442)
ns.foreverLoot[13823]=ns.foreverLoot[13823] or {}; ns.foreverLoot[13823][7442]={1,22,1}
link(13823,7442)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7442]={3,22,4}
link(14047,7442)
ns.foreverLoot[15228]=ns.foreverLoot[15228] or {}; ns.foreverLoot[15228][7442]={1,22,1}
link(15228,7442)
add(7443,"Shardtooth Mauler",55,56,0,{[1452]={52.29,32.31,58.61,34.37,59.33,33.32,59.74,36.15,61.36,31.54,63.82,35.3,64.65,29.4,65.39,32.48,66.35,28.85,66.37,30.34,66.44,31.51,66.46,27.57,66.86,48.79,67.99,31.05}})
ns.foreverLoot[3730]=ns.foreverLoot[3730] or {}; ns.foreverLoot[3730][7443]={9,16,9}
link(3730,7443)
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][7443]={5,15,5}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][7443]={7,15,7}
ns.foreverSkinning[8171]=ns.foreverSkinning[8171] or {}; ns.foreverSkinning[8171][7443]={1,15,1}
ns.foreverLoot[11408]=ns.foreverLoot[11408] or {}; ns.foreverLoot[11408][7443]={7,16,7}
link(11408,7443)
ns.foreverLoot[11409]=ns.foreverLoot[11409] or {}; ns.foreverLoot[11409][7443]={3,16,3}
link(11409,7443)
ns.foreverLoot[11410]=ns.foreverLoot[11410] or {}; ns.foreverLoot[11410][7443]={2,16,2}
link(11410,7443)
ns.foreverLoot[11411]=ns.foreverLoot[11411] or {}; ns.foreverLoot[11411][7443]={5,16,5}
link(11411,7443)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][7443]={2,15,6}
add(7444,"Shardtooth Bear",53,54,0,{[1452]={30.28,39.84,34.54,44.15,46.61,46.88,47.71,35.79,47.76,37.88,53.35,37.09,54.72,37.0}})
ns.foreverLoot[3730]=ns.foreverLoot[3730] or {}; ns.foreverLoot[3730][7444]={1,6,1}
link(3730,7444)
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][7444]={2,6,2}
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][7444]={1,6,1}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][7444]={3,6,3}
ns.foreverLoot[11408]=ns.foreverLoot[11408] or {}; ns.foreverLoot[11408][7444]={3,6,3}
link(11408,7444)
ns.foreverLoot[11409]=ns.foreverLoot[11409] or {}; ns.foreverLoot[11409][7444]={2,6,2}
link(11409,7444)
ns.foreverLoot[11411]=ns.foreverLoot[11411] or {}; ns.foreverLoot[11411][7444]={1,6,1}
link(11411,7444)
add(7445,"Elder Shardtooth",57,58,0,{[1452]={59.87,54.65,60.09,23.99,60.39,59.31,61.35,24.21,61.89,55.86}})
ns.foreverLoot[3730]=ns.foreverLoot[3730] or {}; ns.foreverLoot[3730][7445]={2,3,2}
link(3730,7445)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][7445]={3,4,3}
ns.foreverLoot[11408]=ns.foreverLoot[11408] or {}; ns.foreverLoot[11408][7445]={2,3,2}
link(11408,7445)
ns.foreverLoot[11409]=ns.foreverLoot[11409] or {}; ns.foreverLoot[11409][7445]={1,3,1}
link(11409,7445)
ns.foreverLoot[11410]=ns.foreverLoot[11410] or {}; ns.foreverLoot[11410][7445]={1,3,1}
link(11410,7445)
ns.foreverSkinning[15419]=ns.foreverSkinning[15419] or {}; ns.foreverSkinning[15419][7445]={1,4,1}
add(7447,"Fledgling Chillwind",53,55,0,{[1452]={31.18,39.29,36.78,44.06,44.84,40.75,46.26,38.61,53.37,37.44}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][7447]={1,1,1}
ns.foreverLoot[6444]=ns.foreverLoot[6444] or {}; ns.foreverLoot[6444][7447]={1,4,1}
link(6444,7447)
ns.foreverLoot[6826]=ns.foreverLoot[6826] or {}; ns.foreverLoot[6826][7447]={3,4,3}
link(6826,7447)
add(7448,"Chillwind Chimaera",55,57,0,{[1452]={61.29,41.59,62.65,34.87,64.48,29.36,65.05,31.73,65.2,24.72,65.44,28.58,65.53,30.35,65.69,33.14,66.37,30.44,66.38,31.93,66.47,27.28,66.69,28.83}})
ns.foreverLoot[6444]=ns.foreverLoot[6444] or {}; ns.foreverLoot[6444][7448]={3,18,3}
link(6444,7448)
ns.foreverLoot[6826]=ns.foreverLoot[6826] or {}; ns.foreverLoot[6826][7448]={8,18,8}
link(6826,7448)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][7448]={6,15,6}
ns.foreverSkinning[8171]=ns.foreverSkinning[8171] or {}; ns.foreverSkinning[8171][7448]={2,15,2}
ns.foreverSkinning[15423]=ns.foreverSkinning[15423] or {}; ns.foreverSkinning[15423][7448]={6,15,6}
ns.foreverLoot[248696]=ns.foreverLoot[248696] or {}; ns.foreverLoot[248696][7448]={1,18,1}
link(248696,7448)
ns.foreverSkinning[249429]=ns.foreverSkinning[249429] or {}; ns.foreverSkinning[249429][7448]={1,15,2}
add(7449,"Chillwind Ravager",57,59,0,{[1452]={58.05,24.62,58.18,19.88,59.48,19.55,59.8,25.75,60.07,26.84,60.49,23.6,60.66,60.66,61.08,20.67,61.25,57.18,62.25,22.57,62.49,55.87,63.51,54.15}})
ns.foreverLoot[6444]=ns.foreverLoot[6444] or {}; ns.foreverLoot[6444][7449]={1,9,1}
link(6444,7449)
ns.foreverLoot[6826]=ns.foreverLoot[6826] or {}; ns.foreverLoot[6826][7449]={4,9,4}
link(6826,7449)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][7449]={1,2,1}
ns.foreverSkinning[15423]=ns.foreverSkinning[15423] or {}; ns.foreverSkinning[15423][7449]={1,2,1}
add(7450,"Ragged Owlbeast",53,55,0,{[1452]={30.37,38.43,31.72,39.49,32.76,39.21,34.27,45.12,37.68,40.74,38.19,37.68,38.71,38.91,44.31,43.17,45.32,38.44,45.77,46.55,46.79,37.48,47.69,35.85,49.63,40.21,50.23,36.09,50.67,39.12,54.51,37.06}})
ns.foreverLoot[3944]=ns.foreverLoot[3944] or {}; ns.foreverLoot[3944][7450]={1,20,1}
link(3944,7450)
ns.foreverLoot[5636]=ns.foreverLoot[5636] or {}; ns.foreverLoot[5636][7450]={1,20,1}
link(5636,7450)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][7450]={1,20,1}
link(8146,7450)
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][7450]={2,20,2}
link(8952,7450)
ns.foreverLoot[11419]=ns.foreverLoot[11419] or {}; ns.foreverLoot[11419][7450]={1,20,1}
link(11419,7450)
ns.foreverLoot[11420]=ns.foreverLoot[11420] or {}; ns.foreverLoot[11420][7450]={1,20,1}
link(11420,7450)
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][7450]={10,20,10}
link(12207,7450)
ns.foreverLoot[13443]=ns.foreverLoot[13443] or {}; ns.foreverLoot[13443][7450]={1,20,1}
link(13443,7450)
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][7450]={1,20,1}
link(13446,7450)
ns.foreverLoot[15420]=ns.foreverLoot[15420] or {}; ns.foreverLoot[15420][7450]={5,20,11}
link(15420,7450)
add(7451,"Raging Owlbeast",54,56,0,{[1452]={51.47,33.96,55.13,32.44,55.95,29.13,56.51,30.09,58.43,35.11,58.75,27.35,59.14,32.86,59.45,36.95,59.57,33.96,60.28,30.28,60.39,33.65,61.06,32.61,62.27,31.75}})
ns.foreverLoot[5636]=ns.foreverLoot[5636] or {}; ns.foreverLoot[5636][7451]={1,17,1}
link(5636,7451)
ns.foreverLoot[8085]=ns.foreverLoot[8085] or {}; ns.foreverLoot[8085][7451]={1,17,1}
link(8085,7451)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][7451]={2,17,2}
link(8146,7451)
ns.foreverLoot[8766]=ns.foreverLoot[8766] or {}; ns.foreverLoot[8766][7451]={2,17,2}
link(8766,7451)
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][7451]={1,17,1}
link(8952,7451)
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][7451]={8,17,8}
link(12207,7451)
ns.foreverLoot[13443]=ns.foreverLoot[13443] or {}; ns.foreverLoot[13443][7451]={1,17,1}
link(13443,7451)
ns.foreverLoot[15420]=ns.foreverLoot[15420] or {}; ns.foreverLoot[15420][7451]={5,17,8}
link(15420,7451)
ns.foreverLoot[15693]=ns.foreverLoot[15693] or {}; ns.foreverLoot[15693][7451]={1,17,1}
link(15693,7451)
add(7452,"Crazed Owlbeast",56,57,0,{[1452]={59.25,59.58,64.9,24.51,65.06,62.16,65.26,22.19,66.09,60.17}})
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][7452]={1,5,1}
link(8146,7452)
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][7452]={4,5,4}
link(12207,7452)
ns.foreverLoot[15420]=ns.foreverLoot[15420] or {}; ns.foreverLoot[15420][7452]={1,5,1}
link(15420,7452)
ns.foreverLoot[262890]=ns.foreverLoot[262890] or {}; ns.foreverLoot[262890][7452]={1,5,1}
link(262890,7452)
add(7453,"Moontouched Owlbeast",57,58,0,{[1452]={59.02,60.68,63.47,16.01,63.48,17.71,63.56,22.3,63.93,59.73,64.56,62.58,64.91,65.06,65.02,61.1,65.06,22.02,65.09,19.85,65.34,58.04,65.4,59.95,65.59,62.72,66.13,17.99,66.5,22.14,66.69,60.02,66.78,25.06,67.71,22.95}})
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][7453]={1,16,1}
link(8952,7453)
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][7453]={6,16,6}
link(12207,7453)
ns.foreverLoot[15420]=ns.foreverLoot[15420] or {}; ns.foreverLoot[15420][7453]={9,16,17}
link(15420,7453)
add(7454,"Berserk Owlbeast",58,59,0,{[1452]={59.68,59.73,64.51,61.19,64.85,20.77,65.43,24.2,66.21,19.33,66.67,21.74,67.72,22.89}})
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][7454]={2,12,2}
link(8146,7454)
ns.foreverLoot[8766]=ns.foreverLoot[8766] or {}; ns.foreverLoot[8766][7454]={1,12,1}
link(8766,7454)
ns.foreverLoot[11419]=ns.foreverLoot[11419] or {}; ns.foreverLoot[11419][7454]={1,12,1}
link(11419,7454)
ns.foreverLoot[11420]=ns.foreverLoot[11420] or {}; ns.foreverLoot[11420][7454]={1,12,1}
link(11420,7454)
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][7454]={6,12,6}
link(12207,7454)
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][7454]={1,12,1}
link(13446,7454)
ns.foreverLoot[15420]=ns.foreverLoot[15420] or {}; ns.foreverLoot[15420][7454]={6,12,13}
link(15420,7454)
add(7455,"Winterspring Owl",54,56,0,{[1452]={57.21,37.64,57.57,30.43,58.91,31.05,59.52,34.02,59.86,36.87,62.47,32.95,62.9,45.84,63.07,33.81,63.36,48.69,63.55,43.74,64.6,29.25,64.67,33.04,65.67,26.74,66.02,54.37,66.66,51.6,66.9,29.43,66.9,49.7,67.25,31.86,68.42,31.21}})
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][7455]={2,31,2}
link(8146,7455)
ns.foreverLoot[11417]=ns.foreverLoot[11417] or {}; ns.foreverLoot[11417][7455]={13,31,13}
link(11417,7455)
ns.foreverLoot[11419]=ns.foreverLoot[11419] or {}; ns.foreverLoot[11419][7455]={2,31,2}
link(11419,7455)
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][7455]={13,31,13}
link(12207,7455)
ns.foreverLoot[13022]=ns.foreverLoot[13022] or {}; ns.foreverLoot[13022][7455]={1,31,1}
link(13022,7455)
ns.foreverLoot[14287]=ns.foreverLoot[14287] or {}; ns.foreverLoot[14287][7455]={1,31,1}
link(14287,7455)
ns.foreverLoot[15420]=ns.foreverLoot[15420] or {}; ns.foreverLoot[15420][7455]={16,31,34}
link(15420,7455)
add(7456,"Winterspring Screecher",57,59,0,{[1452]={57.96,21.25,58.08,26.79,58.46,22.58,59.29,18.41,59.48,19.55,60.31,60.47,60.91,56.69,61.28,20.97,61.29,62.31,61.42,23.9,61.85,53.92,62.89,54.13,62.99,55.22}})
ns.foreverLoot[11417]=ns.foreverLoot[11417] or {}; ns.foreverLoot[11417][7456]={3,11,3}
link(11417,7456)
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][7456]={5,11,5}
link(12207,7456)
ns.foreverLoot[15420]=ns.foreverLoot[15420] or {}; ns.foreverLoot[15420][7456]={8,11,16}
link(15420,7456)
add(7457,"Rogue Ice Thistle",53,55,0,{[1452]={33.41,43.39,43.32,38.01,44.5,36.75,45.18,38.0,47.71,37.99}})
ns.foreverLoot[3946]=ns.foreverLoot[3946] or {}; ns.foreverLoot[3946][7457]={1,5,1}
link(3946,7457)
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][7457]={1,2,1}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][7457]={1,2,1}
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][7457]={1,5,1}
link(8952,7457)
add(7458,"Ice Thistle Yeti",55,56,0,{[1452]={52.29,32.31,55.09,28.92,55.86,30.95,56.39,29.69,57.68,33.16,58.88,34.33,59.62,34.71,59.88,32.96,61.15,31.56,61.96,32.28,64.14,39.87,65.8,41.7,66.0,40.08,66.33,43.97,66.5,45.45,66.94,46.24,67.5,43.25,67.55,44.35,67.63,41.8}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][7458]={14,43,14}
ns.foreverLoot[4425]=ns.foreverLoot[4425] or {}; ns.foreverLoot[4425][7458]={1,51,1}
link(4425,7458)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][7458]={1,51,1}
link(8146,7458)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][7458]={26,43,26}
ns.foreverSkinning[8171]=ns.foreverSkinning[8171] or {}; ns.foreverSkinning[8171][7458]={2,43,2}
ns.foreverLoot[8766]=ns.foreverLoot[8766] or {}; ns.foreverLoot[8766][7458]={1,51,1}
link(8766,7458)
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][7458]={7,51,7}
link(8952,7458)
ns.foreverLoot[13443]=ns.foreverLoot[13443] or {}; ns.foreverLoot[13443][7458]={1,51,1}
link(13443,7458)
ns.foreverLoot[13818]=ns.foreverLoot[13818] or {}; ns.foreverLoot[13818][7458]={1,51,1}
link(13818,7458)
ns.foreverLoot[14468]=ns.foreverLoot[14468] or {}; ns.foreverLoot[14468][7458]={1,51,1}
link(14468,7458)
ns.foreverLoot[14855]=ns.foreverLoot[14855] or {}; ns.foreverLoot[14855][7458]={1,51,1}
link(14855,7458)
ns.foreverLoot[15391]=ns.foreverLoot[15391] or {}; ns.foreverLoot[15391][7458]={1,51,1}
link(15391,7458)
ns.foreverLoot[248695]=ns.foreverLoot[248695] or {}; ns.foreverLoot[248695][7458]={1,51,1}
link(248695,7458)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][7458]={1,43,2}
ns.foreverLoot[262890]=ns.foreverLoot[262890] or {}; ns.foreverLoot[262890][7458]={1,51,1}
link(262890,7458)
add(7459,"Ice Thistle Matriarch",56,57,0,{[1452]={64.59,40.58,65.76,43.26,66.47,41.81,66.96,44.4,67.3,42.87,68.19,41.24}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][7459]={1,6,1}
ns.foreverLoot[5759]=ns.foreverLoot[5759] or {}; ns.foreverLoot[5759][7459]={1,10,1}
link(5759,7459)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][7459]={4,6,4}
ns.foreverSkinning[8171]=ns.foreverSkinning[8171] or {}; ns.foreverSkinning[8171][7459]={1,6,1}
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][7459]={1,10,1}
link(8952,7459)
ns.foreverLoot[10308]=ns.foreverLoot[10308] or {}; ns.foreverLoot[10308][7459]={1,10,1}
link(10308,7459)
ns.foreverLoot[281015]=ns.foreverLoot[281015] or {}; ns.foreverLoot[281015][7459]={1,10,1}
link(281015,7459)
add(7460,"Ice Thistle Patriarch",57,58,0,{[1452]={64.66,40.29,65.53,41.91,65.59,43.31,66.42,44.72,66.67,41.71,68.28,41.31}})
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][7460]={3,3,3}
ns.foreverLoot[248696]=ns.foreverLoot[248696] or {}; ns.foreverLoot[248696][7460]={1,5,1}
link(248696,7460)
add(7523,"Suffering Highborne",54,55,0,{[1452]={50.27,45.49,51.49,44.66,51.51,40.66,53.24,44.29}})
ns.foreverLoot[7972]=ns.foreverLoot[7972] or {}; ns.foreverLoot[7972][7523]={1,4,1}
link(7972,7523)
ns.foreverLoot[8948]=ns.foreverLoot[8948] or {}; ns.foreverLoot[8948][7523]={1,4,1}
link(8948,7523)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7523]={1,4,1}
link(14047,7523)
add(7524,"Anguished Highborne",55,56,0,{[1452]={51.14,44.34,52.88,44.07,53.42,39.12,54.03,41.72}})
ns.foreverLoot[8766]=ns.foreverLoot[8766] or {}; ns.foreverLoot[8766][7524]={1,4,1}
link(8766,7524)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][7524]={1,4,1}
link(14047,7524)
add(7725,"Grimtotem Raider",42,43,0,{[1444]={66.99,38.74,67.04,47.26,68.0,48.2,68.4,46.4,69.89,40.16}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][7725]={1,13,1}
link(1645,7725)
ns.foreverLoot[3914]=ns.foreverLoot[3914] or {}; ns.foreverLoot[3914][7725]={1,13,1}
link(3914,7725)
ns.foreverLoot[4005]=ns.foreverLoot[4005] or {}; ns.foreverLoot[4005][7725]={1,13,1}
link(4005,7725)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][7725]={1,13,1}
link(4306,7725)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7725]={3,13,5}
link(4338,7725)
ns.foreverLoot[4601]=ns.foreverLoot[4601] or {}; ns.foreverLoot[4601][7725]={2,13,2}
link(4601,7725)
ns.foreverLoot[8749]=ns.foreverLoot[8749] or {}; ns.foreverLoot[8749][7725]={1,13,1}
link(8749,7725)
add(7726,"Grimtotem Naturalist",41,42,0,{[1444]={66.99,38.71,67.3,46.85,68.8,46.9,68.87,39.76,68.9,48.0}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][7726]={3,7,5}
link(4306,7726)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7726]={1,7,2}
link(4338,7726)
add(7727,"Grimtotem Shaman",43,44,0,{[1444]={66.3,48.3,67.0,38.79,68.1,46.0,68.8,47.3,68.85,39.58}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7727]={4,7,7}
link(4338,7727)
add(7803,"Scorpid Duneburrower",46,47,0,{[1446]={61.41,54.19}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][7803]={1,2,1}
ns.foreverSkinning[8154]=ns.foreverSkinning[8154] or {}; ns.foreverSkinning[8154][7803]={1,2,2}
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][7803]={3,7,3}
link(12037,7803)
ns.foreverLoot[19935]=ns.foreverLoot[19935] or {}; ns.foreverLoot[19935][7803]={2,7,2}
link(19935,7803)
ns.foreverLoot[19936]=ns.foreverLoot[19936] or {}; ns.foreverLoot[19936][7803]={2,7,2}
link(19936,7803)
ns.foreverLoot[255645]=ns.foreverLoot[255645] or {}; ns.foreverLoot[255645][7803]={1,7,1}
link(255645,7803)
add(7805,"Wastewander Scofflaw",45,45,0,{[1446]={66.15,35.04}})
ns.foreverLoot[3927]=ns.foreverLoot[3927] or {}; ns.foreverLoot[3927][7805]={1,3,1}
link(3927,7805)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7805]={1,3,2}
link(4338,7805)
add(7808,"Chouettard maraudeur",46,46,0,{[1425]={58.54,50.82}})
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][7808]={5,6,5}
link(12207,7808)
add(7809,"Embusquée Vilebranche",47,47,0,{[1425]={68.82,61.99}})
ns.foreverLoot[1520]=ns.foreverLoot[1520] or {}; ns.foreverLoot[1520][7809]={1,3,1}
link(1520,7809)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7809]={1,3,1}
link(4338,7809)
ns.foreverLoot[9259]=ns.foreverLoot[9259] or {}; ns.foreverLoot[9259][7809]={1,3,1}
link(9259,7809)
add(7847,"Caliph Scorpidsting",46,46,0,{[1446]={59.12,39.42,61.35,35.37}})
ns.foreverLoot[3927]=ns.foreverLoot[3927] or {}; ns.foreverLoot[3927][7847]={1,4,1}
link(3927,7847)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][7847]={1,4,2}
link(4306,7847)
add(7855,"Southsea Pirate",44,45,0,{[1446]={70.38,42.87,71.36,43.39,71.41,47.14,71.78,45.37,71.8,44.09,72.41,47.93,73.08,46.66,73.13,45.07,73.58,47.23,73.6,48.3,74.09,46.38,74.61,47.07}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][7855]={1,40,1}
link(1645,7855)
ns.foreverLoot[3927]=ns.foreverLoot[3927] or {}; ns.foreverLoot[3927][7855]={1,40,1}
link(3927,7855)
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][7855]={1,40,1}
link(3928,7855)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][7855]={4,40,7}
link(4306,7855)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7855]={11,40,17}
link(4338,7855)
ns.foreverLoot[4421]=ns.foreverLoot[4421] or {}; ns.foreverLoot[4421][7855]={1,40,1}
link(4421,7855)
ns.foreverLoot[9276]=ns.foreverLoot[9276] or {}; ns.foreverLoot[9276][7855]={6,40,6}
link(9276,7855)
ns.foreverLoot[15161]=ns.foreverLoot[15161] or {}; ns.foreverLoot[15161][7855]={1,40,1}
link(15161,7855)
ns.foreverLoot[15609]=ns.foreverLoot[15609] or {}; ns.foreverLoot[15609][7855]={1,40,1}
link(15609,7855)
add(7856,"Southsea Freebooter",44,45,0,{[1446]={69.45,42.23,71.18,42.79,71.65,45.6,71.89,47.98,72.01,43.87,72.48,48.6,72.84,46.87,72.85,45.06,73.6,48.2,73.77,46.1,76.01,45.22}})
ns.foreverLoot[3927]=ns.foreverLoot[3927] or {}; ns.foreverLoot[3927][7856]={2,58,2}
link(3927,7856)
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][7856]={1,58,1}
link(3928,7856)
ns.foreverLoot[4022]=ns.foreverLoot[4022] or {}; ns.foreverLoot[4022][7856]={1,58,1}
link(4022,7856)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][7856]={6,58,9}
link(4306,7856)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7856]={15,58,24}
link(4338,7856)
ns.foreverLoot[4637]=ns.foreverLoot[4637] or {}; ns.foreverLoot[4637][7856]={2,58,2}
link(4637,7856)
ns.foreverLoot[9260]=ns.foreverLoot[9260] or {}; ns.foreverLoot[9260][7856]={4,58,4}
link(9260,7856)
ns.foreverLoot[9276]=ns.foreverLoot[9276] or {}; ns.foreverLoot[9276][7856]={5,58,5}
link(9276,7856)
ns.foreverLoot[14906]=ns.foreverLoot[14906] or {}; ns.foreverLoot[14906][7856]={1,58,1}
link(14906,7856)
add(7857,"Southsea Dock Worker",44,45,0,{[1446]={73.41,47.12,73.53,46.19,74.7,48.59,74.71,46.87,74.99,47.47}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][7857]={1,45,1}
link(1645,7857)
ns.foreverLoot[3927]=ns.foreverLoot[3927] or {}; ns.foreverLoot[3927][7857]={1,45,1}
link(3927,7857)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][7857]={7,45,10}
link(4306,7857)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7857]={9,45,12}
link(4338,7857)
ns.foreverLoot[4421]=ns.foreverLoot[4421] or {}; ns.foreverLoot[4421][7857]={1,45,1}
link(4421,7857)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][7857]={1,45,1}
link(6149,7857)
ns.foreverLoot[8749]=ns.foreverLoot[8749] or {}; ns.foreverLoot[8749][7857]={1,45,1}
link(8749,7857)
ns.foreverLoot[9260]=ns.foreverLoot[9260] or {}; ns.foreverLoot[9260][7857]={4,45,4}
link(9260,7857)
ns.foreverLoot[9276]=ns.foreverLoot[9276] or {}; ns.foreverLoot[9276][7857]={5,45,5}
link(9276,7857)
ns.foreverLoot[15215]=ns.foreverLoot[15215] or {}; ns.foreverLoot[15215][7857]={1,45,1}
link(15215,7857)
add(7858,"Southsea Swashbuckler",44,45,0,{[1446]={72.66,47.48,72.69,46.5,73.49,46.71,73.93,48.12,74.82,46.78,74.93,45.62,76.07,45.68}})
ns.foreverLoot[3927]=ns.foreverLoot[3927] or {}; ns.foreverLoot[3927][7858]={1,56,1}
link(3927,7858)
ns.foreverLoot[3939]=ns.foreverLoot[3939] or {}; ns.foreverLoot[3939][7858]={1,56,1}
link(3939,7858)
ns.foreverLoot[3967]=ns.foreverLoot[3967] or {}; ns.foreverLoot[3967][7858]={1,56,1}
link(3967,7858)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][7858]={2,56,4}
link(4306,7858)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7858]={6,56,11}
link(4338,7858)
ns.foreverLoot[9260]=ns.foreverLoot[9260] or {}; ns.foreverLoot[9260][7858]={3,56,3}
link(9260,7858)
ns.foreverLoot[9276]=ns.foreverLoot[9276] or {}; ns.foreverLoot[9276][7858]={2,56,2}
link(9276,7858)
ns.foreverLoot[14260]=ns.foreverLoot[14260] or {}; ns.foreverLoot[14260][7858]={1,56,1}
link(14260,7858)
ns.foreverLoot[14939]=ns.foreverLoot[14939] or {}; ns.foreverLoot[14939][7858]={1,56,1}
link(14939,7858)
ns.foreverLoot[15163]=ns.foreverLoot[15163] or {}; ns.foreverLoot[15163][7858]={1,56,1}
link(15163,7858)
ns.foreverLoot[15616]=ns.foreverLoot[15616] or {}; ns.foreverLoot[15616][7858]={1,56,1}
link(15616,7858)
add(7872,"Death's Head Cultist",33,34,1,{[1413]={45.87,87.59,46.49,90.1,46.88,91.98,46.89,87.73,47.3,89.4,48.19,92.4,48.19,94.91,48.33,90.18}})
ns.foreverLoot[3786]=ns.foreverLoot[3786] or {}; ns.foreverLoot[3786][7872]={1,7,1}
link(3786,7872)
ns.foreverLoot[3794]=ns.foreverLoot[3794] or {}; ns.foreverLoot[3794][7872]={1,7,1}
link(3794,7872)
ns.foreverLoot[3804]=ns.foreverLoot[3804] or {}; ns.foreverLoot[3804][7872]={1,7,1}
link(3804,7872)
ns.foreverLoot[3864]=ns.foreverLoot[3864] or {}; ns.foreverLoot[3864][7872]={1,7,1}
link(3864,7872)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][7872]={2,7,5}
link(4306,7872)
ns.foreverLoot[15536]=ns.foreverLoot[15536] or {}; ns.foreverLoot[15536][7872]={1,7,1}
link(15536,7872)
add(7873,"Razorfen Battleguard",33,34,1,{[1413]={46.0,89.84,46.07,87.47,46.92,91.92,46.93,90.22,47.77,89.03,48.04,92.55,48.24,94.91,48.38,90.66,48.5,91.7,48.54,94.15,49.23,93.19}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][7873]={3,17,7}
link(2592,7873)
ns.foreverLoot[3787]=ns.foreverLoot[3787] or {}; ns.foreverLoot[3787][7873]={1,17,1}
link(3787,7873)
ns.foreverLoot[3794]=ns.foreverLoot[3794] or {}; ns.foreverLoot[3794][7873]={1,17,1}
link(3794,7873)
ns.foreverLoot[3797]=ns.foreverLoot[3797] or {}; ns.foreverLoot[3797][7873]={1,17,1}
link(3797,7873)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][7873]={2,17,4}
link(4306,7873)
ns.foreverLoot[14210]=ns.foreverLoot[14210] or {}; ns.foreverLoot[14210][7873]={1,17,1}
link(14210,7873)
ns.foreverLoot[15232]=ns.foreverLoot[15232] or {}; ns.foreverLoot[15232][7873]={1,17,1}
link(15232,7873)
ns.foreverLoot[15243]=ns.foreverLoot[15243] or {}; ns.foreverLoot[15243][7873]={1,17,1}
link(15243,7873)
add(7874,"Razorfen Thornweaver",33,34,1,{[1413]={45.8,89.86,45.87,87.59,46.73,91.71,46.93,87.72,47.51,88.86,48.13,92.58,48.14,90.46,48.31,94.1,48.37,88.87,48.6,89.9,48.6,95.2}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][7874]={2,10,6}
link(4306,7874)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7874]={1,10,2}
link(4338,7874)
add(7883,"Andre Firebeard",45,45,0,{[1446]={73.33,46.92,73.53,46.19}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][7883]={2,7,4}
link(4338,7883)
add(7977,"Gammerita",48,48,1,{[1425]={76.76,62.9,81.77,55.19}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][7977]={1,1,1}
ns.foreverSkinning[8167]=ns.foreverSkinning[8167] or {}; ns.foreverSkinning[8167][7977]={1,1,3}
add(8201,"Omgorn l'Egaré",50,50,4,{[1446]={44.88,65.75}})
ns.foreverLoot[10083]=ns.foreverLoot[10083] or {}; ns.foreverLoot[10083][8201]={1,1,1}
link(10083,8201)
add(8202,"Cyclok le Fol",48,48,4,{[1446]={45.19,66.19}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][8202]={1,1,2}
link(4338,8202)
ns.foreverLoot[9961]=ns.foreverLoot[9961] or {}; ns.foreverLoot[9961][8202]={1,1,1}
link(9961,8202)
add(8208,"Brûlepatte meurtrier",43,43,4,{[1446]={47.73,25.97}})
ns.foreverLoot[7488]=ns.foreverLoot[7488] or {}; ns.foreverLoot[7488][8208]={1,1,1}
link(7488,8208)
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][8208]={1,1,1}
link(12037,8208)
add(8278,"Fumar",50,50,4,{[1427]={28.79,62.02}})
ns.foreverLoot[4784]=ns.foreverLoot[4784] or {}; ns.foreverLoot[4784][8278]={1,1,1}
link(4784,8278)
ns.foreverLoot[10071]=ns.foreverLoot[10071] or {}; ns.foreverLoot[10071][8278]={1,1,1}
link(10071,8278)
add(8504,"Sentinelle Sombrefer",48,48,1,{[1427]={35.79,59.83,36.81,60.32,41.23,35.7,42.54,34.75,43.38,36.15}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][8504]={1,5,3}
link(4338,8504)
add(8521,"Horreur corrompue",56,57,0,{[1423]={62.54,26.72}})
ns.foreverLoot[4791]=ns.foreverLoot[4791] or {}; ns.foreverLoot[4791][8521]={1,1,3}
link(4791,8521)
add(8523,"Scourge Soldier",53,54,0,{[1423]={20.08,17.59,23.49,27.82,27.41,26.46,41.5,16.09}})
ns.foreverLoot[7972]=ns.foreverLoot[7972] or {}; ns.foreverLoot[7972][8523]={1,3,1}
link(7972,8523)
ns.foreverLoot[10065]=ns.foreverLoot[10065] or {}; ns.foreverLoot[10065][8523]={1,3,1}
link(10065,8523)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][8523]={1,3,1}
link(14047,8523)
add(8525,"Scourge Warder",55,56,0,{[1423]={50.93,57.82,53.88,60.47}})
ns.foreverLoot[10199]=ns.foreverLoot[10199] or {}; ns.foreverLoot[10199][8525]={1,1,1}
link(10199,8525)
add(8527,"Scourge Guard",57,58,0,{[1423]={57.04,29.71,57.86,31.77,58.01,33.71,58.84,30.72,59.08,33.35}})
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][8527]={1,5,1}
link(13446,8527)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][8527]={2,5,3}
link(14047,8527)
add(8528,"Dread Weaver",58,59,0,{[1423]={66.66,42.22,67.97,45.0,68.8,43.38}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][8528]={1,1,2}
link(14047,8528)
add(8530,"Cannibal Ghoul",54,55,0,{[1423]={15.73,25.72,30.62,20.04,31.34,25.7,32.02,19.08,35.53,27.71}})
ns.foreverLoot[8948]=ns.foreverLoot[8948] or {}; ns.foreverLoot[8948][8530]={1,1,1}
link(8948,8530)
add(8531,"Gibbering Ghoul",56,57,0,{[1423]={51.22,58.81,52.42,57.8,52.67,62.84,53.88,60.47,53.91,58.16}})
ns.foreverLoot[6530]=ns.foreverLoot[6530] or {}; ns.foreverLoot[6530][8531]={1,1,1}
link(6530,8531)
add(8532,"Diseased Flayer",58,59,0,{[1423]={57.16,28.17,57.44,29.55,59.15,33.61,66.48,42.69,67.75,44.09,69.02,37.41}})
ns.foreverLoot[6530]=ns.foreverLoot[6530] or {}; ns.foreverLoot[6530][8532]={1,5,1}
link(6530,8532)
ns.foreverLoot[7972]=ns.foreverLoot[7972] or {}; ns.foreverLoot[7972][8532]={1,5,1}
link(7972,8532)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][8532]={2,5,6}
link(14047,8532)
ns.foreverLoot[248711]=ns.foreverLoot[248711] or {}; ns.foreverLoot[248711][8532]={1,5,1}
link(248711,8532)
add(8534,"Putrid Gargoyle",54,56,0,{[1423]={16.52,58.64,35.82,66.27}})
ns.foreverLoot[4552]=ns.foreverLoot[4552] or {}; ns.foreverLoot[4552][8534]={1,2,1}
link(4552,8534)
ns.foreverLoot[262890]=ns.foreverLoot[262890] or {}; ns.foreverLoot[262890][8534]={1,2,1}
link(262890,8534)
add(8535,"Putrid Shrieker",56,58,0,{[1423]={54.86,26.28,59.09,33.59,59.21,23.28}})
ns.foreverLoot[4554]=ns.foreverLoot[4554] or {}; ns.foreverLoot[4554][8535]={1,1,1}
link(4554,8535)
add(8540,"Torn Screamer",53,55,0,{[1423]={21.42,27.09,21.49,25.01}})
ns.foreverLoot[7972]=ns.foreverLoot[7972] or {}; ns.foreverLoot[7972][8540]={1,3,1}
link(7972,8540)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][8540]={3,3,4}
link(14047,8540)
add(8543,"Stitched Horror",57,58,0,{[1423]={25.19,26.69,36.04,17.35,37.2,22.8,51.6,59.03,54.09,57.17,55.12,56.51}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][8543]={1,1,2}
link(14047,8543)
add(8554,"Chief Sharptusk Thornmantle",5,5,0,{[1412]={60.73,78.27}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][8554]={1,2,1}
link(2589,8554)
add(8555,"Crypt Fiend",53,54,0,{[1423]={5.55,31.47,6.94,30.23,7.72,29.2,8.36,27.41,10.17,26.26,12.66,25.64,15.07,25.92,37.45,19.58}})
ns.foreverLoot[1074]=ns.foreverLoot[1074] or {}; ns.foreverLoot[1074][8555]={4,11,4}
link(1074,8555)
ns.foreverLoot[4337]=ns.foreverLoot[4337] or {}; ns.foreverLoot[4337][8555]={2,11,2}
link(4337,8555)
ns.foreverLoot[4585]=ns.foreverLoot[4585] or {}; ns.foreverLoot[4585][8555]={5,11,5}
link(4585,8555)
ns.foreverLoot[10285]=ns.foreverLoot[10285] or {}; ns.foreverLoot[10285][8555]={2,11,2}
link(10285,8555)
add(8556,"Marcheur des cryptes",55,56,0,{[1423]={5.35,30.91,6.14,30.26,7.73,28.89,8.89,27.18,11.96,25.6,13.52,26.19,14.53,26.42,26.06,11.57,37.34,19.49}})
ns.foreverLoot[4585]=ns.foreverLoot[4585] or {}; ns.foreverLoot[4585][8556]={1,3,1}
link(4585,8556)
ns.foreverLoot[10285]=ns.foreverLoot[10285] or {}; ns.foreverLoot[10285][8556]={2,3,2}
link(10285,8556)
add(8557,"Crypt Horror",57,58,0,{[1423]={7.77,28.82,8.84,27.2}})
ns.foreverLoot[1074]=ns.foreverLoot[1074] or {}; ns.foreverLoot[1074][8557]={1,2,1}
link(1074,8557)
ns.foreverLoot[4585]=ns.foreverLoot[4585] or {}; ns.foreverLoot[4585][8557]={1,2,1}
link(4585,8557)
ns.foreverLoot[10285]=ns.foreverLoot[10285] or {}; ns.foreverLoot[10285][8557]={1,2,1}
link(10285,8557)
add(8561,"Mossflayer Shadowhunter",58,59,0,{[1423]={63.8,10.55,63.85,9.52,64.28,8.38}})
ns.foreverLoot[12804]=ns.foreverLoot[12804] or {}; ns.foreverLoot[12804][8561]={1,3,1}
link(12804,8561)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][8561]={2,3,3}
link(14047,8561)
add(8566,"Dark Iron Lookout",47,48,0,{[1427]={32.34,55.91,32.58,54.83,33.28,53.49,33.57,51.3,33.74,52.35,35.12,60.1,36.39,61.21,37.44,60.94,44.34,62.32,50.33,55.66,51.92,56.71,52.05,58.85,53.38,58.71}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][8566]={10,21,22}
link(4338,8566)
ns.foreverLoot[8138]=ns.foreverLoot[8138] or {}; ns.foreverLoot[8138][8566]={1,21,1}
link(8138,8566)
add(8596,"Chien pestiféré chétif",53,54,0,{[1423]={4.1,35.67,5.05,34.03,15.09,61.81,21.59,59.47,23.92,60.06,30.65,62.3,32.17,72.16,35.74,62.98,36.36,61.41,50.02,63.52}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][8596]={2,5,2}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][8596]={1,3,1}
link(4583,8596)
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][8596]={1,5,1}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][8596]={2,5,2}
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][8596]={2,3,2}
link(12203,8596)
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][8596]={3,3,3}
link(12208,8596)
add(8598,"Frenzied Plaguehound",57,58,0,{[1423]={29.23,32.57,41.16,18.25,42.15,30.13,44.94,17.53,55.32,18.65}})
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][8598]={3,3,3}
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][8598]={1,1,1}
link(12208,8598)
add(8600,"Plaguebat",53,55,0,{[1423]={4.79,42.28,6.34,46.03,7.49,48.24,15.34,58.62,16.52,58.64,23.75,59.48,29.24,62.91,35.5,62.37,35.82,66.27,40.21,59.5,44.12,63.74}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][8600]={5,8,5}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][8600]={3,8,3}
ns.foreverLoot[11395]=ns.foreverLoot[11395] or {}; ns.foreverLoot[11395][8600]={1,5,1}
link(11395,8600)
ns.foreverLoot[11402]=ns.foreverLoot[11402] or {}; ns.foreverLoot[11402][8600]={1,5,1}
link(11402,8600)
ns.foreverLoot[11403]=ns.foreverLoot[11403] or {}; ns.foreverLoot[11403][8600]={2,5,2}
link(11403,8600)
ns.foreverLoot[12223]=ns.foreverLoot[12223] or {}; ns.foreverLoot[12223][8600]={4,5,4}
link(12223,8600)
add(8602,"Monstrous Plaguebat",56,58,0,{[1423]={25.53,31.25,44.44,24.51,55.77,19.61}})
ns.foreverSkinning[8171]=ns.foreverSkinning[8171] or {}; ns.foreverSkinning[8171][8602]={1,1,1}
add(8603,"Larve putride",54,55,0,{[1423]={4.63,37.85,5.08,38.98,5.41,44.93,8.55,49.75,14.89,60.15,16.61,58.73,31.1,62.66,33.45,70.52,57.35,56.61}})
ns.foreverLoot[3669]=ns.foreverLoot[3669] or {}; ns.foreverLoot[3669][8603]={2,6,2}
link(3669,8603)
ns.foreverLoot[3676]=ns.foreverLoot[3676] or {}; ns.foreverLoot[3676][8603]={3,6,3}
link(3676,8603)
add(8637,"Garde Sombrefer",44,45,0,{[1427]={62.6,59.98,62.6,62.18,62.84,58.42,63.92,61.05,63.95,58.99,65.44,63.03}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][8637]={1,14,1}
link(4306,8637)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][8637]={1,14,2}
link(4338,8637)
ns.foreverLoot[4601]=ns.foreverLoot[4601] or {}; ns.foreverLoot[4601][8637]={1,14,1}
link(4601,8637)
ns.foreverLoot[21547]=ns.foreverLoot[21547] or {}; ns.foreverLoot[21547][8637]={1,14,1}
link(21547,8637)
ns.foreverLoot[248691]=ns.foreverLoot[248691] or {}; ns.foreverLoot[248691][8637]={1,14,1}
link(248691,8637)
add(8667,"Gusting Vortex",43,45,0,{[1446]={49.83,47.97,61.09,56.09,61.31,54.26}})
ns.foreverLoot[7081]=ns.foreverLoot[7081] or {}; ns.foreverLoot[7081][8667]={1,1,1}
link(7081,8667)
add(8675,"Gangrebête",50,51,0,{[1419]={44.2,34.68,51.45,54.88,60.24,35.89}})
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][8675]={2,2,2}
link(4583,8675)
add(8759,"Mosshoof Runner",45,47,0,{[1447]={13.16,75.25,17.46,59.13,18.18,52.72,19.04,67.04,20.64,64.36,21.35,53.52,21.76,63.98,21.87,55.54,22.1,56.77,22.28,60.55,22.42,58.61,22.43,62.54}})
ns.foreverLoot[5119]=ns.foreverLoot[5119] or {}; ns.foreverLoot[5119][8759]={1,5,1}
link(5119,8759)
ns.foreverLoot[5120]=ns.foreverLoot[5120] or {}; ns.foreverLoot[5120][8759]={3,5,3}
link(5120,8759)
ns.foreverLoot[5471]=ns.foreverLoot[5471] or {}; ns.foreverLoot[5471][8759]={1,5,1}
link(5471,8759)
ns.foreverLoot[5566]=ns.foreverLoot[5566] or {}; ns.foreverLoot[5566][8759]={2,5,2}
link(5566,8759)
add(8761,"Mosshoof Courser",52,53,0,{[1447]={34.7,65.48,37.57,70.79,37.79,68.33,39.51,71.63,40.57,73.94,40.71,72.05,40.79,69.69,44.57,77.6,46.78,22.95,47.08,25.24,47.94,23.35,48.05,26.61,49.07,27.04,49.49,28.22,49.92,29.26,50.01,33.8,50.05,30.93,50.44,25.76,50.87,27.02,50.94,22.97,51.8,31.85,52.05,29.22,52.05,33.1,52.15,34.35,52.35,30.69,52.58,16.38,52.65,27.7,52.73,14.68,53.62,30.77,54.66,16.22,62.57,19.46}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][8761]={38,81,38}
ns.foreverLoot[5119]=ns.foreverLoot[5119] or {}; ns.foreverLoot[5119][8761]={5,52,5}
link(5119,8761)
ns.foreverLoot[5120]=ns.foreverLoot[5120] or {}; ns.foreverLoot[5120][8761]={21,52,21}
link(5120,8761)
ns.foreverLoot[5471]=ns.foreverLoot[5471] or {}; ns.foreverLoot[5471][8761]={25,52,25}
link(5471,8761)
ns.foreverLoot[5566]=ns.foreverLoot[5566] or {}; ns.foreverLoot[5566][8761]={17,52,17}
link(5566,8761)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][8761]={36,81,36}
ns.foreverSkinning[8171]=ns.foreverSkinning[8171] or {}; ns.foreverSkinning[8171][8761]={6,81,6}
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][8761]={1,81,2}
add(8762,"Timberweb Recluse",47,48,0,{[1447]={25.9,48.11,37.88,41.25,41.24,42.39}})
ns.foreverLoot[4585]=ns.foreverLoot[4585] or {}; ns.foreverLoot[4585][8762]={1,2,1}
link(4585,8762)
ns.foreverLoot[12205]=ns.foreverLoot[12205] or {}; ns.foreverLoot[12205][8762]={1,2,1}
link(12205,8762)
ns.foreverLoot[14227]=ns.foreverLoot[14227] or {}; ns.foreverLoot[14227][8762]={1,2,3}
link(14227,8762)
add(8890,"Anvilrage Warden",49,50,1,{[1427]={26.1,73.46,26.31,80.41,26.41,78.27,27.11,84.85,28.08,87.2},[1428]={24.9,19.11,25.65,21.77}})
ns.foreverLoot[4005]=ns.foreverLoot[4005] or {}; ns.foreverLoot[4005][8890]={1,25,1}
link(4005,8890)
ns.foreverLoot[4638]=ns.foreverLoot[4638] or {}; ns.foreverLoot[4638][8890]={1,25,1}
link(4638,8890)
ns.foreverLoot[7910]=ns.foreverLoot[7910] or {}; ns.foreverLoot[7910][8890]={1,25,1}
link(7910,8890)
ns.foreverLoot[11078]=ns.foreverLoot[11078] or {}; ns.foreverLoot[11078][8890]={4,25,4}
link(11078,8890)
ns.foreverLoot[13443]=ns.foreverLoot[13443] or {}; ns.foreverLoot[13443][8890]={1,25,1}
link(13443,8890)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][8890]={8,25,22}
link(14047,8890)
add(8956,"Angerclaw Bear",47,48,0,{[1448]={37.45,71.92,37.88,74.75,39.51,69.98,40.96,78.12,41.21,76.17,42.01,75.16,43.69,79.85,44.51,83.8,44.81,80.73,45.94,84.29,46.03,87.64,46.09,75.13,46.26,86.42,46.63,72.65,48.18,86.85,49.94,84.18,50.31,83.17,51.4,80.5,55.74,89.57,55.99,91.85,56.8,90.68}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][8956]={5,14,5}
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][8956]={2,24,2}
link(8146,8956)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][8956]={7,14,7}
ns.foreverSkinning[8171]=ns.foreverSkinning[8171] or {}; ns.foreverSkinning[8171][8956]={1,14,1}
ns.foreverLoot[11408]=ns.foreverLoot[11408] or {}; ns.foreverLoot[11408][8956]={8,24,8}
link(11408,8956)
ns.foreverLoot[11409]=ns.foreverLoot[11409] or {}; ns.foreverLoot[11409][8956]={5,24,5}
link(11409,8956)
ns.foreverLoot[11410]=ns.foreverLoot[11410] or {}; ns.foreverLoot[11410][8956]={3,24,3}
link(11410,8956)
ns.foreverLoot[11411]=ns.foreverLoot[11411] or {}; ns.foreverLoot[11411][8956]={11,24,11}
link(11411,8956)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][8956]={1,14,2}
add(8957,"Angerclaw Grizzly",51,52,0,{[1448]={54.14,13.39,55.28,21.44,56.31,20.67,58.11,15.25,62.24,15.66}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][8957]={1,2,1}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][8957]={1,2,1}
ns.foreverLoot[11408]=ns.foreverLoot[11408] or {}; ns.foreverLoot[11408][8957]={1,2,1}
link(11408,8957)
ns.foreverLoot[11410]=ns.foreverLoot[11410] or {}; ns.foreverLoot[11410][8957]={1,2,1}
link(11410,8957)
add(8958,"Angerclaw Mauler",49,50,0,{[1448]={37.49,43.77,37.86,52.14,37.92,42.12,37.98,45.07,38.57,46.69,40.85,23.12,41.94,59.09,42.35,58.0,42.35,62.92,43.06,65.55,43.82,23.0,43.96,63.27,44.27,65.28,44.91,67.15}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][8958]={7,20,7}
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][8958]={4,15,4}
link(8146,8958)
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][8958]={1,20,1}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][8958]={10,20,10}
ns.foreverSkinning[8171]=ns.foreverSkinning[8171] or {}; ns.foreverSkinning[8171][8958]={1,20,1}
ns.foreverLoot[11408]=ns.foreverLoot[11408] or {}; ns.foreverLoot[11408][8958]={5,15,5}
link(11408,8958)
ns.foreverLoot[11409]=ns.foreverLoot[11409] or {}; ns.foreverLoot[11409][8958]={5,15,5}
link(11409,8958)
ns.foreverLoot[11411]=ns.foreverLoot[11411] or {}; ns.foreverLoot[11411][8958]={3,15,3}
link(11411,8958)
ns.foreverLoot[248713]=ns.foreverLoot[248713] or {}; ns.foreverLoot[248713][8958]={1,15,1}
link(248713,8958)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][8958]={1,20,2}
add(8959,"Felpaw Wolf",47,48,0,{[1448]={40.98,78.03,41.03,79.02,41.76,75.56,41.88,81.37,42.78,81.42,43.23,80.39,44.83,81.51,47.85,81.17,48.63,89.28,48.99,85.95,50.37,87.64,50.45,83.2,50.88,86.44,51.46,82.2,52.38,82.2,52.46,88.97,52.73,87.33,53.11,83.04,53.83,84.05,54.31,91.98,55.08,89.13}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][8959]={9,17,9}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][8959]={10,32,10}
link(4583,8959)
ns.foreverLoot[4584]=ns.foreverLoot[4584] or {}; ns.foreverLoot[4584][8959]={3,32,3}
link(4584,8959)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][8959]={5,32,5}
link(8146,8959)
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][8959]={1,17,1}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][8959]={4,17,4}
ns.foreverSkinning[8171]=ns.foreverSkinning[8171] or {}; ns.foreverSkinning[8171][8959]={2,17,2}
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][8959]={14,32,14}
link(12203,8959)
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][8959]={14,32,14}
link(12208,8959)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][8959]={1,17,3}
add(8960,"Felpaw Scavenger",49,50,0,{[1448]={38.19,53.93,38.25,55.77,39.1,38.7,39.85,51.55,40.12,34.07,40.54,32.97,41.05,24.93,41.22,23.36,44.45,67.59,44.79,69.47,44.84,23.44,45.12,70.77,51.08,31.39,52.08,29.15,52.55,30.59}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][8960]={5,9,5}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][8960]={9,12,9}
link(4583,8960)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][8960]={3,9,3}
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][8960]={4,12,4}
link(12203,8960)
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][8960]={5,12,5}
link(12208,8960)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][8960]={1,9,3}
add(8961,"Felpaw Ravager",51,52,0,{[1448]={53.9,27.46,55.93,22.19,56.31,20.66,62.51,20.37,63.24,15.26}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][8961]={2,4,2}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][8961]={1,4,1}
link(4583,8961)
ns.foreverLoot[4584]=ns.foreverLoot[4584] or {}; ns.foreverLoot[4584][8961]={1,4,1}
link(4584,8961)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][8961]={2,4,2}
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][8961]={1,4,1}
link(12203,8961)
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][8961]={2,4,2}
link(12208,8961)
add(8977,"Krom'Grul",54,54,0,{[1428]={77.78,42.06,79.81,47.22}})
ns.foreverLoot[13443]=ns.foreverLoot[13443] or {}; ns.foreverLoot[13443][8977]={1,1,1}
link(13443,8977)
add(9026,"Overmaster Pyron",52,52,1,{[1427]={26.3,77.22,26.56,78.72,27.16,76.1}})
ns.foreverLoot[3857]=ns.foreverLoot[3857] or {}; ns.foreverLoot[3857][9026]={1,1,1}
link(3857,9026)
ns.foreverLoot[4787]=ns.foreverLoot[4787] or {}; ns.foreverLoot[4787][9026]={1,1,1}
link(4787,9026)
add(9162,"Young Diemetradon",49,50,0,{[1449]={59.27,32.97,60.42,38.9,61.28,36.21,64.5,33.17,68.22,26.71,70.39,29.89,73.78,36.01}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][9162]={3,4,3}
ns.foreverLoot[5133]=ns.foreverLoot[5133] or {}; ns.foreverLoot[5133][9162]={3,5,3}
link(5133,9162)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][9162]={1,4,1}
add(9163,"Diemetradon",51,52,0,{[1449]={40.67,16.2,41.25,17.79,42.86,65.93,44.29,71.03,44.74,69.97,44.8,21.94,46.01,69.03,46.95,26.89,47.0,61.07,47.1,28.8,47.17,67.02,47.2,23.13,47.24,69.91,48.39,59.63,48.5,65.21,48.62,60.62,49.24,67.11,49.94,18.74,50.22,61.65,51.21,62.78,51.67,21.41,51.77,29.92,52.14,33.26,52.62,30.58,52.69,58.47,53.29,63.07,53.9,28.62,55.42,30.61,57.73,57.38,58.86,70.79,59.16,65.1,59.89,63.63,60.21,60.08,61.07,63.14}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][9163]={6,28,6}
ns.foreverLoot[5128]=ns.foreverLoot[5128] or {}; ns.foreverLoot[5128][9163]={4,26,4}
link(5128,9163)
ns.foreverLoot[5133]=ns.foreverLoot[5133] or {}; ns.foreverLoot[5133][9163]={10,26,10}
link(5133,9163)
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][9163]={2,28,2}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][9163]={19,28,19}
ns.foreverLoot[248697]=ns.foreverLoot[248697] or {}; ns.foreverLoot[248697][9163]={1,26,1}
link(248697,9163)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][9163]={1,28,2}
add(9164,"Elder Diemetradon",54,55,0,{[1449]={27.13,31.2,27.35,34.85,27.61,33.11,28.64,32.16,30.43,35.51,31.53,26.25,32.16,28.65,32.64,31.69,33.7,46.31,34.28,31.42,35.33,32.17,35.79,45.24,36.32,39.07,37.47,29.97,37.75,48.67,37.81,37.64,38.18,45.99,38.79,21.36,39.41,43.87,39.55,29.89,39.96,54.43,40.51,56.39,40.58,52.97,40.62,50.74,40.85,47.96,40.9,36.66,40.91,28.25,41.26,49.12,41.53,30.06,41.77,58.32,41.84,56.32,41.87,41.09,42.17,53.76,42.39,47.11}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][9164]={15,46,15}
ns.foreverLoot[5128]=ns.foreverLoot[5128] or {}; ns.foreverLoot[5128][9164]={2,33,2}
link(5128,9164)
ns.foreverLoot[5133]=ns.foreverLoot[5133] or {}; ns.foreverLoot[5133][9164]={24,33,24}
link(5133,9164)
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][9164]={2,46,2}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][9164]={29,46,29}
add(9165,"Fledgling Pterrordax",48,50,0,{[1449]={77.92,59.2}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][9165]={1,1,1}
ns.foreverLoot[5133]=ns.foreverLoot[5133] or {}; ns.foreverLoot[5133][9165]={1,1,1}
link(5133,9165)
add(9166,"Pterrordax",50,52,0,{[1449]={44.94,71.11,46.64,62.18,48.66,61.75,56.69,12.02,56.75,9.19,56.75,10.27,56.78,7.84,57.76,9.18,65.49,25.47}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][9166]={9,12,9}
ns.foreverLoot[5128]=ns.foreverLoot[5128] or {}; ns.foreverLoot[5128][9166]={7,18,7}
link(5128,9166)
ns.foreverLoot[5133]=ns.foreverLoot[5133] or {}; ns.foreverLoot[5133][9166]={7,18,7}
link(5133,9166)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][9166]={2,12,2}
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][9166]={1,12,3}
add(9167,"Frenzied Pterrordax",52,54,0,{[1449]={25.56,38.49,27.36,33.73,27.39,43.32,27.87,41.83,28.39,48.05,28.72,42.5,29.29,38.19,30.22,32.44,30.67,31.33,30.9,33.67,31.46,28.86,32.26,26.14,32.65,43.57,33.75,44.47,33.9,41.43,35.11,39.79,35.31,42.32,36.64,44.2,36.86,31.15,37.57,40.73,38.38,44.92,38.79,46.4,38.8,39.48,38.97,28.53,39.05,50.67,39.06,37.06,39.2,19.78,39.39,44.36,39.61,42.77,39.97,50.16,40.32,48.7,40.33,43.65,40.44,28.15,40.59,51.45,40.79,53.19,41.48,31.08,41.71,37.94,41.93,29.41,42.33,54.0,42.49,36.56,42.96,31.07}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][9167]={22,60,22}
ns.foreverLoot[5128]=ns.foreverLoot[5128] or {}; ns.foreverLoot[5128][9167]={17,57,17}
link(5128,9167)
ns.foreverLoot[5133]=ns.foreverLoot[5133] or {}; ns.foreverLoot[5133][9167]={19,57,19}
link(5133,9167)
ns.foreverLoot[5758]=ns.foreverLoot[5758] or {}; ns.foreverLoot[5758][9167]={1,57,1}
link(5758,9167)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][9167]={6,57,6}
link(8146,9167)
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][9167]={2,60,2}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][9167]={27,60,27}
ns.foreverSkinning[8171]=ns.foreverSkinning[8171] or {}; ns.foreverSkinning[8171][9167]={6,60,6}
ns.foreverLoot[248695]=ns.foreverLoot[248695] or {}; ns.foreverLoot[248695][9167]={1,57,1}
link(248695,9167)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][9167]={3,60,9}
add(9318,"Incendosaure",47,49,0,{[1427]={44.06,26.62,44.93,24.25,45.38,25.19,46.81,20.49,47.82,26.44,48.35,27.85,48.43,29.41,48.68,22.83,49.51,39.42,49.59,24.42,49.66,26.38,50.82,26.87,51.26,38.0,51.29,30.21,51.51,35.04}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][9318]={53,69,53}
ns.foreverLoot[5128]=ns.foreverLoot[5128] or {}; ns.foreverLoot[5128][9318]={4,19,4}
link(5128,9318)
ns.foreverLoot[5133]=ns.foreverLoot[5133] or {}; ns.foreverLoot[5133][9318]={15,19,15}
link(5133,9318)
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][9318]={2,69,2}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][9318]={11,69,11}
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][9318]={3,69,7}
add(9461,"Frenzied Black Drake",54,54,1,{[1428]={94.64,31.8}})
ns.foreverLoot[4460]=ns.foreverLoot[4460] or {}; ns.foreverLoot[4460][9461]={1,2,1}
link(4460,9461)
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][9461]={1,3,1}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][9461]={1,3,1}
ns.foreverLoot[10575]=ns.foreverLoot[10575] or {}; ns.foreverLoot[10575][9461]={2,2,2}
link(10575,9461)
ns.foreverSkinning[15416]=ns.foreverSkinning[15416] or {}; ns.foreverSkinning[15416][9461]={1,3,1}
add(9518,"Rakaiah",56,56,0,{[1448]={38.45,50.8}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][9518]={1,1,1}
link(14047,9518)
add(9522,"Embusqué rochenoire",54,55,1,{[1428]={25.83,26.35,35.01,50.68,42.52,42.84}})
ns.foreverLoot[8766]=ns.foreverLoot[8766] or {}; ns.foreverLoot[8766][9522]={1,2,1}
link(8766,9522)
add(9622,"U'cha",55,55,0,{[1449]={68.5,13.08}})
ns.foreverLoot[4558]=ns.foreverLoot[4558] or {}; ns.foreverLoot[4558][9622]={1,1,1}
link(4558,9622)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][9622]={1,1,1}
add(9683,"Lar'korwi Mate",49,50,0,{[1449]={60.98,72.45,63.79,76.38}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][9683]={2,2,2}
ns.foreverLoot[4587]=ns.foreverLoot[4587] or {}; ns.foreverLoot[4587][9683]={1,2,1}
link(4587,9683)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][9683]={1,2,1}
link(8146,9683)
ns.foreverLoot[12184]=ns.foreverLoot[12184] or {}; ns.foreverLoot[12184][9683]={2,2,2}
link(12184,9683)
ns.foreverLoot[20015]=ns.foreverLoot[20015] or {}; ns.foreverLoot[20015][9683]={1,2,1}
link(20015,9683)
add(9684,"Lar'korwi",56,56,0,{[1449]={77.81,50.24}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][9684]={1,1,1}
add(9690,"Ember Worg",51,52,0,{[1428]={91.37,58.81}})
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][9690]={1,1,1}
add(9691,"Venomtip Scorpid",52,53,0,{[1428]={81.44,27.14,81.97,61.26,83.09,58.29,84.04,30.35,85.04,58.67,85.5,29.73,86.64,32.29,89.91,50.77,91.19,40.27,91.95,32.11,92.39,37.52}})
ns.foreverSkinning[8154]=ns.foreverSkinning[8154] or {}; ns.foreverSkinning[8154][9691]={1,5,2}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][9691]={1,5,1}
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][9691]={2,3,2}
link(12037,9691)
ns.foreverSkinning[15408]=ns.foreverSkinning[15408] or {}; ns.foreverSkinning[15408][9691]={3,5,3}
ns.foreverLoot[19933]=ns.foreverLoot[19933] or {}; ns.foreverLoot[19933][9691]={1,3,1}
link(19933,9691)
add(9698,"Firetail Scorpid",56,57,0,{[1428]={19.04,59.71,29.21,53.87}})
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][9698]={1,2,1}
ns.foreverLoot[10223]=ns.foreverLoot[10223] or {}; ns.foreverLoot[10223][9698]={1,2,1}
link(10223,9698)
ns.foreverSkinning[15408]=ns.foreverSkinning[15408] or {}; ns.foreverSkinning[15408][9698]={1,2,1}
ns.foreverLoot[19933]=ns.foreverLoot[19933] or {}; ns.foreverLoot[19933][9698]={1,2,1}
link(19933,9698)
add(9776,"Flammide cracheur",51,53,0,{[1428]={80.19,46.72}})
ns.foreverLoot[8084]=ns.foreverLoot[8084] or {}; ns.foreverLoot[8084][9776]={1,3,1}
link(8084,9776)
add(9778,"Flamekin Torcher",54,56,0,{[1428]={44.37,43.76,65.35,29.13}})
ns.foreverLoot[13822]=ns.foreverLoot[13822] or {}; ns.foreverLoot[13822][9778]={1,4,1}
link(13822,9778)
add(9862,"Jaedenar Legionnaire",55,55,0,{[1448]={35.72,46.2,36.07,55.74,37.37,53.17,38.17,50.61,38.34,54.56}})
ns.foreverLoot[8948]=ns.foreverLoot[8948] or {}; ns.foreverLoot[8948][9862]={2,17,7}
link(8948,9862)
ns.foreverLoot[11977]=ns.foreverLoot[11977] or {}; ns.foreverLoot[11977][9862]={1,17,1}
link(11977,9862)
ns.foreverLoot[12662]=ns.foreverLoot[12662] or {}; ns.foreverLoot[12662][9862]={2,17,2}
link(12662,9862)
add(9879,"Entropic Horror",53,54,0,{[1448]={40.6,39.65,41.0,41.84,42.04,41.73}})
ns.foreverLoot[7077]=ns.foreverLoot[7077] or {}; ns.foreverLoot[7077][9879]={1,1,1}
link(7077,9879)
add(10157,"Moonkin Oracle",13,13,0,{[1439]={45.51,53.23}})
ns.foreverLoot[6889]=ns.foreverLoot[6889] or {}; ns.foreverLoot[6889][10157]={1,1,1}
link(6889,10157)
ns.foreverLoot[211780]=ns.foreverLoot[211780] or {}; ns.foreverLoot[211780][10157]={1,1,1}
link(211780,10157)
add(10158,"Moonkin",12,13,0,{[1439]={41.08,47.07,41.97,45.55,43.28,49.07,43.75,50.39,45.48,52.57}})
ns.foreverLoot[3192]=ns.foreverLoot[3192] or {}; ns.foreverLoot[3192][10158]={1,3,1}
link(3192,10158)
ns.foreverLoot[6889]=ns.foreverLoot[6889] or {}; ns.foreverLoot[6889][10158]={2,3,2}
link(6889,10158)
ns.foreverLoot[17056]=ns.foreverLoot[17056] or {}; ns.foreverLoot[17056][10158]={2,3,2}
link(17056,10158)
add(10159,"Young Moonkin",11,12,0,{[1439]={43.15,49.22}})
ns.foreverLoot[5114]=ns.foreverLoot[5114] or {}; ns.foreverLoot[5114][10159]={1,1,1}
link(5114,10159)
ns.foreverLoot[6889]=ns.foreverLoot[6889] or {}; ns.foreverLoot[6889][10159]={1,1,1}
link(6889,10159)
add(10323,"Murkdeep",19,19,0,{[1439]={35.96,76.58}})
ns.foreverLoot[730]=ns.foreverLoot[730] or {}; ns.foreverLoot[730][10323]={1,1,1}
link(730,10323)
ns.foreverLoot[1787]=ns.foreverLoot[1787] or {}; ns.foreverLoot[1787][10323]={1,1,1}
link(1787,10323)
ns.foreverLoot[5523]=ns.foreverLoot[5523] or {}; ns.foreverLoot[5523][10323]={1,1,1}
link(5523,10323)
add(10356,"Bayne",10,10,4,{[1420]={49.64,50.93}})
ns.foreverLoot[5571]=ns.foreverLoot[5571] or {}; ns.foreverLoot[5571][10356]={1,1,1}
link(5571,10356)
add(10358,"Ombre de Fellicent",12,12,4,{[1420]={76.02,59.66}})
ns.foreverLoot[805]=ns.foreverLoot[805] or {}; ns.foreverLoot[805][10358]={1,2,1}
link(805,10358)
ns.foreverLoot[828]=ns.foreverLoot[828] or {}; ns.foreverLoot[828][10358]={1,2,1}
link(828,10358)
ns.foreverLoot[1735]=ns.foreverLoot[1735] or {}; ns.foreverLoot[1735][10358]={1,2,1}
link(1735,10358)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][10358]={1,2,1}
link(3013,10358)
ns.foreverLoot[9743]=ns.foreverLoot[9743] or {}; ns.foreverLoot[9743][10358]={1,2,1}
link(9743,10358)
add(10559,"Dame Vespia",22,22,4,{[1440]={12.49,18.7}})
ns.foreverLoot[9792]=ns.foreverLoot[9792] or {}; ns.foreverLoot[9792][10559]={1,1,1}
link(9792,10559)
add(10605,"Médecin écarlate",52,54,0,{[1422]={39.9,52.35,40.52,53.24,40.89,51.95,41.59,52.95,41.66,49.87}})
ns.foreverLoot[3998]=ns.foreverLoot[3998] or {}; ns.foreverLoot[3998][10605]={1,24,1}
link(3998,10605)
ns.foreverLoot[8766]=ns.foreverLoot[8766] or {}; ns.foreverLoot[8766][10605]={1,24,1}
link(8766,10605)
ns.foreverLoot[8932]=ns.foreverLoot[8932] or {}; ns.foreverLoot[8932][10605]={2,24,2}
link(8932,10605)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][10605]={6,24,8}
link(14047,10605)
add(10617,"Messager galak",26,26,0,{[1441]={24.4,33.0,37.6,29.8}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][10617]={1,1,2}
link(4306,10617)
add(10639,"Joufflu le croquant",25,25,4,{[1440]={36.03,32.63}})
ns.foreverLoot[6587]=ns.foreverLoot[6587] or {}; ns.foreverLoot[6587][10639]={1,1,1}
link(6587,10639)
add(10648,"Xavaric",55,55,0,{[1448]={39.15,22.28}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][10648]={1,1,1}
link(14047,10648)
add(10717,"Temporal Parasite",55,57,0,{[1422]={45.06,62.81,47.35,65.71}})
ns.foreverLoot[3669]=ns.foreverLoot[3669] or {}; ns.foreverLoot[3669][10717]={6,10,6}
link(3669,10717)
ns.foreverLoot[3676]=ns.foreverLoot[3676] or {}; ns.foreverLoot[3676][10717]={5,10,5}
link(3676,10717)
add(10738,"High Chief Winterfall",59,59,1,{[1452]={69.69,38.28}})
ns.foreverLoot[7909]=ns.foreverLoot[7909] or {}; ns.foreverLoot[7909][10738]={1,2,1}
link(7909,10738)
ns.foreverLoot[12820]=ns.foreverLoot[12820] or {}; ns.foreverLoot[12820][10738]={1,2,1}
link(12820,10738)
add(10756,"Scalding Elemental",28,29,0,{[1441]={33.1,34.5,33.82,32.53,34.5,33.3,35.3,34.3,36.66,39.11,37.4,37.7}})
ns.foreverLoot[9451]=ns.foreverLoot[9451] or {}; ns.foreverLoot[9451][10756]={2,2,4}
link(9451,10756)
add(10757,"Boiling Elemental",27,28,0,{[1441]={33.34,32.82,33.5,34.2,35.7,36.3,36.91,39.26}})
ns.foreverLoot[9451]=ns.foreverLoot[9451] or {}; ns.foreverLoot[9451][10757]={1,1,2}
link(9451,10757)
add(10758,"Grimtotem Bandit",25,26,0,{[1441]={32.31,31.77,35.03,31.22,37.1,33.0}})
ns.foreverLoot[3770]=ns.foreverLoot[3770] or {}; ns.foreverLoot[3770][10758]={1,6,1}
link(3770,10758)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][10758]={2,6,4}
link(4306,10758)
add(10759,"Grimtotem Stomper",26,27,0,{[1441]={32.5,27.3,34.95,30.95,36.6,31.6,37.91,34.94,38.8,28.2}})
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][10759]={1,12,1}
link(1205,10759)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][10759]={3,12,6}
link(4306,10759)
add(10760,"Grimtotem Geomancer",25,27,0,{[1441]={32.6,35.8,35.13,31.09,37.3,32.03,37.8,35.6,38.55,27.0,38.95,29.61}})
ns.foreverLoot[929]=ns.foreverLoot[929] or {}; ns.foreverLoot[929][10760]={1,13,1}
link(929,10760)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][10760]={2,13,3}
link(2592,10760)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][10760]={2,13,3}
link(4306,10760)
ns.foreverLoot[248688]=ns.foreverLoot[248688] or {}; ns.foreverLoot[248688][10760]={1,13,1}
link(248688,10760)
add(10802,"Hitah'ya the Keeper",51,51,1,{[1425]={57.03,86.06}})
ns.foreverLoot[13816]=ns.foreverLoot[13816] or {}; ns.foreverLoot[13816][10802]={1,3,1}
link(13816,10802)
ns.foreverLoot[281016]=ns.foreverLoot[281016] or {}; ns.foreverLoot[281016][10802]={1,3,1}
link(281016,10802)
add(10807,"Brumeran",58,58,1,{[1452]={60.07,56.44}})
ns.foreverLoot[6826]=ns.foreverLoot[6826] or {}; ns.foreverLoot[6826][10807]={1,1,1}
link(6826,10807)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][10807]={1,1,1}
add(10826,"Seigneur Sombrefaux",57,57,4,{[1423]={37.21,22.85}})
ns.foreverLoot[10124]=ns.foreverLoot[10124] or {}; ns.foreverLoot[10124][10826]={1,1,1}
link(10124,10826)
add(10882,"Arikara",28,28,1,{[1441]={37.99,35.65}})
ns.foreverLoot[17056]=ns.foreverLoot[17056] or {}; ns.foreverLoot[17056][10882]={1,2,1}
link(17056,10882)
add(10896,"Arnak Grimtotem",29,29,0,{[1441]={38.55,27.1}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][10896]={1,2,1}
link(2592,10896)
add(10916,"Winterfall Runner",57,57,0,{[1448]={60.68,5.72},[1452]={27.81,34.63,28.22,36.73,28.45,38.94,67.69,37.2}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][10916]={1,3,2}
link(14047,10916)
add(10992,"Panthère enragée",30,30,1,{[1441]={22.73,24.3}})
ns.foreverLoot[5137]=ns.foreverLoot[5137] or {}; ns.foreverLoot[5137][10992]={2,3,2}
link(5137,10992)
add(11290,"Zombie Mossflayer",53,54,0,{[1423]={23.07,73.41,23.89,74.04,24.09,72.3}})
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][11290]={1,3,1}
link(8952,11290)
add(11291,"Non-vivant Mossflayer",54,55,0,{[1423]={23.07,73.41,23.89,74.04}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][11291]={1,4,2}
link(14047,11291)
add(11516,"Timbermaw Warder",53,54,0,{[1448]={64.79,3.67,65.0,6.13,65.22,2.77,66.04,0.34,67.87,4.61}})
ns.foreverLoot[8953]=ns.foreverLoot[8953] or {}; ns.foreverLoot[8953][11516]={2,14,2}
link(8953,11516)
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][11516]={2,14,2}
link(13446,11516)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][11516]={4,14,4}
link(14047,11516)
add(11552,"Timbermaw Mystic",52,54,0,{[1448]={64.83,5.74}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][11552]={1,2,1}
link(14047,11552)
add(11553,"Timbermaw Woodbender",52,53,0,{[1448]={65.39,2.24,65.73,2.87,65.96,0.77,67.41,4.05}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][11553]={1,1,2}
link(14047,11553)
add(11562,"Drysnap Crawler",33,34,0,{[1443]={18.97,77.06,19.87,76.0,19.9,73.48,22.5,75.21,23.33,77.02,31.6,28.8,31.8,26.3,32.2,30.4,32.8,27.4,33.2,29.2,34.0,30.8}})
ns.foreverLoot[3827]=ns.foreverLoot[3827] or {}; ns.foreverLoot[3827][11562]={1,9,1}
link(3827,11562)
ns.foreverLoot[6362]=ns.foreverLoot[6362] or {}; ns.foreverLoot[6362][11562]={1,9,2}
link(6362,11562)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][11562]={2,9,2}
link(17057,11562)
add(11563,"Drysnap Pincer",34,35,0,{[1443]={17.75,70.83,18.02,76.33,30.5,28.3,31.3,30.3,32.6,28.8}})
ns.foreverLoot[14759]=ns.foreverLoot[14759] or {}; ns.foreverLoot[14759][11563]={1,3,1}
link(14759,11563)
add(11685,"Maraudine Priest",40,42,0,{[1414]={38.4,58.07}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][11685]={2,2,3}
link(4306,11685)
add(11686,"Ghostly Raider",40,41,0,{[1414]={38.35,58.06}})
ns.foreverLoot[1710]=ns.foreverLoot[1710] or {}; ns.foreverLoot[1710][11686]={1,17,1}
link(1710,11686)
ns.foreverLoot[3771]=ns.foreverLoot[3771] or {}; ns.foreverLoot[3771][11686]={1,17,1}
link(3771,11686)
ns.foreverLoot[3986]=ns.foreverLoot[3986] or {}; ns.foreverLoot[3986][11686]={1,17,1}
link(3986,11686)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][11686]={3,17,4}
link(4306,11686)
ns.foreverLoot[14600]=ns.foreverLoot[14600] or {}; ns.foreverLoot[14600][11686]={1,17,1}
link(14600,11686)
add(11687,"Ghostly Marauder",41,42,0,{[1414]={38.34,58.05}})
ns.foreverLoot[3966]=ns.foreverLoot[3966] or {}; ns.foreverLoot[3966][11687]={1,6,1}
link(3966,11687)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][11687]={1,6,2}
link(4306,11687)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][11687]={1,6,2}
link(4338,11687)
ns.foreverLoot[8750]=ns.foreverLoot[8750] or {}; ns.foreverLoot[8750][11687]={1,6,1}
link(8750,11687)
ns.foreverLoot[248690]=ns.foreverLoot[248690] or {}; ns.foreverLoot[248690][11687]={1,6,1}
link(248690,11687)
add(11723,"Traqueuse des sables de la Ruche'Ashi",59,59,1,{[1451]={41.01,31.51}})
ns.foreverLoot[6300]=ns.foreverLoot[6300] or {}; ns.foreverLoot[6300][11723]={1,1,1}
link(6300,11723)
ns.foreverSkinning[20499]=ns.foreverSkinning[20499] or {}; ns.foreverSkinning[20499][11723]={1,1,1}
add(11724,"Grouillante de la Ruche'Ashi",57,58,1,{[1451]={46.25,42.96,46.45,44.64}})
ns.foreverLoot[6302]=ns.foreverLoot[6302] or {}; ns.foreverLoot[6302][11724]={2,2,2}
link(6302,11724)
ns.foreverSkinning[20498]=ns.foreverSkinning[20498] or {}; ns.foreverSkinning[20498][11724]={1,2,2}
ns.foreverSkinning[20499]=ns.foreverSkinning[20499] or {}; ns.foreverSkinning[20499][11724]={1,2,1}
add(11733,"Esclavagiste de la Ruche'Regal",59,60,1,{[1451]={61.18,78.74,62.81,81.31,62.99,73.79,65.43,83.16,66.31,77.32,66.65,81.67}})
ns.foreverLoot[6300]=ns.foreverLoot[6300] or {}; ns.foreverLoot[6300][11733]={1,1,1}
link(6300,11733)
ns.foreverLoot[262890]=ns.foreverLoot[262890] or {}; ns.foreverLoot[262890][11733]={1,1,1}
link(262890,11733)
add(11735,"Stonelash Scorpid",54,55,0,{[1451]={37.59,27.95,39.96,32.93,43.25,38.37,45.29,37.58,50.73,18.94,52.95,25.04,54.2,23.42,55.32,12.88,55.9,31.27,56.08,29.03,57.3,35.64,58.56,13.82,59.0,20.74,59.15,16.5,59.91,18.3,62.96,31.79,65.94,38.17,72.78,36.65,75.45,33.1,75.59,30.57}})
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][11735]={2,37,2}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][11735]={18,37,18}
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][11735]={12,27,12}
link(12037,11735)
ns.foreverSkinning[15408]=ns.foreverSkinning[15408] or {}; ns.foreverSkinning[15408][11735]={15,37,25}
ns.foreverLoot[19933]=ns.foreverLoot[19933] or {}; ns.foreverLoot[19933][11735]={3,27,3}
link(19933,11735)
ns.foreverLoot[19934]=ns.foreverLoot[19934] or {}; ns.foreverLoot[19934][11735]={17,27,17}
link(19934,11735)
ns.foreverSkinning[19934]=ns.foreverSkinning[19934] or {}; ns.foreverSkinning[19934][11735]={1,37,1}
ns.foreverSkinning[249429]=ns.foreverSkinning[249429] or {}; ns.foreverSkinning[249429][11735]={1,37,2}
ns.foreverLoot[262890]=ns.foreverLoot[262890] or {}; ns.foreverLoot[262890][11735]={1,27,1}
link(262890,11735)
add(11736,"Pinceur Cinglepierre",56,56,0,{[1451]={30.85,28.98,35.34,34.28,36.0,57.32,37.65,64.9,38.12,65.9,39.26,63.47,40.29,63.9,40.85,53.3,42.53,58.03,44.85,57.43,52.77,56.37,53.93,58.13,55.29,60.68,56.01,58.75,57.28,56.48,57.64,61.74,58.85,59.83}})
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][11736]={1,5,1}
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][11736]={1,5,1}
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][11736]={1,4,1}
link(12037,11736)
ns.foreverSkinning[15408]=ns.foreverSkinning[15408] or {}; ns.foreverSkinning[15408][11736]={2,5,2}
ns.foreverLoot[19933]=ns.foreverLoot[19933] or {}; ns.foreverLoot[19933][11736]={1,4,1}
link(19933,11736)
ns.foreverLoot[19934]=ns.foreverLoot[19934] or {}; ns.foreverLoot[19934][11736]={1,4,1}
link(19934,11736)
ns.foreverSkinning[19934]=ns.foreverSkinning[19934] or {}; ns.foreverSkinning[19934][11736]={1,5,1}
add(11737,"Ecorcheur Cinglepierre",57,58,0,{[1451]={33.65,74.83,34.11,79.06,36.74,76.64,38.7,75.1,39.19,72.95,40.1,71.16,41.55,84.12,41.57,69.56,41.59,72.08,41.78,67.08,44.25,90.55,45.12,92.21,63.22,65.36,63.49,70.22,63.69,69.11,64.51,77.24,64.73,72.57,64.76,70.75,65.18,73.63,65.58,75.27,65.66,76.55,67.36,79.41}})
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][11737]={1,5,1}
link(12037,11737)
ns.foreverSkinning[15408]=ns.foreverSkinning[15408] or {}; ns.foreverSkinning[15408][11737]={1,1,2}
ns.foreverLoot[19933]=ns.foreverLoot[19933] or {}; ns.foreverLoot[19933][11737]={3,5,3}
link(19933,11737)
ns.foreverLoot[19934]=ns.foreverLoot[19934] or {}; ns.foreverLoot[19934][11737]={1,5,1}
link(19934,11737)
add(11738,"Sand Skitterer",55,56,0,{[1451]={43.79,36.63,45.29,38.0,50.39,13.29,51.53,17.99,53.56,22.7,54.74,15.85,57.27,21.54,57.7,13.06,57.8,18.55,58.85,35.96,60.06,32.23,60.14,23.02,60.98,18.07,60.99,25.2,65.87,34.95,67.76,34.36,69.97,33.98,72.98,39.26,73.89,38.24,75.01,29.28}})
ns.foreverLoot[1074]=ns.foreverLoot[1074] or {}; ns.foreverLoot[1074][11738]={6,38,6}
link(1074,11738)
ns.foreverSkinning[1074]=ns.foreverSkinning[1074] or {}; ns.foreverSkinning[1074][11738]={1,2,1}
ns.foreverLoot[4337]=ns.foreverLoot[4337] or {}; ns.foreverLoot[4337][11738]={4,38,4}
link(4337,11738)
ns.foreverLoot[4585]=ns.foreverLoot[4585] or {}; ns.foreverLoot[4585][11738]={16,38,16}
link(4585,11738)
ns.foreverSkinning[4585]=ns.foreverSkinning[4585] or {}; ns.foreverSkinning[4585][11738]={1,2,1}
ns.foreverLoot[10285]=ns.foreverLoot[10285] or {}; ns.foreverLoot[10285][11738]={5,38,5}
link(10285,11738)
ns.foreverLoot[12205]=ns.foreverLoot[12205] or {}; ns.foreverLoot[12205][11738]={10,38,10}
link(12205,11738)
ns.foreverLoot[14227]=ns.foreverLoot[14227] or {}; ns.foreverLoot[14227][11738]={2,38,5}
link(14227,11738)
ns.foreverLoot[14321]=ns.foreverLoot[14321] or {}; ns.foreverLoot[14321][11738]={1,38,1}
link(14321,11738)
ns.foreverLoot[19441]=ns.foreverLoot[19441] or {}; ns.foreverLoot[19441][11738]={3,38,3}
link(19441,11738)
ns.foreverLoot[248695]=ns.foreverLoot[248695] or {}; ns.foreverLoot[248695][11738]={1,38,1}
link(248695,11738)
ns.foreverLoot[248696]=ns.foreverLoot[248696] or {}; ns.foreverLoot[248696][11738]={1,38,1}
link(248696,11738)
ns.foreverLoot[262890]=ns.foreverLoot[262890] or {}; ns.foreverLoot[262890][11738]={1,38,1}
link(262890,11738)
add(11739,"Traqueuse des rochers",57,58,0,{[1451]={28.08,76.14,30.8,75.85,31.87,75.19,33.12,74.34,33.94,77.06,35.94,77.8,38.11,65.87,38.75,74.78,39.45,73.3,41.58,69.44,61.62,67.21,63.68,69.28,66.07,74.7}})
ns.foreverLoot[1074]=ns.foreverLoot[1074] or {}; ns.foreverLoot[1074][11739]={2,8,2}
link(1074,11739)
ns.foreverLoot[4337]=ns.foreverLoot[4337] or {}; ns.foreverLoot[4337][11739]={1,8,1}
link(4337,11739)
ns.foreverLoot[4585]=ns.foreverLoot[4585] or {}; ns.foreverLoot[4585][11739]={2,8,2}
link(4585,11739)
ns.foreverLoot[12205]=ns.foreverLoot[12205] or {}; ns.foreverLoot[12205][11739]={4,8,4}
link(12205,11739)
ns.foreverSkinning[12205]=ns.foreverSkinning[12205] or {}; ns.foreverSkinning[12205][11739]={1,1,1}
ns.foreverLoot[14227]=ns.foreverLoot[14227] or {}; ns.foreverLoot[14227][11739]={1,8,2}
link(14227,11739)
add(11740,"Dredge Striker",55,56,0,{[1451]={35.07,33.98,35.14,29.49,35.2,18.49,36.58,33.86,36.69,27.01,37.3,32.26,40.31,31.08,52.95,24.99,53.96,21.2,53.97,25.52,54.83,28.96,57.94,19.62,57.96,21.95,60.01,19.85,60.07,16.75,61.35,17.38,62.49,20.25}})
ns.foreverLoot[3669]=ns.foreverLoot[3669] or {}; ns.foreverLoot[3669][11740]={6,15,6}
link(3669,11740)
ns.foreverLoot[3676]=ns.foreverLoot[3676] or {}; ns.foreverLoot[3676][11740]={8,15,8}
link(3676,11740)
ns.foreverLoot[20424]=ns.foreverLoot[20424] or {}; ns.foreverLoot[20424][11740]={5,15,5}
link(20424,11740)
add(11741,"Ecraseur térébrant",57,58,0,{[1451]={46.6,51.82,48.11,57.56,48.54,58.76,48.89,56.1,50.1,60.08,51.4,63.76,52.93,62.21,53.68,60.99,56.12,61.73,59.05,63.03}})
ns.foreverLoot[3669]=ns.foreverLoot[3669] or {}; ns.foreverLoot[3669][11741]={1,2,1}
link(3669,11741)
ns.foreverLoot[3676]=ns.foreverLoot[3676] or {}; ns.foreverLoot[3676][11741]={1,2,1}
link(3676,11741)
add(11744,"Dust Stormer",55,57,0,{[1451]={36.27,21.92,37.01,31.28,38.35,33.5}})
ns.foreverLoot[7069]=ns.foreverLoot[7069] or {}; ns.foreverLoot[7069][11744]={3,3,3}
link(7069,11744)
ns.foreverLoot[7081]=ns.foreverLoot[7081] or {}; ns.foreverLoot[7081][11744]={1,3,1}
link(7081,11744)
add(11746,"Grondeur du désert",56,58,0,{[1451]={21.76,10.3,22.69,7.88,23.04,9.95,24.52,14.63,24.96,9.65,26.33,11.75,53.37,58.29}})
ns.foreverLoot[4784]=ns.foreverLoot[4784] or {}; ns.foreverLoot[4784][11746]={3,6,3}
link(4784,11746)
ns.foreverLoot[7912]=ns.foreverLoot[7912] or {}; ns.foreverLoot[7912][11746]={3,6,4}
link(7912,11746)
ns.foreverLoot[8150]=ns.foreverLoot[8150] or {}; ns.foreverLoot[8150][11746]={2,6,2}
link(8150,11746)
add(11777,"Shadowshard Rumbler",40,41,1,{[1414]={38.41,57.28}})
ns.foreverLoot[4552]=ns.foreverLoot[4552] or {}; ns.foreverLoot[4552][11777]={1,22,1}
link(4552,11777)
ns.foreverLoot[4553]=ns.foreverLoot[4553] or {}; ns.foreverLoot[4553][11777]={5,22,5}
link(4553,11777)
ns.foreverLoot[4784]=ns.foreverLoot[4784] or {}; ns.foreverLoot[4784][11777]={12,22,12}
link(4784,11777)
ns.foreverLoot[7067]=ns.foreverLoot[7067] or {}; ns.foreverLoot[7067][11777]={1,22,1}
link(7067,11777)
ns.foreverLoot[7909]=ns.foreverLoot[7909] or {}; ns.foreverLoot[7909][11777]={2,22,2}
link(7909,11777)
ns.foreverLoot[7912]=ns.foreverLoot[7912] or {}; ns.foreverLoot[7912][11777]={4,22,6}
link(7912,11777)
ns.foreverLoot[8150]=ns.foreverLoot[8150] or {}; ns.foreverLoot[8150][11777]={3,22,3}
link(8150,11777)
ns.foreverLoot[15366]=ns.foreverLoot[15366] or {}; ns.foreverLoot[15366][11777]={1,22,1}
link(15366,11777)
ns.foreverLoot[248690]=ns.foreverLoot[248690] or {}; ns.foreverLoot[248690][11777]={1,22,1}
link(248690,11777)
ns.foreverLoot[248710]=ns.foreverLoot[248710] or {}; ns.foreverLoot[248710][11777]={2,22,2}
link(248710,11777)
add(11778,"Shadowshard Smasher",41,42,1,{[1414]={38.37,57.39}})
ns.foreverLoot[4552]=ns.foreverLoot[4552] or {}; ns.foreverLoot[4552][11778]={6,18,6}
link(4552,11778)
ns.foreverLoot[4554]=ns.foreverLoot[4554] or {}; ns.foreverLoot[4554][11778]={2,18,2}
link(4554,11778)
ns.foreverLoot[4784]=ns.foreverLoot[4784] or {}; ns.foreverLoot[4784][11778]={9,18,9}
link(4784,11778)
ns.foreverLoot[7067]=ns.foreverLoot[7067] or {}; ns.foreverLoot[7067][11778]={3,18,3}
link(7067,11778)
ns.foreverLoot[7909]=ns.foreverLoot[7909] or {}; ns.foreverLoot[7909][11778]={1,18,1}
link(7909,11778)
ns.foreverLoot[7912]=ns.foreverLoot[7912] or {}; ns.foreverLoot[7912][11778]={2,18,2}
link(7912,11778)
ns.foreverLoot[8150]=ns.foreverLoot[8150] or {}; ns.foreverLoot[8150][11778]={2,18,2}
link(8150,11778)
ns.foreverLoot[14233]=ns.foreverLoot[14233] or {}; ns.foreverLoot[14233][11778]={1,18,1}
link(14233,11778)
ns.foreverLoot[14424]=ns.foreverLoot[14424] or {}; ns.foreverLoot[14424][11778]={1,18,1}
link(14424,11778)
ns.foreverLoot[14943]=ns.foreverLoot[14943] or {}; ns.foreverLoot[14943][11778]={2,18,2}
link(14943,11778)
ns.foreverLoot[15584]=ns.foreverLoot[15584] or {}; ns.foreverLoot[15584][11778]={1,18,1}
link(15584,11778)
ns.foreverLoot[248692]=ns.foreverLoot[248692] or {}; ns.foreverLoot[248692][11778]={1,18,1}
link(248692,11778)
add(11781,"Ambershard Crusher",40,41,1,{[1414]={39.0,57.98}})
ns.foreverLoot[4553]=ns.foreverLoot[4553] or {}; ns.foreverLoot[4553][11781]={1,2,1}
link(4553,11781)
ns.foreverLoot[14435]=ns.foreverLoot[14435] or {}; ns.foreverLoot[14435][11781]={1,2,1}
link(14435,11781)
add(11782,"Ambershard Destroyer",42,43,1,{[1414]={38.82,57.94}})
ns.foreverLoot[4784]=ns.foreverLoot[4784] or {}; ns.foreverLoot[4784][11782]={3,3,3}
link(4784,11782)
ns.foreverLoot[7912]=ns.foreverLoot[7912] or {}; ns.foreverLoot[7912][11782]={2,3,3}
link(7912,11782)
add(11785,"Ambereye Basilisk",40,41,1,{[1414]={38.92,57.99}})
ns.foreverLoot[1701]=ns.foreverLoot[1701] or {}; ns.foreverLoot[1701][11785]={1,8,1}
link(1701,11785)
ns.foreverLoot[1702]=ns.foreverLoot[1702] or {}; ns.foreverLoot[1702][11785]={5,8,5}
link(1702,11785)
ns.foreverLoot[4093]=ns.foreverLoot[4093] or {}; ns.foreverLoot[4093][11785]={6,8,6}
link(4093,11785)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][11785]={5,7,6}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][11785]={2,7,3}
ns.foreverLoot[11386]=ns.foreverLoot[11386] or {}; ns.foreverLoot[11386][11785]={1,8,1}
link(11386,11785)
ns.foreverLoot[14898]=ns.foreverLoot[14898] or {}; ns.foreverLoot[14898][11785]={1,8,1}
link(14898,11785)
add(11786,"Ambereye Reaver",41,42,1,{[1414]={38.81,57.98}})
ns.foreverLoot[4093]=ns.foreverLoot[4093] or {}; ns.foreverLoot[4093][11786]={1,1,1}
link(4093,11786)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][11786]={1,2,1}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][11786]={1,2,1}
ns.foreverLoot[11387]=ns.foreverLoot[11387] or {}; ns.foreverLoot[11387][11786]={1,1,1}
link(11387,11786)
add(11787,"Rock Borer",40,41,1,{[1414]={38.39,57.32}})
ns.foreverLoot[3669]=ns.foreverLoot[3669] or {}; ns.foreverLoot[3669][11787]={4,8,4}
link(3669,11787)
ns.foreverLoot[3676]=ns.foreverLoot[3676] or {}; ns.foreverLoot[3676][11787]={6,8,6}
link(3676,11787)
ns.foreverLoot[5011]=ns.foreverLoot[5011] or {}; ns.foreverLoot[5011][11787]={2,8,2}
link(5011,11787)
add(11788,"Rock Worm",41,42,1,{[1414]={38.45,57.3}})
ns.foreverLoot[3669]=ns.foreverLoot[3669] or {}; ns.foreverLoot[3669][11788]={2,4,2}
link(3669,11788)
ns.foreverLoot[3676]=ns.foreverLoot[3676] or {}; ns.foreverLoot[3676][11788]={4,4,4}
link(3676,11788)
add(11880,"Vengeur du crépuscule",58,59,0,{[1451]={16.51,87.48,37.72,47.08,39.17,46.14,40.24,46.46,40.79,47.56,40.8,38.65,41.01,40.59,41.63,45.41}})
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][11880]={2,18,2}
link(8952,11880)
ns.foreverLoot[13444]=ns.foreverLoot[13444] or {}; ns.foreverLoot[13444][11880]={1,18,1}
link(13444,11880)
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][11880]={1,18,1}
link(13446,11880)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][11880]={5,18,6}
link(14047,11880)
add(11881,"Géoseigneur du crépuscule",59,60,0,{[1451]={38.7,47.32,39.34,40.54,40.27,45.95,41.04,47.42,41.8,44.95}})
ns.foreverLoot[13444]=ns.foreverLoot[13444] or {}; ns.foreverLoot[13444][11881]={1,12,1}
link(13444,11881)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][11881]={4,12,7}
link(14047,11881)
add(11921,"Besseleth",21,21,1,{[1442]={51.99,73.94}})
ns.foreverLoot[3174]=ns.foreverLoot[3174] or {}; ns.foreverLoot[3174][11921]={1,1,1}
link(3174,11921)
ns.foreverLoot[4428]=ns.foreverLoot[4428] or {}; ns.foreverLoot[4428][11921]={1,1,1}
link(4428,11921)
ns.foreverLoot[262888]=ns.foreverLoot[262888] or {}; ns.foreverLoot[262888][11921]={1,1,1}
link(262888,11921)
add(11937,"Demon Portal Guardian",38,38,0,{[1443]={49.88,76.31,50.0,77.53,50.19,74.58,51.06,81.17,52.77,81.71,53.05,83.76,53.21,79.96,53.76,78.75}})
ns.foreverLoot[4607]=ns.foreverLoot[4607] or {}; ns.foreverLoot[4607][11937]={1,1,1}
link(4607,11937)
add(12046,"Gor'marok the Ravager",49,49,0,{[1446]={41.34,57.68}})
ns.foreverLoot[248696]=ns.foreverLoot[248696] or {}; ns.foreverLoot[248696][12046]={1,3,1}
link(248696,12046)
add(12240,"Spirit of Kolk",43,43,1,{[1414]={38.49,57.74}})
ns.foreverLoot[14243]=ns.foreverLoot[14243] or {}; ns.foreverLoot[14243][12240]={1,2,1}
link(14243,12240)
ns.foreverLoot[15624]=ns.foreverLoot[15624] or {}; ns.foreverLoot[15624][12240]={1,2,1}
link(15624,12240)
add(12296,"Sickly Gazelle",3,3,0,{[1413]={45.72,26.77,53.57,26.93,54.0,24.4,54.53,10.62,54.71,31.95,54.92,38.72,60.04,30.81}})
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][12296]={3,3,3}
add(12676,"Sharptalon",31,31,0,{[1440]={71.5,69.7}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][12676]={1,1,1}
add(12856,"Estafette d'Ashenvale",23,24,0,{[1440]={71.26,72.57,71.9,73.96,72.15,70.52,72.4,69.3,72.53,72.46,74.49,72.53}})
ns.foreverLoot[1823]=ns.foreverLoot[1823] or {}; ns.foreverLoot[1823][12856]={1,10,1}
link(1823,12856)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][12856]={3,10,5}
link(2592,12856)
ns.foreverLoot[4538]=ns.foreverLoot[4538] or {}; ns.foreverLoot[4538][12856]={1,10,1}
link(4538,12856)
ns.foreverLoot[15348]=ns.foreverLoot[15348] or {}; ns.foreverLoot[15348][12856]={1,10,1}
link(15348,12856)
add(12865,"Ambassador Malcin",36,36,1,{[1413]={46.2,90.2,48.01,92.48}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][12865]={1,4,1}
link(1708,12865)
add(12896,"Sentinelle d'Aile-argent",22,23,0,{[1440]={65.06,75.3,65.89,74.68}})
ns.foreverLoot[929]=ns.foreverLoot[929] or {}; ns.foreverLoot[929][12896]={1,7,1}
link(929,12896)
ns.foreverLoot[1777]=ns.foreverLoot[1777] or {}; ns.foreverLoot[1777][12896]={1,7,1}
link(1777,12896)
ns.foreverLoot[1820]=ns.foreverLoot[1820] or {}; ns.foreverLoot[1820][12896]={1,7,1}
link(1820,12896)
ns.foreverLoot[2782]=ns.foreverLoot[2782] or {}; ns.foreverLoot[2782][12896]={1,7,1}
link(2782,12896)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][12896]={1,7,1}
link(4306,12896)
ns.foreverLoot[4538]=ns.foreverLoot[4538] or {}; ns.foreverLoot[4538][12896]={1,7,1}
link(4538,12896)
ns.foreverLoot[211855]=ns.foreverLoot[211855] or {}; ns.foreverLoot[211855][12896]={1,7,1}
link(211855,12896)
add(12897,"Guerrier d'Aile-argent",21,22,0,{[1440]={65.07,75.34,66.16,74.46}})
ns.foreverLoot[1205]=ns.foreverLoot[1205] or {}; ns.foreverLoot[1205][12897]={1,6,1}
link(1205,12897)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][12897]={2,6,3}
link(2592,12897)
add(12940,"Vorsha la Flagellante",22,22,0,{[1440]={9.41,27.54}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][12940]={1,1,2}
ns.foreverLoot[211855]=ns.foreverLoot[211855] or {}; ns.foreverLoot[211855][12940]={1,1,1}
link(211855,12940)
add(13136,"Bourdon de la Ruche'Ashi",57,58,0,{[1451]={60.6,53.04,61.06,54.78}})
ns.foreverLoot[6302]=ns.foreverLoot[6302] or {}; ns.foreverLoot[6302][13136]={1,1,1}
link(6302,13136)
add(13718,"The Nameless Prophet",41,41,1,{[1414]={38.31,58.04}})
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][13718]={1,6,1}
link(3928,13718)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][13718]={1,6,4}
link(4306,13718)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][13718]={2,6,3}
link(4338,13718)
ns.foreverLoot[14248]=ns.foreverLoot[14248] or {}; ns.foreverLoot[14248][13718]={1,6,1}
link(14248,13718)
add(14123,"Steeljaw Snapper",42,43,0,{[1446]={65.09,25.09,65.79,23.03,67.18,24.91,67.24,39.1,67.69,35.51,67.71,30.12,67.77,37.03,67.94,38.2,68.23,34.03,68.44,39.8,70.94,40.96,71.74,42.26,73.52,43.94}})
ns.foreverLoot[4555]=ns.foreverLoot[4555] or {}; ns.foreverLoot[4555][14123]={1,1,1}
link(4555,14123)
ns.foreverSkinning[8167]=ns.foreverSkinning[8167] or {}; ns.foreverSkinning[8167][14123]={1,1,1}
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][14123]={1,1,3}
add(14229,"Ondulame maudit",35,35,4,{[1443]={40.6,12.7}})
ns.foreverLoot[9848]=ns.foreverLoot[9848] or {}; ns.foreverLoot[9848][14229]={1,1,1}
link(9848,14229)
add(14275,"Tamra Foudrepique",28,28,2,{[1424]={70.26,77.08}})
ns.foreverLoot[7356]=ns.foreverLoot[7356] or {}; ns.foreverLoot[7356][14275]={1,1,1}
link(7356,14275)
add(14276,"Scargil",30,30,4,{[1424]={23.26,65.96}})
ns.foreverLoot[17058]=ns.foreverLoot[17058] or {}; ns.foreverLoot[17058][14276]={1,1,1}
link(17058,14276)
ns.foreverLoot[282716]=ns.foreverLoot[282716] or {}; ns.foreverLoot[282716][14276]={1,1,1}
link(282716,14276)
add(14278,"Ro'Bark",28,28,4,{[1424]={64.91,61.18}})
ns.foreverLoot[9839]=ns.foreverLoot[9839] or {}; ns.foreverLoot[9839][14278]={1,1,1}
link(9839,14278)
add(14427,"Gibblesnik",28,28,4,{[1441]={51.34,44.17}})
ns.foreverLoot[15132]=ns.foreverLoot[15132] or {}; ns.foreverLoot[15132][14427]={1,1,1}
link(15132,14427)
add(14445,"Seigneur-capitaine Wyrmak",45,45,2,{[1435]={66.41,38.69}})
ns.foreverLoot[9924]=ns.foreverLoot[9924] or {}; ns.foreverLoot[9924][14445]={1,1,1}
link(9924,14445)
add(15685,"Kidnappeur des mers du Sud",45,45,0,{[1446]={72.7,46.68,72.92,45.11,73.11,47.83}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][15685]={1,2,2}
link(4338,15685)
ns.foreverLoot[9276]=ns.foreverLoot[9276] or {}; ns.foreverLoot[9276][15685]={1,2,1}
link(9276,15685)
add(15692,"Kindnappeur Sombrefer",45,45,0,{[1427]={67.13,34.18,67.72,32.29,68.62,38.42,71.79,32.07}})
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][15692]={1,4,1}
link(3928,15692)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][15692]={1,4,2}
link(4338,15692)
ns.foreverLoot[4601]=ns.foreverLoot[4601] or {}; ns.foreverLoot[4601][15692]={1,4,1}
link(4601,15692)
add(203138,"Anvilrage Overseer",48,49,1,{[1427]={25.34,74.87,27.02,84.8,28.04,87.49,32.51,85.9},[1428]={25.66,22.11}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][203138]={1,3,3}
link(14047,203138)
add(209797,"Bruuz",20,20,1,{[1413]={64.4,38.62,64.87,39.84}})
ns.foreverLoot[2986]=ns.foreverLoot[2986] or {}; ns.foreverLoot[2986][209797]={1,2,1}
link(2986,209797)
add(214519,"Incinerator Gar'im",23,23,1,{[1433]={72.64,86.03}})
ns.foreverLoot[1823]=ns.foreverLoot[1823] or {}; ns.foreverLoot[1823][214519]={1,1,1}
link(1823,214519)
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][214519]={1,1,3}
link(2592,214519)
ns.foreverLoot[3770]=ns.foreverLoot[3770] or {}; ns.foreverLoot[3770][214519]={1,1,1}
link(3770,214519)
add(222233,"Ohk'zi",43,43,1,{[1444]={74.9,25.1}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][222233]={1,1,1}
link(4338,222233)
add(222286,"Namida Grimtotem",43,43,1,{[1444]={66.6,38.5}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][222286]={1,1,4}
link(4338,222286)
add(239966,"Mande-flots de la baie des tempêtes",51,52,0,{[1447]={66.28,33.1}})
ns.foreverLoot[13443]=ns.foreverLoot[13443] or {}; ns.foreverLoot[13443][239966]={1,1,1}
link(13443,239966)
add(243509,"Noxious Slime",56,57,0,{[2482]={40.57,80.33,41.94,80.71,43.05,81.51,43.3,76.04,44.02,83.79,44.37,81.85,44.9,85.33,45.91,74.47,46.05,85.65,47.24,82.14,47.29,79.37,47.56,77.94,47.72,75.01,47.85,83.47,48.04,81.06,48.06,82.84,48.29,81.84,48.56,79.93,49.46,78.62,49.55,80.74,63.34,74.91}})
ns.foreverLoot[3671]=ns.foreverLoot[3671] or {}; ns.foreverLoot[3671][243509]={2,30,2}
link(3671,243509)
ns.foreverLoot[3946]=ns.foreverLoot[3946] or {}; ns.foreverLoot[3946][243509]={1,30,1}
link(3946,243509)
ns.foreverLoot[10119]=ns.foreverLoot[10119] or {}; ns.foreverLoot[10119][243509]={1,30,1}
link(10119,243509)
ns.foreverLoot[13819]=ns.foreverLoot[13819] or {}; ns.foreverLoot[13819][243509]={1,30,1}
link(13819,243509)
ns.foreverLoot[20763]=ns.foreverLoot[20763] or {}; ns.foreverLoot[20763][243509]={4,30,4}
link(20763,243509)
ns.foreverLoot[20770]=ns.foreverLoot[20770] or {}; ns.foreverLoot[20770][243509]={2,30,2}
link(20770,243509)
add(244525,"Hyjal Bear",55,56,0,{[2482]={51.28,88.78,57.39,87.7,60.13,71.53,60.82,83.63,63.82,68.01,70.91,80.67,76.19,74.89,77.18,75.9,77.31,70.43,77.73,73.55,78.16,75.37,78.75,69.86}})
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][244525]={7,19,7}
ns.foreverSkinning[8171]=ns.foreverSkinning[8171] or {}; ns.foreverSkinning[8171][244525]={2,19,2}
ns.foreverLoot[11409]=ns.foreverLoot[11409] or {}; ns.foreverLoot[11409][244525]={1,7,1}
link(11409,244525)
ns.foreverLoot[11410]=ns.foreverLoot[11410] or {}; ns.foreverLoot[11410][244525]={1,7,1}
link(11410,244525)
ns.foreverLoot[11411]=ns.foreverLoot[11411] or {}; ns.foreverLoot[11411][244525]={2,7,2}
link(11411,244525)
ns.foreverSkinning[248824]=ns.foreverSkinning[248824] or {}; ns.foreverSkinning[248824][244525]={1,19,1}
ns.foreverSkinning[248825]=ns.foreverSkinning[248825] or {}; ns.foreverSkinning[248825][244525]={9,19,9}
ns.foreverLoot[249796]=ns.foreverLoot[249796] or {}; ns.foreverLoot[249796][244525]={4,7,4}
link(249796,244525)
add(244530,"Ours d'Hyjal corrompu",56,57,0,{[2482]={72.41,75.24}})
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][244530]={1,2,1}
ns.foreverSkinning[8171]=ns.foreverSkinning[8171] or {}; ns.foreverSkinning[8171][244530]={1,2,1}
ns.foreverLoot[11411]=ns.foreverLoot[11411] or {}; ns.foreverLoot[11411][244530]={1,1,1}
link(11411,244530)
add(247013,"Ranger Lydrea",53,53,0,{[1447]={70.99,30.53}})
ns.foreverLoot[8953]=ns.foreverLoot[8953] or {}; ns.foreverLoot[8953][247013]={1,1,1}
link(8953,247013)
add(247470,"Makrinni Burrower",50,51,0,{[1447]={44.23,52.99,46.15,59.53,47.75,57.13}})
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][247470]={1,1,1}
link(7973,247470)
add(248041,"Hyjal Stag",56,57,0,{[2482]={41.5,52.14,48.47,88.55,48.62,87.48,50.37,87.11,54.42,88.94,56.78,85.96,56.8,87.04,57.17,88.4,61.09,82.03,65.03,81.78,73.56,75.99,76.66,76.27,78.33,75.1,83.59,35.8}})
ns.foreverLoot[5120]=ns.foreverLoot[5120] or {}; ns.foreverLoot[5120][248041]={3,9,3}
link(5120,248041)
ns.foreverLoot[5471]=ns.foreverLoot[5471] or {}; ns.foreverLoot[5471][248041]={4,9,4}
link(5471,248041)
ns.foreverLoot[5566]=ns.foreverLoot[5566] or {}; ns.foreverLoot[5566][248041]={2,9,2}
link(5566,248041)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][248041]={3,5,3}
ns.foreverSkinning[248825]=ns.foreverSkinning[248825] or {}; ns.foreverSkinning[248825][248041]={2,5,2}
add(248299,"Ormepatte",12,12,1,{[1429]={76.13,37.54}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][248299]={1,1,1}
ns.foreverLoot[3169]=ns.foreverLoot[3169] or {}; ns.foreverLoot[3169][248299]={1,1,1}
link(3169,248299)
add(248362,"Shinyfinder Narf",3,3,1,{[1429]={49.17,27.9}})
ns.foreverLoot[755]=ns.foreverLoot[755] or {}; ns.foreverLoot[755][248362]={3,4,3}
link(755,248362)
ns.foreverLoot[1372]=ns.foreverLoot[1372] or {}; ns.foreverLoot[1372][248362]={1,4,1}
link(1372,248362)
ns.foreverLoot[1378]=ns.foreverLoot[1378] or {}; ns.foreverLoot[1378][248362]={1,4,1}
link(1378,248362)
ns.foreverLoot[2650]=ns.foreverLoot[2650] or {}; ns.foreverLoot[2650][248362]={1,4,1}
link(2650,248362)
add(248395,"Massif corrompu",55,56,0,{[2482]={57.08,79.13,57.34,77.67,58.51,75.02,59.38,72.58,60.12,71.38,60.28,70.13,61.38,67.45,61.8,68.64,62.74,67.63,64.02,68.88,64.75,70.64,66.85,70.58,70.52,69.72,71.56,73.34,72.63,72.98}})
ns.foreverLoot[3818]=ns.foreverLoot[3818] or {}; ns.foreverLoot[3818][248395]={1,35,1}
link(3818,248395)
ns.foreverLoot[3819]=ns.foreverLoot[3819] or {}; ns.foreverLoot[3819][248395]={1,35,1}
link(3819,248395)
ns.foreverLoot[3971]=ns.foreverLoot[3971] or {}; ns.foreverLoot[3971][248395]={1,35,1}
link(3971,248395)
ns.foreverLoot[3974]=ns.foreverLoot[3974] or {}; ns.foreverLoot[3974][248395]={1,35,1}
link(3974,248395)
ns.foreverLoot[3993]=ns.foreverLoot[3993] or {}; ns.foreverLoot[3993][248395]={1,35,1}
link(3993,248395)
ns.foreverLoot[3998]=ns.foreverLoot[3998] or {}; ns.foreverLoot[3998][248395]={1,35,1}
link(3998,248395)
ns.foreverLoot[8262]=ns.foreverLoot[8262] or {}; ns.foreverLoot[8262][248395]={1,35,1}
link(8262,248395)
ns.foreverLoot[8948]=ns.foreverLoot[8948] or {}; ns.foreverLoot[8948][248395]={2,35,2}
link(8948,248395)
ns.foreverLoot[10286]=ns.foreverLoot[10286] or {}; ns.foreverLoot[10286][248395]={5,35,5}
link(10286,248395)
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][248395]={1,35,1}
link(13446,248395)
ns.foreverLoot[15229]=ns.foreverLoot[15229] or {}; ns.foreverLoot[15229][248395]={1,35,1}
link(15229,248395)
ns.foreverLoot[256036]=ns.foreverLoot[256036] or {}; ns.foreverLoot[256036][248395]={1,35,1}
link(256036,248395)
ns.foreverLoot[256037]=ns.foreverLoot[256037] or {}; ns.foreverLoot[256037][248395]={1,35,1}
link(256037,248395)
add(248464,"Nimsy",6,6,1,{[1429]={41.47,79.99}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][248464]={1,2,1}
link(159,248464)
ns.foreverLoot[2835]=ns.foreverLoot[2835] or {}; ns.foreverLoot[2835][248464]={1,2,1}
link(2835,248464)
add(248474,"Geosculptor Yip",7,7,1,{[1429]={61.19,49.01}})
ns.foreverLoot[1427]=ns.foreverLoot[1427] or {}; ns.foreverLoot[1427][248474]={1,2,1}
link(1427,248474)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][248474]={1,2,3}
link(2589,248474)
ns.foreverLoot[2770]=ns.foreverLoot[2770] or {}; ns.foreverLoot[2770][248474]={2,2,4}
link(2770,248474)
add(249053,"Hyjal Owl",56,57,0,{[2482]={19.46,68.03,20.36,63.21,24.23,70.8,24.27,67.83,25.49,73.71,25.59,78.25,27.45,77.48,29.13,80.11,29.82,78.15,31.98,77.82,32.09,74.47,33.87,80.71,34.16,77.19,34.39,67.15,35.42,68.04,36.34,72.85,36.4,78.72,38.01,68.88,51.79,88.65,64.25,83.41,77.43,69.9}})
ns.foreverLoot[3990]=ns.foreverLoot[3990] or {}; ns.foreverLoot[3990][249053]={1,13,1}
link(3990,249053)
ns.foreverLoot[11420]=ns.foreverLoot[11420] or {}; ns.foreverLoot[11420][249053]={3,13,3}
link(11420,249053)
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][249053]={4,13,4}
link(12207,249053)
ns.foreverLoot[15420]=ns.foreverLoot[15420] or {}; ns.foreverLoot[15420][249053]={9,13,20}
link(15420,249053)
add(249219,"Protecteur peau-d'écorce",56,57,0,{[2482]={20.57,78.81,20.72,77.79,20.77,76.24,20.93,73.04,21.0,75.18,21.01,74.18,21.88,77.77}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][249219]={1,4,2}
link(14047,249219)
add(249220,"Harpie aile-de-ver",57,58,0,{[2482]={46.73,60.75,47.68,55.89,48.73,54.83,51.68,56.21}})
ns.foreverLoot[3995]=ns.foreverLoot[3995] or {}; ns.foreverLoot[3995][249220]={1,5,1}
link(3995,249220)
ns.foreverLoot[5116]=ns.foreverLoot[5116] or {}; ns.foreverLoot[5116][249220]={1,5,1}
link(5116,249220)
add(249221,"Sorcière du vent aile-de-ver",57,59,0,{[2482]={44.68,56.95,47.49,55.73,49.35,56.03,51.96,57.34,53.62,60.02}})
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][249221]={1,7,1}
link(13446,249221)
add(249222,"Embusquée aile-de-ver",57,58,0,{[2482]={51.13,56.52,52.72,60.46,54.25,59.4}})
ns.foreverLoot[8766]=ns.foreverLoot[8766] or {}; ns.foreverLoot[8766][249222]={1,5,1}
link(8766,249222)
add(249228,"Fleshflay Ravener",57,58,0,{[2482]={21.69,51.64,21.75,54.63,22.8,53.34,22.82,54.68,23.53,49.59,25.29,50.35,27.12,59.75}})
ns.foreverLoot[6530]=ns.foreverLoot[6530] or {}; ns.foreverLoot[6530][249228]={2,12,2}
link(6530,249228)
ns.foreverLoot[7972]=ns.foreverLoot[7972] or {}; ns.foreverLoot[7972][249228]={1,12,1}
link(7972,249228)
ns.foreverLoot[13820]=ns.foreverLoot[13820] or {}; ns.foreverLoot[13820][249228]={1,12,1}
link(13820,249228)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][249228]={4,12,9}
link(14047,249228)
add(249229,"Felguard Sentinel",58,59,0,{[2482]={50.06,30.56,50.9,36.9,51.24,33.06,52.98,32.86,54.36,30.43,57.1,34.07,57.94,45.26,58.43,33.22,58.45,38.27,61.54,41.45,62.19,35.99,63.61,36.84,64.45,38.35}})
ns.foreverLoot[8948]=ns.foreverLoot[8948] or {}; ns.foreverLoot[8948][249229]={2,18,7}
link(8948,249229)
ns.foreverLoot[12662]=ns.foreverLoot[12662] or {}; ns.foreverLoot[12662][249229]={1,18,1}
link(12662,249229)
ns.foreverLoot[13820]=ns.foreverLoot[13820] or {}; ns.foreverLoot[13820][249229]={1,18,1}
link(13820,249229)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][249229]={4,18,5}
link(14047,249229)
ns.foreverLoot[14256]=ns.foreverLoot[14256] or {}; ns.foreverLoot[14256][249229]={1,18,1}
link(14256,249229)
add(249230,"Defiling Hound",58,59,0,{[2482]={51.65,31.81,51.77,36.05,51.91,43.71,52.73,34.95,58.97,39.68,59.11,36.86,59.65,28.51,60.03,30.62,60.12,33.13,60.19,34.58,60.57,35.65,60.62,36.76,60.88,48.0,61.26,26.52,61.33,39.71,61.51,28.71,61.82,27.69,62.45,31.96,62.68,39.03,63.05,36.7,63.81,30.91,63.82,33.68,63.84,34.75,64.33,36.4,64.43,38.36}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][249230]={1,3,1}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][249230]={5,15,5}
link(4583,249230)
ns.foreverLoot[4584]=ns.foreverLoot[4584] or {}; ns.foreverLoot[4584][249230]={3,15,3}
link(4584,249230)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][249230]={2,15,2}
link(8146,249230)
ns.foreverSkinning[8170]=ns.foreverSkinning[8170] or {}; ns.foreverSkinning[8170][249230]={2,3,2}
ns.foreverLoot[12662]=ns.foreverLoot[12662] or {}; ns.foreverLoot[12662][249230]={2,15,2}
link(12662,249230)
add(249238,"Mastodonte de la Légion",60,60,2,{[2482]={60.61,35.81}})
ns.foreverLoot[12662]=ns.foreverLoot[12662] or {}; ns.foreverLoot[12662][249238]={1,1,1}
link(12662,249238)
ns.foreverLoot[15240]=ns.foreverLoot[15240] or {}; ns.foreverLoot[15240][249238]={1,1,1}
link(15240,249238)
add(249247,"Forgotten Soldier",57,58,0,{[2482]={19.52,60.22,20.4,59.01,21.44,57.84,21.64,51.82,27.13,61.46,27.2,57.82}})
ns.foreverLoot[3996]=ns.foreverLoot[3996] or {}; ns.foreverLoot[3996][249247]={1,4,1}
link(3996,249247)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][249247]={2,4,4}
link(14047,249247)
add(249490,"Wildbreath Chimaerok",58,59,0,{[2482]={27.52,61.49,37.2,54.93,37.82,53.88,39.7,54.48,40.63,53.4,42.09,49.18}})
ns.foreverLoot[6444]=ns.foreverLoot[6444] or {}; ns.foreverLoot[6444][249490]={1,4,1}
link(6444,249490)
ns.foreverLoot[6826]=ns.foreverLoot[6826] or {}; ns.foreverLoot[6826][249490]={2,4,2}
link(6826,249490)
add(249491,"Mountain Squallclimber",58,59,0,{[2482]={41.69,51.99,43.79,35.34,45.81,55.48,70.54,46.9,75.3,27.39,76.08,46.31,78.48,38.55,79.1,40.1,80.31,44.5}})
ns.foreverLoot[4590]=ns.foreverLoot[4590] or {}; ns.foreverLoot[4590][249491]={1,7,1}
link(4590,249491)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][249491]={1,7,1}
link(8146,249491)
ns.foreverLoot[11420]=ns.foreverLoot[11420] or {}; ns.foreverLoot[11420][249491]={3,7,3}
link(11420,249491)
ns.foreverLoot[15420]=ns.foreverLoot[15420] or {}; ns.foreverLoot[15420][249491]={4,7,5}
link(15420,249491)
ns.foreverSkinning[248825]=ns.foreverSkinning[248825] or {}; ns.foreverSkinning[248825][249491]={1,1,1}
add(249493,"Sabre-de-nuit gardien",57,59,0,{[2482]={69.62,32.52,71.88,26.56,72.09,42.34,72.75,38.45,75.57,30.96,75.7,32.63}})
ns.foreverLoot[1688]=ns.foreverLoot[1688] or {}; ns.foreverLoot[1688][249493]={1,1,1}
link(1688,249493)
ns.foreverLoot[12202]=ns.foreverLoot[12202] or {}; ns.foreverLoot[12202][249493]={1,1,1}
link(12202,249493)
add(249551,"Blackthorne Cultist",60,60,0,{[2482]={70.55,32.5,71.14,33.75,71.48,37.9,72.79,38.52,73.3,33.93,75.7,32.63,76.9,32.8,76.98,34.0,80.6,45.27}})
ns.foreverLoot[10306]=ns.foreverLoot[10306] or {}; ns.foreverLoot[10306][249551]={1,9,1}
link(10306,249551)
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][249551]={1,9,1}
link(13446,249551)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][249551]={3,9,7}
link(14047,249551)
ns.foreverLoot[273832]=ns.foreverLoot[273832] or {}; ns.foreverLoot[273832][249551]={1,9,1}
link(273832,249551)
add(250282,"Oracle aileron noir",9,10,0,{[1420]={16.9,52.3,17.1,51.3}})
ns.foreverLoot[779]=ns.foreverLoot[779] or {}; ns.foreverLoot[779][250282]={1,2,1}
link(779,250282)
add(250868,"Vuldren",6,6,0,{[2521]={38.31,43.76,39.8,50.0,41.8,36.6,42.61,52.81,42.74,47.34,43.1,51.1,43.82,37.42,45.9,55.86,46.84,37.05,47.0,52.0,47.74,53.02}})
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][250868]={6,15,6}
link(2672,250868)
ns.foreverLoot[2773]=ns.foreverLoot[2773] or {}; ns.foreverLoot[2773][250868]={1,15,1}
link(2773,250868)
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][250868]={6,15,6}
link(3299,250868)
ns.foreverLoot[3300]=ns.foreverLoot[3300] or {}; ns.foreverLoot[3300][250868]={8,15,8}
link(3300,250868)
add(250873,"Juvenile Vuldren",1,1,0,{[2521]={43.64,21.88,43.66,27.39,43.77,28.64,44.4,25.8,44.68,26.58,44.7,23.0,45.17,28.47,45.8,28.4,45.98,26.46,46.3,24.77,46.38,27.5,47.1,23.7}})
ns.foreverLoot[1364]=ns.foreverLoot[1364] or {}; ns.foreverLoot[1364][250873]={1,42,1}
link(1364,250873)
ns.foreverLoot[1366]=ns.foreverLoot[1366] or {}; ns.foreverLoot[1366][250873]={1,42,1}
link(1366,250873)
ns.foreverLoot[1367]=ns.foreverLoot[1367] or {}; ns.foreverLoot[1367][250873]={1,42,1}
link(1367,250873)
ns.foreverLoot[1369]=ns.foreverLoot[1369] or {}; ns.foreverLoot[1369][250873]={1,42,1}
link(1369,250873)
ns.foreverLoot[1376]=ns.foreverLoot[1376] or {}; ns.foreverLoot[1376][250873]={2,42,2}
link(1376,250873)
ns.foreverLoot[1377]=ns.foreverLoot[1377] or {}; ns.foreverLoot[1377][250873]={1,42,1}
link(1377,250873)
ns.foreverLoot[1380]=ns.foreverLoot[1380] or {}; ns.foreverLoot[1380][250873]={2,42,2}
link(1380,250873)
ns.foreverLoot[2210]=ns.foreverLoot[2210] or {}; ns.foreverLoot[2210][250873]={1,42,1}
link(2210,250873)
ns.foreverLoot[2211]=ns.foreverLoot[2211] or {}; ns.foreverLoot[2211][250873]={1,42,1}
link(2211,250873)
ns.foreverLoot[2649]=ns.foreverLoot[2649] or {}; ns.foreverLoot[2649][250873]={1,42,1}
link(2649,250873)
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][250873]={12,42,12}
link(2672,250873)
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][250873]={17,42,17}
link(4865,250873)
ns.foreverLoot[7073]=ns.foreverLoot[7073] or {}; ns.foreverLoot[7073][250873]={13,42,13}
link(7073,250873)
ns.foreverLoot[7074]=ns.foreverLoot[7074] or {}; ns.foreverLoot[7074][250873]={15,42,15}
link(7074,250873)
add(250874,"Vuldren Alpha",10,10,0,{[2521]={48.67,82.98,51.65,80.83,52.4,80.5,52.53,77.52,53.65,70.1,53.95,75.77,59.33,73.4,59.87,61.71,59.9,64.63}})
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][250874]={6,11,6}
link(2672,250874)
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][250874]={8,11,8}
link(3299,250874)
ns.foreverLoot[3300]=ns.foreverLoot[3300] or {}; ns.foreverLoot[3300][250874]={3,11,3}
link(3300,250874)
add(250926,"Scrawny Ursera",3,4,0,{[2521]={37.4,25.1,37.79,26.32,38.83,27.97,39.75,27.7,40.6,26.72,41.25,25.61,41.41,27.39}})
ns.foreverLoot[1366]=ns.foreverLoot[1366] or {}; ns.foreverLoot[1366][250926]={2,38,2}
link(1366,250926)
ns.foreverLoot[1367]=ns.foreverLoot[1367] or {}; ns.foreverLoot[1367][250926]={1,38,1}
link(1367,250926)
ns.foreverLoot[1369]=ns.foreverLoot[1369] or {}; ns.foreverLoot[1369][250926]={2,38,2}
link(1369,250926)
ns.foreverLoot[1372]=ns.foreverLoot[1372] or {}; ns.foreverLoot[1372][250926]={1,38,1}
link(1372,250926)
ns.foreverLoot[1377]=ns.foreverLoot[1377] or {}; ns.foreverLoot[1377][250926]={2,38,2}
link(1377,250926)
ns.foreverLoot[1378]=ns.foreverLoot[1378] or {}; ns.foreverLoot[1378][250926]={1,38,1}
link(1378,250926)
ns.foreverLoot[2210]=ns.foreverLoot[2210] or {}; ns.foreverLoot[2210][250926]={3,38,3}
link(2210,250926)
ns.foreverLoot[2654]=ns.foreverLoot[2654] or {}; ns.foreverLoot[2654][250926]={1,38,1}
link(2654,250926)
ns.foreverLoot[2656]=ns.foreverLoot[2656] or {}; ns.foreverLoot[2656][250926]={1,38,1}
link(2656,250926)
ns.foreverLoot[7073]=ns.foreverLoot[7073] or {}; ns.foreverLoot[7073][250926]={13,38,13}
link(7073,250926)
ns.foreverLoot[7074]=ns.foreverLoot[7074] or {}; ns.foreverLoot[7074][250926]={12,38,12}
link(7074,250926)
ns.foreverLoot[251925]=ns.foreverLoot[251925] or {}; ns.foreverLoot[251925][250926]={16,38,16}
link(251925,250926)
add(250927,"Ursera trombenoire",10,11,0,{[2521]={60.2,34.0,62.5,37.0}})
ns.foreverLoot[4775]=ns.foreverLoot[4775] or {}; ns.foreverLoot[4775][250927]={1,1,1}
link(4775,250927)
ns.foreverLoot[17056]=ns.foreverLoot[17056] or {}; ns.foreverLoot[17056][250927]={1,1,1}
link(17056,250927)
add(250928,"Highlands Ursera",7,8,0,{[2521]={56.46,63.6,58.15,57.55}})
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][250928]={1,3,1}
link(3013,250928)
ns.foreverLoot[4775]=ns.foreverLoot[4775] or {}; ns.foreverLoot[4775][250928]={2,3,2}
link(4775,250928)
ns.foreverLoot[4776]=ns.foreverLoot[4776] or {}; ns.foreverLoot[4776][250928]={1,3,1}
link(4776,250928)
ns.foreverLoot[6889]=ns.foreverLoot[6889] or {}; ns.foreverLoot[6889][250928]={2,3,2}
link(6889,250928)
ns.foreverLoot[17056]=ns.foreverLoot[17056] or {}; ns.foreverLoot[17056][250928]={2,3,2}
link(17056,250928)
add(250937,"Ursera Scavenger",4,4,0,{[2521]={35.6,24.7,36.04,22.9,36.2,25.78,36.79,24.12,37.45,24.89,37.8,26.61}})
ns.foreverLoot[1370]=ns.foreverLoot[1370] or {}; ns.foreverLoot[1370][250937]={1,26,1}
link(1370,250937)
ns.foreverLoot[1376]=ns.foreverLoot[1376] or {}; ns.foreverLoot[1376][250937]={1,26,1}
link(1376,250937)
ns.foreverLoot[1378]=ns.foreverLoot[1378] or {}; ns.foreverLoot[1378][250937]={1,26,1}
link(1378,250937)
ns.foreverLoot[7073]=ns.foreverLoot[7073] or {}; ns.foreverLoot[7073][250937]={6,26,6}
link(7073,250937)
ns.foreverLoot[7074]=ns.foreverLoot[7074] or {}; ns.foreverLoot[7074][250937]={9,26,9}
link(7074,250937)
ns.foreverLoot[251925]=ns.foreverLoot[251925] or {}; ns.foreverLoot[251925][250937]={14,26,14}
link(251925,250937)
add(251115,"Urs'anah",5,5,0,{[2521]={35.68,25.71}})
ns.foreverLoot[1369]=ns.foreverLoot[1369] or {}; ns.foreverLoot[1369][251115]={1,2,1}
link(1369,251115)
ns.foreverLoot[7074]=ns.foreverLoot[7074] or {}; ns.foreverLoot[7074][251115]={2,2,2}
link(7074,251115)
add(251143,"Roiling Winds",2,3,0,{[2521]={45.56,19.18,46.56,18.12,46.91,19.9,47.14,21.25}})
ns.foreverLoot[1367]=ns.foreverLoot[1367] or {}; ns.foreverLoot[1367][251143]={1,9,1}
link(1367,251143)
ns.foreverLoot[1372]=ns.foreverLoot[1372] or {}; ns.foreverLoot[1372][251143]={1,9,1}
link(1372,251143)
ns.foreverLoot[3363]=ns.foreverLoot[3363] or {}; ns.foreverLoot[3363][251143]={1,9,1}
link(3363,251143)
ns.foreverLoot[251930]=ns.foreverLoot[251930] or {}; ns.foreverLoot[251930][251143]={5,9,5}
link(251930,251143)
ns.foreverLoot[251931]=ns.foreverLoot[251931] or {}; ns.foreverLoot[251931][251143]={4,9,4}
link(251931,251143)
add(251145,"Al'Aketh Brute",4,4,0,{[2521]={35.74,32.46,36.3,31.6,37.6,32.88}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][251145]={2,6,2}
link(159,251145)
ns.foreverLoot[1364]=ns.foreverLoot[1364] or {}; ns.foreverLoot[1364][251145]={1,6,1}
link(1364,251145)
ns.foreverLoot[1367]=ns.foreverLoot[1367] or {}; ns.foreverLoot[1367][251145]={1,6,1}
link(1367,251145)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][251145]={2,6,2}
link(2589,251145)
ns.foreverLoot[3365]=ns.foreverLoot[3365] or {}; ns.foreverLoot[3365][251145]={1,6,1}
link(3365,251145)
ns.foreverLoot[4540]=ns.foreverLoot[4540] or {}; ns.foreverLoot[4540][251145]={4,6,4}
link(4540,251145)
add(251160,"Al'Aketh Convert",2,3,0,{[2521]={45.88,19.05,46.88,20.4,46.89,17.6,47.93,20.69}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][251160]={2,14,2}
link(159,251160)
ns.foreverLoot[1367]=ns.foreverLoot[1367] or {}; ns.foreverLoot[1367][251160]={1,14,1}
link(1367,251160)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][251160]={6,14,6}
link(2589,251160)
ns.foreverLoot[2654]=ns.foreverLoot[2654] or {}; ns.foreverLoot[2654][251160]={1,14,1}
link(2654,251160)
ns.foreverLoot[3363]=ns.foreverLoot[3363] or {}; ns.foreverLoot[3363][251160]={1,14,1}
link(3363,251160)
ns.foreverLoot[4540]=ns.foreverLoot[4540] or {}; ns.foreverLoot[4540][251160]={4,14,4}
link(4540,251160)
add(251169,"Pesky Cirrusfly",1,1,0,{[2521]={43.45,28.44,44.46,27.58,44.77,28.91,45.19,26.02,45.5,24.4,45.68,28.03,46.58,25.53,46.64,26.68,46.71,28.71}})
ns.foreverLoot[1364]=ns.foreverLoot[1364] or {}; ns.foreverLoot[1364][251169]={1,26,1}
link(1364,251169)
ns.foreverLoot[1374]=ns.foreverLoot[1374] or {}; ns.foreverLoot[1374][251169]={1,26,1}
link(1374,251169)
ns.foreverLoot[2650]=ns.foreverLoot[2650] or {}; ns.foreverLoot[2650][251169]={1,26,1}
link(2650,251169)
ns.foreverLoot[2651]=ns.foreverLoot[2651] or {}; ns.foreverLoot[2651][251169]={1,26,1}
link(2651,251169)
ns.foreverLoot[251927]=ns.foreverLoot[251927] or {}; ns.foreverLoot[251927][251169]={11,26,11}
link(251927,251169)
ns.foreverLoot[251928]=ns.foreverLoot[251928] or {}; ns.foreverLoot[251928][251169]={15,26,15}
link(251928,251169)
add(251245,"Prideclaw",5,6,0,{[2521]={37.2,45.3,37.75,43.99,38.3,43.0,39.4,43.0,39.67,41.99,39.7,45.0,39.7,49.7,40.8,45.8,40.93,37.36,41.8,46.0,41.87,41.9,41.99,40.36,42.0,51.1,42.3,48.9,42.87,38.8,43.3,40.22,43.82,37.42,44.17,38.81}})
ns.foreverLoot[1366]=ns.foreverLoot[1366] or {}; ns.foreverLoot[1366][251245]={1,43,1}
link(1366,251245)
ns.foreverLoot[1372]=ns.foreverLoot[1372] or {}; ns.foreverLoot[1372][251245]={1,43,1}
link(1372,251245)
ns.foreverLoot[1374]=ns.foreverLoot[1374] or {}; ns.foreverLoot[1374][251245]={1,43,1}
link(1374,251245)
ns.foreverLoot[1378]=ns.foreverLoot[1378] or {}; ns.foreverLoot[1378][251245]={2,43,2}
link(1378,251245)
ns.foreverLoot[1380]=ns.foreverLoot[1380] or {}; ns.foreverLoot[1380][251245]={1,43,1}
link(1380,251245)
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][251245]={14,43,14}
link(3299,251245)
ns.foreverLoot[252671]=ns.foreverLoot[252671] or {}; ns.foreverLoot[252671][251245]={27,43,27}
link(252671,251245)
add(251261,"Hippogryph Matriarch",7,7,0,{[2521]={34.7,51.3,35.19,54.08}})
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][251261]={1,2,1}
link(774,251261)
ns.foreverLoot[4775]=ns.foreverLoot[4775] or {}; ns.foreverLoot[4775][251261]={1,2,1}
link(4775,251261)
ns.foreverLoot[4776]=ns.foreverLoot[4776] or {}; ns.foreverLoot[4776][251261]={1,2,1}
link(4776,251261)
ns.foreverLoot[6889]=ns.foreverLoot[6889] or {}; ns.foreverLoot[6889][251261]={2,2,2}
link(6889,251261)
add(251284,"Hippogryph Protector",6,7,0,{[2521]={33.71,53.92,34.7,51.3,34.77,52.3,34.9,57.0,35.33,53.37,35.64,55.28,36.11,51.1,36.19,52.1,36.51,55.48,36.8,53.1,37.4,54.7,37.4,56.1}})
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][251284]={1,23,1}
link(774,251284)
ns.foreverLoot[1425]=ns.foreverLoot[1425] or {}; ns.foreverLoot[1425][251284]={1,23,1}
link(1425,251284)
ns.foreverLoot[1430]=ns.foreverLoot[1430] or {}; ns.foreverLoot[1430][251284]={1,23,1}
link(1430,251284)
ns.foreverLoot[1431]=ns.foreverLoot[1431] or {}; ns.foreverLoot[1431][251284]={1,23,1}
link(1431,251284)
ns.foreverLoot[2138]=ns.foreverLoot[2138] or {}; ns.foreverLoot[2138][251284]={1,23,1}
link(2138,251284)
ns.foreverLoot[2645]=ns.foreverLoot[2645] or {}; ns.foreverLoot[2645][251284]={1,23,1}
link(2645,251284)
ns.foreverLoot[4775]=ns.foreverLoot[4775] or {}; ns.foreverLoot[4775][251284]={21,23,21}
link(4775,251284)
ns.foreverLoot[4776]=ns.foreverLoot[4776] or {}; ns.foreverLoot[4776][251284]={2,23,2}
link(4776,251284)
ns.foreverLoot[6889]=ns.foreverLoot[6889] or {}; ns.foreverLoot[6889][251284]={9,23,9}
link(6889,251284)
add(251291,"Hippogryph Youth",6,6,0,{[2521]={35.0,57.3,36.7,57.2,36.71,50.78,37.4,55.2,37.9,49.2,38.11,50.75,38.25,53.33,39.2,51.3}})
ns.foreverLoot[1421]=ns.foreverLoot[1421] or {}; ns.foreverLoot[1421][251291]={1,16,1}
link(1421,251291)
ns.foreverLoot[2645]=ns.foreverLoot[2645] or {}; ns.foreverLoot[2645][251291]={1,16,1}
link(2645,251291)
ns.foreverLoot[4757]=ns.foreverLoot[4757] or {}; ns.foreverLoot[4757][251291]={11,16,11}
link(4757,251291)
ns.foreverLoot[6889]=ns.foreverLoot[6889] or {}; ns.foreverLoot[6889][251291]={2,16,2}
link(6889,251291)
ns.foreverLoot[7096]=ns.foreverLoot[7096] or {}; ns.foreverLoot[7096][251291]={3,16,3}
link(7096,251291)
ns.foreverLoot[7097]=ns.foreverLoot[7097] or {}; ns.foreverLoot[7097][251291]={2,16,2}
link(7097,251291)
add(251402,"Cirrusfly Soldier",2,2,0,{[2521]={47.47,27.53}})
ns.foreverLoot[251927]=ns.foreverLoot[251927] or {}; ns.foreverLoot[251927][251402]={1,1,1}
link(251927,251402)
add(251448,"Al'Aketh Neophyte",4,4,0,{[2521]={35.69,31.91,36.5,33.4,37.1,31.2,37.3,32.62,37.59,33.8}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][251448]={2,5,2}
link(159,251448)
ns.foreverLoot[1364]=ns.foreverLoot[1364] or {}; ns.foreverLoot[1364][251448]={1,5,1}
link(1364,251448)
ns.foreverLoot[1376]=ns.foreverLoot[1376] or {}; ns.foreverLoot[1376][251448]={1,5,1}
link(1376,251448)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][251448]={1,5,1}
link(2589,251448)
ns.foreverLoot[3365]=ns.foreverLoot[3365] or {}; ns.foreverLoot[3365][251448]={1,5,1}
link(3365,251448)
ns.foreverLoot[4540]=ns.foreverLoot[4540] or {}; ns.foreverLoot[4540][251448]={3,5,3}
link(4540,251448)
add(251451,"Al'Aketh Ambusher",5,5,0,{[2521]={39.03,33.94,40.92,36.34}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][251451]={1,3,1}
link(159,251451)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][251451]={2,3,2}
link(2589,251451)
ns.foreverLoot[3365]=ns.foreverLoot[3365] or {}; ns.foreverLoot[3365][251451]={1,3,1}
link(3365,251451)
ns.foreverLoot[4540]=ns.foreverLoot[4540] or {}; ns.foreverLoot[4540][251451]={2,3,2}
link(4540,251451)
add(251622,"Flutterfly",8,9,0,{[2521]={46.27,73.15,46.42,71.9,48.42,73.54,48.79,79.07,48.83,75.42,49.98,75.18,50.22,73.56,50.35,79.47,50.39,72.4,50.4,82.4,50.9,81.0,51.45,83.47,51.85,81.82,52.65,79.45,53.54,81.95}})
ns.foreverLoot[1417]=ns.foreverLoot[1417] or {}; ns.foreverLoot[1417][251622]={1,13,1}
link(1417,251622)
ns.foreverLoot[7100]=ns.foreverLoot[7100] or {}; ns.foreverLoot[7100][251622]={9,13,9}
link(7100,251622)
ns.foreverLoot[7101]=ns.foreverLoot[7101] or {}; ns.foreverLoot[7101][251622]={4,13,4}
link(7101,251622)
ns.foreverLoot[211786]=ns.foreverLoot[211786] or {}; ns.foreverLoot[211786][251622]={1,13,1}
link(211786,251622)
add(251661,"Galestrider",5,6,0,{[2521]={36.8,57.5,37.2,54.9,37.3,46.48,37.4,55.9,37.45,44.13,39.1,52.3,39.67,41.99,39.8,46.5,40.1,52.0,40.2,45.3,41.23,43.63,41.6,39.4,41.7,41.52,44.2,43.5,44.61,37.98,47.7,52.38,54.54,61.1}})
ns.foreverLoot[1366]=ns.foreverLoot[1366] or {}; ns.foreverLoot[1366][251661]={2,31,2}
link(1366,251661)
ns.foreverLoot[1370]=ns.foreverLoot[1370] or {}; ns.foreverLoot[1370][251661]={1,31,1}
link(1370,251661)
ns.foreverLoot[1412]=ns.foreverLoot[1412] or {}; ns.foreverLoot[1412][251661]={1,31,1}
link(1412,251661)
ns.foreverLoot[3363]=ns.foreverLoot[3363] or {}; ns.foreverLoot[3363][251661]={1,31,1}
link(3363,251661)
ns.foreverLoot[4757]=ns.foreverLoot[4757] or {}; ns.foreverLoot[4757][251661]={16,31,16}
link(4757,251661)
ns.foreverLoot[5469]=ns.foreverLoot[5469] or {}; ns.foreverLoot[5469][251661]={17,31,17}
link(5469,251661)
ns.foreverLoot[6889]=ns.foreverLoot[6889] or {}; ns.foreverLoot[6889][251661]={3,31,3}
link(6889,251661)
ns.foreverLoot[7096]=ns.foreverLoot[7096] or {}; ns.foreverLoot[7096][251661]={10,31,10}
link(7096,251661)
ns.foreverLoot[7097]=ns.foreverLoot[7097] or {}; ns.foreverLoot[7097][251661]={5,31,5}
link(7097,251661)
add(251662,"Living Lightning",7,8,0,{[2521]={47.63,53.53,48.28,56.09,49.08,54.33,49.4,55.2,50.09,55.97}})
ns.foreverLoot[6297]=ns.foreverLoot[6297] or {}; ns.foreverLoot[6297][251662]={1,6,1}
link(6297,251662)
ns.foreverLoot[257224]=ns.foreverLoot[257224] or {}; ns.foreverLoot[257224][251662]={2,6,2}
link(257224,251662)
ns.foreverLoot[257226]=ns.foreverLoot[257226] or {}; ns.foreverLoot[257226][251662]={3,6,3}
link(257226,251662)
add(251676,"Wind Hollow",10,11,0,{[2521]={56.95,29.47,57.05,33.73,57.51,31.76,58.57,31.0,58.69,32.35,58.9,35.3}})
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][251676]={1,39,1}
link(774,251676)
ns.foreverLoot[1506]=ns.foreverLoot[1506] or {}; ns.foreverLoot[1506][251676]={1,39,1}
link(1506,251676)
ns.foreverLoot[2643]=ns.foreverLoot[2643] or {}; ns.foreverLoot[2643][251676]={1,39,1}
link(2643,251676)
ns.foreverLoot[2773]=ns.foreverLoot[2773] or {}; ns.foreverLoot[2773][251676]={1,39,1}
link(2773,251676)
ns.foreverLoot[6297]=ns.foreverLoot[6297] or {}; ns.foreverLoot[6297][251676]={13,39,13}
link(6297,251676)
ns.foreverLoot[15008]=ns.foreverLoot[15008] or {}; ns.foreverLoot[15008][251676]={1,39,1}
link(15008,251676)
ns.foreverLoot[211785]=ns.foreverLoot[211785] or {}; ns.foreverLoot[211785][251676]={1,39,1}
link(211785,251676)
ns.foreverLoot[255663]=ns.foreverLoot[255663] or {}; ns.foreverLoot[255663][251676]={2,39,2}
link(255663,251676)
ns.foreverLoot[257224]=ns.foreverLoot[257224] or {}; ns.foreverLoot[257224][251676]={11,39,11}
link(257224,251676)
ns.foreverLoot[257226]=ns.foreverLoot[257226] or {}; ns.foreverLoot[257226][251676]={13,39,13}
link(257226,251676)
add(251707,"Ornery Galestrider",8,9,0,{[2521]={48.3,84.1,48.65,74.21,49.15,79.64,49.3,84.2,49.5,78.1,49.56,75.25,49.7,82.5,49.75,74.19,50.5,79.03,50.7,76.5,51.0,83.0,51.17,80.54,51.77,81.35,52.1,71.1,53.4,72.3,53.53,69.94,54.16,68.99,55.6,69.86,56.78,71.14,59.53,62.73,59.7,64.8,60.32,68.03,60.7,69.7}})
ns.foreverLoot[767]=ns.foreverLoot[767] or {}; ns.foreverLoot[767][251707]={1,54,1}
link(767,251707)
ns.foreverLoot[1416]=ns.foreverLoot[1416] or {}; ns.foreverLoot[1416][251707]={3,54,3}
link(1416,251707)
ns.foreverLoot[1419]=ns.foreverLoot[1419] or {}; ns.foreverLoot[1419][251707]={1,54,1}
link(1419,251707)
ns.foreverLoot[1420]=ns.foreverLoot[1420] or {}; ns.foreverLoot[1420][251707]={1,54,1}
link(1420,251707)
ns.foreverLoot[1422]=ns.foreverLoot[1422] or {}; ns.foreverLoot[1422][251707]={1,54,1}
link(1422,251707)
ns.foreverLoot[1423]=ns.foreverLoot[1423] or {}; ns.foreverLoot[1423][251707]={1,54,1}
link(1423,251707)
ns.foreverLoot[1425]=ns.foreverLoot[1425] or {}; ns.foreverLoot[1425][251707]={2,54,2}
link(1425,251707)
ns.foreverLoot[2213]=ns.foreverLoot[2213] or {}; ns.foreverLoot[2213][251707]={1,54,1}
link(2213,251707)
ns.foreverLoot[3189]=ns.foreverLoot[3189] or {}; ns.foreverLoot[3189][251707]={1,54,1}
link(3189,251707)
ns.foreverLoot[3190]=ns.foreverLoot[3190] or {}; ns.foreverLoot[3190][251707]={1,54,1}
link(3190,251707)
ns.foreverLoot[4775]=ns.foreverLoot[4775] or {}; ns.foreverLoot[4775][251707]={40,54,40}
link(4775,251707)
ns.foreverLoot[4776]=ns.foreverLoot[4776] or {}; ns.foreverLoot[4776][251707]={11,54,11}
link(4776,251707)
add(251918,"Highlands Bandit",7,7,0,{[2521]={47.52,36.74,47.6,37.7,47.9,38.7,48.94,37.85,49.1,36.1,49.21,39.94,49.71,34.81,50.68,33.49}})
ns.foreverLoot[818]=ns.foreverLoot[818] or {}; ns.foreverLoot[818][251918]={1,36,1}
link(818,251918)
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][251918]={2,36,2}
link(1181,251918)
ns.foreverLoot[1414]=ns.foreverLoot[1414] or {}; ns.foreverLoot[1414][251918]={1,36,1}
link(1414,251918)
ns.foreverLoot[1421]=ns.foreverLoot[1421] or {}; ns.foreverLoot[1421][251918]={1,36,1}
link(1421,251918)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][251918]={11,36,18}
link(2589,251918)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][251918]={4,36,4}
link(3013,251918)
ns.foreverLoot[252022]=ns.foreverLoot[252022] or {}; ns.foreverLoot[252022][251918]={3,36,4}
link(252022,251918)
ns.foreverLoot[252028]=ns.foreverLoot[252028] or {}; ns.foreverLoot[252028][251918]={3,36,5}
link(252028,251918)
ns.foreverLoot[252030]=ns.foreverLoot[252030] or {}; ns.foreverLoot[252030][251918]={3,36,5}
link(252030,251918)
ns.foreverLoot[252031]=ns.foreverLoot[252031] or {}; ns.foreverLoot[252031][251918]={4,36,5}
link(252031,251918)
ns.foreverLoot[252032]=ns.foreverLoot[252032] or {}; ns.foreverLoot[252032][251918]={3,36,5}
link(252032,251918)
ns.foreverLoot[267474]=ns.foreverLoot[267474] or {}; ns.foreverLoot[267474][251918]={3,36,6}
link(267474,251918)
add(251966,"Commander Cyclas",8,8,0,{[2521]={50.16,56.72}})
ns.foreverLoot[1412]=ns.foreverLoot[1412] or {}; ns.foreverLoot[1412][251966]={1,2,1}
link(1412,251966)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][251966]={1,2,2}
link(2589,251966)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][251966]={1,2,1}
link(3013,251966)
add(252063,"Garde-tanière mort-bois",56,57,0,{[2482]={22.72,64.1,22.93,67.92,24.09,68.41,24.11,63.31,24.24,71.71,25.21,61.37,25.76,74.11,27.01,61.55,28.83,60.83,29.61,58.53,30.05,76.47,30.53,73.56,31.26,74.3,32.81,70.43,33.06,69.0,33.73,72.64,34.59,75.21,36.22,77.18}})
ns.foreverLoot[8766]=ns.foreverLoot[8766] or {}; ns.foreverLoot[8766][252063]={2,16,2}
link(8766,252063)
ns.foreverLoot[13444]=ns.foreverLoot[13444] or {}; ns.foreverLoot[13444][252063]={1,16,1}
link(13444,252063)
ns.foreverLoot[13817]=ns.foreverLoot[13817] or {}; ns.foreverLoot[13817][252063]={1,16,1}
link(13817,252063)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][252063]={9,16,16}
link(14047,252063)
ns.foreverLoot[249796]=ns.foreverLoot[249796] or {}; ns.foreverLoot[249796][252063]={2,16,2}
link(249796,252063)
add(252068,"Al'Aketh Stormcaller",7,8,0,{[2521]={45.4,55.0,47.2,53.7,47.6,55.7,48.24,53.23,48.34,54.32,49.55,53.96,49.8,55.98,49.8,57.2,50.1,55.0}})
ns.foreverLoot[1415]=ns.foreverLoot[1415] or {}; ns.foreverLoot[1415][252068]={1,25,1}
link(1415,252068)
ns.foreverLoot[1418]=ns.foreverLoot[1418] or {}; ns.foreverLoot[1418][252068]={1,25,1}
link(1418,252068)
ns.foreverLoot[1430]=ns.foreverLoot[1430] or {}; ns.foreverLoot[1430][252068]={1,25,1}
link(1430,252068)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][252068]={6,25,9}
link(2589,252068)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][252068]={1,25,1}
link(3013,252068)
ns.foreverLoot[3373]=ns.foreverLoot[3373] or {}; ns.foreverLoot[3373][252068]={1,25,1}
link(3373,252068)
ns.foreverLoot[8177]=ns.foreverLoot[8177] or {}; ns.foreverLoot[8177][252068]={1,25,1}
link(8177,252068)
ns.foreverLoot[252022]=ns.foreverLoot[252022] or {}; ns.foreverLoot[252022][252068]={1,25,2}
link(252022,252068)
ns.foreverLoot[252028]=ns.foreverLoot[252028] or {}; ns.foreverLoot[252028][252068]={3,25,5}
link(252028,252068)
ns.foreverLoot[252030]=ns.foreverLoot[252030] or {}; ns.foreverLoot[252030][252068]={3,25,4}
link(252030,252068)
ns.foreverLoot[252031]=ns.foreverLoot[252031] or {}; ns.foreverLoot[252031][252068]={4,25,5}
link(252031,252068)
ns.foreverLoot[252032]=ns.foreverLoot[252032] or {}; ns.foreverLoot[252032][252068]={2,25,2}
link(252032,252068)
ns.foreverLoot[255663]=ns.foreverLoot[255663] or {}; ns.foreverLoot[255663][252068]={2,25,2}
link(255663,252068)
ns.foreverLoot[267474]=ns.foreverLoot[267474] or {}; ns.foreverLoot[267474][252068]={3,25,5}
link(267474,252068)
add(252096,"Deadwood Fel-Tender",56,57,0,{[2482]={23.65,65.6,24.09,68.95,25.26,61.48,26.29,73.79,28.26,59.22,29.62,58.52,30.76,57.75,31.31,56.75,32.27,68.54,32.52,74.76,33.81,72.79,35.3,74.3,37.9,69.6}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][252096]={4,11,6}
link(14047,252096)
ns.foreverLoot[249796]=ns.foreverLoot[249796] or {}; ns.foreverLoot[249796][252096]={2,11,2}
link(249796,252096)
add(252116,"Totémique mort-bois",56,57,0,{[2482]={22.72,64.1,23.99,65.72,24.0,63.57,24.66,62.04,25.16,73.77,25.58,61.17,27.34,74.34,29.98,74.41,30.19,57.83,31.62,57.6,32.1,74.79,33.74,72.61,34.52,82.62,36.01,66.92,37.99,68.85}})
ns.foreverLoot[3974]=ns.foreverLoot[3974] or {}; ns.foreverLoot[3974][252116]={1,16,1}
link(3974,252116)
ns.foreverLoot[3999]=ns.foreverLoot[3999] or {}; ns.foreverLoot[3999][252116]={1,16,1}
link(3999,252116)
ns.foreverLoot[8766]=ns.foreverLoot[8766] or {}; ns.foreverLoot[8766][252116]={1,16,1}
link(8766,252116)
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][252116]={1,16,1}
link(13446,252116)
ns.foreverLoot[13818]=ns.foreverLoot[13818] or {}; ns.foreverLoot[13818][252116]={1,16,1}
link(13818,252116)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][252116]={8,16,16}
link(14047,252116)
ns.foreverLoot[249796]=ns.foreverLoot[249796] or {}; ns.foreverLoot[249796][252116]={5,16,5}
link(249796,252116)
add(252664,"Al'Aketh Stormchaser",10,11,0,{[2521]={61.95,35.78,62.5,37.0,63.18,38.88,63.74,36.12,63.86,37.65}})
ns.foreverLoot[727]=ns.foreverLoot[727] or {}; ns.foreverLoot[727][252664]={1,26,1}
link(727,252664)
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][252664]={1,26,1}
link(1181,252664)
ns.foreverLoot[1420]=ns.foreverLoot[1420] or {}; ns.foreverLoot[1420][252664]={1,26,1}
link(1420,252664)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][252664]={5,26,9}
link(2589,252664)
ns.foreverLoot[3312]=ns.foreverLoot[3312] or {}; ns.foreverLoot[3312][252664]={1,26,1}
link(3312,252664)
ns.foreverLoot[252022]=ns.foreverLoot[252022] or {}; ns.foreverLoot[252022][252664]={5,26,6}
link(252022,252664)
ns.foreverLoot[252028]=ns.foreverLoot[252028] or {}; ns.foreverLoot[252028][252664]={6,26,11}
link(252028,252664)
ns.foreverLoot[252030]=ns.foreverLoot[252030] or {}; ns.foreverLoot[252030][252664]={2,26,2}
link(252030,252664)
ns.foreverLoot[252031]=ns.foreverLoot[252031] or {}; ns.foreverLoot[252031][252664]={7,26,11}
link(252031,252664)
ns.foreverLoot[252032]=ns.foreverLoot[252032] or {}; ns.foreverLoot[252032][252664]={3,26,6}
link(252032,252664)
ns.foreverLoot[255663]=ns.foreverLoot[255663] or {}; ns.foreverLoot[255663][252664]={3,26,3}
link(255663,252664)
ns.foreverLoot[258771]=ns.foreverLoot[258771] or {}; ns.foreverLoot[258771][252664]={8,26,8}
link(258771,252664)
ns.foreverLoot[267474]=ns.foreverLoot[267474] or {}; ns.foreverLoot[267474][252664]={1,26,1}
link(267474,252664)
add(252665,"Al'Aketh Footsoldier",10,11,0,{[2521]={61.9,38.6,63.4,38.0,63.78,36.87,65.58,35.62}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][252665]={3,9,6}
link(2589,252665)
ns.foreverLoot[14090]=ns.foreverLoot[14090] or {}; ns.foreverLoot[14090][252665]={1,9,1}
link(14090,252665)
ns.foreverLoot[252031]=ns.foreverLoot[252031] or {}; ns.foreverLoot[252031][252665]={5,9,9}
link(252031,252665)
ns.foreverLoot[252032]=ns.foreverLoot[252032] or {}; ns.foreverLoot[252032][252665]={2,9,2}
link(252032,252665)
ns.foreverLoot[255663]=ns.foreverLoot[255663] or {}; ns.foreverLoot[255663][252665]={2,9,2}
link(255663,252665)
ns.foreverLoot[267474]=ns.foreverLoot[267474] or {}; ns.foreverLoot[267474][252665]={2,9,2}
link(267474,252665)
add(252666,"Commander Belguilos",10,10,0,{[2521]={65.56,65.65}})
ns.foreverLoot[4540]=ns.foreverLoot[4540] or {}; ns.foreverLoot[4540][252666]={1,1,1}
link(4540,252666)
add(252762,"Al'Aketh Guardian",10,11,0,{[2521]={60.16,49.74,60.92,50.8,61.83,48.62,62.13,52.91,62.24,51.68}})
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][252762]={1,9,1}
link(1181,252762)
ns.foreverLoot[1416]=ns.foreverLoot[1416] or {}; ns.foreverLoot[1416][252762]={1,9,1}
link(1416,252762)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][252762]={4,9,5}
link(2589,252762)
ns.foreverLoot[2632]=ns.foreverLoot[2632] or {}; ns.foreverLoot[2632][252762]={1,9,1}
link(2632,252762)
ns.foreverLoot[4564]=ns.foreverLoot[4564] or {}; ns.foreverLoot[4564][252762]={1,9,1}
link(4564,252762)
ns.foreverLoot[252022]=ns.foreverLoot[252022] or {}; ns.foreverLoot[252022][252762]={1,9,2}
link(252022,252762)
ns.foreverLoot[252028]=ns.foreverLoot[252028] or {}; ns.foreverLoot[252028][252762]={1,9,1}
link(252028,252762)
ns.foreverLoot[252030]=ns.foreverLoot[252030] or {}; ns.foreverLoot[252030][252762]={1,9,2}
link(252030,252762)
ns.foreverLoot[252031]=ns.foreverLoot[252031] or {}; ns.foreverLoot[252031][252762]={2,9,3}
link(252031,252762)
ns.foreverLoot[255663]=ns.foreverLoot[255663] or {}; ns.foreverLoot[255663][252762]={1,9,1}
link(255663,252762)
ns.foreverLoot[258771]=ns.foreverLoot[258771] or {}; ns.foreverLoot[258771][252762]={2,9,2}
link(258771,252762)
ns.foreverLoot[267474]=ns.foreverLoot[267474] or {}; ns.foreverLoot[267474][252762]={3,9,6}
link(267474,252762)
add(252763,"Al'Aketh Spiritcaller",10,10,0,{[2521]={60.46,49.96,61.25,52.45,62.15,53.32}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][252763]={2,7,3}
link(2589,252763)
ns.foreverLoot[2642]=ns.foreverLoot[2642] or {}; ns.foreverLoot[2642][252763]={1,7,1}
link(2642,252763)
ns.foreverLoot[2646]=ns.foreverLoot[2646] or {}; ns.foreverLoot[2646][252763]={1,7,1}
link(2646,252763)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][252763]={1,7,1}
link(3013,252763)
ns.foreverLoot[252022]=ns.foreverLoot[252022] or {}; ns.foreverLoot[252022][252763]={1,7,1}
link(252022,252763)
ns.foreverLoot[252028]=ns.foreverLoot[252028] or {}; ns.foreverLoot[252028][252763]={2,7,4}
link(252028,252763)
ns.foreverLoot[252030]=ns.foreverLoot[252030] or {}; ns.foreverLoot[252030][252763]={1,7,1}
link(252030,252763)
ns.foreverLoot[252032]=ns.foreverLoot[252032] or {}; ns.foreverLoot[252032][252763]={2,7,2}
link(252032,252763)
ns.foreverLoot[258771]=ns.foreverLoot[258771] or {}; ns.foreverLoot[258771][252763]={1,7,1}
link(258771,252763)
add(252764,"Al'Aketh Skypriest",10,11,0,{[2521]={63.45,50.41,65.72,50.25,66.83,50.18,68.83,50.56,69.74,48.89}})
ns.foreverLoot[1732]=ns.foreverLoot[1732] or {}; ns.foreverLoot[1732][252764]={1,2,1}
link(1732,252764)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][252764]={2,2,3}
link(2589,252764)
ns.foreverLoot[252028]=ns.foreverLoot[252028] or {}; ns.foreverLoot[252028][252764]={1,2,1}
link(252028,252764)
ns.foreverLoot[267474]=ns.foreverLoot[267474] or {}; ns.foreverLoot[267474][252764]={1,2,1}
link(267474,252764)
add(252765,"Al'Aketh Blademaster",10,10,0,{[2521]={60.25,51.51,60.76,48.79,62.13,53.53,62.3,52.01}})
ns.foreverLoot[1415]=ns.foreverLoot[1415] or {}; ns.foreverLoot[1415][252765]={1,8,1}
link(1415,252765)
ns.foreverLoot[1418]=ns.foreverLoot[1418] or {}; ns.foreverLoot[1418][252765]={1,8,1}
link(1418,252765)
ns.foreverLoot[1422]=ns.foreverLoot[1422] or {}; ns.foreverLoot[1422][252765]={1,8,1}
link(1422,252765)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][252765]={2,8,2}
link(2589,252765)
ns.foreverLoot[2773]=ns.foreverLoot[2773] or {}; ns.foreverLoot[2773][252765]={1,8,1}
link(2773,252765)
ns.foreverLoot[3283]=ns.foreverLoot[3283] or {}; ns.foreverLoot[3283][252765]={1,8,1}
link(3283,252765)
ns.foreverLoot[4562]=ns.foreverLoot[4562] or {}; ns.foreverLoot[4562][252765]={1,8,1}
link(4562,252765)
ns.foreverLoot[252022]=ns.foreverLoot[252022] or {}; ns.foreverLoot[252022][252765]={1,8,2}
link(252022,252765)
ns.foreverLoot[252028]=ns.foreverLoot[252028] or {}; ns.foreverLoot[252028][252765]={1,8,1}
link(252028,252765)
ns.foreverLoot[252031]=ns.foreverLoot[252031] or {}; ns.foreverLoot[252031][252765]={3,8,5}
link(252031,252765)
ns.foreverLoot[255663]=ns.foreverLoot[255663] or {}; ns.foreverLoot[255663][252765]={2,8,2}
link(255663,252765)
ns.foreverLoot[258771]=ns.foreverLoot[258771] or {}; ns.foreverLoot[258771][252765]={3,8,3}
link(258771,252765)
ns.foreverLoot[267474]=ns.foreverLoot[267474] or {}; ns.foreverLoot[267474][252765]={1,8,2}
link(267474,252765)
add(252767,"Al'Aketh Honor Guard",10,11,0,{[2521]={61.87,50.3,65.29,50.13,66.93,50.27,68.86,50.59,69.07,49.49}})
ns.foreverLoot[252022]=ns.foreverLoot[252022] or {}; ns.foreverLoot[252022][252767]={2,3,2}
link(252022,252767)
ns.foreverLoot[252032]=ns.foreverLoot[252032] or {}; ns.foreverLoot[252032][252767]={1,3,1}
link(252032,252767)
add(252802,"Hungry Bandit",8,9,0,{[2521]={46.0,80.1,47.94,79.68,47.97,81.21,48.45,83.18,48.86,84.42,49.3,83.1}})
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][252802]={1,16,1}
link(1181,252802)
ns.foreverLoot[1420]=ns.foreverLoot[1420] or {}; ns.foreverLoot[1420][252802]={1,16,1}
link(1420,252802)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][252802]={4,16,6}
link(2589,252802)
ns.foreverLoot[5572]=ns.foreverLoot[5572] or {}; ns.foreverLoot[5572][252802]={1,16,1}
link(5572,252802)
ns.foreverLoot[252022]=ns.foreverLoot[252022] or {}; ns.foreverLoot[252022][252802]={1,16,2}
link(252022,252802)
ns.foreverLoot[252028]=ns.foreverLoot[252028] or {}; ns.foreverLoot[252028][252802]={3,16,4}
link(252028,252802)
ns.foreverLoot[252030]=ns.foreverLoot[252030] or {}; ns.foreverLoot[252030][252802]={1,16,2}
link(252030,252802)
ns.foreverLoot[252031]=ns.foreverLoot[252031] or {}; ns.foreverLoot[252031][252802]={6,16,7}
link(252031,252802)
ns.foreverLoot[252032]=ns.foreverLoot[252032] or {}; ns.foreverLoot[252032][252802]={2,16,4}
link(252032,252802)
ns.foreverLoot[255663]=ns.foreverLoot[255663] or {}; ns.foreverLoot[255663][252802]={1,16,1}
link(255663,252802)
ns.foreverLoot[267474]=ns.foreverLoot[267474] or {}; ns.foreverLoot[267474][252802]={1,16,1}
link(267474,252802)
add(252820,"Bandit Highwayman",8,9,0,{[2521]={44.08,74.43,44.9,75.5,44.94,73.25,45.1,76.8,45.5,78.1,45.7,79.3,47.35,74.84,48.71,73.81,50.6,72.04,50.84,70.89,50.93,74.44,51.45,75.65,52.31,73.46}})
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][252820]={1,48,1}
link(774,252820)
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][252820]={3,48,3}
link(1181,252820)
ns.foreverLoot[1413]=ns.foreverLoot[1413] or {}; ns.foreverLoot[1413][252820]={1,48,1}
link(1413,252820)
ns.foreverLoot[1414]=ns.foreverLoot[1414] or {}; ns.foreverLoot[1414][252820]={1,48,1}
link(1414,252820)
ns.foreverLoot[1418]=ns.foreverLoot[1418] or {}; ns.foreverLoot[1418][252820]={1,48,1}
link(1418,252820)
ns.foreverLoot[1421]=ns.foreverLoot[1421] or {}; ns.foreverLoot[1421][252820]={1,48,1}
link(1421,252820)
ns.foreverLoot[2213]=ns.foreverLoot[2213] or {}; ns.foreverLoot[2213][252820]={1,48,1}
link(2213,252820)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][252820]={8,48,12}
link(2589,252820)
ns.foreverLoot[2774]=ns.foreverLoot[2774] or {}; ns.foreverLoot[2774][252820]={1,48,1}
link(2774,252820)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][252820]={2,48,2}
link(3013,252820)
ns.foreverLoot[3373]=ns.foreverLoot[3373] or {}; ns.foreverLoot[3373][252820]={1,48,1}
link(3373,252820)
ns.foreverLoot[4561]=ns.foreverLoot[4561] or {}; ns.foreverLoot[4561][252820]={1,48,1}
link(4561,252820)
ns.foreverLoot[8181]=ns.foreverLoot[8181] or {}; ns.foreverLoot[8181][252820]={1,48,1}
link(8181,252820)
ns.foreverLoot[211785]=ns.foreverLoot[211785] or {}; ns.foreverLoot[211785][252820]={1,48,1}
link(211785,252820)
ns.foreverLoot[211787]=ns.foreverLoot[211787] or {}; ns.foreverLoot[211787][252820]={1,48,1}
link(211787,252820)
ns.foreverLoot[252022]=ns.foreverLoot[252022] or {}; ns.foreverLoot[252022][252820]={6,48,11}
link(252022,252820)
ns.foreverLoot[252028]=ns.foreverLoot[252028] or {}; ns.foreverLoot[252028][252820]={8,48,11}
link(252028,252820)
ns.foreverLoot[252030]=ns.foreverLoot[252030] or {}; ns.foreverLoot[252030][252820]={4,48,7}
link(252030,252820)
ns.foreverLoot[252031]=ns.foreverLoot[252031] or {}; ns.foreverLoot[252031][252820]={9,48,12}
link(252031,252820)
ns.foreverLoot[252032]=ns.foreverLoot[252032] or {}; ns.foreverLoot[252032][252820]={5,48,7}
link(252032,252820)
ns.foreverLoot[255663]=ns.foreverLoot[255663] or {}; ns.foreverLoot[255663][252820]={2,48,2}
link(255663,252820)
ns.foreverLoot[267474]=ns.foreverLoot[267474] or {}; ns.foreverLoot[267474][252820]={6,48,10}
link(267474,252820)
add(253195,"Al'Aketh Preacher",8,9,0,{[2521]={61.21,64.52,61.63,61.87,61.68,66.79,62.89,65.94,64.25,66.02}})
ns.foreverLoot[1417]=ns.foreverLoot[1417] or {}; ns.foreverLoot[1417][253195]={1,6,1}
link(1417,253195)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][253195]={1,6,2}
link(2589,253195)
ns.foreverLoot[252022]=ns.foreverLoot[252022] or {}; ns.foreverLoot[252022][253195]={1,6,1}
link(252022,253195)
ns.foreverLoot[252031]=ns.foreverLoot[252031] or {}; ns.foreverLoot[252031][253195]={1,6,2}
link(252031,253195)
ns.foreverLoot[252032]=ns.foreverLoot[252032] or {}; ns.foreverLoot[252032][253195]={1,6,1}
link(252032,253195)
ns.foreverLoot[255663]=ns.foreverLoot[255663] or {}; ns.foreverLoot[255663][253195]={3,6,3}
link(255663,253195)
ns.foreverLoot[258771]=ns.foreverLoot[258771] or {}; ns.foreverLoot[258771][253195]={1,6,1}
link(258771,253195)
ns.foreverLoot[267474]=ns.foreverLoot[267474] or {}; ns.foreverLoot[267474][253195]={1,6,1}
link(267474,253195)
add(253282,"Shriekling Fledgling",8,9,0,{[2521]={51.4,68.7,51.7,66.2,51.7,67.6}})
ns.foreverLoot[1411]=ns.foreverLoot[1411] or {}; ns.foreverLoot[1411][253282]={1,3,1}
link(1411,253282)
ns.foreverLoot[2138]=ns.foreverLoot[2138] or {}; ns.foreverLoot[2138][253282]={1,3,1}
link(2138,253282)
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][253282]={2,3,2}
link(3299,253282)
ns.foreverLoot[3300]=ns.foreverLoot[3300] or {}; ns.foreverLoot[3300][253282]={1,3,1}
link(3300,253282)
add(253511,"Al'Aketh Pillager",8,9,0,{[2521]={61.16,66.21,63.66,61.55,64.18,66.05,64.22,64.05,65.9,64.53}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][253511]={1,11,1}
link(2589,253511)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][253511]={2,11,2}
link(3013,253511)
ns.foreverLoot[3190]=ns.foreverLoot[3190] or {}; ns.foreverLoot[3190][253511]={1,11,1}
link(3190,253511)
ns.foreverLoot[252022]=ns.foreverLoot[252022] or {}; ns.foreverLoot[252022][253511]={1,11,1}
link(252022,253511)
ns.foreverLoot[252028]=ns.foreverLoot[252028] or {}; ns.foreverLoot[252028][253511]={2,11,4}
link(252028,253511)
ns.foreverLoot[252031]=ns.foreverLoot[252031] or {}; ns.foreverLoot[252031][253511]={4,11,4}
link(252031,253511)
ns.foreverLoot[252032]=ns.foreverLoot[252032] or {}; ns.foreverLoot[252032][253511]={1,11,2}
link(252032,253511)
ns.foreverLoot[255663]=ns.foreverLoot[255663] or {}; ns.foreverLoot[255663][253511]={1,11,1}
link(255663,253511)
ns.foreverLoot[258771]=ns.foreverLoot[258771] or {}; ns.foreverLoot[258771][253511]={4,11,4}
link(258771,253511)
ns.foreverLoot[267474]=ns.foreverLoot[267474] or {}; ns.foreverLoot[267474][253511]={1,11,1}
link(267474,253511)
ns.foreverLoot[277073]=ns.foreverLoot[277073] or {}; ns.foreverLoot[277073][253511]={1,11,1}
link(277073,253511)
add(253526,"Bristleback Skullcrusher",42,43,0,{[2652]={61.88,24.79,62.88,23.63,69.77,23.21,71.79,23.05,73.28,23.14}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][253526]={2,7,4}
link(4306,253526)
ns.foreverLoot[15369]=ns.foreverLoot[15369] or {}; ns.foreverLoot[15369][253526]={1,7,1}
link(15369,253526)
add(253622,"Commander Haalien",10,10,0,{[2521]={65.48,36.32}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][253622]={1,2,2}
link(2589,253622)
ns.foreverLoot[252022]=ns.foreverLoot[252022] or {}; ns.foreverLoot[252022][253622]={1,2,2}
link(252022,253622)
ns.foreverLoot[252030]=ns.foreverLoot[252030] or {}; ns.foreverLoot[252030][253622]={1,2,1}
link(252030,253622)
add(254560,"Twilight Shadowmancer",39,40,0,{[2548]={44.24,47.22,44.5,49.6,45.48,55.84,45.7,46.1,45.76,48.21,46.09,49.35,46.23,47.03,46.26,44.76,46.96,48.26,47.04,50.48,47.31,46.14,47.35,51.16,47.43,44.53,48.0,49.7,48.1,47.1,48.8,48.2,49.89,46.19,50.07,47.11,50.21,43.13,50.93,45.43}})
ns.foreverLoot[866]=ns.foreverLoot[866] or {}; ns.foreverLoot[866][254560]={1,44,1}
link(866,254560)
ns.foreverLoot[3671]=ns.foreverLoot[3671] or {}; ns.foreverLoot[3671][254560]={4,44,4}
link(3671,254560)
ns.foreverLoot[3783]=ns.foreverLoot[3783] or {}; ns.foreverLoot[3783][254560]={1,44,1}
link(3783,254560)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][254560]={9,44,21}
link(4306,254560)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][254560]={4,44,4}
link(4338,254560)
ns.foreverLoot[5429]=ns.foreverLoot[5429] or {}; ns.foreverLoot[5429][254560]={2,44,2}
link(5429,254560)
ns.foreverLoot[5431]=ns.foreverLoot[5431] or {}; ns.foreverLoot[5431][254560]={1,44,1}
link(5431,254560)
ns.foreverLoot[10301]=ns.foreverLoot[10301] or {}; ns.foreverLoot[10301][254560]={1,44,1}
link(10301,254560)
add(254566,"Rowdy Rose",41,42,0,{[2652]={63.78,74.48,65.89,72.01,66.35,70.82,66.39,73.28,67.59,75.25,67.95,72.45,69.49,71.67}})
ns.foreverLoot[256036]=ns.foreverLoot[256036] or {}; ns.foreverLoot[256036][254566]={2,2,2}
link(256036,254566)
ns.foreverLoot[256037]=ns.foreverLoot[256037] or {}; ns.foreverLoot[256037][254566]={1,2,1}
link(256037,254566)
add(254567,"Terrible Tulip",41,42,0,{[2652]={63.94,74.57,65.19,75.69,67.14,71.8,68.3,72.44,72.09,69.97}})
ns.foreverLoot[2449]=ns.foreverLoot[2449] or {}; ns.foreverLoot[2449][254567]={1,3,1}
link(2449,254567)
ns.foreverLoot[256036]=ns.foreverLoot[256036] or {}; ns.foreverLoot[256036][254567]={3,3,3}
link(256036,254567)
ns.foreverLoot[256037]=ns.foreverLoot[256037] or {}; ns.foreverLoot[256037][254567]={2,3,2}
link(256037,254567)
add(254588,"Windsong Crawler",8,9,0,{[2521]={45.33,49.68,46.13,47.83,46.64,46.42,47.67,50.47,51.32,69.98,51.6,71.24,52.05,73.15,52.6,75.4,53.4,77.6,57.6,70.9}})
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][254588]={1,20,1}
link(774,254588)
ns.foreverLoot[1412]=ns.foreverLoot[1412] or {}; ns.foreverLoot[1412][254588]={1,20,1}
link(1412,254588)
ns.foreverLoot[2138]=ns.foreverLoot[2138] or {}; ns.foreverLoot[2138][254588]={1,20,1}
link(2138,254588)
ns.foreverLoot[2675]=ns.foreverLoot[2675] or {}; ns.foreverLoot[2675][254588]={6,20,6}
link(2675,254588)
ns.foreverLoot[2774]=ns.foreverLoot[2774] or {}; ns.foreverLoot[2774][254588]={1,20,1}
link(2774,254588)
ns.foreverLoot[4873]=ns.foreverLoot[4873] or {}; ns.foreverLoot[4873][254588]={11,20,11}
link(4873,254588)
ns.foreverLoot[4874]=ns.foreverLoot[4874] or {}; ns.foreverLoot[4874][254588]={7,20,7}
link(4874,254588)
add(254589,"Vulgara the Insatiable",8,8,1,{[2521]={42.67,52.55}})
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][254589]={1,2,1}
link(2672,254589)
ns.foreverLoot[3300]=ns.foreverLoot[3300] or {}; ns.foreverLoot[3300][254589]={1,2,1}
link(3300,254589)
ns.foreverLoot[4865]=ns.foreverLoot[4865] or {}; ns.foreverLoot[4865][254589]={1,2,1}
link(4865,254589)
add(254596,"Al'Aketh Healer",9,10,0,{[2521]={65.65,68.57,65.9,64.53,65.93,67.34,66.68,68.38}})
ns.foreverLoot[1414]=ns.foreverLoot[1414] or {}; ns.foreverLoot[1414][254596]={1,6,1}
link(1414,254596)
ns.foreverLoot[1417]=ns.foreverLoot[1417] or {}; ns.foreverLoot[1417][254596]={1,6,1}
link(1417,254596)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][254596]={1,6,1}
link(2589,254596)
ns.foreverLoot[3373]=ns.foreverLoot[3373] or {}; ns.foreverLoot[3373][254596]={1,6,1}
link(3373,254596)
ns.foreverLoot[252028]=ns.foreverLoot[252028] or {}; ns.foreverLoot[252028][254596]={3,6,3}
link(252028,254596)
ns.foreverLoot[252031]=ns.foreverLoot[252031] or {}; ns.foreverLoot[252031][254596]={2,6,3}
link(252031,254596)
ns.foreverLoot[267474]=ns.foreverLoot[267474] or {}; ns.foreverLoot[267474][254596]={1,6,1}
link(267474,254596)
add(254626,"Al'Aketh Assassin",9,10,0,{[2521]={54.78,60.15,55.85,59.33,55.94,60.39,56.18,58.13}})
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][254626]={4,84,4}
link(1181,254626)
ns.foreverLoot[1412]=ns.foreverLoot[1412] or {}; ns.foreverLoot[1412][254626]={2,84,2}
link(1412,254626)
ns.foreverLoot[1413]=ns.foreverLoot[1413] or {}; ns.foreverLoot[1413][254626]={1,84,1}
link(1413,254626)
ns.foreverLoot[1414]=ns.foreverLoot[1414] or {}; ns.foreverLoot[1414][254626]={1,84,1}
link(1414,254626)
ns.foreverLoot[1415]=ns.foreverLoot[1415] or {}; ns.foreverLoot[1415][254626]={1,84,1}
link(1415,254626)
ns.foreverLoot[1416]=ns.foreverLoot[1416] or {}; ns.foreverLoot[1416][254626]={1,84,1}
link(1416,254626)
ns.foreverLoot[1420]=ns.foreverLoot[1420] or {}; ns.foreverLoot[1420][254626]={1,84,1}
link(1420,254626)
ns.foreverLoot[1421]=ns.foreverLoot[1421] or {}; ns.foreverLoot[1421][254626]={1,84,1}
link(1421,254626)
ns.foreverLoot[1425]=ns.foreverLoot[1425] or {}; ns.foreverLoot[1425][254626]={1,84,1}
link(1425,254626)
ns.foreverLoot[2138]=ns.foreverLoot[2138] or {}; ns.foreverLoot[2138][254626]={1,84,1}
link(2138,254626)
ns.foreverLoot[2140]=ns.foreverLoot[2140] or {}; ns.foreverLoot[2140][254626]={1,84,1}
link(2140,254626)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][254626]={21,84,32}
link(2589,254626)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][254626]={5,84,5}
link(3013,254626)
ns.foreverLoot[3291]=ns.foreverLoot[3291] or {}; ns.foreverLoot[3291][254626]={1,84,1}
link(3291,254626)
ns.foreverLoot[14090]=ns.foreverLoot[14090] or {}; ns.foreverLoot[14090][254626]={1,84,1}
link(14090,254626)
ns.foreverLoot[252022]=ns.foreverLoot[252022] or {}; ns.foreverLoot[252022][254626]={8,84,11}
link(252022,254626)
ns.foreverLoot[252028]=ns.foreverLoot[252028] or {}; ns.foreverLoot[252028][254626]={10,84,14}
link(252028,254626)
ns.foreverLoot[252030]=ns.foreverLoot[252030] or {}; ns.foreverLoot[252030][254626]={8,84,13}
link(252030,254626)
ns.foreverLoot[252031]=ns.foreverLoot[252031] or {}; ns.foreverLoot[252031][254626]={27,84,40}
link(252031,254626)
ns.foreverLoot[252032]=ns.foreverLoot[252032] or {}; ns.foreverLoot[252032][254626]={10,84,17}
link(252032,254626)
ns.foreverLoot[255663]=ns.foreverLoot[255663] or {}; ns.foreverLoot[255663][254626]={5,84,5}
link(255663,254626)
ns.foreverLoot[267474]=ns.foreverLoot[267474] or {}; ns.foreverLoot[267474][254626]={7,84,12}
link(267474,254626)
add(255238,"Magram Outrunner",40,41,0,{[2652]={46.39,52.28,46.65,42.11,59.58,82.19}})
ns.foreverLoot[260351]=ns.foreverLoot[260351] or {}; ns.foreverLoot[260351][255238]={1,1,1}
link(260351,255238)
add(255534,"\"Badwind\" Bennic",7,7,0,{[2521]={50.4,33.5}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][255534]={1,2,1}
link(2589,255534)
ns.foreverLoot[252031]=ns.foreverLoot[252031] or {}; ns.foreverLoot[252031][255534]={1,2,1}
link(252031,255534)
ns.foreverLoot[267474]=ns.foreverLoot[267474] or {}; ns.foreverLoot[267474][255534]={1,2,1}
link(267474,255534)
add(255769,"Redridge Brute",37,38,0,{[2548]={16.63,72.44,17.33,71.32,17.84,70.36,20.2,70.61,28.7,59.5,29.54,58.88,29.85,65.01,30.2,57.5,30.41,67.74,30.43,66.49,30.51,61.05,31.1,63.8,31.85,57.93,32.23,60.1,32.46,62.56,32.63,60.88,33.05,61.97}})
ns.foreverLoot[3779]=ns.foreverLoot[3779] or {}; ns.foreverLoot[3779][255769]={1,38,1}
link(3779,255769)
ns.foreverLoot[3817]=ns.foreverLoot[3817] or {}; ns.foreverLoot[3817][255769]={1,38,1}
link(3817,255769)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][255769]={17,38,39}
link(4306,255769)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][255769]={2,38,2}
link(4338,255769)
ns.foreverLoot[9355]=ns.foreverLoot[9355] or {}; ns.foreverLoot[9355][255769]={5,38,5}
link(9355,255769)
ns.foreverLoot[20763]=ns.foreverLoot[20763] or {}; ns.foreverLoot[20763][255769]={4,38,4}
link(20763,255769)
add(255770,"Redridge Mystic",36,37,0,{[2548]={16.11,73.31,16.72,72.28,17.69,70.77,18.73,70.1,19.97,72.12,20.19,70.56,28.72,57.87,29.48,59.45,29.73,56.76,30.52,66.7,30.8,56.1,30.88,67.6,31.28,63.83,31.54,56.82,31.8,59.1,31.93,60.84}})
ns.foreverLoot[3785]=ns.foreverLoot[3785] or {}; ns.foreverLoot[3785][255770]={1,32,1}
link(3785,255770)
ns.foreverLoot[3814]=ns.foreverLoot[3814] or {}; ns.foreverLoot[3814][255770]={1,32,1}
link(3814,255770)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][255770]={11,32,22}
link(4306,255770)
ns.foreverLoot[7446]=ns.foreverLoot[7446] or {}; ns.foreverLoot[7446][255770]={1,32,1}
link(7446,255770)
ns.foreverLoot[9355]=ns.foreverLoot[9355] or {}; ns.foreverLoot[9355][255770]={1,32,1}
link(9355,255770)
ns.foreverLoot[20763]=ns.foreverLoot[20763] or {}; ns.foreverLoot[20763][255770]={2,32,2}
link(20763,255770)
add(255772,"Redridge Trapper",36,37,0,{[2548]={16.33,72.98,16.51,72.01,17.84,70.85,18.97,70.11,19.88,71.45,21.17,68.0,21.31,69.92,28.81,58.46,29.59,59.35,30.19,61.03,30.27,66.32,30.31,57.58,30.84,56.44,30.89,63.75,31.11,67.15,31.22,66.49,31.83,60.78,31.96,60.06,32.02,53.73,32.02,63.07,33.1,61.8}})
ns.foreverLoot[3402]=ns.foreverLoot[3402] or {}; ns.foreverLoot[3402][255772]={2,36,2}
link(3402,255772)
ns.foreverLoot[3778]=ns.foreverLoot[3778] or {}; ns.foreverLoot[3778][255772]={2,36,2}
link(3778,255772)
ns.foreverLoot[3809]=ns.foreverLoot[3809] or {}; ns.foreverLoot[3809][255772]={1,36,1}
link(3809,255772)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][255772]={18,36,30}
link(4306,255772)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][255772]={3,36,3}
link(4338,255772)
ns.foreverLoot[9355]=ns.foreverLoot[9355] or {}; ns.foreverLoot[9355][255772]={1,36,1}
link(9355,255772)
ns.foreverLoot[20763]=ns.foreverLoot[20763] or {}; ns.foreverLoot[20763][255772]={4,36,4}
link(20763,255772)
add(255774,"Redridge Scout",35,36,0,{[2548]={19.53,72.26,20.39,70.99,29.51,59.6,30.55,66.84,30.59,64.38,30.65,67.71,30.69,65.91,30.88,55.76,31.38,61.45,31.5,56.7,31.53,57.72,31.58,66.61,31.72,59.03,31.9,63.5,32.88,61.91}})
ns.foreverLoot[1705]=ns.foreverLoot[1705] or {}; ns.foreverLoot[1705][255774]={1,26,1}
link(1705,255774)
ns.foreverLoot[3402]=ns.foreverLoot[3402] or {}; ns.foreverLoot[3402][255774]={2,26,2}
link(3402,255774)
ns.foreverLoot[3817]=ns.foreverLoot[3817] or {}; ns.foreverLoot[3817][255774]={1,26,1}
link(3817,255774)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][255774]={8,26,12}
link(4306,255774)
ns.foreverLoot[20763]=ns.foreverLoot[20763] or {}; ns.foreverLoot[20763][255774]={3,26,3}
link(20763,255774)
ns.foreverLoot[248693]=ns.foreverLoot[248693] or {}; ns.foreverLoot[248693][255774]={1,26,1}
link(248693,255774)
add(255851,"Mature Paletusk",38,39,0,{[2548]={38.43,42.16,64.58,26.62,65.39,25.72,66.0,26.6,66.84,30.87,67.3,27.95,67.45,29.43,67.56,26.32,68.38,27.18,68.82,32.76,69.57,28.79,69.83,33.4,69.98,30.04,70.1,31.66,70.11,31.04,71.04,29.43,71.08,49.65,71.35,31.27,71.45,30.12,71.8,26.36,71.8,33.03,72.14,50.25,72.74,49.82,73.19,51.0,74.24,61.37,74.52,51.7,77.14,60.27,77.53,20.76,78.1,57.08,78.82,28.72,81.6,23.9,82.0,25.7}})
ns.foreverLoot[769]=ns.foreverLoot[769] or {}; ns.foreverLoot[769][255851]={34,76,34}
link(769,255851)
ns.foreverLoot[2295]=ns.foreverLoot[2295] or {}; ns.foreverLoot[2295][255851]={14,76,14}
link(2295,255851)
ns.foreverLoot[3403]=ns.foreverLoot[3403] or {}; ns.foreverLoot[3403][255851]={24,76,24}
link(3403,255851)
ns.foreverLoot[3792]=ns.foreverLoot[3792] or {}; ns.foreverLoot[3792][255851]={1,76,1}
link(3792,255851)
ns.foreverLoot[3800]=ns.foreverLoot[3800] or {}; ns.foreverLoot[3800][255851]={1,76,1}
link(3800,255851)
ns.foreverLoot[3808]=ns.foreverLoot[3808] or {}; ns.foreverLoot[3808][255851]={1,76,1}
link(3808,255851)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][255851]={53,64,53}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][255851]={11,64,11}
ns.foreverLoot[4636]=ns.foreverLoot[4636] or {}; ns.foreverLoot[4636][255851]={1,76,1}
link(4636,255851)
ns.foreverLoot[8746]=ns.foreverLoot[8746] or {}; ns.foreverLoot[8746][255851]={1,76,1}
link(8746,255851)
ns.foreverLoot[9885]=ns.foreverLoot[9885] or {}; ns.foreverLoot[9885][255851]={1,76,1}
link(9885,255851)
ns.foreverLoot[9895]=ns.foreverLoot[9895] or {}; ns.foreverLoot[9895][255851]={1,76,1}
link(9895,255851)
ns.foreverLoot[12030]=ns.foreverLoot[12030] or {}; ns.foreverLoot[12030][255851]={1,76,1}
link(12030,255851)
add(255898,"Murloc Oracle",38,39,0,{[2548]={68.1,71.4,70.87,67.0,70.89,68.24,70.99,65.49,71.05,64.22,71.15,70.95,72.1,63.7,72.17,61.54,73.91,67.68,74.2,66.23,74.61,61.97,75.06,75.6,75.42,63.22,75.69,68.52,75.94,74.52,76.43,71.23,76.99,70.74,77.54,71.95}})
ns.foreverLoot[3783]=ns.foreverLoot[3783] or {}; ns.foreverLoot[3783][255898]={1,28,1}
link(3783,255898)
ns.foreverLoot[3807]=ns.foreverLoot[3807] or {}; ns.foreverLoot[3807][255898]={1,28,1}
link(3807,255898)
ns.foreverLoot[4603]=ns.foreverLoot[4603] or {}; ns.foreverLoot[4603][255898]={1,28,3}
link(4603,255898)
ns.foreverLoot[5524]=ns.foreverLoot[5524] or {}; ns.foreverLoot[5524][255898]={9,28,9}
link(5524,255898)
ns.foreverLoot[6420]=ns.foreverLoot[6420] or {}; ns.foreverLoot[6420][255898]={1,28,1}
link(6420,255898)
add(255899,"Murloc Tideskimmer",37,38,0,{[2548]={66.35,73.08,66.75,74.2,67.6,73.6,68.09,71.51,69.9,68.3,70.42,71.2,70.77,65.94,71.05,64.22,71.08,68.9,71.32,67.0,73.98,71.08,74.86,61.72,75.43,62.87,75.8,72.24,75.92,68.2}})
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][255899]={1,37,1}
link(3928,255899)
ns.foreverLoot[4603]=ns.foreverLoot[4603] or {}; ns.foreverLoot[4603][255899]={1,37,3}
link(4603,255899)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][255899]={1,37,1}
link(6149,255899)
add(255901,"Sand Crawler",36,37,0,{[2548]={70.5,69.4,70.77,68.16,71.27,65.06,71.51,67.52,72.91,70.67,73.13,72.07,73.86,61.95,74.38,64.54,75.55,62.68,76.19,74.05,77.02,62.86}})
ns.foreverLoot[3010]=ns.foreverLoot[3010] or {}; ns.foreverLoot[3010][255901]={7,33,7}
link(3010,255901)
ns.foreverLoot[5524]=ns.foreverLoot[5524] or {}; ns.foreverLoot[5524][255901]={17,33,17}
link(5524,255901)
ns.foreverLoot[5569]=ns.foreverLoot[5569] or {}; ns.foreverLoot[5569][255901]={9,33,9}
link(5569,255901)
ns.foreverLoot[12206]=ns.foreverLoot[12206] or {}; ns.foreverLoot[12206][255901]={10,33,10}
link(12206,255901)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][255901]={12,33,12}
link(17057,255901)
ns.foreverLoot[248692]=ns.foreverLoot[248692] or {}; ns.foreverLoot[248692][255901]={1,33,1}
link(248692,255901)
add(255906,"Snargl",40,40,1,{[2548]={16.15,73.46,16.84,71.95}})
ns.foreverLoot[9288]=ns.foreverLoot[9288] or {}; ns.foreverLoot[9288][255906]={1,1,1}
link(9288,255906)
add(256092,"Shadowgale Shriekling",10,11,0,{[2521]={59.25,40.38,59.54,38.21,59.8,42.18,60.18,37.02,60.4,34.65,61.36,38.43,61.9,36.3,62.42,37.74,62.7,39.5}})
ns.foreverLoot[1509]=ns.foreverLoot[1509] or {}; ns.foreverLoot[1509][256092]={1,26,1}
link(1509,256092)
ns.foreverLoot[1512]=ns.foreverLoot[1512] or {}; ns.foreverLoot[1512][256092]={1,26,1}
link(1512,256092)
ns.foreverLoot[3299]=ns.foreverLoot[3299] or {}; ns.foreverLoot[3299][256092]={17,26,17}
link(3299,256092)
ns.foreverLoot[5071]=ns.foreverLoot[5071] or {}; ns.foreverLoot[5071][256092]={1,26,1}
link(5071,256092)
ns.foreverLoot[5635]=ns.foreverLoot[5635] or {}; ns.foreverLoot[5635][256092]={1,26,1}
link(5635,256092)
ns.foreverLoot[15299]=ns.foreverLoot[15299] or {}; ns.foreverLoot[15299][256092]={1,26,1}
link(15299,256092)
ns.foreverLoot[252671]=ns.foreverLoot[252671] or {}; ns.foreverLoot[252671][256092]={9,26,9}
link(252671,256092)
add(256383,"Meadowsbrook Farmhand",35,36,0,{[2548]={43.49,81.86,43.71,78.53,44.26,82.4,45.1,79.38,45.22,80.66,45.95,77.73,46.18,81.78,46.7,83.4,46.82,80.86}})
ns.foreverLoot[2277]=ns.foreverLoot[2277] or {}; ns.foreverLoot[2277][256383]={1,25,1}
link(2277,256383)
ns.foreverLoot[3782]=ns.foreverLoot[3782] or {}; ns.foreverLoot[3782][256383]={1,25,1}
link(3782,256383)
ns.foreverLoot[3816]=ns.foreverLoot[3816] or {}; ns.foreverLoot[3816][256383]={1,25,1}
link(3816,256383)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][256383]={7,25,14}
link(4306,256383)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][256383]={1,25,1}
link(4338,256383)
add(256433,"Woodworker",32,33,0,{[2548]={37.65,60.99,39.96,59.42,40.39,60.32,41.31,64.79,41.43,62.03}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][256433]={2,10,2}
link(4306,256433)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][256433]={1,10,1}
link(4338,256433)
ns.foreverLoot[248688]=ns.foreverLoot[248688] or {}; ns.foreverLoot[248688][256433]={1,10,1}
link(248688,256433)
add(256434,"Turner's Mill Lumberjack",37,38,0,{[2548]={37.4,66.2,37.87,59.34,38.1,61.33,38.31,65.03,38.7,56.8,39.14,64.95,39.72,59.45,39.98,62.89,40.19,60.97,40.4,57.7,41.36,63.44,41.58,58.77,41.6,65.11,41.69,60.97,41.7,64.2,42.1,68.7}})
ns.foreverLoot[3814]=ns.foreverLoot[3814] or {}; ns.foreverLoot[3814][256434]={1,64,1}
link(3814,256434)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][256434]={19,64,40}
link(4306,256434)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][256434]={3,64,3}
link(4338,256434)
ns.foreverLoot[9898]=ns.foreverLoot[9898] or {}; ns.foreverLoot[9898][256434]={1,64,1}
link(9898,256434)
add(256795,"Twilight Fanatic",42,43,0,{[2548]={26.56,40.28,28.33,39.21,28.38,43.21,28.49,41.98,28.78,40.88,29.01,45.33,29.37,39.76,29.49,44.09,29.58,41.2,29.68,42.86,30.42,44.49,30.7,41.71,32.08,41.1}})
ns.foreverLoot[866]=ns.foreverLoot[866] or {}; ns.foreverLoot[866][256795]={1,46,1}
link(866,256795)
ns.foreverLoot[3671]=ns.foreverLoot[3671] or {}; ns.foreverLoot[3671][256795]={3,46,3}
link(3671,256795)
ns.foreverLoot[3963]=ns.foreverLoot[3963] or {}; ns.foreverLoot[3963][256795]={1,46,1}
link(3963,256795)
ns.foreverLoot[4017]=ns.foreverLoot[4017] or {}; ns.foreverLoot[4017][256795]={1,46,1}
link(4017,256795)
ns.foreverLoot[4024]=ns.foreverLoot[4024] or {}; ns.foreverLoot[4024][256795]={1,46,1}
link(4024,256795)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][256795]={7,46,7}
link(4306,256795)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][256795]={10,46,15}
link(4338,256795)
ns.foreverLoot[4637]=ns.foreverLoot[4637] or {}; ns.foreverLoot[4637][256795]={1,46,1}
link(4637,256795)
ns.foreverLoot[5429]=ns.foreverLoot[5429] or {}; ns.foreverLoot[5429][256795]={5,46,5}
link(5429,256795)
ns.foreverLoot[5431]=ns.foreverLoot[5431] or {}; ns.foreverLoot[5431][256795]={3,46,3}
link(5431,256795)
ns.foreverLoot[6438]=ns.foreverLoot[6438] or {}; ns.foreverLoot[6438][256795]={3,46,3}
link(6438,256795)
ns.foreverLoot[8194]=ns.foreverLoot[8194] or {}; ns.foreverLoot[8194][256795]={1,46,1}
link(8194,256795)
ns.foreverLoot[9910]=ns.foreverLoot[9910] or {}; ns.foreverLoot[9910][256795]={1,46,1}
link(9910,256795)
ns.foreverLoot[10094]=ns.foreverLoot[10094] or {}; ns.foreverLoot[10094][256795]={1,46,1}
link(10094,256795)
ns.foreverLoot[213543]=ns.foreverLoot[213543] or {}; ns.foreverLoot[213543][256795]={1,46,1}
link(213543,256795)
add(256797,"Twilight Corrupter",42,43,0,{[2548]={25.43,40.5,25.87,46.78,25.98,43.42,26.61,44.1,26.95,42.58,26.95,46.87,27.91,38.75,28.06,37.6,28.12,41.51,28.5,39.43,28.87,41.96,29.05,41.0,29.53,42.8,29.62,40.42}})
ns.foreverLoot[3671]=ns.foreverLoot[3671] or {}; ns.foreverLoot[3671][256797]={2,40,2}
link(3671,256797)
ns.foreverLoot[3986]=ns.foreverLoot[3986] or {}; ns.foreverLoot[3986][256797]={1,40,1}
link(3986,256797)
ns.foreverLoot[4001]=ns.foreverLoot[4001] or {}; ns.foreverLoot[4001][256797]={1,40,1}
link(4001,256797)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][256797]={1,40,1}
link(4306,256797)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][256797]={10,40,17}
link(4338,256797)
ns.foreverLoot[5429]=ns.foreverLoot[5429] or {}; ns.foreverLoot[5429][256797]={2,40,2}
link(5429,256797)
ns.foreverLoot[5431]=ns.foreverLoot[5431] or {}; ns.foreverLoot[5431][256797]={2,40,2}
link(5431,256797)
ns.foreverLoot[6438]=ns.foreverLoot[6438] or {}; ns.foreverLoot[6438][256797]={3,40,3}
link(6438,256797)
add(256798,"Twilight Neophyte",37,38,0,{[2548]={43.16,46.26,43.8,48.6,44.46,47.32,45.33,49.12,45.7,46.1,46.03,48.08,46.24,53.7,46.52,49.36,46.83,44.75,46.89,47.94,46.94,50.34,47.58,50.35,47.95,49.08,48.7,50.3,48.81,45.31,49.19,48.39,49.7,52.6,49.79,47.8,49.86,46.84,50.3,53.7,51.17,44.78,51.6,46.18,52.76,44.63}})
ns.foreverLoot[3797]=ns.foreverLoot[3797] or {}; ns.foreverLoot[3797][256798]={1,41,1}
link(3797,256798)
ns.foreverLoot[3817]=ns.foreverLoot[3817] or {}; ns.foreverLoot[3817][256798]={1,41,1}
link(3817,256798)
ns.foreverLoot[4041]=ns.foreverLoot[4041] or {}; ns.foreverLoot[4041][256798]={1,41,1}
link(4041,256798)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][256798]={7,41,14}
link(4306,256798)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][256798]={2,41,2}
link(4338,256798)
ns.foreverLoot[5429]=ns.foreverLoot[5429] or {}; ns.foreverLoot[5429][256798]={2,41,2}
link(5429,256798)
ns.foreverLoot[6438]=ns.foreverLoot[6438] or {}; ns.foreverLoot[6438][256798]={3,41,3}
link(6438,256798)
ns.foreverLoot[248690]=ns.foreverLoot[248690] or {}; ns.foreverLoot[248690][256798]={1,41,1}
link(248690,256798)
add(256799,"Twilight Champion",43,44,0,{[2548]={25.25,39.91,25.71,43.54,26.43,44.75,26.73,42.51,26.78,41.3,26.95,46.87,27.29,43.86,27.8,39.88,27.81,38.93,28.11,37.59,28.38,38.87,28.87,41.43,28.95,40.09,29.21,44.67,29.52,41.16,29.9,42.1,31.4,33.5}})
ns.foreverLoot[3671]=ns.foreverLoot[3671] or {}; ns.foreverLoot[3671][256799]={2,61,2}
link(3671,256799)
ns.foreverLoot[3942]=ns.foreverLoot[3942] or {}; ns.foreverLoot[3942][256799]={1,61,1}
link(3942,256799)
ns.foreverLoot[4000]=ns.foreverLoot[4000] or {}; ns.foreverLoot[4000][256799]={1,61,1}
link(4000,256799)
ns.foreverLoot[4002]=ns.foreverLoot[4002] or {}; ns.foreverLoot[4002][256799]={1,61,1}
link(4002,256799)
ns.foreverLoot[4047]=ns.foreverLoot[4047] or {}; ns.foreverLoot[4047][256799]={1,61,1}
link(4047,256799)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][256799]={8,61,12}
link(4306,256799)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][256799]={13,61,18}
link(4338,256799)
ns.foreverLoot[4738]=ns.foreverLoot[4738] or {}; ns.foreverLoot[4738][256799]={1,61,1}
link(4738,256799)
ns.foreverLoot[5429]=ns.foreverLoot[5429] or {}; ns.foreverLoot[5429][256799]={4,61,4}
link(5429,256799)
ns.foreverLoot[5431]=ns.foreverLoot[5431] or {}; ns.foreverLoot[5431][256799]={2,61,2}
link(5431,256799)
ns.foreverLoot[6438]=ns.foreverLoot[6438] or {}; ns.foreverLoot[6438][256799]={1,61,1}
link(6438,256799)
ns.foreverLoot[7909]=ns.foreverLoot[7909] or {}; ns.foreverLoot[7909][256799]={1,61,1}
link(7909,256799)
ns.foreverLoot[213546]=ns.foreverLoot[213546] or {}; ns.foreverLoot[213546][256799]={1,61,1}
link(213546,256799)
add(256800,"Twilight Enforcer",45,45,1,{[2548]={26.22,43.65,27.46,41.92,27.63,42.64,28.46,39.39,28.65,41.89,28.87,43.0}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][256800]={2,4,3}
link(4338,256800)
add(256801,"Murloc Warrior",40,41,0,{[2548]={66.74,74.26,67.7,73.7,70.5,61.8,70.84,68.34,70.91,67.15,71.1,65.5,71.3,63.06,71.97,60.97,72.17,61.76,72.4,63.0,73.86,67.68,74.25,65.91,74.32,64.8,74.67,61.93,75.06,75.6,75.89,74.39,76.22,71.42,77.78,71.66,77.93,73.65}})
ns.foreverLoot[3940]=ns.foreverLoot[3940] or {}; ns.foreverLoot[3940][256801]={1,28,1}
link(3940,256801)
ns.foreverLoot[4419]=ns.foreverLoot[4419] or {}; ns.foreverLoot[4419][256801]={1,28,1}
link(4419,256801)
ns.foreverLoot[4603]=ns.foreverLoot[4603] or {}; ns.foreverLoot[4603][256801]={1,28,3}
link(4603,256801)
ns.foreverLoot[5524]=ns.foreverLoot[5524] or {}; ns.foreverLoot[5524][256801]={12,28,12}
link(5524,256801)
ns.foreverLoot[7556]=ns.foreverLoot[7556] or {}; ns.foreverLoot[7556][256801]={1,28,1}
link(7556,256801)
add(256807,"Shore Crawler",39,40,0,{[2548]={78.57,50.08,79.33,49.15,80.38,19.23,80.42,49.64,81.71,48.69,81.96,20.3,83.02,47.67,83.25,43.79,83.49,22.04,83.83,46.63,84.88,45.09,85.85,43.96,86.2,42.54,86.49,33.19,86.98,41.73,87.08,40.48,87.7,39.14,87.99,29.79,88.72,34.52,88.81,31.79,89.08,39.8}})
ns.foreverLoot[3010]=ns.foreverLoot[3010] or {}; ns.foreverLoot[3010][256807]={5,34,5}
link(3010,256807)
ns.foreverLoot[5524]=ns.foreverLoot[5524] or {}; ns.foreverLoot[5524][256807]={9,34,9}
link(5524,256807)
ns.foreverLoot[5569]=ns.foreverLoot[5569] or {}; ns.foreverLoot[5569][256807]={6,34,6}
link(5569,256807)
ns.foreverLoot[7475]=ns.foreverLoot[7475] or {}; ns.foreverLoot[7475][256807]={1,34,1}
link(7475,256807)
ns.foreverLoot[12206]=ns.foreverLoot[12206] or {}; ns.foreverLoot[12206][256807]={10,34,10}
link(12206,256807)
ns.foreverLoot[17057]=ns.foreverLoot[17057] or {}; ns.foreverLoot[17057][256807]={9,34,9}
link(17057,256807)
ns.foreverLoot[248691]=ns.foreverLoot[248691] or {}; ns.foreverLoot[248691][256807]={1,34,1}
link(248691,256807)
add(256899,"Chogg'Zac",41,41,1,{[2548]={45.01,50.98}})
ns.foreverLoot[5429]=ns.foreverLoot[5429] or {}; ns.foreverLoot[5429][256899]={1,4,1}
link(5429,256899)
add(256952,"Twilight Raider",39,40,0,{[2548]={43.33,46.42,44.31,47.19,45.31,49.22,45.4,52.3,45.72,47.7,46.17,50.97,46.24,53.7,46.4,49.39,46.71,47.46,46.83,52.57,47.0,48.2,47.1,45.8,47.46,44.56,47.8,43.3,47.84,49.12,48.12,50.88,48.7,49.9,49.07,48.32,49.15,51.45,49.17,47.54,49.9,47.09,50.16,48.84,51.75,50.13,52.0,44.77,52.28,43.69,53.54,45.77}})
ns.foreverLoot[3671]=ns.foreverLoot[3671] or {}; ns.foreverLoot[3671][256952]={3,40,3}
link(3671,256952)
ns.foreverLoot[3811]=ns.foreverLoot[3811] or {}; ns.foreverLoot[3811][256952]={1,40,1}
link(3811,256952)
ns.foreverLoot[3864]=ns.foreverLoot[3864] or {}; ns.foreverLoot[3864][256952]={1,40,1}
link(3864,256952)
ns.foreverLoot[4044]=ns.foreverLoot[4044] or {}; ns.foreverLoot[4044][256952]={1,40,1}
link(4044,256952)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][256952]={11,40,18}
link(4306,256952)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][256952]={1,40,1}
link(4338,256952)
ns.foreverLoot[5429]=ns.foreverLoot[5429] or {}; ns.foreverLoot[5429][256952]={2,40,2}
link(5429,256952)
ns.foreverLoot[5431]=ns.foreverLoot[5431] or {}; ns.foreverLoot[5431][256952]={1,40,1}
link(5431,256952)
ns.foreverLoot[6438]=ns.foreverLoot[6438] or {}; ns.foreverLoot[6438][256952]={1,40,1}
link(6438,256952)
ns.foreverLoot[15214]=ns.foreverLoot[15214] or {}; ns.foreverLoot[15214][256952]={1,40,1}
link(15214,256952)
ns.foreverLoot[248690]=ns.foreverLoot[248690] or {}; ns.foreverLoot[248690][256952]={1,40,1}
link(248690,256952)
add(256966,"Skypriest Aanders",8,8,0,{[2521]={41.03,64.17}})
ns.foreverLoot[252031]=ns.foreverLoot[252031] or {}; ns.foreverLoot[252031][256966]={1,1,1}
link(252031,256966)
add(256996,"Al'Aketh Warrior",7,8,0,{[2521]={41.1,63.87}})
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][256996]={2,3,2}
link(159,256996)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][256996]={1,3,1}
link(2589,256996)
ns.foreverLoot[4540]=ns.foreverLoot[4540] or {}; ns.foreverLoot[4540][256996]={1,3,1}
link(4540,256996)
add(257001,"Old Rot-Chum",42,42,1,{[2548]={77.34,72.16}})
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][257001]={1,4,1}
link(7973,257001)
add(257017,"Twilight Worg",37,38,0,{[2548]={27.47,40.13,44.51,47.17,46.05,47.8,46.76,47.89,47.1,45.8,47.35,44.49,47.93,49.7,49.0,51.4,49.4,45.46,49.9,52.8,49.97,46.63,50.4,53.8,51.37,44.33,52.37,43.72,53.02,45.79}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][257017]={3,5,3}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][257017]={1,5,1}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][257017]={1,5,1}
add(257521,"High Order Apprentice",5,6,0,{[2521]={46.08,40.04,46.64,38.06,46.82,38.96}})
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][257521]={2,14,2}
link(118,257521)
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][257521]={6,14,6}
link(159,257521)
ns.foreverLoot[1374]=ns.foreverLoot[1374] or {}; ns.foreverLoot[1374][257521]={1,14,1}
link(1374,257521)
ns.foreverLoot[1412]=ns.foreverLoot[1412] or {}; ns.foreverLoot[1412][257521]={1,14,1}
link(1412,257521)
ns.foreverLoot[2211]=ns.foreverLoot[2211] or {}; ns.foreverLoot[2211][257521]={1,14,1}
link(2211,257521)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][257521]={5,14,7}
link(2589,257521)
ns.foreverLoot[4540]=ns.foreverLoot[4540] or {}; ns.foreverLoot[4540][257521]={6,14,6}
link(4540,257521)
add(257861,"Admiral Lamora",45,45,0,{[2548]={90.72,29.32}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][257861]={1,3,2}
link(4338,257861)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][257861]={1,3,1}
link(6149,257861)
add(257901,"Eastsea Buccaneer",41,42,0,{[2548]={81.83,43.87,82.93,42.74,83.35,44.29,83.87,40.66,84.79,38.82,85.6,39.9,85.7,34.13,85.98,38.49,86.7,32.24,87.08,33.52,87.27,37.73,87.39,39.13,87.68,34.99,87.7,36.44,87.9,27.69,88.5,41.6,88.52,40.48,88.96,28.1,89.3,39.71,89.57,29.37,89.99,27.92,90.0,40.44}})
ns.foreverLoot[1685]=ns.foreverLoot[1685] or {}; ns.foreverLoot[1685][257901]={1,42,1}
link(1685,257901)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][257901]={3,42,3}
link(4306,257901)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][257901]={14,42,21}
link(4338,257901)
ns.foreverLoot[7910]=ns.foreverLoot[7910] or {}; ns.foreverLoot[7910][257901]={1,42,1}
link(7910,257901)
ns.foreverLoot[9881]=ns.foreverLoot[9881] or {}; ns.foreverLoot[9881][257901]={1,42,1}
link(9881,257901)
add(257910,"Eastsea Musketeer",42,43,0,{[2548]={83.0,42.5,83.33,44.1,83.55,41.05,83.59,45.68,84.52,34.72,84.58,38.61,85.08,39.4,85.33,32.25,85.6,37.93,86.24,33.15,86.74,37.73,87.15,38.64,87.28,34.54,87.3,39.7,87.82,36.17,87.85,33.59,88.03,37.92,88.73,40.57,88.99,28.02,89.64,29.03,90.02,39.68}})
ns.foreverLoot[4023]=ns.foreverLoot[4023] or {}; ns.foreverLoot[4023][257910]={2,48,2}
link(4023,257910)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][257910]={2,48,2}
link(4306,257910)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][257910]={14,48,21}
link(4338,257910)
ns.foreverLoot[213546]=ns.foreverLoot[213546] or {}; ns.foreverLoot[213546][257910]={1,48,1}
link(213546,257910)
add(257915,"Eastsea Raider",44,45,0,{[2548]={77.75,31.95,77.82,37.09,78.0,36.4,78.18,33.82,78.4,30.2,78.51,31.07,78.68,37.8,78.82,32.75,78.88,39.43,79.33,36.29,79.45,34.74,79.64,37.84,79.89,32.64,80.67,33.38,87.67,27.31,88.4,25.86,90.45,28.99,90.63,39.1}})
ns.foreverLoot[4007]=ns.foreverLoot[4007] or {}; ns.foreverLoot[4007][257915]={1,51,1}
link(4007,257915)
ns.foreverLoot[4017]=ns.foreverLoot[4017] or {}; ns.foreverLoot[4017][257915]={1,51,1}
link(4017,257915)
ns.foreverLoot[4018]=ns.foreverLoot[4018] or {}; ns.foreverLoot[4018][257915]={1,51,1}
link(4018,257915)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][257915]={6,51,10}
link(4306,257915)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][257915]={16,51,25}
link(4338,257915)
ns.foreverLoot[4737]=ns.foreverLoot[4737] or {}; ns.foreverLoot[4737][257915]={1,51,1}
link(4737,257915)
ns.foreverLoot[8121]=ns.foreverLoot[8121] or {}; ns.foreverLoot[8121][257915]={1,51,1}
link(8121,257915)
ns.foreverLoot[9907]=ns.foreverLoot[9907] or {}; ns.foreverLoot[9907][257915]={1,51,1}
link(9907,257915)
ns.foreverLoot[213547]=ns.foreverLoot[213547] or {}; ns.foreverLoot[213547][257915]={1,51,1}
link(213547,257915)
add(257916,"Eastsea Bombardier",43,44,0,{[2548]={78.03,37.37,78.2,30.8,78.5,34.52,78.81,35.92,78.88,39.22,78.99,38.4,79.01,32.45,79.1,30.0,79.41,34.86,79.71,31.47,79.82,37.67,80.1,32.4,88.07,25.86,90.45,28.84,90.64,39.1}})
ns.foreverLoot[3936]=ns.foreverLoot[3936] or {}; ns.foreverLoot[3936][257916]={1,50,1}
link(3936,257916)
ns.foreverLoot[3943]=ns.foreverLoot[3943] or {}; ns.foreverLoot[3943][257916]={1,50,1}
link(3943,257916)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][257916]={3,50,4}
link(4306,257916)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][257916]={17,50,29}
link(4338,257916)
ns.foreverLoot[8749]=ns.foreverLoot[8749] or {}; ns.foreverLoot[8749][257916]={1,50,1}
link(8749,257916)
ns.foreverLoot[213546]=ns.foreverLoot[213546] or {}; ns.foreverLoot[213546][257916]={1,50,1}
link(213546,257916)
add(257926,"Farholde Scout",38,39,0,{[2548]={43.9,66.5,43.97,63.38,44.88,65.18,45.1,64.1,46.06,65.73,47.42,66.57,47.68,65.82,48.12,64.7,48.66,66.25,49.37,65.35,50.85,69.62,51.38,68.42,51.58,70.6,51.89,69.48}})
ns.foreverLoot[3781]=ns.foreverLoot[3781] or {}; ns.foreverLoot[3781][257926]={1,56,1}
link(3781,257926)
ns.foreverLoot[3804]=ns.foreverLoot[3804] or {}; ns.foreverLoot[3804][257926]={1,56,1}
link(3804,257926)
ns.foreverLoot[3810]=ns.foreverLoot[3810] or {}; ns.foreverLoot[3810][257926]={1,56,1}
link(3810,257926)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][257926]={13,56,27}
link(4306,257926)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][257926]={4,56,4}
link(4338,257926)
ns.foreverLoot[4636]=ns.foreverLoot[4636] or {}; ns.foreverLoot[4636][257926]={1,56,1}
link(4636,257926)
add(258331,"Young Paletusk",36,37,0,{[2548]={32.62,37.77,56.38,74.14,66.83,36.77,68.41,36.13,70.58,37.51,71.19,36.03,72.46,37.15,72.5,39.89,74.26,41.22,76.89,39.69,78.37,38.84,79.23,39.66}})
ns.foreverLoot[2295]=ns.foreverLoot[2295] or {}; ns.foreverLoot[2295][258331]={2,7,2}
link(2295,258331)
ns.foreverLoot[3403]=ns.foreverLoot[3403] or {}; ns.foreverLoot[3403][258331]={5,7,5}
link(3403,258331)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][258331]={4,5,4}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][258331]={1,5,1}
add(258573,"Mudfin Oracle",36,37,0,{[2548]={44.06,58.36,44.27,60.44}})
ns.foreverLoot[3792]=ns.foreverLoot[3792] or {}; ns.foreverLoot[3792][258573]={1,6,1}
link(3792,258573)
ns.foreverLoot[4603]=ns.foreverLoot[4603] or {}; ns.foreverLoot[4603][258573]={1,6,1}
link(4603,258573)
ns.foreverLoot[5524]=ns.foreverLoot[5524] or {}; ns.foreverLoot[5524][258573]={2,6,2}
link(5524,258573)
ns.foreverLoot[7459]=ns.foreverLoot[7459] or {}; ns.foreverLoot[7459][258573]={1,6,1}
link(7459,258573)
add(258574,"Mudfin Warrior",37,38,0,{[2548]={44.04,59.14,44.18,60.32,44.23,57.98}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][258574]={1,5,1}
link(1645,258574)
ns.foreverLoot[3817]=ns.foreverLoot[3817] or {}; ns.foreverLoot[3817][258574]={1,5,1}
link(3817,258574)
ns.foreverLoot[5524]=ns.foreverLoot[5524] or {}; ns.foreverLoot[5524][258574]={2,5,2}
link(5524,258574)
ns.foreverLoot[17058]=ns.foreverLoot[17058] or {}; ns.foreverLoot[17058][258574]={1,5,1}
link(17058,258574)
add(258963,"Hurley",36,36,0,{[2548]={41.47,64.34}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][258963]={1,2,3}
link(4306,258963)
add(259046,"Freshwater Crocolisk",38,39,0,{[2548]={42.86,49.87,42.95,64.07,44.86,67.68,45.47,59.34,46.87,57.4,46.91,68.29,49.29,67.32,51.68,52.03,52.16,52.76,53.65,50.66,54.27,69.84,55.07,49.06,55.8,44.54,57.6,35.1,58.63,41.24,58.74,34.52,58.86,42.53,59.11,32.29,60.93,41.13,63.8,37.0}})
ns.foreverLoot[770]=ns.foreverLoot[770] or {}; ns.foreverLoot[770][259046]={13,21,13}
link(770,259046)
ns.foreverLoot[3796]=ns.foreverLoot[3796] or {}; ns.foreverLoot[3796][259046]={1,21,1}
link(3796,259046)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][259046]={10,13,10}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][259046]={1,13,1}
ns.foreverLoot[5128]=ns.foreverLoot[5128] or {}; ns.foreverLoot[5128][259046]={2,21,2}
link(5128,259046)
ns.foreverLoot[248693]=ns.foreverLoot[248693] or {}; ns.foreverLoot[248693][259046]={1,21,1}
link(248693,259046)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][259046]={2,13,5}
add(259054,"Wildplains Patriarch",38,39,0,{[2548]={57.47,54.74,57.79,52.12,57.99,53.61,58.1,55.97,58.76,52.31,58.89,55.1,59.3,50.91,59.47,53.75,60.1,56.3,60.13,53.83}})
ns.foreverLoot[1688]=ns.foreverLoot[1688] or {}; ns.foreverLoot[1688][259054]={2,5,2}
link(1688,259054)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][259054]={3,5,3}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][259054]={2,5,2}
add(259055,"Wildplains Huntress",38,39,0,{[2548]={57.45,51.37,57.77,55.29,57.97,53.63,58.28,52.43,58.59,54.7,58.81,56.02,59.07,50.26,59.34,53.68,59.87,52.06,59.93,56.19,60.22,54.15,61.58,51.88}})
ns.foreverLoot[863]=ns.foreverLoot[863] or {}; ns.foreverLoot[863][259055]={1,24,1}
link(863,259055)
ns.foreverLoot[1686]=ns.foreverLoot[1686] or {}; ns.foreverLoot[1686][259055]={3,24,3}
link(1686,259055)
ns.foreverLoot[1688]=ns.foreverLoot[1688] or {}; ns.foreverLoot[1688][259055]={9,24,9}
link(1688,259055)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][259055]={13,20,13}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][259055]={1,20,1}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][259055]={5,20,5}
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][259055]={3,24,3}
link(5637,259055)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][259055]={1,20,3}
add(259269,"High Plains Buzzard",38,39,0,{[2548]={30.28,67.96,30.3,39.3,30.4,69.3,30.47,66.06,31.62,54.51,32.22,61.09}})
ns.foreverLoot[3778]=ns.foreverLoot[3778] or {}; ns.foreverLoot[3778][259269]={1,6,1}
link(3778,259269)
ns.foreverLoot[5829]=ns.foreverLoot[5829] or {}; ns.foreverLoot[5829][259269]={3,6,3}
link(5829,259269)
ns.foreverLoot[11418]=ns.foreverLoot[11418] or {}; ns.foreverLoot[11418][259269]={3,6,3}
link(11418,259269)
add(259394,"Claquerostre le Rapide",9,9,2,{[2521]={35.7,58.0}})
ns.foreverLoot[4776]=ns.foreverLoot[4776] or {}; ns.foreverLoot[4776][259394]={1,1,1}
link(4776,259394)
ns.foreverLoot[285264]=ns.foreverLoot[285264] or {}; ns.foreverLoot[285264][259394]={1,1,1}
link(285264,259394)
add(259874,"Gardien mort-bois",58,58,0,{[2482]={29.82,58.69,31.16,57.06}})
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][259874]={1,2,1}
link(13446,259874)
add(260023,"Farholde Ambusher",38,40,0,{[2548]={74.41,32.83,75.7,34.51}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][260023]={2,4,3}
link(4338,260023)
add(260148,"Réanimateur du Fléau",60,60,0,{[2482]={27.86,57.74}})
ns.foreverLoot[13821]=ns.foreverLoot[13821] or {}; ns.foreverLoot[13821][260148]={1,1,1}
link(13821,260148)
add(260157,"Elder Snow Leopard",9,10,0,{[1426]={71.52,53.44,72.21,59.79,72.96,54.91,73.24,60.64,75.55,56.68,78.19,56.44,80.76,55.28}})
ns.foreverLoot[4813]=ns.foreverLoot[4813] or {}; ns.foreverLoot[4813][260157]={1,7,1}
link(4813,260157)
ns.foreverLoot[4814]=ns.foreverLoot[4814] or {}; ns.foreverLoot[4814][260157]={6,7,6}
link(4814,260157)
ns.foreverLoot[6520]=ns.foreverLoot[6520] or {}; ns.foreverLoot[6520][260157]={1,7,1}
link(6520,260157)
add(260211,"Scoutmaster Vargas",42,42,1,{[2548]={75.4,34.48}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][260211]={1,3,1}
link(4306,260211)
add(260235,"Trapclaw",42,42,0,{[2548]={82.09,52.88,84.3,50.57}})
ns.foreverLoot[3010]=ns.foreverLoot[3010] or {}; ns.foreverLoot[3010][260235]={1,3,1}
link(3010,260235)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][260235]={1,1,1}
add(260244,"Monstrous Threshadon",42,42,0,{[2548]={74.21,72.3}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][260244]={1,1,1}
ns.foreverLoot[6362]=ns.foreverLoot[6362] or {}; ns.foreverLoot[6362][260244]={1,3,1}
link(6362,260244)
ns.foreverLoot[7973]=ns.foreverLoot[7973] or {}; ns.foreverLoot[7973][260244]={2,3,2}
link(7973,260244)
add(260419,"Slugjaw",38,38,0,{[1446]={67.38,23.92}})
ns.foreverLoot[3784]=ns.foreverLoot[3784] or {}; ns.foreverLoot[3784][260419]={1,2,1}
link(3784,260419)
add(260422,"Acolyte des cendres",56,57,0,{[2482]={41.87,78.19,42.39,72.18,43.59,70.99,44.12,69.63,44.69,68.32,45.78,71.09,46.1,68.45,46.9,70.98,46.98,77.11,47.29,79.37,47.96,71.66,48.3,68.17,49.13,70.35,49.14,73.26,49.7,71.01,49.71,74.57,50.79,75.69,50.81,74.44,51.17,73.19}})
ns.foreverLoot[3997]=ns.foreverLoot[3997] or {}; ns.foreverLoot[3997][260422]={1,74,1}
link(3997,260422)
ns.foreverLoot[8766]=ns.foreverLoot[8766] or {}; ns.foreverLoot[8766][260422]={3,74,3}
link(8766,260422)
ns.foreverLoot[11903]=ns.foreverLoot[11903] or {}; ns.foreverLoot[11903][260422]={1,74,1}
link(11903,260422)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][260422]={28,74,54}
link(14047,260422)
add(260440,"Brashann Mornesombre",58,58,0,{[2482]={49.42,69.83}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][260440]={1,2,3}
link(14047,260440)
add(260443,"Dazka Noirsommeil",58,58,0,{[2482]={44.0,70.05,44.81,67.98}})
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][260443]={1,4,1}
link(8952,260443)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][260443]={1,4,2}
link(14047,260443)
add(260444,"Tyaeha Noirserment",58,58,0,{[2482]={46.33,67.83}})
ns.foreverLoot[8766]=ns.foreverLoot[8766] or {}; ns.foreverLoot[8766][260444]={1,3,1}
link(8766,260444)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][260444]={1,3,1}
link(14047,260444)
add(260803,"Araignée des hautes-terres",27,28,0,{[1437]={51.0,61.5,51.26,63.04}})
ns.foreverLoot[1074]=ns.foreverLoot[1074] or {}; ns.foreverLoot[1074][260803]={3,9,3}
link(1074,260803)
ns.foreverLoot[1754]=ns.foreverLoot[1754] or {}; ns.foreverLoot[1754][260803]={1,9,1}
link(1754,260803)
ns.foreverLoot[1825]=ns.foreverLoot[1825] or {}; ns.foreverLoot[1825][260803]={1,9,1}
link(1825,260803)
ns.foreverLoot[3182]=ns.foreverLoot[3182] or {}; ns.foreverLoot[3182][260803]={2,9,2}
link(3182,260803)
ns.foreverLoot[7450]=ns.foreverLoot[7450] or {}; ns.foreverLoot[7450][260803]={1,9,1}
link(7450,260803)
add(260818,"Frezzlie Popsiffle",58,58,0,{[2482]={42.42,72.73}})
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][260818]={1,3,2}
link(14047,260818)
add(260968,"Twilight Mauler",41,42,0,{[2548]={68.88,31.27,73.05,32.71,73.58,24.6,74.6,25.7,75.24,27.26,75.25,25.02,75.93,30.41,76.1,26.36,76.78,27.21,76.88,28.74}})
ns.foreverLoot[4079]=ns.foreverLoot[4079] or {}; ns.foreverLoot[4079][260968]={1,40,1}
link(4079,260968)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][260968]={6,40,9}
link(4306,260968)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][260968]={8,40,11}
link(4338,260968)
ns.foreverLoot[5429]=ns.foreverLoot[5429] or {}; ns.foreverLoot[5429][260968]={1,40,1}
link(5429,260968)
ns.foreverLoot[5431]=ns.foreverLoot[5431] or {}; ns.foreverLoot[5431][260968]={2,40,2}
link(5431,260968)
ns.foreverLoot[9287]=ns.foreverLoot[9287] or {}; ns.foreverLoot[9287][260968]={1,40,1}
link(9287,260968)
ns.foreverLoot[248690]=ns.foreverLoot[248690] or {}; ns.foreverLoot[248690][260968]={1,40,1}
link(248690,260968)
add(260969,"Twilight Instigator",39,40,0,{[2548]={68.6,30.66,72.83,32.91,73.99,24.55,74.79,27.44,75.1,25.7,75.74,30.49}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][260969]={6,20,14}
link(4306,260969)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][260969]={3,20,3}
link(4338,260969)
ns.foreverLoot[5429]=ns.foreverLoot[5429] or {}; ns.foreverLoot[5429][260969]={1,20,1}
link(5429,260969)
ns.foreverLoot[6438]=ns.foreverLoot[6438] or {}; ns.foreverLoot[6438][260969]={1,20,1}
link(6438,260969)
ns.foreverLoot[213546]=ns.foreverLoot[213546] or {}; ns.foreverLoot[213546][260969]={1,20,1}
link(213546,260969)
ns.foreverLoot[248694]=ns.foreverLoot[248694] or {}; ns.foreverLoot[248694][260969]={1,20,1}
link(248694,260969)
add(260973,"Klunk",42,42,0,{[2548]={74.12,26.84}})
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][260973]={1,4,2}
link(4338,260973)
add(260995,"Ogre Miner",42,43,0,{[2548]={26.4,34.43,26.85,32.37,26.97,33.52,27.03,35.51}})
ns.foreverLoot[3671]=ns.foreverLoot[3671] or {}; ns.foreverLoot[3671][260995]={1,14,1}
link(3671,260995)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][260995]={3,14,4}
link(4306,260995)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][260995]={4,14,7}
link(4338,260995)
ns.foreverLoot[9882]=ns.foreverLoot[9882] or {}; ns.foreverLoot[9882][260995]={1,14,1}
link(9882,260995)
add(260996,"Twilight Subjugator",41,42,0,{[2548]={26.84,32.49,26.84,34.98,27.0,33.6,27.39,36.34,27.39,36.97}})
ns.foreverLoot[4023]=ns.foreverLoot[4023] or {}; ns.foreverLoot[4023][260996]={1,25,1}
link(4023,260996)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][260996]={3,25,4}
link(4306,260996)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][260996]={5,25,7}
link(4338,260996)
ns.foreverLoot[5431]=ns.foreverLoot[5431] or {}; ns.foreverLoot[5431][260996]={2,25,2}
link(5431,260996)
ns.foreverLoot[6438]=ns.foreverLoot[6438] or {}; ns.foreverLoot[6438][260996]={2,25,2}
link(6438,260996)
ns.foreverLoot[248691]=ns.foreverLoot[248691] or {}; ns.foreverLoot[248691][260996]={1,25,1}
link(248691,260996)
add(261497,"Twilight Firecaller",40,41,0,{[2548]={74.06,25.3,74.29,26.85,75.1,25.18,75.87,30.36,76.61,27.05}})
ns.foreverLoot[3671]=ns.foreverLoot[3671] or {}; ns.foreverLoot[3671][261497]={1,24,1}
link(3671,261497)
ns.foreverLoot[3787]=ns.foreverLoot[3787] or {}; ns.foreverLoot[3787][261497]={1,24,1}
link(3787,261497)
ns.foreverLoot[3940]=ns.foreverLoot[3940] or {}; ns.foreverLoot[3940][261497]={1,24,1}
link(3940,261497)
ns.foreverLoot[4024]=ns.foreverLoot[4024] or {}; ns.foreverLoot[4024][261497]={1,24,1}
link(4024,261497)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][261497]={6,24,14}
link(4306,261497)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][261497]={2,24,2}
link(4338,261497)
ns.foreverLoot[262889]=ns.foreverLoot[262889] or {}; ns.foreverLoot[262889][261497]={1,24,1}
link(262889,261497)
add(261710,"Twilight Brute",39,40,0,{[2548]={48.13,50.12,48.24,47.7,48.97,46.81,49.62,47.76,50.27,49.11}})
ns.foreverLoot[3778]=ns.foreverLoot[3778] or {}; ns.foreverLoot[3778][261710]={1,10,1}
link(3778,261710)
ns.foreverLoot[3779]=ns.foreverLoot[3779] or {}; ns.foreverLoot[3779][261710]={1,10,1}
link(3779,261710)
ns.foreverLoot[5431]=ns.foreverLoot[5431] or {}; ns.foreverLoot[5431][261710]={2,10,2}
link(5431,261710)
add(261711,"Empowered Brute",38,39,0,{[2548]={44.84,51.22,45.53,52.0,45.85,50.75,47.09,51.29,47.31,49.79,47.69,51.72,48.4,48.85,48.53,50.33,48.59,47.63,49.45,49.63}})
ns.foreverLoot[3671]=ns.foreverLoot[3671] or {}; ns.foreverLoot[3671][261711]={2,29,2}
link(3671,261711)
ns.foreverLoot[3783]=ns.foreverLoot[3783] or {}; ns.foreverLoot[3783][261711]={1,29,1}
link(3783,261711)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][261711]={13,29,26}
link(4306,261711)
ns.foreverLoot[5429]=ns.foreverLoot[5429] or {}; ns.foreverLoot[5429][261711]={1,29,1}
link(5429,261711)
ns.foreverLoot[6432]=ns.foreverLoot[6432] or {}; ns.foreverLoot[6432][261711]={1,29,1}
link(6432,261711)
ns.foreverLoot[8747]=ns.foreverLoot[8747] or {}; ns.foreverLoot[8747][261711]={1,29,1}
link(8747,261711)
ns.foreverLoot[13020]=ns.foreverLoot[13020] or {}; ns.foreverLoot[13020][261711]={1,29,1}
link(13020,261711)
add(261914,"Chouette d'Hyjal corrompue",55,55,0,{[2482]={71.61,83.41,74.07,78.9,75.36,75.69,77.23,77.02}})
ns.foreverLoot[11420]=ns.foreverLoot[11420] or {}; ns.foreverLoot[11420][261914]={1,4,1}
link(11420,261914)
ns.foreverLoot[12207]=ns.foreverLoot[12207] or {}; ns.foreverLoot[12207][261914]={2,4,2}
link(12207,261914)
ns.foreverLoot[15420]=ns.foreverLoot[15420] or {}; ns.foreverLoot[15420][261914]={2,4,6}
link(15420,261914)
add(262169,"Twilight Ritualist",39,41,0,{[2548]={45.63,51.36,45.81,50.43,47.26,49.65,47.67,51.31,48.19,47.96,48.48,49.59,49.1,46.88,49.98,48.31}})
ns.foreverLoot[3671]=ns.foreverLoot[3671] or {}; ns.foreverLoot[3671][262169]={1,41,1}
link(3671,262169)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][262169]={10,41,19}
link(4306,262169)
ns.foreverLoot[4338]=ns.foreverLoot[4338] or {}; ns.foreverLoot[4338][262169]={6,41,8}
link(4338,262169)
ns.foreverLoot[5431]=ns.foreverLoot[5431] or {}; ns.foreverLoot[5431][262169]={1,41,1}
link(5431,262169)
ns.foreverLoot[9287]=ns.foreverLoot[9287] or {}; ns.foreverLoot[9287][262169]={1,41,1}
link(9287,262169)
ns.foreverLoot[213546]=ns.foreverLoot[213546] or {}; ns.foreverLoot[213546][262169]={1,41,1}
link(213546,262169)
add(262397,"Brinescale Skirmisher",36,38,0,{[1434]={20.81,27.38,21.21,26.41,21.47,28.59,22.26,27.78,22.39,29.44,22.87,26.83,22.9,24.2,22.9,25.8,23.0,29.7,23.78,26.39,24.3,29.4,25.03,25.65}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][262397]={3,81,3}
link(1645,262397)
ns.foreverLoot[3779]=ns.foreverLoot[3779] or {}; ns.foreverLoot[3779][262397]={1,81,1}
link(3779,262397)
ns.foreverLoot[3784]=ns.foreverLoot[3784] or {}; ns.foreverLoot[3784][262397]={1,81,1}
link(3784,262397)
ns.foreverLoot[3928]=ns.foreverLoot[3928] or {}; ns.foreverLoot[3928][262397]={2,81,2}
link(3928,262397)
ns.foreverLoot[4422]=ns.foreverLoot[4422] or {}; ns.foreverLoot[4422][262397]={1,81,1}
link(4422,262397)
ns.foreverLoot[4603]=ns.foreverLoot[4603] or {}; ns.foreverLoot[4603][262397]={4,81,10}
link(4603,262397)
ns.foreverLoot[5524]=ns.foreverLoot[5524] or {}; ns.foreverLoot[5524][262397]={23,81,23}
link(5524,262397)
ns.foreverLoot[6149]=ns.foreverLoot[6149] or {}; ns.foreverLoot[6149][262397]={1,81,1}
link(6149,262397)
ns.foreverLoot[17058]=ns.foreverLoot[17058] or {}; ns.foreverLoot[17058][262397]={20,81,20}
link(17058,262397)
ns.foreverLoot[213543]=ns.foreverLoot[213543] or {}; ns.foreverLoot[213543][262397]={1,81,1}
link(213543,262397)
ns.foreverLoot[213545]=ns.foreverLoot[213545] or {}; ns.foreverLoot[213545][262397]={1,81,1}
link(213545,262397)
ns.foreverLoot[248709]=ns.foreverLoot[248709] or {}; ns.foreverLoot[248709][262397]={1,81,1}
link(248709,262397)
add(262473,"Cinderscale Whelp",39,40,0,{[2548]={29.09,74.86,29.33,73.16,29.75,71.74,30.09,70.28,30.14,75.16,30.59,71.73,31.0,73.84,31.95,72.96}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][262473]={3,15,3}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][262473]={7,15,7}
ns.foreverLoot[4402]=ns.foreverLoot[4402] or {}; ns.foreverLoot[4402][262473]={9,41,9}
link(4402,262473)
ns.foreverLoot[4460]=ns.foreverLoot[4460] or {}; ns.foreverLoot[4460][262473]={17,41,17}
link(4460,262473)
ns.foreverLoot[6444]=ns.foreverLoot[6444] or {}; ns.foreverLoot[6444][262473]={21,41,21}
link(6444,262473)
ns.foreverLoot[7435]=ns.foreverLoot[7435] or {}; ns.foreverLoot[7435][262473]={1,41,1}
link(7435,262473)
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][262473]={2,41,2}
link(8146,262473)
ns.foreverSkinning[8165]=ns.foreverSkinning[8165] or {}; ns.foreverSkinning[8165][262473]={4,15,4}
ns.foreverLoot[9295]=ns.foreverLoot[9295] or {}; ns.foreverLoot[9295][262473]={1,41,1}
link(9295,262473)
ns.foreverLoot[248693]=ns.foreverLoot[248693] or {}; ns.foreverLoot[248693][262473]={1,41,1}
link(248693,262473)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][262473]={1,15,2}
add(262477,"Cinderscale Warrior",41,42,0,{[2548]={29.42,73.92,29.57,72.49,29.72,75.54,29.81,71.03,30.1,68.85,30.2,70.0,30.87,72.6}})
ns.foreverLoot[1645]=ns.foreverLoot[1645] or {}; ns.foreverLoot[1645][262477]={1,31,1}
link(1645,262477)
ns.foreverLoot[3966]=ns.foreverLoot[3966] or {}; ns.foreverLoot[3966][262477]={1,31,1}
link(3966,262477)
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][262477]={3,13,4}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][262477]={7,13,12}
ns.foreverLoot[4421]=ns.foreverLoot[4421] or {}; ns.foreverLoot[4421][262477]={1,31,1}
link(4421,262477)
ns.foreverSkinning[8169]=ns.foreverSkinning[8169] or {}; ns.foreverSkinning[8169][262477]={1,13,1}
ns.foreverLoot[213545]=ns.foreverLoot[213545] or {}; ns.foreverLoot[213545][262477]={1,31,1}
link(213545,262477)
ns.foreverSkinning[249428]=ns.foreverSkinning[249428] or {}; ns.foreverSkinning[249428][262477]={2,13,5}
add(263307,"Glade Viper",37,38,0,{[2548]={59.97,57.38,59.98,58.86,59.99,60.55,60.84,61.43,60.92,59.7,61.09,57.76,61.21,56.27,61.98,60.31,62.27,61.62,62.31,58.22,62.69,59.23,63.01,56.55,63.24,55.32,63.31,61.9,63.42,60.48,63.74,58.28}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][263307]={23,35,23}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][263307]={1,35,1}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][263307]={11,35,11}
ns.foreverLoot[6444]=ns.foreverLoot[6444] or {}; ns.foreverLoot[6444][263307]={11,31,11}
link(6444,263307)
ns.foreverLoot[6826]=ns.foreverLoot[6826] or {}; ns.foreverLoot[6826][263307]={17,31,17}
link(6826,263307)
ns.foreverLoot[262889]=ns.foreverLoot[262889] or {}; ns.foreverLoot[262889][263307]={1,31,1}
link(262889,263307)
add(263315,"Ombassa",41,41,1,{[2548]={59.78,53.65}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][263315]={1,1,1}
add(263343,"Low Plains Buzzard",37,38,0,{[2548]={55.43,56.64,56.26,58.92,57.44,58.64,57.98,59.28,59.1,59.5,61.44,58.17,61.82,58.79,64.86,55.58,65.35,45.37,65.57,51.73,66.02,60.71,66.2,49.94,66.81,45.78,66.82,46.53,67.13,57.91,67.74,54.86,68.35,51.9,68.79,48.82,68.93,49.69,69.65,57.02}})
ns.foreverLoot[1464]=ns.foreverLoot[1464] or {}; ns.foreverLoot[1464][263343]={12,32,12}
link(1464,263343)
ns.foreverLoot[3404]=ns.foreverLoot[3404] or {}; ns.foreverLoot[3404][263343]={12,32,12}
link(3404,263343)
ns.foreverLoot[5829]=ns.foreverLoot[5829] or {}; ns.foreverLoot[5829][263343]={2,32,2}
link(5829,263343)
ns.foreverLoot[11418]=ns.foreverLoot[11418] or {}; ns.foreverLoot[11418][263343]={4,32,4}
link(11418,263343)
ns.foreverLoot[12037]=ns.foreverLoot[12037] or {}; ns.foreverLoot[12037][263343]={12,32,12}
link(12037,263343)
ns.foreverLoot[248693]=ns.foreverLoot[248693] or {}; ns.foreverLoot[248693][263343]={1,32,1}
link(248693,263343)
add(263348,"Roving Tallstrider",37,38,0,{[2548]={54.8,57.9,56.56,58.12,57.6,57.7,58.63,58.21,59.64,60.71,61.69,46.9,62.33,46.78,63.65,44.45,65.58,59.21,65.79,47.42,66.2,44.0,66.44,45.49,66.63,56.16,66.8,47.5,68.58,52.71}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][263348]={6,6,6}
ns.foreverLoot[5116]=ns.foreverLoot[5116] or {}; ns.foreverLoot[5116][263348]={8,15,8}
link(5116,263348)
ns.foreverLoot[5829]=ns.foreverLoot[5829] or {}; ns.foreverLoot[5829][263348]={2,15,2}
link(5829,263348)
ns.foreverLoot[11416]=ns.foreverLoot[11416] or {}; ns.foreverLoot[11416][263348]={6,15,6}
link(11416,263348)
ns.foreverLoot[11418]=ns.foreverLoot[11418] or {}; ns.foreverLoot[11418][263348]={3,15,3}
link(11418,263348)
add(263380,"Ghostmaw",42,42,1,{[2548]={47.8,54.68,49.21,67.28,52.13,52.71,56.67,45.79,57.58,41.87}})
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][263380]={2,2,2}
ns.foreverLoot[5128]=ns.foreverLoot[5128] or {}; ns.foreverLoot[5128][263380]={1,3,1}
link(5128,263380)
add(264570,"Blackthorne Adept",60,60,0,{[2482]={70.55,32.5,71.14,33.75,71.22,26.22,71.48,37.9,72.79,38.52,73.3,33.95,75.7,32.63,76.9,32.8,76.98,34.0}})
ns.foreverLoot[8766]=ns.foreverLoot[8766] or {}; ns.foreverLoot[8766][264570]={1,8,1}
link(8766,264570)
ns.foreverLoot[8952]=ns.foreverLoot[8952] or {}; ns.foreverLoot[8952][264570]={1,8,1}
link(8952,264570)
ns.foreverLoot[13446]=ns.foreverLoot[13446] or {}; ns.foreverLoot[13446][264570]={1,8,1}
link(13446,264570)
ns.foreverLoot[14047]=ns.foreverLoot[14047] or {}; ns.foreverLoot[14047][264570]={5,8,9}
link(14047,264570)
ns.foreverLoot[273828]=ns.foreverLoot[273828] or {}; ns.foreverLoot[273828][264570]={1,8,1}
link(273828,264570)
add(266216,"Lord Tomas",24,24,0,{[1424]={79.27,46.77}})
ns.foreverLoot[2592]=ns.foreverLoot[2592] or {}; ns.foreverLoot[2592][266216]={1,2,1}
link(2592,266216)
add(266357,"Barton",36,36,0,{[1416]={63.51,45.2}})
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][266357]={1,1,1}
link(4306,266357)
ns.foreverLoot[5113]=ns.foreverLoot[5113] or {}; ns.foreverLoot[5113][266357]={1,1,1}
link(5113,266357)
add(266849,"Ridgeshade Lurker",5,6,0,{[1411]={50.63,52.58,52.01,63.63,52.11,57.44,52.12,58.5,52.4,60.64,52.55,65.06,53.15,64.04}})
ns.foreverLoot[1476]=ns.foreverLoot[1476] or {}; ns.foreverLoot[1476][266849]={2,5,2}
link(1476,266849)
ns.foreverLoot[2590]=ns.foreverLoot[2590] or {}; ns.foreverLoot[2590][266849]={2,5,2}
link(2590,266849)
ns.foreverLoot[5465]=ns.foreverLoot[5465] or {}; ns.foreverLoot[5465][266849]={3,5,5}
link(5465,266849)
add(266850,"Ridgeshade Creeper",5,6,0,{[1411]={50.58,54.46,51.01,63.46,51.28,55.37,51.3,56.81,51.39,51.32,52.15,62.0,52.76,58.19,52.89,60.39,53.78,62.04}})
ns.foreverLoot[1476]=ns.foreverLoot[1476] or {}; ns.foreverLoot[1476][266850]={4,7,4}
link(1476,266850)
ns.foreverLoot[2590]=ns.foreverLoot[2590] or {}; ns.foreverLoot[2590][266850]={2,7,2}
link(2590,266850)
ns.foreverLoot[5465]=ns.foreverLoot[5465] or {}; ns.foreverLoot[5465][266850]={2,7,3}
link(5465,266850)
add(267307,"Chol'aruk",20,20,1,{[1413]={57.65,27.29}})
ns.foreverLoot[1206]=ns.foreverLoot[1206] or {}; ns.foreverLoot[1206][267307]={1,3,1}
link(1206,267307)
add(267308,"Dévoreuse tranchecrin",18,19,1,{[1413]={58.01,27.0,58.05,25.36,58.66,24.74}})
ns.foreverLoot[1813]=ns.foreverLoot[1813] or {}; ns.foreverLoot[1813][267308]={1,7,1}
link(1813,267308)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][267308]={3,7,6}
link(2589,267308)
ns.foreverLoot[15510]=ns.foreverLoot[15510] or {}; ns.foreverLoot[15510][267308]={1,7,1}
link(15510,267308)
add(267314,"Berserker tranchecrin",18,19,1,{[1413]={57.92,26.13,57.92,27.13,58.49,24.84}})
ns.foreverLoot[1764]=ns.foreverLoot[1764] or {}; ns.foreverLoot[1764][267314]={1,5,1}
link(1764,267314)
ns.foreverLoot[1768]=ns.foreverLoot[1768] or {}; ns.foreverLoot[1768][267314]={1,5,1}
link(1768,267314)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][267314]={1,5,2}
link(2589,267314)
add(268530,"Matriarche griffesang",9,9,0,{[1411]={68.41,70.74,68.87,71.97}})
ns.foreverLoot[4877]=ns.foreverLoot[4877] or {}; ns.foreverLoot[4877][268530]={1,2,1}
link(4877,268530)
ns.foreverLoot[14091]=ns.foreverLoot[14091] or {}; ns.foreverLoot[14091][268530]={1,2,1}
link(14091,268530)
add(268558,"Chakuyak",5,6,0,{[1412]={39.23,63.29}})
ns.foreverSkinning[2318]=ns.foreverSkinning[2318] or {}; ns.foreverSkinning[2318][268558]={1,2,1}
ns.foreverLoot[2672]=ns.foreverLoot[2672] or {}; ns.foreverLoot[2672][268558]={1,2,1}
link(2672,268558)
ns.foreverSkinning[2934]=ns.foreverSkinning[2934] or {}; ns.foreverSkinning[2934][268558]={1,2,1}
add(268624,"Razormane Raider",16,19,0,{[1413]={48.96,49.57,50.38,56.43,51.38,53.05,51.81,50.88}})
ns.foreverLoot[1814]=ns.foreverLoot[1814] or {}; ns.foreverLoot[1814][268624]={1,3,1}
link(1814,268624)
ns.foreverLoot[3385]=ns.foreverLoot[3385] or {}; ns.foreverLoot[3385][268624]={1,3,1}
link(3385,268624)
add(268831,"Plains Prowler",39,40,0,{[2548]={68.43,36.41,69.3,37.74,70.08,35.19,70.6,35.8,71.08,38.64,71.44,36.99,71.76,41.32,73.04,39.4,73.62,41.01,74.09,38.98,77.27,37.24,78.73,40.46}})
ns.foreverSkinning[4234]=ns.foreverSkinning[4234] or {}; ns.foreverSkinning[4234][268831]={2,7,2}
ns.foreverSkinning[4235]=ns.foreverSkinning[4235] or {}; ns.foreverSkinning[4235][268831]={1,7,1}
ns.foreverSkinning[4304]=ns.foreverSkinning[4304] or {}; ns.foreverSkinning[4304][268831]={4,7,4}
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][268831]={1,12,1}
link(4583,268831)
ns.foreverLoot[5637]=ns.foreverLoot[5637] or {}; ns.foreverLoot[5637][268831]={2,12,2}
link(5637,268831)
ns.foreverLoot[12203]=ns.foreverLoot[12203] or {}; ns.foreverLoot[12203][268831]={7,12,7}
link(12203,268831)
ns.foreverLoot[13017]=ns.foreverLoot[13017] or {}; ns.foreverLoot[13017][268831]={1,12,1}
link(13017,268831)
add(269175,"Carnivorous Weed",36,38,0,{[1434]={33.13,26.7,33.45,25.45,33.66,31.37,34.06,29.73,34.56,27.06,35.2,30.48,35.23,29.28}})
ns.foreverLoot[1708]=ns.foreverLoot[1708] or {}; ns.foreverLoot[1708][269175]={2,18,2}
link(1708,269175)
ns.foreverLoot[4607]=ns.foreverLoot[4607] or {}; ns.foreverLoot[4607][269175]={1,18,1}
link(4607,269175)
ns.foreverLoot[7433]=ns.foreverLoot[7433] or {}; ns.foreverLoot[7433][269175]={1,18,1}
link(7433,269175)
ns.foreverLoot[256036]=ns.foreverLoot[256036] or {}; ns.foreverLoot[256036][269175]={1,18,1}
link(256036,269175)
ns.foreverLoot[256037]=ns.foreverLoot[256037] or {}; ns.foreverLoot[256037][269175]={15,18,15}
link(256037,269175)
add(269254,"Famished Blackworg",45,47,0,{[1427]={50.95,33.65,51.33,38.85,52.11,72.27,54.89,39.29,56.79,81.85,57.33,39.66}})
ns.foreverLoot[4583]=ns.foreverLoot[4583] or {}; ns.foreverLoot[4583][269254]={2,2,2}
link(4583,269254)
ns.foreverLoot[12208]=ns.foreverLoot[12208] or {}; ns.foreverLoot[12208][269254]={1,2,1}
link(12208,269254)
add(270094,"Stormheart",30,30,1,{[1441]={51.4,43.8,55.91,55.35}})
ns.foreverSkinning[2319]=ns.foreverSkinning[2319] or {}; ns.foreverSkinning[2319][270094]={1,1,1}
add(270201,"Al'Aketh Brawler",8,10,0,{[2521]={65.43,64.74,65.49,69.45,65.94,67.29}})
ns.foreverLoot[1181]=ns.foreverLoot[1181] or {}; ns.foreverLoot[1181][270201]={1,9,1}
link(1181,270201)
ns.foreverLoot[1413]=ns.foreverLoot[1413] or {}; ns.foreverLoot[1413][270201]={1,9,1}
link(1413,270201)
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][270201]={2,9,3}
link(2589,270201)
ns.foreverLoot[3013]=ns.foreverLoot[3013] or {}; ns.foreverLoot[3013][270201]={1,9,1}
link(3013,270201)
ns.foreverLoot[252028]=ns.foreverLoot[252028] or {}; ns.foreverLoot[252028][270201]={1,9,2}
link(252028,270201)
ns.foreverLoot[252031]=ns.foreverLoot[252031] or {}; ns.foreverLoot[252031][270201]={3,9,4}
link(252031,270201)
ns.foreverLoot[252032]=ns.foreverLoot[252032] or {}; ns.foreverLoot[252032][270201]={1,9,1}
link(252032,270201)
ns.foreverLoot[258771]=ns.foreverLoot[258771] or {}; ns.foreverLoot[258771][270201]={5,9,5}
link(258771,270201)
ns.foreverLoot[267474]=ns.foreverLoot[267474] or {}; ns.foreverLoot[267474][270201]={2,9,3}
link(267474,270201)
add(270664,"Venomweb Spitter",37,38,0,{[2548]={37.27,63.4,37.66,68.46,38.13,59.52,39.15,59.04,40.0,57.6,40.09,60.89}})
ns.foreverLoot[1074]=ns.foreverLoot[1074] or {}; ns.foreverLoot[1074][270664]={1,2,1}
link(1074,270664)
ns.foreverLoot[4585]=ns.foreverLoot[4585] or {}; ns.foreverLoot[4585][270664]={1,2,1}
link(4585,270664)
ns.foreverLoot[12205]=ns.foreverLoot[12205] or {}; ns.foreverLoot[12205][270664]={1,2,1}
link(12205,270664)
add(270667,"Farholde Priest",38,39,0,{[2548]={44.3,66.1,45.03,64.28,45.58,65.8,47.61,65.22,47.78,66.33,49.39,65.35,51.1,69.02,51.22,70.28}})
ns.foreverLoot[3816]=ns.foreverLoot[3816] or {}; ns.foreverLoot[3816][270667]={1,15,1}
link(3816,270667)
ns.foreverLoot[4306]=ns.foreverLoot[4306] or {}; ns.foreverLoot[4306][270667]={4,15,10}
link(4306,270667)
add(271486,"Wendigo Shaman",6,8,0,{[1426]={39.2,49.5,40.37,46.01,42.16,46.67,42.75,50.25}})
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][271486]={2,2,2}
link(118,271486)
add(271530,"Elder Wendigo",7,8,0,{[1426]={39.14,48.74,39.83,46.19,40.07,47.33,41.5,45.37,41.59,48.4,42.0,46.66,42.58,50.25,42.72,47.1}})
ns.foreverLoot[117]=ns.foreverLoot[117] or {}; ns.foreverLoot[117][271530]={3,24,3}
link(117,271530)
ns.foreverLoot[159]=ns.foreverLoot[159] or {}; ns.foreverLoot[159][271530]={2,24,2}
link(159,271530)
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][271530]={1,24,1}
link(774,271530)
ns.foreverLoot[1411]=ns.foreverLoot[1411] or {}; ns.foreverLoot[1411][271530]={1,24,1}
link(1411,271530)
ns.foreverLoot[1415]=ns.foreverLoot[1415] or {}; ns.foreverLoot[1415][271530]={1,24,1}
link(1415,271530)
ns.foreverLoot[1420]=ns.foreverLoot[1420] or {}; ns.foreverLoot[1420][271530]={1,24,1}
link(1420,271530)
ns.foreverLoot[1421]=ns.foreverLoot[1421] or {}; ns.foreverLoot[1421][271530]={2,24,2}
link(1421,271530)
ns.foreverLoot[2212]=ns.foreverLoot[2212] or {}; ns.foreverLoot[2212][271530]={1,24,1}
link(2212,271530)
ns.foreverLoot[4408]=ns.foreverLoot[4408] or {}; ns.foreverLoot[4408][271530]={1,24,1}
link(4408,271530)
add(271712,"Cloudrunner",6,6,0,{[2521]={36.6,57.8,54.85,60.66,55.03,50.21,58.2,56.7}})
ns.foreverLoot[4757]=ns.foreverLoot[4757] or {}; ns.foreverLoot[4757][271712]={1,3,1}
link(4757,271712)
ns.foreverLoot[6889]=ns.foreverLoot[6889] or {}; ns.foreverLoot[6889][271712]={1,3,1}
link(6889,271712)
ns.foreverLoot[7096]=ns.foreverLoot[7096] or {}; ns.foreverLoot[7096][271712]={1,3,1}
link(7096,271712)
ns.foreverLoot[7097]=ns.foreverLoot[7097] or {}; ns.foreverLoot[7097][271712]={1,3,1}
link(7097,271712)
add(275767,"Herak the Pillager",11,11,0,{[1412]={60.44,60.08}})
ns.foreverLoot[118]=ns.foreverLoot[118] or {}; ns.foreverLoot[118][275767]={1,1,1}
link(118,275767)
ns.foreverLoot[14091]=ns.foreverLoot[14091] or {}; ns.foreverLoot[14091][275767]={1,1,1}
link(14091,275767)
add(276003,"Minor Ice Elemental",7,8,0,{[1426]={53.68,44.42,55.16,45.22,56.3,46.07,57.56,45.31}})
ns.foreverLoot[774]=ns.foreverLoot[774] or {}; ns.foreverLoot[774][276003]={1,6,1}
link(774,276003)
ns.foreverLoot[1417]=ns.foreverLoot[1417] or {}; ns.foreverLoot[1417][276003]={2,6,2}
link(1417,276003)
ns.foreverLoot[2212]=ns.foreverLoot[2212] or {}; ns.foreverLoot[2212][276003]={1,6,1}
link(2212,276003)
ns.foreverLoot[4877]=ns.foreverLoot[4877] or {}; ns.foreverLoot[4877][276003]={2,6,2}
link(4877,276003)
ns.foreverLoot[5446]=ns.foreverLoot[5446] or {}; ns.foreverLoot[5446][276003]={3,6,3}
link(5446,276003)
add(276020,"Riptear",13,13,1,{[1420]={83.53,43.84,83.9,42.4,84.68,44.63}})
ns.foreverLoot[2589]=ns.foreverLoot[2589] or {}; ns.foreverLoot[2589][276020]={1,4,2}
link(2589,276020)
add(276189,"Matriarch Bristlefur",10,10,4,{[1429]={59.54,80.82}})
ns.foreverLoot[3169]=ns.foreverLoot[3169] or {}; ns.foreverLoot[3169][276189]={1,1,1}
link(3169,276189)
ns.foreverLoot[5571]=ns.foreverLoot[5571] or {}; ns.foreverLoot[5571][276189]={1,1,1}
link(5571,276189)
ns.foreverLoot[7074]=ns.foreverLoot[7074] or {}; ns.foreverLoot[7074][276189]={1,1,1}
link(7074,276189)
add(277882,"Foothills Duskbat",12,13,0,{[1421]={62.28,10.49}})
ns.foreverLoot[6296]=ns.foreverLoot[6296] or {}; ns.foreverLoot[6296][277882]={1,1,1}
link(6296,277882)
add(280422,"Blackmaw Champion",57,57,1,{[1447]={36.55,29.25,38.44,31.64,39.11,34.04}})
ns.foreverLoot[3947]=ns.foreverLoot[3947] or {}; ns.foreverLoot[3947][280422]={1,3,1}
link(3947,280422)
ns.foreverLoot[273050]=ns.foreverLoot[273050] or {}; ns.foreverLoot[273050][280422]={1,3,1}
link(273050,280422)
add(280424,"Blackmaw Headhunter",55,57,1,{[1447]={34.65,24.12,36.61,29.45,38.31,30.33}})
ns.foreverLoot[8953]=ns.foreverLoot[8953] or {}; ns.foreverLoot[8953][280424]={1,1,1}
link(8953,280424)
add(280425,"Blackmaw Berserker",55,57,1,{[1447]={34.93,23.55}})
ns.foreverLoot[13443]=ns.foreverLoot[13443] or {}; ns.foreverLoot[13443][280425]={1,1,1}
link(13443,280425)
add(280426,"Legashi Slayer",55,57,1,{[1447]={36.03,26.0,37.65,30.59}})
ns.foreverLoot[8146]=ns.foreverLoot[8146] or {}; ns.foreverLoot[8146][280426]={1,3,1}
link(8146,280426)
ns.foreverLoot[13135]=ns.foreverLoot[13135] or {}; ns.foreverLoot[13135][280426]={1,3,1}
link(13135,280426)
ns.foreverLoot[14302]=ns.foreverLoot[14302] or {}; ns.foreverLoot[14302][280426]={1,3,1}
link(14302,280426)
