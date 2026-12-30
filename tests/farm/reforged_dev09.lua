-- Exercise only the controls a player can see, including nested tools.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local sent={}
C_ChatInfo={RegisterAddonMessagePrefix=function()return true end,SendAddonMessage=function(...)sent[#sent+1]={...};return true end}
local n,cmd,emit,advance,_,frames=boot("../")
local widget=getmetatable(UIParent)
local top
function widget:SetPoint(p,x,y,dx,dy)
 if p=="TOPLEFT" and type(x)=="number" then self.x,self.y=x,-y
 elseif p=="TOPLEFT" and x==self.parent and y=="TOPLEFT" then self.x,self.y=dx,-dy end
end
function widget:SetScale(v)self.scale=v end
UIParent:SetSize(720,480)
local function on(w)
 while w and w.shown do
  if w==top then return true end
  w=w.parent
 end
 return false
end
local function find(kind,name)
 for _,w in ipairs(frames) do
  if w.kind==kind and on(w) and w:GetText()==name then return w end
 end
end
local function button(name) return find("Button",name) end
local function has(part)
 for _,w in ipairs(frames) do
  if w.kind=="FontString" and on(w) and tostring(w.text):find(part,1,true) then return true end
 end
end
local function check()
 clean(n)
 local visible={}
 for _,w in ipairs(frames) do
  if (w.kind=="Button" or w.kind=="EditBox") and w.x and on(w) then
   local a,x,y=w,0,0
   while a~=top do x=x+(a.x or 0);y=y+(a.y or 0);a=a.parent end
   local r,b=x+w.w,y+w.h
   assert(x>=0 and y>=0 and r<=840 and b<=562,w:GetText().." out of bounds")
   for _,v in ipairs(visible) do
    assert(r<=v.x or x>=v.r or b<=v.y or y>=v.b,w:GetText().." overlaps "..v.title)
   end
   visible[#visible+1]={x=x,y=y,r=r,b=b,title=w:GetText()}
  end
 end
 assert(button("Plan") and button("Farm") and button("Review") and button("Tools") and button("Browse"))
end
local function click(w)
 if type(w)=="string" then w=assert(button(w),"missing "..w) end
 assert(on(w) and w:IsEnabled(),w:GetText())
 w.scripts.OnClick(w)
 check()
end
local function tick()
 advance(1);top.scripts.OnUpdate(top,1);clean(n)
end
local map,x,y=1429,.396,.514
n.PlayerMapPos=function()return map,x,y end
local party,raid,guild=true,false,true
IsInGroup=function()return party end
IsInRaid=function()return raid end
IsInGuild=function()return guild end
local member="Player-2-2"
GetNumGroupMembers=function()return 2 end
UnitGUID=function(token)
 if token=="player" or token=="raid2" then return "Player-1-1" end
 if token=="party1" or token=="raid1" then return member end
end
function widget:HighlightText()end
function widget:SetFocus()end
local sender,sync,network
for _,f in ipairs(frames) do
 if f.events.GROUP_ROSTER_UPDATE and f.scripts.OnUpdate then sender=f end
end
assert(sender and n:EnsureData())
local function runFrame(f,dt)f.scripts.OnUpdate(f,dt);clean(n)end
-- locate the network's actual send and whisper frames using TOC order
local start
for i,f in ipairs(frames) do
 if f.events.CHAT_MSG_ADDON then start=i end
 if start and i>start and f.scripts.OnUpdate then
  if not network then network=f else sync=f;break end
 end
end
assert(network and sync)
local function toggle(key)
 local w=assert(find("FontString",key),key).parent
 assert(w.kind=="Button");click(w)
end
local function incoming(s,ch,who)
 emit("CHAT_MSG_ADDON","FGSpotter",s,ch or "PARTY",who or "Friend-Realm")
 clean(n)
end
local s=n.db.settings
local prefix=n.Share.PREFIX
local function popup(frame,key,value)
 local previous=top;top=frame
 local input
 for _,v in ipairs(frames) do
  if v.kind=="EditBox" and on(v) then input=v;break end
 end
 if value then
  input:SetText(value)
  if input.scripts.OnTextChanged then input.scripts.OnTextChanged(input,true) end
 end
 if key then
  local b=assert(button(key),key)
  assert(b:IsEnabled());b.scripts.OnClick(b)
 end
 top=previous;clean(n);return input
end
-- Opening a page must not join an extra channel or start a session.
cmd("group");top=FantasyGlassSpotterFarmDashboard;check()
assert(button("Group"):IsSelected() and has("Group farming") and #sent==0 and not n.farmSession)
assert(top.scale*840<=720 and top.scale*562<=480)
click("Sharing");assert(has("Messages ready"))
assert(s.shareParty and not s.shareGuild and s.network and s.acceptShared)
toggle("Guild");assert(s.shareGuild)
click("Reports");emit("GROUP_ROSTER_UPDATE")
local marked
n.WaypointAt=function(self,m,px,py,name,quiet)if not quiet then marked={m,px,py,name} end end
local a="A|475|1429|410|460|normal|Kobold"
incoming(a);incoming(a);tick();check()
assert(#n:GroupRows("All")==1 and has("Kobold Tunneler") and has("Friend-Realm"))
assert(n.db.mobs[475].maps[1429][1].others and not n.db.mobs[475].maps[1429][1].mine)
click("Waypoint");assert(marked[1]==1429 and marked[2]==.41 and marked[3]==.46)
incoming("K|475|1429|410|460|"..time());tick()
assert(n:ReportedKillNear(475,1429,.41,.46) and not n:LastKill(475) and not n.db.kills[475])
incoming("K|475|1429|410|460|1")
incoming("F1|1429|1001|20|0|0")
incoming("F1|1429|100|200|4|2")
incoming("F1|1429|100|200|0|1")
incoming("F1|1429|100|200|0|0","GUILD")
incoming("F1|1429|100|200|0|0","PARTY","Tester")
incoming("F1|1429|100|200|1|401")
incoming("F1|1429|100|200|1|1|bad")
assert(#n:GroupRows("All")==2)
incoming("F1|1413|100|200|2|9","PARTY","Runner")
incoming("A|337|1429|100|200|normal|Wolf","GUILD","Guildmate")
click("All");assert(#n:GroupRows("All")==4 and has("Guildmate"))
click("Group only");assert(has("Route stop 2 / 9") and not has("Guildmate"))
click("Waypoint");assert(marked[1]==1413 and marked[2]==.1)
click("Here");assert(#n:GroupRows("Here")==3 and not has("Route stop 2 / 9"))
click("All")
for i=1,7 do incoming("F1|1429|10"..i.."|300|0|0","PARTY","Other") end
tick();click("All");assert(has("Page 1 of 2"));click("Next");click("Prev")
-- The selected report is not replaced by incoming activity.
local who=assert(n:GroupRows("All")[1])
incoming("F1|1429|900|800|1|4","PARTY","Someone");tick()
click("Waypoint");assert(marked[2]==who.x)
-- Membership changes clear received positions and cancel staged pins.
click("Meet here");assert(has("Share my position") and #sent==0)
x=.25;click("Send pin");runFrame(sender,1);assert(#sent==0 and has("pin changed"))
click("Meet here");member="Player-3-3";emit("GROUP_ROSTER_UPDATE");click("Send pin")
runFrame(sender,1);assert(#sent==0 and #n:GroupRows("Party")==0 and #n:GroupRows("All")==1)
emit("PLAYER_GUILD_UPDATE");assert(#n:GroupRows("All")==0)
click("Meet here");click("Send pin");runFrame(sender,1)
assert(#sent==1 and sent[1][1]==prefix and sent[1][2]=="F1|1429|250|514|0|0" and sent[1][3]=="PARTY")
click("Meet here");assert(has("Wait five seconds"))
advance(6);click("Meet here");advance(13);tick()
assert(not button("Send pin"):IsEnabled());click("Cancel")
advance(1);click("Meet here");click("Send pin")
click("Sharing");toggle("Party and raid");toggle("Party and raid")
runFrame(sender,1);assert(#sent==1)
-- Camp start / stop / start is stateful and must work without waiting
-- for the ordinary sighting deduplication interval. Guild camps never apply.
click("Reports");click("Camps")
incoming("C|3270|0|0|0|1","GUILD","Guildmate");assert(not n:CampersOf(3270))
incoming("C|3270|0|0|0|1");incoming("C|3270|0|0|0|0");assert(not n:CampersOf(3270))
incoming("C|3270|0|0|0|1");tick();assert(has("Friend-Realm"))
click("Camp");runFrame(sender,1);assert(n:IsCamping(3270) and n.db.watchlist[3270] and sent[2][3]=="PARTY")
click("Stop camping");runFrame(sender,1);assert(not n:IsCamping(3270) and n.db.watchlist[3270])
local length=#sent
-- Preserve actual run state while the player previews pins and routes.
click("All");raid=true;emit("GROUP_ROSTER_UPDATE");assert(not n:CampersOf(3270))
n:FarmCommand("start");local session=assert(n.farmSession)
local original={label="Current",mapID=1429,kind="mob",stops={{x=.3,y=.4},{x=.7,y=.8}}}
assert(n:LoadRoute(original,true));local r=n.route;advance(6);tick()
click("Share stop");n:RouteStep(1);click("Send pin");runFrame(sender,1)
assert(#sent==length and n.route==r)
click("Share stop");click("Send pin");runFrame(sender,1)
assert(#sent==length+1 and sent[#sent][3]=="RAID" and sent[#sent][2]=="F1|1429|700|800|2|2")
incoming("F1|1429|601|811|3|3","RAID","Helper");tick()
assert(#n:GroupRows("All")==1 and n.route==r and n.farmSession==session)
marked=nil;advance(901);click("Waypoint");assert(not marked and #n:GroupRows("All")==0)
click("Routes");click("Copy route")
local frame=FantasyGlassSpotterCopyFrame
assert(popup(frame):GetText()==n:RouteCode());frame:Hide()
local other={mapID=1413,label="Friend loop",kind="node",node="Copper Vein",stops={{x=.71,y=.31},{x=.2,y=.8}}}
local code=assert(n:RouteCode(other))
local function paste(value)
 click("Paste route code");popup(frame,"Preview",value);check()
end
paste(code.."x");assert(not button("Load route") and n.route==r)
paste(code);assert(has("Friend loop") and n.route==r);click("Discard");assert(n.route==r)
paste(code);advance(13);tick();assert(not button("Load route"):IsEnabled());click("Discard")
paste(code);n:RouteStep(1);click("Load route");assert(n.route==r and has("run changed"))
paste(code);n.route.stops[1].x=.17;click("Load route");assert(n.route==r and has("run changed"))
click("Paste route code");click("Reports");popup(frame,"Preview",code);click("Routes")
assert(not button("Load route") and n.route==r)
paste(code);click("Load route");assert(n.route~=r and n.route.node=="Copper Vein" and n.route.mapID==1413)
assert(n.farmSession==session and button("Farm"):IsSelected())
r=n.route
-- Do not rescan installed observations or rebuild a list while idle.
local audits,scans=0,0
local audit,scan=n.FieldCheck,n.GroupRows
function n:FieldCheck(...)audits=audits+1;return audit(self,...)end
function n:GroupRows(...)scans=scans+1;return scan(self,...)end
cmd("community");check()
assert(has("Checks passed") and has("8087") and has("1120") and audits==1)
local frameCount=#frames
for i=1,20 do tick() end
assert(#frames==frameCount and audits==1 and scans==0)
click("Recheck");assert(audits==2)
click("Reports");click("All");local before=scans
for i=1,20 do n:Notify();tick() end
assert(scans==before and audits==2)
click("Community")
local q=n:CommunitySummary()
assert(q.mobs.shared>=2 and q.pack.complete)
local wire=#sent
-- Manually pasted sightings get a read-only asynchronous check, then
-- explicit Merge. Edited, repeated and cancelled codes must be harmless.
click("Sightings");local share=assert(FantasyGlassSpotterShareFrame)
local data="FGS1;900100=Pack~1429:123.456.1,123.456.9;R900100=90,91,90"
popup(share,"Preview",data);advance(.1)
assert(not n.db.mobs[900100] and not n.db.sharedRespawn[900100])
popup(share,"Preview",data.." ");advance(.1)
assert(not n.db.mobs[900100])
popup(share,"Merge");advance(.1)
assert(n.db.mobs[900100].maps[1429][1].others and #n.db.sharedRespawn[900100]==2)
local count=0
local repeated="FGS1;"..string.rep("910000=Name~1429:100.200.4;",500)
assert(n.Share.ImportAsync(repeated,function(ok)assert(not ok);count=count+1 end,true))
advance(.1);assert(n.Share.CancelImport());advance(.1)
assert(count==1 and not n.db.mobs[910000] and not n.Share.job)
share:Hide();click("Contribute");FantasyGlassSpotterContributeFrame:Hide()
assert(#sent==wire and session==n.farmSession and r==n.route)
-- No auto-accept on any channel. A peer catch-up remains bound to the
-- selected sender, including realm, and ends when preferences change.
click("Sharing")
n.Network.channelID=5
n.db.net=n.db.net or {spots={},respawn={},pending=0,sent={},sentCount=0}
local net=n.db.net
GetChannelName=function()return n.Network.channelID or 0 end
net.syncAsked=nil;tick();assert(n.Network.channelID==5 and s.acceptShared and not net.syncAsked)
click("Request catch-up");runFrame(network,3)
assert(sent[#sent][3]=="CHANNEL" and sent[#sent][2]:sub(1,2)=="Q|")
assert(not button("Request catch-up"):IsEnabled())
Ambiguate=function(who) return who:match("^[^-]+") end
incoming("S2|475,230,4","WHISPER","Peer-One")
assert(n.Network.Respawn(475)==230)
incoming("S2|475,331,4","WHISPER","Peer-Two")
assert(n.Network.Respawn(475)==230)
incoming("SE","WHISPER","Peer-One");assert(net.syncDone and not n.Network.syncFrom)
incoming("S2|475,111,4","WHISPER","Peer-One");assert(n.Network.Respawn(475)==230)
local node=n:NodePoints("Copper Vein",1429)[1]
local pickup=string.format("G|Copper_Vein|1429|%d|%d",math.floor(node.x*1000+.5),math.floor(node.y*1000+.5))
toggle("Receive reports");assert(not s.acceptShared)
incoming("R|475|991|4","CHANNEL","Peer")
incoming(pickup,"CHANNEL","Peer")
incoming("C|475|1429|100|100","CHANNEL","Peer")
incoming("A|521|1429|400|500|normal|Camp","RAID")
incoming("F1|1429|301|701|0|0","RAID")
assert(not n.db.mobs[521] and n.Network.Respawn(475)==230 and not n:IsPicked("Copper Vein",1429,node.x,node.y))
assert(#n:GroupRows("All")==0 and not (net.confirm or {})["475:1429:100:100"])
toggle("Receive reports");incoming(pickup,"CHANNEL","Peer");assert(n:IsPicked("Copper Vein",1429,node.x,node.y))
n:AddNodeSpot("Copper Vein",1453,.21,.16)
incoming("Q|0|4.0","CHANNEL","AskPeer");advance(9);local _,left=n.Network.SyncStatus();assert(left and left>0)
n.Network.Send("old");wire=#sent
toggle("Realm network");assert(not s.network and not n.Network.channelID)
runFrame(sync,3);runFrame(network,4)
toggle("Realm network");n.Network.channelID=5
runFrame(sync,4);runFrame(network,4);assert(#sent==wire and not select(2,n.Network.SyncStatus()))
advance(610);incoming("Q|0|4.0","CHANNEL","Peer3")
toggle("Realm network");toggle("Realm network");n.Network.channelID=5;advance(9)
assert(not select(2,n.Network.SyncStatus()))
-- A realm channel disappearing or being renumbered invalidates old traffic.
local id=6
GetChannelName=function()return id end
n.Network.Send("old-channel")
emit("CHANNEL_UI_UPDATE");assert(n.Network.channelID==6)
runFrame(network,3);assert(#sent==wire)
n.Network.Send("old-channel")
id=0;emit("CHANNEL_UI_UPDATE");assert(not n.Network.channelID)
id=6;emit("CHANNEL_UI_UPDATE");runFrame(network,3);assert(#sent==wire)
toggle("Realm network");toggle("Guild");toggle("Party and raid");toggle("Receive reports")
assert(not s.shareGuild and not s.shareParty and not s.network and not s.acceptShared)
assert(n.route==r and n.farmSession==session)
click("Tools");click("Find resources");click("Community data");click("Community");check()
assert(button("Group"):IsSelected())
logout(n,emit)
n,cmd,emit,advance,_,frames=boot("../")
s=n.db.settings
assert(not s.network and not s.shareParty and not s.shareGuild and not s.acceptShared)
assert(n.db.watchlist[3270] and n.db.mobs[900100] and #n:GroupRows("All")==0 and not next(n.campers))
assert(n.db.farmResume and #n.db.farmResume.stops==2)
clean(n)
FantasyGlassSpotterDB=nil;FantasyGlassSpotterFarmDB=nil;C_ChatInfo=nil
n,cmd,emit,advance,_,frames=boot("../","disabled")
cmd("community");top=FantasyGlassSpotterFarmDashboard
assert(has("Data unavailable") and not n.route)
click("Reports");click("Meet here");assert(has("Join a party"))
click("Sharing");assert(has("Messages unavailable"))
clean(n)
print("Reforged DEV09 community audit, group pins, camps, route exchange, sharing preferences, sync cancellation, import review, idle reuse and upgrades passed")
