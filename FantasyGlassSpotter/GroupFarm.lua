-- Session-only party activity. Neither a rendezvous nor a kill report
-- creates a sighting, advances a route or credits the player's farm.
local _,ns=...
local fmt=string.format
local reports={}
local lifetime=15*60
local rosterVersion,roster,lastSend=0,nil,nil
local function channel()return ns.Share.GroupChannel()end
local function name(id)return ns:NpcName(id) or ("NPC "..id) end
function ns:GroupChanged()
 self.groupRevision=(self.groupRevision or 0)+1
end
local function purge(guild)
 for i=#reports,1,-1 do
  if (reports[i].channel=="GUILD")==guild then table.remove(reports,i) end
 end
 if not guild then wipe(ns.campers);rosterVersion=rosterVersion+1 end
 ns:GroupChanged()
end
-- Roster events can fire on a promotion or role change. Ignore repeats
-- for the same set of units when the client can identify everyone.
local function rosterKey()
 local ch=channel()
 if not ch then return "solo" end
 local n=GetNumGroupMembers and ns.clean(GetNumGroupMembers())
 if not ns.ValidID(n) or n>40 then return end
 local ids={}
 for i=1,n do
  local token=ch=="RAID" and "raid"..i or i==n and "player" or "party"..i
  local id=ns.ReadUnitGUID(token)
  if type(id)~="string" then return end
  ids[#ids+1]=id
 end
 table.sort(ids)
 return ch..table.concat(ids,"/")
end
function ns:GroupRosterChanged(event)
 if event=="PLAYER_GUILD_UPDATE" then purge(true);return end
 local key=rosterKey()
 if key and key==roster then return end
 roster=key
 purge(false)
end

local party,guild,receive
ns:OnChange(function()
 if not ns.db then return end
 local s=ns.db.settings
 if party~=false and not s.shareParty then
  ns.Share.DropQueue("PARTY");ns.Share.DropQueue("RAID")
 end
 if guild~=false and not s.shareGuild then ns.Share.DropQueue("GUILD") end
 if party~=false and not s.shareParty or receive~=false and not s.acceptShared then purge(false) end
 if guild~=false and not s.shareGuild or receive~=false and not s.acceptShared then purge(true) end
 party,guild,receive=s.shareParty,s.shareGuild,s.acceptShared
end)

local function allowed(ch)
 local s=ns.db.settings
 return s.acceptShared and ((ch=="GUILD" and s.shareGuild) or
  (ch~="GUILD" and s.shareParty and ch==channel()))
end
function ns:GroupReport(kind,who,ch,map,x,y,id,at,index,total)
 if not allowed(ch) or not self.ValidID(map) or not self.IsSpotMap(map)
  or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) then return end
 local now=self.Now()
 at=math.min(at or now,now)
 if now-at>=lifetime then return end
 local r={kind=kind,who=who,channel=ch,map=map,x=x,y=y,npc=id,t=at,idx=index,total=total}
 table.insert(reports,1,r);reports[61]=nil
 self:GroupChanged()
 return r
end

-- F1 is a single optional party/raid waypoint. No label, account data,
-- loot, route code or player identifier is part of its payload.
function ns:GroupBeacon(who,ch,text)
 if ch=="GUILD" or not allowed(ch) then return end
 local m,x,y,i,n=text:match("^F1|(%d+)|(%d+)|(%d+)|(%d+)|(%d+)$")
 m,x,y,i,n=tonumber(m),tonumber(x),tonumber(y),tonumber(i),tonumber(n)
 if not n or n>self.RouteLimits.stops or i>n or (i==0)~=(n==0) or x>1000 or y>1000 then return end
 return self:GroupReport(n==0 and "Meet here" or "Route stop",who,ch,m,x/1000,y/1000,nil,nil,i,n)
end
function ns:GroupRows(view)
 local now,pm=self.Now(),self.PlayerMapPos()
 local out,expires={},nil
 if view=="Camps" then
  local seen={}
  for _,list in ipairs({self.camping,self.campers,self.db.watchlist}) do
   for id in pairs(list) do
    if not seen[id] and self.ValidID(id) then
     seen[id]=true
     local members=self:CampersOf(id)
     if members or self.db.watchlist[id] then
      out[#out+1]={npc=id,kind="Camp",who=members and table.concat(members,", ") or "Watchlist",active=members~=nil}
     end
     for _,t in pairs(self.campers[id] or {}) do
      if time()-t<7200 then expires=math.min(expires or math.huge,now+7200-(time()-t)) end
     end
    end
   end
  end
  table.sort(out,function(a,b)
   if a.active~=b.active then return a.active end
   return a.npc<b.npc
  end)
 else
  for i=#reports,1,-1 do
   local r=reports[i]
   if now-r.t>=lifetime or not allowed(r.channel) then table.remove(reports,i) end
  end
  for _,r in ipairs(reports) do
   if view=="All" or (view=="Here" and pm==r.map) or (view=="Party" and r.channel~="GUILD") then
    out[#out+1]=r;expires=math.min(expires or math.huge,r.t+lifetime)
   end
  end
 end
 return out,expires
end
function ns:GroupRowValid(r)
 if not r then return false end
 if r.kind=="Camp" then return self.db.watchlist[r.npc] or self:CampersOf(r.npc)~=nil end
 if not allowed(r.channel) or self.Now()-r.t>=lifetime then return false end
 for _,v in ipairs(reports) do if v==r then return true end end
 return false
end
function ns:GroupRowName(r)
 if r.npc then return name(r.npc) end
 return r.kind=="Route stop" and fmt("Route stop %d / %d",r.idx,r.total) or "Meeting point"
end

local function snapshot(q)
 local r=ns.route
 q.route,q.lap,q.editing,q.session=r,ns.lapClock,ns.routeEditing,ns.farmSession
 if r then q.serial,q.idx,q.paused,q.stops=r.lapSerial,r.idx,r.paused,r.stops end
 q.expires=GetTime()+12
 return q
end
local function unchanged(q)
 local r=ns.route
 return q and GetTime()<q.expires and q.route==r and q.lap==ns.lapClock and q.session==ns.farmSession and
  q.editing==ns.routeEditing and (not r or q.idx==r.idx and q.paused==r.paused and q.serial==r.lapSerial and q.stops==r.stops)
end
local function point(stop)
 if stop then
  local r=ns.route
  if not r or not ns.ValidID(r.idx) or not r.stops[r.idx] then return end
  local p=r.stops[r.idx]
  return r.mapID,p.x,p.y,r.idx,#r.stops
 end
 local m,x,y=ns.PlayerMapPos()
 return m,x,y,0,0
end
function ns:PrepareGroupPin(stop)
 local ch=channel()
 if not ch then return nil,"Join a party or raid to send a pin." end
 if not self.db.settings.shareParty then return nil,"Enable party sharing in Sharing first." end
 if not self.Share.Ready() then return nil,"Addon messages unavailable." end
 if lastSend and GetTime()-lastSend<5 then return nil,"Wait five seconds between pins." end
 local m,x,y,i,n=point(stop)
 if not self.ValidID(m) or not self.IsSpotMap(m) or not self.ValidCoordinate(x) or not self.ValidCoordinate(y)
  or n>self.RouteLimits.stops then return nil,stop and "No active route stop." or "Position unavailable." end
 local px,py=math.floor(x*1000+.5),math.floor(y*1000+.5)
 return snapshot({stop=stop,ch=ch,roster=rosterVersion,m=m,x=px/1000,y=py/1000,
  msg=fmt("F1|%d|%d|%d|%d|%d",m,px,py,i,n)})
end
function ns:SendGroupPin(q)
 if not q or not unchanged(q) then return false,"Preview expired or run changed." end
 local fresh,err=self:PrepareGroupPin(q.stop)
 if not fresh then return false,err end
 if q.roster~=fresh.roster or q.ch~=fresh.ch or q.msg~=fresh.msg then return false,"Group or pin changed. Preview again." end
 if not self.Share.SendGroup(fresh.msg) then return false,"Unable to queue this pin." end
 lastSend=GetTime()
 return true,"Pin queued for "..q.ch..". Delivery is not guaranteed."
end

function ns:PreviewGroupRoute(code)
 local def,why=self:ParseRouteCode(code)
 if not def then return nil,why end
 return snapshot({def=def,code=code,current=self:RouteCode()})
end
function ns:UseGroupRoute(q)
 if not unchanged(q) or not q.def or q.current~=self:RouteCode() then
  return false,"Preview expired or run changed. Check the code again."
 end
 local def=self:ParseRouteCode(q.code)
 if not def or not self:LoadRoute(def,true) then return false,"Route is no longer valid." end
 return true
end

-- Called only on opening Community or clicking Recheck. Keep local and
-- shared-only evidence distinct, including older records with no origin.
function ns:CommunitySummary()
 local a={pack=self.db.settings.bundled and self:FieldCheck(true) or nil}
 local function count(t,key)
  local q={mine=0,shared=0,both=0,unknown=0}
  for _,item in pairs(t or {}) do
   for _,list in pairs(key and item[key] or item) do
    for _,p in ipairs(list) do
     local field=p.mine and (p.others and "both" or "mine") or p.others and "shared" or "unknown"
     q[field]=q[field]+1
    end
   end
  end
  return q
 end
 a.mobs=count(self.db.mobs,"maps")
 a.nodes=count(self.db.nodeSpots)
 a.finds=#self:FarmProfile().finds
 return a
end
