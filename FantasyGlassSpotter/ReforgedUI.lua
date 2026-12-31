-- Reforged uses the dashboard's existing shell, theme and one-second tick.
-- Advanced pages keep their own selections, filters and command handlers.
local _,ns=...
local fmt=string.format
local clock=ns.RunTime
local function txt(t,s)
 s=s or ""
 if t.lastText~=s then t:SetText(s);t.lastText=s end
end
local function name(id) return ns:ItemName(id) or ("Item "..id) end
local function zone(m) return m and ns.GetMapName(m) or "Unknown zone" end
local function box(parent,x,y,w,h,kind)
 local f=CreateFrame("Frame",nil,parent)
 f:SetPoint("TOPLEFT",x,-y);f:SetSize(w,h)
 if kind then ns.Theme.Glass(f,kind) end
 return f
end
local function text(parent,x,y,w,size,role,initial,align)
 local t=ns.Theme.Text(parent,size,role)
 t:SetPoint("TOPLEFT",x,-y);t:SetWidth(w);t:SetJustifyH(align or "LEFT")
 t:SetWordWrap(false);txt(t,initial)
 return t
end
local function block(parent,x,y,w,h,size,role,initial)
 local t=text(parent,x,y,w,size,role,initial)
 t:SetHeight(h);t:SetJustifyV("TOP");t:SetWordWrap(true)
 return t
end
local function btn(parent,x,y,w,h,title,fn,style,icon)
 local b=ns.Theme.Button(parent,title,w,h,style,icon)
 b:SetPoint("TOPLEFT",x,-y);b:SetScript("OnClick",fn)
 return b
end
local function stripe(parent,x,y,w,h,role,a)
 local t=parent:CreateTexture(nil,"ARTWORK")
 t:SetPoint("TOPLEFT",x,-y);t:SetSize(w,h)
 return ns.Theme.Fill(t,role,a)
end
local function meter(parent,x,y,w)
 stripe(parent,x,y,w,5,"border",.20)
 local fill=stripe(parent,x,y,w,5,"accent",1)
 local last
 return function(n)
  n=math.min(1,n)
  if n==last then return end
  last=n;fill:SetShown(n>0)
  if n>0 then fill:SetWidth(math.max(1,w*n)) end
 end
end
local function goalsPane(f)
 local heading=text(f,16,14,167,11,"label","Shopping list")
 local total=text(f,181,13,115,12,"accent","","RIGHT")
 local none=block(f,16,65,278,95,14,"dim")
 local rows={}
 for i=1,5 do
  local y=43+(i-1)*34
  local row=box(f,16,y,280,33)
  rows[i]={root=row,label=ns.Theme.FitLine(row,text(row,0,0,153,13,"medium"),11),amount=text(row,154,0,126,12,"num","","RIGHT"),
   set=meter(row,0,20,280)}
 end
 return function(goals,empty,title)
  local done=0
  for i,row in ipairs(rows) do
   local g=goals[i]
   row.root:SetShown(g~=nil)
   if g then
    if g.have>=g.qty then done=done+1 end
    txt(row.label,name(g.id));txt(row.amount,g.have.." / "..g.qty);row.set(g.have/g.qty)
   end
  end
  txt(heading,title or "Shopping list")
  txt(none,#goals==0 and empty or "")
  txt(total,#goals==0 and "" or done==#goals and "Complete" or fmt("%d / %d ready",done,#goals))
 end
end
local function pageHeader(f)
 return ns.Theme.FitLine(f,text(f,22,67,475,11,"accent"),10),ns.Theme.FitLine(f,text(f,21,86,465,23,"title"),16)
end
local function makeFarm(f,ui)
 local eyebrow,title=pageHeader(f)
 local noteUntil,notice=0,nil
 local function notify(msg)
  notice=msg;noteUntil=GetTime()+5
 end
 local function go(page) return function() ui:go(page) end end
 local visibleRoute,visibleStep,visibleSerial,visibleSession,wasPaused,visibleCheckpoint
 local function stale(message)
  notify(message)
  return ui.home:tick()
 end
 local homeButton=btn(f,507,52,85,22,"Home",go("Home"),"ghost")
 local learnButton=btn(f,599,52,90,22,"Tutorial",function()ui:go("Home","tour")end,"ghost")
 if ns.FarmHelp then
  ns:FarmHelp(homeButton,"Farming goals","Browse material suggestions, compare recorded returns or reopen a favorite.")
  ns:FarmHelp(learnButton,"Practice safely","Learn to choose a goal, preview a circuit and finish a session. Your current run stays active.")
 end
 local mode=btn(f,696,52,122,22,"Simple view",function()
  ns:SetSimpleView(not ns:SimpleView())
  notify(ns:SimpleView() and "Simple view on. Choose Full view to restore all controls." or "Full view on.")
  ui.home:tick()
 end,"ghost")
 local tracker=btn(f,507,77,91,31,"Tracker",function(b)
  local p=ns:FarmProfile();p.compact=not p.compact
  b:SetSelected(p.compact);ns:RefreshFarmTracker()
 end,nil,"eye")
 local pause=btn(f,605,77,92,31,"Pause",function()
  if ns.route~=visibleRoute or (ns.route and ns.route.paused~=wasPaused) then
   return stale("Route status changed. Check the current route before continuing.")
  end
  if not ns.route then return ui:go("Routes") end
  if ns.route.paused then ns:ResumeFarmRoute() else ns:PauseFarmRoute() end
  ui.home:tick()
 end)
 local session=btn(f,704,77,114,31,"Start session",function(b)
  if ns.farmSession~=visibleSession or (not visibleSession and ns:FarmProfile().coach.checkpoint~=visibleCheckpoint) then
   return stale("Session changed. Check the current run before continuing.")
  end
  if ns.farmSession then ns:FarmCommand("stop");return ui:go("Summary") end
  if b:GetText()=="Save route" then
   return ui:go("Routes")
  end
  if ns:FarmProfile().coach.checkpoint then
   local ok,msg=ns:CoachResume();if not ok then notify(msg) end
  else ns:FarmCommand("start") end
  ui.home:tick()
 end)
 if ns.FarmHelp then
  ns:FarmHelp(session,"Session timer",function()
   if session:GetText()=="Save route" then return "Save a reusable copy of this circuit." end
   return ns.farmSession and "Stop tracking time and personal loot, then open Review. Your route stays available." or "Start or resume tracking personal loot. A route is optional."
  end)
  ns:FarmHelp(pause,"Route controls","Pause or resume directions. The loot timer keeps running. Without a route, browse saved circuits.")
 end
 local mapCard=box(f,22,120,469,312,"inset")
 local render=ns:RunMap(mapCard,2,2,465,224)
 local focused=false
 local coords=ns.Theme.FitLine(nil,text(mapCard,14,237,193,14,"strong"),11)
 local distance=text(mapCard,210,237,130,14,"num-money",nil,"RIGHT")
 local legend=ns.Theme.FitLine(nil,text(mapCard,14,274,241,11,"dim"),10)
 local focus=btn(mapCard,354,232,101,28,"Focus",function()
  focused=not focused;ui.home:tick()
 end,nil,"search")
 local lap=btn(mapCard,258,268,92,30,"Lap details",function()ui:tool("Splits")end)
 local step=btn(mapCard,356,268,99,30,"Next stop",function()
  local r=ns.route
  if not r or r~=visibleRoute or r.idx~=visibleStep or visibleSerial~=r.lapSerial then
   notify("The route changed. Check the new destination before advancing.")
  elseif ns.lapClock then
   notify("Timing a lap. Use Lap details to stop timing before advancing manually.")
  elseif not (r.paused or ns.routeEditing) and #r.stops>1 then
   ns:RouteStep(1)
  end
  ui.home:tick()
 end)
 local function explain(b,title,detail)
  b:HookScript("OnEnter",function(w)
   if not GameTooltip then return end
   GameTooltip:SetOwner(w,"ANCHOR_TOP");GameTooltip:SetText(title)
   GameTooltip:AddLine(detail,.76,.88,.82,true);GameTooltip:Show()
  end)
  b:HookScript("OnLeave",function(w)
   if GameTooltip and (not GameTooltip.IsOwned or GameTooltip:IsOwned(w)) then GameTooltip:Hide() end
  end)
 end
 explain(focus,"Focus the route","Show this stop and up to two more. Blue dots point straight to the destination. Distance is in yards and ignores terrain.")
 explain(tracker,"Session tracker","Show or hide personal session details. Route controls stay available. Choose Fold on the tracker to shrink it.")
 explain(step,"Advance manually","Move to the next available stop. This does not record a visit or count loot. Automatic arrival still works when enabled.")
 local empty=box(mapCard,0,0,469,312)
 local icon=ns.Theme.Icon(empty,"route",38,"accent");icon:SetPoint("TOP",0,-43)
 local startTitle=text(empty,15,99,439,20,"title","Your next circuit","CENTER")
 local startHint=text(empty,15,136,439,13,"dim","Set a target or choose a route to see it here.","CENTER")
 local savedRuns=btn(empty,71,234,154,36,"Saved routes",go("Plan"))
 local browseNodes=btn(empty,236,234,162,36,"Browse gathering",function()ns.libraryReturn="Farm";ns:OpenGatherBook()end)
 local begin=btn(empty,132,188,205,39,"Choose a material",go("Quick"),"primary")
 local chart=box(empty,16,14,437,204)
 text(chart,4,0,234,11,"label","Items looted per minute")
 local window=text(chart,239,0,192,12,"accent",nil,"RIGHT")
 local bars={}
 for i=1,3 do stripe(chart,3,168-i*34,430,1,"border",.10) end
 stripe(chart,398,26,36,142,"btn",.055)
 local history=text(chart,4,26,322,11,"dim")
 text(chart,390,13,50,10,"money","Now","CENTER")
 for i=1,12 do
  local left=6+(i-1)*36
  local t=chart:CreateTexture(nil,"ARTWORK");t:SetPoint("BOTTOMLEFT",left,36);t:SetSize(28,1)
  ns.Theme.Fill(t,i==12 and "money" or "accent",i==12 and 1 or .78)
  bars[i]={bar=t,count=text(chart,left-4,176,36,11,"num",nil,"CENTER")}
 end
 stripe(chart,3,168,430,1,"border",.4)
 local chartHint=text(chart,0,85,437,13,"dim","Your confirmed drops will appear here.","CENTER")
 local lastSession,lastMinute,lastRevision,lastRecord
 local function free(s)
  local minute=s and math.floor(math.max(0,GetTime()-s.start)/60)
  local recording=ns.db.settings.record
  if lastRecord~=nil and s==lastSession and minute==lastMinute and recording==lastRecord and
    (not s or lastRevision==s.lootRevision) then return end
  lastSession,lastMinute,lastRecord,lastRevision=s,minute,recording,s and s.lootRevision
  chart:SetShown(s~=nil)
  icon:SetShown(not s);startTitle:SetShown(not s);startHint:SetShown(not s)
  if not s then return end
  local samples=ns:RunChart(s)
  local peak,units=0,0
  for _,v in ipairs(samples) do peak=math.max(peak,v);units=units+v end
  txt(window,not recording and "Recording off" or fmt("%d items  /  Peak %d",units,peak))
  txt(history,not recording and "Minute history paused" or #samples>1 and
   fmt("Last %d minutes including this one",#samples) or "First minute")
  chartHint:SetShown(peak==0)
  txt(chartHint,not ns.db.settings.record and "Enable recording for minute history." or "Your confirmed drops will appear here.")
  for i,row in ipairs(bars) do
   local n=samples[i-12+#samples]
   row.bar:SetShown(n~=nil and n>0)
   if n and n>0 then row.bar:SetHeight(math.max(2,116*n/peak)) end
   txt(row.count,n and tostring(n) or "")
  end
 end

 -- Space for five targets regardless of the number of active session tools.
 local card=box(f,506,120,312,312,"panel")
 local goalTitle=text(card,15,15,147,11,"label","Shopping list")
 local total=text(card,166,14,130,12,"accent",nil,"RIGHT")
 local rows={}
 for i=1,5 do
  local row=box(card,16,38+(i-1)*27,280,26)
  rows[i]={f=row,label=ns.Theme.FitLine(row,text(row,0,0,163,12,"medium"),10),
   units=text(row,165,0,115,12,"num",nil,"RIGHT"),set=meter(row,0,16,280)}
 end
 local progress=block(card,16,56,280,51,14,"dim")
 local manage=btn(card,16,113,155,31,"Quick plan",go("Quick"))
 local pace=ns.Theme.FitLine(card,text(card,16,175,280,12,"accent"),10)
 stripe(card,16,197,280,1,"border",.24)
 local timeLabel=text(card,16,206,91,11,"label")
 local timeValue=ns.Theme.FitLine(card,text(card,16,222,94,17,"num"),12)
 local valueLabel=text(card,113,206,90,11,"label","Auction est.")
 local value=ns.Theme.FitLine(card,text(card,113,222,89,17,"num"),12)
 local rateLabel=text(card,208,206,90,11,"label","Gold / hr")
 local rate=ns.Theme.FitLine(card,text(card,208,222,91,17,"num-money"),12)
 local price=ns.Theme.FitLine(card,text(card,16,246,284,11,"dim"),10)
 local edit=btn(card,15,270,134,30,"Edit targets",function()
  local c=ns:FarmProfile().coach
  if ns.farmSession and c.key then ui:tool("Pace") else ui:go("Plan") end
 end)
 local loot=btn(card,157,270,139,30,"Live loot",function()
  ui:tool(ns.farmSession and "LiveLoot" or "Prices")
 end)
 local report=btn(card,16,97,280,34,"Session report",function()ui:go("Summary","report")end,"ghost")
 if ns.FarmHelp then ns:FarmHelp(report,"Farming efficiency","Compare target pace with saved runs, check records and explore other spots.") end
 local function displayGoals(s,goals,done,m)
  report:SetShown(s~=nil and #goals==1 and ns.MakeSessionReport~=nil)
  local n=#goals
  txt(goalTitle,n==0 and "Farming targets" or "Shopping list")
  txt(total,n==0 and "" or done==n and "Complete" or fmt("%d / %d ready",done,n))
  manage:SetShown(n==0);progress:SetShown(n==0)
  if n==0 then
   txt(progress,s and "Tracking personal loot and kills. Add a material to follow its progress." or "Choose a material to get a route and start tracking your loot.")
  end
  for i,row in ipairs(rows) do
   local g=goals[i]
   row.f:SetShown(g~=nil)
   if g then
    txt(row.label,(m.focus==i and ">  " or "")..name(g.id))
    txt(row.units,g.have.." / "..g.qty);row.set(g.have/g.qty)
   end
  end
  edit:SetShown(n~=0)
  txt(edit,s and ns:FarmProfile().coach.key and "Target pace" or "Edit targets")
  txt(loot,s and "Live loot" or "Prices")
  local detail=m.eta and (m.etaText.."   /   "..fmt("%.1f per hour",m.targetRate)..(n>1 and "  /  "..m.item or "")) or nil
  txt(pace,m.zoneHint or detail or (m.focus and m.gap and m.hint.."   /   "..m.item or m.hint))
 end

 local mapControls={coords,distance,legend,focus}
 local call=box(f,22,445,796,99,"panel")
 stripe(call,2,11,3,77,"accent",.9)
 local adviceLabel=text(call,18,11,480,11,"accent","FIELD ADVICE")
 local adviceTitle=ns.Theme.FitLine(call,text(call,18,28,571,19,"strong"),14)
 local reason=block(call,18,54,572,38,13,"dim")
 local shown
 local actionButton
 local function act()
  local a=shown
  if not a then return end
  if ns.route~=visibleRoute or ns.farmSession~=visibleSession then
   return stale("Farm changed. Review the current advice.")
  end
  local fresh=ns:FieldAdvice(ns:RunTargets(ns.farmSession))
  if fresh.action~=a.action or fresh.key~=a.key then return ui.home:tick() end
  if actionButton and actionButton:GetText()=="Browse library" then
   ns.libraryReturn="Farm";return ns:OpenSpotterLibrary()
  end
  local k=a.action
  if k=="compare" then return ui:go("Plan","compare")
  elseif k=="Plan" and a.key=="plan" then return ui:go("Quick")
  elseif k=="continue" then local ok,msg=ns:CoachResume();if not ok then notify(msg) end
  elseif k=="resume" then ns:ResumeFarmRoute()
  elseif k=="start" then ns:FarmCommand("start")
  elseif k=="time" then local _,msg=ns:StartLapClock();notify(msg)
  elseif k=="travel" then return ui:tool("Travel")
  elseif k=="samples" then return ui:tool("Samples")
  elseif k=="rejoin" then ns:RejoinFarmRoute()
  elseif k=="Coach" then return ui:go("Plan","sources")
  elseif k=="menu" then return ns:RouteMenu()
  elseif k=="settings" then ns.libraryReturn="Farm";return ns:OpenSpotterLibrary("settings")
  elseif k=="laps" then return ui:tool("Splits")
  else return ui:go(k=="Review" and "Summary" or k) end
  ui.home:tick()
 end
 local action=btn(call,604,18,175,33,"",act,"primary")
 actionButton=action
 local shownUndo
 local extra=btn(call,604,57,175,28,"Route options",function()
  local s=ns.farmSession
  local undo=s and s.yieldUndo
  if undo and GetTime()-undo.at>60 then undo=nil end
  if s~=visibleSession or ns.route~=visibleRoute or undo~=shownUndo then
   return stale("Route options changed. Check the current action before continuing.")
  end
  if undo then
   local ok,msg=ns:UndoYieldSwitch()
   if ok then ns.farmSession.fieldQuiet=GetTime()+600 end
   notify(msg);ui.home:tick()
  elseif ns.route then return ns:RouteMenu()
  else return ui:go("Routes") end
 end,"ghost")
 return function(msg)
  if msg then notify(msg) end
  local s,r,p=ns.farmSession,ns.route,ns:FarmProfile()
  local route=r or ns.db.farmResume
  local q=s and ns:FarmSummary(s,true)
  local goals,done,left=ns:RunTargets(s)
  local dest=route and ns:FarmDestination(route,ns.PlayerMapPos())
  local a=ns:FieldAdvice(goals,done,left,dest)
  local art,zoom=render(route,nil,focused,dest)
  empty:SetShown(not route)
  for _,control in ipairs(mapControls) do
   if control:IsShown()~=(route~=nil) then control:SetShown(route~=nil) end
  end
  if not route then lap:Hide();step:Hide() end
  visibleRoute,visibleStep,visibleSerial=r,r and r.idx,r and r.lapSerial
  visibleSession,wasPaused,visibleCheckpoint=s,r and r.paused,p.coach.checkpoint
  if route then
   txt(eyebrow,fmt("%s    /    LAP %d    /    %s",not r and "SAVED PROGRESS" or r.paused and "PAUSED" or ns.routeEditing and "EDITING" or "ACTIVE ROUTE",
    (route.laps or 0)+1,zone(route.mapID)))
   txt(title,route.label)
   txt(coords,fmt("%d/%d    %s",dest.index,dest.n,dest.pin))
   txt(distance,dest.range)
   txt(legend,not art and (focused and ("Pins only   /   Local view  "..zoom.."x") or "Pins only   /   Gold marks the stop") or route.paused and "Guidance paused" or
    focused and ("Local view  "..zoom.."x    /    Blue is you") or "Gold stop   /   Ring after   /   Blue you")
   txt(focus,focused and "Full map" or "Focus")
   if focus:IsSelected()~=focused then focus:SetSelected(focused) end
   lap:SetShown(r~=nil)
   step:SetShown(r~=nil and #route.stops>1)
   step:SetEnabled(not (route.paused or ns.routeEditing or ns.lapClock))
   txt(lap,ns.lapClock and "Timing" or "Lap details")
  else
   txt(eyebrow,s and "SESSION ACTIVE" or "FARMING DASHBOARD")
   txt(title,s and "Free farming" or "Ready to farm")
   free(s)
  end
  if tracker:IsSelected()~=p.compact then tracker:SetSelected(p.compact) end
  txt(pause,not r and "Routes" or r.paused and "Resume" or "Pause")
  txt(session,s and "Stop session" or p.coach.checkpoint and "Resume run" or a.action=="start" and "Save route" or "Start session")
  session:SetShown(a.key~="checkpoint" or a.action=="continue")
  local m=ns:LiveRun(s,q,goals,done,left)
  displayGoals(s,goals,done,m)
  txt(timeLabel,left and "Time left" or "Elapsed")
  txt(timeValue,m.time)
  txt(rate,m.rate)
  txt(value,m.total)
  txt(price,q and fmt("%d kills  /  %d items  /  %d unpriced  /  After fees",q.kills,m.units,q.unknown) or "Start a session to track loot value.")

  txt(adviceTitle,a.title);txt(reason,GetTime()<noteUntil and notice or a.note)
  txt(action,a.button)
  shownUndo=s and s.yieldUndo and GetTime()-s.yieldUndo.at<=60 and s.yieldUndo or nil
  local simple=ns:SimpleView()
  txt(mode,simple and "Full view" or "Simple view")
  txt(adviceLabel,simple and "NEXT STEP" or "FIELD ADVICE")
  local first=simple and not route and not s and #goals==0 and not visibleCheckpoint
  begin:SetShown(first)
  savedRuns:SetShown(not first)
  browseNodes:SetShown(not simple)
  txt(startTitle,first and "Start your first farm" or "Your next circuit")
  txt(startHint,first and "Pick a material, check the suggested spot and start farming." or "Set a target or choose a route to see it here.")
  manage:SetShown(#goals==0 and not first)
  if first then txt(progress,"Your item count and time will appear here. To farm without a target, choose Start session.") end
  lap:SetShown(r~=nil and (not simple or ns.lapClock~=nil))
  tracker:SetShown(not simple)
  pause:SetShown(not simple or r~=nil)
  extra:SetShown(not simple or shownUndo~=nil or r~=nil)
  loot:SetShown(not simple or s~=nil)
  valueLabel:SetShown(not simple or s~=nil)
  value:SetShown(not simple or s~=nil)
  rateLabel:SetShown(not simple);rate:SetShown(not simple)
  price:SetShown(not simple or s~=nil)
  if simple and s then txt(price,fmt("%d items collected    /    %d kills",m.units,q.kills)) end
  if first then txt(action,"Browse library") end
  txt(extra,shownUndo and "Undo switch" or r and "Route options" or "Manage routes")
  shown=a
 end
end

-- Reuse a single side panel for the selected route, its material breakdown
-- and a two-column comparison. Changing views never arms a route action.
local function planReadout(side,change,saveTrip)
 local tabs={}
 local current
 for i,title in ipairs({"Map","Materials","Side by side"}) do
  local which=i
  tabs[i]=btn(side,13+(i-1)*102,40,97,28,title,function()change(which)end,"ghost")
 end
 local maps=box(side,13,75,301,277)
 local render=ns:RunMap(maps,0,0,301,172)
 local preview=ns:FarmPreview(maps,21,0)
 local blank=box(maps,0,0,301,172,"inset")
 local icon=ns.Theme.Icon(blank,"map",34,"accent");icon:SetPoint("TOP",0,-30)
 local blankText=block(blank,19,84,263,68,13,"dim")
 blankText:SetJustifyH("CENTER")
 local detail=block(maps,1,181,300,95,12,"dim")
 local pair=box(side,13,75,301,277)
 local first=ns.Theme.FitLine(pair,text(pair,2,3,297,13,"strong"),11)
 local second=ns.Theme.FitLine(pair,text(pair,2,22,297,13,"accent"),11)
 local columns={}
 for i=1,8 do
  local line=box(pair,0,46+(i-1)*23,301,23)
  if i%2==1 then stripe(line,0,0,301,23,"border",.09) end
  columns[i]={text(line,5,4,97,12,"dim"),text(line,104,4,89,12,"num","","RIGHT"),text(line,199,4,96,12,"accent","","RIGHT")}
 end
 local compareNote=block(pair,2,236,298,40,12,"dim")
 local list=box(side,13,75,301,277)
 local items={}
 for i=1,5 do
  local t=box(list,0,1+(i-1)*44,301,43)
  items[i]={frame=t,ns.Theme.FitLine(t,text(t,1,2,183,13,"strong"),10),text(t,184,2,115,12,"accent","","RIGHT"),
   text(t,1,21,299,12,"dim")}
  stripe(t,0,39,301,1,"border",.22)
 end
 local itemNote=block(list,1,226,299,50,12,"dim")
 local trip=box(side,13,75,301,277)
 local destination=block(trip,2,8,297,55,15,"strong")
 text(trip,1,74,130,11,"label","Minutes")
 text(trip,146,74,148,11,"label","Cost in copper")
 local minutes=ns.Theme.Field(trip,131,30)
 minutes:SetPoint("TOPLEFT",1,-92);minutes:SetMaxLetters(8)
 local cost=ns.Theme.Field(trip,151,30)
 cost:SetPoint("TOPLEFT",146,-92);cost:SetMaxLetters(10)
 local help=block(trip,2,135,295,82,12,"dim")
 btn(trip,1,230,145,32,"Save trip",function()saveTrip(minutes:GetText(),cost:GetText())end,"primary")
 btn(trip,153,230,144,32,"Cancel",function()change(1)end)
 local function clear()
  minutes:ClearFocus();cost:ClearFocus()
 end
 local function display(view,book,row,peer,pinned)
  clear()
  if not row then view=1 end
  for i,b in ipairs(tabs) do
   b:SetSelected(i==view);b:SetEnabled(row~=nil or i==1)
  end
  maps:SetShown(view==1);list:SetShown(view==2);pair:SetShown(view==3);trip:SetShown(view==4)
  if view==1 then
   local source=book.kind=="sources"
   local r=row and not source and (row.def or row.active and ns.route)
   local art=render(r or nil,row and row.entry)
   if row and source then
    if current~=row then
     current=row
     row.mapArt=preview(row.map,ns:CoachPoints(row)) or false
    end
    art=row.mapArt
   else current=nil;preview(nil) end
   blank:SetShown(not r and not (source and row))
   txt(blankText,row and "No exact saved order for this circuit." or book.kind=="timed" and "A timed comparison needs a local, active circuit." or
    source and "Try a wider filter or check the remaining quantities." or "Select a route or enter a material and choose Find sources.")
   if row then txt(detail,ns:PlanSummary(book,row,art))
   elseif book.kind=="timed" then
    txt(detail,"Save each circuit. Time at least three laps and three minutes at the same speed. Each needed item must drop on at least two laps.")
   elseif source then txt(detail,"Check the plan status on the left. You can change targets or browse the source library.")
   else txt(detail,"Load a saved order or start with an item name, such as Linen Cloth x20. You can enter up to five materials.") end
  elseif view==2 then
   for i,line in ipairs(items) do
    local g=book.goals[i];line.frame:SetShown(g~=nil)
    if g then
     local need,info=ns:PlanMaterial(book,row,i)
     txt(line[1],g.name);txt(line[2],need);txt(line[3],info)
    end
   end
   txt(itemNote,#book.goals==0 and "Use Find sources to set targets for your plan." or
    book.kind=="sources" and (row.nodes and "Nodes show mapped availability. Projections use your own timed results." or
     "Per 100 uses community attempts. Time projections use your own results.") or
    "Rates use your matching timed laps. Travel and buffers are excluded from the rates.")
  elseif view==3 then
   local a,b,c,msg=ns:PlanPair(book,row,peer)
   txt(first,"A   "..row.title.."   /   "..row.intel.zone)
   txt(second,peer and ("B   "..peer.title.."   /   "..peer.intel.zone) or pinned and "B   This choice is pinned" or "B   Choose another result")
   for i,fields in ipairs(columns) do
    txt(fields[1],a[i]);txt(fields[2],tostring(b[i]));txt(fields[3],c and tostring(c[i]) or "--")
   end
   txt(compareNote,(pinned and "B pinned. " or "A selected. ")..msg)
  elseif view==4 then
   local m=row.intel
   txt(destination,zone(book.map).."  to  "..m.zone)
   minutes:SetText(m.travel and fmt("%.4f",m.travel/60) or "")
   cost:SetText(m.cost and tostring(math.floor(m.cost+.5)) or "0")
   txt(help,"This one-way estimate applies to all farms in the destination zone. Use 0 minutes to clear it and restore measured trips. Maximum 180 minutes.")
  end
 end
 return {show=display,clear=function()
  clear();current=nil;render(nil);preview(nil)
 end}
end

-- Preview and filter snapshots only. The original Coach and timed switch
-- engines still re-evaluate their inputs at confirmation.
local function makePlan(f,ui)
 text(f,22,63,120,11,"label","Targets")
 btn(f,139,56,77,24,"Picks",function()ui:go("Picks")end,"ghost")
 text(f,226,63,77,11,"label","Source")
 text(f,310,63,66,11,"label","Minutes")
 local eyebrow=ns.Theme.FitLine(f,text(f,502,63,204,11,"accent"),10)
 btn(f,714,56,104,24,"Quick plan",function()ui:go("Quick")end,"ghost")
 local mode,rows,page,compare,pending,selected,prompt,sources
 local input,minutes,original,sourceState
 local saved,ranked,choose,secondary,replace
 local book,pinned,remembered
 local view,sort,localOnly,complete=1,1,false,false
 local populate,filter,describe,list,display
 local card=box(f,22,126,456,418,"panel")
 local side=box(f,491,126,327,418,"panel")
 local heading=text(card,15,13,203,11,"label")
 local count=text(card,222,13,218,11,"dim","","RIGHT")
 local nameplate=ns.Theme.FitLine(side,text(side,13,10,301,17,"strong"),12)
 local note=block(card,15,319,426,53,12,"dim")
 local empty=box(card,15,83,425,160)
 local whyEmpty=block(card,33,108,390,142,15,"dim")
 whyEmpty:SetJustifyH("CENTER")
 text(empty,0,4,425,18,"title","Plan several materials","CENTER")
 text(empty,0,42,425,13,"dim","For a single item, choose Quick plan above.","CENTER")
 btn(empty,39,89,161,32,"Find drops",function()ui:go("Planner")end)
 btn(empty,214,89,161,32,"Find gathering",function()ns.libraryReturn="Plan";ns:OpenGatherBook()end)
 local bar=box(card,15,275,426,42)
 local cells,links={},{}
 local function identity(row)return row and row.intel.key end
 local function reset()
  pending,replace=nil,nil
  txt(note,prompt)
 end
 local function redraw(which)
  view=which;describe(selected)
 end
 local function updateTrip(duration,cost)
  if not selected or view~=4 or selected.intel.here then return end
  if not duration:match("^%d+%.?%d*$") or not cost:match("^%d+$") then
   return txt(note,"Enter minutes and a whole copper cost. Zero minutes clears the estimate.")
  end
  if original.items~=ns:FarmProfile().coach.items or original.raw~=input:GetText() or
   original.minutes~=minutes:GetText() or original.mode~=mode then
   return txt(note,"The plan changed. Choose Find sources again before editing travel.")
  end
  local ok,msg=ns:SetCoachTrip(selected.intel.map,duration,cost,book.map)
  if ok then
   view=1;populate("sources",identity(selected),true)
  end
  txt(note,msg)
 end
 display=planReadout(side,redraw,updateTrip)
 local order=btn(card,15,36,122,27,"Coach order",function()
  sort=sort%3+1;filter()
 end)
 local nearby=btn(card,143,36,106,27,"Local only",function()
  localOnly=not localOnly;filter()
 end)
 local full=btn(card,255,36,114,27,"Full list",function()
  complete=not complete;filter()
 end)
 local clearFilters=btn(card,375,36,66,27,"Reset",function()
  sort,localOnly,complete=1,false,false;filter()
 end)
 local timing=text(card,16,43,423,13,"accent")
 local tools=btn(bar,0,5,120,30,"Manage routes",function()
  if sources then return ui:tool("Compare") end
  if compare then return ui:tool("Switch") end
  ui:go("Routes")
 end)
 local more=btn(bar,125,5,75,30,"Trip",function()
  if compare then return ui:tool("Forecast") end
  if sources then return redraw(4) end
  ui:tool("Travel")
 end)
 local pin=btn(bar,205,5,59,30,"Pin",function()
  if not selected then return end
  if pinned==selected then pinned=nil;redraw(1);return end
  pinned=selected;view=3
  for i,r in ipairs(rows) do
   if r~=pinned then return list(math.ceil(i/4),i) end
  end
  redraw(3)
 end)
 local prev=btn(bar,270,5,74,30,"Previous",function()list(page-1)end)
 local nextPage=btn(bar,350,5,76,30,"More",function()list(page+1)end)
 for i=1,3 do
  links[i]=btn(card,15+(i-1)*144,376,138,28,"",function(b)
   if b.destination=="refresh" then
    if sources and (input:GetText()~=original.raw or minutes:GetText()~=original.minutes or mode~=original.mode or
     original.items~=ns:FarmProfile().coach.items) then
     return txt(note,"Targets edited. Choose Find sources to apply this draft.")
    end
    view=1
    return populate(sources and "sources" or compare,identity(selected),true)
   end
   return ui:tool(b.destination)
  end,"ghost")
 end
 local shortcuts={
  saved={{"Route settings","Circuit"},{"Lap yield","Yield"},{"Refresh","refresh"}},
  sources={{"Zone plan","Zones"},{"Split a run","Split"},{"Refresh","refresh"}},
  timed={{"Lap yield","Yield"},{"Switch results","Results"},{"Samples","Samples"}}
 }
 local function peer(row)
  if pinned and pinned~=row then return pinned end
  if pinned then return end
  if book.active and book.active~=row then return book.active end
  for _,r in ipairs(rows) do if r~=row then return r end end
 end
 describe=function(row)
  reset()
  if selected~=row and view==4 then view=1 end
  if not row then view=1 end
  selected=row
  for _,cell in ipairs(cells) do
   cell.button:SetSelected(row~=nil and cell.row==row)
   if cell.row then
    local a,b,c=ns:PlanRow(book,cell.row)
    txt(cell.title,(cell.row==pinned and "B   " or "")..a)
    txt(cell.sub,b);txt(cell.metric,c)
   end
  end
  txt(pin,row and pinned==row and "Unpin" or "Pin")
  pin:SetEnabled(row~=nil and (#book.rows>1 or pinned~=nil))
  more:SetEnabled(not sources or row and book.map~=nil and not row.intel.here or false)
  txt(nameplate,row and row.title or "Route preview")
  display.show(view,book,row,row and peer(row),pinned~=nil)
  txt(choose,not row and (#book.rows>0 and "Reset filters" or compare and "Lap timer" or "Open planner") or row.active and "Keep route" or
   sources and "Use source" or compare and (row.eligible and "Preview switch" or "See evidence") or "Load route")
  choose:SetEnabled(view~=4)
  txt(secondary,compare and "Refresh" or "Back to Farm")
  if view==3 then
   txt(note,(pinned and "B stays pinned. Select a row for A." or "Pin a choice to keep it in B.")..(sources and " Net targets uses the expected sale value of needed items minus known trip costs." or " Finish includes travel. A dash means there is insufficient evidence."))
  elseif view==4 then
   txt(note,"Saving updates the travel estimate for this direction only. It leaves the active route and session in place.")
  elseif sources and row and not row.intel.full then
   txt(note,"This source covers part of the list. Materials shows gaps. Zone plan combines sources across zones.")
  end
 end
 list=function(newPage,at)
  local pages=math.max(1,math.ceil(#rows/4))
  page=math.max(1,math.min(pages,newPage))
  local unit=sources and "source" or "route"
  local size=#rows<#book.rows and (#rows.."/"..#book.rows) or tostring(#rows)
  txt(count,fmt("%s %s    /    %d of %d",size,#book.rows==1 and unit or unit.."s",page,pages))
  for i,cell in ipairs(cells) do
   cell.row=rows[(page-1)*4+i];cell.button:SetShown(cell.row~=nil)
  end
  prev:SetEnabled(page>1);nextPage:SetEnabled(page<pages)
  empty:SetShown(#book.rows==0 and book.kind=="saved")
  txt(whyEmpty,#rows==0 and (#book.rows>0 and "No matches with these filters. Choose Reset to see all results." or
   (compare or sources) and prompt or "") or "")
  describe(rows[at or (page-1)*4+1])
 end
 for i=1,4 do
  local cell={}
  cell.button=btn(card,10,70+(i-1)*51,436,48,"",function()describe(cell.row)end,"ghost")
  cell.title=text(cell.button,10,4,305,14,"strong")
  cell.metric=text(cell.button,316,5,110,14,"num-money","","RIGHT")
  cell.sub=text(cell.button,10,26,415,12,"dim")
  ns.Theme.FitRow(cell.button,true,cell.title,cell.sub,cell.metric)
  cells[i]=cell
 end
 filter=function(restore)
  if view==4 then view=1 end
  rows=ns:PlanFilter(book,sort,localOnly,complete)
  txt(order,sort==1 and (sources and "Coach order" or "Name order") or sort==2 and "Shortest trip" or "Fastest finish")
  order:SetSelected(sort~=1);nearby:SetSelected(localOnly);full:SetSelected(complete)
  txt(full,sources and "Full list" or "Timed only")
  for _,b in ipairs({order,nearby,full,clearFilters}) do b:SetShown(not compare) end
  clearFilters:SetEnabled(sort~=1 or localOnly or complete)
  timing:SetShown(compare)
  if compare then
   local ctx=rows[1] and rows[1].ctx
   txt(timing,ctx and ("Stay "..clock(ctx.stay).."    /    Budget "..clock(ctx.left).."    /    Minimum saving "..clock(ctx.minimum)) or "Compare two saved, timed circuits")
  end
  local at=1
  for i,r in ipairs(rows) do
   if restore and identity(r)==restore or not restore and compare and r.eligible then at=i;break end
  end
  list(math.ceil(at/4),at)
 end
 populate=function(which,restore,keep,reference)
  local previous=reference or keep and identity(pinned)
  pinned=nil
  if not keep then view,sort,localOnly,complete=1,1,false,false end
  sources=which=="sources";compare=which==true
  local kind=sources and "sources" or compare and "timed" or "saved"
  saved:SetSelected(kind=="saved");ranked:SetSelected(compare)
  for i,v in ipairs(shortcuts[kind]) do txt(links[i],v[1]);links[i].destination=v[2] end
  txt(more,compare and "Forecast" or sources and "Trip" or "Travel")
  txt(tools,compare and "All evidence" or sources and "Advanced coach" or "Manage routes")
  txt(heading,compare and "Time to targets" or sources and "Matching sources" or "Saved circuits")
  txt(eyebrow,compare and "TIMED CIRCUITS    /    INCLUDES TRAVEL" or sources and "MATERIALS    /    SOURCE PREVIEW" or "SAVED ROUTES    /    MATERIAL TARGETS")
  local s=ns.farmSession
  sourceState=nil
  original={raw=input:GetText(),minutes=minutes:GetText(),mode=mode,session=s,loot=s and s.lootRevision,
    items=ns:FarmProfile().coach.items,route=ns.route,serial=ns.route and ns.route.lapSerial}
  if sources then
   rows,sourceState,prompt=ns:CoachCompare()
   if #rows>0 then
    txt(eyebrow,"SOURCE PREVIEW    /    "..clock(sourceState.left).." LEFT")
    prompt=prompt..". Pin a choice to compare. Trip sets travel to another zone."
   end
  elseif compare then
   rows,prompt=ns:YieldSwitchRows()
   for _,row in ipairs(rows) do
    row.active=row.q.active
    row.title=row.active and "Stay on this circuit" or row.name or row.q.label
   end
   if rows[2] and rows[2].eligible then prompt="Finish includes travel and enabled buffers. Side by side compares against staying."
   elseif #rows==0 then prompt=prompt.."   Open All evidence for timing requirements." end
  else
   rows={}
   for key,d in pairs(ns.db.savedRoutes or {}) do
    if type(key)=="string" and type(d)=="table" and ns.ValidID(d.mapID) and ns.ValidRouteStops(d.stops) then
     rows[#rows+1]={title=key:gsub("|","||"),name=key,def=d}
    end
   end
   table.sort(rows,function(a,b)return a.name<b.name end)
   prompt=#rows>0 and "Select a route to preview it. Pin a choice for a side-by-side comparison. Loading preserves the saved order." or
    "Try Linen Cloth x20, Wool Cloth x10. Select Loot, then Find sources. For herbs or ore choose Gather."
  end
  book=ns:PlanBook(kind,rows,sourceState)
  if book.resumable and sources then prompt="Fresh plan preview. Resume your saved run from Farm to include earlier progress." end
  if previous then
   for _,r in ipairs(rows) do if identity(r)==previous then pinned=r;break end end
  end
  filter(restore)
 end

 saved=btn(f,502,83,138,31,"Saved routes",function()populate(false)end)
 ranked=btn(f,649,83,169,31,"Compare routes",function()populate(true)end,nil,"chart")
 local function commit()
  local row=selected
  if not row then
   if #book.rows>0 then sort,localOnly,complete=1,false,false;return filter() end
   if compare then return ui:tool("Splits") end
   return ui:go(mode=="Gather" and "Gather" or "Planner")
  end
  if sources and (input:GetText()~=original.raw or minutes:GetText()~=original.minutes or mode~=original.mode
    or original.items~=ns:FarmProfile().coach.items or original.session~=ns.farmSession or
    book.record~=ns.db.settings.record or book.speed~=ns.FarmSpeed(ns:FarmProfile()) or book.cost~=ns:FarmProfile().cost or
    original.route~=ns.route or original.serial~=(ns.route and ns.route.lapSerial) or
    original.loot~=(ns.farmSession and ns.farmSession.lootRevision) or row.origin~=ns.PlayerMapPos()) then
   describe(row)
   return txt(note,"Targets, session or route changed. Choose Find sources to refresh.")
  end
  if row.active then
   if compare and ns.farmSession and rows[2] and rows[2].eligible then
    ns.farmSession.fieldQuiet=GetTime()+600
    return ui:go("Farm","Switch suggestions muted for ten minutes. Compare again any time in Plan.")
   end
   return ui:go("Farm")
  end
  if compare and not row.eligible then return ui:tool("Switch") end
  local r,s=ns.route,ns.farmSession
  if not pending then
   pending={row=row,at=GetTime(),route=r,s=s,serial=r and r.lapSerial,idx=r and r.idx,clock=ns.lapClock,
    key=row.def and ns.LapCircuitKey(row.def,0)}
   if sources then
    txt(choose,"Confirm source")
    return txt(note,fmt("Start in %s? %s %s Confirm within 8 seconds.",zone(row.map),
     row.travel and ("Travel ~"..clock(row.travel)..".") or "Travel time unknown.",
     ns.lapClock and "Partial lap ends." or r and "Replaces the active route." or ""))
   end
   txt(choose,compare and "Confirm switch" or "Confirm load")
   local pt=row.def.stops[row.entry or 1]
   txt(note,fmt("Enter %s at %.1f, %.1f. %s Confirm within 8 seconds.",row.title,pt.x*100,pt.y*100,
    ns.lapClock and "This ends the partial lap." or "Session loot stays."))
   return
  end
  local a=pending;pending=nil
  if GetTime()-a.at>8 or a.row~=row or a.route~=r or a.s~=s or a.clock~=ns.lapClock or
   (r and (a.serial~=r.lapSerial or a.idx~=r.idx)) or ns.routeEditing or
   (not sources and (ns.db.savedRoutes[row.name]~=row.def or not ns.ValidRouteStops(row.def.stops)
    or ns.LapCircuitKey(row.def,0)~=a.key)) then
   populate(sources and "sources" or compare);return txt(note,"Route changed or confirmation expired. Review the refreshed preview.")
  end
  local ok,msg
  if sources then
   ok,msg=ns:CoachSwitch(row.key,row.origin,row)
  elseif compare then
   if ns:FarmBreakReason() or s and s.breakActive then
    populate(true);return txt(note,"Return from AFK or revive before switching routes.")
   end
   ok,msg=ns:ApplyYieldSwitch(row)
  else
   ok=ns:LoadFarmRoute(row.name)
   msg=ok and "Saved route loaded." or "Could not load this saved route."
  end
  if ok then
   if s then s.fieldQuiet=nil;s.fieldComparison=nil end
   return ui:go("Farm",msg)
  end
  populate(sources and "sources" or compare);txt(note,msg)
 end
 choose=btn(side,13,359,170,38,"",commit,"primary")
 secondary=btn(side,191,359,123,38,"",function()
  if compare then populate(true) else ui:go("Farm") end
 end)

 input=ns.Theme.SearchBox(f,196,31,"Linen Cloth x20")
 input:SetPoint("TOPLEFT",22,-83);input:SetMaxLetters(200)
 minutes=ns.Theme.Field(f,56,31)
 minutes:SetPoint("TOPLEFT",310,-83);minutes:SetMaxLetters(3)
 local modeButton=btn(f,224,83,79,31,"Loot",function(b)
  mode=({Loot="Skin",Skin="Gather",Gather="Loot"})[mode]
  b:SetText(mode);describe(selected)
  txt(note,"Enter up to five items separated by commas. Find sources applies your targets.")
 end)
 local lastItems,lastMinutes,lastMode,lastText
 local prior
 local undoDraft=btn(f,373,59,105,21,"Restore draft",function()
  if not prior then return end
  if lastItems~=ns:FarmProfile().coach.items then return ui:go("Plan") end
  input:SetText(prior.text);minutes:SetText(prior.minutes)
  mode=prior.mode;modeButton:SetText(mode)
  prior=nil;ui:go("Plan")
 end,"ghost")
 undoDraft:Hide()
 local function sync()
  local c=ns:FarmProfile().coach
  if lastItems==c.items and lastMinutes==c.minutes and lastMode==c.mode then return end
  prior=nil;undoDraft:Hide()
  local list={}
  for _,g in ipairs(c.items) do list[#list+1]=g.id.."x"..g.qty end
  input:SetText(table.concat(list,","));minutes:SetText(tostring(c.minutes))
  mode=c.mode;modeButton:SetText(mode)
  lastItems,lastMinutes,lastMode,lastText=c.items,c.minutes,c.mode,input:GetText()
 end
 local function apply()
  input:ClearFocus();minutes:ClearFocus()
  local c=ns:FarmProfile().coach
  local raw=input:GetText()
  pending=nil
  if raw=="" then return ui:go(mode=="Gather" and "Gather" or "Planner") end
  if c.key and lastItems==c.items and raw==lastText and minutes:GetText()==tostring(c.minutes) and mode==c.mode then
   prior=nil;undoDraft:Hide()
   return populate("sources")
  end
  if c.checkpoint and (not replace or replace.checkpoint~=c.checkpoint or GetTime()>replace.untilTime
    or raw~=replace.raw or minutes:GetText()~=replace.minutes or mode~=replace.mode) then
   replace={checkpoint=c.checkpoint,untilTime=GetTime()+8,raw=raw,minutes=minutes:GetText(),mode=mode}
   return txt(note,"Changing targets or time clears the saved run. Choose Find sources again to confirm.")
  end
  replace=nil
  local ok,msg=ns:SetRunPlan(raw,minutes:GetText(),mode)
  if not ok then return txt(note,msg) end
  ns:RefreshFarmTracker();sync();populate("sources")
 end
 btn(f,372,83,106,31,"Find sources",apply,"primary")
 input:SetScript("OnEnterPressed",apply);minutes:SetScript("OnEnterPressed",apply)
 local function clear()
  if rows then
   remembered={kind=sources and "sources" or compare,key=identity(selected),items=book.items,
    sort=sort,localOnly=localOnly,complete=complete,view=view==4 and 1 or view,reference=identity(pinned)}
  end
  if book then display.clear() end
  pending,replace,original,sourceState,selected,rows,book,pinned=nil,nil,nil,nil,nil,nil,nil,nil
  for _,cell in ipairs(cells) do cell.row=nil end
  input:ClearFocus();minutes:ClearFocus()
 end
 local function tick()
  if pending and GetTime()-pending.at>8 then describe(selected);txt(note,"Confirmation expired. Preview again to continue.") end
  if not compare and selected and not pending and view~=4 and not replace and
   (GetTime()-book.at>=60 or not sources and original.loot~=(ns.farmSession and ns.farmSession.lootRevision)) then
   txt(note,"Estimates reflect an earlier snapshot. Choose Refresh for the latest travel, loot and time remaining.")
  end
  if sources and selected and view~=4 then
   local p=ns:FarmProfile()
   if input:GetText()~=original.raw or minutes:GetText()~=original.minutes or mode~=original.mode or
     p.coach.items~=original.items or original.session~=ns.farmSession or
     original.loot~=(ns.farmSession and ns.farmSession.lootRevision) or
     p.cost~=book.cost or ns.FarmSpeed(p)~=book.speed or book.record~=ns.db.settings.record then
    pending=nil;choose:SetEnabled(false);txt(note,"Plan or progress changed. Choose Find sources for current results.")
   end
  end
  if compare and rows[1] then
   local a=rows[1].ctx
   local p=ns:FarmProfile()
   if GetTime()-a.at>30 or a.s~=ns.farmSession or a.r~=ns.route or a.serial~=a.r.lapSerial or
    a.revision~=a.s.lootRevision or a.items~=p.coach.items or a.revisionSamples~=ns.sampleRevision or
    a.buffer~=p.switchBuffer or a.clock~=ns.lapClock or a.s.breakActive then
    pending=nil;txt(note,"This comparison has changed. Refresh to preview current estimates.")
    choose:SetEnabled(false)
   end
  end
 end
 local function open(arg,returning)
  sync()
  if type(arg)=="table" and ns.ValidID(arg.library) and
    (arg.mode=="Skin" or arg.mode=="Loot" or arg.mode=="Gather") then
   if not prior then prior={text=input:GetText(),minutes=minutes:GetText(),mode=mode} end
   undoDraft:Show()
   input:SetText(arg.library.."x1")
   mode=arg.mode;modeButton:SetText(mode)
   remembered=nil;populate(false)
   txt(note,(arg.pick and "Picks draft for " or "Library draft for ")..name(arg.library)..". Edit the quantity and choose Find sources to replace your targets.")
   return
  end
  undoDraft:SetShown(prior~=nil)
  local restore=returning and not arg and remembered and remembered.items==lastItems
  local kind=arg=="sources" and "sources" or arg=="compare"
  if restore then kind=remembered.kind end
  -- Preserve an edited draft, but don't present sources for an older target as its matches.
  if kind=="sources" and (input:GetText()~=lastText or minutes:GetText()~=tostring(lastMinutes) or mode~=lastMode) then
   populate(false)
   txt(note,"Targets edited. Choose Find sources to apply the changes and see matching farms.")
  elseif restore then
   view,sort,localOnly,complete=remembered.view,remembered.sort,remembered.localOnly,remembered.complete
   populate(kind,remembered.key,true,remembered.reference)
  else populate(kind) end
  remembered=nil
 end
 return {open=open,clear=clear,tick=tick,
  wheel=function(d)
   if d>0 and page>1 then list(page-1) elseif d<0 and page*4<#rows then list(page+1) end
  end}
end

function ns:MakeReforged(root,ui)
 local frame=box(root,0,0,840,562)
 local h={pages={},buttons={}}
 for i,k in ipairs({"Plan","Farm","Summary"}) do
  local key=k
  local page=box(frame,0,0,840,562)
  page:Hide();h.pages[key]=page
  local b=btn(root,163+(i-1)*83,10,80,32,key=="Summary" and "Review" or key,
   function()ui:go(key=="Plan" and "PlanHome" or key)end,"ghost",({"route","leaf","chart"})[i])
  b.line=stripe(b,10,30,60,2,"accent",1)
  h.buttons[key]=b
 end
 local group,settings,picks,quick,landing
 local groupButton=btn(root,412,10,71,32,"Group",function()ui:go("Group")end,"ghost","share")
 groupButton.line=stripe(groupButton,10,30,51,2,"accent",1)
 h.buttons.Group=groupButton
 local tools=btn(root,570,11,60,30,"Tools",function()ui:go("Tools")end)
 tools.line=stripe(tools,8,29,44,2,"accent",1)
 h.buttons.Tools=tools
 local prefs=btn(root,711,11,81,30,"Settings",function()ui:go("Settings")end,"ghost","gear")
 prefs.line=stripe(prefs,10,29,61,2,"accent",1)
 h.buttons.Settings=prefs
 local browse=btn(root,634,11,73,30,"Browse",function()
  ns.libraryReturn=(ui.location=="Group" or ui.location=="Settings") and ui.location or h.last;ns:OpenSpotterLibrary()
 end)
 local farm,plan,summary
 local common={box=box,btn=btn,text=text,block=block,txt=txt,
  stripe=stripe,goals=goalsPane,pageHeader=pageHeader,zone=zone}
 local lamp=box(root,485,13,78,26,"inset")
 local status=ns.Theme.FitLine(lamp,text(lamp,3,6,72,11,"accent","","CENTER"),10)
 local function tip(b,what,command)
  b:HookScript("OnEnter",function(self)
   if not GameTooltip or not GameTooltip.SetOwner then return end
   GameTooltip:SetOwner(self,"ANCHOR_TOP")
   GameTooltip:AddLine(what,1,1,1,true)
   GameTooltip:AddLine("/fgs "..command,.72,.88,.86)
   GameTooltip:Show()
  end)
  local function leave(self)
   if GameTooltip and GameTooltip.IsOwned and GameTooltip:IsOwned(self) then GameTooltip:Hide() end
  end
  b:HookScript("OnLeave",leave);b:HookScript("OnHide",leave)
 end
 tip(h.buttons.Plan,"Choose targets and compare sources.","plan")
 tip(h.buttons.Farm,"Follow your route and live earnings.","live")
 tip(h.buttons.Summary,"Review sessions, loot and prices.","review")
 tip(groupButton,"Manage group farming and sharing.","group")
 tip(tools,"Find advanced farming tools.","tools")
 tip(browse,"Search mobs, drops and gathering nodes.","browse")
 tip(prefs,"Customize Spotter or check your installation.","settings")
 local light=stripe(lamp,9,24,60,2,"good",.95)
 function h:status()
  local s=ns.farmSession
  local live=s~=nil
  if light:IsShown()~=live then light:SetShown(live) end
  txt(status,s and ("Live  "..clock(GetTime()-s.start)) or "No session")
 end
 local function nav(key)
  for id,b in pairs(h.buttons) do
   b:SetSelected(id==key);b.line:SetShown(id==key)
  end
 end
 function h:hide()
  if group then group.hide() end
  if settings then settings.hide() end
  if landing then landing.hide() end
  if quick then quick.clear() end
  if plan then plan.clear() end
  if summary then summary.hide() end
  frame:Hide()
  if ui.tools then ui.tools:hide() end
  nav("Tools")
 end
 function h:resize()if settings then settings.resize() end end
 function h:wheel(d)
  if ui.location=="Home" then return landing.wheel(d) end
  if ui.location=="Quick" then return quick.wheel(d) end
  if ui.location=="Picks" then return picks.wheel(d) end
  if ui.location=="Settings" then return settings.wheel(d) end
  if ui.location=="Group" then return group.wheel(d) end
  if ui.location=="Tools" then return ui.tools:wheel(d) end
  if self.last=="Plan" then plan.wheel(d) elseif self.last=="Summary" then summary.wheel(d) end
 end
 function h:tick(arg)
  self:status()
  if ui.location=="Home" then return end
  if ui.location=="Quick" then return quick.tick() end
  if ui.location=="Picks" then return end
  if ui.location=="Settings" then return settings.tick() end
  if ui.location=="Group" then return group.tick() end
  if ui.location=="Tools" then return end
  if self.last=="Farm" then farm(arg)
  elseif self.last=="Summary" then summary.tick(arg)
  else plan.tick() end
 end
 function h:show(key,arg)
  local returning=self.last==key
  if landing then landing.hide() end
  if quick then quick.clear() end
  if plan then plan.clear() end
  nav((key=="Picks" or key=="Quick") and "Plan" or key)
  if group then group.hide() end
  if settings then settings.hide() end
  if summary and key~="Summary" then summary.hide() end
  if key=="Tools" then
   frame:Hide();self:status();return ui:directory():show(arg)
  end
  if ui.tools then ui.tools:hide();ui.tools:reset() end
  frame:Show()
  for name,page in pairs(self.pages) do page:SetShown(name==key) end
  if key=="Home" then
   if not landing then
    self.pages.Home=box(frame,0,0,840,562)
    landing=ns:MakeFarmHome(self.pages.Home,ui,common)
   end
   self:status();return landing.open(arg)
  end
  if key=="Quick" then
   if not quick then
    self.pages.Quick=box(frame,0,0,840,562)
    quick=ns:MakeQuickPlan(self.pages.Quick,ui,common)
   end
   self:status();return quick.open(arg)
  end
  if key=="Picks" then
   if not picks then
    self.pages.Picks=box(frame,0,0,840,562)
    picks=ns:MakeFarmInsights(self.pages.Picks,ui,common)
   end
   self:status();return picks.open(arg)
  end
  if key=="Settings" then
   if not settings then
    self.pages.Settings=box(frame,0,0,840,562)
    settings=ns:MakeSettingsView(self.pages.Settings,ui,common)
   end
   self:status();return settings.open(arg or (ns:SimpleView() and "Basics" or nil))
  end
  if key=="Group" then
   if not group then
    self.pages.Group=box(frame,0,0,840,562)
    group=ns:MakeGroupView(self.pages.Group,ui,common)
   end
   self:status();return group.open(arg)
  end
  self.last=key
  if key=="Plan" then
   plan=plan or makePlan(self.pages.Plan,ui)
   plan.open(arg,returning)
  elseif key=="Farm" then farm=farm or makeFarm(self.pages.Farm,ui)
  elseif key=="Summary" then summary=summary or ns:MakeRunReview(self.pages.Summary,ui,common) end
  if key=="Summary" then arg=arg or not returning end
  self:tick(arg)
 end
 return h
end
