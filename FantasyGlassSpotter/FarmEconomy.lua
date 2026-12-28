-- All amounts are copper. A local read time is never an AH scan timestamp.
local _,ns=...
local L=ns.L
-- grades and sale choices stay English in data; translated where shown
local _={L["Vendor"],L["Auction"],L["Unpriced"],L["Low"],L["Limited"],L["Medium"],L["Strong inputs"],L["Longer sample"],L["Moderate"],L["Early estimate"],L["Spotter scan"],L["Auctionator cached"],L["manual"],L["unknown"]}
local uint=ns.FarmUInt
local function valid(x,max)
 return type(x)=="number" and x>=0 and x<=max
end
local function origin(s) return s=="manual" or s=="Spotter scan" or s=="Auctionator cached" end
function ns:CleanFarmEconomy(p,old)
 local count=0
 for id,t in pairs(type(old.markets)=="table" and old.markets or {}) do
  if self.ValidID(id) and type(t)=="table" and uint(t.at,1e11) then
   local list={at=t.at}
   for i=1,12 do
    local d=t[i]
    if type(d)=="table" and origin(d.source) and valid(d.price,1e12) and uint(d.at,t.at) then
     list[#list+1]={at=d.at,price=d.price,source=d.source}
    end
   end
   if #list>0 then p.markets[id]=list; count=count+1; if count>=128 then break end end
  end
 end
 for i=1,20 do
  local r=type(old.runs)=="table" and old.runs[i]
  if type(r)=="table" and valid(r.elapsed,31536000) and r.elapsed>=1 and uint(r.at,1e11) and
   valid(r.value,1e28) and uint(r.expense,1e12) and uint(r.unknown,1e12) and uint(r.kills,1e9) and uint(r.samples,1e9) then
   p.runs[#p.runs+1]={at=r.at,elapsed=r.elapsed,map=self.ValidID(r.map) and r.map or nil,
    npc=self.ValidID(r.npc) and r.npc or nil,value=r.value,expense=r.expense,unknown=r.unknown,kills=r.kills,samples=r.samples,auto=r.auto==true,
    detail=self.ReadRunDetail and self:ReadRunDetail(r.detail,r)}
  end
 end
end
function ns:TrackFarmQuote(id,price,source)
 if not self.ValidID(id) or not origin(source) or not valid(price,1e12) then return end
 local t=self:FarmProfile().markets
 local row=t[id]
 if not row then self.FarmKeep(t,id,128); row={}; t[id]=row end
 local at=time()
 row.at=at
 if not row[1] or row[1].price~=price or row[1].source~=source then
  table.insert(row,1,{price=price,source=source,at=at}); row[13]=nil
 end
end
local vendor=ns.VendorQuote
function ns.FarmSaleOptions(price,sell,fee)
 local net=price and price*(1-fee/100)
 if sell and (not net or sell>net) then return sell,"Vendor",net end
 return net,net and "Auction" or "Unpriced",net
end
function ns:FarmSale(id,price,src)
 if not src then price,src=self:FarmUnitPrice(id) end
 local sell=vendor(id)
 local best,choice,net=self.FarmSaleOptions(price,sell,self:FarmAuctionFee())
 local hist=self:FarmProfile().markets[id]
 local age=hist and hist[1] and time()-hist[1].at
 local freshness=L["No AH quote"]
 if src=="manual" then
  freshness=age and age>=0 and string.format(L["Manual price set %s ago"],self.FormatDuration(age)) or L["Manual price age unknown"]
 elseif price then freshness=L["Auction scan age unknown"] end
 return {price=price,source=src,vendor=sell,auction=net,best=best,choice=choice,freshness=freshness}
end
function ns:FarmRunValue(s,quotes,visit)
 local value,unknown=0,0
 for id,n in pairs(s.loot) do
  local snapshot=quotes and quotes[id]
  local q=self:FarmSale(id,snapshot and snapshot.price,snapshot and snapshot.origin)
  if visit then visit(id,n,q) end
  if q.best then value=value+n*q.best else unknown=unknown+n end
 end
 return value,unknown
end
function ns:ArchiveFarmRun(s,q,auto)
 local runs=self:FarmProfile().runs
 local value,unknown,ledger
 if self.BuildReviewLedger and self.db.settings.record and not s.skipLootDetails then
  ledger=self:BuildReviewLedger(s,q.quotes,q.fee)
  value,unknown=ledger.value,ledger.unknown
 else value,unknown=self:FarmRunValue(s,q.quotes) end
 table.insert(runs,1,{at=time(),npc=s.routeKills and self:CheckFarmComparison(s) or nil,map=s.startMap,elapsed=q.elapsed,kills=q.kills,samples=s.observed or 0,
  expense=s.expense or 0,value=value,unknown=unknown,auto=auto,detail=self.SaveRunDetail and self:SaveRunDetail(s,q,ledger)})
 runs[21]=nil
end
function ns:FarmGoalStatus()
 local p=self:FarmProfile()
 if not p.goal then return L["No session goal set."] end
 local s=self.farmSession
 local n=s and s.loot[p.goal] or 0
 local progress=string.format("%d / %d",n,p.count)
 if n>=p.count then return progress..L["   Goal reached"] end
 if not s or n==0 then return progress..L["   Waiting for loot"] end
 local elapsed=GetTime()-s.start
 if elapsed<60 then return progress..L["   Timing the first minute"] end
 return progress..string.format(L["   ~%s left"],self.FormatDuration(elapsed*(p.count-n)/n))
end
function ns:FarmSetGoal(id,count)
 if not self.ValidID(id) or not uint(count,1000000) or count<1 then return L["Enter an item ID and 1 to 1,000,000 units."] end
 local p=self:FarmProfile()
 p.goal,p.count=id,count
 return self:FarmGoalStatus()
end

-- Compare expected sale proceeds per 100 attempts, without claiming an hourly rate.
function ns:FarmProfit(row,quotes)
 local total,limited,missing=0,false,false
 for _,d in ipairs(row.details) do
  if d.units>0 then
   local q=quotes[d.item]
   if not q then q=self:FarmSale(d.item,d.price,d.origin); quotes[d.item]=q end
   d.sale=q
   if not q.best then missing=true else total=total+q.best*d.units end
   if not q.vendor or not q.auction or q.source~="manual" then limited=true end
  end
 end
 if not missing then row.proceeds=total end
 row.profitGrade=missing and "Unpriced" or (row.samples<20 or row.coverage<row.targets) and "Low" or
  limited and "Limited" or row.samples<100 and "Medium" or "Strong inputs"
 if row.range then
  local p=self:FarmProfile()
  row.trip=row.range*p.cost/1000
  row.travel=row.range/self.FarmSpeed(p)
  if row.proceeds then row.afterTrip=row.proceeds-row.trip end
 end
end

-- A run is a route comparison only while the same mapped mob loop remains
-- active in this zone. Its proceeds include all personal loot during the run.
function ns:BeginFarmComparison(s)
 local r=self.route
 if r and r.npc and not r.paused and s.startMap==r.mapID and
   ((self.foreverSpawns or {})[r.npc] or {})[r.mapID] then s.comparison=r end
end
function ns:CheckFarmComparison(s)
 local r=s.comparison
 if not r then return end
 if self.route~=r or r.paused or self.PlayerMapPos()~=r.mapID then
  s.comparison=nil
  return
 end
 return r.npc
end
function ns:FarmBestRuns()
 local groups,rows={},{}
 for _,r in ipairs(self:FarmProfile().runs) do
  if r.npc and r.map and r.elapsed>=60 and r.unknown==0 and r.kills>0 and r.value>0 and
    ((self.foreverSpawns or {})[r.npc] or {})[r.map] then
   local key=r.npc.."/"..r.map
   local g=groups[key]
   if not g then
    g={npc=r.npc,map=r.map,n=0,elapsed=0,net=0,kills=0}
    groups[key]=g; rows[#rows+1]=g
   end
   g.n=g.n+1; g.elapsed=g.elapsed+r.elapsed; g.kills=g.kills+r.kills
   g.net=g.net+r.value-r.expense
  end
 end
 for _,g in ipairs(rows) do
  g.rate=g.net*.36/g.elapsed
  g.quality=g.elapsed>=3600 and g.n>=3 and "Longer sample" or g.elapsed>=900 and "Moderate" or "Early estimate"
 end
 table.sort(rows,function(a,b)
  if a.rate~=b.rate then return a.rate>b.rate end
  if a.elapsed~=b.elapsed then return a.elapsed>b.elapsed end
  if a.npc~=b.npc then return a.npc<b.npc end
  return a.map<b.map
 end)
 return rows
end
