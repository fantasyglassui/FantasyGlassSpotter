-- Compare the elapsed time to finish a fixed basket against the two estimates
-- shown at confirmation. The unplayed route is always a forecast.
local _,ns=...
local limit=12
local states={done="Completed",ended="Session ended",changed="Route changed",
 plan="Plan changed",speed="Speed changed",undo="Undone",away="Loot in transit",
 skipped="Entry skipped",paused="Route paused",reload="Session closed"}
local function valid(t)
 return type(t)=="number" and t>=0 and t<=1e11
end
local function clean(d)
 if type(d)~="table" or not states[d.state] or not ns.ValidID(d.map) or not ns.ValidID(d.origin)
  or type(d.name)~="string" or #d.name==0 or #d.name>180 or d.name:find("[|%c]")
  or not ns.FarmUInt(d.at,1e11) or d.at>time() or not valid(d.stay) or not valid(d.total)
  or not valid(d.travel) or not valid(d.left) or not valid(d.elapsed)
  or d.total>=d.stay or d.travel>d.total or d.total>d.left
  or (d.entry~=nil and (not valid(d.entry) or d.entry>d.elapsed))
  or not ns.FarmUInt(d.count,5) or d.count<1 or not ns.FarmUInt(d.met,d.count)
  or (d.state=="done" and (not d.entry or d.met~=d.count)) then return end
 return {sample=ns:CleanSwitchSample(d),map=d.map,origin=d.origin,name=d.name,state=d.state,at=d.at,stay=d.stay,
  total=d.total,travel=d.travel,left=d.left,elapsed=d.elapsed,entry=d.entry,count=d.count,met=d.met}
end
function ns:CleanSwitchResults(p,old)
 p.switchBuffer=old.switchBuffer~=false
 p.results={}
 if type(old.results)~="table" then return end
 for i=1,limit do
  local d=clean(old.results[i])
  if d then self:CleanSampleFlags(d,old.results[i]);p.results[#p.results+1]=d end
 end
end

local function finish(self,s,reason)
 local a=s.switchTrial
 if not a then return end
 s.switchTrial=nil
 if not self.db.settings.record then return end
 local d=a.data
 d.state=reason
 d.elapsed=math.max(0,GetTime()-a.start)
 local list=self:FarmProfile().results
 table.insert(list,1,d)
 list[limit+1]=nil
end
local function arrived(a)
 local map,x,y=ns.PlayerMapPos()
 if map~=a.data.map or not ns.ValidCoordinate(x) or not ns.ValidCoordinate(y) then return false end
 return ns.RouteSolver.yardsFn(map)(a.pin,{x=x,y=y})<=35
end
-- Only guidance changes need an order check. The five-second coach tick
-- and loot events check at most five targets, with no new polling frame.
function ns:UpdateSwitchResult(s,reason,atPin)
 local a=s and s.switchTrial
 if not a then return end
 if not self.db.settings.record then s.switchTrial=nil;return end
 self:CheckFarmBreak(s)
 local p,r,d=self:FarmProfile(),self.route,a.data
 local c=p.coach
 if a.plan~=c.key or a.minutes~=c.minutes or #c.items~=#a.items then return finish(self,s,"plan") end
 if a.bonus~=self.FarmBonus(p) then return finish(self,s,"speed") end
 if r~=a.route or r.mapID~=d.map or self.routeEditing then return finish(self,s,"changed") end
 if r.paused then return finish(self,s,"paused") end
 if r.lapSerial~=a.serial or r.stops~=a.stops then
  if self.LapCircuitKey(r,a.bonus)~=a.key then return finish(self,s,"changed") end
  a.serial,a.stops=r.lapSerial,r.stops
 end
 if not d.entry and r.idx~=a.index then return finish(self,s,"skipped") end
 local elapsed=math.max(0,GetTime()-a.start)
 if not d.entry and (atPin or arrived(a)) then d.entry=elapsed end
 local met=0
 for i,f in ipairs(a.items) do
  local q=c.items[i]
  if not q or q.id~=f.id or q.qty~=f.qty then return finish(self,s,"plan") end
  local have=self.CoachHave(s,f.id)
  if f.have<f.qty and have>f.have and (not d.entry or self.PlayerMapPos()~=d.map) then return finish(self,s,"away") end
  f.have=have
  if have>=f.qty then met=met+1 end
 end
 d.met=met
 if met==d.count then return finish(self,s,"done") end
 if reason then finish(self,s,reason) end
end
function ns:StartSwitchResult(s,b)
 finish(self,s,"changed")
 local p=self:FarmProfile()
 local c=p.coach
 local r=self.route
 local d={name=b.name,map=r.mapID,origin=b.ctx.map,at=time(),stay=b.ctx.stay,
  sample=self:SwitchSample(b),total=b.total,left=b.ctx.left,
  travel=b.travel+(b.forecast.enabled and b.forecast.trip or 0),count=#c.items,met=0}
 local a={data=d,start=GetTime(),plan=c.key,minutes=c.minutes,items={},bonus=self.FarmBonus(p),
  route=r,serial=r.lapSerial,stops=r.stops,index=r.idx,pin=r.stops[r.idx],key=b.q.key}
 for i,f in ipairs(c.items) do a.items[i]={id=f.id,qty=f.qty,have=self.CoachHave(s,f.id)} end
 s.switchTrial=a
 s.yieldUndo.result=d
 self:UpdateSwitchResult(s)
end
function ns:UndoSwitchResult(s,u)
 if not u.result then return end
 if s.switchTrial and s.switchTrial.data==u.result then finish(self,s,"undo") end
 if self.db.settings.record then u.result.state="undo" end
end
ns:OnChange(function()
 local s=ns.farmSession
 if s and s.switchTrial then
  if not ns.db.settings.record then s.switchTrial=nil
  elseif not ns.route then finish(ns,s,"changed") end
 end
end)

local function clock(t)
 t=math.floor(math.abs(t)+.5)
 return string.format("%d:%02d",math.floor(t/60),t%60)
end
local function margin(t,early,late)
 if math.abs(t)<.5 then return "on time" end
 return clock(t).." "..(t>0 and early or late)
end
local function describe(ui,row,timing)
 local d,a=row.d,row.live
 local elapsed=a and math.max(0,GetTime()-a.start) or d.elapsed
 local status=a and (d.entry and "Farming" or "Travelling") or states[d.state]
 local comparable=d.state=="done"
 local lines={status.."   /   "..d.met.." of "..d.count.." targets",
  "Elapsed   "..clock(elapsed).."   /   plan "..clock(d.total),
  "Entry   "..(d.entry and clock(d.entry) or "--").."   /   plan "..clock(d.travel),
  "Stay estimate   "..clock(d.stay),
  "Predicted saving   "..clock(d.stay-d.total)}
 if comparable or a then
  lines[6]="Vs stay   "..margin(d.stay-elapsed,a and "left" or "ahead","behind")
  lines[7]="Vs plan   "..margin(d.total-elapsed,a and "left" or "ahead","behind")
  lines[8]="Deadline   "..margin(d.left-elapsed,a and "left" or "early","late")
 else
  lines[6]="Excluded from comparisons."
 end
 if timing then
  local farm=d.total-d.travel
  lines={"Travel estimate   "..clock(d.travel),
   d.entry and ("Reached entry in   "..clock(d.entry)) or "Entry unconfirmed",
   d.entry and margin(d.travel-d.entry,"under estimate","over estimate") or "",
   "Farm estimate   "..clock(farm)}
  if d.entry then
   lines[5]="At farm   "..clock(elapsed-d.entry)
   if comparable then lines[6]=margin(farm-elapsed+d.entry,"under estimate","over estimate") end
  end
  lines[7]=d.sample and ("Buffer included   +"..clock(math.max(0,d.total-d.sample.trip-d.sample.farm))) or "Times are minutes and seconds."
  lines[8]="Select Timing to return."
 end
 ui:detail(d.name,ns.GetMapName(d.origin).." to "..ns.GetMapName(d.map),lines)
end
function ns:DrawSwitchResults(ui,v)
 local s=self.farmSession
 self:UpdateSwitchResult(s)
 local live=s and s.switchTrial
 local list=self:FarmProfile().results
 v.resultLive,v.resultHead,v.resultState=live,list[1],list[1] and list[1].state
 local rows={}
 local count,faster,onTime=0,0,0
 local function add(d,a)
  local sub=a and "In progress" or states[d.state]
  local metric=a and "Live" or clock(d.elapsed)
  if d.state=="done" then
   count=count+1
   if d.elapsed<d.stay then faster=faster+1 end
   if d.elapsed<=d.left then onTime=onTime+1 end
   sub=margin(d.stay-d.elapsed,"ahead of stay","behind stay")
   if not self:SampleAllowed(d) then sub=sub.."   /   Filtered" end
  end
  local when=date and date("%d %b %H:%M",d.at) or tostring(d.at)
  rows[#rows+1]={d=d,live=a,rowAction=d.state=="done" and "Samples" or nil,label=d.name,sub=when.."   /   "..sub,metric=metric}
 end
 if live then add(live.data,live) end
 for _,d in ipairs(list) do add(d) end
 if #rows==0 then
  ui:empty("Switch from Decide to start tracking. Recording must be enabled.")
  return ui:detail("Switch results","Current character",{"Complete your Coach targets","after reaching the entry pin.",
   "Elapsed time includes travel.","Staying is an estimate.","Last 12 switches retained."})
 end
 local msg=count==0 and "No completed comparisons yet. Times include travel." or
  string.format("%d of %d beat the stay estimate. %d met the deadline. Times include travel.",faster,count,onTime)
 local function show(row) describe(ui,row,v.timing) end
 local function open(row)
  if row.d.state=="done" then return self:ShowSwitchSamples(row.d) end
  show(row)
 end
 ui:list(rows,msg,"View",open,show)
end
function ns:TickSwitchResults(ui,v)
 local s=self.farmSession
 local h=self:FarmProfile().results[1]
 if v.resultLive~=(s and s.switchTrial) or v.resultHead~=h or v.resultState~=(h and h.state) then
  return v:refresh()
 end
 local row=ui.rows[ui.selected]
 if row and row.live then describe(ui,row,v.timing) end
end
