local _, ns = ...
local L = ns.L
function ns:LoadFarmRoute(name)
 local key,r=self:FindSavedRoute(name)
 if not r then return false end
 if not self:RestoreFarmRoute({coachSource=r.coachSource,coachPlan=r.coachPlan,node=r.node,saved=key,respawn=r.respawn,mapID=r.mapID,
  stops=r.stops,idx=1,kind=r.kind,label=key,npc=r.npc}) then return false end
 r.t=time()
 return true
end
-- A snapshot must come from one complete provider. Return no estimate
-- if any bag fails, rather than comparing a partial inventory with a full one.
local function readBags(slotsFor,infoFor)
 local counts={}
 for bag=0,4 do
  local slots=slotsFor(bag)
  if type(slots)~="number" or slots<0 or slots>512 or slots%1~=0 then return end
  for slot=1,slots do
   local info,n,_,_,_,_,link,_,_,id=infoFor(bag,slot)
   if type(info)=="table" then
    id,n=info.itemID,info.stackCount or 1
   elseif info or n or id or link then
    -- Legacy clients return a tuple. Some only provide an item link.
    if not id and type(link)=="string" then id=tonumber(link:match("item:(%d+)")) end
    if not id and type(GetContainerItemID)=="function" then id=GetContainerItemID(bag,slot) end
   end
   if info or n or id or link then
    if not ns.ValidID(id) or type(n)~="number" or n<1 or n>1000000 or n%1~=0 then return end
    counts[id]=(counts[id] or 0)+n
   end
  end
 end
 return counts
end
local function snapshot(slots,info)
 if type(slots)~="function" or type(info)~="function" then return end
 local ok,counts=pcall(readBags,slots,info)
 if ok then return counts end
end
local function bags()
 local modern=type(C_Container)=="table" and C_Container
 if modern then
  local counts=snapshot(modern.GetContainerNumSlots,modern.GetContainerItemInfo)
  if counts then return counts end
  if modern.GetContainerNumSlots==GetContainerNumSlots and modern.GetContainerItemInfo==GetContainerItemInfo then return end
 end
 return snapshot(GetContainerNumSlots,GetContainerItemInfo)
end
function ns:FarmBagGains()
 local s=self.farmSession
 if not s or not s.bags then return end
 local current=bags()
 if not current then return end
 local gains={}
 for id,n in pairs(current) do
  local diff=n-(s.bags[id] or 0)
  if diff>0 then gains[id]=diff end
 end
 return gains
end
local function stats(self,f,detail,q)
 local elapsed=q.elapsed
 local rate=q.net and string.format("%.2f net gold/hour",q.net*0.36/elapsed) or "Cash change unavailable"
 self:Print(string.format('Session  %.1f min  /  %d observed deaths  /  %.1f deaths/hour  /  %s',elapsed/60,f.kills,f.kills*3600/elapsed,rate))
 local now=bags(); if not now or not f.bags then return end
 local gains={}; local total=0
 for id,n in pairs(now) do local d=n-(f.bags[id] or 0); if d>0 then gains[#gains+1]={id=id,n=d}; total=total+d end end
 table.sort(gains,function(a,b) if a.n==b.n then return a.id<b.id end return a.n>b.n end)
 self:Print(string.format(L["Net positive bag gains: %d items, %.1f/hour (not confirmed loot)"],total,total*3600/elapsed))
 if detail then for i=1,math.min(20,#gains) do local g=gains[i]; self:Print(string.format(L["Item %d: +%d"],g.id,g.n)) end end
end
function ns:FarmCommand(rest)
 local cmd,name=rest:match('^(%S*)%s*(.-)$')
 if cmd=='history' then return self:ShowFarmHistory()
 elseif cmd=='fee' then
  local v=tonumber(name); if not v or v~=v or v<0 or v>100 then self:Print(L["Usage: /fgs farm fee PERCENT (0-100)"]); return end
  self.db.farmAuctionFee=v; self:Print(string.format(L["Estimated Auction House fee set to %s%%."],v))
 elseif cmd=='unprice' then
  local id=tonumber(name); if self.ValidID(id) and type(self.db.farmPrices)=='table' then self.db.farmPrices[id]=nil; self.farmPriceRevision=(self.farmPriceRevision or 0)+1; self:Print(L["Manual override removed."]) end
 elseif cmd=='price' then
  local id,price=name:match('^(%d+)%s+(%d+)$'); id,price=tonumber(id),tonumber(price)
  if not self.ValidID(id) or not price or price>=1e12 then self:Print(L["Usage: /fgs farm price ITEM_ID COPPER_PER_ITEM"]); return end
  if type(self.db.farmPrices)~='table' then self.db.farmPrices={} end; self.db.farmPrices[id]=price; if self.TrackFarmQuote then self:TrackFarmQuote(id,price,'manual') end; self.farmPriceRevision=(self.farmPriceRevision or 0)+1; self:Print(L["Manual item valuation saved."])
 elseif cmd=='loot' then
  local f=self.farmSession; if not f then self:Print(L["No active farming session."]); return end
  local value,unknown=self:FarmLootValue(f); self:Print(string.format(L["%d personal kill credits; %.2f gold estimated loot value; %d unpriced items"],f.personalKills or 0,value/10000,unknown))
  for id,n in pairs(f.loot or {}) do self:Print((self:ItemName(id) or tostring(id))..': '..n) end
 elseif cmd=='skin' then
  if not self:EnsureData() then return end
  local id=tonumber(name); if not id then self:Print(L["Usage: /fgs farm skin ITEM_ID"]); return end
  local rows={}; for npc,r in pairs((self.foreverSkinning or {})[id] or {}) do if r[2]>0 then rows[#rows+1]={npc=npc,rate=r[1]/r[2],n=r[2],qty=r[3]} end end
  table.sort(rows,function(a,b) if a.rate==b.rate then return a.n>b.n end return a.rate>b.rate end)
  self:Print(string.format(L["Forever skinning: %s — %d sources"],self:ItemName(id) or tostring(id),#rows))
  for i=1,math.min(20,#rows) do local r=rows[i]; self:Print(string.format(L["%s (%d): %.1f%%, %d samples"],self:NpcName(r.npc) or tostring(r.npc),r.npc,r.rate*100,r.n)) end
 elseif cmd=='save' then local ok,msg=self:SaveFarmRoute(name); self:Print(ok and L["Route saved."] or msg)
 elseif cmd=='load' then self:Print(self:LoadFarmRoute(name) and L["Route loaded."] or L["Invalid or missing route."])
 elseif cmd=='delete' then self:DeleteSavedRoute(name)
 elseif cmd=='list' then for k in pairs(self.db.savedRoutes or {}) do self:Print(tostring(k)) end
 elseif cmd=='start' then
  if self.farmSession then self:Print(L["Session already active."]); return end
  if self.RememberFarmKill and self.db.settings and self.db.settings.bundled then self:EnsureData() end
  self.farmSession={start=GetTime(),startMap=self.PlayerMapPos(),money=self.ReadWallet(),kills=0,personalKills=0,loot={},bags=bags()}
  if self.CoachTick then
   self:FarmProfile().coach.checkpoint=nil
   self:BeginCoachTrip(self.farmSession)
   self:CoachTick(self.farmSession,true)
  end
  if self.BeginFarmComparison then self:BeginFarmComparison(self.farmSession) end
  if self.RefreshFarmTracker then self:RefreshFarmTracker() end
  self:Print(L["Farming session started."])
 elseif cmd=='stats' or cmd=='items' or cmd=='stop' then
  local f=self.farmSession; if not f then self:Print('No active farming session.'); return end
  local q=self:FarmSummary(f);stats(self,f,cmd=='items',q); self:Print(string.format('Estimated loot %.2fg/hour; %d unpriced items; %d personal kills',q.lootHourly/10000,q.unknown,q.kills)); if cmd=='stop' then self:FinishFarmSession(f,q); self.farmSession=nil; if self.RefreshFarmTracker then self:RefreshFarmTracker() end end
 else self:Print('/fgs farm start | stats | history | items | loot | price ITEM_ID COPPER | unprice ITEM_ID | skin ITEM_ID | stop | save NAME | load NAME | list | delete NAME') end
end
