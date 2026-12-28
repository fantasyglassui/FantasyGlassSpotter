local _,ns=...
local L=ns.L
local fmt=string.format
-- mode, page and button names stay English in code and saved data; translated where drawn
local _={L["Coach"],L["Loot"],L["Skin"],L["Gather"],L["Compare"],L["List"],L["Heat"],L["Timers"],L["Records"],L["Switch"],L["Items"],L["Trip"],L["Empty"],L["Replan"],L["Stay"],L["Plan"]}
local function zone(map) return ns.GetMapName(map) or (L["Map "]..map) end
local function pace(rate) return rate and fmt(L["%.1f/h"],rate) or L["Learning"] end
local function modeText(c)
 local parts={}
 for i,q in ipairs(c.items) do parts[i]=q.id.."x"..q.qty end
 return table.concat(parts,",")
end

-- One overlay per occupied cell. The color scale is relative within the
-- selected plan and zone. Dark grey means less than two minutes of evidence.
function ns:CoachHeat(value)
 local c=self:FarmProfile().coach
 local byMap,rows={},{}
 for _,q in pairs(c.cells) do
  if q.plan==c.key then
   local map=q.map
   local pts=byMap[map] or {coachHeat=true,peak=0}
   byMap[map]=pts
   local measured=q.seconds>=120
   local score=measured and (not value or q.missing==0) and
     (value and q.value/10000 or q.units)*3600/q.seconds or nil
   local x,y=(q.bin%15+.5)/15,(math.floor(q.bin/15)+.5)/10
   pts.peak=math.max(pts.peak,score or 0)
   pts[#pts+1]={x=x,y=y,bin=q.bin,weight=score}
   rows[#rows+1]={label=fmt("%s   %.1f, %.1f",zone(map),x*100,y*100),
    sub=fmt(L["%.1f min    %d units    %d empty reports"],q.seconds/60,q.units,q.empty),
    metric=score and fmt("%.1f%s/h",score,value and "g" or "") or measured and L["Unpriced"] or L["Learning"],
    score=score or -1,points=pts,map=map,q=q}
  end
 end
 table.sort(rows,function(a,b)
  if a.score~=b.score then return a.score>b.score end
  if a.map~=b.map then return a.map<b.map end
  return a.q.bin<b.q.bin
 end)
 return rows
end
function ns:MakeCoachView(ui)
 local v=ui:view("Coach")
 local c=self:FarmProfile().coach
 local input=v:box("2589x40,2592x10",0,176,201)
 local minutes=v:box(L["Min"],180,91,4)
 local mode=c.mode
 local page,heatValue,pending,elapsed="Compare",false,nil,0
 local buttons={}
 local trip,breakdown
 local duration=v:box(L["Trip min"],0,120,7)
 local cost=v:box(L["Copper"],125,152,11)
 local function setFields()
  input:SetText(modeText(c)); minutes:SetText(tostring(c.minutes))
 end
 setFields()
 local kind=v:button(mode,275,77,function(b)
  mode=({Loot="Skin",Skin="Gather",Gather="Loot"})[mode]
  b:SetText(mode);pending=nil
  ui:message("Choose Set plan to apply "..mode.." to the item IDs.")
 end)
 local function apply()
  local ok,msg=ns:CoachPlan(input:GetText(),minutes:GetText(),mode)
  if not ok then return ui:message(msg) end
  setFields();page="Compare";v:refresh()
 end
 input:SetScript("OnEnterPressed",apply);minutes:SetScript("OnEnterPressed",apply)
 local plan=v:button("Set plan",356,69,apply)
 local function confirm(key,msg)
  if pending and pending.key==key and pending.route==ns.route and pending.session==ns.farmSession
   and GetTime()<pending.untilTime then pending=nil;return true end
  pending={key=key,route=ns.route,session=ns.farmSession,untilTime=GetTime()+8}
  ui:message(msg..L[" Click again within 8s."])
 end
 local decision=v:button("Stay",429,77,function()
  if c.checkpoint and not ns.farmSession then
   if not confirm("resume",L["Resume targets and remaining time?"]) then return end
   local ok,msg=ns:CoachResume()
   if ok then v:refresh();ui.updateHeader() end
   ui:message(msg)
  else
   pending=nil;local msg=ns:CoachStay();v:refresh();ui:message(msg)
  end
 end)
 local save,back
 local function tripFields(state)
  trip=state
  for _,f in ipairs({input,minutes,kind,plan,decision}) do f:SetShown(not state) end
  for _,f in ipairs({duration,cost,save,back}) do f:SetShown(state~=nil) end
  if not state then duration:ClearFocus();cost:ClearFocus() end
 end
 local function saveTrip()
  if not trip then return end
  local ok,msg=ns:SetCoachTrip(trip.dest,duration:GetText(),cost:GetText()~="" and cost:GetText() or 0,trip.origin)
  if ok then tripFields(nil);v:refresh(true) end
  ui:message(msg)
 end
 save=v:button(L["Save trip"],283,113,saveTrip)
 back=v:button(L["Cancel"],401,105,function()tripFields(nil);v:refresh(true)end)
 duration:SetScript("OnEnterPressed",saveTrip);cost:SetScript("OnEnterPressed",saveTrip)
 tripFields(nil)
 local function launch(r)
  if trip then return ui:message(L["Save or cancel the trip estimate first."]) end
  if input:GetText()~=modeText(c) or tonumber(minutes:GetText())~=c.minutes or mode~=c.mode then
   return ui:message("Choose Set plan to apply the edited targets first.")
  end
  if not r or r.active then return ui:message(L["Already on this route."]) end
  if r.origin~=ns.PlayerMapPos() then v:refresh();return ui:message(L["Zone changed. Compare the updated times."]) end
  local key=r.key.."/"..tostring(r.origin).."/"..tostring(r.cost)
  if not confirm(key,fmt(r.travel and L["Start %s route?"] or L["Unknown travel. Start %s route?"],zone(r.map))) then return end
  local ok,msg=ns:CoachSwitch(r.key,r.origin)
  if ok then v:refresh() end
  ui:message(msg)
 end
 local function compare(keep)
  local rows,a,msg=ns:CoachCompare()
  if c.checkpoint and not ns.farmSession then
   msg=fmt(L["Resume previous run with %.1f min left. Start session begins fresh."],(c.minutes*60-c.checkpoint.elapsed)/60)
  end
  local selected=keep and ui.rows and ui.rows[ui.selected]
  if selected then
   for index,r in ipairs(rows) do
    if r.key==selected.key then ui.selected=index;ui.page=math.ceil(index/9);break end
   end
  end
  ui:list(rows,msg,"Switch",launch,function(r)
   if breakdown then
    local info={""}
    local focus=r.forecast and r.forecast.focus
    local unknown=false
    for _,q in ipairs(c.items) do
     local need=math.max(0,q.qty-ns.CoachHave(ns.farmSession,q.id))
     local amount=r.forecast and r.forecast.byItem[q.id]
     if #c.items==1 then amount=r.expected end
     if need>0 and amount==nil then unknown=true end
     local name=ns:ItemName(q.id) or ("Item "..q.id)
     local mark=focus==q.id and "> " or ""
     info[#info+1]=mark..ns.CoachGapText(need,amount,a.left).."   "..name
    end
    info[1]=not r.travel and "Set travel time with Trip"
     or r.travel>=a.left and "No time left after travel"
     or unknown and "Waiting for timed loot"
     or focus and fmt("> Largest gap   %d%% missing",math.max(1,math.ceil((1-r.forecast.lowest)*100-1e-9)))
     or #c.items==1 and fmt("Expected   ~%.1f more",r.expected or 0)
     or "All remaining targets on pace"
    info[#info+1]=r.eta and ("All targets   ~"..ns.FormatDuration(r.eta)) or "Full ETA unavailable"
    info[#info+1]=fmt("Map %d   %s",r.map,r.cost and fmt("Trip %.2fg",r.cost/10000) or "Trip unknown")
    ui:detail(r.title,zone(r.map),info,r.map,ns:CoachPoints(r))
    return
   end
   local d={
    fmt(L["Now %s   Usual %s"],pace(a.rate),pace(a.baseline)),
    fmt(L["This farm   %s   %.0f min"],pace(r.rate),r.minutes or 0),
    r.travel and fmt(L["%s ~%.1fm   %.1fm left"],L[r.tripType],r.travel/60,a.left/60) or ((r.tripType and L[r.tripType] or L["Unknown"])..L["   /   Set with Trip"]),
    r.forecast and fmt(L["~%.0f%% of remaining list"],r.forecast.score) or r.expected and fmt(L["~%.1f units after travel"],r.expected) or L["No personal time projection"],
    r.gold and fmt(L["~%.2fg target value less trip"],r.gold) or L["Value estimate unavailable"],
    a.pressure and L["Possible pressure or slow respawn"] or fmt(L["Empty reports   %d in 5 min"],a.reports or 0),
    r.qualified and L["10+ min personal evidence"] or r.minutes and L["Early estimate   under 10 min"] or r.units and fmt(L["Community %.1f per 100 attempts"],r.units) or L["Community resource positions"],
    r==a.suggest and a.points and fmt(L["Gain   +%.1f percentage points"],a.points) or
    r==a.suggest and (a.gainPercent and fmt(L["Gain ~%.1f units (+%.0f%%)"],a.gain,a.gainPercent) or fmt(L["Gain ~%.1f units"],a.gain))
     or r.reason or r.eta and fmt(L["Goal ETA   ~%s"],ns.FormatDuration(r.eta)) or L["Select Items for the breakdown."]
   }
   if #c.items>1 then
    d[1]=a.stay and fmt("Stay   ~%.0f%% of remaining list",a.stay.score) or "Select Items for the breakdown"
    local focus=r.forecast and r.forecast.focus
    d[2]=focus and ("Largest gap   "..(ns:ItemName(focus) or focus))
     or r.minutes and fmt("Per-item history   %.1f min",r.minutes) or "Per-item history needed"
   end
   ui:detail(r.title,zone(r.map),d,r.map,ns:CoachPoints(r))
  end,nil,nil,keep)
  if #rows==0 then
   ui:detail(c.key and L["Plan status"] or L["Adaptive farming"],L["Coach"],c.key and a.lines or {
    L["Enter up to five item IDs."],
    L["Example   2589x40,2592x10"],
    L["Enter minutes in the second box."],
    L["Choose Loot, Skin or Gather."],
    L["Plan, then select a route."],
    L["Start a session to learn your pace."],
    L["Stay mutes advice for 10 minutes."],
    L["Use /fgs coach off to clear the plan."]})
  end
 end
 local function list()
  local rows,msg,left,_,samples=ns:CoachPace()
  for _,r in ipairs(rows) do
   r.label=fmt("%s%s   %d / %d",r.focus and "> " or "",r.name,r.have,r.qty)
   r.metric=r.status
   r.sub=r.required and fmt("Need %.1f/h    %s    %d left",r.required,r.rate and ("Now "..pace(r.rate)) or "No live pace",r.need)
    or (r.need==0 and "Target complete" or "Time budget reached")
  end
  local function show(r)
   local d={r.focus and "Largest projected gap" or r.status,fmt("Collected   %d of %d",r.have,r.qty)}
   if r.required then
    d[3]=fmt("Required pace   %.1f/h",r.required)
    d[4]=r.rate and fmt("Current pace   %.1f/h",r.rate) or msg
    if r.expected then
     d[5]=fmt("Expected   +%.1f of %d left",r.expected,r.need)
     d[6]=r.gap>0 and r.status.." by deadline" or "On pace to finish"
     d[7]=r.eta and ("Time needed   ~"..ns.FormatDuration(r.eta)) or "No drops in this window"
     d[8]=fmt("%d complete minute samples",samples)
    end
   end
   ui:detail(r.name,fmt("Item %d   /   %s",r.id,c.mode),d)
  end
  local header=left and (ns.FormatDuration(left).." left   /   "..msg) or msg
  ui:list(rows,header,"Compare",function()page="Compare";v:refresh()end,show,nil,nil,true)
 end
 local function records()
  local rows={}
  for _,r in pairs(c.records) do
   if r.plan==c.key then
    rows[#rows+1]={label=r.label,sub=fmt(L["%s   %.1f min   %d units"],zone(r.map),r.seconds/60,r.units),
     metric=pace(r.units*3600/r.seconds),r=r}
   end
  end
  table.sort(rows,function(a,b)return a.r.units*b.r.seconds>b.r.units*a.r.seconds end)
  local function show(r)
   ui:detail(r.label,zone(r.r.map),{L["Personal average   "]..r.metric,
    r.r.seconds>=300 and r.r.best>0 and L["Best 5 min   "]..pace(r.r.best) or L["No positive 5 min record yet"],
    L["Measured during active routes."],L["One minute minimum per sample."],
    L["Your own loot during route time."],L["No shared loot or kill estimates."]})
  end
  ui:list(rows,L["Best runs for these targets. Complete one minute on a matching route."],"Details",show,show)
 end
 local function timers()
  local rows=ns:CoachTimers()
  local function show(r)
   ui:detail(r.label,zone(r.map),{r.metric,r.sub,r.tag=="Revisit" and L["Based on successful revisits."] or L["Based on local verified kills."],
    L["Actual availability can vary."]},r.map,{r.point})
  end
  ui:list(rows,L["Current loop. Three local intervals needed for each estimate."],"Details",show,show)
 end
 local function heat()
  local rows=ns:CoachHeat(heatValue)
  local function show(r)
   ui:detail(r.label,heatValue and L["Estimated value"] or L["Yield by area"],{
    r.metric,fmt(L["Personal time   %.1f min"],r.q.seconds/60),
    fmt(L["%d units   %d unpriced"],r.q.units,r.q.missing),fmt(L["%d empty reports"],r.q.empty),
    L["Warm colors show higher rates."],L["Grey means limited data."],
    L["Based on player positions."],L["Value uses prices at loot time."]},r.map,r.points)
  end
  ui:list(rows,L["Select Heat again to switch between yield and estimated gold per hour."],"Details",show,show)
 end
 -- Split is a snapshot. Recompute only when requested and before arming.
 local cancelSplit,showFarm,refreshSplit,empty,replan
 local function split()
  local plans,msg=ns:CoachSplits()
  local s=ns.farmSession
  local a=s and s.coach
  local alarm=a and a.split
  cancelSplit:SetShown(not not alarm)
  showFarm:SetShown(#plans>0)
  if alarm then msg="Reminder in "..ns.FormatDuration(alarm.due-GetTime()).."   /   "..alarm.title end
  local function remind(r)
   if input:GetText()~=modeText(c) or tonumber(minutes:GetText())~=c.minutes or mode~=c.mode then
    return ui:message("Choose Set plan to apply edited targets first.")
   end
   local ok,note=ns:CoachRemind(r)
   cancelSplit:SetShown(ok or not not alarm)
   ui:message(note)
  end
  local function show(r)
   local info={
    fmt("Here %dm   /   Trip %.1fm   /   There %.1fm",r.first/60,r.travel/60,r.second/60),
    fmt("Least covered %.1f%%   /   List %.1f%%",100*r.lowest,r.score),
    fmt("Trip %.2fg   /   %s",r.cost/10000,r.gold and fmt("Net ~%.2fg",r.gold) or "Net unpriced")
   }
   for _,g in ipairs(r.items) do
    info[#info+1]=fmt("%.1f + %.1f / %d   %s",g.first,g.second,g.need,ns:ItemName(g.id) or g.id)
   end
   ui:detail(r.title,zone(r.map),info,r.map,ns:CoachPoints(r.route))
  end
  ui:list(plans,msg,"Remind",remind,show)
  if #plans==0 then
   ui:detail("Split a run","Stay here, then visit a second farm",{
    "Start with two unfinished targets.",
    "Record five minutes on this route.",
    "Use the same plan at another farm.",
    "Record ten minutes there.",
    "Set Trip for unknown travel times.",
    "Allow two minutes at each farm.",
    "Refresh after progress or travel.",
    "Reminders never switch your route."})
  end
 end
 local track,nextFarm,shownRun,shownRevision,backupButton
 local function edited()
  return input:GetText()~=modeText(c) or tonumber(minutes:GetText())~=c.minutes or mode~=c.mode
 end
 function ns:SelectCoachFarm(index)
  local i,msg=self:CoachRunChoice(ui.rows,index)
  if i then ui:selectFarm(i)
  elseif self.farmSession and self.farmSession.zoneRun then
   -- Never present an unrelated first result as the next zone.
   page="Zones";v:refresh()
  end
  ui:message(msg)
  return i
 end
 local function openFarm(index)
  if edited() then return ui:message("Apply your edited targets before choosing a farm.") end
  page="Compare";v:refresh()
  ns:SelectCoachFarm(index)
 end
 local function checklist(keep)
  local previous=keep and ui.rows[ui.selected]
  local rows,msg,at=ns:CoachRunRows()
  local s=ns.farmSession
  shownRun=s.zoneRun;shownRevision=s.lootRevision
  track:SetText("Untrack");track:Show()
  backupButton:SetShown(at and at<=#rows or false)
  nextFarm:SetShown(at and at<=#rows or false)
  local function show(r)
   ui:detail(r.label,r.metric.."   /   Map "..r.map,r.info)
  end
  local function view(r)
   if r.done then return ui:message("This zone is complete.") end
   if not ns.farmSession or ns.farmSession.zoneRun~=shownRun then v:refresh();return end
   openFarm(r.index)
  end
  ui:list(rows,msg,"View",view,show,nil,nil,keep)
  if at and at<=#rows and (not keep or (previous and previous.metric=="Up next" and previous.index~=at)) then
   ui:selectFarm(at)
  end
 end
 local function zones()
  local s=ns.farmSession
  shownRun=nil
  if s and s.zoneRun then return checklist(false) end
  if edited() then
   return ui:empty("Choose Set plan to apply your edits before checking zones.")
  end
  local rows,msg=ns:CoachZones()
  track:SetText("Track run");track:SetShown(#rows>0)
  local function show(r)
   ui:detail(r.label,(r.origin and "From "..zone(r.origin) or "Unknown origin").."   /   Mapped sources",r.info,r.map,ns:CoachPoints(r.route))
  end
  local function view(r)
   -- Open the current Compare entry. The ordinary switch confirmation
   -- runs separately and always uses the player's current location.
   page="Compare";v:refresh()
   for i,q in ipairs(ui.rows) do
    if q.key==r.key then
     ui:selectFarm(i)
     ui:message("Travel shown from your current position. Switch needs two clicks.")
     return
    end
   end
   ui:message("Targets changed. Choose Zones to plan again.")
  end
  ui:list(rows,msg,"View",view,show)
  if #rows==0 then
   ui:detail("Zone coverage","Plan a run with one to five items",{
    "Uses mapped community sources.",
    "No timed history is required.",
    "Unknown trips need a time estimate.",
    "Use Trip in Compare for travel.",
    "Travel excludes farming time.",
    "Refresh after loot or travel.",
    "View opens a farm in Compare.",
    "Switch only when ready."})
  end
 end
 local function backToRun()
  page="Zones";v:refresh()
 end
 local revision=ns:MakeCoachRevision(ui,v,edited,backToRun)
 local backup=ns:MakeCoachBackups(ui,v,edited,backToRun,openFarm)
 local live=ns:MakeLiveStops(ui,v,edited,confirm,backToRun,openFarm)
 function ns:ShowLiveStops(detour)
  if edited() then return ui:message("Apply your edits before reviewing stops.") end
  page="Live";v:refresh()
  if detour then live.reroute() end
 end
 local loopIndex,openSweep
 local loops=ns:MakeCoachLoops(ui,v,edited,confirm,function()page="Backups";v:refresh()end)
 function ns:ShowCoachLoops(index,sweep)
  if edited() then return ui:message("Apply your edits before previewing loops.") end
  loopIndex,openSweep=index,sweep==true
  page="Loops";v:refresh()
 end
 local exclude,strict
 function ns:ShowCoachBackups()
  if edited() then return ui:message("Apply your edits before comparing backups.") end
  page="Backups";v:refresh()
 end
 function ns:ShowCoachRevision(map,knownOnly)
  if edited() then return ui:message("Apply your edits before revising zones.") end
  if trip then return ui:message("Save or cancel the trip estimate first.") end
  exclude,strict=map,knownOnly
  page="Revise";v:refresh()
 end
 function v.current() return page end
 function v:enter(section)
  ns:SyncCoach()
  page=section
  if page=="Loops" then loopIndex,openSweep=nil,false end
  if page=="Revise" then exclude,strict=nil,nil end
 end
 function v:refresh(keep)
  if not keep then pending=nil;elapsed=0;tripFields(nil);breakdown=false end
  decision:SetText(c.checkpoint and not ns.farmSession and "Resume" or "Stay")
  buttons.Items:SetShown(page=="Compare");buttons.Items:SetSelected(not not breakdown)
  buttons.Trip:SetShown(page=="Compare")
  buttons.Split:SetShown(page=="Compare")
  if page~="Revise" then revision.close() end
  if page~="Backups" then backup.close() end
  if page~="Loops" then loops.close() end
  if page~="Live" then live.close() end
  backupButton:Hide()
  refreshSplit:SetText(page=="Zones" and ns.farmSession and ns.farmSession.zoneRun and "Revise" or "Refresh")
  refreshSplit:SetShown(page=="Split" or page=="Zones")
  local normal=page~="Split" and page~="Zones" and page~="Revise" and page~="Backups" and page~="Loops" and page~="Live"
  empty:SetShown(normal);replan:SetShown(normal)
  track:Hide();nextFarm:Hide()
  cancelSplit:Hide();showFarm:Hide()
  for k,b in pairs(buttons) do if k~="Split" then b:SetSelected(page==k or (k=="Zones" and (page=="Revise" or page=="Backups" or page=="Loops" or page=="Live"))) end end
  if page=="Revise" then revision.refresh(exclude,strict);exclude,strict=nil,nil
  elseif page=="Backups" then backup.refresh()
  elseif page=="Live" then live.refresh()
  elseif page=="Loops" then loops.refresh(loopIndex,openSweep);openSweep=nil
  elseif page=="Split" then split()
  elseif page=="Zones" then zones()
  elseif page=="List" then list()
  elseif page=="Heat" then heat()
  elseif page=="Records" then records()
  elseif page=="Timers" then timers()
  else compare(keep==true) end
 end
 function v:tick()
  elapsed=elapsed+1
  if (page=="Revise" or page=="Backups" or page=="Loops" or page=="Live") and (not ns.farmSession or not ns.farmSession.zoneRun) then
   live.close();loops.close();backup.close()
   revision.close();page="Zones";shownRun=nil;refreshSplit:SetText("Refresh");refreshSplit:Show()
   return ui:empty("Tracking ended. Refresh to plan another run.")
  end
  if page=="Live" then return live.tick() end
  if page=="Zones" and shownRun and (not ns.farmSession or shownRun~=ns.farmSession.zoneRun) then
   shownRun=nil;track:Hide();nextFarm:Hide();backupButton:Hide();refreshSplit:SetText("Refresh")
   return ui:empty("Tracking ended. Refresh to plan another run.")
  end
  if trip or not ns.farmSession or (pending and GetTime()<pending.untilTime) or input:HasFocus() or minutes:HasFocus() then return end
  if page=="Zones" and shownRun and ns.farmSession.zoneRun==shownRun then
   local s=ns.farmSession
   if s.lootRevision~=shownRevision or elapsed%5==0 then checklist(true) end
  elseif page=="List" and elapsed%5==0 then list()
  elseif page=="Compare" and elapsed%30==0 then compare(true) end
 end
 local x=0
 for i,k in ipairs({"Compare","List","Heat","Zones"}) do
  local key=k
  local width=({85,77,77,79})[i]
  buttons[key]=v:button(key,x,width,function()
   if key=="Zones" and trip then return ui:message("Save or cancel the trip estimate first.") end
   if page==key and key=="Heat" then heatValue=not heatValue end
   page=key;ui.page=1;ui.selected=1;v:refresh()
  end,true)
  x=x+width+2
 end
 buttons.Items=v:button("Items",532,48,function()
  if trip then return end
  breakdown=not breakdown;pending=nil;buttons.Items:SetSelected(breakdown)
  compare(true)
 end,true)
 buttons.Trip=v:button("Trip",583,39,function()
  local r=ui.rows[ui.selected]
  local from=ns.PlayerMapPos()
  if not r or not from or r.map==from then return ui:message(L["Select a route in another zone first."]) end
  pending=nil
  tripFields({origin=from,dest=r.map})
  duration:SetText(r.travel and fmt("%.2f",r.travel/60) or "")
  cost:SetText(tostring(r.cost or 0))
  ui:message(fmt(L["To %s   /   Minutes and copper. Zero minutes clears your estimate."],zone(r.map)))
 end,true)
 buttons.Split=v:button("Split",625,45,function()
  if trip then return ui:message("Save or cancel the trip estimate first.") end
  if input:GetText()~=modeText(c) or tonumber(minutes:GetText())~=c.minutes or mode~=c.mode then
   return ui:message("Choose Set plan to apply edited targets first.")
  end
  page="Split";v:refresh()
 end,true)
 backupButton=v:button("Backups",593,63,function()ns:ShowCoachBackups()end,true)
 backupButton:Hide()
 track=v:button("Track run",659,67,function()
  local ok,msg
  if shownRun then ok,msg=ns:UntrackCoachRun()
  elseif edited() then return ui:message("Apply your edited targets before tracking.")
  else ok,msg=ns:TrackCoachRun(ui.rows) end
  if ok then v:refresh() end
  ui:message(msg)
 end,true)
 nextFarm=v:button("Next farm",729,74,function()openFarm()end,true)
 track:Hide();nextFarm:Hide()
 refreshSplit=v:button("Refresh",532,58,function()
  if page=="Zones" and ns.farmSession and ns.farmSession.zoneRun then ns:ShowCoachRevision()
  else v:refresh() end
 end,true)
 cancelSplit=v:button("Cancel alert",612,94,function()
  local msg=ns:CancelCoachSplit()
  cancelSplit:Hide();ui:message(msg)
 end,true)
 showFarm=v:button("View farm",710,80,function()
  local chosen=ui.rows[ui.selected]
  if not chosen then return end
  page="Compare";v:refresh()
  for i,r in ipairs(ui.rows) do
   if r.key==chosen.key then ui:selectFarm(i);return end
  end
  ui:message("The remaining targets changed. Review these farms.")
 end,true)
 empty=v:button("Empty",673,53,function()
  pending=nil;ui:message(ns:CoachEmpty())
 end,true)
 replan=v:button("Replan",729,61,function()
  pending=nil;ui:message(ns:CoachRerank())
 end,true)
 cancelSplit:Hide();showFarm:Hide();refreshSplit:Hide()
 function ns:RefreshCoachView()
  if ui.active==v then v:refresh() end
 end
 function ns:SyncCoach()
  mode=c.mode;kind:SetText(L[mode]);setFields();page="Compare"
 end
end
