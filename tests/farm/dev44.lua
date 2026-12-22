local ns={L=setmetatable({},{__index=function(_,k)return k end})}
local now=1000
time=function()return now end
GetTime=time
GetLocale=function()return "enUS" end
local event
CreateFrame=function()return {SetScript=function(_,k,f)if k=="OnEvent" then event=f end end,RegisterEvent=function()end}end
for _,name in ipairs({"Core","FarmPlanner","FarmTelemetry","FarmLearning","FarmField"}) do
 assert(loadfile(name..".lua"))("test",ns)
end
local dir="../FantasyGlassSpotter_Data/"
for line in io.lines(dir.."FantasyGlassSpotter_Data.toc") do
 line=line:gsub("%s+$",""); if line:match("%.lua$") then assert(loadfile(dir..line))("test",{}) end
end
ns.db={settings={record=true,bundled=true},watchlist={}}
ns.GetMapName=tostring;ns.FormatDuration=tostring
local x=.2
ns.PlayerMapPos=function()return 1429,x,.3 end
ns.MapYards=function()return 5000,3300 end
local id,extra=106318,nil
GetNumLootItems=function()return 2 end
GetLootSourceInfo=function(i)return "GameObject-0-1-2-3-"..id.."-DEAD",1,extra end
local function observe()event(nil,"LOOT_OPENED",true,false)end
FantasyGlassSpotterFarmDB={finds={{map=1,x=0/0,y=.2,n=2,at=1,node="Copper"}},presets={false,{map=1,node="|broken"}},lastPack="old"}
local p=ns:FarmProfile()
assert(#p.finds==0 and #p.presets==0)
observe();assert(#p.finds==0)
ns.farmSession={};extra="foreign";observe();extra=nil
id=35591;observe();id=164910;observe()
assert(#p.finds==0)
id=106318;observe();observe()
assert(#p.finds==1 and p.finds[1].n==1 and p.finds[1].node=="Battered Chest")
for _,n in ipairs({120,170,180}) do now=now+n;observe() end
assert(ns:FieldEstimate(p.finds[1])==170)
x=.6;ns.db.settings.record=false;observe();assert(#p.finds==1)
ns.db.settings.record=true;observe();assert(#p.finds==2)
local row=ns:FieldRows("My finds","1429")[1]
assert(row.spots==2 and #ns:FarmPlanPoints(row)==2 and #ns.foreverNodes[row.node][1429]==12)
ns:SaveFarmFavorite(row);ns:SaveFarmFavorite(row)
assert(#p.presets==1 and ns:FieldRows("Favorites","")[1].mine)
local audit=ns:FieldCheck()
assert(audit.changed and audit.rare==24 and audit.fish==0 and audit.mobs==7660 and audit.nodes==1038 and audit.chest==62)
assert(audit.flags==0 and audit.duplicates==0)
local seen={}
for _,r in ipairs(ns:FieldRows("Rares","")) do seen[r.npc]=true end
local n=0;for _ in pairs(seen) do n=n+1 end;assert(n==24)
for i=1,530 do
 ns.PlayerMapPos=function()return i,.3,.2 end
 ns:FieldRemember("Silverleaf",false)
end
assert(#p.finds==512)
print("DEV44 field learning, personal isolation, visit timing, all v33 points, capped storage and rare filters passed")
