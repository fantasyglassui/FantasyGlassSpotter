-- Resource discovery shares the resizable library shell, header and theme.
-- Only one selection expands map coordinates. Source paging reuses that
-- selection and the same preview textures. No OnUpdate or scanner timer.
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
local function button(parent,label,fn,variant,icon)
 local b=T.Button(parent,label,90,30,variant,icon)
 b:SetScript("OnClick",fn)
 return b
end
local function text(parent,size,role,align)
 local t=T.Text(parent,size,role)
 t:SetJustifyH(align or "LEFT");t:SetJustifyV("TOP");t:SetWordWrap(false)
 return t
end
local function mapName(map) return ns.GetMapName(map) or ("Map "..map) end
local function idText(r)
 if r.kind=="Mobs" then return "NPC "..r.id end
 if r.kind=="Zones" then return "Map "..r.id end
 return r.id>0 and ("Item "..r.id) or "Treasure chest"
end
local function summary(r)
 if r.node then return ns.NODE_KIND_LABEL[r.family],ns:NodeSkillText(r.node) end
 if r.kind=="Mobs" then
  local info=ns:MobInfo(r.id)
  return ns.db.tracked[r.id] and "Tracked" or info and ns:IsRareClass(info.class) and "Rare" or "Mob",
   idText(r)..ns.LevelText(info)
 end
 if r.kind=="Zones" then return "Zone",idText(r).."    /    Explore resources" end
 if r.kind=="Recent" then return "Search","Run this search again" end
 return r.reference and "Drop list" or r.kind,idText(r).."    /    "..r.count..(r.count==1 and " mob" or " mobs")
end
local function icon(r)
 if r.node then return ns:NodeIcon(r.node) end
 if r.kind=="Mobs" then return T.UI.."i_pin" end
 if r.kind=="Zones" then return T.UI.."i_map" end
 if r.kind=="Recent" then return T.UI.."i_search" end
 return ns.ItemIcon(r.id)
end
function ns:MakeLibrary(win,parent,pass,detail)
 local frame=box(parent)
 frame:SetAllPoints()
 local input=T.SearchBox(frame,326,30,"Material, mob, zone or ID")
 input:SetPoint("TOPRIGHT",win,"TOPRIGHT",-84,-11)
 input:SetMaxLetters(255)
 local list,pane=box(frame,true),box(frame,true)
 local head,total,blank=text(list,12,"accent"),text(list,11,"dim","RIGHT"),text(list,14,"dim","CENTER")
 blank:SetWordWrap(true)
 local foot=text(list,12,"dim")
 local name,sub=text(pane,16,"strong"),text(pane,12,"accent")
 local sourceNo=text(pane,12,"dim","CENTER")
 local region,source,evidence=text(pane,14,"medium"),text(pane,12,"accent"),text(pane,12,"dim")
 local help=text(pane,12,"dim")
 help:SetWordWrap(true)
 local preview=ns:FarmPreview(pane,18,56)
 local alternatives=place(box(pane),18,60,258,164)
 local heading=place(text(alternatives,11,"label"),0,5,258)
 local suggestions,samples={},{}
 local showExamples
 local simple
 local category,scope,recents="All",nil,false
 local results,notes,selected,sources,at,page,per=nil,nil,1,nil,1,1,5
 local visible,compact,inspect,showMap,stamp,waiting=false,false,false,false,0,false
 local lastW,lastH,quiet,loaded
 local chips,cells={},{}
 local run,paint,describe,turn,choose,action,change
 local function save()
  local raw=ns.LibraryText(input:GetText())
  if raw and not recents then ns.RememberSearch(raw) end
 end
 local function request(s,area)
  quiet=true;input:SetText(s);input:ClearFocus();quiet=false
  category,scope,recents=simple and not area and "Materials" or "All",area,false
  run()
 end
 local inspectNode=button(pane,"Inspect",function()
  local r=results and results[selected]
  local v=sources and sources[at]
  if not waiting and r and (r.node or r.plan=="Skin") then
   input:ClearFocus();save()
   ns:OpenGatherBook(r.node or r.id,v and v.map,nil,r.node and r.family or "skin",v and v.npc)
  end
 end,"ghost")
 -- Fill the space normally occupied by map art with useful alternatives.
 for i,example in ipairs({"Linen Cloth","Copper Vein","Light Leather"}) do
  local y=27+(i-1)*43
  local value=example
  suggestions[i]=place(button(alternatives,value,function()request(value)end,"ghost","search"),0,y,258,36)
  samples[i]=place(text(alternatives,13,"medium"),4,y+8,250)
 end
 local function examples(r)
  local drops=r and r.reference and ns:DroppersOf(r.id)
  heading:SetText(drops and "Listed mobs" or "Try a search")
  for i,b in ipairs(suggestions) do
   b:SetShown(not drops)
   samples[i]:SetText(drops and drops[i] and (ns:NpcName(drops[i]) or ("NPC "..drops[i])) or "")
  end
 end
 local function chip(key,label)
  local b=button(frame,label,function()change(key)end)
  chips[#chips+1]={key=key,b=b}
  return b
 end
 for _,key in ipairs({"All","Loot","Skin","Gather","Mobs","Zones"}) do chip(key,key=="Zones" and "By zone" or key) end
 local here=chip("Here","Here")
 chip("Recent","Recent")
 local previous=button(list,"Previous",function()turn(-1)end)
 local more=button(list,"Next",function()turn(1)end)
 local back=button(pane,"Back",function()inspect=false;paint()end)
 local prevSource=button(pane,"Prev",function()if not waiting then at=math.max(1,at-1);describe() end end)
 local nextSource=button(pane,"More",function()if not waiting then at=math.min(#sources,at+1);describe() end end)
 local primary=button(pane,"",function()action(true)end,"primary")
 local secondary=button(pane,"",function()action(false)end)
 local function makeRow(i)
  local row={}
  local b=button(list,"",function(_,mouse)
   local r=results and results[(page-1)*per+i]
   if mouse=="RightButton" and r and r.plan and not waiting and ns.db.settings.bundled and ns:FieldReady() then
    local sites=ns:QuickLocations(r)
    local site=sites[1]
    if scope then for _,v in ipairs(sites) do if v.map==scope then site=v;break end end end
    if site and (not scope or site.map==scope) then
     input:ClearFocus();save()
     return ns:ToggleFarmDashboard("Quick",{id=r.id,kind=r.plan,node=r.node,map=site.map,npc=site.npc})
    end
   end
   choose(i)
  end,"ghost")
  b:RegisterForClicks("LeftButtonUp","RightButtonUp")
  row.b=b
  row.icon=b:CreateTexture(nil,"ARTWORK")
  place(row.icon,9,7,30,30)
  row.label=text(b,14,"medium");row.label:SetPoint("TOPLEFT",48,-5)
  row.info=text(b,11,"dim");row.info:SetPoint("TOPLEFT",48,-24)
  row.tag=text(b,11,"accent","RIGHT");row.tag:SetPoint("TOPRIGHT",-9,-7);row.tag:SetWidth(88)
  row.line=b:CreateTexture(nil,"ARTWORK")
  place(row.line,2,5,3,34);T.Fill(row.line,"money",1)
  cells[i]=row
  return row
 end
 local function layout()
  local c=ns.db.settings.compact==true
  local w=math.max(c and 330 or 660,win:GetWidth()-(c and 88 or 200))
  local h=math.max(c and 276 or 456,win:GetHeight()-84)
  if w==lastW and h==lastH and c==compact then return false end
  lastW,lastH,compact=w,h,c
  local searchWidth=c and 274 or math.min(440,w-295)
  input:SetWidth(searchWidth)
  win.subtitle:SetWidth(math.max(1,win:GetWidth()-searchWidth-155))
  local gap=c and 6 or 7
  local columns=c and 4 or 8
  local size=math.floor((w-(columns-1)*gap)/columns)
  for i,v in ipairs(chips) do
   place(v.b,((i-1)%columns)*(size+gap),math.floor((i-1)/columns)*35,size,29)
  end
  local top=c and 72 or 40
  local height=h-top
  local lw=c and w or w-307
  place(list,0,top,lw,height);place(pane,c and math.floor((w-294)/2) or w-294,top,294,height)
  place(head,13,12,lw-118);place(total,lw-107,13,94)
  place(blank,18,math.max(48,height/2-62),lw-36,110)
  place(foot,13,height-33,lw-185)
  place(previous,lw-166,height-40,77,29);place(more,lw-83,height-40,70,29)
  per=math.max(1,math.min(18,math.floor((height-79)/47)))
  for i=1,per do
   local cell=cells[i] or makeRow(i)
   place(cell.b,7,32+(i-1)*47,lw-14,44)
   cell.label:SetWidth(lw-172);cell.info:SetWidth(lw-76)
  end
  page=math.ceil(selected/per)
  showMap=height>=394
  back:SetShown(c)
  place(back,221,10,60,28)
  place(name,17,12,c and 198 or 260);place(sub,17,35,261)
  local y=showMap and 237 or 55
  place(prevSource,17,y,65,26);place(nextSource,212,y,65,26)
  place(sourceNo,85,y+6,123)
  place(region,17,y+36,261);place(source,17,y+57,261);place(evidence,17,y+77,261)
  place(help,17,y+98,261,math.max(1,height-y-151))
  help:SetShown(height-y>=177)
  place(primary,15,height-47,130,34);place(secondary,151,height-47,128,34)
  return true
 end
 local function actions(a,b)
  if simple and (a=="Plan gather" or a=="Plan skin" or a=="Plan loot") then a="Quick plan" end
  primary:SetText(a or "");primary:SetShown(a~=nil)
  secondary:SetText(b or "");secondary:SetShown(b~=nil)
 end
 describe=function()
  local r=results and results[selected]
  local v=sources and sources[at]
  local many=sources and #sources or 0
  local gather=r and (r.node or r.plan=="Skin")
  inspectNode:SetShown(not not gather)
  if gather then place(inspectNode,compact and 145 or 205,7,72,26) end
  name:SetWidth(gather and (compact and 125 or 185) or (compact and 198 or 260))
  prevSource:SetShown(many>1);nextSource:SetShown(many>1)
  prevSource:SetEnabled(at>1);nextSource:SetEnabled(at<many)
  sourceNo:SetText(many>0 and (at.." / "..many..(r.kind=="Zones" and " zone" or " locations")) or "")
  region:SetText("");source:SetText("");evidence:SetText("");help:SetText("")
  showExamples=showMap and (not r or r.kind=="Recent" or r.reference==true)
  alternatives:SetShown(showExamples)
  if showExamples then examples(r) end
  if not r or r.kind=="Recent" or r.reference then
   preview(nil)
   name:SetText(r and r.name or "Find a resource")
   sub:SetText(r and (r.reference and (idText(r).."    /    Drop list") or "Recent search") or "Search by name, link or ID")
   region:SetText(r and r.reference and "Listed drops only" or "Explore the library")
   source:SetText(r and r.reference and (r.count.." listed droppers") or "Try Copper, 2589 or Blindweed")
   evidence:SetText(r and r.reference and "No measured route in v42" or "Here limits results to your zone.")
   help:SetText("Use Zones to explore a different area.")
   if r and r.reference then actions("Droppers","Farm value")
   elseif r then actions("Search again",nil) else actions("Reset search",nil) end
   return
  end
  local label=summary(r)
  name:SetText(r.name);sub:SetText(label.."    /    "..idText(r))
  local pts=v and ns:LibraryPoints(r,v) or {}
  local art=preview(showMap and v and v.map or nil,pts)
  local n=#pts
  local pins=fmt("%d pins%s",n,n>400 and not ns:FarmProfile().heat and "   /   First 400 shown" or "")
  region:SetText(v and mapName(v.map) or "No mapped location")
  if r.kind=="Zones" then
   source:SetText(ns:LibraryZoneStats(r.id))
   evidence:SetText("Explore mapped resources in this zone.")
   actions("Explore zone","Spawn list")
  elseif r.kind=="Mobs" then
   local info=ns:MobInfo(r.id)
   source:SetText((info and info.class or "Mob")..ns.LevelText(info).."    /    "..pins)
   evidence:SetText(info and info.recorded and "Includes recorded sightings" or "Known spawn locations")
   actions("Mob details",ns.db.tracked[r.id] and "Untrack" or "Track mob")
  elseif r.node then
   source:SetText(ns:NodeSkillText(r.node))
   local active=ns:NodeShown(r.node) and "Hide pins" or "Show pins"
   evidence:SetText(pins..(not ns:CanGather(r.node) and "    /    Skill too low" or ""))
   actions(r.plan and "Plan gather" or active,r.plan and active or "Gathering")
  else
   source:SetText(v and (ns:NpcName(v.npc) or "NPC "..v.npc) or "Source unavailable")
   evidence:SetText(v and fmt("%.1f%% hit   /   n=%d   /   %s",v.rate*100,v.samples,pins) or "")
   actions(v and (r.plan=="Skin" and "Plan skin" or "Plan loot") or nil,v and "Mob details" or nil)
  end
  local hint=simple and r.plan and "Quick plan previews this farm. Check the location before starting." or r.kind=="Zones" and "Counts cover the zone before mob filters." or
   r.node and r.plan and "Plan searches all measured sources for this material." or
   r.plan and "Plan opens a draft. Choose Find sources to apply it." or
   r.node and "Map visibility also follows your gathering settings." or "Open details for drops, timers and actions."
  help:SetText((showMap and v and not art and "Map art unavailable. " or "")..hint)
 end
 paint=function()
  list:SetShown(not compact or not inspect)
  pane:SetShown(not compact or inspect)
  for _,v in ipairs(chips) do
   v.b:SetSelected((v.key=="Here" and scope~=nil) or (recents and v.key=="Recent") or (not recents and v.key==category))
  end
  chips[1].b:SetText(simple and category~="Materials" and "Farmable" or "All")
  here:SetText(scope and "All zones" or "Here")
  local zone=scope and mapName(scope)
  local title=recents and "Recent searches" or zone or (category=="All" and "All resources" or category)
  local hint=notes or (zone and ("Showing "..zone.."    /    All zones clears the filter") or "Right-click a farmable material for Quick plan")
  win:SetSubtitle(compact and "" or hint)
  head:SetText(title)
  total:SetText(#results..(#results==1 and " result" or " results"))
  local pages=math.max(1,math.ceil(#results/per))
  page=math.min(pages,page)
  foot:SetText(fmt("Page %d / %d",page,pages))
  previous:SetEnabled(page>1);more:SetEnabled(page<pages)
  blank:SetText(#results==0 and (notes or "No matches. Try a different name or ID.") or "")
  for i,row in ipairs(cells) do
   local index=(page-1)*per+i
   local r=i<=per and results[index]
   row.b:SetShown(not not r)
   if r then
    row.b:SetSelected(index==selected)
    row.line:SetShown(index==selected)
    local label,meta=summary(r)
    row.label:SetText(r.name);row.info:SetText(meta);row.tag:SetText(label)
    row.icon:SetTexture(icon(r))
   end
  end
  if pane:IsShown() then
   if not sources then
    local r=results[selected]
    sources=r and r.kind~="Recent" and ns:LibrarySources(r,scope) or {}
   end
   describe()
  end
 end
 run=function(keep)
  stamp=stamp+1;waiting=false
  local old=keep and results and results[selected]
  local current=old and sources and sources[at]
  if recents then
   results={}
   for _,s in ipairs(ns.db.recentSearches) do
    local value=ns.LibraryText(s)
    if value and value~="" then results[#results+1]={kind="Recent",name=value} end
   end
   notes=#results==0 and "Choose a result or press Enter to save a search." or "Choose a previous search to run it again."
  else
   results,notes=ns:LibrarySearch(input:GetText(),category,scope,pass)
   if category=="Materials" then
    local mapped={}
    for _,v in ipairs(results) do if v.plan then mapped[#mapped+1]=v end end
    results=mapped
    notes=#results>0 and "Choose a material to preview a farm." or "No mapped materials. Choose All to include other records."
   end
  end
  selected,sources,at,inspect=1,nil,1,false
  if old then
   for i,r in ipairs(results) do
    if r.id==old.id and r.kind==old.kind and r.name==old.name then
     selected=i
     if current then
      sources=ns:LibrarySources(r,scope)
      for j,v in ipairs(sources) do if v.map==current.map and v.npc==current.npc then at=j;break end end
     end
     break
    end
   end
  end
  page=math.ceil(selected/per);loaded=true
  paint()
 end
 choose=function(i)
  if waiting then return run() end
  local index=(page-1)*per+i
  local r=results[index]
  if not r then return end
  if r.kind=="Recent" then return request(r.name) end
  save();input:ClearFocus()
  if selected~=index then sources=nil;at=1 end
  selected=index;inspect=compact
  paint()
 end
 turn=function(d)
  if waiting or page+d<1 or (page+d-1)*per>=#results then return end
  page=page+d;selected=(page-1)*per+1;sources=nil;at=1;inspect=false
  paint()
 end
 frame:EnableMouseWheel(true)
 frame:SetScript("OnMouseWheel",function(_,d)
  if waiting or d==0 then return end
  local step=d>0 and -1 or 1
  if inspect and compact or (IsShiftKeyDown and IsShiftKeyDown()) then
   if sources and sources[at+step] then at=at+step;describe() end
   return
  end
  turn(step)
 end)
 change=function(key)
  input:ClearFocus()
  if key=="Recent" then recents=not recents
  elseif key=="Here" then
   recents=false
   if scope then scope=nil
   else
    scope=ns.PlayerMapPos()
    if not scope then
     run()
     head:SetText("Position unavailable")
     return
    end
   end
  else
   recents=false;category=simple and key=="All" and category~="Materials" and "Materials" or key
   if key=="Zones" then scope=nil end
  end
  run()
 end
 action=function(first)
  if waiting then return run() end
  local r=results[selected]
  if not r then return request("") end
  if r.kind=="Recent" then return request(r.name) end
  if r.kind~="Mobs" and r.kind~="Zones" and (not ns.db.settings.bundled or not ns:EnsureData()) then return run() end
  local v=sources and sources[at]
  input:ClearFocus();save()
  if r.reference then
   if first then ns:ShowItem(r.id) else ns:ShowFarm(r.id) end
  elseif r.kind=="Zones" then
   if first then request("",r.id) else detail("zones",r.id) end
  elseif r.kind=="Mobs" then
   if not ns:MobInfo(r.id) then return run() end
   if first then detail("mob",r.id,v and v.map)
   else ns:ToggleTrack(r.id);paint() end
  elseif first and r.plan then
   if not ns:FieldReady() then return run() end
   if simple then
    return ns:ToggleFarmDashboard("Quick",{id=r.id,kind=r.plan,node=r.node,map=v and v.map,npc=v and v.npc})
   end
   ns:ToggleFarmDashboard("Plan",{library=r.id,mode=r.plan})
  elseif r.node then
   if first or r.plan then ns:SetNodeShown(r.node,not ns:NodeShown(r.node));describe()
   else ns:OpenGatherBook(r.node,v and v.map) end
  elseif v then detail("mob",v.npc,v.map) end
 end
 input:HookScript("OnTextChanged",function()
  if quiet or not visible then return end
  recents=false;stamp=stamp+1;waiting=true
  local version=stamp
  head:SetText("Searching...")
  ns.After(.16,function()
   if stamp==version and visible and win:IsShown() then run() end
  end)
 end)
 input:SetScript("OnEnterPressed",function()
  input:ClearFocus();recents=false;run();save()
 end)
 local api={}
 function api:show(query)
  if simple~=ns:SimpleView() then
   simple=ns:SimpleView()
   category,recents,scope=simple and "Materials" or "All",false,nil
   loaded=false
  end
  visible=true;frame:Show()
  local changed=layout()
  if query~=nil then request(query)
  elseif not loaded then run(true)
  elseif changed and not waiting then paint() end
 end
 function api:hide()
  visible=false;stamp=stamp+1;loaded=false;waiting=false
  input:ClearFocus();frame:Hide()
 end
 function api:release()
  self:hide()
  ns.libraryIndex=nil
  -- Retain only the selection keys across a close, not the catalog.
  if results and results[selected] then
   local r=results[selected]
   results={[selected]={kind=r.kind,id=r.id,name=r.name}}
  else results=nil end
  sources=sources and sources[at] and {[at]=sources[at]} or nil
 end
 frame:Hide()
 return api
end
