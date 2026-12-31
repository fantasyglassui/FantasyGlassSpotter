-- Lazy dashboard pages. No extra timer, data load, map lookup or item query.
local _,ns=...
local fmt=string.format
local function label(b,s) if b:GetText()~=s then b:SetText(s) end end
local function scope()return ns:UsesCharacterSettings() and "Character" or "Account" end
local function notifications(f,ui,w)
 local a=w.box(f,22,123,391,357,"panel")
 local b=w.box(f,426,123,392,357,"panel")
 w.text(a,17,16,357,14,"strong","Farming notifications")
 local opts={{"goalNotices","Goal reached"},{"goalChime","Goal sound"},{"farmReminders","Smart reminders"},
  {"timeNotices","Time left and time up"},{"slowNotices","No target loot for 3 min"},{"bagNotices","Low bag space"},{"chatNotices","Copy notices to chat"}}
 local buttons={}
 local function paint()
  local s=ns.db.settings
  for i,v in ipairs(opts) do
   local on=s[v[1]]
   local locked=(i==2 and (not s.sound or not s.goalNotices)) or (i>=4 and i<=6 and not s.farmReminders)
   local button=buttons[i]
   button:SetEnabled(not locked);button:SetSelected(on and not locked)
   label(button,v[2]..(locked and "   /   Muted" or on and "   /   On" or "   /   Off"))
  end
 end
 for i,v in ipairs(opts) do
  local key=v[1]
  buttons[i]=w.btn(a,16,41+(i-1)*38,359,34,"",function()
   local s=ns.db.settings;s[key]=not s[key];paint()
  end,"ghost")
 end
 w.block(a,17,309,355,43,12,"dim","Goal sounds use the main alert sound setting. Smart reminders controls the three warnings below it.")
 w.text(b,17,16,357,14,"strong","Recent farming notices")
 local rows={}
 for i=1,5 do
  rows[i]=ns.Theme.FitLine(nil,w.text(b,16,45+(i-1)*30,359,13,"text"),10)
 end
 local function history()
  local list=ns.recentNotices or {}
  for i,t in ipairs(rows) do
   local r=list[i]
   w.txt(t,r and (ns.RunTime(GetTime()-r.at).." ago   /   "..r.msg) or i==1 and "No farming notices this login." or "")
  end
 end
 w.btn(b,16,201,173,36,"Clear notices",function()ns.recentNotices=nil;history()end)
 w.btn(b,196,201,179,36,"Sightings",function()ui:go("Settings","Sight")end)
 w.btn(b,16,245,359,36,"Alert sounds and rare settings",function()ui:go("Settings","Alerts")end)
 w.btn(b,16,292,359,39,"Tracker and reminders",function()ui:go("Settings","Field")end)
 return {open=function()paint();history()end,tick=history}
end

local function controls(f,ui,w,tab)
 local box,btn,text,txt,block=w.box,w.btn,w.text,w.txt,w.block
 local a=box(f,22,123,391,357,"panel")
 local b=box(f,426,123,392,357,"panel")
 local live,detailsOn
 local refreshers={}
 local function watch(fn)refreshers[#refreshers+1]=fn end
 local function paint()
  local s=ns:InterfaceOptions()
  live=s;detailsOn=tab=="Interface" and ns:FarmProfile().compact
  for _,fn in ipairs(refreshers) do fn(s) end
 end
 local function set(k,v)
  ns:SetInterfaceOption(k,v)
  if k=="windowScale" then ui.fit() end
  paint()
 end
 local function heading(c,name)
  w.stripe(c,17,16,3,15,"accent",1)
  text(c,29,16,335,12,"label",name)
 end
 local function toggle(c,y,key,title,needsUI)
  local t=btn(c,12,y,367,34,"",function()
   set(key,not ns:InterfaceOptions()[key])
  end,"ghost")
  text(t,9,9,270,13,"text",title)
  local state=text(t,284,9,73,12,"accent","","RIGHT")
  watch(function(s)
   local unavailable=needsUI and not ns.HasFGUI()
   t:SetEnabled(not unavailable or s[key])
   txt(state,unavailable and not s[key] and "No UI" or ns:InterfaceLabel(key,s[key]))
   if t:IsSelected()~=s[key] then t:SetSelected(s[key]) end
  end)
 end
 local function step(c,y,k,title,low,high,delta,reset,short)
  text(c,20,y+9,136,13,"text",title)
  local result=text(c,149,y+9,65,13,"num-money","","RIGHT")
  local function add(d)
   local v=ns:InterfaceOptions()[k]+delta*d
   if k=="windowScale" then v=math.floor(v*100+.5)/100 end
   set(k,math.max(low,math.min(high,v)))
  end
  local down=btn(c,225,y,38,33,"-",function()add(-1)end)
  local up=btn(c,268,y,38,33,"+",function()add(1)end)
  btn(c,311,y,63,33,short,function()set(k,reset)end,"ghost")
  watch(function(s)
   txt(result,ns:InterfaceLabel(k,s[k]))
   up:SetEnabled(s[k]<high);down:SetEnabled(s[k]>low)
  end)
 end
 local function choices(c,y,k,options,width)
  for i,v in ipairs(options) do
   local value=v
   local choice=btn(c,16+(i-1)*(width+5),y,width,34,ns:InterfaceLabel(k,v),function()set(k,value)end)
   watch(function(s)
    choice:SetSelected(s[k]==value and (k~="glassPalette" or not ns.Theme.UsesFGUI()))
   end)
  end
 end
 if tab=="Field" then
  heading(a,"Mini tracker and reminders")
  local function choice(panel,y,k,title)
   local b=btn(panel,16,y,359,36,"",function()
    local s=ns.db.settings;s[k]=not s[k]
    if k=="miniTracker" then ns:RefreshFarmTracker() end
    if k=="sightCards" and not s[k] and ns.ClearSightCards then ns:ClearSightCards() end
    paint()
   end)
   watch(function()
    label(b,title..(ns.db.settings[k] and "   /   On" or "   /   Off"))
    b:SetSelected(ns.db.settings[k])
   end)
  end
  choice(a,48,"miniTracker","Mini tracker")
  choice(a,94,"goalNotices","Goal notifications")
  choice(a,140,"goalChime","Goal sound")
  choice(a,186,"farmReminders","Smart reminders")
  block(a,18,235,350,58,13,"dim","Drag the title to move the tracker. Reminders cover time, low bag space and three minutes without target loot.")
  btn(a,16,299,169,38,"Notifications",function()ui:go("Settings","Notices")end)
  btn(a,191,299,184,38,"Reset mini position",function()if ns.ResetMiniPosition then ns:ResetMiniPosition() end end)
  heading(b,"Tracked sightings")
  choice(b,48,"sightCards","Show tracked cards")
  block(b,18,100,351,129,13,"dim","Map keeps your waypoint. Pin starts a detour. Select Return to resume your route.\n\nDrag cards to move them. Turning off tracked cards keeps chat alerts and sounds.")
  btn(b,16,233,359,39,"Sighting history and style",function()ui:go("Settings","Sight")end)
  btn(b,16,286,359,40,"Back to Interface",function()ui:go("Settings","Interface")end)
 elseif tab=="Basics" then
  heading(a,"Farming view")
  local mode=btn(a,16,48,359,38,"",function()
   ns:SetSimpleView(not ns:SimpleView());paint()
  end,"primary")
  local note=block(a,20,101,350,66,13,"dim")
  watch(function()
   local simple=ns:SimpleView()
   label(mode,simple and "Switch to full view" or "Switch to simple view")
   txt(note,simple and "Simple view shows the next step and a shorter tracker. Expand on the tracker reveals every control." or "Full view shows all route tools and live rates. Use simple view to focus on your next stop.")
  end)
  step(a,178,"windowScale","Window scale",.7,1.4,.05,1,"100%")
  toggle(a,223,"trackerLocked","Lock tracker position")
  toggle(a,263,"minimapButton","Minimap button")
  toggle(a,303,"sound","Alert sounds")
  heading(b,"What appears on the map")
  toggle(b,46,"worldmap","Mobs on world map")
  toggle(b,86,"minimap","Mobs on minimap")
  toggle(b,126,"nodeWorldmap","Nodes on world map")
  toggle(b,166,"nodeMinimap","Nodes on minimap")
  toggle(b,206,"nodesMySkill","Only nodes within skill")
  btn(b,16,263,170,35,"Choose nodes",function()ns.libraryReturn="Settings";ns:OpenGatherBook()end)
  btn(b,196,263,177,35,"Review sharing",function()ui:go("Group","Sharing")end)
  text(b,18,319,354,11,"dim","Open Maps or Alerts for more control.")
 elseif tab=="Interface" then
  heading(a,"Color and scale")
  choices(a,45,"glassPalette",{"Mint","Tide","Ember","Contrast"},86)
  toggle(a,87,"fguiTheme","Use Fantasy Glass UI theme",true)
  local sample=box(a,16,132,359,62,"inset")
  local preview=text(sample,14,10,213,14,"accent")
  text(sample,14,33,205,12,"dim","Preview   /   Gathering route")
  text(sample,230,19,110,18,"num-money","24g / h","RIGHT")
  w.stripe(sample,14,55,331,3,"border",.2);w.stripe(sample,14,55,196,3,"accent",1)
  step(a,204,"windowScale","Window scale",.7,1.4,.05,1,"100%")
  local actual=block(a,20,250,353,46,12,"dim")
  watch(function(s)
   txt(preview,ns.Theme.UsesFGUI() and "Fantasy Glass UI" or s.glassPalette.." glass")
   local w1,h1=UIParent:GetWidth(),UIParent:GetHeight()
   local fitted=w1>0 and h1>0 and math.min(s.windowScale,w1/864,h1/586) or s.windowScale
   txt(actual,fmt("Dashboard at %d%% to fit your screen. Library and tracker use the same preferred scale.",math.floor(fitted*100+.5)))
  end)
  toggle(a,307,"compact","Compact library")
  heading(b,"Tracker and panels")
  toggle(b,45,"trackerFolded","Fold tracker")
  toggle(b,84,"trackerLocked","Lock tracker position")
  toggle(b,123,"timerPanel","Rare timers")
  toggle(b,162,"goldPanel","Gold per hour")
  toggle(b,201,"panelLocked","Lock timer and gold panels")
  toggle(b,240,"minimapButton","Minimap button")
  local details=btn(b,16,294,150,39,"Session details",function()
   local p=ns:FarmProfile();p.compact=not p.compact
   ns:RefreshFarmTracker();paint()
  end)
  btn(b,177,294,193,39,"Mini and reminders",function()ui:go("Settings","Field")end)
  local caption=block(b,16,335,360,19,11,"dim")
  watch(function()
   local on=ns:FarmProfile().compact
   details:SetSelected(on)
   txt(caption,(on and "Shown" or "Hidden").." for this character. Saved outside profiles.")
  end)
 elseif tab=="Maps" then
  heading(a,"Marker style")
  step(a,46,"pinSize","Pin size",8,32,2,14,"14 px")
  toggle(a,89,"glassPins","Glass markers")
  local sample=box(a,16,134,359,85,"inset")
  for i,t in ipairs({{"Herb","herb","INV_Misc_Herb_07"},{"Ore","ore","INV_Ore_Copper_01"},{"Chest","chest","INV_Box_01"}}) do
   local x=60+(i-1)*119
   local node,icon=t[2],"Interface\\Icons\\"..t[3]
   local pin=CreateFrame("Frame",nil,sample)
   pin:SetPoint("CENTER",sample,"TOPLEFT",x,-32)
   pin.tex=pin:CreateTexture(nil,"ARTWORK");pin.tex:SetAllPoints()
   text(sample,x-50,61,100,11,"dim",t[1],"CENTER")
   watch(function(s)
    ns.PinArt.Style(pin,s.glassPins,s.pinSize*(s.glassPins and ns.PinArt.SCALE or 1),nil,node,icon,true)
   end)
  end
  toggle(a,232,"mapSearch","World map search")
  toggle(a,270,"edgeArrow","Minimap edge arrow")
  toggle(a,308,"routes","Mob patrol lines")
  heading(b,"Layers")
  toggle(b,45,"worldmap","Mobs on world map")
  toggle(b,83,"minimap","Mobs on minimap")
  toggle(b,121,"nodeWorldmap","Nodes on world map")
  toggle(b,159,"nodeMinimap","Nodes on minimap")
  toggle(b,197,"nodesMySkill","Only nodes within skill")
  toggle(b,235,"livePins","Live rare markers")
  btn(b,16,296,143,36,"Choose nodes",function()ns.libraryReturn="Settings";ns:OpenGatherBook()end)
  block(b,172,289,200,57,12,"dim","Node pins need the matching mob overlay and a tracked resource.")
 else
  heading(a,"Rare sightings")
  choices(a,45,"rareAlerts",{"all","watchlist","off"},116)
  step(a,92,"rareCooldown","Repeat delay",0,240,5,10,"10 min")
  block(a,21,140,350,50,12,"dim","Delay applies to the same rare. Set it to zero to allow repeats without a cooldown.")
  toggle(a,193,"alert","Nearby tracked mobs")
  toggle(a,232,"groupRareAlerts","Group rare notices")
  btn(a,16,298,141,36,"Sharing",function()ui:go("Group","Sharing")end)
  block(a,170,292,201,55,12,"dim","Manage who you send to and which sightings you accept.")
  heading(b,"Notification style")
  toggle(b,45,"sound","Play alert sounds")
  toggle(b,84,"flashTaskbar","Flash taskbar in background")
  toggle(b,123,"nameplateTags","Nameplate tags")
  toggle(b,162,"tooltipLines","Extra tooltip lines")
  toggle(b,201,"fguiToasts","Fantasy Glass UI notices",true)
  btn(b,16,293,134,38,"Test alert",function()ns:TestAlert()end)
  btn(b,158,293,217,38,"Farming notifications",function()ui:go("Settings","Notices")end)
 end
 return {open=paint,tick=function()
  if not ns:InterfaceMatches(live) or (tab=="Interface" and detailsOn~=ns:FarmProfile().compact) then
   ui.fit();paint()
  end
 end}
end

local function profiles(f,ui,w)
 local btn,box,text,txt,block=w.btn,w.box,w.text,w.txt,w.block
 local list=box(f,22,123,306,357,"panel")
 local pane=box(f,341,123,477,357,"panel")
 local rows,lines={},{}
 local selected,page,part=-1,1,1
 local paint,pending,notice,live
 local title=ns.Theme.FitLine(pane,text(pane,16,15,298,16,"strong"),12)
 local target=text(pane,320,17,141,12,"accent","","RIGHT")
 local hint=block(pane,16,43,445,42,12,"dim")
 local none=block(pane,29,131,419,55,14,"dim","Already matches these settings.")
 none:SetJustifyH("CENTER")
 for i=1,5 do
  local y=87+(i-1)*22
  lines[i]={text(pane,16,y,207,12,"text"),text(pane,224,y,100,12,"dim","","RIGHT"),
   text(pane,331,y,20,11,"faint",">","CENTER"),text(pane,354,y,106,12,"accent","","RIGHT")}
 end
 local count=text(pane,16,206,259,12,"dim")
 local function move(d)part=math.max(1,part+d);paint()end
 local prev=btn(pane,292,197,78,29,"Earlier",function()move(-1)end,"ghost")
 local nextDiff=btn(pane,376,197,85,29,"More",function()move(1)end,"ghost")
 local function start(op)
  pending=ns:PreviewInterface(selected,op)
  notice=nil;part=1;paint()
 end
 local apply=btn(pane,16,238,104,33,"Apply",function()start("Apply")end,"primary")
 local update=btn(pane,127,238,104,33,"Update",function()start("Update")end)
 local delete=btn(pane,238,238,104,33,"Delete",function()start("Delete")end,"ghost")
 local undo=btn(pane,349,238,112,33,"Undo",function()
  notice=ns:UndoInterface() and "Restored your previous layout." or "Settings changed. Undo is no longer available."
  ui.fit();part=1;paint()
 end)
 local confirm=btn(pane,16,238,221,33,"Confirm",function()
  if not pending then return end
  local ok,msg=ns:CommitInterface(pending)
  if ok and pending.op=="Delete" then selected=-1;page=1 end
  pending=nil;notice=msg;part=1;ui.fit();paint()
 end,"primary")
 local cancel=btn(pane,245,238,216,33,"Cancel",function()pending=nil;notice=nil;paint()end)
 local note=block(pane,16,286,445,64,12,"dim")
 local heading=text(list,14,13,194,11,"label","Profiles")
 local index=text(list,206,13,84,11,"dim","","RIGHT")
 for i=1,6 do
  local r=btn(list,11,36+(i-1)*31,284,29,"",function(b)
   if not b.id or pending then return end
   selected=b.id;part=1;notice=nil;paint()
  end,"ghost")
  r.title=text(r,9,7,204,13,"text")
  ns.Theme.FitRow(r,true,r.title)
  r.origin=text(r,218,8,56,11,"dim","","RIGHT")
  rows[i]=r
 end
 local function flip(d)
  if pending then return end
  local first=ns:InterfaceProfiles()[(page+d-1)*6+1]
  if not first then return end
  selected=first.id;page=page+d;part=1;notice=nil;paint()
 end
 local back=btn(list,13,226,135,29,"Prev",function()flip(-1)end)
 local more=btn(list,156,226,137,29,"Next",function()flip(1)end)
 text(list,14,268,277,11,"label","Save current settings as")
 local input=ns.Theme.Field(list,187,35);input:SetPoint("TOPLEFT",13,-299);input:SetMaxLetters(32)
 local function save()
  if pending then return end
  local id,msg=ns:SaveInterfaceProfile(input:GetText())
  if id then
   selected=id;input:SetText("");input:ClearFocus();part=1
   for i,r in ipairs(ns:InterfaceProfiles()) do if r.id==id then page=math.ceil(i/6) end end
  end
  notice=msg;paint()
 end
 input:SetScript("OnEnterPressed",save)
 local add=btn(list,207,299,86,35,"Save",save)
 local function hide()input:ClearFocus();pending=nil;notice=nil end
 paint=function()
  local items=ns:InterfaceProfiles()
  local pages=math.ceil(#items/6);page=math.max(1,math.min(page,pages))
  local p=pending or ns:PreviewInterface(selected)
  if not p then selected=-1;page=1;p=ns:PreviewInterface(selected) end
  live=p.current
  local busy=pending~=nil
  txt(heading,fmt("Profiles    %d / 12 saved",#items-4))
  txt(index,page.." / "..pages)
  for i,b in ipairs(rows) do
   local r=items[(page-1)*6+i]
   b:SetShown(r~=nil);b.id=r and r.id
   if r then
    txt(b.title,r.name);txt(b.origin,r.template and "Built-in" or "Saved")
    b:SetSelected(r.id==selected);b:SetEnabled(not busy)
   end
  end
  back:SetEnabled(page>1 and not busy);more:SetEnabled(page<pages and not busy)
  add:SetEnabled(not busy);input:SetShown(not busy)
  if busy then input:ClearFocus() end
  local n=#p.changes
  local parts=math.max(1,math.ceil(n/5));part=math.min(part,parts)
  txt(title,p.name);txt(target,scope().." settings")
  local deleting=p.op=="Delete"
  txt(hint,deleting and "Remove this saved profile for all characters? Your current settings will stay in place." or
   p.op=="Update" and "Replace the saved profile for all characters. Saved values are on the left, current settings on the right." or
   "Current values are on the left. Applying this profile changes only the listed settings in the active scope.")
  none:SetShown(n==0 and not deleting)
  for i,row in ipairs(lines) do
   local change=p.changes[(part-1)*5+i]
   for _,t in ipairs(row) do t:SetShown(change~=nil and not deleting) end
   if change then txt(row[1],change.title);txt(row[2],change.from);txt(row[4],change.to) end
  end
  txt(count,deleting and "This deletion cannot be undone." or fmt("%d changes    /    Page %d of %d",n,part,parts))
  prev:SetShown(parts>1 and not deleting);nextDiff:SetShown(parts>1 and not deleting)
  prev:SetEnabled(part>1);nextDiff:SetEnabled(part<parts)
  for _,v in ipairs({apply,update,delete,undo}) do v:SetShown(not busy) end
  apply:SetEnabled(n>0);update:SetEnabled(selected>0 and n>0);delete:SetEnabled(selected>0)
  undo:SetEnabled(ns:CanUndoInterface())
  confirm:SetShown(busy);cancel:SetShown(busy)
  label(confirm,"Confirm "..p.op:lower())
  txt(note,notice or (busy and "Confirm within 20 seconds or cancel to keep everything as it is." or
   "Profiles are available across characters. Sharing, recording, prices, routes, tracked resources and farm history stay separate."))
 end
 return {open=paint,hide=hide,wheel=function(d)
  if not pending then flip(d>0 and -1 or 1) else move(d>0 and -1 or 1) end
 end,tick=function()
  if pending and GetTime()>pending.expires then
   pending=nil;notice="Confirmation expired. Nothing changed.";paint()
  elseif not pending and not ns:InterfaceMatches(live) then notice=nil;paint()
  elseif not pending and undo:IsEnabled() and not ns:CanUndoInterface() then undo:SetEnabled(false) end
 end}
end

local function sharing(s)
 local enabled={}
 for _,v in ipairs({{"shareParty","party"},{"shareGuild","guild"},{"network","realm"}}) do
  if s[v[1]]==true then enabled[#enabled+1]=v[2] end
 end
 return "Send to "..(#enabled>0 and table.concat(enabled,", ") or "nobody")..
  "    /    Receive "..(s.acceptShared==true and "on" or "off").."    /    Record "..(s.record==true and "on" or "off")
end

function ns:MakeSettingsView(f,ui,w)
 local btn,box,text,txt,block=w.btn,w.box,w.text,w.txt,w.block
 local title=text(f,22,66,201,11,"accent")
 text(f,21,84,195,23,"title","Settings")
 local pages,tabs={},{}
 local current,tab,show,swap,active,untilTime,summary,other
 for i,k in ipairs({"Basics","Interface","Maps","Alerts","Profiles","Performance"}) do
  local key=k
  tabs[k]=btn(f,158+(i-1)*90,74,86,35,k,function()show(key)end,"ghost")
 end
 btn(f,699,74,119,35,"Advanced",function()ns.libraryReturn="Settings";ns:OpenSpotterLibrary("settings")end)
 local footer=box(f,22,491,796,53,"inset")
 local now=text(footer,16,10,392,13,"strong")
 local desc=text(footer,16,29,392,11,"dim")
 local previous="Interface"
 local check=btn(footer,416,10,143,33,"Check install",function()show("Install")end)
 local switch=btn(footer,571,10,209,33,"",function()swap()end)
 local dialog=box(f,22,123,796,357,"panel");dialog:Hide()
 local question=text(dialog,32,32,735,21,"strong")
 block(dialog,32,77,715,65,14,"dim","New character settings copy this account. Older character settings keep their own permissions. Missing permissions stay off. Both setups remain saved.")
 text(dialog,32,156,209,12,"label","Current permissions")
 local old=text(dialog,32,177,727,14,"text")
 text(dialog,32,209,209,12,"label","After switching")
 local new=text(dialog,32,230,727,14,"accent")
 local function hide()
  if current then
   if current.hide then current.hide() end
   current.frame:Hide();current=nil
  end
  dialog:Hide();untilTime=nil;switch:SetEnabled(true)
 end
 btn(dialog,32,288,207,39,"Confirm switch",function()
  local valid=untilTime and GetTime()<=untilTime and active==ns.db.settings and other==ns:OtherSettings()
    and summary==sharing(active)..sharing(other)
  if valid then ns:UseCharacterSettings(not ns:UsesCharacterSettings()) end
  ui.fit();show(tab)
  if not valid then txt(desc,"Switch canceled. Check permissions and try again.") end
 end,"primary")
 btn(dialog,248,288,129,39,"Cancel",function()show(tab)end)
 swap=function()
  hide();active=ns.db.settings;other=ns:OtherSettings()
  summary=sharing(active)..sharing(other);untilTime=GetTime()+20
  txt(question,ns:UsesCharacterSettings() and "Use account settings?" or "Use character settings?")
  txt(old,sharing(active));txt(new,sharing(other))
  switch:SetEnabled(false);dialog:Show()
 end
 show=function(k)
  hide()
  if (k=="Install" or k=="Compatibility") and ns.InstallView then
   if tab and tab~="Install" then previous=tab end
   tab="Install"
  else
   tab=(k=="Field" or k=="Notices" or k=="Sight" and ns.SightView) and k or tabs[k] and k or (tab=="Install" and previous or tab) or "Interface"
  end
  check:SetSelected(tab=="Install")
  if not pages[tab] then
   local page=box(f,0,0,840,562)
   pages[tab]=tab=="Notices" and notifications(page,ui,w) or tab=="Sight" and ns:SightView(page,ui,w) or tab=="Install" and ns:InstallView(page,ui,w,function()show(previous)end) or tab=="Performance" and ns:PerformanceView(page,ui,w) or tab=="Profiles" and profiles(page,ui,w) or controls(page,ui,w,tab)
   pages[tab].frame=page
  end
  for id,b in pairs(tabs) do b:SetSelected(tab==id) end
  active=ns.db.settings
  txt(title,scope().."   /   Preferences")
  txt(now,ns:UsesCharacterSettings() and "Only this character" or "Shared account settings")
  txt(desc,ns:UsesCharacterSettings() and "Changes stay with this character. Named profiles are shared." or
   "Changes affect all characters using account settings.")
  label(switch,ns:UsesCharacterSettings() and "Use account settings" or "Use character settings")
  current=pages[tab];current.frame:Show();current.open(k)
 end
 local function tick()
  if active~=ns.db.settings then ui.fit();return show(tab) end
  if untilTime and GetTime()>untilTime then
   show(tab);txt(desc,"Switch expired. Your active settings are unchanged.");return
  end
  if current and current.tick then current.tick() end
 end
 return {open=show,hide=hide,tick=tick,wheel=function(d)if current and current.wheel then current.wheel(d) end end,
  resize=function()if current and tab=="Interface" then current.open() end end}
end
