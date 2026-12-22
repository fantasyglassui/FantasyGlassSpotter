local _,ns=...
-- Immutable gathering point lists: weak keys allow old data to be collected.
local EMPTY={}
local indexes=setmetatable({}, {__mode='k'})
local cells=32
function ns:FarmSpatialQuery(points,x,y,rx,ry)
 if type(points)~="table" or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) or type(rx)~='number' or type(ry)~='number' or rx~=rx or ry~=ry or rx<0 or ry<0 then return {} end
 local index=indexes[points]
 if not index then
  index={}; for _,p in ipairs(points) do
   if self.ValidCoordinate(p.x) and self.ValidCoordinate(p.y) then
    local k=math.min(cells-1,math.floor(p.x*cells))+cells*math.min(cells-1,math.floor(p.y*cells))
    local b=index[k] or {}; index[k]=b; b[#b+1]=p
   end
  end; indexes[points]=index
 end
 local out={}
 for iy=math.max(0,math.floor((y-ry)*cells)),math.min(cells-1,math.floor((y+ry)*cells)) do
  for ix=math.max(0,math.floor((x-rx)*cells)),math.min(cells-1,math.floor((x+rx)*cells)) do
   for _,p in ipairs(index[ix+iy*cells] or EMPTY) do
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
local mobCache, mobCount = {}, 0
function ns:InvalidateFarmMobSpatial()
 mobCache={}; mobCount=0
end
function ns:FarmMobPoints(id,map)
 local key=tostring(id)..':'..tostring(map)
 local now=GetTime(); local entry=mobCache[key]
 if entry and now>=entry.time and now-entry.time<5 then return entry.points end
 if not entry then
  if mobCount>=256 then self:InvalidateFarmMobSpatial() end
  mobCount=mobCount+1
 end
 local points=self:PointsFor(id,map)
 mobCache[key]={time=now,points=points}; return points
end
function ns:NearbyFarmMobs(id,map,x,y,rx,ry,nearest,w,h)
 local points=self:FarmMobPoints(id,map)
 local out=self:FarmSpatialQuery(points,x,y,rx,ry)
 if not nearest then return out end
 -- If the closest candidate is inside the inscribed circle it is globally nearest.
 local best,bd
 local function consider(p)
  if self.ValidCoordinate(p.x) and self.ValidCoordinate(p.y) then
   local d=((p.x-x)*w)^2+((p.y-y)*h)^2
   if not bd or d<bd then best,bd=p,d end
  end
 end
 for _,p in ipairs(out) do consider(p) end
 if not bd or bd>math.min(rx*w,ry*h)^2 then
  for _,p in ipairs(points) do consider(p) end
 end
 return out,best
end
