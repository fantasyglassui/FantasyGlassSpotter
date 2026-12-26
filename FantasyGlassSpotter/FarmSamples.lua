-- Report elapsed time as played. Filter only the affected forecast samples.
-- Do not infer inactivity from position, loot frequency or time between kills.
local _,ns=...
local reasons={afk="AFK",death="Death",both="AFK and death"}
local function flag(fn)
 if type(fn)~="function" then return false end
 local value=fn("player")
 if issecretvalue and issecretvalue(value) then return false end
 return value==true or value==1
end
local function readFlag(fn)
 if not fn then return false end
 local ok,yes=pcall(flag,fn)
 return ok and yes
end
local function combine(a,b)
 if a and b and a~=b then return "both" end
 return a or b
end
function ns:FarmBreakReason(death)
 return combine((death or readFlag(UnitIsDeadOrGhost)) and "death" or nil,
  readFlag(UnitIsAFK) and "afk" or nil)
end

-- Called by the existing telemetry frame, coach and arrival checks. Keep
-- the session deadline and loot totals intact through an interruption.
function ns:CheckFarmBreak(s,death)
 if not s or s.closed or s~=self.farmSession then return end
 local why=self:FarmBreakReason(death)
 if s.coach and (why or s.breakActive) then s.coach.at=GetTime() end
 s.breakActive=why
 if not why then return end
 if self.route then self.route.travelSample=nil end
 if s.coachTrip then s.coachTrip.interrupted=true end
 if self.lapClock then
  self:StopLapClock(reasons[why]..". Partial lap discarded. Restart timing when ready.")
 end
 local a=s.switchTrial
 if a and self.db.settings.record then
  local d=a.data
  local key=d.entry and "farmBreak" or "tripBreak"
  d[key]=combine(d[key],why)
 end
 return why
end

function ns:CleanSampleFlags(out,old)
 if out.state~="done" then return end
 for _,key in ipairs({"tripBreak","farmBreak"}) do
  if reasons[old[key]] then out[key]=old[key] end
 end
 for _,key in ipairs({"useTrip","useFarm"}) do
  if type(old[key])=="boolean" then out[key]=old[key] end
 end
end
function ns:SampleAllowed(d,part)
 if not d or d.state~="done" then return false end
 local trip=d.useTrip
 local farm=d.useFarm
 if trip==nil then trip=not d.tripBreak end
 if farm==nil then farm=not d.farmBreak end
 if part=="trip" then return trip end
 if part=="farm" then return farm end
 return trip and farm
end
local function label(d)
 local trip=ns:SampleAllowed(d,"trip")
 local farm=ns:SampleAllowed(d,"farm")
 if trip and farm then return "Both" end
 if trip then return "Travel only" end
 if farm then return "Farm only" end
 return "Excluded"
end
function ns:SetSampleUse(d,part)
 if not d or d.state~="done" then return false end
 for _,item in ipairs(self:FarmProfile().results) do
  if item==d then
   if part=="auto" then
    d.useTrip,d.useFarm=nil,nil
   elseif part=="trip" or part=="farm" then
    local key=part=="trip" and "useTrip" or "useFarm"
    local on=not self:SampleAllowed(d,part)
    local detected=d[part.."Break"]
    if on==(not detected) then d[key]=nil else d[key]=on end
   else return false end
   self.sampleRevision=(self.sampleRevision or 0)+1
   return true
  end
 end
 return false
end
local function clock(t)
 local n=math.floor(t+.5)
 return string.format("%d:%02d",math.floor(n/60),n%60)
end
local function decision(d,part,override)
 local why=reasons[d[part.."Break"]]
 local status=ns:SampleAllowed(d,part) and "Used" or "Excluded"
 if override~=nil then status=status.." manually" end
 return status..(why and "  /  "..why or "")
end
function ns:DrawSwitchSamples(ui,v,focus)
 local list=self:FarmProfile().results
 v.samplesList,v.samplesHead,v.samplesState,v.samplesRev=list,list[1],list[1] and list[1].state,self.sampleRevision
 local rows,selected={},nil
 for _,d in ipairs(list) do
  if d.state=="done" then
   local when=date and date("%d %b %H:%M",d.at) or tostring(d.at)
   local why=combine(d.tripBreak,d.farmBreak)
   local sub=when.."   /   "..(reasons[why] or "No flag")
   if d.useTrip~=nil or d.useFarm~=nil then sub=sub.."   /   Manual" end
   rows[#rows+1]={d=d,label=d.name,sub=sub,metric=label(d)}
   if d==focus then selected=#rows end
  end
 end
 local function buttons(trip,farm,visible)
  v.tripButton:SetText(trip and "Skip travel" or "Use travel")
  v.farmButton:SetText(farm and "Skip farm" or "Use farm")
  v.tripButton:SetEnabled(visible)
  v.farmButton:SetEnabled(visible)
  v.autoButton:SetEnabled(visible)
 end
 if #rows==0 then
  buttons(false,false,false)
  ui:empty("Complete a switch to review travel and farming samples.")
  return ui:detail("Forecast samples","Current character",{"AFK and death flags exclude","the affected timing only.",
   "Your loot totals and deadline","stay unchanged."})
 end
 local function show(row)
  local d=row.d
  buttons(self:SampleAllowed(d,"trip"),self:SampleAllowed(d,"farm"),true)
  ui:detail(row.label,"Forecast samples   /   min:sec",{
   "Travel   "..clock(d.entry).."   /   plan "..clock(d.travel),
   decision(d,"trip",d.useTrip),
   "Farming   "..clock(d.elapsed-d.entry).."   /   plan "..clock(d.total-d.travel),
   decision(d,"farm",d.useFarm),
   self:SampleAllowed(d) and "Total used for accuracy." or "Total excluded from accuracy.",
   d.sample and "Buffers use matching runs only." or "Accuracy only. No route data.",
   "Auto restores detected flags.","Results keep full elapsed time."})
 end
 if selected then ui.selected=selected;ui.page=math.ceil(selected/9) end
 ui:list(rows,"Choose a run. Skip or use each part in forecasts. Auto resets this run.","View",show,show,nil,nil,selected~=nil)
end
