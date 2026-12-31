-- Local, character-specific evidence. Never join chat lines to the most recent kill.
local _,ns=...
local L=ns.L
local function uint(x,max)
 return type(x)=="number" and x>=0 and x<=max and x%1==0
end
local function key(map,npc,skin)
 return map.."/"..npc..(skin and "/s" or "/l")
end
local function cleanSource(r)
 if type(r)~="table" or not ns.ValidID(r.map) or not ns.ValidID(r.npc) or
  not uint(r.n,100000000) or r.n<1 or not uint(r.at,1e11) then return end
 local t={map=r.map,npc=r.npc,skin=r.skin==true,n=r.n,at=r.at,items={}}
 local count=0
 for id,d in pairs(type(r.items)=="table" and r.items or {}) do
  if ns.ValidID(id) and type(d)=="table" and uint(d.hits,r.n) and uint(d.units,1e13) and d.units>=d.hits and d.hits>0 then
   t.items[id]={hits=d.hits,units=d.units}
   count=count+1; if count>=128 then break end
  end
 end
 return t
end
local function keep(t,k,limit)
 if t[k] then return end
 local n,oldest,when=0,nil,math.huge
 for id,r in pairs(t) do
  n=n+1
  if r.at<when then oldest,when=id,r.at end
 end
 if n>=limit then t[oldest]=nil end
end
ns.FarmKeep=keep
ns.FarmUInt=uint
function ns.FarmBonus(p) return p.mounted and (p.mountBonus or 60) or 0 end
function ns.FarmSpeed(p) return 7*(100+ns.FarmBonus(p))/100 end
-- Favorites and goal presets belong to the character. Only keep validated fields.
local function goal(v)
 if type(v)=="table" and uint(v.qty,1e6) and v.qty>0 and uint(v.minutes,180) and v.minutes>=5 then
  return {qty=v.qty,minutes=v.minutes}
 end
end
local function farmLabel(raw)
 if type(raw)~="string" or raw:find("[|%c]") or #raw>160 then return end
 local s=strtrim(raw)
 if select(2,s:gsub("[^\128-\191]",""))<=40 then return s end
end
local function cleanFavorite(f)
 local v=goal(f)
 if not v or not ns.ValidID(f.id) or not ns.ValidID(f.map) then return end
 if f.kind=="Gather" and type(f.node)=="string" and #f.node>0 and #f.node<=160 and not f.node:find("[|%c]") then
  v.node=f.node
 elseif (f.kind=="Skin" or f.kind=="Loot") and ns.ValidID(f.npc) then v.npc=f.npc
 else return end
 v.id,v.map,v.kind=f.id,f.map,f.kind
 local name=farmLabel(f.label)
 if name and name~="" then v.label=name end
 return v
end
local function indexOf(list,v)
 for i,t in ipairs(list) do
  if t.id==v.id and t.kind==v.kind and t.node==v.node and t.map==v.map and t.npc==v.npc and t.qty==v.qty and t.minutes==v.minutes then return i end
 end
end
local function restoreFarms(p,old)
 p.quickFarms={};p.quickGoals={}
 local function accept(raw)
  local v=cleanFavorite(raw)
  if v and #p.quickFarms<16 and not indexOf(p.quickFarms,v) then p.quickFarms[#p.quickFarms+1]=v end
 end
 accept(old.quickFavorite)
 if type(old.quickFarms)=="table" then for i=1,16 do accept(old.quickFarms[i]) end end
 p.quickFavorite=p.quickFarms[1]
 if type(old.quickGoals)=="table" then for i=1,3 do p.quickGoals[i]=goal(old.quickGoals[i]) end end
end
function ns:FavoriteIndex(v)
 if v then return indexOf(self:FarmProfile().quickFarms,v) end
end
function ns:EditFavorite(entry,raw,position)
 local p=self:FarmProfile()
 local list=p.quickFarms
 local i=self:FavoriteIndex(entry)
 if not i or list[i]~=entry or not uint(position,#list) or position<1 then
  return false,"This favorite changed. Reopen Favorites and try again."
 end
 local label=farmLabel(raw)
 if not label then return false,"Use up to 40 characters without formatting codes or line breaks." end
 entry.label=label~="" and label or nil
 if i~=position then table.remove(list,i);table.insert(list,position,entry) end
 p.quickFavorite=list[1]
 return true
end
function ns:ChangeFavorite(raw,remove)
 local v=cleanFavorite(raw)
 if not v then return false,"Check the item, location and goal." end
 local p=self:FarmProfile()
 local list=p.quickFarms
 local i=indexOf(list,v)
 if remove then
  if not i then return false,"This favorite has already changed." end
  table.remove(list,i)
 else
  if i then return false,"Already saved." end
  if #list>=16 then return false,"All 16 slots are full. Open Favorites and remove a farm first." end
  table.insert(list,1,v)
 end
 p.quickFavorite=list[1]
 return true,remove and "Favorite removed." or "Saved for this character. Open Favorites to see all farms."
end

local profile
function ns:FarmProfile()
 if profile then return profile end
 local old=type(FantasyGlassSpotterFarmDB)=="table" and FantasyGlassSpotterFarmDB or {}
 local p={sources={},markets={},runs={},smart=old.smart==true,adaptive=old.adaptive==true,
  mounted=old.mounted==true,cost=uint(old.cost,1e9) and old.cost or 0}
 p.mountBonus=uint(old.mountBonus,200) and old.mountBonus>0 and old.mountBonus or 60
 if self.CleanFarmTravel then self:CleanFarmTravel(p,old) end
 if self.CleanSwitchResults then self:CleanSwitchResults(p,old) else p.results={} end
 if self.CleanLapHistory then self:CleanLapHistory(p,old) end
 if self.ValidID(old.goal) and uint(old.count,1000000) and old.count>0 then p.goal,p.count=old.goal,old.count end
 local n=0
 for _,r in pairs(type(old.sources)=="table" and old.sources or {}) do
  local t=cleanSource(r)
  if t then
   p.sources[key(t.map,t.npc,t.skin)]=t
   n=n+1; if n>=512 then break end
  end
 end
 if self.CleanFarmEconomy then self:CleanFarmEconomy(p,old) end
 if self.CleanFarmField then self:CleanFarmField(p,old) end
 if self.CleanCoach then self:CleanCoach(p,old) end
 restoreFarms(p,old)
 profile=p; FantasyGlassSpotterFarmDB=p
 return p
end

-- Only single-source windows linked to a recent personal kill on the same map
-- count. Loot and skinning observations use separate denominators.
function ns:RememberFarmKill(s,guid,npc)
 local map=self.PlayerMapPos()
 if not map or (self.db.settings and (self.db.settings.bundled==false or self.db.settings.record==false)) or not ((self.foreverSpawns or {})[npc] or {})[map] then return end
 if s.comparison and s.comparison.npc==npc and s.comparison.mapID==map then
  s.routeKills=(s.routeKills or 0)+1
 end
 local index=s.seenKills.next
 local ring=s.sourceRing or {}; s.sourceRing=ring
 local keys=s.sourceKeys or {}; s.sourceKeys=keys
 if ring[index] then keys[ring[index]]=nil end
 ring[index]=guid
 keys[guid]={map=map,npc=npc,when=GetTime()}
end
local function window(s)
 if not (GetLootSourceInfo and GetNumLootItems and GetLootSlotLink and s.sourceKeys) then return end
 local n=ns.clean(GetNumLootItems())
 if not uint(n,100) or n<1 then return end
 local guid,source,kind
 local drops={}
 for i=1,n do
  local g,qty,more=GetLootSourceInfo(i)
  g,qty=ns.clean(g),ns.clean(qty)
  if type(g)~="string" or more~=nil or (guid and g~=guid) then return end
  guid=g; source=s.sourceKeys[g]
  if not source or not s.seenKills.keys[g] or GetTime()-source.when>180 then return end
  local link=ns.clean(GetLootSlotLink(i))
  if type(link)=="string" then
   local id=tonumber(link:match("|Hitem:(%d+)"))
   if not ns.ValidID(id) or not uint(qty,100000) or qty<1 then return end
   local loot=((ns.foreverLoot or {})[id] or {})[source.npc]
   local skin=((ns.foreverSkinning or {})[id] or {})[source.npc]
   if loot and skin then return end
   if skin or loot then
    local tag=skin and "skin" or "loot"
    if kind and tag~=kind then return end
    kind=tag; drops[id]=(drops[id] or 0)+qty
   end
  elseif not GetLootSlotType or not LOOT_SLOT_MONEY or ns.clean(GetLootSlotType(i))~=LOOT_SLOT_MONEY then
   return
  else
   if kind=="skin" then return end
   kind="loot"
  end
 end
 if not kind or source[kind] or ns.PlayerMapPos()~=source.map then return end
 local p=ns:FarmProfile()
 local k=key(source.map,source.npc,kind=="skin")
 local row=p.sources[k]
 if not row then
  keep(p.sources,k,512)
  row={map=source.map,npc=source.npc,skin=kind=="skin",n=0,items={}}
  p.sources[k]=row
 end
 source[kind]=true
 row.n=row.n+1; row.at=time()
 for id,amount in pairs(drops) do
  local d=row.items[id] or {hits=0,units=0}
  d.hits=d.hits+1; d.units=d.units+amount; row.items[id]=d
 end
 s.observed=(s.observed or 0)+1
 return true
end
function ns:ObserveFarmWindow(s,fromItem)
 -- Recording may have been turned off between the kill and the loot window.
 local settings=self.db and self.db.settings
 if fromItem or (settings and (settings.record==false or settings.bundled==false)) then return end
 if self.ObserveFieldWindow then
  local ok,handled=pcall(self.ObserveFieldWindow,self)
  if ok and handled then return end
 end
 local ok,matched=pcall(window,s)
 if ok and matched then self.farmMatched=(self.farmMatched or 0)+1
 else self.farmSkipped=(self.farmSkipped or 0)+1 end
end

-- Wilson bounds measure uncertainty of the observed hit fraction. Stack sizes
-- are treated separately. The bounds cannot correct missing client events.
local function interval(h,n)
 local p=h/n
 local z=1.96
 local center=p+z*z/(2*n)
 local half=z*math.sqrt((p*(1-p)+z*z/(4*n))/n)
 local den=1+z*z/n
 return math.max(0,(center-half)/den),math.min(1,(center+half)/den)
end
function ns:FarmEvidence(map,npc,id,skin,sample)
 local row=self:FarmProfile().sources[key(map,npc,skin)]
 local n=row and row.n or 0
 local d=row and row.items[id]
 local hits,units=d and d.hits or 0,d and d.units or 0
 local low,high=interval(sample[1],sample[2])
 local personalLow,personalHigh
 if n>0 then personalLow,personalHigh=interval(hits,n) end
 local rate=sample[3]/sample[2]
 local below=n>=20 and personalHigh<low
 -- Limit the community weight to 20 attempts as personal samples accumulate.
 local prior=math.min(20,sample[2])
 local blend=(units+rate*prior)/(n+prior)
 local support=(n+sample[2])/(n+sample[2]+20)
 return {n=n,hits=hits,units=units,low=low,high=high,personalLow=personalLow,personalHigh=personalHigh,
  below=below,expected=rate,blend=blend,score=blend*support*(below and .75 or 1)}
end

function ns:PersonalizeFarmPlan(row)
 local sum,score,n,weak=0,0,0,false
 row.evidence={}
 local data=row.skin and self.foreverSkinning or self.foreverLoot
 for _,d in ipairs(row.details) do
  for _,npc in ipairs(row.npcs) do
   local sample=data[d.item][npc]
   if sample then
    local e=self:FarmEvidence(row.map,npc,d.item,row.skin,sample)
    e.npc=npc; e.item=d.item
    row.evidence[#row.evidence+1]=e
    n=math.max(n,e.n); weak=weak or e.below
    sum=sum+e.blend; score=score+e.score
   end
  end
 end
 row.personalN=n; row.weak=weak
 row.personalYield=sum*100/#row.npcs
 row.smartScore=score/#row.npcs
end
function ns:FarmEvidenceTip(tip,row)
 for _,e in ipairs(row.evidence or {}) do
  local label=(#row.evidence>1 and ((ns:NpcName(e.npc) or e.npc).." / "..(ns:ItemName(e.item) or e.item).."   ") or "")
  tip:AddLine(label..string.format(L["Community drop interval %.1f–%.1f%%"],100*e.low,100*e.high),.7,.9,1,true)
  if e.n>0 then
   tip:AddLine(string.format(L["Yours  %d/%d hits, %.1f vs %.1f units per 100"],e.hits,e.n,100*e.units/e.n,100*e.expected),1,.9,.6,true)
   if e.below then tip:AddLine(L["Lower observed drop rate here. Try another source."],1,.6,.4,true) end
  end
 end
 tip:AddLine(L["95% Wilson intervals. Personal samples cover matched windows only."],.7,.8,.9,true)
end
