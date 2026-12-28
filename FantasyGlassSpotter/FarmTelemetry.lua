local _, ns = ...
local L = ns.L
-- Only keep temporary deduplication keys in the active session.
local function readable(value)
 if ns.clean then return ns.clean(value) end
 return value
end
local function repeated(s,field,key)
 local cache=s[field]
 if not cache then cache={next=1,keys={},ring={}}; s[field]=cache end
 if cache.keys[key] then return true end
 local old=cache.ring[cache.next]
 if old then cache.keys[old]=nil end
 cache.keys[key]=true
 cache.ring[cache.next]=key
 cache.next=cache.next%256+1
 return false
end

-- Count a readable creature identity only once, even on repeated PARTY_KILL.

function ns:RecordFarmCombat(subevent,source,dest,flags,direct)
 local s=self.farmSession
 if not s or readable(subevent)~="PARTY_KILL" then return end
 source,dest=readable(source),readable(dest)
 if type(source)~="string" or type(dest)~="string" or #dest>160 or source=="" then return end
 if source~=ns.ReadUnitGUID("player") and source~=ns.ReadUnitGUID("pet") then return end
 local npc=tonumber(dest:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-%x+$")
    or dest:match("^Vehicle%-%d+%-%d+%-%d+%-%d+%-(%d+)%-%x+$") or "")
 if not self.ValidID(npc) then return end
 if not direct then
  flags=readable(flags)
  local mask=COMBATLOG_OBJECT_TYPE_NPC
  if type(flags)~="number" or not (flags>=0 and flags<4294967296 and flags%1==0)
    or type(mask)~="number" or mask<=0 or mask%1~=0 then return end
  -- NPC is a single flag. Division also works on clients without bit.band.
  if math.floor(flags/mask)%2~=1 then return end
 end
 if repeated(s,"seenKills",dest) then return end
 s.personalKills=(s.personalKills or 0)+1
 if self.RememberFarmKill then self:RememberFarmKill(s,dest,npc) end
 return true
end
-- Compile localized self-loot formats, including positional placeholders.
local patterns={}
local function lootPattern(fmt)
 if patterns[fmt] then return patterns[fmt][1],patterns[fmt][2] end
 local parts,order={},{}; local i=1
 while i<=#fmt do
  local rest=fmt:sub(i); local pos,kind=rest:match('^%%(%d+)%$([sd])'); local token
  if pos then token='%'..pos..'$'..kind else kind=rest:match('^%%([sd])'); if kind then token='%'..kind end end
  if token then
   parts[#parts+1]=kind=='s' and '(.-)' or '(%d+)'; order[#order+1]=kind; i=i+#token
  else
   local ch=fmt:sub(i,i); if rest:sub(1,2)=='%%' then i=i+1 end
   parts[#parts+1]=ch:gsub('([^%w])','%%%1'); i=i+1
  end
 end
 local pattern='^'..table.concat(parts)..'$'; patterns[fmt]={pattern,order}; return pattern,order
end
-- The single-item placeholder can otherwise swallow an invalid stack
-- suffix or even a second hyperlink. Only accept one complete item link.
local function linkedItem(text)
 local first,last,id=text:find("|Hitem:(%d+)")
 if not first or text:find("|H",last+1,true) then return end
 -- Quantity-first locales must not accept an invalid count as part of %s.
 if first>1 then
  local prefix=text:sub(1,first-1)
  if not (prefix:match("^%s*|c%x%x%x%x%x%x%x%x$") or prefix:match("^%s*|cn[%w_]+:$") or prefix:match("^%s*$")) then return end
 end
 local sep=text:sub(last+1,last+1)
 if sep~=":" and sep~="|" then return end
 local name=text:find("|h",last+1,true)
 local finish=name and text:find("|h",name+2,true)
 if not finish or finish==name+2 then return end
 local tail=text:sub(finish+2)
 if tail~="" and not tail:gsub("|r",""):match("^%s*$") then return end
 return tonumber(id)
end
function ns:RecordFarmLoot(message,line)
 if self.clean then message=self.clean(message) end
 local s=self.farmSession; if not s or type(message)~='string' or #message>4096 then return end
 for _,fmt in ipairs({LOOT_ITEM_SELF_MULTIPLE or '',LOOT_ITEM_PUSHED_SELF_MULTIPLE or '',LOOT_ITEM_SELF or '',LOOT_ITEM_PUSHED_SELF or ''}) do
  if type(fmt)=='string' and fmt~='' then
   local pattern,order=lootPattern(fmt); local captures={message:match(pattern)}
   local id,n
   for i,kind in ipairs(order) do local v=captures[i]; if v then if kind=='s' then id=linkedItem(v) elseif kind=='d' then n=tonumber(v) end end end
   n=n or 1
   if self.ValidID(id) and n>=1 and n<=100000 then
    line=readable(line)
    if type(line)=="number" and line>0 and line<math.huge and repeated(s,"seenLootLines",line) then return end
    local a=self.lapClock
    if a and a.session==s and a.start and self.db.settings.record and (not a.targets or a.targets[id]) then
     a.units=a.units+n
     if a.counts then a.counts[id]=a.counts[id]+n end
    end
    s.lootRevision=(s.lootRevision or 0)+1
    s.loot=s.loot or {}; s.loot[id]=(s.loot[id] or 0)+n
    if self.RunLoot then self:RunLoot(s,n,id) end
    if s.switchTrial then self:UpdateSwitchResult(s) end
    if self.CoachLoot then
     local ok,err=pcall(self.CoachLoot,self,s,id,n)
     if not ok then self:LogError("Coach loot",err) end
    end
    return true
   end
   if id then return end -- Never reinterpret a malformed stack as a single drop.
  end
 end
end
local function validPrice(p) return type(p)=='number' and p>=0 and p<1e12 end
function ns:FarmUnitPrice(id)
 local manual=self.db and self.db.farmPrices
 local p=type(manual)=='table' and manual[id]
 if validPrice(p) then
  if self.TrackFarmQuote then self:TrackFarmQuote(id,p,'manual') end
  return p,'manual'
 end
 if self.MarketPrice then
  local ok,price,kind=pcall(self.MarketPrice,self,id)
  if ok and kind=="ah" and validPrice(price) and price>0 then
   if self.TrackFarmQuote then self:TrackFarmQuote(id,price,"Spotter scan") end
   return price,"Spotter scan"
  end
 end
 local root=type(Auctionator)=='table' and Auctionator.API
 local api=type(root)=='table' and root.v1
 if type(api)=='table' and type(api.GetAuctionPriceByItemID)=='function' then
  local ok,v=pcall(api.GetAuctionPriceByItemID,'FantasyGlassSpotter',id)
  if ok and validPrice(readable(v)) and v>0 then
   if self.TrackFarmQuote then self:TrackFarmQuote(id,v,'Auctionator cached') end
   return v,'Auctionator cached'
  end
 end
 return nil,'unknown'
end
function ns:FarmLootValue(s,quotes)
 local total,unknown,priced=0,0,0
 for id,n in pairs(s.loot or {}) do
  local price,origin=self:FarmUnitPrice(id)
  if quotes then quotes[id]={price=price,origin=origin} end
  if price then total=total+price*n; priced=priced+n else unknown=unknown+n end
 end
 return total,unknown,priced
end
function ns:FarmAuctionFee()
 local v=self.db and self.db.farmAuctionFee
 if type(v)=='number' and v>=0 and v<=100 then return v end
 return 5
end
-- The dashboard clock ticks each second. Refresh the market snapshot on changes
-- or every 30 seconds. Explicit summaries and final history always recalculate.
function ns:FarmSummary(s,display)
 local now=GetTime()
 local elapsed=math.max(1,now-s.start)
 -- All live views share one price sample. Session close takes a fresh one.
 -- The transient quote cache never enters either SavedVariables table.
 local quotes
 local c=display and s.displayValue
 if not c or c.items~=s.lootRevision or c.prices~=self.farmPriceRevision or
   c.source~=(self.db.settings and self.db.settings.priceSource) or c.provider~=Auctionator or now<c.at or now-c.at>=30 then
  if self.ArchiveFarmRun and (not display or self.LiveLedger) then quotes={} end
  local v,u,p=self:FarmLootValue(s,quotes)
  c={value=v,unknown=u,priced=p,items=s.lootRevision,prices=self.farmPriceRevision,at=now,provider=Auctionator,source=self.db.settings and self.db.settings.priceSource,quotes=quotes}
  if display then s.displayValue=c end
 end
 local value,unknown,priced=c.value,c.unknown,c.priced
 local fee=self:FarmAuctionFee(); local factor=1-fee/100
 local wallet=s.money and self.ReadWallet()
 return {quotes=quotes,fee=fee,elapsed=elapsed,kills=s.personalKills or 0,net=wallet and (wallet-s.money),loot=value,unknown=unknown,priced=priced,lootHourly=value*3600/elapsed, auctionNetEstimate=value*factor, auctionNetHourly=value*factor*3600/elapsed}
end
local f=CreateFrame('Frame')
local function register(event)
 local ok,result=pcall(f.RegisterEvent,f,event); return ok and result~=false
end
ns.farmLootEventAvailable=register("CHAT_MSG_LOOT")
-- Forever restricts combat-log registration itself. A pcall cannot suppress
-- the client warning. Use the direct event only, even when a reader exists.
ns.farmPartyKillAvailable=register("PARTY_KILL")

register("PLAYER_FLAGS_CHANGED")
register("PLAYER_DEAD")
register("PLAYER_ALIVE")
register("PLAYER_UNGHOST")
ns.farmWindowAvailable=register("LOOT_OPENED")


local function closeSession()
 local s=ns.farmSession
 if not s or not ns.db then return end
 if ns.CoachCheckpoint then
  local ok,err=pcall(ns.CoachCheckpoint,ns,s)
  if not ok then ns:LogError("Coach checkpoint",err) end
 end
 -- A clean reload/logout is a session boundary. Save totals, never raw GUIDs or bag data.
 local summary=ns:FarmSummary(s)
 if summary.elapsed>=60 or summary.kills>0 or next(s.loot or {}) or (summary.net and summary.net~=0) then
  ns:FinishFarmSession(s,summary,true)
 elseif s.switchTrial then
  ns:UpdateSwitchResult(s,"reload")
 end
 ns.farmSession=nil
end

-- Tools owns the combined logout handler. Standalone installations of
-- the telemetry module still need their own session boundary.
if ns.SetFarmLogoutHandler then ns.SetFarmLogoutHandler(closeSession)
else register("PLAYER_LOGOUT") end

f:SetScript("OnEvent",function(_,event,msg,...)
 local ok,err
 if event=="PLAYER_FLAGS_CHANGED" or event=="PLAYER_DEAD" or event=="PLAYER_ALIVE" or event=="PLAYER_UNGHOST" then
  if not ns.farmSession or not ns.CheckFarmBreak then return end
  if event=="PLAYER_FLAGS_CHANGED" and msg~="player" then return end
  ok,err=pcall(ns.CheckFarmBreak,ns,ns.farmSession,event=="PLAYER_DEAD")
 elseif event=="CHAT_MSG_LOOT" then
  ns.farmLootEventsSeen=(ns.farmLootEventsSeen or 0)+1
  if not ns.farmSession then return end
  local line=select(10,...)
  ok,err=pcall(ns.RecordFarmLoot,ns,msg,line)
 elseif event=="PARTY_KILL" then
  ns.farmPartyEventsSeen=(ns.farmPartyEventsSeen or 0)+1
  if not ns.farmSession then return end
  local dest=...
  ok,err=pcall(ns.RecordFarmCombat,ns,event,msg,dest,nil,true)
 elseif event=="LOOT_OPENED" then
  if not ns.farmSession or not ns.ObserveFarmWindow then return end
  local fromItem=...
  if ns.ProfileCall then ok,err=ns:ProfileCall("loot window",ns.ObserveFarmWindow,ns,ns.farmSession,fromItem)
  else ok,err=pcall(ns.ObserveFarmWindow,ns,ns.farmSession,fromItem) end
 elseif event=="PLAYER_LOGOUT" then
  ok,err=pcall(closeSession)
 else return end
 if not ok and ns.LogError then ns:LogError("farm "..event,err) end
end)

-- Bounded, local session summaries. Do not attribute nearby deaths or cash to a mob.
local function bounded(n,max) return type(n)=="number" and n>=0 and n<=max end
function ns:ValidateFarmHistory()
 local list=self.db.farmHistory
 local clean={}
 if type(list)=="table" then
  for i=1,20 do
   local s=list[i]
   if type(s)=="table" and bounded(s.elapsed,31536000) and s.elapsed>=1
    and bounded(s.kills,1e9) and s.kills%1==0 and bounded(s.unknown,1e12) and s.unknown%1==0
    and bounded(s.estimate,1e28) and type(s.cash)=="number" and math.abs(s.cash)<1e18 then
    clean[#clean+1]={elapsed=s.elapsed,kills=s.kills,unknown=s.unknown,estimate=s.estimate,cash=s.cash,cashUnavailable=s.cashUnavailable==true or nil,
      map=self.ValidID(s.map) and s.map or nil,finished=bounded(s.finished,1e11) and math.floor(s.finished) or nil,auto=s.auto==true or nil}
   end
  end
 end
 self.db.farmHistory=clean
end
function ns:FinishFarmSession(s,q,auto)
 if s.closed then return end
 if self.lapClock then self:StopLapClock("Session ended. Only completed laps were kept.") end
 if self.CoachTick then pcall(self.CoachTick,self,s,true) end
 self:ValidateFarmHistory()
 local list=self.db.farmHistory
 table.insert(list,1,{elapsed=q.elapsed,kills=q.kills,unknown=q.unknown,estimate=q.auctionNetEstimate,
  cash=q.net or 0,cashUnavailable=q.net==nil or nil,map=s.startMap,auto=auto or nil,finished=time and time() or nil})
 list[21]=nil
 if s.switchTrial then self:UpdateSwitchResult(s,auto and 'reload' or 'ended') end
 s.closed=true
 if self.ArchiveFarmRun then
  local ok,err=pcall(self.ArchiveFarmRun,self,s,q,auto)
  if not ok and self.LogError then self:LogError("farm run archive",err) end
 end
end
function ns:ShowFarmHistory()
 local rows=self.db.farmHistory or {}
 if #rows==0 then return self:Print(L["Stop a farming session to save its totals."]) end
 local seconds,loot,cash,unknown=0,0,0,0
 local missing=false
 for i,s in ipairs(rows) do
  seconds=seconds+s.elapsed; loot=loot+s.estimate; cash=cash+s.cash; unknown=unknown+s.unknown
  missing=missing or s.cashUnavailable
  local amount=s.cashUnavailable and "Cash unavailable" or string.format("%.2fg cash change",s.cash/10000)
  self:Print(string.format("#%d  %s  /  %.1f min  /  %d kills  /  %s  /  %.2fg priced loot  /  %d unpriced",
    i,s.map and ("started in "..self.GetMapName(s.map)) or "start map unknown",s.elapsed/60,s.kills,amount,s.estimate/10000,s.unknown))
 end
 local rate=missing and "Cash rate unavailable" or string.format("%.2fg cash change per hour",cash*0.36/seconds)
 self:Print(string.format("%d sessions  /  %s  /  %.2fg estimated loot after fees per hour  /  %d unpriced",
  #rows,rate,loot*0.36/seconds,unknown))
end
