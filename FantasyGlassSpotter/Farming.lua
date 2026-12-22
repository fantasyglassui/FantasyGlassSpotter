local _, ns = ...
local L = ns.L
local function valid(p) return type(p)=='table' and ns.ValidCoordinate(p.x) and ns.ValidCoordinate(p.y) end
local function store(self)
 if type(self.db.savedRoutes)~='table' then self.db.savedRoutes={} end
 return self.db.savedRoutes
end
function ns:SaveFarmRoute(name)
 local r=self.route; if not r or #name==0 or #name>80 or #r.stops>400 or not self.ValidID(r.mapID) then return false end
 local s=store(self); local n=0; for _ in pairs(s) do n=n+1 end
 if n>=50 and not s[name] then return false end
 local points={}; for _,p in ipairs(r.stops) do if not valid(p) then return false end; points[#points+1]={x=p.x,y=p.y} end
 if #points==0 then return false end
 s[name]={saved=name,t=time(),node=r.node,respawn=r.respawn,mapID=r.mapID,stops=points,kind=r.kind,label=r.label,npc=r.npc}; return true
end
function ns:LoadFarmRoute(name)
 local r=store(self)[name]; if type(r)~='table' or not self.ValidID(r.mapID) or type(r.stops)~='table' or #r.stops==0 or #r.stops>400 then return false end
 local points={}; for _,p in ipairs(r.stops) do if not valid(p) then return false end; points[#points+1]={x=p.x,y=p.y} end
 if self.RestoreFarmRoute then r.t=time(); return self:RestoreFarmRoute({node=r.node,saved=name,respawn=r.respawn,mapID=r.mapID,stops=points,idx=1,kind=r.kind,label=name,npc=r.npc}) end
 self:StartRoute({[r.mapID]=points},name,{mapID=r.mapID,kind=r.kind,wholeZone=true}); return true
end
local function readBags()
 local counts={}
 for bag=0,4 do
  local slots=C_Container.GetContainerNumSlots(bag)
  if type(slots)~="number" or slots<0 or slots>512 or slots%1~=0 then return end
  for slot=1,slots do
   local info=C_Container.GetContainerItemInfo(bag,slot)
   if info then
    local id,n=info.itemID,info.stackCount or 1
    if not ns.ValidID(id) or type(n)~="number" or n<1 or n>1000000 or n%1~=0 then return end
    counts[id]=(counts[id] or 0)+n
   end
  end
 end
 return counts
end
local function bags()
 if not C_Container or not C_Container.GetContainerNumSlots or not C_Container.GetContainerItemInfo then return end
 local ok,counts=pcall(readBags)
 if ok then return counts end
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
local function stats(self,f,detail)
 local elapsed=math.max(1,GetTime()-f.start); local money=GetMoney()-f.money
 self:Print(string.format(L["Session: %.1f min; %d observed deaths; %.1f deaths/hour; %.2f net gold/hour"],elapsed/60,f.kills,f.kills*3600/elapsed,money*0.36/elapsed))
 local now=bags(); if not now or not f.bags then return end
 local gains={}; local total=0
 for id,n in pairs(now) do local d=n-(f.bags[id] or 0); if d>0 then gains[#gains+1]={id=id,n=d}; total=total+d end end
 table.sort(gains,function(a,b) if a.n==b.n then return a.id<b.id end return a.n>b.n end)
 self:Print(string.format(L["Net positive bag gains: %d items, %.1f/hour (not confirmed loot)"],total,total*3600/elapsed))
 if detail then for i=1,math.min(20,#gains) do local g=gains[i]; self:Print(string.format(L["Item %d: +%d"],g.id,g.n)) end end
end
function ns:FarmCommand(rest)
 local cmd,name=rest:match('^(%S*)%s*(.-)$'); local s=store(self)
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
 elseif cmd=='save' then self:Print(self:SaveFarmRoute(name) and L["Route saved."] or L["Cannot save route."])
 elseif cmd=='load' then self:Print(self:LoadFarmRoute(name) and L["Route loaded."] or L["Invalid or missing route."])
 elseif cmd=='delete' then s[name]=nil; self:Print(L["Route removed."])
 elseif cmd=='list' then for k in pairs(s) do self:Print(tostring(k)) end
 elseif cmd=='start' then
  if self.farmSession then self:Print(L["Session already active."]); return end
  if self.RememberFarmKill and self.db.settings and self.db.settings.bundled then self:EnsureData() end
  self.farmSession={start=GetTime(),startMap=self.PlayerMapPos(),money=GetMoney(),kills=0,personalKills=0,loot={},bags=bags()}
  if self.BeginFarmComparison then self:BeginFarmComparison(self.farmSession) end
  if self.RefreshFarmTracker then self:RefreshFarmTracker() end
  self:Print(L["Farming session started."])
 elseif cmd=='stats' or cmd=='items' or cmd=='stop' then
  local f=self.farmSession; if not f then self:Print(L["No active farming session."]); return end
  stats(self,f,cmd=='items'); local q=self:FarmSummary(f); self:Print(string.format(L["Estimated loot %.2fg/hour; %d unpriced items; %d personal kills"],q.lootHourly/10000,q.unknown,q.kills)); if cmd=='stop' then self:FinishFarmSession(f,q); self.farmSession=nil; if self.RefreshFarmTracker then self:RefreshFarmTracker() end end
 else self:Print(L["Farm commands:"]..' /fgs farm start | stats | history | items | loot | price ITEM_ID COPPER | unprice ITEM_ID | skin ITEM_ID | stop | save NAME | load NAME | list | delete NAME') end
end
