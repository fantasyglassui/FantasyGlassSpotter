local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,click,frames=boot("../")
if FantasyGlassSpotterWelcome then FantasyGlassSpotterWelcome:Hide() end
assert(n:EnsureData())
n.CurrentMap=function()return 1429 end
n.PlayerMapPos=function()return 1429,.4,.5 end
local p=n:FarmProfile()
local function run(s,v,c,u,m)
 return {elapsed=s,value=v,expense=c,kills=3,map=m or 1429,unknown=u or 0}
end
local auto=run(60,1000,0);auto.auto=true
p.runs={auto,run(10,1000,0),run(60,500,100),run(120,400,50),run(180,500,0,2,1440),run(360,200,400)}
n.db.farmHistory={{elapsed=300,kills=2,map=1429,unknown=0,estimate=450},{elapsed=60,kills=0,map=1429,unknown=1,estimate=500}}
local char=n:FarmTrends(false)
assert(#char==3 and char[1].recent.rate==15000 and char[1].prior.rate==-2000)
assert(char[1].delta==17000 and char[1].prior.valid==1 and char[1].prior.missing==2)
assert(char[2].map==1429 and char[2].recent.n==2 and char[2].prior.n==1)
assert(char[3].map==1440 and not char[3].recent.rate and not char[3].delta)
local acct=n:FarmTrends(true)
assert(#acct==2 and acct[1].recent.rate==5400 and not acct[1].delta)
assert(p.runs[1]==auto and #n.db.farmHistory==2)
p.sources["1429/6/l"]={n=100,at=time(),npc=6,map=1429,skin=false,items={}}
local focus={id=2589,mode="Loot"}
local rows=n:FarmEvidenceRows(focus)
assert(rows[1].map==1429)
local found
for _,v in ipairs(rows) do
 if v.map==1429 and v.npc==6 then
  assert(v.n==100 and v.samples==49 and v.heading=="Lower personal hit rate")
  found=true
 else assert(v.n==0) end
end
assert(found)
local id=next(n.foreverSkinning)
local skins=n:FarmEvidenceRows({id=id,mode="Skin"})
assert(#skins>0 and skins[1].mode=="Skin")
local settings=n.db.settings
settings.bundled=false
assert(#n:FarmEvidenceRows(focus)==0 and #n:FarmTrends(false)==3)
settings.bundled=true
settings.network=false;settings.shareParty=false
cmd("picks trends");click("Character");click("Account")
click("Suggestions");click("Gathering");click("Herbs");click("Mining")
click("Compare evidence")
local seen
n.OpenSpawnBook=function(_,mode,id,map)seen={mode,id,map}end
click("Inspect source");assert(seen and seen[1]=="nearby" and seen[2] and seen[3])
click("Sharing settings")
assert(not settings.network and not settings.shareParty and not n.farmSession)
cmd("picks trends");click("Open review")
clean(n)
print("4.3 account separation, time weighting, sample coverage, local mode, skinning, evidence and sharing isolation passed")
