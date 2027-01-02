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
local function row(s)
 for _,w in ipairs(frames) do
  if on(w) and w.kind=="FontString" and w:GetText()==s and w.parent.kind=="Button" then return w.parent end
 end
 error("Missing row "..s)
end
local function input(value)
 for _,w in ipairs(frames) do
  if on(w) and w.kind=="EditBox" then w:SetText(value);return w end
 end
 error("Missing profile input")
end
local function open(s)
 cmd(s);top=FantasyGlassSpotterFarmDashboard;check()
 assert(button("Settings"):IsSelected())
end
assert(n:EnsureData() and n.foreverPack.version==44 and n:FieldCheck(true).complete)
local account=n.db.settings
assert(n:SelfTest()==127 and not n.db.interfaceProfiles)
account.nodes.Silverleaf=true;account.shareParty=false;account.shareGuild=false
account.network=false;account.acceptShared=false;account.priceSource="vendor"
account.futureOption={flag=true}
local choices=account.nodes
cmd("farm start")
local session=n.farmSession;assert(session)
local p=n:FarmProfile()
local tracker=FantasyGlassSpotterRouteBar
open("settings")
assert(top.scale*840<=720 and top.scale*562<=480 and has("Shared account"))
assert(button("Mint"):IsSelected())
click("Tide");assert(n.Theme.P.accent[3]==1 and has("Tide glass"))
click("Ember");assert(n.Theme.P.accent[1]==1)
click("Contrast");assert(n.Theme.P.text[3]==1)
click("Tide");click("+");assert(account.windowScale==1.05 and top.scale<1)
UIParent:SetSize(1920,1080);top.scripts.OnEvent(top,"DISPLAY_SIZE_CHANGED")
assert(top.scale==1.05 and has("Dashboard at 105%"))
click("100%");assert(top.scale==1)
click(row("Fold tracker"));assert(account.trackerFolded and tracker.folded and tracker:GetHeight()==74)
click(row("Lock tracker position"));assert(account.trackerLocked)
local moves=0;tracker.StartMoving=function()moves=moves+1 end
tracker.scripts.OnDragStart(tracker);assert(moves==0)
click(row("Lock tracker position"));tracker.scripts.OnDragStart(tracker);assert(moves==1)
click("Session details");assert(not p.compact and not tracker:IsShown())
click("Session details");assert(p.compact and tracker:IsShown())
click(row("Compact library"));assert(account.compact)
click(row("Rare timers"));assert(not account.timerPanel)
click(row("Gold per hour"));assert(not account.goldPanel)
click(row("Lock timer and gold panels"));assert(account.panelLocked)
click("Maps")
click("+");assert(account.pinSize==16 and has("16 px"))
local function pins(size,style)
 local total=0
 for _,w in ipairs(frames) do
  if on(w) and w.fgsNode then
   assert(w.fgsSize==size and w.fgsGlass==style);total=total+1
  end
 end
 assert(total==3,total)
end
pins(16*n.PinArt.SCALE,true)
click(row("Glass markers"));pins(16,false)
click(row("Mobs on minimap"));click(row("Nodes on world map"))
assert(not account.minimap and not account.nodeWorldmap and choices.Silverleaf)
click("Alerts");click("Watchlist");click("+");click(row("Play alert sounds"))
assert(account.rareAlerts=="watchlist" and account.rareCooldown==15 and not account.sound)
cmd("cooldown 30");tick();assert(has("30 min"))
click("Test alert");clean(n)
click("Profiles");check()
assert(not button("Delete"):IsEnabled() and not button("Update"):IsEnabled())
input("  River   herbs  ");click("Save");assert(has("Saved River herbs"))
local saved=n.db.interfaceProfiles[1]
assert(saved.name=="River herbs" and saved.values.glassPalette=="Tide" and saved.values.pinSize==16)
for _,key in ipairs({"shareParty","network","shareGuild","acceptShared","record","goldCount","autoScan",
 "priceSource","nodes","futureOption","routeAutoAdvance","preset","filters"}) do
 assert(saved.values[key]==nil and not n:SetInterfaceOption(key,true))
end
assert(not n:SaveInterfaceProfile("river herbs") and not n:SaveInterfaceProfile("|Hbad"))
assert(not n:SaveInterfaceProfile(" ") and not n:SaveInterfaceProfile(string.rep("x",33)))
assert(not n:SetInterfaceOption("pinSize",34) and not n:SetInterfaceOption("windowScale",0/0))
assert(not n:SetInterfaceOption("worldmap",0) and not n:SetInterfaceOption("rareAlerts","junk"))
input("RIVER HERBS");click("Save");assert(has("Name in use"))
click(row("Defaults"));click("More");click("Earlier");click("Apply")
assert(account.trackerFolded);click("Cancel");assert(account.trackerFolded)
click("Apply");advance(22);tick();assert(has("expired") and not button("Confirm apply"))
click("Apply");account.sound=true;click("Confirm apply")
assert(has("changed or expired") and account.trackerFolded)
click("Apply");click("Confirm apply")
assert(account.glassPalette=="Mint" and not account.trackerFolded and account.pinSize==14)
assert(not account.network and not account.shareParty and not account.shareGuild and not account.acceptShared)
assert(account.futureOption.flag and account.priceSource=="vendor" and account.nodes==choices and p.compact)
assert(n.farmSession==session)
click("Undo");assert(account.glassPalette=="Tide" and account.pinSize==16)
click(row("Quiet farm"));click("Apply");click("Confirm apply")
assert(not account.sound and account.rareAlerts=="off")
click(row("River herbs"));click("Update");click("Cancel");assert(saved.values.rareAlerts=="watchlist")
click("Update");click("Confirm update");assert(saved.values.rareAlerts=="off")
click("Delete");click("Cancel");assert(n.db.interfaceProfiles[1])
click("Interface");click("Ember");click("Profiles");assert(not button("Undo"):IsEnabled())
click(row("River herbs"));click("Apply");click("Farm");click("Settings")
assert(not button("Confirm apply") and account.glassPalette=="Ember")
click("Use character settings");assert(has("AFTER SWITCHING"));click("Cancel")
assert(not n:UsesCharacterSettings())
click("Use character settings");click("Confirm switch")
local own=n.db.settings
assert(n:UsesCharacterSettings() and own~=account and own.nodes~=choices)
own.record=false;own.shareGuild=true
click(row("River herbs"));click("Apply");click("Confirm apply")
assert(own.glassPalette=="Tide" and own.shareGuild and not own.record and not own.network)
assert(account.glassPalette=="Ember" and not account.shareGuild and account.record)
click("Use account settings");assert(has("Send to guild"))
account.shareParty=true;click("Confirm switch");assert(n:UsesCharacterSettings())
account.shareParty=false
click("Use account settings");click("Confirm switch");assert(n.db.settings==account)
assert(n.Theme.P.accent[1]==1 and not n:CanUndoInterface())
click("Use character settings");click("Confirm switch");assert(n.db.settings==own and own.shareGuild)
-- Saved structure is treated as data only. Extra fields cannot change privacy.
saved.values.network=true
assert(n:SetInterfaceOption("pinSize",18))
local stale=n:PreviewInterface(1)
saved.values.pinSize=20
assert(not n:CommitInterface(stale) and own.pinSize==18)
saved.values.pinSize="20";assert(not n:PreviewInterface(1))
saved.values.pinSize=16
assert(n:CommitInterface(n:PreviewInterface(1)) and not own.network)
assert(n:SetInterfaceOption("pinSize",20) and not n:UndoInterface())
for i=2,12 do assert(n:SaveInterfaceProfile("Setup "..i)==i) end
assert(not n:SaveInterfaceProfile("Full"))
open("profiles");click("Next");click("Next");click(row("Setup 12"));click("Delete")
click("Confirm delete");assert(not n.db.interfaceProfiles[12] and own.pinSize==20)
assert(n:SaveInterfaceProfile("New")==12)
click("Interface");click("Maps");click("Alerts");click("Profiles")
local built=#frames
for i=1,30 do tick() end
assert(#frames==built)
for _,k in ipairs({"Interface","Maps","Alerts","Profiles"}) do click(k);tick() end
assert(#frames==built and n.farmSession==session)
button("Advanced").scripts.OnClick()
local win=FantasyGlassSpotterFrame
assert(win:IsShown() and not top:IsShown() and own.compact and not win.renderCompact)
cmd("browse");assert(win.renderCompact)
open("appearance")
FantasyGlassUI_API={version=1,GetColor=function()return .4,.5,.7 end}
click(row("Use Fantasy Glass UI theme"));assert(n.Theme.UsesFGUI() and n.Theme.P.accent[3]==.7)
click("Tide");assert(not n.Theme.UsesFGUI() and n.Theme.P.accent[3]==1)
FantasyGlassUI_API=nil
cmd("farm stop");logout(n,emit)
n,cmd,emit,advance,_,frames=boot("../")
assert(n:UsesCharacterSettings() and n.db.settings.glassPalette=="Tide" and n.db.settings.pinSize==20)
assert(n.db.settings.trackerFolded and n.Theme.P.accent[3]==1 and not n.db.settings.record)
assert(#n:InterfaceProfiles()==16 and n.db.interfaceProfiles[1].name=="River herbs")
open("profiles");click("Use account settings");click("Confirm switch")
assert(n.db.settings.glassPalette=="Ember" and n.db.settings.record and n.db.settings.nodes.Silverleaf)
clean(n)
FantasyGlassSpotterDB=nil;FantasyGlassSpotterFarmDB=nil;C_ChatInfo=nil
n,cmd,emit,advance,_,frames=boot("../","disabled")
open("settings");click("Maps");click("Alerts");click("Profiles")
input("Local");click("Save");assert(has("Saved Local") and not n.foreverPack)
clean(n)
print("DEV10 settings, layout bounds, tracker, palettes, scope, profiles, privacy, undo, stale actions, reload and missing Data passed")
