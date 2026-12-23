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
  b:SetText(L[mode]);pending=nil
  ui:message(fmt(L["Choose Plan to apply %s to the item IDs."],L[mode]))
 end)
 local function apply()
  local ok,msg=ns:CoachPlan(input:GetText(),minutes:GetText(),mode)
  if not ok then return ui:message(msg) end
  setFields();page="Compare";v:refresh()
 end
 input:SetScript("OnEnterPressed",apply);minutes:SetScript("OnEnterPressed",apply)
 local plan=v:button("Plan",356,69,apply)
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
   return ui:message(L["Choose Plan to apply the edited targets first."])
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
    local info={fmt(L["Map %d    %s"],r.map,r.tripType and L[r.tripType] or L["Travel unknown"])}
    for _,q in ipairs(c.items) do
     local need=math.max(0,q.qty-ns.CoachHave(ns.farmSession,q.id))
     local have=r.forecast and r.forecast.byItem[q.id]
     if not have and #c.items==1 and r.expected then have=math.min(need,r.expected) end
     local text=need==0 and L["Done"] or have and fmt("~%.1f / %d",have,need) or fmt(L["%d left"],need)
     info[#info+1]=fmt("%s    %s",text,ns:ItemName(q.id) or q.id)
    end
    info[#info+1]=r.eta and fmt(L["All targets   ~%s"],ns.FormatDuration(r.eta)) or L["Full ETA unavailable"]
    info[#info+1]=r.cost and fmt(L["Trip cost   %.2fg"],r.cost/10000) or L["Set cross-zone time with Trip"]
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
    d[1]=a.stay and fmt(L["Stay   ~%.0f%% of remaining list"],a.stay.score) or L["Select Items for the breakdown."]
    d[2]=r.minutes and fmt(L["Per-item history   %.1f min"],r.minutes) or L["Per-item history needed"]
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
  local _,lines,ids,left=ns:CoachProgress()
  local rows={}
  for i,q in ipairs(c.items) do
   local s=ns.farmSession
   local got=ns.CoachHave(s,q.id)
   rows[i]={label=lines[i],sub=L["Item "]..q.id.."   /   "..L[c.mode],
    metric=got>=q.qty and L["Done"] or fmt(L["%d left"],q.qty-got)}
  end
  ui:list(rows,fmt(L["%d remaining targets   %.1f min left   Includes resumed progress."],#ids,left/60),
   "Compare",function()page="Compare";v:refresh()end,function(r)ui:detail(L["Shopping list"],r.sub,lines)end,nil,nil,true)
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
 function v:refresh(keep)
  if not keep then pending=nil;elapsed=0;tripFields(nil);breakdown=false end
  decision:SetText(c.checkpoint and not ns.farmSession and L["Resume"] or L["Stay"])
  buttons.Split:SetShown(page=="Compare");buttons.Split:SetSelected(not not breakdown)
  buttons.Trip:SetShown(page=="Compare")
  for k,b in pairs(buttons) do if k~="Split" then b:SetSelected(page==k) end end
  if page=="List" then list()
  elseif page=="Heat" then heat()
  elseif page=="Records" then records()
  elseif page=="Timers" then timers()
  else compare(keep==true) end
 end
 function v:tick()
  elapsed=elapsed+1
  if trip or not ns.farmSession or (pending and GetTime()<pending.untilTime) or input:HasFocus() or minutes:HasFocus() then return end
  if page=="List" and elapsed%5==0 then list()
  elseif page=="Compare" and elapsed%30==0 then compare(true) end
 end
 local x=0
 for i,k in ipairs({"Compare","List","Heat","Timers","Records"}) do
  local key=k
  local width=({70,40,45,57,64})[i]
  buttons[key]=v:button(key,x,width,function()
   if page==key and key=="Heat" then heatValue=not heatValue end
   page=key;ui.page=1;ui.selected=1;v:refresh()
  end,true)
  x=x+width+2
 end
 buttons.Split=v:button("Items",532,57,function()
  if trip then return end
  breakdown=not breakdown;pending=nil;buttons.Split:SetSelected(breakdown)
  if ui.rows[ui.selected] then ui.describe(ui.rows[ui.selected]) end
 end,true)
 buttons.Trip=v:button("Trip",594,45,function()
  local r=ui.rows[ui.selected]
  local from=ns.PlayerMapPos()
  if not r or not from or r.map==from then return ui:message(L["Select a route in another zone first."]) end
  pending=nil
  tripFields({origin=from,dest=r.map})
  duration:SetText(r.travel and fmt("%.2f",r.travel/60) or "")
  cost:SetText(tostring(r.cost or 0))
  ui:message(fmt(L["To %s   /   Minutes and copper. Zero minutes clears your estimate."],zone(r.map)))
 end,true)
 v:button("Empty",644,61,function()
  pending=nil;ui:message(ns:CoachEmpty())
 end,true)
 v:button("Replan",710,80,function()
  pending=nil;ui:message(ns:CoachRerank())
 end,true)
 function ns:RefreshCoachView()
  if ui.active==v then v:refresh() end
 end
 function ns:SyncCoach()
  mode=c.mode;kind:SetText(L[mode]);setFields();page="Compare"
 end
end
