-- Check one omission per unfinished zone using a single on-demand snapshot.
-- Never assume that an unmeasured trip is free or that a spawn is live.
local _,ns=...
local fmt=string.format
local function zone(id) return ns.GetMapName(id) or ("Map "..id) end
local function cost(n)
 if n<10000 then return fmt("%.0fc",n) end
 return fmt("%.2fg",n/10000)
end
local function summary(t)
 if t.unknown>0 then return fmt("%d unknown trip%s",t.unknown,t.unknown==1 and "" or "s") end
 return fmt("~%.1f min, %s",t.seconds/60,cost(t.cost))
end
local function rank(a,b)
 if a.possible~=b.possible then return a.possible end
 if a.possible then
  if a.trip.unknown~=b.trip.unknown then return a.trip.unknown<b.trip.unknown end
  if #a.steps~=#b.steps then return #a.steps<#b.steps end
  if a.trip.seconds~=b.trip.seconds then return a.trip.seconds<b.trip.seconds end
  if a.trip.cost~=b.trip.cost then return a.trip.cost<b.trip.cost end
 end
 return a.index<b.index
end
function ns:CoachBackups(knownOnly)
 local s=self.farmSession
 if not s or not s.zoneRun or s.closed then return {},"Choose Track run in Coach > Zones first." end
 if not self.db.settings.record or not self.db.settings.bundled or not self:FieldReady()
  or self.fieldIndex.digest~=s.zoneRun.digest then return {},"Check recording and the matching Data addon." end
 local c=self:FarmProfile().coach
 local open={}
 for _,q in ipairs(c.items) do
  local need=q.qty-self.CoachHave(s,q.id)
  if need>0 then open[q.id]=need end
 end
 if not next(open) then return {},"All zone targets met." end
 local routes,_,message=self:CoachCompare()
 if #routes==0 then return {},message end
 local legs={}
 for i,leg in ipairs(s.zoneRun.legs) do
  local ids={}
  for _,id in ipairs(leg.ids) do if open[id] then ids[#ids+1]=id end end
  if #ids>0 then legs[#legs+1]={map=leg.map,index=i,ids=ids} end
 end
 local base=self:CoachZoneQuote(routes,legs)
 local rows,possible={},0
 for i,leg in ipairs(legs) do
  local steps,why,trip,missing=self:CoachZones({[leg.map]=true},knownOnly,routes)
  local row={index=leg.index,map=leg.map,steps=steps,trip=trip,missing=missing,
   possible=#steps>0,options=base.legs[i].options,base=base}
  rows[i]=row
  if row.possible then
   possible=possible+1
   local names={}
   for j,step in ipairs(steps) do names[j]=zone(step.map) end
   row.rowAction="Preview"
   row.label="Skip "..zone(leg.map)
   row.sub=table.concat(names," > ")
   row.info={"Tracked   "..summary(base),"Backup   "..summary(trip)}
   if base.unknown==0 and trip.unknown==0 then
    row.secondsSaved=base.seconds-trip.seconds
    row.costSaved=base.cost-trip.cost
    local dt,dc=row.secondsSaved,row.costSaved
    local timeText=math.abs(dt)<1 and "Same time" or fmt("%ds %s",math.floor(math.abs(dt)+.5),dt>0 and "faster" or "slower")
    local fareText=math.abs(dc)<.5 and "same cost" or (cost(math.abs(dc))..(dc>0 and " less" or " more"))
    row.metric=timeText
    row.info[3]=timeText.."   /   "..fareText
   else
    row.metric=trip.unknown>0 and "Trip unknown" or fmt("~%.1f min",trip.seconds/60)
    row.info[3]="Travel difference unknown"
   end
   for j,step in ipairs(steps) do
    row.info[3+j]=fmt("%d. %s   %s",j,names[j],step.metric)
   end
  else
   row.rowAction="View"
   row.reason=why
   row.label="Keep "..zone(leg.map)
   row.metric=missing and "Only source" or "Travel limit"
   row.sub=missing and ("Only mapped zone for "..table.concat(missing,", ")) or why
   row.info={missing and "No other mapped zone for" or "No replacement fits this filter."}
   if missing then
    for _,id in ipairs(missing) do
     row.info[#row.info+1]=fmt("%d left   %s (%d)",open[id],self:ItemName(id) or "Item",id)
    end
   else
    row.info[2]=knownOnly and "Check Trip or clear Known only." or "Check Trip or extend your time."
   end
   row.info[#row.info+1]=fmt("%d matching routes here",row.options)
   row.info[#row.info+1]="View checks the tracked farm."
  end
 end
 table.sort(rows,rank)
 return rows,fmt("%d of %d zones can be skipped individually. Review before applying.",possible,#legs),base
end

function ns:MakeCoachBackups(ui,v,edited,back,openFarm)
 local strict=false
 local known,update,cancel,loops
 local function close()
  strict=false;known:Hide();update:Hide();cancel:Hide();loops:Hide()
 end
 local function refresh()
  if edited() then close();back();return ui:message("Apply your changes before comparing backups.") end
  local s=ns.farmSession
  if not s or not s.zoneRun then close();return back() end
  local run=s.zoneRun
  local rows,msg=ns:CoachBackups(strict)
  loops:SetShown(#rows>0)
  known:SetSelected(strict);known:Show();update:Show();cancel:Show()
  local function show(r)
   local sub=r.possible and "Estimated travel only" or "Remaining targets in this zone"
   ui:detail(r.label,sub,r.info)
  end
  local function review(r)
   if not ns.farmSession or ns.farmSession.zoneRun~=run then
    close();back();return ui:message("Tracking changed. Review your zones again.")
   end
   if r.possible then ns:ShowCoachRevision(r.map,strict)
   else openFarm(r.index) end
  end
  ui:list(rows,msg,"Preview",review,show)
  if #rows==0 then ui:detail("Zone backups","No comparison available",{msg,"Back returns to your checklist."}) end
 end
 known=v:button("Known only",532,84,function() strict=not strict;v:refresh() end,true)
 update=v:button("Refresh",619,65,function()v:refresh()end,true)
 loops=v:button("Loops",687,57,function()
  local r=ui.rows[ui.selected]
  if r then ns:ShowCoachLoops(r.index) end
 end,true)
 cancel=v:button("Back",747,56,back,true)
 close()
 return {refresh=refresh,close=close}
end
