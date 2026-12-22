local ns={L=setmetatable({},{__index=function(_,k)return k end})}
local frames={}
CreateFrame=function()
 local f={RegisterEvent=function()end,SetScript=function(s,k,v)s[k]=v end}
 frames[#frames+1]=f;return f
end
for _,m in ipairs({"Core","Integrity","Share","Performance","FarmSpatial"})do
 assert(loadfile(m..".lua"))("test",ns)
end
local now=2000
GetTime=function()return now end
UnitName=function()return "me" end
time=GetTime
local sent=0
C_ChatInfo={RegisterAddonMessagePrefix=function()return true end,SendAddonMessage=function()sent=sent+1 end}
local unpack=unpack or table.unpack
strsplit=function(_,s)local t={};for x in (s.."|"):gmatch("(.-)|")do t[#t+1]=x end;return unpack(t)end
ns.db={mobs=false,rareLog={{id=7,m=1,x=.1,y=.1,t=10,name="ok",src={}}},settings={shareParty=true,acceptShared=true,nodes={bad=false}},
 savedRoutes={ok={mapID=1,stops={{x=.2,y=.3}},npc="bad",kind={}}}}
ns:ValidateSavedData()
assert(type(ns.db.mobs)=="table" and not ns.db.settings.nodes.bad and ns.db.rareLog[1].src==nil and not ns.db.savedRoutes.ok.npc)
ns.NpcName=function()end;ns.MobInfo=function()end
local evt=frames[#frames].OnEvent
local tick=frames[#frames-1]
IsInGroup=function()return true end
evt(nil,"PLAYER_LOGIN")
local function send(t)evt(nil,"CHAT_MSG_ADDON","FGSpotter",t,"PARTY","other")end
send("A|3|4|100|100||Test|extra");send("A|3|4|100|100||bad\n");send("A|3|4|1e2|100||Test")
assert(not next(ns.db.mobs))
send("A|3|4|100|100||Test");assert(ns.db.mobs[3])
ns.Share.Broadcast("test");IsInGroup=function()return false end;tick:OnEvent("GROUP_ROSTER_UPDATE");IsInGroup=function()return true end;tick:OnUpdate(1);assert(sent==0)
ns.Share.Broadcast("test");tick:OnEvent("GROUP_ROSTER_UPDATE");tick:OnUpdate(1);assert(sent==1);sent=0
ns.Share.Broadcast("test");now=now+20;tick:OnUpdate(1);assert(sent==0)
ns.Share.Broadcast("test");tick:OnUpdate(1);assert(sent==1)
local blocks={}
for i=1,5000 do blocks[i]=i.."=Test~1:10.20.1" end
assert(not ns.Share.Import(string.rep("x",1000001)))
local m,n,b,r,limited=ns.Share.Import("FGS1;"..table.concat(blocks,";"))
assert(limited and not ns.importCounts and n>600 and n<=667)
local points={}
for i=1,50000 do points[i]={x=(i%1000)/1000,y=math.floor(i/1000)/50} end
assert(#ns:FarmSpatialQuery(points,.5,.5,0/0,.1)==0)
local t=os.clock()
for i=1,1000 do
 local hit=ns:FarmSpatialQuery(points,.5,.5,.01,.01)
 assert(#hit>0 and #hit<30)
end
print(string.format("DEV46 50k points, 1000 indexed queries including construction in %.1f ms",(os.clock()-t)*1000))
ns.Print=function()end
debugprofilestop=function()return now end
UpdateAddOnMemoryUsage=function()end
GetAddOnMemoryUsage=function()return 1024 end
ns:PerformanceCommand("start");ns:ProfileCall("dashboard",function()end)
ns:PerformanceCommand("stop");assert(table.concat(ns:PerformanceLines()):find("2048"))
print("DEV46 sharing consent, roster changes, import bounds, memory sampling and corrupt save recovery passed")
assert(loadfile("Timers.lua"))("test",ns)
ns.db.kills[3]={{m=4,x=.1,y=.1,t=now-20,verified=true,used=true}}
ns:ValidateSavedData()
assert(ns.db.kills[3][1].used)
ns.db.localRespawn[3]={}
for _,t in ipairs({30,100,240}) do table.insert(ns.db.localRespawn[3],{m=4,x=.1,y=.1,v=t}) end
local med,n,mad=ns:LocalRespawnEstimate(3,4,.1,.1)
assert(med==100 and mad==70 and n==3)
local text,down=ns:PointStatus(3,4,.1,.1)
assert(text:find("Variable") and not down)
ns.db.localRespawn[3][1].v=99
assert(select(2,ns:PointStatus(3,4,.1,.1)))
print("DEV46 persisted sample reuse protection and variable respawn guard passed")
