local _, ns = ...
local L = ns.L
local fmt = string.format
-- Single items retain separate mob rows. For a basket, choose one source per item
-- on each map, then count each distinct selected mob once.
local function targets(self,query,skin)
 if type(query)~="string" or #query>256 then return nil,L["Enter up to five names or IDs."] end
 local source=skin and (self.foreverSkinning or {}) or (self.foreverLoot or {})
 local ids,seen={},{}
 for part,ending in (query..","):gmatch("([^,]*),()") do
  part=part:match("^%s*(.-)%s*$")
  if #ids>=5 then return nil,L["Choose at most five items."] end
  local id=self:ResolveFarmItem(part,skin)
  if not id then
   if ending<=#query+1 then return nil,L["Check the names or IDs before the last comma."] end
   return nil,L["Use exact names or IDs separated by commas."],true
  end
  if not source[id] then return nil,fmt(skin and L["No skinning records for item %d."] or L["No loot records for item %d."],id) end
  if not seen[id] then ids[#ids+1]=id; seen[id]=true end
 end
 return ids
end

local function distance(self,flat,w,h,x,y)
 if not w or not h or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) then return end
 local best=math.huge
 for i=1,#flat-1,2 do
  local sq=((flat[i]/100-x)*w)^2+((flat[i+1]/100-y)*h)^2
  if sq<best then best=sq end
 end
 return math.sqrt(best)
end

function ns:BuildFarmPlan(query,skin,mode)
 if not self:EnsureData() then return {},L["The farming database is unavailable."] end
 local ids,why,browse=targets(self,query,skin)
 if not ids then return {},why,nil,browse end
 local data=skin and self.foreverSkinning or self.foreverLoot
 local prices,origin={},{}
 for _,id in ipairs(ids) do
  prices[id],origin[id]=self:FarmUnitPrice(id)
  if mode=="Value" and not prices[id] then
   return {},fmt(L["Price missing for item %d. Choose Set price or switch to Yield."],id),id
  end
 end
 local current,x,y=self.PlayerMapPos()
 local w,h
 if current then w,h=self.MapYards(current) end
 if mode=="Nearby" and (not w or not h or not self.ValidCoordinate(x) or not self.ValidCoordinate(y)) then
  return {},"Nearby needs a player position and map scale. Try Yield."
 end
 local zones,rows={},{}
 for _,id in ipairs(ids) do
  local ranked=self:RankFarmSources(id,skin)
  for _,r in ipairs(ranked) do
   if mode~="Nearby" or current==r.map then
    if mode=="Smart" and self.FarmEvidence then
     r.smart=self:FarmEvidence(r.map,r.npc,id,skin,data[id][r.npc]).score
    end
    if mode=="My spots" then r.localCount=self:FarmLocalComparison(r.npc,r.map) or 0 end
    if current==r.map then r.range=distance(self,self.foreverSpawns[r.npc][r.map],w,h,x,y) end
    if mode=="My spots" and r.localCount==0 then
     -- Keep only personally corroborated mob/map pairs.
    elseif #ids==1 then
     r.npcs={r.npc}
     rows[#rows+1]=r
    else
     local pool=zones[r.map] or {}
     zones[r.map]=pool
     if not pool[id] or (mode=="Smart" and r.smart and r.smart>pool[id].smart) or (mode=="Nearby" and r.range<pool[id].range)
      or (mode=="My spots" and r.localCount>pool[id].localCount) then pool[id]=r end
    end
   end
  end
 end
 for map,pool in pairs(zones) do
  local row={map=map,npcs={},spots=0,samples=math.huge,localCount=0}
  local seen={}
  for _,id in ipairs(ids) do
   local r=pool[id]
   if r and not seen[r.npc] then
    row.npcs[#row.npcs+1]=r.npc
    row.spots=row.spots+r.spots
    row.localCount=row.localCount+(r.localCount or 0)
    seen[r.npc]=true
    if r.range then row.range=math.min(row.range or math.huge,r.range) end
   end
  end
  rows[#rows+1]=row
 end
 local fee=self:FarmAuctionFee()
 local quotes={}
 for _,row in ipairs(rows) do
  row.targets,row.coverage,row.details=#ids,0,{}
  row.units,row.net,row.adjusted,row.valueScore=0,0,0,0
  row.fee,row.skin=fee,skin
  local complete=true
  for _,id in ipairs(ids) do
   local quantity,adjusted,minimum=0,0,math.huge
   for _,npc in ipairs(row.npcs) do
    local sample=data[id][npc]
    if sample then
     quantity=quantity+sample[3]/sample[2]
     adjusted=adjusted+sample[3]/(sample[2]+20)
     minimum=math.min(minimum,sample[2])
    end
   end
   local units=100*quantity/#row.npcs
   row.details[#row.details+1]={item=id,units=units,price=prices[id],origin=origin[id]}
   if quantity>0 then
    row.coverage=row.coverage+1
    row.samples=math.min(row.samples,minimum)
    row.units=row.units+units
    row.adjusted=row.adjusted+adjusted/#row.npcs
    if prices[id] then
     local unitNet=prices[id]*(1-fee/100)
     row.net=row.net+units*unitNet
     row.valueScore=row.valueScore+adjusted*unitNet/#row.npcs
    else complete=false end
   end
  end
  if not complete then row.net=nil end
  if self.PersonalizeFarmPlan then self:PersonalizeFarmPlan(row) end
  if self.FarmProfit then self:FarmProfit(row,quotes) end
 end
 table.sort(rows,function(a,b)
  if a.coverage~=b.coverage then return a.coverage>b.coverage end
  if mode=="Smart" and a.smartScore~=b.smartScore then return a.smartScore>b.smartScore end
  if mode=="Sale" and a.proceeds~=b.proceeds then
   if not a.proceeds or not b.proceeds then return a.proceeds~=nil end
   return a.proceeds>b.proceeds
  end
  if mode=="Nearby" and a.range~=b.range then return a.range<b.range end
  if mode=="My spots" and a.localCount~=b.localCount then return a.localCount>b.localCount end
  if mode=="Value" and a.valueScore~=b.valueScore then return a.valueScore>b.valueScore end
  if a.adjusted~=b.adjusted then return a.adjusted>b.adjusted end
  if a.samples~=b.samples then return a.samples>b.samples end
  if (a.map==current)~=(b.map==current) then return a.map==current end
  if a.map~=b.map then return a.map<b.map end
  return a.npcs[1]<b.npcs[1]
 end)
 if #rows==0 and mode=="My spots" then return {},L["No personal sighting clusters within 60 yd of these community points. Try Yield."] end
 if #rows==0 then return {},L["No mapped sources here. Try another sort or source type."] end
 return rows
end

-- Personal rows use their own layer. Community routes always use native points.
function ns:FarmPlanPoints(row)
 local points,seen={},{}
 if type(row)~="table" or not self.ValidID(row.map) then return points end
 local function add(flat)
  if type(flat)~="table" then return end
  for i=1,#flat-1,2 do
   local key=flat[i].."/"..flat[i+1]
   if not seen[key] then
    seen[key]=true
    points[#points+1]={x=flat[i]/100,y=flat[i+1]/100,db=true,nativeForever=true}
   end
  end
 end
 if row.mine then
  for _,q in ipairs(self:FarmProfile().finds) do
   if q.node==row.node and q.map==row.map then points[#points+1]=q end
  end
 elseif row.node then add(((self.foreverNodes or {})[row.node] or {})[row.map])
 else
  for _,npc in ipairs(row.npcs or {}) do
   local flat=((self.foreverSpawns or {})[npc] or {})[row.map]
   if not flat then return {} end
   add(flat)
  end
 end
 return points
end

function ns:RouteForFarmPlan(row)
 if row.npc then return self:RouteForFarmSource(row.npc,row.map) end
 local points=self:FarmPlanPoints(row)
 if row.node then
  return self:StartRoute({[row.map]=points},row.node,{mapID=row.map,node=row.node,kind="node",wholeZone=true})
 end
 local label=fmt(L["%s  %d/%d items"],row.skin and L["Skinning"] or L["Loot"],row.coverage,row.targets)
 self:StartRoute({[row.map]=points},label,{mapID=row.map,kind="item",wholeZone=true})
end

function ns:FarmPlanTooltip(button,r)
 local tip=GameTooltip
 tip:SetOwner(button,"ANCHOR_RIGHT")
 tip:SetText(self.GetMapName(r.map) or tostring(r.map))
 local close,far,scaled=0,0,true
 for _,npc in ipairs(r.npcs) do
  tip:AddLine(self:NpcName(npc) or (L["NPC "]..npc),1,1,1)
  local a,b=self:FarmLocalComparison(npc,r.map)
  if a then close=close+a; far=far+b else scaled=false end
 end
 if r.range then tip:AddLine(fmt(L["Nearest mapped point  %.0f yd in a straight line"],r.range)) end
 tip:AddLine(fmt(L["%d positions  /  %s sample strength  /  min n = %d"],r.spots,self:FarmSampleStrength(r.samples),r.samples))
 if scaled then tip:AddLine(fmt(L["Your clusters within 60 yd  %d     Farther away  %d"],close,far))
 else tip:AddLine(L["Map scale unavailable for comparison."]) end
 tip:AddLine(L["Sightings use player positions. Samples span all maps."],.8,.8,.8)
 tip:AddLine(r.skin and L["Estimated items per 100 skins"] or L["Estimated items per 100 loots"],.45,.85,1)
 for _,d in ipairs(r.details) do
  local item=self:ItemName(d.item) or (L["Item "]..d.item)
  local qty=d.units>0 and fmt("%.2f",d.units) or L["No observed source"]
  tip:AddLine(item.."   "..qty.."   ("..L[d.origin]..")",1,1,1,true)
 end
 if #r.npcs>1 then tip:AddLine(L["Assumes equal attempts per listed mob type."],.8,.8,.8) end
 tip:AddLine(r.net and fmt(L["Priced loot after %.1f%% fee  %.3fg per 100"],r.fee,r.net/10000)
   or L["Missing prices. Value estimate unavailable."],.95,.8,.4)
 tip:AddLine(L["Ranking discounts small samples. Travel time is excluded."],.8,.8,.8)
 if self.FarmEvidenceTip then
  self:FarmEvidenceTip(tip,r)
  if r.proceeds then
   tip:AddLine(fmt(L["Best sale mix %.3fg per 100  /  %s"],r.proceeds/10000,L[r.profitGrade]),.6,1,.7)
   for _,d in ipairs(r.details) do
    if d.sale then tip:AddLine((self:ItemName(d.item) or (L["Item "]..d.item)).."   "..L[d.sale.choice].."   "..d.sale.freshness) end
   end
   if r.trip then
    tip:AddLine(fmt(L["Direct approach ~%ds, %.3fg budget  /  %.3fg left"],math.floor(r.travel+.5),r.trip/10000,r.afterTrip/10000))
   else tip:AddLine(L["Travel unknown outside the current map."]) end
  else tip:AddLine(L["Incomplete sale prices."]) end
 end
 tip:Show()
end
