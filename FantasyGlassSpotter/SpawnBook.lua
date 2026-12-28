-- One retained browser for Spawns, Tracked and Rares. Search is debounced.
-- The one-second tick never enumerates all mobs, points or item sources
-- unless the player changes map or a relevant observation invalidates them.
local _,ns=...
local T,fmt=ns.Theme,string.format
local function place(f,x,y,w,h)
 f:ClearAllPoints();f:SetPoint("TOPLEFT",x,-y)
 if w then f:SetWidth(w) end
 if h then f:SetHeight(h) end
 return f
end
local function box(parent,glass)
 local f=CreateFrame("Frame",nil,parent)
 if glass then T.Glass(f,"panel") end
 return f
end
local function button(parent,label,fn,style,icon)
 local b=T.Button(parent,label,85,28,style,icon)
 b:SetScript("OnClick",fn)
 return b
end
local function text(parent,size,role,align)
 local t=T.Text(parent,size,role)
 t:SetJustifyH(align or "LEFT");t:SetWordWrap(false);t:SetJustifyV("TOP")
 return t
end
local function put(t,s)
 s=s or ""
 if s~=t.last then t.last=s;t:SetText(s) end
end
local function zone(id)return id and ns.GetMapName(id) or "No zone" end
local function itemName(id)return ns:ItemName(id) or ("Item "..id) end
local function xy(p)return fmt("%.1f, %.1f",p.x*100,p.y*100) end
local function enable(b,on) b:SetEnabled(not not on) end
local function shift(i,n,d)
 if n<1 then return 1 end
 return (i-1+d)%n+1
end
local function nameOf(r)
 return r.name..ns.LevelText(r.info)
end
local modes={
 nearby={"All","Rare only","Elites","My level"},
 tracked={"All","Here","Rare only","Watched"},
 rares={"Hunt","Watched","v39","Recent"}
}
local titles={nearby="Spawn locations",tracked="Tracked mobs",rares="Rare farming"}
local flags={nil,"rare","elite","level"}
local formatTime=ns.FormatDuration
local function placeMarker(frame,x,y)
 frame:ClearAllPoints();frame:SetPoint("CENTER",frame:GetParent(),"TOPLEFT",258*x,-172*y);frame:Show()
end
function ns:MakeSpawnBook(win,parent,pass,legacy)
 local f=box(parent);f:SetAllPoints()
 local list,body=box(f,true),box(f,true)
 local search=T.SearchBox(f,320,30,"Mob name or NPC ID")
 search:SetPoint("TOPRIGHT",win,"TOPRIGHT",-84,-11);search:SetMaxLetters(120)
 local mode,filter,sub="nearby",1,1
 local visible,compact,inspect,hasMap,quiet,pending=false,false,false,false,false,false
 local width,height,per,lootPer
 local page,selected,rows,at,mapIndex,pins,maps=1,1,{},1,1,{},{}
 local queryID,revision,currentZone,serial,elapsed=nil,nil,nil,0,0
 local pick,load,render,paintList,refresh,detail,clock,change,turn,route,go,step,flip
 local loot,skin,lootPage,focus=nil,false,1,1
 local preview,routeMode,warning=nil,"Area",nil
 local rowPool,chip,tabs,lootPool,infoLines={},{},{},{},{}
 local brief=text(list,12,"accent")
 local total=text(list,11,"dim","RIGHT")
 local empty=text(list,14,"dim","CENTER");empty:SetWordWrap(true)
 local pages=text(list,12,"dim")
 local back=button(body,"Back",function()inspect=false;preview=nil;render()end)
 local name=text(body,17,"strong")
 local meta=text(body,11,"accent")
 local emptyDetail=text(body,14,"dim","CENTER")
 emptyDetail:SetWordWrap(true)
 local content=box(body);content:SetAllPoints()
 local main,items,timing=box(content),box(content),box(content)
 main:SetAllPoints();items:SetAllPoints();timing:SetAllPoints()
 local function active()return rows[selected],maps[mapIndex],pins[at] end
 local function cancel()
  preview,warning=nil,nil
 end
 local function selectTab(i)
  if pending then return load() end
  cancel();sub=i;detail()
 end
 for i,label in ipairs({"Pins","Drops","Timing"}) do
  local k=i
  tabs[i]=place(button(content,label,function()selectTab(k)end,"ghost",({"pin","leaf","clock"})[i]),12+(i-1)*103,54,100,29)
 end
 for i=1,4 do
  local k=i
  chip[i]=button(list,"",function()change(k)end)
 end
 local left=button(list,"Prev",function()turn(-1)end)
 local right=button(list,"Next",function()turn(1)end)
 local old=button(list,"List view",function()
  local r,m=active()
  legacy(mode,r and r.id,m,queryID or search:GetText()~="",filter)
 end,"ghost")
 local foot=button(list,"",function()
  if mode=="rares" then ns:ToggleRareLog()
  elseif mode=="tracked" then
   ns.db.settings.timerPanel=not ns.db.settings.timerPanel
   ns:UpdateTimerPanel();paintList()
  else ns:OpenSpotterLibrary() end
 end)
 local track=button(content,"",function()
  if not pending and active() then ns:ToggleTrack(active().id);refresh() end
 end)
 local watch=button(content,"",function()
  if not pending and active() then ns:ToggleWatch(active().id);refresh() end
 end)
 local menu=button(content,"Options",function()
  local r,m,p=active()
  if not pending and r then ns:MobMenu(r.id,m,{noDetails=true,seenAt=p and {m,p.x,p.y}}) end
 end)
 local primary=button(content,"",function()go(true)end,"primary")
 local other=button(content,"",function()go(false)end)
 local function actions(a,b,yes,no)
  primary:SetText(a);other:SetText(b);enable(primary,yes);enable(other,no)
 end

 local mapBox=place(box(main),36,90,258,172)
 mapBox:SetClipsChildren(true)
 local showPins=ns:FarmPreview(mapBox,0,0)
 local showRoute
 local target=box(mapBox);target:SetSize(21,21);ns:StyleFarmPin(target,true,21)
 local player=box(mapBox);player:SetSize(10,10)
 local me=player:CreateTexture(nil,"OVERLAY")
 me:SetAllPoints();me:SetTexture(T.UI.."dot");me:SetVertexColor(.40,.83,1,1)
 local hit=CreateFrame("Button",nil,mapBox);hit:SetAllPoints()
 local areaTitle=text(main,13,"medium","CENTER")
 local pinLabel=text(main,13,"accent","CENTER")
 local note=text(main,12,"dim","CENTER")
 local signal=text(main,12,"accent","CENTER")
 local caption=text(main,12,"dim","CENTER")
 caption:SetWordWrap(true)
 local prevMap=button(main,"< Zone",function()flip(-1)end)
 local nextMap=button(main,"Zone >",function()flip(1)end)
 local prevPin=button(main,"< Pin",function()step(-1)end)
 local nextPin=button(main,"Pin >",function()step(1)end)
 local options={}
 for i,label in ipairs({"Area","Zone","Watch route"}) do
  local key=label
  options[i]=button(main,label,function()route(key=="Watch route" and "Watched" or key)end)
 end
 local function selectPin(index)
  if pending or preview or not pins[index] then return end
  at=index;warning=nil;clock()
 end
 hit:SetScript("OnClick",function(b)
  if not GetCursorPosition or not b.GetLeft or not b:GetLeft() or not b:GetTop() then return end
  local x,y=GetCursorPosition()
  x,y=x/b:GetEffectiveScale()-b:GetLeft(),b:GetTop()-y/b:GetEffectiveScale()
  local best,dist=nil,16^2
  for i,p in ipairs(pins) do
   local d=(258*p.x-x)^2+(172*p.y-y)^2
   if d<dist then best,dist=i,d end
  end
  if best then selectPin(best) end
 end)
 step=function(d)selectPin(shift(at,#pins,d))end
 flip=function(d)
  if pending or preview then return end
  local r=active()
  if not r or #maps<2 then return end
  cancel();mapIndex=shift(mapIndex,#maps,d);at=1
  pins=ns:SpawnPins(r,maps[mapIndex]);detail()
 end
 for i=1,9 do
  infoLines[i]=text(timing,i==1 and 15 or 12,(i==1 or i==5) and "accent" or "medium")
 end
 local function method(isSkin)
  skin=isSkin;loot=nil;lootPage,focus=1,1;detail()
 end
 local lootButton=place(button(items,"Loot",function()method(false)end),13,89,79,26)
 local skinButton=place(button(items,"Skinning",function()method(true)end),98,89,88,26)
 local prevDrop=place(button(items,"< Loot",function()turn(-1,true)end),201,89,55,26)
 local nextDrop=place(button(items,"Loot >",function()turn(1,true)end),262,89,54,26)
 local emptyLoot=place(text(items,12,"dim","CENTER"),14,132,300)
 local odds=text(items,12,"accent")
 local price=text(items,12,"num-money")
 local function createRow(i)
  local cell={}
  local b=button(list,"",function()pick(i)end,"ghost")
  cell.b=b
  cell.pin=place(box(b),7,9,29,29)
  cell.label=place(text(b,14,"medium"),43,5)
  cell.info=place(text(b,11,"dim"),43,25)
  cell.state=text(b,11,"accent","RIGHT")
  cell.state:SetPoint("TOPRIGHT",-9,-8);cell.state:SetWidth(90)
  cell.line=b:CreateTexture(nil,"ARTWORK")
  place(cell.line,0,6,3,34);T.Fill(cell.line,"money",1)
  rowPool[i]=cell
  return cell
 end
 local function createDrop(i)
  local cell={}
  local b=button(items,"",function()focus=(lootPage-1)*lootPer+i;detail()end,"ghost")
  cell.b=b
  cell.icon=place(b:CreateTexture(nil,"ARTWORK"),6,4,22,22)
  cell.label=place(text(b,12,"medium"),35,8,190)
  cell.metric=place(text(b,12,"num"),222,8,74)
  cell.metric:SetJustifyH("RIGHT")
  lootPool[i]=cell
  return cell
 end
 local function layout()
  local c=ns.db.settings.compact==true
  local w=math.max(c and 330 or 660,win:GetWidth()-(c and 88 or 200))
  local h=math.max(c and 276 or 456,win:GetHeight()-84)
  if width==w and height==h and compact==c then return false end
  width,height,compact=w,h,c
  if not compact then inspect=false end
  local lw=c and 330 or w-344
  local sw=c and 274 or math.min(440,w-295)
  search:SetWidth(sw);win.subtitle:SetWidth(math.max(1,win:GetWidth()-sw-155))
  place(list,0,0,lw,h);place(body,w-330,0,330,h)
  local size=math.floor((lw-31)/4)
  for i,b in ipairs(chip) do place(b,8+(size+5)*(i-1),9,size,29) end
  place(brief,13,50,lw-97);place(total,lw-81,50,69)
  place(empty,15,79,lw-30,h-170)
  place(pages,14,h-73,lw-151)
  place(left,lw-138,h-82,60,28);place(right,lw-72,h-82,60,28)
  local half=math.floor((lw-30)/2)
  place(old,11,h-44,half,31);place(foot,lw-half-11,h-44,half,31)
  per=math.max(1,math.min(16,math.floor((h-158)/49)))
  for i=1,per do
   local cell=rowPool[i] or createRow(i)
   place(cell.b,7,68+(i-1)*49,lw-14,46)
   cell.label:SetWidth(lw-158);cell.info:SetWidth(lw-69)
  end
  page=math.ceil(selected/per)
  place(name,15,11,c and 218 or 302);place(meta,15,34,302)
  place(emptyDetail,18,math.floor(h*.35),294,94)
  place(back,244,11,71,28);back:SetShown(c)
  place(track,12,h-81,98,30);place(watch,116,h-81,98,30);place(menu,220,h-81,98,30)
  place(primary,12,h-45,150,34);place(other,168,h-45,150,34)
  hasMap=h>=448
  local y=hasMap and 268 or 88
  place(prevMap,12,y,64,26);place(nextMap,254,y,64,26);place(areaTitle,79,y+6,172)
  place(prevPin,12,y+31,64,26);place(nextPin,254,y+31,64,26);place(pinLabel,79,y+37,172)
  for i,b in ipairs(options) do place(b,12+(i-1)*103,y,100,26) end
  place(note,11,y+64,308);place(signal,11,y+83,308)
  place(caption,14,y+105,302,math.max(1,h-y-192));caption:SetShown(h-y>=216)
  local stepY=math.min(32,math.floor((h-183)/9))
  for i,t in ipairs(infoLines) do
   place(t,16,94+(i-1)*math.max(stepY,19),298)
   t:SetShown(94+(i-1)*math.max(stepY,19)+18<=h-85)
  end
  lootPer=math.max(1,math.min(14,math.floor((h-245)/32)))
  for i=1,lootPer do
   local row=lootPool[i] or createDrop(i)
   place(row.b,12,119+(i-1)*32,306,30)
  end
  lootPage=math.ceil(focus/lootPer)
  place(odds,15,h-126,300);place(price,15,h-106,300)
  price:SetShown(h>=285)
  return true
 end
 local lastMap,lastPins,art,lastPrice
 local function resetMap()
  if showRoute then showRoute(nil) end
  showPins(nil);lastMap,lastPins=nil,nil
  player:Hide();target:Hide()
 end
 local function drawMap(m)
  mapBox:SetShown(hasMap)
  if not hasMap then return end
  if preview then
   resetMap()
   if preview.def then
    showRoute=showRoute or ns:RunMap(mapBox,0,0,258,172)
    art=showRoute(preview.def,1,false)
   end
   hit:Hide()
  else
   if showRoute then showRoute(nil) end
   if lastMap~=m or lastPins~=pins then
    lastMap,lastPins=m,pins
    art=showPins(m,pins)
   end
   hit:Show()
  end
 end
 local function status(r,m,p)
  local q=ns:SpawnClock(r.id,m,p)
  local reference,n=ns:RespawnEstimate(r.id)
  local own=ns:OwnRespawn(r.id)
  local from=own and "Your mob median" or "General estimate"
  local seen=ns:SpawnSighting(r)
  local camp=ns.CampersOf and ns:CampersOf(r.id)
  local alerts=ns.db.settings.rareAlerts or "all"
  local lines={q.text,
   p and (xy(p).."    /    "..p.source) or "No point selected",
   p and p.marker and "Marker is visible on the map" or
   q.median and ("Local median   "..formatTime(q.median).."   /   n="..q.n) or
    q.n and q.n>=3 and "High spread. No countdown." or "Needs 3 stable local samples",
   q.age and ("Nearby kill   "..formatTime(q.age).." ago") or seen,
   reference and (from.."   ~"..formatTime(reference).."   /   n="..(n or 0)) or "No general respawn estimate",
   q.age and seen or ("Zone   "..zone(m)),
   ns:RareWindowText(r.id) or "No recurring sighting window",
   camp and ("Camping   "..table.concat(camp,", ")) or "No group camps reported",
   "Rare alerts   "..alerts.."    /    "..(ns.db.settings.rareCooldown or 10).." min cooldown"}
  for i,t in ipairs(infoLines) do put(t,lines[i]) end
 end
 local function rosterTimes()
  for _,cell in ipairs(rowPool) do
   local r=cell.r
   if r then
    local db=ns.db
    local s=r.live and "LIVE" or db.watchlist[r.id] and "Watched" or db.tracked[r.id] and "Tracked" or r.rare and "Rare" or ""
    put(cell.state,s)
    local k=ns:LastKill(r.id)
    local age=k and ns.Now()-k.t
    local line
    if r.live then line=zone(r.live.m).."   /   "..xy(r.live)
    elseif r.seen and (not k or r.seen.t>k.t) then line=ns:SpawnSighting(r)
    elseif age and age>=0 and age<=86400 then line="Kill   "..formatTime(age).." ago   /   "..zone(k.m)
    else line="NPC "..r.id.."    /    "..(r.localMap and "This zone" or r.info and r.info.class or "No local spawn") end
    put(cell.info,line)
   end
  end
 end
 clock=function()
  local r,m,p=active()
  if not r or not body:IsShown() then return end
  if sub==3 then return status(r,m,p) end
  if sub~=1 then return end
  if preview then
   if not preview.def then return end
   local left=math.ceil(preview.expires-GetTime())
   if left<=0 then
    enable(primary,false);put(signal,"Expired. Select a route type again.")
   else
    put(signal,(ns.lapClock and "Ends lap timing" or ns.route and "Replaces route" or "Ready").."   /   Confirm within "..left.."s")
   end
   return
  end
  local pm,px,py=ns.PlayerMapPos()
  local pos=m and pm==m and ns.ValidCoordinate(px) and ns.ValidCoordinate(py)
  if pos and hasMap then placeMarker(player,px,py) else player:Hide() end
  if p and hasMap then placeMarker(target,p.x,p.y) else target:Hide() end
  local range=""
  if p and pos then
   local w,h=ns.MapYards(m)
   if w and h and w>0 and h>0 then
    range=fmt("   /   %.0f yd",math.sqrt(((p.x-px)*w)^2+((p.y-py)*h)^2))
   end
  end
  put(pinLabel,p and (at.."/"..#pins.."   "..xy(p)) or "No saved positions")
  put(note,p and (p.source..range..(hasMap and not art and "   /   Pins only" or "")) or "Track this mob to collect sightings.")
  put(signal,warning or (p and ns:SpawnClock(r.id,m,p).text or ""))
 end
 local function showDrops(r)
  if not loot then loot=ns:SpawnDrops(r.id,skin) end
  lootButton:SetSelected(not skin);skinButton:SetSelected(skin)
  local n=#loot
  enable(prevDrop,lootPage>1);enable(nextDrop,lootPage*lootPer<n)
  put(emptyLoot,n==0 and "No recorded drops for this method." or "")
  for i,cell in ipairs(lootPool) do
   local idx=(lootPage-1)*lootPer+i
   local v=i<=lootPer and loot[idx]
   cell.b:SetShown(not not v)
   if v then
    cell.b:SetSelected(focus==idx)
    cell.icon:SetTexture(ns.ItemIcon(v.item))
    put(cell.label,itemName(v.item))
    put(cell.metric,v.rate and fmt("%.1f%%",v.rate*100) or "Listed")
   end
  end
  local d=loot[focus]
  put(odds,d and (fmt("%d / %d   •   Item %d   /   ",focus,n,d.item)..(d.n and "n="..d.n or "No rate")) or "")
  if d and lastPrice~=d then
   local sale=ns:FarmSale(d.item)
   put(price,sale.best and (sale.choice.."   "..ns.LiveMoney(sale.best).." each") or "No known sale price")
  elseif not d then put(price,"") end
  lastPrice=d
  actions(d and d.mode and ("Plan "..d.mode:lower()) or "Drop list","Find item",d and (d.mode or ns.db.settings.bundled),d)
 end
 detail=function()
  local r,m,p=active()
  local show=not compact or inspect
  body:SetShown(show);list:SetShown(not compact or not inspect)
  if not show then return end
  content:SetShown(r~=nil)
  put(emptyDetail,not r and "Choose a mob to inspect its spawns, drops and timing." or "")
  put(name,r and r.name or "Mob details")
  put(meta,r and ("NPC "..r.id.."    /    "..(r.info and r.info.class or (r.rare and "rare" or "unknown"))..ns.LevelText(r.info)) or "")
  if not r then return end
  local db=ns.db
  track:SetText(db.tracked[r.id] and "Untrack" or "Track")
  track:SetSelected(not not db.tracked[r.id])
  watch:SetText(db.watchlist[r.id] and "Unwatch" or "Watch")
  watch:SetSelected(not not db.watchlist[r.id]);enable(watch,r.rare or db.watchlist[r.id])
  for i,b in ipairs(tabs) do b:SetSelected(i==sub) end
  main:SetShown(sub==1);items:SetShown(sub==2);timing:SetShown(sub==3)
  if sub==2 then return showDrops(r) end
  if sub==3 then
   actions("Rare log","Settings",true,true)
   clock();return
  end
  drawMap(m)
  areaTitle:SetShown(not preview)
  put(areaTitle,zone(m))
  for i,b in ipairs(options) do
   b:SetShown(not not preview);b:SetSelected(routeMode==({"Area","Zone","Watched"})[i])
  end
  for _,b in ipairs({prevMap,nextMap,prevPin,nextPin}) do b:SetShown(not preview) end
  enable(prevMap,#maps>1);enable(nextMap,#maps>1)
  enable(prevPin,#pins>1);enable(nextPin,#pins>1)
  if preview then
   local q=preview
   put(pinLabel,q.def and (#q.def.stops.." stops"..(q.length and fmt("   /   %.0f yd",q.length) or "")) or "No route")
   put(note,q.def and (zone(m).."   /   "..(q.mode=="Watched" and (q.count.." watched rares") or "One mob")) or q.reason)
   put(signal,q.def and "" or "Try another route type.")
   put(caption,routeMode=="Watched" and "Uses watched v39 rares on this map only." or "Area favors a dense loop. Zone uses the full map.")
   actions("Confirm route","Cancel",q.def,true)
  else
   local saved=false
   for _,v in ipairs(pins) do if v.order==2 then saved=true;break end end
   actions("Waypoint","Preview route",p,m and (saved or r.rare))
   put(caption,#pins>400 and "Map shows up to 400 points. All are selectable." or
    "Gold marks your selection. Blue marks your position. Click a pin to inspect it.")
  end
  clock()
 end
 paintList=function()
  local flagsNow=ns.db.settings.filters
  for i,b in ipairs(chip) do
   b:SetText(modes[mode][i])
   local activeFilter=filter==i
   if mode=="nearby" then
    activeFilter=i==1 and not (flagsNow.rare or flagsNow.elite or flagsNow.level) or flagsNow[flags[i]]
   end
   b:SetSelected(not not activeFilter)
  end
  local count=#rows
  local pagesN=math.max(1,math.ceil(count/per))
  page=math.min(pagesN,page)
  put(pages,fmt("Page %d / %d",page,pagesN))
  put(total,count..(count==1 and " mob" or " mobs"));enable(left,page>1);enable(right,page<pagesN)
  foot:SetText(mode=="rares" and "Rare log" or mode=="tracked" and
   (ns.db.settings.timerPanel and "Hide timers" or "Show timers") or "Find resources")
  local label=mode=="nearby" and (search:GetText()~="" and "All zones" or zone(currentZone)) or
   mode=="tracked" and "Your tracked mobs" or filter==3 and "Community rares" or filter==4 and "Latest per rare" or
   filter==2 and "Your watchlist" or search:GetText()~="" and "Rare search" or "Here and live"
  put(brief,label)
  put(empty,count>0 and "" or search:GetText()~="" and "No matches. Clear your search or change filters." or
   mode=="tracked" and "Track a mob from Spawns or the Library." or mode=="rares" and
   (filter==2 and "Choose Watch on a rare to add it here." or filter==3 and "Enable matching v39 data to see these rares." or
   "No sightings here. Try v39 for mapped rares.") or "No matching mobs. Try searching by name or ID.")
  for i,cell in ipairs(rowPool) do
   local index=(page-1)*per+i
   local r=i<=per and rows[index] or nil
   cell.r=r;cell.b:SetShown(not not r)
   if r then
    cell.line:SetShown(index==selected)
    cell.b:SetSelected(index==selected)
    ns.PinArt.Mob(cell.pin,29,ns.db.tracked[r.id],r.info and r.info.class or (r.rare and "rare"))
    put(cell.label,nameOf(r))
   end
  end
  rosterTimes()
 end
 render=function()
  paintList();detail()
 end
 local function openRow(preferred,oldPin)
  local r=active()
  maps,pins,at,mapIndex={},{},1,1
  ns.spawnFocus=r and r.id
  if not r then return end
  maps,mapIndex=ns:SpawnMaps(r,preferred)
  pins=ns:SpawnPins(r,maps[mapIndex])
  if oldPin and (not pins[1] or pins[1].order~=0 or oldPin.order==0) then
   for i,p in ipairs(pins) do
    if (p.marker and p.marker==oldPin.marker) or
     (p.x==oldPin.x and p.y==oldPin.y and p.order==oldPin.order) then at=i;break end
   end
  end
 end
 local function reset()
  sub,loot,skin,focus,lootPage,lastPrice=1,nil,false,1,1,nil
  cancel()
 end
 load=function(id,map,keep)
  serial=serial+1;pending=false
  local old,m,p=active()
  revision=ns.spawnRevision;currentZone=ns.PlayerMapPos()
  rows=ns:SpawnRoster(mode,filter,search:GetText(),queryID,pass)
  selected=1
  if id then
   for i,r in ipairs(rows) do if r.id==id then selected=i;break end end
  end
  local same=keep and old and rows[selected] and old.id==rows[selected].id
  if not same then reset() end
  if not same and not id then inspect=false end
  if not rows[selected] then inspect=false end
  page=math.ceil(selected/per)
  openRow(map or (same and m or nil),same and p)
  render()
 end
 refresh=function()
  local r,m=active()
  cancel()
  load(r and r.id,m,true)
 end
 pick=function(i)
  if pending then return load() end
  local index=(page-1)*per+i
  if not rows[index] then return end
  search:ClearFocus()
  if index~=selected then
   reset();selected=index;openRow()
  else cancel() end
  inspect=compact;render()
 end
 change=function(i)
  search:ClearFocus()
  queryID=nil
  if mode=="nearby" then
   local v=ns.db.settings.filters
   if i==1 then v.rare,v.elite,v.level=false,false,false
   else v[flags[i]]=not v[flags[i]] end
  else filter=i end
  load()
 end
 turn=function(d,drops)
  if pending then return end
  if drops then
   if not loot or lootPage+d<1 or (lootPage+d-1)*lootPer>=#loot then return end
   lootPage=lootPage+d;focus=(lootPage-1)*lootPer+1;detail()
   return
  end
  if page+d<1 or (page+d-1)*per>=#rows then return end
  page=page+d;pick(1)
  if compact then inspect=false;detail() end
 end
 route=function(key)
  if pending then return end
  local r,m=active()
  routeMode=key
  local result,reason=ns:SpawnRoutePreview(r,m,key)
  preview=result or {reason=reason}
  detail()
 end
 go=function(first)
  if pending then return load() end
  local r,m,p=active()
  if not r then return end
  search:ClearFocus()
  if sub==2 then
   local d=loot and loot[focus]
   if not d then return end
   if not first then return ns:OpenSpotterLibrary(nil,tostring(d.item)) end
   if d.mode then
    if not ns.db.settings.bundled or not ns:FieldReady() then return method(skin) end
    return ns:ToggleFarmDashboard("Plan",{library=d.item,mode=d.mode})
   end
   return ns:ShowItem(d.item)
  elseif sub==3 then
   if first then return ns:ToggleRareLog() end
   return ns:ToggleWindow("settings")
  end
  if preview then
   if not first then cancel();return refresh() end
   local ok,msg=ns:UseSpawnRoute(preview,r.id,m)
   cancel()
   if ok then return ns:ToggleFarmDashboard("Farm") end
   refresh();warning=msg;detail()
  elseif first then
   if not ns:SpawnPointValid(r,m,p) then
    refresh();warning="Pin changed. Check the current selection.";return clock()
   end
   local ok=ns:WaypointAt(m,p.x,p.y,r.name)
   warning=ok==false and "Waypoint unavailable." or nil
   clock()
  else route("Area") end
 end
 f:EnableMouseWheel(true)
 f:SetScript("OnMouseWheel",function(_,d)
  if d==0 or pending then return end
  local dir=d>0 and -1 or 1
  if inspect and compact or IsShiftKeyDown and IsShiftKeyDown() then
   if sub==1 then step(dir) elseif sub==2 then turn(dir,true) end
  else turn(dir) end
 end)
 search:HookScript("OnTextChanged",function()
  if quiet or not visible then return end
  pending=true;serial=serial+1;queryID=nil
  local token=serial
  put(brief,"Searching...")
  ns.After(.16,function()
   if visible and win:IsShown() and token==serial then load() end
  end)
 end)
 search:SetScript("OnEnterPressed",function()
  search:ClearFocus();queryID=nil;load()
 end)
 f:SetScript("OnUpdate",function(_,dt)
  elapsed=elapsed+dt
  if not visible or pending or elapsed<1 then return end
  elapsed=0
  if not preview and (revision~=ns.spawnRevision or currentZone~=ns.PlayerMapPos()) then
   refresh()
  else rosterTimes();clock() end
 end)
 f:Hide()
 local api={}
 function api:show(request)
  local opening=not visible
  visible=true;ns.spawnBrowserOpen=true;f:Show()
  local changed=layout()
  if request or opening then
   request=request or {mode=mode}
   mode=request.mode;filter=1;queryID=request.id
   quiet=true;search:SetText(request.query or "");search:ClearFocus();quiet=false
   win.title:SetText(titles[mode])
   win:SetSubtitle(mode=="rares" and "Live markers, watchlist and recent sightings" or
    mode=="tracked" and "Track for map pins. Watch for rare alerts." or "Search across zones by name or ID")
   inspect=compact and queryID~=nil
   load(queryID,request.map)
  elseif changed then
   win:SetSubtitle(compact and "" or "Spawn locations, drops and timing")
   render()
  end
 end
 function api:hide()
  if not visible then return end
  visible=false;ns.spawnBrowserOpen=nil;ns.spawnFocus=nil
  serial=serial+1;pending=false;reset()
  rows,maps,pins={},{},{}
  for _,v in ipairs(rowPool) do v.r=nil end
  resetMap();search:ClearFocus();f:Hide()
 end
 return api
end
