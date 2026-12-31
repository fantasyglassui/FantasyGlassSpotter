-- WoW Forever community observations, CC BY 4.0. See ForeverCommunityNotice.txt.
local ns=FantasyGlassSpotter
if not ns then return end
ns.ForeverContainersDigest="713aabf5b23fa0ada2435a4f0f1ed69ef22925a7c792925b96b1b0fbe9655776"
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
local name="Solid Chest"
local d=ns.nodes[name] or {"chest",0,0,{}}; ns.nodes[name]=d
local maps={[1416]={63.51,45.2},[1422]={53.72,64.7},[1424]={40.69,69.12},[1425]={64.98,70.94},[1427]={40.29,41.69},[1428]={36.0,48.4,92.18,53.27},[1434]={25.38,9.54,27.62,62.7,29.62,80.92,29.98,19.52,30.1,89.46,33.46,15.62,35.64,23.69,37.0,31.3,38.57,80.61,42.67,18.71},[1435]={89.66,25.69,91.19,28.0,91.88,69.06,94.53,60.47},[1445]={38.66,64.99,44.16,65.33},[1446]={58.67,36.39,60.54,39.12,65.63,32.82,70.87,42.99,72.92,45.28,75.21,46.14},[1447]={14.97,73.22},[2548]={26.37,46.94,26.61,42.72,29.21,44.67,50.49,49.18,71.09,70.88,77.27,72.61,87.08,37.73,88.0,26.2,91.07,39.3}}
ns.foreverNodes=ns.foreverNodes or {}
ns.foreverNodes[name]={}
addPoints(ns.foreverNodes[name],d[4],maps,0.04)
