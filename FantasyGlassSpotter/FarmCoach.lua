-- Adaptive Farming Intelligence. Character-local, opt-in via a Coach plan.
-- A rate describes time on a route. It is never inserted into drop evidence.
local _,ns=...
local L=ns.L
-- trip types and timer tags stay English in code; translated where shown
local _={L["Here"],L["Direct"],L["Learned"],L["Entered"],L["Respawn"],L["Revisit"]}
local fmt=string.format
local function num(x,max) return type(x)=="number" and x>=0 and x<=max end
local function uint(x,max) return num(x,max) and x%1==0 end
local function plain(x,n) return type(x)=="string" and #x>0 and #x<=n and not x:find("[|%c]") end
local modes={Loot=true,Skin=true,Gather=true}
local function cell(x,y) return math.min(14,math.floor(x*15))+15*math.min(9,math.floor(y*10)) end
local function identity(mode,items)
 local ids={}
 for i,q in ipairs(items) do ids[i]=q.id end
 return mode.."/"..table.concat(ids,",")
end
local function tidy(t)
 if type(t)~="table" or #t==0 or #t>5 then return end
 local seen,list={},{}
 for i=1,#t do
  local v=t[i]
  if type(v)~="table" or not ns.ValidID(v.id) or not uint(v.qty,1000000) or v.qty==0 or seen[v.id] then return end
  list[i]={id=v.id,qty=v.qty};seen[v.id]=true
 end
 table.sort(list,function(a,b)return a.id<b.id end)
 return list
end
function ns:CleanCoach(p,old)
 local a=type(old.coach)=="table" and old.coach or {}
 local c={mode=modes[a.mode] and a.mode or "Loot",minutes=uint(a.minutes,180) and a.minutes>=5 and a.minutes or 30,
  items=tidy(a.items) or {},records={},cells={}}
 p.coach=c
 if #c.items>0 then c.key=identity(c.mode,c.items) end
 local now=time()
 for _,cells in ipairs({false,true}) do
  local t=cells and a.cells or a.records
  local out=cells and c.cells or c.records
  local n=0
  for k,r in pairs(type(t)=="table" and t or {}) do
   if plain(k,260) and type(r)=="table" and ns.ValidID(r.map) and uint(r.at,now) and
     now-r.at<=30*86400 and num(r.seconds,1e8) and uint(r.units,1e12) then
    if cells and plain(r.plan,80) and uint(r.bin,149) and k==r.plan.."/"..r.map.."/"..r.bin and num(r.value,1e22) and
      uint(r.missing,1e12) and uint(r.empty,1e7) and uint(r.lastEmpty,now) then
     out[k]={map=r.map,plan=r.plan,bin=r.bin,at=r.at,seconds=r.seconds,units=r.units,value=r.value,
      missing=r.missing,empty=r.empty,lastEmpty=r.lastEmpty}
    elseif not cells and plain(r.plan,80) and plain(r.source,165) and plain(r.label,160) and
      k==r.plan.."/"..r.map.."/"..r.source and r.seconds>=60 and num(r.best,1e12) then
     out[k]={map=r.map,at=r.at,seconds=r.seconds,units=r.units,plan=r.plan,source=r.source,label=r.label,best=r.best}
    end
    if out[k] then n=n+1 end
    if n>=(cells and 384 or 128) then break end
   end
  end
 end
 self:CleanCoachPlanning(c,a)
end
function ns:CoachPlan(text,minutes,mode)
 local c=self:FarmProfile().coach
 mode=mode or c.mode
 local m=tonumber(minutes)
 if not uint(m,180) or m<5 then return false,L["Choose 5 to 180 minutes."] end
 if not modes[mode] or not plain(text,200) then return false,L["Enter up to five IDs and amounts, e.g. 2589x40."] end
 if not self.db.settings.bundled or not self:EnsureData() or not self:FieldReady() then return false,L["Enable the matching Data addon and bundled data."] end
 local list={}
 for token in (text..","):gmatch("([^,]*),") do
  local id,q=token:match("^%s*(%d+)%s*[xX*]%s*(%d+)%s*$")
  if not id then id=token:match("^%s*(%d+)%s*$");q="1" end
  id=tonumber(id)
  if not self.ValidID(id) then return false,L["Use item IDs, e.g. 2589x40,2592x10."] end
  local found=false
  if mode=="Gather" then
   for name in pairs(self.foreverNodes) do
    local d=self.nodes[name]
    if d and d[3]==id then found=true;break end
   end
  else
   local data=mode=="Skin" and self.foreverSkinning or self.foreverLoot
   for npc in pairs(data[id] or {}) do if self.foreverSpawns[npc] then found=true;break end end
  end
  if not found then return false,fmt(L["No mapped %s source for item %d."],L[mode],id) end
  list[#list+1]={id=id,qty=tonumber(q)}
 end
 list=tidy(list)
 if not list then return false,L["Use 1 to 5 distinct IDs, amounts 1 to 1,000,000."] end
 local key=identity(mode,list)
 local changed=key~=c.key
 if not changed then
  for i,q in ipairs(list) do if c.items[i].qty~=q.qty then changed=true;break end end
 end
 if c.checkpoint and (changed or m~=c.minutes) then c.checkpoint=nil end
 c.key,c.items,c.minutes,c.mode=key,list,m,mode
 local s=self.farmSession
 if s then
  if changed then s.zoneRun=nil;s.zoneStep=nil;s.zoneUndo=nil end
  s.coach=nil;s.coachMute=nil
  if s.coachTrip and s.coachTrip.route.coachPlan~=key then s.coachTrip=nil end
  self:CoachTick(s,true)
 end
 return true,L["Plan set. Progress uses this session's personal loot."]
end
function ns:CoachProgress()
 local c=self:FarmProfile().coach
 local s=self.farmSession
 local done,lines,ids=0,{},{}
 for _,q in ipairs(c.items) do
  local have=self.CoachHave(s,q.id)
  if have>=q.qty then done=done+1 else ids[#ids+1]=q.id end
  lines[#lines+1]=fmt("%s   %d / %d",self:ItemName(q.id) or q.id,have,q.qty)
 end
 local left=math.max(0,c.minutes*60-self.CoachElapsed(s))
 return done,lines,ids,left
end
local function area(c,map,x,y,create)
 local bin=cell(x,y)
 local k=c.key.."/"..map.."/"..bin
 local r=c.cells[k]
 if not r and create then
  ns.FarmKeep(c.cells,k,384)
  r={map=map,plan=c.key,bin=bin,at=math.floor(time()),seconds=0,units=0,value=0,missing=0,empty=0,lastEmpty=0}
  c.cells[k]=r
 end
 return r
end
local function allowed()
 local s=ns.db.settings
 return s.record and s.bundled and ns:FarmProfile().coach.key
end
-- Only identifiable, supported routes can build a source comparison.
local function context(c)
 local r=ns.route
 if not r or r.paused or ns.routeEditing then return end
 local map,x,y=ns.PlayerMapPos()
 if not map or r.mapID~=map or not ns.ValidCoordinate(x) or not ns.ValidCoordinate(y) then return end
 local source
 if r.coachPlan==c.key then source=r.coachSource
 elseif #c.items==1 then
  local id=c.items[1].id
  if c.mode=="Gather" then
   local d=ns.nodes and ns.nodes[r.node]
   if d and d[3]==id and (ns.foreverNodes[r.node] or {})[map] then source="g"..r.node end
  elseif r.npc then
   local t=c.mode=="Skin" and ns.foreverSkinning or ns.foreverLoot
   if t and (t[id] or {})[r.npc] and (ns.foreverSpawns[r.npc] or {})[map] then source="m"..r.npc end
  end
 end
 if not source or #source>165 then return end
 return c.key.."/"..map.."/"..source,map,x,y,source
end
local function start(c,k,map,source,t)
 local r=c.records[k]
 return {key=k,map=map,source=source,route=ns.route,at=t,secs=0,units=0,windows={},counts={},basePaces=ns.CoachBaseRates(r),empty={},nextCheck=t+300,
  baseline=r and r.seconds>=600 and r.units>0 and r.units*3600/r.seconds or nil}
end
local function recent(a)
 local sum,seconds=0,0
 for _,v in ipairs(a.windows) do sum=sum+v.units;seconds=seconds+v.secs end
 if seconds>0 then return sum*3600/seconds end
end
function ns:CoachTick(s,force)
 if not s or s~=self.farmSession or s.closed then return end
 local t=GetTime()
 if not force and t<(s.nextCoach or 0) then return end
 s.nextCoach=t+5
 if s.switchTrial then self:UpdateSwitchResult(s)
 elseif self.CheckFarmBreak then self:CheckFarmBreak(s) end
 if s.breakActive then return end
 if not allowed() then s.coach=nil;s.coachTrip=nil;s.coachReturns=nil;return end
 local c=self:FarmProfile().coach
 if s.coachReturns then self:CoachReturnTick(c,s,t) end
 if s.zoneRun then self:CoachRunTick(c,s,t) end
 if s.coachTrip and self:CoachInTransit(s,t) then s.coach=nil;return end
 local k,map,x,y,source=context(c)
 local a=s.coach
 if not k then s.coach=nil;return end
 if not a or a.key~=k or a.route~=self.route or t<a.at or t-a.at>15 then
  s.coach=start(c,k,map,source,t);return
 end
 if a.split then self:CoachSplitTick(c,s,a,t) end
 local dt=t-a.at
 if dt<=0 then return end
 a.at=t;a.secs=a.secs+dt
 local region=area(c,map,x,y,true)
 region.seconds=region.seconds+dt;region.at=math.floor(time())
 if a.secs<60 then return end
 table.insert(a.windows,1,{units=a.units,secs=a.secs,counts=a.counts});a.windows[6]=nil
 local r=c.records[k]
 if not r then
  self.FarmKeep(c.records,k,128)
  r={map=map,source=source,plan=c.key,label=plain(self.route.label,160) and self.route.label or L["Farm route"],
     seconds=0,units=0,best=0}
  c.records[k]=r
 end
 r.seconds=r.seconds+a.secs;r.units=r.units+a.units;r.at=math.floor(time())
 self.CoachCloseWindow(a,r)
 a.units,a.secs=0,0
 a.rate=recent(a)
 if #a.windows==5 then r.best=math.max(r.best,a.rate) end
 if not a.baseline and r.seconds>=600 and r.units>0 then
  a.baseline=r.units*3600/r.seconds
  a.eligibleAt=t+300
 end
 if not a.split and self.CoachSlow(c,s,a) and t>=a.nextCheck and t>=(s.coachMute or 0) then
  a.nextCheck=t+300
  local _,summary=self:CoachCompare()
  if summary and summary.suggest then
   if summary.points then
    self:Print(fmt(L["Coach   %s could cover %.0f more percentage points of your list. /fgs coach"],summary.suggest.title,summary.points))
   else
    self:Print(fmt(L["Coach   %.1f/h now vs %.1f/h usual. %s looks better. /fgs coach to compare."],a.rate,a.baseline,summary.suggest.title))
   end
  elseif summary and summary.pressure then
   self:Print(L["Coach   Repeated empty stops and slower yield. Possible competition or a slow respawn. /fgs coach"])
  end
 end
end
function ns:CoachLoot(s,id,qty)
 if not s or not allowed() then return end
 local c=self:FarmProfile().coach
 local match=false
 for _,q in ipairs(c.items) do if q.id==id then match=true;break end end
 if not match then return end
 self:CoachTick(s,true)
 local a=s.coach
 if not a then return end
 local k,map,x,y=context(c)
 if k~=a.key then return end
 a.units=a.units+qty
 a.counts[id]=(a.counts[id] or 0)+qty
 local r=area(c,map,x,y,true)
 r.units=r.units+qty;r.at=math.floor(time())
 local sale=self:FarmSale(id)
 if sale.best then r.value=r.value+qty*sale.best else r.missing=r.missing+qty end
end
function ns:CoachEmpty(index)
 local s=self.farmSession
 if not s or not allowed() then return L["Start a session and enable recording with a Coach plan."] end
 self:CoachTick(s,true)
 local a=s.coach
 if not a then return "Use a matching active route in this zone." end
 local p=self.route.stops[index or self.route.idx]
 local map,x,y=self.PlayerMapPos()
 if not p or not map or map~=a.map or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) then return "Player position unavailable." end
 local w,h=self.MapYards(map)
 if not w or not h or ((p.x-x)*w)^2+((p.y-y)*h)^2>60^2 then return "Move within 60 yards of the selected stop." end
 local t=GetTime()
 local note=self:CoachReportEmpty(s,self:FarmProfile().coach,map,p,w,h,t)
 if note then return note end
 table.insert(a.empty,1,{t=t,x=p.x,y=p.y});a.empty[21]=nil
 local r=area(self:FarmProfile().coach,map,p.x,p.y,true)
 r.empty=r.empty+1;r.at=math.floor(time());r.lastEmpty=r.at
 return L["Empty stop recorded. Your route is unchanged."]
end
function ns:CoachStay()
 if not self.farmSession then return "No session running." end
 self:CancelCoachSplit()
 self.farmSession.coachMute=GetTime()+600
 return L["Staying here. Advice muted for 10 minutes."]
end

local function gatherPlans(c,ids)
 local zones,rows={},{}
 local wanted={}
 for _,id in ipairs(ids) do wanted[id]=true end
 for name,maps in pairs(ns.foreverNodes) do
  local d=ns.nodes[name]
  local id=d and d[3]
  if wanted[id] then
   for map,flat in pairs(maps) do
    if #flat>=2 then
     if #ids==1 then
      rows[#rows+1]={map=map,nodes={name},coverage=1,spots=#flat/2}
     else
      local r=zones[map] or {map=map,nodes={},seen={},coverage=0,spots=0}
      zones[map]=r
      if not r.seen[id] then r.seen[id]=true;r.coverage=r.coverage+1 end
      r.nodes[#r.nodes+1]=name;r.spots=r.spots+#flat/2
     end
    end
   end
  end
 end
 for _,r in pairs(zones) do table.sort(r.nodes);rows[#rows+1]=r end
 return rows
end
local function eachFlat(r,fn)
 if r.nodes then
  for _,name in ipairs(r.nodes) do fn(ns.foreverNodes[name][r.map]) end
 else
  for _,id in ipairs(r.npcs) do fn(ns.foreverSpawns[id][r.map]) end
 end
end
function ns:CoachPoints(r)
 if not r.nodes then return self:FarmPlanPoints(r) end
 local out={}
 eachFlat(r,function(f)
  for i=1,#f-1,2 do out[#out+1]={x=f[i]/100,y=f[i+1]/100,nativeForever=true} end
 end)
 return out
end
local function nearest(r,x,y,w,h)
 local best=math.huge
 eachFlat(r,function(f)
  for i=1,#f-1,2 do
   local d=((x-f[i]/100)*w)^2+((y-f[i+1]/100)*h)^2
   if d<best then best=d end
  end
 end)
 if best<math.huge then return math.sqrt(best) end
end
-- Only use fresh minutes from the current plan and route.
function ns:CoachLive(c,s)
 local a=s and s.coach
 if not a or s.closed or s.coachTrip or a.route~=self.route or not allowed() then return end
 local age=GetTime()-a.at
 if age>=0 and age<=15 and a.key==context(c) then return a end
end
function ns.CoachGapText(need,projected,left)
 if need==0 then return "Done" end
 if left<=0 then return need.." short" end
 if projected==nil then return need.." left" end
 local gap=need-projected
 if gap<=0 then return "On pace" end
 if gap<1 then return "<1 short" end
 return fmt("~%d short",math.floor(gap+.5))
end

-- No farm database scan or price lookups on a live pace refresh.
function ns:CoachPace()
 local c,s=self:FarmProfile().coach,self.farmSession
 local rows={}
 if not c.key then return rows,"Set a plan with /fgs coach." end
 local left=math.max(0,c.minutes*60-self.CoachElapsed(s))
 local a=self:CoachLive(c,s)
 local rates=a and a.paces
 local f=left>0 and self.CoachForecast(c.items,s,rates,left) or nil
 local open=0
 for _,q in ipairs(c.items) do
  local have=self.CoachHave(s,q.id)
  local need=math.max(0,q.qty-have)
  local rate=rates and (rates[q.id] or 0)
  local expected=f and f.byItem[q.id]
  local r={id=q.id,qty=q.qty,have=have,need=need,rate=rate,expected=expected,
   name=self:ItemName(q.id) or ("Item "..q.id),focus=f and f.focus==q.id}
  if need>0 then
   open=open+1
   if left>0 then r.required=need*3600/left end
   if rate and rate>0 then r.eta=need*3600/rate end
   if expected then r.gap=need-expected end
  end
  r.status=self.CoachGapText(need,expected,left)
  rows[#rows+1]=r
 end
 local msg
 if open==0 then msg="All targets complete"
 elseif left<=0 then msg="Time budget reached"
 elseif not s then msg=c.checkpoint and "Resume to restore progress" or "Start a session for live pace"
 elseif not self.db.settings.record then msg="Recording off"
 elseif not self.db.settings.bundled then msg="Bundled data off"
 elseif s.coachTrip then msg="Traveling to the farm"
 elseif not a then msg="Follow a matching route in this zone"
 elseif not rates then msg="Waiting for one full minute"
 elseif f.focus then msg="Largest gap   "..(self:ItemName(f.focus) or f.focus)
 else msg="All remaining targets on pace" end
 return rows,msg,left,f,a and #a.windows or 0
end
function ns:PrintCoachPace()
 local rows,msg,left,_,minutes=self:CoachPace()
 self:Print(left and fmt("%s   %s left   %d full samples",msg,self.FormatDuration(left),minutes) or msg)
 for _,r in ipairs(rows) do
  local pace=r.required and fmt("   Need %.1f/h",r.required) or ""
  if r.required and r.rate then pace=pace..fmt("   Now %.1f/h",r.rate) end
  self:Print(fmt("%s   %d/%d   %s%s",r.name,r.have,r.qty,r.status,pace))
 end
end
function ns:CoachCompare()
 local p=self:FarmProfile()
 local c,s=p.coach,self.farmSession
 local done,lines,ids,left=self:CoachProgress()
 local stat={left=left,done=done,lines=lines,remaining=#ids}
 if not c.key then return {},stat,"Enter item IDs and quantities, e.g. 2589x40. Choose Set plan." end
 if not self.db.settings.bundled or not self:EnsureData() or not self:FieldReady() then return {},stat,"Enable matching community data to compare." end
 if #ids==0 then return {},stat,"Shopping list complete. Your session continues." end
 if left<=0 then return {},stat,"Time budget reached. Stop the session or extend your plan." end
 local here,x,y=self.PlayerMapPos()
 local w,h
 if here then w,h=self.MapYards(here) end
 local a=self:CoachLive(c,s)
 if a then
  stat.current=a.key;stat.rate=a.rate;stat.baseline=a.baseline
  local reports=0
  for _,q in ipairs(a.empty) do if GetTime()-q.t<300 then reports=reports+1 end end
  stat.reports=reports
  stat.slow=self.CoachSlow(c,s,a)
  stat.pressure=stat.slow and reports>=2
 end
 local rows,why
 if c.mode=="Gather" then rows=gatherPlans(c,ids)
 else rows,why=self:BuildFarmPlan(table.concat(ids,","),c.mode=="Skin","Smart") end
 self:CoachAlternatives(c,ids,rows)
 self:CoachSpecialists(c,ids,rows)
 local top
 local sale
 local outstanding=#c.items==1 and c.items[1].qty-self.CoachHave(s,c.items[1].id)
 for _,r in ipairs(rows) do
  -- RankFarmSources.rate is a per-attempt drop fraction. Never use it
  -- as timed evidence, even for a provisional travel projection.
  r.dropFraction,r.rate=r.rate,nil
  local names=r.nodes or r.npcs
  local single=#names==1
  local label=single and (r.nodes and names[1] or self:NpcName(names[1]) or (L["NPC "]..names[1])) or L["Combined route"]
  r.source=(r.nodes and "g" or "m")..table.concat(names,",")
  r.key=c.key.."/"..r.map.."/"..r.source
  r.origin=here;r.active=r.key==stat.current
  if not single then label=label.." ("..#names..")" end
  r.title=label
  local record=c.records[r.key]
  if self.db.settings.record and record and time()-record.at<=30*86400 then
   r.minutes=record.seconds/60
   r.rate=record.units*3600/record.seconds
   r.qualified=record.seconds>=600
  end
  if here==r.map and w and h and self.ValidCoordinate(x) and self.ValidCoordinate(y) then
   local yards=r.active and 0 or r.range or nearest(r,x,y,w,h)
   r.travel=yards and yards/self.FarmSpeed(p)
   r.cost=yards and yards*p.cost/1000
   r.tripType=r.active and "Here" or "Direct"
  elseif here and here~=r.map then
   r.travel,r.cost,r.tripType=self:CoachTripEstimate(here,r)
  end
  if r.travel and #c.items==1 then
    local duration=math.max(0,left-r.travel)
    local pace=r.rate
    if r.active then pace=stat.rate end
    if pace then r.expected=math.min(outstanding,pace*duration/3600) end
    if pace and pace>0 then r.eta=r.travel+outstanding*3600/pace end
    if r.expected then
     sale=sale or self:FarmSale(c.items[1].id)
     if sale.best then r.gold=(r.expected*sale.best-r.cost)/10000 end
    end
    local beatsCost=r.cost==0 or (r.gold and sale and sale.best and stat.rate and r.gold>stat.rate*left/3600*sale.best/10000)
    if stat.slow and beatsCost and not r.active and r.qualified and duration>=120 and
      r.expected>=stat.rate*left/3600*1.15+1 and (not top or r.expected>top.expected or
      (r.expected==top.expected and (r.eta<top.eta or (r.eta==top.eta and r.key<top.key)))) then top=r end
  end
  r.label=label
  r.sub=fmt(L["%s   %d/%d targets   %s"],self.GetMapName(r.map),r.coverage,#ids,
    r.active and L["Here"] or r.travel and fmt(L["~%.1f min away"],r.travel/60) or (r.tripType and L[r.tripType] or L["Travel unknown"]))
  r.metric=r.expected and fmt(L["~%.1f units"],r.expected) or r.rate and fmt(L["%.1f/h"],r.rate) or
   r.units and fmt("%.1f / 100",r.units) or fmt(L["%d pins"],r.spots)
 end
 stat.muted=s and (s.coachMute or 0)>GetTime()
 if #c.items>1 then self:CoachBasket(stat,c,s,a,rows) end
 if top and not stat.muted then
  stat.suggest=top
  top.label=L["Try  "]..top.label
  stat.gain=math.min(outstanding,top.expected)-stat.rate*left/3600
  if stat.rate>0 then stat.gainPercent=stat.gain*360000/(stat.rate*left) end
 end
 table.sort(rows,function(a,b)
  if a==b then return false end
  if a==stat.suggest or b==stat.suggest then return a==stat.suggest end
  if a.coverage~=b.coverage then return a.coverage>b.coverage end
  if (a.travel and a.travel>=left or false)~=(b.travel and b.travel>=left or false) then return b.travel and b.travel>=left or false end
  if (a.travel~=nil)~=(b.travel~=nil) then return a.travel~=nil end
  if (a.qualified or false)~=(b.qualified or false) then return a.qualified==true end
  if a.forecast and b.forecast then
   if a.forecast.lowest~=b.forecast.lowest then return a.forecast.lowest>b.forecast.lowest end
   if a.forecast.score~=b.forecast.score then return a.forecast.score>b.forecast.score end
  end
  if (a.expected or -1)~=(b.expected or -1) then return (a.expected or -1)>(b.expected or -1) end
  if (a.smartScore or 0)~=(b.smartScore or 0) then return (a.smartScore or 0)>(b.smartScore or 0) end
  if a.travel and a.travel~=b.travel then return a.travel<b.travel end
  return a.key<b.key
 end)
 local msg=stat.points and fmt(L["Switch estimate   +%.0f percentage points of list"],stat.points)
  or stat.suggest and fmt(L["Switch estimate   +%.1f units after travel"],stat.gain)
  or stat.muted and L["Advice muted"] or stat.slow and L["Slower than usual. No proven upgrade."]
  or stat.current and L["Building or tracking your pace"] or L["Choose a route and start a session"]
 if not self.db.settings.record then msg=L["Recording off. No timed projections."] end
 if s and s.coachTrip then msg=fmt(L["Traveling to %s. Rate sampling paused."],self.GetMapName(s.coachTrip.dest))
 elseif stat.pressure then msg=L["Possible pressure   /   "]..msg end
 return rows,stat,why or fmt(L["%s    %.1f min left"],msg,left/60)
end
function ns:StartCoachSource(r,pts)
 local old=self.route
 local node=r.nodes
 if node and #node==1 then node=node[1] end
 self:StartRoute({[r.map]=pts},r.title,{mapID=r.map,wholeZone=true,node=node,
  kind=node and "node" or r.npc and "mob" or "item",npc=r.npc})
 if self.route==old or not self.route then return false,"Could not start this route." end
 self.route.coachPlan=self:FarmProfile().coach.key
 self.route.coachSource=r.source
 self.route.savedOrder=nil
 self:CheckpointFarmRoute()
 local s=self.farmSession
 if s then
  s.comparison=nil;s.coachMute=nil
  self:BeginCoachTrip(s)
  self:CoachTick(s,true)
 end
 return true,"Route started. Session progress kept."
end
function ns:CoachSwitch(key,expectedOrigin,preview)
 if expectedOrigin and expectedOrigin~=self.PlayerMapPos() then return false,"Zone changed. Compare again." end
 local rows=self:CoachCompare()
 for _,r in ipairs(rows) do
  if r.key==key then
   if r.active then return false,"Already on this route." end
   if preview and (r.tripType~=preview.tripType or (r.travel~=nil)~=(preview.travel~=nil)
      or r.travel and math.abs(r.travel-preview.travel)>5 or
      r.tripType~="Direct" and (r.travel~=preview.travel or r.cost~=preview.cost)) then
    return false,"Travel changed. Check the refreshed trip and preview again."
   end
   local pts=self:CoachPoints(r)
   if #pts==0 or (r.travel and r.travel>=select(4,self:CoachProgress())) then return false,"No usable stops within the time budget." end
   return self:StartCoachSource(r,pts)
  end
 end
 return false,L["Plan changed. Compare again."]
end

-- Mob timings require verified local kills. Node intervals measure when
-- this player returned successfully and cannot establish exact respawns.
local function forecast(r,p)
 if r.npc then
  local k=ns:LastKillNear(r.npc,r.mapID,p.x,p.y)
  if k and k.verified and ns.Now()>=k.t then
   local med,n,mad=ns:LocalRespawnEstimate(r.npc,r.mapID,p.x,p.y)
   if med and n>=3 then return math.max(0,med-(ns.Now()-k.t)),n,mad>med*.35,"Respawn" end
  end
 elseif r.node then
  local w,h=ns.MapYards(r.mapID)
  if not w or not h then return end
  local best,d=nil,35^2
  for _,q in ipairs(ns:FarmProfile().finds) do
   if q.map==r.mapID and q.node==r.node and #q.gaps>=3 then
    local dd=((q.x-p.x)*w)^2+((q.y-p.y)*h)^2
    if dd<=d then d=dd;best=q end
   end
  end
  if best and best.at<=time() then
   local med=ns:FieldEstimate(best)
   local lo,hi=math.huge,0
   for _,v in ipairs(best.gaps) do lo=math.min(lo,v);hi=math.max(hi,v) end
   return math.max(0,best.at+med-time()),#best.gaps,hi-lo>med,"Revisit"
  end
 end
end
ns.CoachStopDelay=forecast
function ns:CoachTimers()
 local r=self.route
 local rows={}
 if not r then return rows end
 for i,p in ipairs(r.stops) do
  local delay,n,variable,tag=forecast(r,p)
  if delay then
   rows[#rows+1]={label=fmt(L["%s   Stop %d"],L[tag],i),sub=fmt(L["%.1f, %.1f    %d local intervals   %s"],
     100*p.x,100*p.y,n,variable and L["Variable"] or n>=6 and L["Moderate"] or L["Limited"]),
    metric=variable and L["Uncertain"] or delay>0 and self.FormatDuration(delay) or L["Check now"],point=p,
    map=r.mapID,delay=delay,idx=i,variable=variable,tag=tag}
  end
 end
 table.sort(rows,function(a,b)if a.delay==b.delay then return a.idx<b.idx end return a.delay<b.delay end)
 return rows
end
-- Manual, bounded lookahead. Defer stops without removing or saving them.
function ns:CoachRerank()
 local r=self.route
 local c=self:FarmProfile().coach
 if not r or not allowed() or not context(c) then return L["Use a matching active route with recording on."] end
 local map,x,y=self.PlayerMapPos()
 local w,h=self.MapYards(map)
 if not w or not h then return "Map scale unavailable." end
 local speed=self.FarmSpeed(self:FarmProfile())
 local first=r.stops[r.idx]
 local dist=self.RouteSolver.yardsFn(map)
 local winner,best=r.idx,math.huge
 for i=r.idx,math.min(#r.stops,r.idx+12) do
  local p=r.stops[i]
  local a=area(c,map,p.x,p.y)
  local wait,_,variable=forecast(r,p)
  local travel=math.sqrt(((x-p.x)*w)^2+((y-p.y)*h)^2)/speed
  local penalty=math.max(0,(p.avoidUntil or 0)-GetTime())
  local sample=self.farmSession and self.farmSession.coach
  if sample and sample.route==r then
   for _,report in ipairs(sample.empty) do
    if GetTime()-report.t<300 and dist(p,report)<=25 then penalty=math.max(penalty,60) end
   end
  end
  local reward=a and a.seconds>=120 and math.min(30,a.units*60/a.seconds*5) or 0
  local d=dist(p,first)/speed
  local score=math.max(travel,penalty,not variable and wait or 0)+d*.25-reward
  if score+2<best then best,winner=score,i end
 end
 if winner==r.idx then return L["Your current stop still ranks first."] end
 local order={}
 for i,v in ipairs(r.stops) do order[i]=v end
 table.insert(order,r.idx,table.remove(order,winner))
 self.farmLoop=nil;r.stops=order
 r.length=self.RouteSolver.loopLength(order,self.RouteSolver.yardsFn(map))
 r.edges,r.edgeIndex=nil,nil;r.loopTerrainStatus="Coach order"
 self:RefreshFarmGuidance()
 return L["Next stop updated. Saved routes are unchanged."]
end
