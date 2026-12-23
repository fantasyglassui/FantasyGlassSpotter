local ADDON, ns = ...

local function finite(v) return type(v)=="number" and v==v and math.abs(v)<math.huge end
function ns:ValidateSavedData()
 local db=self.db
 local removed=0
 for _,k in ipairs({"mobs","tracked","settings","kills","watchlist","rareLog","rareAlerted","recentSearches"}) do
  if type(db[k])~="table" then if db[k]~=nil then removed=removed+1 end;db[k]={} end
 end
 local function plain(v)
  if type(v)=="string" and #v<=160 and not v:find("[|%c]") then return v end
 end
 if type(db.sharedRespawn)~="table" then db.sharedRespawn={} end
 local sharedCount=0
 for id,rows in pairs(db.sharedRespawn) do
  if not self.ValidID(id) or type(rows)~="table" or sharedCount>=500 then db.sharedRespawn[id]=nil else
   sharedCount=sharedCount+1; local clean={}; for _,v in ipairs(rows) do if finite(v) and v>=15 and v<=172800 and #clean<20 then clean[#clean+1]=v end end; db.sharedRespawn[id]=clean
  end
 end
 for id,mob in pairs(db.mobs) do
  if not self.ValidID(id) or type(mob)~="table" or type(mob.maps)~="table" then db.mobs[id]=nil; removed=removed+1
  else
   for _,key in ipairs({"minLevel","maxLevel"}) do if not finite(mob[key]) then mob[key]=nil end end
   mob.name=plain(mob.name)
   mob.class=plain(mob.class)
   for map,points in pairs(mob.maps) do
    if not self.ValidID(map) or type(points)~="table" then mob.maps[map]=nil; removed=removed+1
    else
     local valid={}
     for _,p in ipairs(points) do
      if type(p)=="table" and self.ValidCoordinate(p.x) and self.ValidCoordinate(p.y) then
       if not finite(p.n) or p.n<=0 then p.n=1 end
       if not finite(p.t) or p.t<0 then p.t=nil; p.t=0 end
       if not finite(p.q) or p.q<=0 then p.q=1 end; p.n=math.min(10000,p.n); if #valid<150 then valid[#valid+1]=p end
      else removed=removed+1 end
     end
     mob.maps[map]=valid
    end
   end
  end
 end
 for id,v in pairs(db.tracked) do if not self.ValidID(id) or not finite(v) or v%1~=0 or v<1 or v>8 then db.tracked[id]=nil; removed=removed+1 end end
 for _,key in ipairs({'savedRoutes','farmPrices','respawn'}) do if type(db[key])~='table' then db[key]={} end end
 for id,v in pairs(db.farmPrices) do if not self.ValidID(id) or not finite(v) or v<0 or v>=1e12 then db.farmPrices[id]=nil; removed=removed+1 end end
 local count=0
 for name,r in pairs(db.savedRoutes) do
  local ok=type(name)=='string' and #name>0 and #name<=80 and type(r)=='table' and self.ValidID(r.mapID) and type(r.stops)=='table' and #r.stops>0 and #r.stops<=400
  if ok then
   local length=#r.stops
   for i,p in pairs(r.stops) do
    if type(i)~="number" or i%1~=0 or i<1 or i>length or type(p)~="table" or
     not self.ValidCoordinate(p.x) or not self.ValidCoordinate(p.y) then ok=false; break end
   end
   if ok then
    for i=1,length do if not r.stops[i] then ok=false; break end end
   end
  end
  if ok and count<50 then
   r.label=plain(r.label) or ns.L["Farm route"]
   r.saved=name
   if not finite(r.t) or r.t<0 then r.t=0 end
   if not finite(r.respawn) or r.respawn<1 then r.respawn=nil end
   if type(r.node)=="table" then
    local list={}
    for _,node in ipairs(r.node) do if plain(node) and #list<256 then list[#list+1]=node end end
    r.node=#list>0 and list or nil
   else r.node=plain(r.node) end
   for _,point in ipairs(r.stops) do
    if not finite(point.n) or point.n<1 then point.n=1 end
   end
   r.npc=self.ValidID(r.npc) and r.npc or nil
   r.kind=({mob=true,item=true,node=true})[r.kind] and r.kind or "mob"
   count=count+1 else db.savedRoutes[name]=nil; removed=removed+1 end
 end
 for id,s in pairs(db.respawn) do
  if not self.ValidID(id) or type(s)~='table' then db.respawn[id]=nil; removed=removed+1 else
   local clean={}; for _,v in ipairs(s) do if finite(v) and v>=15 and v<=172800 then clean[#clean+1]=v end end
   while #clean>20 do table.remove(clean,1) end; db.respawn[id]=clean
  end
 end
 if type(db.localRespawn)~='table' then db.localRespawn={} end
 for id,rows in pairs(db.localRespawn) do
  if not self.ValidID(id) or type(rows)~='table' then db.localRespawn[id]=nil else
   local clean={}; for _,r in ipairs(rows) do if type(r)=='table' and self.ValidID(r.m) and self.ValidCoordinate(r.x) and self.ValidCoordinate(r.y) and finite(r.v) and r.v>=15 and r.v<=172800 then clean[#clean+1]=r end end
   while #clean>60 do table.remove(clean,1) end; db.localRespawn[id]=clean
  end
 end
 if not finite(db.farmAuctionFee) or db.farmAuctionFee<0 or db.farmAuctionFee>100 then db.farmAuctionFee=nil end
 for _,key in ipairs({'kills','rareLog','rareAlerted','watchlist','recentSearches'}) do if type(db[key])~='table' then db[key]={} end end
 local function location(r) return type(r)=='table' and self.ValidID(r.m) and self.ValidCoordinate(r.x) and self.ValidCoordinate(r.y) and finite(r.t) and r.t>=0 end
 for id,rows in pairs(db.kills) do
  if not self.ValidID(id) or type(rows)~='table' then db.kills[id]=nil; removed=removed+1 else
   local clean={}; for _,r in ipairs(rows) do if location(r) and r.t<=1e11 then clean[#clean+1]={m=r.m,x=r.x,y=r.y,t=r.t,verified=r.verified~=false,used=r.used==true} else removed=removed+1 end end
   while #clean>12 do table.remove(clean,1) end; db.kills[id]=clean
  end
 end
 local log={}; for _,r in ipairs(db.rareLog) do if location(r) and self.ValidID(r.id) and plain(r.name) and r.t<=1e11 then
  log[#log+1]={id=r.id,m=r.m,t=r.t,x=r.x,y=r.y,name=r.name,src=plain(r.src)} else removed=removed+1 end end; while #log>300 do table.remove(log) end; db.rareLog=log
 for id,t in pairs(db.rareAlerted) do if not self.ValidID(id) or not finite(t) or t<0 then db.rareAlerted[id]=nil; removed=removed+1 end end
 local s=db.settings
 if not finite(s.windowScale) or s.windowScale<0.5 or s.windowScale>2 then s.windowScale=1 end
 if not finite(s.buttonAngle) then s.buttonAngle=200 end
 if type(s.nodes)~="table" then s.nodes={} end
 if self.ValidateFarmResume then self:ValidateFarmResume() end
 if self.ValidateFarmHistory then self:ValidateFarmHistory() end
 self.integrityRemoved=(self.integrityRemoved or 0)+removed
 return removed
end
function ns:PointConfidence(p)
 if p.nativeForever then return "Forever community observation (CC BY 4.0); not a live guarantee" end
 if p.from then return "External reference; server accuracy unverified" end
 if p.db then return "Bundled reference; server accuracy unverified" end
 if p.mine then return "Approximate player-position observation" end
 return "Unverified shared observation"
end
function ns:SelfTest()
 local passed,total=0,0
 local function check(v) total=total+1; if v then passed=passed+1 end end
 check(self.ValidID(1)); check(not self.ValidID(-1)); check(not self.ValidID(1.5)); check(self.ValidCoordinate(0)); check(self.ValidCoordinate(1)); check(not self.ValidCoordinate(1.1)); check(not self.ValidCoordinate(0/0)); check(type(self.db.mobs)=="table"); check(type(self.db.settings)=="table")
 for _,name in ipairs({"BuildFarmPlan","RouteForFarmPlan","PauseFarmRoute","ResumeFarmRoute","CheckFarmArrival","ShowFarmHistory","MakeFarmViews","FarmPreview","FarmPlanPoints","FarmGatherRows","FarmBagGains"}) do
  if type(self[name])~="function" then self:Print("Missing farming function "..name..". Check the addon TOC and files.") end
  check(type(self[name])=="function")
 end
 if ADDON=="FantasyGlassSpotter" or self.DiagnosticLines then
  for _,name in ipairs({"FarmProfile","FarmEvidence","FarmCircuitStats","FarmGoalStatus","MakeFarmReview",
     "SaveFarmFavorite","FieldRows","FieldReady","FieldCheck","MakeFieldView","RefreshFarmTracker","ToggleFarmDashboard"}) do
   local found=type(self[name])=="function"
   check(found)
   if not found then self:Print("Missing farming function "..name..". Check your merge.") end
  end
 end
 if self.db.settings.bundled then
  local ok,ready=pcall(self.EnsureData,self)
  check(ok and ready)
  check(type(self.foreverSpawns)=="table" and next(self.foreverSpawns))
  check(type(self.foreverLoot)=="table" and next(self.foreverLoot))
  check(type(self.foreverSkinning)=="table" and next(self.foreverSkinning))
  if ADDON=="FantasyGlassSpotter" or self.DiagnosticLines then
   local scanned,a=pcall(self.FieldCheck,self,true)
   local valid=scanned and type(a)=="table"
   check(valid)
   check(valid and a.flags==0 and a.duplicates==0)
   check(valid and a.complete)
   if not valid then self:Print("Field scan unavailable. Check both addon folders and enable Data.")
   elseif not a.complete or a.flags+a.duplicates>0 then self:Print("Unexpected field records. Check Field > Data and /fgs diag.") end
  end
 end
 self:Print(string.format("Selftest: %d/%d passed (integrity and farming modules)",passed,total))
 return passed,total
end
