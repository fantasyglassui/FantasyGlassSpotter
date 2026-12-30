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
function widget:HighlightText()end
for m in ("SetOrientation SetMinMaxValues SetVerticalScroll SetValueStep SetThumbTexture SetChecked Enable Disable SetFocus"):gmatch("%S+") do widget[m]=function()end end
function widget:SetValue(v)self.value=v end
function widget:GetValue()return self.value or 0 end
function widget:GetChecked()return false end
function widget:GetFont()return "Inter",self.size or 12,"" end
-- On-demand installation checks must not run from a tick, acknowledge a pack,
-- start a session, or change permissions, including on a partial installation.
local prefs=n.db.settings
local pack=n:FarmProfile().lastPack
local calls,original=0,n.FieldCheck
n.FieldCheck=function(self,quiet)
 calls=calls+1;assert(quiet);return original(self,quiet)
end
prefs.network=false;prefs.shareParty=false;prefs.shareGuild=false;prefs.acceptShared=false
local welcome=FantasyGlassSpotterWelcome
assert(welcome and welcome:IsShown() and not n.db.welcomed)
emit("DISPLAY_SIZE_CHANGED")
assert(welcome.scale*welcome.h<=480 and welcome.scale*welcome.w<=720)
welcome:Hide();assert(n.db.welcomed)
cmd("settings");top=FantasyGlassSpotterFarmDashboard;check()
click("Maps");tick();assert(calls==0)
click("Check install")
assert(calls==1 and has("Checks passed") and has("45 functions") and has("127 of 127") and has("1206 mobs"))
local built=#frames
for i=1,20 do tick() end
assert(#frames==built and calls==1)
click("Run again");assert(calls==2 and #frames==built)
click("Back to settings");assert(has("Glass markers"))
cmd("check");check();assert(calls==3)
top:Hide();cmd("settings");check();assert(calls==3 and not has("Installation check"))
assert(not n.farmSession and n:FarmProfile().lastPack==pack and #sent==0)
assert(not prefs.network and not prefs.shareParty and not prefs.shareGuild and not prefs.acceptShared)
local metadata=C_AddOns.GetAddOnMetadata
C_AddOns.GetAddOnMetadata=function(name,key)
 if name=="FantasyGlassSpotter_Data" and key=="X-Build" then return "Reforged DEV11" end
 return metadata(name,key)
end
cmd("check");assert(has("Mismatch") and has("Review needed") and has("Reinstall both 4.0"))
C_AddOns.GetAddOnMetadata=function()error("unsupported")end
click("Run again");assert(has("Unknown") and has("could not confirm"))
C_AddOns.GetAddOnMetadata=metadata
local gather=n.MakeGatherBook
n.MakeGatherBook=nil;click("Run again");assert(has("Missing MakeGatherBook") and not has("Checks passed"))
n.MakeGatherBook=gather
local lost=n.foreverLoot[2589][6]
n.foreverLoot[2589][6]=nil;click("Run again");assert(has("Check files") and has("126 of 127"))
n.foreverLoot[2589][6]=lost
local selftest=n.SelfTest
n.SelfTest=function()error("interrupted")end
click("Run again");assert(has("Could not finish") and has("Review needed"))
n.SelfTest=selftest
local oldCount=calls
prefs.bundled=false;click("Run again")
assert(calls==oldCount and has("Local mode") and has("Skipped") and not has("Verified"))
prefs.bundled=true
n.errorLog[1]={msg="sample"}
assert(n:CheckInstallation().rows[6].status=="Review")
n.errorLog[1]=nil
click("Run again");assert(has("Checks passed") and n:FarmProfile().lastPack==pack)
n.FieldCheck=original
click("Open report")
local report=FantasyGlassSpotterReportFrame
assert(report:IsShown() and report.scale*report.h<=480)
assert(n:ReportText():find(n.ReforgedBuild:match("%S+$"),1,true));report:Hide()
cmd("news")
local news=FantasyGlassSpotterWhatsNew
assert(news:IsShown() and news.scale*news.h<=480)
for _,w in ipairs(frames) do
 if w.parent==news and w.kind=="Button" and w:GetText()=="Verify build" then w.scripts.OnClick(w) end
end
assert(not news:IsShown() and n.db.seenVersion==n.version and has("Installation check"))
-- A page turn must select a visible target for Apply, Update and Delete.
for i=1,9 do assert(n:SaveInterfaceProfile("Layout "..i)) end
click("Profiles");click("Next")
local profiles=n:InterfaceProfiles()
local function selection(i)
 local title=profiles[i].name
 local selected=0
 for _,w in ipairs(frames) do
  if on(w) and w.kind=="Button" and w.id and w:IsSelected() then
   assert(w.id==profiles[i].id);selected=selected+1
  end
 end
 assert(selected==1 and has(title))
end
selection(7);click("Next");selection(13)
click("Delete");assert(not button("Prev"):IsEnabled());click("Cancel")
click("Prev");selection(7);click("Prev");selection(1)
assert(not button("Delete"):IsEnabled())

-- Long routes remain legible and recover their preferred sizes on shorter text.
click("Farm");click("Start session")
n.PlayerMapPos=function()return 1429,.4,.5 end
n.MapYards=function()return 4000,3000 end
local label="Stranglethorn Vale northern circuit with an unusually long route name"
assert(n:LoadRoute({mapID=1429,kind="item",label=label,
 stops={{x=.425,y=.5},{x=.4,y=.45},{x=.375,y=.5},{x=.4,y=.55}}},true))
tick()
local r=n.route
local bar=FantasyGlassSpotterRouteBar
local title=assert(find("FontString",label))
assert(title.size==16 and title.fitHit:IsShown() and bar.title.size==11 and bar.title.clipped)
n.Theme.Repaint();assert(title.size==16 and bar.title.size==11)
local oldTooltip=GameTooltip
GameTooltip={SetOwner=function(self,w)self.owner=w end,AddLine=function(self,t)self.text=t end,
 Show=function(self)self.shown=true end,Hide=function(self)self.shown=nil end,
 IsOwned=function(self,w)return w==self.owner end}
for _,w in ipairs({title.fitHit,bar}) do
 w.scripts.OnEnter(w);assert(GameTooltip.shown and GameTooltip.text==label)
 w.scripts.OnLeave(w);assert(not GameTooltip.shown)
end
GameTooltip=oldTooltip
r.label="Hill loop";tick();n:UpdateRouteBar()
assert(title.size==23 and bar.title.size==14 and not title.fitHit:IsShown())
local prev,nextStop=bar.routeControls[1],bar.routeControls[2]
nextStop.scripts.OnMouseDown(nextStop);n:RouteStep(1);nextStop.scripts.OnClick(nextStop)
assert(r.idx==2)
prev.scripts.OnClick(prev);assert(r.idx==1)
n:PauseFarmRoute();assert(not nextStop:IsEnabled());n:ResumeFarmRoute()
assert(n:StartLapClock());local timer=n.lapClock
assert(not nextStop:IsEnabled() and not prev:IsEnabled())
nextStop.scripts.OnClick(nextStop);assert(r.idx==1 and n.lapClock==timer)
cmd("coach laps stop");assert(nextStop:IsEnabled())
n:EditRoute(true);assert(not nextStop:IsEnabled());n:EditRoute(false)
assert(nextStop:IsEnabled())
n.farmSession.yieldUndo={at=GetTime()};tick()
local undo=assert(button("Undo switch"))
advance(61);click(undo);assert(has("Route options changed") and button("Route options"))
n.farmSession.yieldUndo=nil
prefs.record=false;tick()
local page
local library=n.OpenSpotterLibrary
n.OpenSpotterLibrary=function(_,tab)page=tab end
click("Recording settings");assert(page=="settings" and n.libraryReturn=="Farm" and not prefs.record)
n.OpenSpotterLibrary=library
clean(n)

local combat=true
InCombatLockdown=function()return combat end
local shown=0
n:AfterLoginIntro(function()shown=shown+1 end)
advance(5);assert(shown==0)
combat=false;emit("PLAYER_REGEN_ENABLED");emit("PLAYER_REGEN_ENABLED");assert(shown==1)
for _,mode in ipairs({"disabled","mixed"}) do
 FantasyGlassSpotterDB={welcomed=true,seenVersion="4.0.2"}
 FantasyGlassSpotterFarmDB=nil
 n,cmd,emit,advance,_,frames=boot("../",mode)
 cmd("check");top=FantasyGlassSpotterFarmDashboard
 assert(has("Review needed") and has(mode=="disabled" and "Unavailable" or "Check files"))
 assert(not n.farmSession and not has("Checks passed"))
 cmd("live");clean(n)
end
print("DEV12 installation checks, partial merges, intro, compact dialogs, profile targets, clipping, route guards and recovery passed")
