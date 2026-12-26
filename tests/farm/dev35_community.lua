-- Full TOCs, mocked client. Check the native and standard views agree.
local boot,_,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd=boot("../")
assert(n:EnsureData() and n:FieldReady())
local a=n:FieldCheck(true)
assert(a.complete and a.materials==44 and a.objects==52 and a.chest==64)
assert(a.mapped==1184 and a.loot==4273 and a.skins==509 and a.rare==26)
local idx=n.fieldIndex
assert(idx.rare[8201] and idx.rare[8202] and not idx.objects[35591])
local new={[142142]={"Sungrass",8838,11},[142143]={"Blindweed",8839,2},[176583]={"Golden Sansam",13464,6}}
for obj,s in pairs(new) do
 local name,id,count=s[1],s[2],s[3]
 assert(idx.objects[obj]==name and idx.materials[obj]==id)
 for _,query in ipairs({tostring(obj),tostring(id),name}) do
  local total=0
  for _,r in ipairs(n:FarmGatherRows(query,"herb",false)) do
   assert(r.node==name)
   total=total+#n:FarmPlanPoints(r)
  end
  assert(total==count)
 end
end
local checked={}
for obj,id in pairs(idx.materials) do
 local name=idx.objects[obj]
 assert(n.nodes[name][3]==id)
 if not checked[id] then
  assert(n:CoachPlan(tostring(id).."x2",30,"Gather"))
  local rows=n:CoachCompare()
  checked[id]={}
  for _,r in ipairs(rows) do
   assert(#r.nodes==1 and n.nodes[r.nodes[1]][3]==id)
   assert(#n:CoachPoints(r)>0)
   checked[id][r.nodes[1]]=true
  end
 end
 assert(checked[id][name],name)
end
cmd("coach 30 gather 8838x5,8839x5,13464x5")
local seen={}
for _,r in ipairs(n:CoachCompare()) do
 assert(r.coverage<=2)
 for _,name in ipairs(r.nodes) do seen[name]=true end
end
assert(seen.Blindweed and seen.Sungrass and seen["Golden Sansam"])
local count=0
for item,rows in pairs(n.foreverLoot) do
 for npc,s in pairs(rows) do
  local rate,d,k=n:DropRate(item,npc)
  assert(rate==s[1]/s[2] and d==s[1] and k==s[2])
  count=count+1
 end
end
assert(count==4273 and not n.rateIndex)
local _,drops,kills=n:DropRate(4461,687)
assert(drops==22 and kills==47)
count=0
for npc in pairs(n.foreverSpawns) do
 for _,row in ipairs(n:SkinsOf(npc)) do
  local s=n.foreverSkinning[row[1]][npc]
  assert(row[2]==s[1]/s[2] and row[3]==s[2])
  count=count+1
 end
end
assert(count==509)
for _,key in ipairs({"ForeverCommunityDigest","ForeverGatheringDigest","ForeverContainersDigest"}) do
 local old=n[key];n[key]=nil
 assert(not n:FieldReady() and not n:FieldCheck() and not n:CoachPlan("8839",30,"Gather"))
 n[key]=old
end
idx.materials[142143]=8838
assert(not n:FieldCheck(true).complete)
idx.materials[142143]=8839
assert(n:FieldCheck(true).complete)
clean(n)
print("DEV05 all gathering IDs, herb routes, loot rates, skins, rares and partial merges passed")
