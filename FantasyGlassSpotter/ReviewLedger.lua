-- Review uses copper throughout. Wallet movement is observed separately:
-- sales, purchases and other cash events may already include the same loot.
local _,ns=...
local limit,reserve=32,8
local function amount(v,max)
 return type(v)=="number" and v>=0 and v<=max
end
local function close(a,b)
 return math.abs(a-b)<=math.max(.001,math.max(a,b)*1e-9)
end
local function sale(item,fee)
 return ns.FarmSaleOptions(item.price,item.vendor,fee)
end

-- One pass through confirmed personal loot using the same quotes and the
-- same auction/vendor choice as the existing run archive and Best farms.
function ns:BuildReviewLedger(s,quotes,fee)
 local d={units=0,gross=0,vendor=0,items={},fee=fee or self:FarmAuctionFee()}
 local byID={}
 local function visit(id,n,q)
  d.items[#d.items+1]={id=id,n=n,price=q.price,vendor=q.vendor,source=q.source or "unknown"}
  d.units=d.units+n
  if q.choice=="Auction" then d.gross=d.gross+n*q.price
  elseif q.choice=="Vendor" then d.vendor=d.vendor+n*q.vendor end
  byID[id]=q.best or 0
 end
 d.value,d.unknown=self:FarmRunValue(s,quotes,visit)
 d.kinds=#d.items
 d.minutes={}
 for slot,b in pairs(s.unitMinutes or {}) do
  local t={minute=b.minute,value=0}
  if b.overflow or not b.units then t.value=nil
  else
   for id,n in pairs(b.units) do t.value=t.value+n*(byID[id] or 0) end
  end
  d.minutes[slot]=t
 end
 return d
end

-- A Review tick can move the window forward without walking the items,
-- querying a vendor, refreshing auction data or sorting again.
local function values(s,d)
 local last=math.floor(math.max(0,GetTime()-s.start)/60)
 local out={}
 for minute=math.max(0,last-11),last do
  local t=d.minutes[minute%12+1]
  if t and t.minute==minute and not t.value then return end
  out[#out+1]=t and t.minute==minute and t.value or 0
 end
 return out
end
function ns:LiveLedger(s)
 local q=self:FarmSummary(s,true)
 local cache=s.displayValue
 local d=cache.ledger
 if not d or d.fee~=q.fee then
  d=self:BuildReviewLedger(s,cache.quotes,q.fee)
  cache.ledger=d
 end
 return d,q,values(s,d)
end

-- Derived rows are separate from saved data. Zero is a valid manual quote.
local function ranked(a,b)
 if a.value~=b.value then return (a.value or -1)>(b.value or -1) end
 if a.n~=b.n then return a.n>b.n end
 return a.id<b.id
end
function ns:ReviewLootRows(d,quantity,missing)
 local rows={}
 for _,item in ipairs(d.items) do
  local best,choice,net=sale(item,d.fee)
  if not missing or best==nil then
   rows[#rows+1]={id=item.id,n=item.n,unit=best,choice=choice,auction=net,
    value=best and best*item.n,item=item}
  end
 end
 table.sort(rows,function(a,b)
  if quantity and a.n~=b.n then return a.n>b.n end
  return ranked(a,b)
 end)
 return rows
end

local sources={manual=true,["Spotter scan"]=true,["Auctionator cached"]=true}
function ns:ReadReviewLedger(d,run,detail)
 local uint=self.FarmUInt
 if type(d)~="table" or d.version~=1 or not amount(d.fee,100) or
    not uint(d.units,1e12) or not uint(d.kinds,d.units) or not amount(d.gross,1e28) or
    not amount(d.vendor,1e28) or not uint(run.unknown,d.units) or not amount(run.value,1e28) or
    type(d.cash)~="number" or not (math.abs(d.cash)<1e18) or
    type(d.items)~="table" or #d.items~=math.min(limit,d.kinds) or
    not close(d.gross*(1-d.fee/100)+d.vendor,run.value) then return end
 local out={version=1,fee=d.fee,units=d.units,kinds=d.kinds,gross=d.gross,vendor=d.vendor,cash=d.cash,cashUnavailable=d.cashUnavailable==true or nil,items={}}
 local seen={}
 local units,missing,gross,merchant,ah,unquoted=0,0,0,0,0,0
 for i=1,#d.items do
  local t=d.items[i]
  if type(t)~="table" or not self.ValidID(t.id) or seen[t.id] or
    not uint(t.n,d.units) or t.n<1 or (t.vendor~=nil and (not amount(t.vendor,1e12) or t.vendor==0)) or
    not ((t.source=="unknown" and t.price==nil) or (sources[t.source] and amount(t.price,1e12))) then return end
  seen[t.id]=true
  local item={id=t.id,n=t.n,price=t.price,source=t.source,vendor=t.vendor}
  out.items[i]=item
  local best,choice=sale(item,d.fee)
  units=units+item.n
  if choice=="Vendor" then merchant=merchant+best*item.n
  elseif choice=="Auction" then gross=gross+item.n*item.price
  else missing=missing+item.n end
  if item.price then ah=ah+item.n*item.price else unquoted=unquoted+item.n end
 end
 if units+d.kinds-#out.items>d.units or missing>run.unknown or run.unknown-missing>d.units-units or
    detail.missing>d.units or run.unknown>detail.missing or unquoted>detail.missing or
    (gross>d.gross and not close(gross,d.gross)) or (merchant>d.vendor and not close(merchant,d.vendor)) then return end
 if d.kinds<=limit and (units~=d.units or missing~=run.unknown or not close(gross,d.gross)
    or not close(merchant,d.vendor) or unquoted~=detail.missing or not close(ah*(1-d.fee/100),detail.net)) then return end
 if type(d.chart)=="table" and #d.chart==#detail.chart then
  local chart,total={},0
  for i=1,#detail.chart do
   local v=d.chart[i]
   if not amount(v,1e28) or (detail.chart[i]==0 and v~=0) then return out end
   total=total+v;chart[i]=v
  end
  if total<=run.value or close(total,run.value) then out.chart=chart end
 end
 return out
end
function ns:FreezeReviewLedger(s,q,d,detail)
 -- Full totals include every item. Keep the highest-value contributors and
 -- reserve up to eight places for unpriced items, largest quantities first.
 local items=d.items
 if #items>limit then
  local sorted=self:ReviewLootRows(d)
  local unknown=0
  for _,row in ipairs(sorted) do if not row.value then unknown=unknown+1 end end
  local paid=limit-math.min(reserve,unknown)
  items={}
  for _,row in ipairs(sorted) do
   if #items>=limit then break end
   if not row.value or paid>0 then
    items[#items+1]=row.item
    if row.value then paid=paid-1 end
   end
  end
 end
 local raw={version=1,fee=d.fee,cash=q.net or 0,cashUnavailable=q.net==nil or nil,units=d.units,kinds=d.kinds,items=items,
  gross=d.gross,vendor=d.vendor,chart=values(s,d)}
 return self:ReadReviewLedger(raw,d,detail)
end

function ns:ReviewSnapshot(row,s)
 local run={}
 if s then
  local d,q,series=self:LiveLedger(s)
  run.ledger,run.cash,run.values=d,q.net,series
  run.earn,run.unknown,run.elapsed,run.kills=d.value,d.unknown,q.elapsed,q.kills
  run.cost=s.expense or 0
  run.auction,run.missing=q.auctionNetEstimate,q.unknown
  run.goals=self:RunTargets(s)
  run.chart=self:RunChart(s)
  run.live=s
  run.private=s.skipLootDetails or not self.db.settings.record
 elseif row then
  local d=row.detail
  run.earn,run.unknown,run.elapsed,run.kills=row.value,row.unknown,row.elapsed,row.kills
  run.cost=row.expense
  if d then
   run.goals,run.chart,run.auction,run.missing=d.goals,d.chart,d.net,d.missing
   run.ledger=d.sales
   run.cash,run.values=d.sales and not d.sales.cashUnavailable and d.sales.cash or nil,d.sales and d.sales.chart
  end
 else return end
 run.net=run.earn-run.cost
 run.rate=run.net*3600/run.elapsed
 run.partial=run.unknown>0
 run.row=row
 return run
end
-- A time-weighted character baseline, not an average of hourly estimates.
-- Do not promote a short, unpriced or unrelated run into a comparison.
function ns:ReviewBaseline(run,same)
 local sums,seconds,count=0,0,0
 local map,npc
 if run.row then map,npc=run.row.map,run.row.npc
 elseif run.live then
  local s=run.live
  if s.routeKills and s.comparison and s.comparison==self.route and not self.route.paused and
     s.startMap==self.PlayerMapPos() then map,npc=s.startMap,self.route.npc end
 end
 for _,r in ipairs(self:FarmProfile().runs) do
  if r~=run.row and r.elapsed>=60 and r.unknown==0 and
    (not same or npc and r.map==map and r.npc==npc) then
   count=count+1;seconds=seconds+r.elapsed;sums=sums+(r.value-r.expense)
  end
 end
 return count,seconds,seconds>0 and sums*3600/seconds or nil,npc~=nil and map~=nil
end
