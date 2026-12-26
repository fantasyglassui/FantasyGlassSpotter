-- Empty reports describe one player's visit. Keep at most twenty in the
-- current session so changing routes does not reset the five-minute window.
local _,ns=...
local fmt=string.format
local function near(a,b,w,h,radius)
 return ((a.x-b.x)*w)^2+((a.y-b.y)*h)^2<=radius^2
end
local function current(q,key,map,t)
 return q.plan==key and q.map==map and t>=q.t and t-q.t<300
end
function ns:CoachReportEmpty(s,profile,map,p,w,h,t)
 local list=s.stopReports or {}
 s.stopReports=list
 for _,q in ipairs(list) do
  if current(q,profile.key,map,t) and near(q,p,w,h,25) then
   if q.allowed then
    q.allowed=nil
    s.reportRevision=(s.reportRevision or 0)+1
    return "Detour exclusion restored for the original five-minute window."
   end
   return "Already marked here during the last five minutes."
  end
 end
 table.insert(list,1,{plan=profile.key,map=map,x=p.x,y=p.y,t=t})
 list[21]=nil
 s.reportRevision=(s.reportRevision or 0)+1
end

function ns.CoachExclusions(s,key,map)
 local reports,expires={},nil
 local t=GetTime()
 for _,q in ipairs(s.stopReports or {}) do
  if not q.allowed and current(q,key,map,t) then
   reports[#reports+1]=q
   expires=math.min(expires or math.huge,q.t+300)
  end
 end
 return reports,expires
end

function ns:CoachDetourState(model)
 local m=model.memo
 local reports,expires=ns.CoachExclusions(m.session,m.route.coachPlan,model.map)
 model.reports,model.expires=reports,expires
 model.reportRevision=m.session.reportRevision
 model.blocked=0
 for i,row in ipairs(model.rows) do
  for _,q in ipairs(reports) do
   if near(q,model.preview[i],m.w,m.h,60) then
    row.untilTime=math.max(row.untilTime or 0,q.t+300)
   end
  end
  row.excluded=row.untilTime~=nil
  if row.excluded then
   row.info[#row.info+1]="Avoided by Detour. Hover for time."
   if row.left>0 then model.blocked=model.blocked+1 end
  end
  if row.left>0 and not model.expired then
   row.rowAction=row.excluded and "Allow" or "Empty"
   if row.excluded then row.sub=row.sub.."   /   Avoided" end
  else row.rowAction="View" end
 end
end

-- The player may select the stop just visited after auto-advance.
function ns:CoachStopReport(model,row)
 local live,why=self:CoachLiveStops(model.memo)
 if not live then return why end
 local now=live.rows[row.index]
 if live.expired or live.order~=model.order or not now or now.left==0 or now.rowAction~=row.rowAction
  or live.reportRevision~=model.reportRevision then return "Progress changed. Check the selected stop again." end
 if not now.excluded then return self:CoachEmpty(row.index) end
 local m=live.memo
 for _,q in ipairs(live.reports) do
  if near(q,live.preview[row.index],m.w,m.h,60) then q.allowed=true end
 end
 m.session.reportRevision=(m.session.reportRevision or 0)+1
 return "Nearby pins allowed again. Your original empty report is kept."
end

function ns.CoachPinClear(p,reports,w,h)
 for _,q in ipairs(reports) do
  if near(p,q,w,h,60) then return false end
 end
 return true
end
function ns:CoachDetourPins(pins,ids,reports,w,h)
 local out,covered={},{}
 for _,p in ipairs(pins) do
  if ns.CoachPinClear(p,reports,w,h) then
   out[#out+1]=p
   for id in pairs(p.ids) do covered[id]=true end
  end
 end
 for _,id in ipairs(ids) do
  if not covered[id] then
   return nil,fmt("No unmarked pin for item %d. Choose Allow or wait for expiry.",id)
  end
 end
 return out
end

function ns:PreviewCoachDetour()
 local live,why=self:CoachLiveStops()
 if not live then return {},why end
 if live.expired then return {},"Time budget reached." end
 if live.finished then return {},"This zone is complete. Review the next farm." end
 if live.blocked==0 then return {},"Mark a needed stop Empty within 60 yards first." end
 local map,x,y=self.PlayerMapPos()
 if map~=live.map or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) then
  return {},"Return to the route zone to preview a detour."
 end
 local rows,msg=self:CoachLoops(live.index,false,true,nil,live.reports)
 local m=live.memo
 local valid={}
 for _,row in ipairs(rows) do
  -- A cluster's center can fall inside the avoided area even if all its
  -- source points are outside. Check the final waypoints independently.
  local safe=not row.active
  for _,p in ipairs(row.preview) do
   if not ns.CoachPinClear(p,live.reports,m.w,m.h) then safe=false;break end
  end
  if safe then
   row.detour={route=m.route,source=m.source,order=live.order,idx=live.idx,
    revision=live.reportRevision,expires=live.expires}
   row.title="Detour   /   "..#row.preview..(#row.preview==1 and " stop" or " stops")
   valid[#valid+1]=row
  end
 end
 if #rows==0 then return {},msg,live end
 if #valid==0 then return {},"No replacement outside the marked areas. Try Allow.",live end
 return valid,"Avoiding empty spots by 60 yd. Apply twice to switch."
end

function ns:CheckCoachDetour(row)
 local a=row.detour
 if GetTime()>=a.expires then return {},"An exclusion expired. Review the detour again." end
 local rows,msg=self:PreviewCoachDetour()
 if #rows==0 then return rows,msg end
 for _,fresh in ipairs(rows) do
  local b=fresh.detour
  if fresh.key==row.key and a.route==b.route and a.source==b.source and a.order==b.order
    and a.idx==b.idx and a.revision==b.revision and a.expires==b.expires then
   for id,amount in pairs(fresh.need) do
    if row.need[id]~=amount then return {},"Targets changed. Review the detour again." end
   end
   return {fresh}
  end
 end
 return {},"Route or exclusions changed. Review the detour again."
end
