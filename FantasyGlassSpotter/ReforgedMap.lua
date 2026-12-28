-- Reuse the packaged glass art and the retained two-layer line pool.
local _,ns=...
local pins="Interface\\AddOns\\FantasyGlassSpotter\\Media\\Pins\\"
local dot="Interface\\AddOns\\FantasyGlassSpotter\\Media\\UI\\dot"
local function layer(f,name,size,level,order,r,g,b,a)
 local t=f:CreateTexture(nil,level,nil,order)
 t:SetTexture(name);t:SetSize(size,size);t:SetPoint("CENTER")
 t:SetVertexColor(r,g,b,a or 1)
 return t
end
-- The same diamond identifies the next destination at every zoom level.
function ns:StyleFarmPin(f,glass,size,paused)
 paused=not not paused
 if f.farmSize==size and f.farmGlass==glass and f.farmPaused==paused then return end
 f.farmSize,f.farmGlass,f.farmPaused=size,glass,paused
 if not f.halo then
  f.halo=layer(f,pins.."glow",size*2,"BACKGROUND",0,1,.72,.24,.92)
  f.base=layer(f,pins.."base",size,"ARTWORK",1,.08,.14,.14)
  f.rim=layer(f,pins.."rim_diamond",size,"OVERLAY",1,1,.87,.56)
  f.gem=layer(f,pins.."gem",size*.62,"OVERLAY",2,1,.78,.32)
 end
 if f.tex then f.tex:SetShown(not glass);f.tex:SetTexture(self.ICON_PATH..1) end
 f.halo:SetShown(glass and not paused);f.rim:SetShown(glass)
 f.gem:SetShown(glass);f.base:SetShown(glass)
 f.halo:SetSize(size*2,size*2);f.rim:SetSize(size,size)
 f.gem:SetSize(size*.62,size*.62);f.base:SetSize(size,size)
 f:SetAlpha(paused and .58 or 1)
end
function ns.FarmLegColor(i,idx,paused)
 if paused then return .62,.69,.69,.65 end
 if i==idx then return 1,.80,.36,1 end
 if i<idx then return .45,.91,.76,.9 end
 return 1,.87,.60,.73
end

-- One hollow marker for the stop after the diamond. Pool it per surface,
-- keep the marker mouse-transparent and suppress it on crowded segments.
function ns:FarmFollowing(host,parent,x,y,tx,ty,scale)
 local f=host.follow
 if not x or not tx or (x-tx)^2+(y-ty)^2<(24*scale)^2 then
  if f then f:Hide() end
  return
 end
 if not f then
  f=CreateFrame("Frame",nil,parent);host.follow=f
  f.edge=layer(f,dot,13,"ARTWORK",0,.04,.13,.15)
  f.ring=layer(f,dot,11,"ARTWORK",1,1,.84,.46)
  f.core=layer(f,dot,7,"ARTWORK",2,.06,.18,.17)
 end
 if f.sz~=scale then
  f.sz=scale;f:SetSize(13*scale,13*scale)
  f.edge:SetSize(13*scale,13*scale);f.ring:SetSize(11*scale,11*scale);f.core:SetSize(7*scale,7*scale)
 end
 if f.px~=x or f.py~=y then
  f.px,f.py=x,y;f:ClearAllPoints()
  f:SetPoint("CENTER",parent,"TOPLEFT",x,-y)
 end
 f:Show()
 return f
end

-- The local view follows up to three ordered stops. Include the player when
-- on the same map. Quantize zoom and retain the crop until a point would
-- leave the inner frame, so walking does not slide the terrain every tick.
local function viewport(r,idx,px,py,old)
 local p=r.stops[idx]
 local l,t,b,h=p.x,p.y,p.x,p.y
 local function include(x,y)
  l=math.min(l,x);t=math.min(t,y);b=math.max(b,x);h=math.max(h,y)
 end
 for j=1,math.min(2,#r.stops-1) do
  local a=r.stops[(idx-1+j)%#r.stops+1];include(a.x,a.y)
 end
 if px then include(px,py) end
 local span=math.max(.001,b-l,h-t)
 local zoom=math.min(6,math.max(1,math.floor(.75/span)))
 if old and zoom>=old.zoom and zoom<=old.zoom+1 then
  local margin=.055/old.zoom
  if (l>=old.x+margin or old.x==0) and (t>=old.y+margin or old.y==0)
    and (b<=old.x+1/old.zoom-margin or old.x+1/old.zoom>=1)
    and (h<=old.y+1/old.zoom-margin or old.y+1/old.zoom>=1) then return old end
 end
 local function origin(a,c)
  return math.max(0,math.min(1-1/zoom,(a+c-1/zoom)/2))
 end
 return {x=origin(l,b),y=origin(t,h),zoom=zoom}
end

function ns:RunMap(parent,x,y,w,h)
 local frame=CreateFrame("Frame",nil,parent)
 frame:SetPoint("TOPLEFT",x,-y);frame:SetSize(w,h);frame:SetClipsChildren(true)
 local bg=frame:CreateTexture(nil,"BACKGROUND",nil,-8)
 bg:SetAllPoints();bg:SetColorTexture(.054,.14,.135,1)
 local tiles,dots,guide={},{},{}
 local lines=self.Lines.New(frame)
 local nextPin=CreateFrame("Frame",nil,frame)
 nextPin:SetSize(24,24);self:StyleFarmPin(nextPin,true,24)
 local player=CreateFrame("Frame",nil,frame)
 player:SetSize(13,13)
 layer(player,dot,13,"OVERLAY",0,.04,.12,.16)
 layer(player,dot,10,"OVERLAY",1,.86,.98,1)
 layer(player,dot,7,"OVERLAY",2,.14,.54,1)
 local function put(t,x1,y1)
  if t.fx~=x1 or t.fy~=y1 then
   t.fx,t.fy=x1,y1;t:ClearAllPoints()
   t:SetPoint("CENTER",frame,"TOPLEFT",x1,-y1)
  end
  if not t:IsShown() then t:Show() end
 end
 local map,art,retry,stops,index,serial,paused,n
 local full={x=0,y=0,zoom=1}
 local crop,layerInfo,tileCount,localView,drawn=full,nil,0,false,0
 local function px(a)return (a-crop.x)*crop.zoom*w end
 local function py(a)return (a-crop.y)*crop.zoom*h end
 local function positionTiles()
  if not art then return end
  local l=layerInfo
  local cols=math.ceil(l.layerWidth/l.tileWidth)
  local tw,th=w*l.tileWidth/l.layerWidth*crop.zoom,h*l.tileHeight/l.layerHeight*crop.zoom
  for i=1,tileCount do
   local t=tiles[i]
   local tx,ty=px(0)+(i-1)%cols*tw,py(0)+math.floor((i-1)/cols)*th
   local l1,r1=math.max(0,tx),math.min(w,tx+tw)
   local t1,b1=math.max(0,ty),math.min(h,ty+th)
   -- Crop textures explicitly. No oversized regions spill out on clients
   -- which clip child frames differently from their parent's textures.
   if r1-l1>.01 and b1-t1>.01 then
    t:ClearAllPoints();t:SetSize(r1-l1,b1-t1)
    t:SetTexCoord((l1-tx)/tw,(r1-tx)/tw,(t1-ty)/th,(b1-ty)/th)
    t:SetPoint("TOPLEFT",frame,"TOPLEFT",l1,-t1);t:Show()
   else t:Hide() end
  end
 end
 local function paintZone(id)
  for _,t in ipairs(tiles) do t:Hide() end
  map,art,retry=id,false,GetTime()+10
  local ok,l,ids=pcall(self.FarmMapTiles,id)
  if not ok or not l then return end
  layerInfo,tileCount=l,#ids
  for i,tex in ipairs(ids) do
   local t=tiles[i]
   if not t then t=frame:CreateTexture(nil,"BACKGROUND",nil,-4);tiles[i]=t end
   t:SetTexture(tex);t:SetVertexColor(.82,.88,.81,.9)
  end
  art=true;positionTiles()
 end
 local function draw(r,idx,focus)
  stops,index,serial,paused,n,localView=r.stops,idx,r.lapSerial,r.paused,#r.stops,focus
  local count=focus and math.min(3,n) or n
  lines:Begin(true)
  for j=1,count do
   local i=focus and (idx+j-2)%n+1 or j
   local pt,dest=stops[i],stops[i%n+1]
   local ax,ay=px(pt.x),py(pt.y)
   if n>1 and (not focus or j<count) and (pt.x~=dest.x or pt.y~=dest.y) then
    local red,green,blue,a=self.FarmLegColor(focus and idx or i%n+1,idx,paused)
    local bx,by=px(dest.x),py(dest.y)
    lines:Add(1,frame,ax,-ay,bx,-by,.03,.08,.08,.82,4)
    lines:Add(2,frame,ax,-ay,bx,-by,red,green,blue,a,2)
   end
   local d=dots[j]
   if not d then
    d=frame:CreateTexture(nil,"OVERLAY",nil,1);dots[j]=d;d:SetTexture(dot)
   end
   local size=count>80 and 5 or 9
   if d.sz~=size then d.sz=size;d:SetSize(size,size) end
   local state=paused and 0 or not focus and i<idx and 1 or 2
   if d.stage~=state then
    d.stage=state
    if state==0 then d:SetVertexColor(.65,.7,.7)
    elseif state==1 then d:SetVertexColor(.50,.98,.82)
    else d:SetVertexColor(1,.89,.64) end
   end
   put(d,ax,ay)
  end
  lines:Finish()
  for i=count+1,drawn do dots[i]:Hide() end
  drawn=count
  local dest,after=stops[idx],stops[idx%n+1]
  local tx,ty=px(dest.x),py(dest.y)
  self:StyleFarmPin(nextPin,true,24,paused)
  put(nextPin,tx,ty)
  self:FarmFollowing(frame,frame,not paused and px(after.x),py(after.y),tx,ty,1)
 end
 local function sight(x1,y1,x2,y2)
  local count=0
  if x1 then
   local dx,dy=x2-x1,y2-y1
   count=math.max(0,math.min(12,math.floor(math.sqrt(dx^2+dy^2)/13)-1))
   for i=1,count do
    local t=guide[i]
    if not t then
     t=frame:CreateTexture(nil,"OVERLAY",nil,0)
     t:SetTexture(dot);t:SetSize(4,4);t:SetVertexColor(.68,.92,1,.95);guide[i]=t
    end
    put(t,x1+dx*i/(count+1),y1+dy*i/(count+1))
   end
  end
  for i=count+1,#guide do guide[i]:Hide() end
 end
 local oldX,oldY,oldGuide
 return function(r,entry,focus,live)
  frame:SetShown(r~=nil)
  if not r then stops=nil;return end
  local idx=entry or r.idx or 1
  local xx,yy
  if live then xx,yy=live.x,live.y
  else
   local id,a,b=self.PlayerMapPos()
   if id==r.mapID and self.ValidCoordinate(a) and self.ValidCoordinate(b) then xx,yy=a,b end
  end
  focus=not not focus
  local changed=stops~=r.stops or idx~=index or serial~=r.lapSerial or paused~=r.paused or n~=#r.stops or focus~=localView
  local old=crop
  if focus then
   if changed or xx~=oldX or yy~=oldY then
    crop=viewport(r,idx,xx,yy,not changed and crop or nil)
   end
  else crop=full end
  if map~=r.mapID or (not art and GetTime()>=retry) then paintZone(r.mapID)
  elseif old~=crop then positionTiles() end
  if changed or old~=crop then draw(r,idx,focus) end
  local active=live and live.yards~=nil and xx~=nil
  if changed or old~=crop or oldX~=xx or oldY~=yy or oldGuide~=active then
   if xx then put(player,px(xx),py(yy)) else player:Hide() end
   sight(active and px(xx),active and py(yy),nextPin.fx,nextPin.fy)
   oldX,oldY,oldGuide=xx,yy,active
  end
  return art,crop.zoom
 end
end
