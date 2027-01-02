-- Gathering in the retained library shell. Recycle rows and map markers.
-- Only refresh the selected timer on idle ticks, never re-solve a route.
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
local function need(r)return r.need>0 and r.need or "?" end
local function xy(p)return fmt("%.1f, %.1f",p.x*100,p.y*100) end
local function enable(b,on) b:SetEnabled(not not on) end
local function shift(i,n,d)
 if n<1 then return 1 end
 return (i-1+d)%n+1
end
local function placeMarker(frame,x,y)
 frame:ClearAllPoints();frame:SetPoint("CENTER",frame:GetParent(),"TOPLEFT",258*x,-172*y);frame:Show()
end
local families={"herb","ore","skin","chest"}
local skills={herb="Herbalism",ore="Mining",skin="Skinning",chest="Chests"}
local duration=ns.FormatDuration
local function mob(v)return ns:NpcName(v.npc) or ("NPC "..v.npc) end
local function rankText(kind,info)
 if kind=="chest" then return "May require a key or lockpicking" end
 return skills[kind].."   "..(info.skill or "rank unknown")..(info.nextRank and "    /    Next at "..info.nextRank or "")
end
function ns:MakeGatherBook(win,parent)
 local f=box(parent);f:SetAllPoints()
 local list,body=box(f,true),box(f,true)
 local search=T.SearchBox(f,320,30,"Resource, zone or ID")
 search:SetPoint("TOPRIGHT",win,"TOPRIGHT",-84,-11);search:SetMaxLetters(255)
 local kind,here,tracked,limited="herb",false,false,false
 local compact,inspect,visible,quiet,pending=false,false,false,false,false
 local width,height,per,hasMap
 local rows,info,pins,selected,page,area,at={},{},{},1,1,1,1
 local revision,skillMap,bundled,elapsed,serial=nil,nil,nil,0,0
 local preview,warning,evidence,price
 local lastHint,hint,fieldStamp,trackingChanged
 if FantasyGlassSpotter_API and FantasyGlassSpotter_API.RegisterCallback then
  FantasyGlassSpotter_API.RegisterCallback("TRACKED_CHANGED",function()
   if visible and kind=="skin" then trackingChanged=true end
  end)
 end
 local load,refresh,render,detail,paint,clock,pick,turn,step,flip,route,act
 local function active()
  local r=rows[selected]
  return r,r and r.places[area],pins[at]
 end
 local function clear()
  warning,preview,evidence=nil,nil,false
 end
 local chips,toggles,pool,lines={},{},{},{}
 local title=text(list,12,"accent")
 local count=text(list,11,"dim","RIGHT")
 local empty=text(list,13,"dim","CENTER");empty:SetWordWrap(true)
 local pages=text(list,12,"dim")
 local prev=button(list,"Prev",function()turn(-1)end)
 local nextPage=button(list,"Next",function()turn(1)end)
 local old=button(list,"List view",function()ns:ToggleWindow("gathering")end,"ghost")
 local library=button(list,"Library",function()ns:OpenSpotterLibrary()end)
 for i,label in ipairs({"Herbs","Mining","Skinning","Chests"}) do
  local key=families[i]
  chips[i]=button(list,label,function()
   if key~=kind then
    kind=key;limited,tracked=false,false
    quiet=true;search:SetText("");quiet=false
   end
   search:ClearFocus();load()
  end)
 end
 toggles[1]=button(list,"Here",function()here=not here;load()end)
 toggles[2]=button(list,"Tracked only",function()tracked=not tracked;load()end)
 toggles[3]=button(list,"In skill",function()limited=not limited;load()end)
 local function create(i)
  local b=button(list,"",function()pick(i)end,"ghost")
  local row={b=b}
  row.icon=place(b:CreateTexture(nil,"ARTWORK"),8,8,28,28)
  row.name=place(text(b,14,"medium"),45,5)
  row.note=place(text(b,11,"dim"),45,24)
  row.tag=text(b,11,"accent","RIGHT");row.tag:SetPoint("TOPRIGHT",-10,-8);row.tag:SetWidth(83)
  row.line=place(b:CreateTexture(nil,"ARTWORK"),0,5,3,34);T.Fill(row.line,"money",1)
  pool[i]=row
  return row
 end

 local back=button(body,"Back",function()inspect=false;preview=nil;render()end)
 local heading=text(body,17,"strong")
 local sub=text(body,11,"accent")
 local blank=text(body,14,"dim","CENTER");blank:SetWordWrap(true)
 local content=box(body);content:SetAllPoints()
 local main,facts=box(content),box(content)
 main:SetAllPoints();facts:SetAllPoints()
 local function tab(show)
  if pending then return end
  evidence=show;warning,preview=nil,nil;detail()
 end
 local loc=place(button(content,"Locations",function()tab(false)end,"ghost","pin"),12,52,105,28)
 local stats=place(button(content,"Evidence",function()tab(true)end,"ghost"),122,52,91,28)
 local track=place(button(content,"",function()act("track")end),218,52,100,28)
 local near=button(content,"",function()act("near")end)
 local way=button(content,"",function()act("way")end)
 local plan=button(content,"",function()act("plan")end)
 local go=button(content,"",function()act("go")end,"primary")
 local alt=button(content,"",function()act("alt")end)
 for i=1,10 do
  lines[i]=text(facts,i==1 and 14 or 12,(i==1 or i==5) and "accent" or i==6 and "num-money" or "medium")
 end

 local mapBox=place(box(main),36,86,258,172)
 mapBox:SetClipsChildren(true)
 local showPins=ns:FarmPreview(mapBox,0,0)
 local showRoute
 local target=box(mapBox);target:SetSize(21,21);ns:StyleFarmPin(target,true,21)
 local player=box(mapBox);player:SetSize(10,10)
 local me=player:CreateTexture(nil,"OVERLAY")
 me:SetAllPoints();me:SetTexture(T.UI.."dot");me:SetVertexColor(.40,.83,1,1)
 local hit=CreateFrame("Button",nil,mapBox);hit:SetAllPoints()
 local areaTitle=text(main,12,"medium","CENTER")
 local pinLabel=text(main,12,"accent","CENTER")
 local note=text(main,12,"dim","CENTER")
 local signal=text(main,12,"accent","CENTER")
 local caption=text(main,12,"dim","CENTER");caption:SetWordWrap(true)
 local prevMap=button(main,"",function()flip(-1)end)
 local nextMap=button(main,"",function()flip(1)end)
 local prevPin=button(main,"< Pin",function()step(-1)end)
 local nextPin=button(main,"Pin >",function()step(1)end)
 local options={}
 for i,label in ipairs({"Single","Profession","Tracked"}) do
  local k=label
  options[i]=button(main,k=="Tracked" and "Tracked loop" or k,function()route(k)end)
 end
 local function explain(b,help)
  b:HookScript("OnEnter",function(w)
   local msg=help[w:GetText()]
   if not msg or not GameTooltip then return end
   GameTooltip:SetOwner(w,"ANCHOR_TOP")
   GameTooltip:SetText(w:GetText())
   GameTooltip:AddLine(msg,.76,.88,.82,true)
   GameTooltip:Show()
  end)
  b:HookScript("OnLeave",function(w)
   if GameTooltip and GameTooltip.IsOwned and GameTooltip:IsOwned(w) then GameTooltip:Hide() end
  end)
 end
 explain(toggles[3],{["In skill"]="Show only known ranks you meet. This filter applies to the list."})
 explain(alt,{["Map skill filter"]="Hide herbs and ore above your known rank on both maps. Keep your tracked selections."})
 explain(plan,{["Plan gather"]="Draft a target for this material across measured v44 sources.",["Plan skin"]="Draft a skinning target across measured v44 sources."})
 explain(near,{Nearest="Select the nearest pin in this zone without a pickup timer.",Favorite="Save the measured v44 source for this zone to Field favorites."})
 explain(way,{["Log here"]="Save your current position privately in My finds. Requires recording and a supported v44 resource."})
 explain(options[2],{Profession="Include all types in this category on the selected map, regardless of list filters."})
 explain(options[3],{["Tracked loop"]="Combine tracked herbs, veins and chests in this zone. Omit recent pickups and nodes above your rank."})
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
 local function layout()
  local c=ns.db.settings.compact==true
  local w=math.max(c and 330 or 660,win:GetWidth()-(c and 88 or 200))
  local h=math.max(c and 276 or 456,win:GetHeight()-84)
  if width==w and height==h and compact==c then return false end
  width,height,compact=w,h,c
  if not c then inspect=false end
  local lw=c and w or w-344
  local sw=c and 274 or math.min(440,w-295)
  search:SetWidth(sw);win.subtitle:SetWidth(math.max(1,win:GetWidth()-sw-155))
  place(list,0,0,lw,h);place(body,c and math.floor((w-330)/2) or w-330,0,330,h)
  for k,set in ipairs({chips,toggles}) do
   local size=math.floor((lw-16-4*(#set-1))/#set)
   for i,b in ipairs(set) do place(b,8+(size+4)*(i-1),9+(k-1)*32,size,27) end
  end
  place(title,12,76,lw-76);place(count,lw-64,76,52)
  place(empty,14,98,lw-28,h-185)
  place(prev,lw-138,h-79,60,28);place(nextPage,lw-72,h-79,60,28)
  place(pages,14,h-71,lw-153)
  local half=math.floor((lw-30)/2)
  place(old,11,h-43,half,31);place(library,lw-half-11,h-43,half,31)
  per=math.max(1,math.min(20,math.floor((h-176)/47)))
  for i=1,per do
   local row=pool[i] or create(i)
   place(row.b,7,96+(i-1)*47,lw-14,44)
   row.name:SetWidth(lw-157);row.note:SetWidth(lw-69)
  end
  page=math.ceil(selected/per)
  place(heading,15,10,c and 216 or 302);place(sub,15,32,301)
  place(blank,18,math.floor(h*.35),294,94)
  place(back,244,10,71,28);back:SetShown(c)
  for i,b in ipairs({near,way,plan}) do place(b,12+(i-1)*104,h-80,98,29) end
  place(go,12,h-45,150,34);place(alt,168,h-45,150,34)
  hasMap=h>=446
  local y=hasMap and 264 or 85
  place(prevMap,12,y,62,26);place(nextMap,256,y,62,26);place(areaTitle,76,y+6,178)
  place(prevPin,12,y+30,62,26);place(nextPin,256,y+30,62,26);place(pinLabel,76,y+36,178)
  for i,b in ipairs(options) do place(b,12+(i-1)*104,y,98,27) end
  place(note,10,y+61,310);place(signal,10,y+78,310)
  place(caption,14,y+99,302,math.max(1,h-y-184))
  caption:SetShown(h-y>=215)
  local gap=math.max(17,math.min(32,math.floor((h-174)/10)))
  for i,t in ipairs(lines) do
   local pos=89+(i-1)*gap
   place(t,16,pos,298)
   t:SetShown(pos+16<=h-82)
  end
  return true
 end
 local lastPins,art
 local function resetMap()
  if showRoute then showRoute(nil) end
  showPins(nil);lastPins=nil
  player:Hide();target:Hide()
 end
 local function draw(m)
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
   if lastPins~=pins then lastPins=pins;art=showPins(m,pins) end
   hit:Show()
  end
 end
 local function pickup(p)
  if not p then return "No usable pin" end
  if not p.back then return "No recent pickup" end
  if p.back>time() then return "Check in ~"..duration(p.back-time()) end
  return "Estimate passed"
 end
 local function report(r,v,p)
  local entries
  if r.skin then
   entries={warning or mob(v),zone(v.map).."    /    "..#pins.." spawns",
    fmt("%.1f%% hit   /   %d samples",v.rate*100,v.samples),
    "Samples   "..ns:FarmSampleStrength(v.samples).."    /    NPC "..v.npc,
    "Skinning   /   Mob skill requirement unknown",price,
    "Rates are from the v44 skinning records.",
    "Source order uses sample-adjusted yield.",
    "Plan skin opens a draft for this material."}
  else
   if p and (lastHint~=p or fieldStamp~=ns.fieldRecorded) then
    lastHint,fieldStamp=p,ns.fieldRecorded
    hint=ns:FieldNodeHint(r.name,v.map,p.x,p.y)
   end
   local s=pins.samples and "   /   n="..pins.samples or ""
   local last=p and p.picked and ("   /   Pick "..duration(math.max(0,time()-p.picked)).." ago") or ""
   entries={warning or pickup(p),
    (p and p.source or "No pin")..last,
    (pins.method or "").."   ~"..duration(pins.delay or 0)..s,
    fmt("%d pins   /   %d v44   /   %d recorded",#pins,pins.native,pins.recorded),
    fmt("%d timers",pins.cool)..(pins.nextBack and "   /   Next ~"..duration(math.max(0,pins.nextBack-time())) or "   /   Check spawns in game"),
    price,kind=="chest" and "A key or lockpicking may be required." or skills[kind].." "..need(r).."    /    Your rank "..(info.skill or "unknown"),
    "Pickup reports can include other players.",
    p and hint or "Timing estimates apply to this node type.",
    info.nextName and ("Next at "..info.nextRank.."   /   "..info.nextName) or ""}
  end
  for i,t in ipairs(lines) do put(t,entries[i]) end
 end
 clock=function()
  local r,v,p=active()
  if not r or not body:IsShown() then return end
  if evidence then return report(r,v,p) end
  if preview then
   if not preview.def then return end
   local left=math.ceil(preview.expires-GetTime())
   enable(go,left>0)
   put(signal,left<=0 and "Expired. Choose a route type again." or
    ((ns.lapClock and "Ends lap timing" or ns.route and "Replaces route" or "Load route").."   /   Confirm within "..left.."s"))
   return
  end
  local m=v.map
  local pm,x,y=ns.PlayerMapPos()
  local pos=pm==m and ns.ValidCoordinate(x) and ns.ValidCoordinate(y)
  if pos and hasMap then placeMarker(player,x,y) else player:Hide() end
  if p and hasMap then placeMarker(target,p.x,p.y) else target:Hide() end
  local range=""
  if p and pos then
   local w,h=ns.MapYards(m)
   if w and h then range=fmt("   /   %.0f yd",math.sqrt(((p.x-x)*w)^2+((p.y-y)*h)^2)) end
  end
  put(pinLabel,p and (at.."/"..#pins.."   "..xy(p)) or "No valid pin")
  if r.skin then
   put(note,mob(v)..range)
   put(signal,warning or fmt("Skinning   /   %.1f%% hit   /   n=%d",100*v.rate,v.samples))
  else
   put(note,(p and p.source or "")..range.."    /    "..pins.cool.." on timer")
   put(signal,warning or (pickup(p)..(r.locked and "   /   Skill too low" or "")))
  end
  enable(near,pos and #pins>pins.cool)
  enable(way,p and not p.cooling and not r.locked)
 end
 detail=function()
  local r,v=active()
  local show=not compact or inspect
  body:SetShown(show);list:SetShown(not compact or not inspect)
  if not show then return end
  content:SetShown(r~=nil)
  put(blank,not r and "Select a resource to check its locations and farming options." or "")
  put(heading,r and r.name or "Gathering")
  if not r then put(sub,"");return end
  local isTracked=r.skin and ns.db.tracked[v.npc] or not r.skin and ns:NodeShown(r.name)
  local hidden=isTracked and r.locked and skillMap
  local requirements=kind=="chest" and "Chest" or r.skin and ("Skinning   "..(info.skill or "rank unknown")) or
   (skills[kind].." "..need(r).."   /   You "..(info.skill or "?"))
  put(sub,requirements..(hidden and "    /    Hidden by skill" or r.id and "    /    Item "..r.id or ""))
  track:SetText(r.skin and (isTracked and "Untrack mob" or "Track mob") or isTracked and "Hide pins" or "Track pins")
  track:SetSelected(not not isTracked);enable(track,not preview)
  loc:SetSelected(not evidence);stats:SetSelected(evidence)
  main:SetShown(not evidence);facts:SetShown(evidence)
  for _,b in ipairs({near,way,plan}) do b:SetShown(not preview) end
  near:SetText("Nearest")
  way:SetText("Waypoint")
  plan:SetText(r.skin and "Plan skin" or "Plan gather");enable(plan,r.plan)
  go:SetText(r.skin and "Mob details" or "Preview route");enable(go,true)
  local skillToggle=kind=="herb" or kind=="ore"
  alt:SetText(r.skin and "Find item" or skillToggle and "Map skill filter" or "Node options")
  alt:SetSelected(skillToggle and skillMap or false)
  if evidence then
   near:SetText("Favorite");enable(near,r.skin or pins.native>0)
   way:SetText("Log here")
   enable(way,r.skin or ns:FieldReady() and ns.foreverNodes[r.name] and info.map==v.map and ns.db.settings.record)
   if r.skin then way:SetText("Nearest");enable(way,info.map==v.map and #pins>0) end
   return clock()
  end
  draw(v.map)
  areaTitle:SetShown(not preview)
  put(areaTitle,area.."/"..#r.places.."   "..zone(v.map))
  prevMap:SetText(r.skin and "< Mob" or "< Zone");nextMap:SetText(r.skin and "Mob >" or "Zone >")
  for _,b in ipairs({prevMap,nextMap,prevPin,nextPin}) do b:SetShown(not preview) end
  enable(prevMap,#r.places>1);enable(nextMap,#r.places>1)
  enable(prevPin,#pins>1);enable(nextPin,#pins>1)
  for i,b in ipairs(options) do
   b:SetShown(not not preview)
   b:SetSelected(preview and preview.mode==({"Single","Profession","Tracked"})[i] or false)
  end
  if preview then
   local q=preview
   go:SetText("Confirm route");enable(go,q.def)
   alt:SetText("Cancel");alt:SetSelected(false)
   put(pinLabel,q.def and (#q.def.stops.." stops"..(q.length and fmt("   /   %.0f yd",q.length) or "")) or "No route")
   put(note,q.def and fmt("Types %d   /   Timers skipped %d   /   Locked %d",#q.included,q.cool,q.blocked) or q.reason)
   put(signal,q.def and "" or "Choose another route type or cancel.")
   put(caption,q.def and ((q.unknown and "Some ranks unknown. " or "")..table.concat(q.included,", ")) or "")
   if q.def then put(sub,zone(v.map)..(q.unknown and "   /   Unverified skill" or "")) end
  else
   put(caption,not art and "Map art unavailable. Select a pin by coordinates." or
    ns:FarmProfile().heat and "Density shows recorded positions. Use the arrows to inspect individual pins." or
    #pins>400 and "The map shows up to 400 pins. Use the arrows to reach every pin." or
    r.skin and "Browse ranked mob and zone pairs. Blue marks your position." or
    "Gold marks your selection. Blue marks you. Dim pins have a pickup timer.")
  end
  clock()
 end
 paint=function()
  for i,b in ipairs(chips) do b:SetSelected(families[i]==kind) end
  toggles[1]:SetSelected(here);toggles[2]:SetSelected(tracked);toggles[3]:SetSelected(limited)
  enable(toggles[3],(kind=="herb" or kind=="ore") and info.skill)
  put(title,rankText(kind,info))
  put(count,#rows.." found")
  put(empty,#rows==0 and (info.reason or (tracked and "No tracked matches. Clear Tracked to see other resources." or
   "No matches. Try another name or clear a filter.")) or "")
  local total=math.max(1,math.ceil(#rows/per))
  put(pages,fmt("Page %d / %d",page,total))
  enable(prev,page>1);enable(nextPage,page<total)
  for i,row in ipairs(pool) do
   local index=(page-1)*per+i
   local r=i<=per and rows[index]
   row.b:SetShown(not not r)
   if r then
    row.b:SetSelected(index==selected);row.line:SetShown(index==selected)
    row.icon:SetTexture(r.skin and ns.ItemIcon(r.id) or ns:NodeIcon(r.name))
    put(row.name,r.name)
    local top=r.places[1]
    local status=r.skin and (#r.places==1 and "1 source" or #r.places.." sources") or
     ns:NodeShown(r.name) and (r.locked and skillMap and "Filtered" or "Tracked") or r.locked and "Locked" or ""
    put(row.tag,status)
    local label=r.skin and fmt("%.1f%%   /   %s",top.rate*100,mob(top)) or
     ((kind=="chest" and "" or "Rank "..need(r).."   /   ")..top.spots.." pins   /   "..zone(top.map))
    put(row.note,label)
   end
  end
 end
 render=function()paint();detail()end
 local function expand(old)
  local r,v=active()
  pins=ns:GatherPins(r,v)
  at=1
  if not r then return end
  if old then
   for i,p in ipairs(pins) do if old.x==p.x and old.y==p.y then at=i;return end end
  end
  at=ns:GatherNearest(pins,v.map) or 1
 end
 local function selectArea(m,npc,old)
  local r=active()
  area,price=1,"No material price"
  if r then
   for i,v in ipairs(r.places) do
    if m==v.map and (not npc or npc==v.npc) then area=i;break end
   end
   if r.id then
    local sale=ns:FarmSale(r.id)
    price=sale.best and (sale.choice.."   "..ns.LiveMoney(sale.best).." each") or "No known sale price"
   end
  end
  expand(old)
 end
 load=function(key,map,keep,npc)
  trackingChanged=false
  serial=serial+1;pending=false
  local old,v,p=active()
  revision,skillMap,bundled=ns.gatherRevision,ns.db.settings.nodesMySkill,ns.db.settings.bundled
  rows,info=ns:GatherCatalog(kind,search:GetText(),here,tracked,limited)
  if not info.skill then limited=false end
  selected=1
  if key then
   for i,r in ipairs(rows) do if r.key==key then selected=i;break end end
  end
  local same=keep and old and rows[selected] and old.key==rows[selected].key
  local keepTab=same and evidence
  clear();evidence=keepTab
  if not rows[1] or not same and (not key or rows[selected].key~=key) then inspect=false end
  page=math.ceil(selected/per)
  selectArea(map or (same and v.map),npc or (same and v.npc),same and p)
  render()
 end
 refresh=function()
  local r,v=active()
  load(r and r.key,v and v.map,true)
 end
 pick=function(i,paging)
  if pending then return load() end
  local index=(page-1)*per+i
  if not rows[index] then return end
  search:ClearFocus()
  clear();selected=index;inspect=compact and not paging
  selectArea();render()
 end
 turn=function(d)
  if pending or page+d<1 or (page+d-1)*per>=#rows then return end
  page=page+d;pick(1,true)
 end
 flip=function(d)
  local r=active()
  if pending or preview or not r then return end
  warning=nil;area=shift(area,#r.places,d);expand();detail()
 end
 route=function(mode)
  if pending then return end
  local r,v=active()
  if not r or r.skin then return end
  local q,reason=ns:GatherRoutePreview(r.name,v.map,mode)
  preview=q or {mode=mode,reason=reason}
  evidence=false;detail()
 end
 act=function(action)
  if pending then return load() end
  local r,v,p=active()
  if not r then return end
  search:ClearFocus()
  if preview then
   if action~="go" then return refresh() end
   local ok,msg=ns:UseGatherRoute(preview,r.name,v.map)
   if ok then return ns:ToggleFarmDashboard("Farm") end
   refresh();warning=msg;return clock()
  end
  if not ns.db.settings.bundled or (r.skin and not ns:FieldReady()) then return refresh() end
  if action=="track" then
   if r.skin then ns:ToggleTrack(v.npc)
   else ns:SetNodeShown(r.name,not ns:NodeShown(r.name)) end
   return refresh()
  elseif action=="go" then
   if r.skin then return ns:OpenSpawnBook("nearby",v.npc,v.map) end
   return route("Single")
  elseif action=="alt" then
   if r.skin then return ns:OpenSpotterLibrary(nil,tostring(r.id)) end
   if kind=="chest" then return ns:NodeMenu(r.name,v.map) end
   ns.db.settings.nodesMySkill=not ns.db.settings.nodesMySkill
   ns:Notify();return refresh()
  elseif action=="plan" then
   if not r.plan or not ns:FieldReady() then return refresh() end
   return ns:ToggleFarmDashboard("Plan",{library=r.id,mode=r.plan})
  elseif evidence and action=="near" then
   if not ns:FieldReady() or not r.skin and not (ns.foreverNodes[r.name] or {})[v.map] then return refresh() end
   local preset=r.skin and {map=v.map,npcs={v.npc},items={r.id},skin=true} or {node=r.name,map=v.map}
   warning=ns:SaveFarmFavorite(preset)
   return clock()
  elseif evidence and not r.skin then
   if v.map~=ns.PlayerMapPos() or not ns:FieldReady() then return refresh() end
   local msg,ok=ns:FieldRemember(r.name,false)
   warning=ok and "Saved your position in My finds." or msg
   return clock()
  end
  local fresh=ns:GatherPins(r,v)
  if action=="near" or evidence then
   pins=fresh;at=ns:GatherNearest(pins,v.map) or 1
   return tab(false)
  end
  if p and not r.locked and (r.skin or ns:CanGather(r.name)) then
   for _,q in ipairs(fresh) do
    if q.x==p.x and q.y==p.y and not q.cooling then
     local ok=ns:WaypointAt(v.map,q.x,q.y,r.skin and mob(v) or r.name)
     warning=ok==false and "Waypoint unavailable." or nil
     return clock()
    end
   end
  end
  refresh();warning="Pin or skill changed. Check again.";clock()
 end
 search:HookScript("OnTextChanged",function()
  if quiet or not visible then return end
  pending=true;serial=serial+1
  local token=serial
  put(title,"Searching...")
  ns.After(.16,function()
   if visible and win:IsShown() and serial==token then load() end
  end)
 end)
 search:SetScript("OnEnterPressed",function()search:ClearFocus();load()end)
 f:EnableMouseWheel(true)
 f:SetScript("OnMouseWheel",function(_,d)
  if d==0 or pending then return end
  local dir=d>0 and -1 or 1
  if inspect and compact or IsShiftKeyDown and IsShiftKeyDown() then
   if not evidence then step(dir) end
  else turn(dir) end
 end)
 f:SetScript("OnUpdate",function(_,dt)
  elapsed=elapsed+dt
  if not visible or pending or elapsed<1 then return end
  elapsed=0
  if preview then return clock() end
  if trackingChanged or (kind~="skin" and revision~=ns.gatherRevision) or info.map~=ns.PlayerMapPos()
   or info.skill~=ns:GatherSkill(kind) or skillMap~=ns.db.settings.nodesMySkill
   or bundled~=ns.db.settings.bundled then return refresh() end
  if pins.nextBack and time()>=pins.nextBack then
   expand(pins[at]);return detail()
  end
  clock()
 end)
 f:Hide()
 local api={}
 function api:show(request)
  local opening=not visible
  visible=true;f:Show()
  local changed=layout()
  if opening or request then
   request=request or {}
   local d=request.key and ns:NodeData(request.key)
   kind=request.kind or (d and d[1]) or (ns:GatherSkill("herb") and "herb" or ns:GatherSkill("ore") and "ore" or
    ns:GatherSkill("skin") and "skin" or "herb")
   here,tracked,limited=false,false,false
   quiet=true;search:SetText(request.query or "");search:ClearFocus();quiet=false
   inspect=compact and request.key~=nil
   load(request.key,request.map, false, request.npc)
  elseif changed then render() end
  win.title:SetText("Gathering")
  win:SetSubtitle(compact and "" or "Resources, locations and pickup estimates")
 end
 function api:hide()
  if not visible then return end
  visible=false;pending=false;serial=serial+1;clear()
  rows,pins,lastHint,hint={},{},nil,nil
  resetMap();search:ClearFocus();f:Hide()
 end
 return api
end
