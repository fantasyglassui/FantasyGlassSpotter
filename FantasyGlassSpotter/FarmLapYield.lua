-- DEV18. Store only completed target laps, including explicit zeroes.
-- Times from older builds cannot establish item counts.
local _,ns=...
local fmt=string.format
local modes={Loot=true,Skin=true,Gather=true}
local function validLap(v,now)
 if type(v)~="table" or not modes[v.mode] or type(v.items)~="table" or
    not ns.FarmUInt(v.at,now) or now-v.at>2592000 or not ns.FarmUInt(v.t,216000) or v.t<10 then return end
 local items,n={},0
 for id,count in pairs(v.items) do
  n=n+1
  if n>5 or not ns.ValidID(id) or not ns.FarmUInt(count,1e10) then return end
  items[id]=count
 end
 if n>0 then return {mode=v.mode,at=v.at,t=v.t,items=items} end
end

function ns:CleanLapYields(v,now)
 local out={}
 if type(v)=="table" then
  for i=1,7 do
   local row=validLap(v[i],now)
   if row then out[#out+1]=row end
  end
 end
 return out
end
function ns:SaveLapYield(a,v,t)
 if not a.counts or not self.db.settings.record then return end
 local row=validLap({mode=a.mode,t=t,at=v.at,items=a.counts},v.at)
 for id in pairs(a.counts) do a.counts[id]=0 end
 if not row then return end
 v.yields=v.yields or {}
 table.insert(v.yields,1,row);v.yields[8]=nil
end

-- Use exact item sets, independently of input order or requested amounts.
local function matches(c,row)
 if row.mode~=c.mode then return false end
 local n=0
 for _ in pairs(row.items) do n=n+1 end
 if n~=#c.items then return false end
 for _,target in ipairs(c.items) do
  if row.items[target.id]==nil then return false end
 end
 return true
end
local function minutes(seconds)
 if seconds<60 then return fmt("%.0fs",seconds) end
 if seconds<3600 then return fmt("%.1fm",seconds/60) end
 return fmt("%.1fh",seconds/3600)
end
local function build(self,k,v,c,bonus,active,now,prices)
 local map,b,pts=k:match("^(%d+)/(%d+)/(%d+)$")
 if not map or tonumber(b)~=bonus or not v.yields or now-v.at>2592000 then return end
 local rows={}
 for _,r in ipairs(v.yields) do
  if r.at<=now and now-r.at<=2592000 and matches(c,r) then rows[#rows+1]=r end
 end
 local n=#rows
 if n==0 then return end
 local q={key=k,map=tonumber(map),active=k==active,rows=rows,n=n,total=0,seconds=0,
  dry=0,items={},stops=#pts/12,prices=prices}
 local x,y=tonumber(pts:sub(1,6)),tonumber(pts:sub(7,12))
 q.label=(q.active and "* " or "")..self.GetMapName(q.map)..fmt("   /   %d stops",q.stops)
 q.start=fmt("%.1f, %.1f",x/1000,y/1000)
 for _,r in ipairs(rows) do
  local count=0
  for _,qty in pairs(r.items) do count=count+qty end
  q.total=q.total+count
  q.seconds=q.seconds+r.t
  if count==0 then q.dry=q.dry+1 end
 end
 q.seconds=q.seconds/10
 if self.farmSession and not self.farmSession.closed then
  q.budget=math.max(0,c.minutes*60-self.CoachElapsed(self.farmSession))
  q.fit=math.floor(q.budget*n/q.seconds)
 end
 q.rate=q.total*3600/q.seconds
 q.ready=n>=3 and q.seconds>=180
 local sales,laps,missing=0,0,0
 for _,target in ipairs(c.items) do
  local id=target.id
  local f={id=id,units=0,hits=0,need=math.max(0,target.qty-self.CoachHave(self.farmSession,id))}
  for _,r in ipairs(rows) do
   local qty=r.items[id]
   f.units=f.units+qty
   if qty>0 then f.hits=f.hits+1 end
  end
  f.rate=f.units*3600/q.seconds
  if f.units>0 and prices then
   if prices[id]==nil then prices[id]=self:FarmSale(id).best or false end
   if prices[id] then sales=sales+prices[id]*f.units else missing=missing+f.units end
  end
  if f.need>0 then
   if f.hits<2 then q.sparse=true end
   if f.units>0 then
    f.laps=f.need*n/f.units
    if q.fit and q.ready and f.hits>=2 then
     f.short=math.max(0,f.need-math.floor(q.fit*f.units/n))
    end
    if f.laps>laps then laps=f.laps;q.limit=id end
   end
  end
  q.items[#q.items+1]=f
 end
 q.unknown=missing
 if prices and missing==0 then q.gold=sales*.36/q.seconds end
 if q.ready and not q.sparse then
  q.laps=math.ceil(laps)
  q.eta=q.laps*q.seconds/n
 end
 if not q.ready then q.metric="Learning"
 elseif q.sparse then q.metric="Low evidence"
 elseif q.laps==0 then q.metric="Goals met"
 else q.metric=minutes(q.eta) end
 q.sub=fmt("%s   /   %d laps   /   %.1f units/h   /   %d dry",q.start,n,q.rate,q.dry)
 return q
end
function ns:LapYieldRows(purpose)
 local p=self:FarmProfile()
 local c=p.coach
 if not self.db.settings.record then return {},"Enable recording to review completed laps." end
 if not c.key then return {},"Set a Coach item plan before comparing laps." end
 local rows,prices,now={}, {},math.floor(time())
 -- Saved route previews need timings only. Avoid touching price histories.
 if purpose=="planning" then prices=nil end
 local bonus=self.FarmBonus(p)
 local active=self.route and self.LapCircuitKey(self.route,bonus)
 for k,v in pairs(p.lapHistory) do
  local row=build(self,k,v,c,bonus,active,now,prices)
  if row then rows[#rows+1]=row end
 end
 table.sort(rows,function(a,b)
  if a.eta~=b.eta then return (a.eta or math.huge)<(b.eta or math.huge) end
  if a.ready~=b.ready then return a.ready end
  if a.rate~=b.rate then return a.rate>b.rate end
  if a.n~=b.n then return a.n>b.n end
  return a.key<b.key
 end)
 if #rows==0 then return rows,"Time a full lap with this plan and speed to record its yield." end
 return rows,"Estimated time for remaining items. Travel to the farm excluded. * Active order."
end

local function info(q)
 local lines={fmt("%d laps   /   %s observed",q.n,minutes(q.seconds)),
  fmt("%.1f target units per hour",q.rate),
  q.gold and fmt("%.2fg/h at current prices",q.gold) or (q.unknown.." units unpriced"),
  fmt("%d dry   /   %.2f units per lap",q.dry,q.total/q.n)}
 if not q.ready then
  lines[5]="Needs 3 laps and 3 minutes."
 elseif q.sparse then
  lines[5]="Each needed item must drop"
  lines[6]="on at least two laps."
 elseif q.laps==0 then lines[5]="All targets reached."
 else
  lines[5]=fmt("~%d full laps   /   %s",q.laps,minutes(q.eta))
  lines[6]="Limiting item   "..(ns:ItemName(q.limit) or q.limit)
 end
 lines[6]=lines[6] or "Use Details for individual items."
 lines[7]="Target loot only, before expenses."
 lines[8]="Drop rates can change."
 if q.budget and q.eta and q.eta>0 then
  local slack=q.budget-q.eta
  lines[8]=(slack>=0 and "Spare time   " or "Over budget   ")..minutes(math.abs(slack))
 end
 return lines
end
local function detailRows(self,q)
 local rows={}
 for _,f in ipairs(q.items) do
  local id=f.id
  local price=q.prices[id]
  rows[#rows+1]={label=self:ItemName(id) or ("Item "..id),
   sub=fmt("%d units   /   %d of %d laps   /   %d still needed",f.units,f.hits,q.n,f.need),
   metric=fmt("%.1f/h",f.rate),
   info={"Item "..id,fmt("Mean   %.2f per lap",f.units/q.n),
    fmt("Dry laps   %d of %d",q.n-f.hits,q.n),
    price and fmt("Current unit value   %.4fg",price/10000) or f.units==0 and "No drops observed." or "No price available.",
    f.need==0 and "Target reached." or (q.ready and f.hits>=2 and fmt("~%d laps for %d more",math.ceil(f.laps),f.need) or "More observations needed."),
    q.eta and q.limit==id and "Limits this plan's finish time." or "Includes zero-drop laps.",
    f.short and fmt("~%d short by deadline",f.short) or "Based on complete laps.",
    "Excludes travel to the farm."}}
 end
 for i,r in ipairs(q.rows) do
  local total,lines=0,{"Completed in "..minutes(r.t/10)}
  for _,f in ipairs(q.items) do
   total=total+r.items[f.id]
   lines[#lines+1]=fmt("%d   %s",r.items[f.id],self:ItemName(f.id) or f.id)
  end
  rows[#rows+1]={label=i==1 and "Latest matching lap" or ("Matching lap "..i.."   /   newest first"),
   sub=fmt("%s   /   %.1f target units/h",minutes(r.t/10),total*36000/r.t),
   metric=total==0 and "Dry lap" or (total.." units"),info=lines}
 end
 return rows
end

function ns:DrawLapYield(ui,v,focus)
 local rows,msg=self:LapYieldRows()
 local c=self:FarmProfile().coach
 local s=self.farmSession
 v.yieldState={key=c.key,items=c.items,bonus=self.FarmBonus(self:FarmProfile()),last=self.lastTimedLap,
  record=self.db.settings.record,revision=s and s.lootRevision,session=s,price=self.farmPriceRevision,
  route=self.route,stops=self.route and self.route.stops,fee=self:FarmAuctionFee(),at=GetTime()}
 v.yieldKey=nil
 if focus then
  for _,row in ipairs(rows) do
   if row.key==focus then
    v.yieldKey=focus
    local function show(r) ui:detail(r.label,row.label,r.info) end
    return ui:list(detailRows(self,row),"Items first, then completed laps. Values exclude travel and expenses.","View",show,show)
   end
  end
 end
 local function show(q)
  local _,_,pts=q.key:find("^%d+/%d+/(%d+)$")
  local pins={sweep=true}
  for j=1,math.min(#pts,60),12 do
   pins[#pins+1]={x=tonumber(pts:sub(j,j+5))/1e5,y=tonumber(pts:sub(j+6,j+11))/1e5}
  end
  ui:detail(q.label,"First route pins   /   "..q.start,info(q),q.map,pins)
 end
 ui:list(rows,msg,"Details",function(q)self:DrawLapYield(ui,v,q.key)end,show)
 if #rows==0 then ui:detail("Lap yield","No matching records",{"Set up to five Coach items.","Choose Splits and time a lap.",
  "Keep the same mode and speed.","Older times have no item counts.","Only completed laps count."}) end
end
function ns:TickLapYield(ui,v)
 local p,s=self:FarmProfile(),self.farmSession
 local a=v.yieldState
 if not a or a.key~=p.coach.key or a.items~=p.coach.items or a.bonus~=self.FarmBonus(p) or
   a.record~=self.db.settings.record or a.session~=s or a.last~=self.lastTimedLap or
   a.route~=self.route or a.stops~=(self.route and self.route.stops) then
  return self:DrawLapYield(ui,v,v.yieldKey)
 end
 if a.revision~=(s and s.lootRevision) or a.price~=self.farmPriceRevision or a.fee~=self:FarmAuctionFee() then
  ui:message("Loot or prices changed. Refresh to recalculate the estimates.")
 elseif s and GetTime()-a.at>=30 then
  ui:message("Budget snapshot is over 30 seconds old. Refresh for remaining time.")
 end
end
