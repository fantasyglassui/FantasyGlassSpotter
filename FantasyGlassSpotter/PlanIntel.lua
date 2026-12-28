-- The Plan page reads one set of source or timing results at a time. Filtering
-- never rescans spawns, requests prices, runs the route solver or changes a plan.
local _,ns=...
local fmt,clock=string.format,ns.RunTime
local function zone(map) return ns.GetMapName(map) or ("Map "..map) end
local function title(id) return ns:ItemName(id) or ("Item "..id) end
local function timeText(t) return t and clock(t) or "Unknown" end
local function price(c)
 if not c then return "--" end
 return (c<0 and "-" or "")..ns.LiveMoney(math.abs(c))
end
local function budget(m,left)
 if not left then return "--" end
 if m.travel and m.travel>=left then return "Trip too long" end
 if not m.total then return "--" end
 local room=left-m.total
 return clock(math.abs(room))..(room<0 and " over" or " spare")
end
local function duration(m)
 if m.total then return "~"..clock(m.total) end
 return "--"
end

-- Loading a library entry uses stop one, unlike a timed switch which uses
-- the entry selected by the switch engine. Never substitute a nearby pin.
local function savedTrip(self,r,book)
 local def=r.def
 if not book.map then return end
 if def.mapID==book.map then
  if not book.w or not book.h or not self.ValidCoordinate(book.x) or not self.ValidCoordinate(book.y) then return end
  local pt=def.stops[1]
  local yards=math.sqrt(((book.x-pt.x)*book.w)^2+((book.y-pt.y)*book.h)^2)
  return yards/book.speed,yards*book.cost/1000,"Direct"
 end
 local source=def.coachPlan==book.plan and def.coachSource
 local t,c,b=self:CoachTripEstimate(book.map,{map=def.mapID,source=source or ""})
 if source or b=="Entered" then return t,b=="Entered" and c or nil,b end
end

local function source(row,book,m)
 local a=book.stat
 m.key=row.key;m.map=row.map;m.travel=row.travel;m.basis=row.tripType
 m.cost=(m.basis=="Here" or m.basis=="Direct" or m.basis=="Entered") and row.cost or nil
 m.net=m.cost and row.gold and row.gold*10000 or nil
 m.total=row.eta;m.farm=m.total and m.total-m.travel
 m.full=row.coverage==a.remaining
 m.coverage=fmt("%d/%d",row.coverage,a.remaining)
 m.personal=row.minutes and fmt("%.1f min",row.minutes) or "No history"
 m.kind=row.active and "Current source" or row==a.suggest and "Coach pick" or nil
 m.score=row.forecast and row.forecast.score
 if m.score==nil and row.expected and #book.goals==1 and book.goals[1].need>0 then
  m.score=100*row.expected/book.goals[1].need
 end
 if m.travel and m.travel>=book.left then m.why="Travel uses the whole budget."
 elseif not m.full then m.why="Partial coverage. Check Zone plan or Split a run."
 elseif row==a.suggest then m.why=a.points and fmt("Coach projects +%.0f points of list coverage.",a.points) or fmt("Coach projects +%.1f units after travel.",a.gain)
 elseif not m.travel then m.why=row.origin and row.origin~=row.map and "Add a trip estimate to check the time budget." or "Waiting for your location and map scale."
 elseif m.total and m.total>book.left then m.why="Estimated finish exceeds the time budget."
 elseif row.active then m.why="This source is already active."
 elseif not book.record then m.why="Recording off. No timed forecast."
 elseif row.minutes and not row.qualified then m.why="Early estimate. Under 10 minutes recorded."
 elseif row.weak then m.why="Your matched drops are below the community range."
 elseif row.reason then m.why=row.reason
 elseif not row.eta then m.why="No timed finish yet. Start a session here to learn."
 else m.why="Estimated finish includes travel to this farm." end
end

local function saved(self,row,book,m,lookup)
 local d=row.def
 m.map=d.mapID;m.key=row.name
 m.travel,m.cost,m.basis=savedTrip(self,row,book)
 if lookup then m.lap=lookup[self.LapCircuitKey(d,book.bonus)] end
 local q=m.lap
 m.farm=q and q.eta
 if m.farm and m.farm>0 and m.travel then m.total=m.farm+m.travel end
 m.personal=q and (q.n.." laps") or "No matches"
 m.kind=self.route and self.route.saved==row.name and "Loaded" or nil
 m.why=not book.plan and "Set targets to match your timed laps." or
  book.resumable and "Resume your saved session to use its progress." or
  not book.record and "Recording off. Lap matching is unavailable." or
  not q and "No matching laps at this speed." or not q.ready and "Need 3 laps and 3 minutes on this order." or
  q.sparse and "Each needed item must drop on 2 laps." or q.eta==0 and "All targets reached." or
  not m.travel and "Travel to the first stop is unknown." or "Based on completed laps. Loading starts at stop 1."
end

local function timed(row,m)
 local q=row.q
 m.key=q.key;m.map=q.map;m.lap=q
 m.travel=row.active and 0 or row.travel
 m.cost=row.active and 0 or row.fare
 m.basis=row.active and "Here" or row.basis
 m.total=row.total;m.farm=q.eta;m.extra=row.active and 0 or row.forecast and row.forecast.added
 m.personal=q.n.." laps"
 m.kind=row.active and "Stay" or row.eligible and "Qualifies" or nil
 m.why=row.active and ("Switches must save "..clock(row.ctx.minimum).." or more.") or row.reason
end

function ns:PlanBook(kind,rows,stat)
 local p,s=self:FarmProfile(),self.farmSession
 local c=p.coach
 local book={rows=rows,kind=kind,stat=stat,goals={},speed=self.FarmSpeed(p),bonus=self.FarmBonus(p),
  cost=p.cost,record=self.db.settings.record,plan=c.key,items=c.items,minutes=c.minutes,
  at=GetTime(),resumable=not s and c.checkpoint~=nil}
 book.map,book.x,book.y=self.PlayerMapPos()
 if book.map then book.w,book.h=self.MapYards(book.map) end
 if c.key then
  book.left=stat and stat.left or math.max(0,c.minutes*60-self.CoachElapsed(s))
  for _,q in ipairs(c.items) do
   local need=math.max(0,q.qty-self.CoachHave(s,q.id))
   book.goals[#book.goals+1]={id=q.id,name=title(q.id),need=need,qty=q.qty}
  end
 end
 local lookup
 if kind=="saved" and #rows>0 and c.key and not book.resumable and book.record and next(p.lapHistory) then
  lookup={}
  for _,q in ipairs(self:LapYieldRows("planning")) do lookup[q.key]=q end
 end
 local names={}
 for i,row in ipairs(rows) do
  local m={rank=i}
  if kind=="sources" then source(row,book,m)
  elseif kind=="saved" then saved(self,row,book,m,lookup)
  else timed(row,m) end
  names[m.map]=names[m.map] or zone(m.map)
  m.zone=names[m.map]
  m.budget=budget(m,book.left)
  m.here=m.map==book.map
  row.intel=m
  if row.active then book.active=row end
 end
 return book
end

-- Ties retain the original Coach order. Unknown travel or ETA sorts last.
function ns:PlanFilter(book,sort,localOnly,complete)
 local rows={}
 for _,row in ipairs(book.rows) do
  local m=row.intel
  if (not localOnly or m.here) and (not complete or m.full or m.lap) then rows[#rows+1]=row end
 end
 if sort>1 then
  local field=sort==2 and "travel" or "total"
  table.sort(rows,function(a,b)
   local v,w=a.intel,b.intel
   if v[field]~=w[field] then return (v[field] or math.huge)<(w[field] or math.huge) end
   return v.rank<w.rank
  end)
 end
 return rows
end

function ns:PlanRow(book,row)
 local m=row.intel
 local kind=book.kind
 local sub=m.zone
 local metric
 if kind=="sources" then
  sub=sub.."   /   "..m.coverage.." targets   /   "..(m.travel and clock(m.travel).." trip" or "Trip unknown")
  metric=m.total and duration(m) or m.score and fmt("%.0f%% of list",m.score) or row.spots.." pins"
 elseif kind=="saved" then
  sub=sub.."   /   "..#row.def.stops.." stops   /   "..(m.travel and clock(m.travel).." trip" or "Trip unknown")
  metric=m.total and duration(m) or m.lap and m.personal or fmt("%.1f, %.1f",100*row.def.stops[1].x,100*row.def.stops[1].y)
 else
  sub=sub.."   /   "..m.personal.."   /   "..row.reason
  metric=duration(m)
 end
 return (m.kind and m.kind.."   /   " or "")..row.title,sub,metric
end
function ns:PlanSummary(book,row,art)
 local m=row.intel
 local lines={}
 if book.kind=="sources" then
  lines[1]=m.zone.."   /   "..m.coverage.." targets   /   "..row.spots.." pins"
  lines[2]=(m.basis or "Trip").."   "..timeText(m.travel).."    /    "..m.personal
  lines[3]=m.total and ("Finish   "..duration(m).."   /   "..m.budget) or
    m.score and fmt("Plan coverage   ~%.0f%%",m.score) or row.units and fmt("Community   %.1f units / 100 attempts",row.units) or "Community resource locations"
 elseif book.kind=="saved" then
  local first=row.def.stops[1]
  lines[1]=m.zone.."   /   "..#row.def.stops.." stops"
  lines[2]=fmt("Stop 1   %.1f, %.1f   /   Trip %s",first.x*100,first.y*100,timeText(m.travel))
  lines[3]=m.total and ("Finish   "..duration(m).."   /   "..m.budget) or "Loads in the saved order."
 else
  lines[1]=m.personal.."   /   "..m.budget
  lines[2]="Farm "..clock(m.farm).."   /   Trip "..clock(m.travel).."   /   Buffer "..clock(m.extra)
  lines[3]=row.active and ("Stay   "..clock(m.total).."   /   "..clock(book.left).." left") or
   row.gain and ((row.gain>0 and "Save " or "Lose ")..clock(math.abs(row.gain)).."   /   Finish "..duration(m)) or "No reliable finish estimate."
 end
 lines[4]=m.why
 if art==false then lines[5]="Zone art unavailable. Pins only." end
 return table.concat(lines,"\n")
end

function ns:PlanPair(book,row,peer)
 local m=row.intel
 local sourceView=book.kind=="sources"
 local function column(r)
  local v=r.intel
  local forecast=v.score and fmt("%.0f%%",v.score) or "--"
  return {v.coverage or (r.def and #r.def.stops or v.lap.stops),timeText(v.travel),v.personal,
   sourceView and forecast or clock(v.farm),duration(v),v.budget,price(v.cost),
   sourceView and price(v.net) or book.kind=="timed" and clock(v.extra) or v.lap and v.lap.dry.." dry" or "--"}
 end
 local labels={sourceView and "Targets" or "Stops","Travel","Personal",sourceView and "List forecast" or "Farming","Finish","Budget","Trip cost",
  sourceView and "Net targets" or book.kind=="timed" and "Buffer" or "Dry laps"}
 local note
 if not peer then note="Choose another result to compare."
 elseif book.kind=="timed" then note=m.why
 elseif sourceView and (not m.full or not peer.intel.full) then note="Partial coverage. Check remaining items under Materials."
 elseif m.total and peer.intel.total then
  local gain=peer.intel.total-m.total
  note=math.abs(gain)<1 and "Similar finish estimates." or ("Selected is ~"..clock(math.abs(gain))..(gain>0 and " faster." or " slower."))
  if sourceView and (not row.qualified or not peer.qualified) then note=note.." Early estimate." end
 else note="A dash means there is no supported estimate." end
 return labels,column(row),peer and column(peer),note
end

-- Each line states its own unit. A drop sample cannot predict elapsed time.
function ns:PlanMaterial(book,row,i)
 local g=book.goals[i]
 local m=row.intel
 local q=m.lap and m.lap.items[i]
 if g.need==0 then return "Complete","Target reached" end
 local need=g.need.." left"
 if q then
  return need,fmt("%d/%d laps with drops    /    %.1f per hour",q.hits,m.lap.n,q.rate)
 elseif book.kind~="sources" then return need,"No matching timed laps" end
 local source="No mapped source here"
 if row.nodes then
  for _,node in ipairs(row.nodes) do
   if self.nodes[node] and self.nodes[node][3]==g.id then source="Mapped node";break end
  end
 else
  for _,d in ipairs(row.details or {}) do
   if d.item==g.id and d.units>0 then source=fmt("%.1f per 100 attempts",d.units);break end
  end
 end
 local expected=row.forecast and row.forecast.byItem[g.id] or #book.goals==1 and row.expected
 if expected then source=source..fmt("   /   ~%.1f in time",expected)
 elseif book.record and row.evidence then
  local hits,attempts=0,0
  for _,e in ipairs(row.evidence) do
   if e.item==g.id then hits,attempts=hits+e.hits,attempts+e.n end
  end
  if attempts>0 then source=source..fmt("   /   Yours %d/%d hits",hits,attempts) end
 end
 return need,source
end
