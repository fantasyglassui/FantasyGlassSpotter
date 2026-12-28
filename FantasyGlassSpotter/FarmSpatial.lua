local _,ns=...
-- Immutable gathering point lists: weak keys allow old data to be collected.
local EMPTY={}
local indexes=setmetatable({}, {__mode='k'})
local cells=32
function ns:FarmSpatialQuery(points,x,y,rx,ry,buffer)
 local out=buffer or {}
 if buffer then wipe(out) end
 if type(points)~="table" or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) or type(rx)~='number' or type(ry)~='number' or rx~=rx or ry~=ry or rx<0 or ry<0 then return out end
 local index=indexes[points]
 if not index then
  -- Off-screen minimap arrows need a global nearest point in yard space.
  -- Keep only occupied cells for large lists. Store numeric source positions
  -- to preserve tie order and avoid retaining a second list of point objects.
  index={}
  local occupied=#points>=96 and {} or nil
  index.occupied=occupied
  for i,p in ipairs(points) do
   if type(p)=="table" and self.ValidCoordinate(p.x) and self.ValidCoordinate(p.y) then
    local k=math.min(cells-1,math.floor(p.x*cells))+cells*math.min(cells-1,math.floor(p.y*cells))
    local b=index[k]
    if not b then
     b={};index[k]=b
     if occupied then
      occupied[#occupied+1]=b
      b.left=(k%cells)/cells;b.top=math.floor(k/cells)/cells
      b.right=b.left+1/cells;b.bottom=b.top+1/cells
     end
    end
    b[#b+1]=i
   end
  end; indexes[points]=index
 end
 for iy=math.min(cells-1,math.max(0,math.floor((y-ry)*cells))),math.min(cells-1,math.floor((y+ry)*cells)) do
  for ix=math.min(cells-1,math.max(0,math.floor((x-rx)*cells))),math.min(cells-1,math.floor((x+rx)*cells)) do
   for _,i in ipairs(index[ix+iy*cells] or EMPTY) do
    local p=points[i]
    if math.abs(p.x-x)<=rx and math.abs(p.y-y)<=ry then out[#out+1]=p end
   end
  end
 end
 return out
end
function ns:NearbyFarmNodes(name,map,x,y,rx,ry)
 return self:FarmSpatialQuery(self:NodePoints(name,map),x,y,rx,ry)
end

-- Bounded snapshots for renderers only. Never expose these to route mutation.
local mobCache, slots, cursor = {}, {}, 0
function ns:InvalidateFarmMobSpatial()
 if cursor~=0 then mobCache,slots,cursor={},{},0 end
end
function ns:FarmMobPoints(id,map)
 local key=id..':'..map
 local now=GetTime(); local entry=mobCache[key]
 if entry and now>=entry.time and now-entry.time<5 then return entry.points end
 if not entry then
  cursor=cursor%256+1
  if slots[cursor] then mobCache[slots[cursor]]=nil end
  slots[cursor]=key
 end
 local points=self:PointsFor(id,map)
 mobCache[key]={time=now,points=points}; return points
end
function ns:NearbyFarmMobs(id,map,x,y,rx,ry,nearest,w,h,buffer)
 local points=self:FarmMobPoints(id,map)
 local out=self:FarmSpatialQuery(points,x,y,rx,ry,buffer)
 if not nearest then return out end
 if not self.ValidCoordinate(x) or not self.ValidCoordinate(y) or
   type(rx)~="number" or type(ry)~="number" or not (rx>=0 and ry>=0) or
   type(w)~="number" or type(h)~="number" or not (w>0 and h>0 and w<math.huge and h<math.huge) or
   not indexes[points] then return out end
 local best,bd,first
 for _,p in ipairs(out) do
  local dx,dy=(p.x-x)*w,(p.y-y)*h
  local d=dx*dx+dy*dy
  if not bd or d<bd then best,bd=p,d end
 end
 -- An in-circle hit beats every point outside the queried rectangle.
 if bd and bd<=math.min(rx*w,ry*h)^2 then return out,best end
 local occupied=indexes[points].occupied
 if not occupied then
  for _,p in ipairs(points) do
   if type(p)=="table" and self.ValidCoordinate(p.x) and self.ValidCoordinate(p.y) then
    local dx,dy=(p.x-x)*w,(p.y-y)*h
    local d=dx*dx+dy*dy
    if not bd or d<bd then best,bd=p,d end
   end
  end
  return out,best
 end
 -- Seed the search at the nearest occupied rectangle. An exact lower
 -- bound prunes all cells too far away even on very wide or tall maps.
 local seed,lower
 for _,b in ipairs(occupied) do
  local dx=math.max(b.left-x,0,x-b.right)*w
  local dy=math.max(b.top-y,0,y-b.bottom)*h
  local d=dx*dx+dy*dy
  b.bound=d
  if not lower or d<lower then seed,lower=b,d end
 end
 if not seed then return out end
 for j=0,#occupied do
  local b=j==0 and seed or occupied[j]
  if (j==0 or b~=seed) and (not bd or b.bound<=bd) then
   for _,i in ipairs(b) do
    local p=points[i]
    local dx,dy=(p.x-x)*w,(p.y-y)*h
    local d=dx*dx+dy*dy
    if not bd or d<bd or (d==bd and first and i<first) then best,bd,first=p,d,i end
   end
  end
 end
 return out,best
end
