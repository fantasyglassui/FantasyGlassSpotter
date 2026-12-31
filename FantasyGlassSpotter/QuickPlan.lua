-- Single-material plans. Search and preview only read the library. A click
-- on Start farm is the only path that can change a route or start a timer.
local _,ns=...
local fmt=string.format
local function ready()
 return ns.db.settings.bundled and ns:EnsureData() and ns:FieldReady()
end
local function method(item)
 if item.node then return item.family=="herb" and "Pick herbs" or item.family=="ore" and "Mine ore" or "Gather" end
 return item.kind=="Skin" and "Skin creatures" or "Loot creatures"
end
local function origin()return ns.PlayerMapPos() or ns.CurrentMap()end
local function name(item)return ns:ItemName(item.id) or item.name end
-- Only expand source matches on submitted text searches. Keep the catalog immutable.
function ns:SmartMaterials(query)
 local prefix,text=query:match("^(%a+)%s*:%s*(.+)$")
 local kind=prefix and ({mob="Mobs",zone="Zones",item="Materials"})[prefix:lower()]
 if not kind then text=query;kind="All" end
 local hits=self:LibrarySearch(text,kind)
 local rows,seen,mobs,zones={},{},{},{}
 for _,v in ipairs(hits) do
  if v.plan and self.ValidID(v.id) then rows[#rows+1]=v;seen[v]=true
  elseif v.kind=="Mobs" then mobs[v.id]=v.name
  elseif v.kind=="Zones" then zones[v.id]=v.name end
 end
 if not self.libraryIndex or not (next(mobs) or next(zones)) then return rows end
 for _,v in ipairs(self.libraryIndex.materials) do
  if v.plan and self.ValidID(v.id) and not seen[v] then
   local hit
   if v.node then
    for map in pairs(self.foreverNodes and self.foreverNodes[v.node] or {}) do if zones[map] then hit=true;break end end
   else
    local data=self.foreverLoot
    if v.kind=="Skin" then data=self.foreverSkinning end
    for npc,sample in pairs(data and data[v.id] or {}) do
     if type(sample)=="table" and type(sample[1])=="number" and type(sample[2])=="number" and sample[1]>0 and sample[2]>=sample[1] then
      for map,points in pairs(self.foreverSpawns and self.foreverSpawns[npc] or {}) do
       if type(points)=="table" and #points>=2 and (mobs[npc] or zones[map]) then hit=true;break end
      end
     end
     if hit then break end
    end
   end
   if hit then
    rows[#rows+1]={id=v.id,name=v.name,kind=v.kind,node=v.node,family=v.family,plan=v.plan,
     matchMobs=mobs,matchZones=zones,via=text}
   end
  end
 end
 return rows
end

function ns:QuickMaterials(raw,smart)
 if not ready() then return {},"Enable bundled data and the Data addon to look up a farm. Check both folders with /fgs check." end
 local q=strtrim(raw or "")
 if q=="" then return {},"Type an item name or try an example above." end
 if q:find("|",1,true) or q:match("^item:") then
  local id=self.FarmLinkID(q)
  if not id then return {},"Paste one complete item link, or search by name." end
  q=tostring(id)
 end
 if smart and not q:match("^%d+$") and #q>=3 then
  local rows=self:SmartMaterials(q)
  return rows,#rows==0 and "No mapped farm. Try a material, creature or zone name." or nil
 end
 local results={}
 for _,v in ipairs(self:LibrarySearch(q,"Materials")) do
  if v.plan and self.ValidID(v.id) then results[#results+1]=v end
 end
 return results,#results==0 and "No mapped farm found. Try a shorter name, such as linen, ore or leather." or nil
end
local function rankCheck(item)
 if not item.node then return end
 local d=ns.nodes[item.node]
 if not d or d[3]~=item.id then return "The gathering data changed. Search again." end
 local skill=ns:GatherSkill(d[1])
 if skill and (d[2] or 0)>skill then return fmt("Requires rank %d. Your current rank is %d.",d[2],skill) end
 local hint=not skill and ("Check your profession rank"..((d[2] or 0)>0 and (" ("..d[2].." needed).") or ".")) or nil
 return nil,hint
end

-- Local zone first. Compare community attempts only within a material
-- and keep node coverage separate from drop likelihood.
function ns:QuickLocations(item)
 local list={}
 if not ready() then return list end
 local here=origin()
 if item.node then
  for m,flat in pairs(self.foreverNodes[item.node] or {}) do
   if #flat>=2 and (not item.via or item.matchZones[m]) then
    list[#list+1]={map=m,nodes={item.node},title=item.node,source="g"..item.node,spots=math.floor(#flat/2)}
   end
  end
 else
  for _,v in ipairs(self:RankFarmSources(item.id,item.kind=="Skin")) do
   if v.rate>0 and (not item.via or item.matchZones[v.map] or item.matchMobs[v.npc]) then
    v.npcs={v.npc};v.title=self:NpcName(v.npc) or ("NPC "..v.npc);v.source="m"..v.npc
    list[#list+1]=v
   end
  end
 end
 table.sort(list,function(a,b)
  if (a.map==here)~=(b.map==here) then return a.map==here end
  if a.score~=b.score then return a.score>b.score end
  if a.samples~=b.samples then return a.samples>b.samples end
  if a.spots~=b.spots then return a.spots>b.spots end
  if a.map~=b.map then return a.map<b.map end
  return a.source<b.source
 end)
 return list
end
local function snapshot()
 local c=ns:FarmProfile().coach
 local r,s=ns.route,ns.farmSession
 return {items=c.items,minutes=c.minutes,mode=c.mode,key=c.key,checkpoint=c.checkpoint,resume=ns.db.farmResume,
  route=r,serial=r and r.lapSerial,idx=r and r.idx,session=s,map=origin(),pack=ns.fieldIndex}
end
local function same(a,b)
 if not a or not b then return false end
 for k,v in pairs(a) do if b[k]~=v then return false end end
 for k,v in pairs(b) do if a[k]~=v then return false end end
 return true
end
local function parse(text,max,min)
 local n=strtrim(text or ""):match("^%d+$")
 n=tonumber(n)
 if n and n>=min and n<=max then return n end
end

function ns:MakeQuickPlan(f,ui,w)
 local btn,box,txt,text=w.btn,w.box,w.txt,w.text
 local function line(p,x,y,width,size,role)
  return ns.Theme.FitLine(p,text(p,x,y,width,size,role),10)
 end
 text(f,23,63,327,20,"title","Quick plan")
 btn(f,458,57,82,32,"Picks",function()ui:go("Picks")end,"ghost")
 btn(f,547,57,128,32,"Saved routes",function()ui:go("Plan","saved")end)
 btn(f,682,57,136,32,"Advanced",function()ui:go("Plan")end)
 local left=box(f,22,105,422,437,"panel")
 local right=box(f,454,105,364,437,"inset")
 text(left,17,17,180,14,"strong","1    Find a farm")
 local find=ns.Theme.SearchBox(left,289,32,"Item, link, mob or zone")
 find:SetPoint("TOPLEFT",16,-46);find:SetMaxLetters(200)
 local search,display,selectRow,reset,submit
 local results,offset,picked,sites,site,raw,preview,pending={},0,nil,{},1
 local cells={}
 btn(left,311,46,95,32,"Search",function()search()end,"primary")
 for i,example in ipairs({{"Linen Cloth",2589},{"Copper Ore",2770},{"Peacebloom",2447}}) do
  local label,id=example[1],example[2]
  btn(left,16+(i-1)*132,88,126,29,label,function()
   find:SetText(ns:ItemName(id) or label);search(tostring(id))
  end,"ghost")
 end
 local count=line(left,17,137,386,12,"label")
 local empty=w.block(left,28,198,366,136,15,"dim")
 empty:SetJustifyH("CENTER")
 for i=1,4 do
  local row={}
  row.b=btn(left,12,160+(i-1)*55,398,51,"",function()selectRow(offset+i)end,"ghost")
  row.name=text(row.b,12,6,370,14,"strong")
  row.sub=text(row.b,12,27,370,12,"dim")
  ns.Theme.FitRow(row.b,true,row.name,row.sub)
  cells[i]=row
 end
 local function turn(delta)
  local nextOffset=offset+delta
  if nextOffset>=0 and nextOffset<#results then offset=nextOffset;selectRow(offset+1) end
 end
 local prev=btn(left,16,390,103,30,"Previous",function()turn(-4)end)
 local pages=text(left,126,397,170,12,"dim","","CENTER")
 local more=btn(left,303,390,103,30,"Next",function()turn(4)end)
 text(right,17,17,208,14,"strong","2    Set your goal")
 local title=line(right,17,44,328,19,"title")
 text(right,17,83,154,12,"label","Quantity")
 text(right,187,83,157,12,"label","Minutes")
 local qty=ns.Theme.Field(right,157,32)
 local mins=ns.Theme.Field(right,157,32)
 qty:SetPoint("TOPLEFT",17,-103);mins:SetPoint("TOPLEFT",187,-103)
 qty:SetMaxLetters(9);mins:SetMaxLetters(5)
 qty:SetText("20");mins:SetText("30")
 w.stripe(right,17,151,330,1,"border",.45)
 text(right,17,168,330,14,"strong","3    Check your route")
 local area=line(right,17,193,330,16,"accent")
 local source=line(right,17,217,330,13,"strong")
 local proof=line(right,17,239,330,12,"dim")
 local switch=btn(right,17,262,144,28,"Another spot",function()
  if #sites>1 then site=site%#sites+1;display() end
 end,"ghost")
 local siteCount=ns.Theme.FitLine(right,text(right,255,270,92,11,"dim","","RIGHT"),10)
 local tools,showTools
 local panel,render,saveBtn,previewText
 local function hideMap()
  if tools then tools:Hide() end
  if panel then panel:Hide() end
  left:Show()
 end
 local favorite=btn(f,355,57,96,32,"My farm",function()
  local fav=ns:FarmProfile().quickFavorite
  if fav then ui:go("Quick",fav) end
 end)
 local function saveFavorite()
  if not ready() or not same(preview,snapshot()) then
   return reset("Farm details changed. Search again before editing favorites.")
  end
  local r,item=sites[site],results[picked]
  local q,m=parse(qty:GetText(),1000000,1),parse(mins:GetText(),180,5)
  if not r or not item or not q or not m then
   return txt(previewText,"Enter a valid quantity and 5 to 180 minutes.")
  end
  local p=ns:FarmProfile()
  local v={id=item.id,kind=item.kind,node=item.node,npc=r.npc,map=r.map,qty=q,minutes=m}
  local ok,msg=ns:ChangeFavorite(v,saveBtn:GetText()=="Remove favorite")
  txt(previewText,msg)
  saveBtn:SetText(ns:FavoriteIndex(v) and "Remove favorite" or "Save favorite")
  favorite:SetShown(p.quickFavorite~=nil)
 end
 local function previewMap()
  hideMap()
  local r=sites[site]
  if not r or not ready() or not same(preview,snapshot()) then return reset("Search again to update the preview.") end
  local points=ns:CoachPoints(r)
  if #points==0 then return reset("No stops available. Search again.") end
  local solver=ns.RouteSolver
  local map,x,y=ns.PlayerMapPos()
  local dist=solver.yardsFn(r.map)
  local stops=solver.cluster(points,dist,ns.MapYards(r.map))
  stops=solver.solve(stops,dist,map==r.map and {x=x,y=y} or nil)
  if not panel then
   panel=box(f,22,105,422,437,"panel")
   text(panel,17,17,380,14,"strong","Route preview")
   render=ns:RunMap(panel,16,49,390,249)
   previewText=w.block(panel,17,314,388,58,13,"dim")
   btn(panel,16,382,170,36,"Back to results",hideMap)
   saveBtn=btn(panel,195,382,211,36,"Save favorite",saveFavorite)
  end
  left:Hide();panel:Show()
  local art=render({mapID=r.map,stops=stops,idx=1})
  txt(previewText,fmt("%d stops   /   %s. Gold marks the suggested start. Your position can change the order.",#stops,art and "Zone map" or "Pins only"))
  local item=results[picked]
  local match=ns:FavoriteIndex({id=item.id,kind=item.kind,node=item.node,npc=r.npc,map=r.map,qty=tonumber(qty:GetText()),minutes=tonumber(mins:GetText())})
  saveBtn:SetText(match and "Remove favorite" or "Save favorite")
 end
 local previewBtn=btn(right,165,262,84,28,"Preview",previewMap)
 local notice=w.block(right,17,302,330,65,13,"text")
 local start=btn(right,17,376,330,43,"Start farm",function()submit()end,"primary")
 if ns.FarmHelp then
  ns:FarmHelp(qty,"Quantity","Set the total you want this session. Loot already collected in a running session counts.")
  ns:FarmHelp(mins,"Minutes","Choose 5 to 180 minutes. The budget starts with your session. You decide when to stop.")
  ns:FarmHelp(previewBtn,"Preview route","Inspect the proposed order and save a favorite without starting a farm.")
  ns:FarmHelp(switch,"Another spot","Cycle through locations. The current zone comes first when mapped.")
  ns:FarmHelp(start,"Start farm","Starts directions and tracks personal loot. If you have a run, review the confirmation before switching.")
 end
 local function clearFocus()find:ClearFocus();qty:ClearFocus();mins:ClearFocus()end
 local function normal()
  pending=nil
  txt(start,ns.farmSession and "Use in current session" or "Start farm")
 end
 local function closeTools()
  if tools then tools:Hide() end
 end
 local function openTools(recent)
  clearFocus();normal();hideMap()
  if not tools then
   tools=box(f,22,105,422,437,"panel")
   local header=text(tools,17,17,375,16,"strong")
   local note=w.block(tools,17,47,388,48,13,"dim")
   local choices,save={},{}
   local history,confirm
   local function use(i)
    if history then
     local q=choices[i].query
     if q then closeTools();left:Show();find:SetText(q);search() end
    else
     local v=choices[i].goal
     if v then
      qty:SetText(tostring(v.qty));mins:SetText(tostring(v.minutes))
      closeTools();left:Show();display()
     end
    end
   end
   local function store(i)
    local q,m=parse(qty:GetText(),1000000,1),parse(mins:GetText(),180,5)
    if not q or not m then return txt(note,"Enter 1 to 1,000,000 items and 5 to 180 minutes on the right.") end
    local slots=ns:FarmProfile().quickGoals
    if slots[i] and (not confirm or confirm.i~=i or confirm.old~=slots[i] or confirm.q~=q or confirm.m~=m or GetTime()>confirm.expires) then
     confirm={i=i,old=slots[i],q=q,m=m,expires=GetTime()+6}
     return txt(note,fmt("Replace slot %d with %d items in %d minutes? Click Save %d again within six seconds.",i,q,m,i))
    end
    slots[i]={qty=q,minutes=m}
    showTools(false);txt(note,"Goal saved. Choose the slot to apply it to any material.")
   end
   for i=1,6 do
    local b=btn(tools,16,98+(i-1)*45,390,38,"",function()use(i)end,"ghost")
    choices[i]={b=b,title=ns.Theme.FitLine(nil,text(b,12,10,355,14,"strong"),10)}
    if i>3 then save[i-3]=btn(tools,310,98+(i-1)*45,96,38,"Save "..(i-3),function()store(i-3)end) end
   end
   btn(tools,16,382,390,36,"Back to search",function()closeTools();left:Show()end)
   local defaults={{qty=10,minutes=15},{qty=20,minutes=30},{qty=40,minutes=60}}
   showTools=function(recentMode)
    history=recentMode;confirm=nil
    txt(header,history and "Recent searches" or "Goal presets")
    txt(note,history and "Choose a recent library or Quick plan search. No run starts automatically." or "Choose a goal, or enter your own quantity and minutes on the right and save them to a character slot.")
    for i,row in ipairs(choices) do
     local slot=i>3 and not history
     row.b:SetWidth(slot and 285 or 390);row.title:SetWidth(slot and 259 or 355)
     if i>3 then save[i-3]:SetShown(slot) end
     row.query=nil;row.goal=nil
     if history then
      local q=ns.LibraryText((ns.db.recentSearches or {})[i])
      row.query=q and q~="" and q or nil
      txt(row.title,row.query or (i==1 and "No recent searches" or ""))
      row.b:SetShown(i==1 or row.query~=nil);row.b:SetEnabled(row.query~=nil)
     else
      local v=defaults[i] or ns:FarmProfile().quickGoals[i-3]
      row.goal=v
      row.b:Show();row.b:SetEnabled(v~=nil)
      local label=slot and "Slot "..(i-3) or ({"Short","Standard","Long"})[i]
      txt(row.title,label.."    /    "..(v and fmt("%d items in %d min",v.qty,v.minutes) or "Empty"))
     end
    end
   end
  end
  left:Hide();tools:Show();showTools(recent)
 end
 btn(left,202,9,94,29,"Recent",function()openTools(true)end,"ghost")
 btn(left,301,9,105,29,"Favorites",function()ui:go("Home",5)end,"ghost")
 btn(right,236,9,110,29,"Presets",function()openTools(false)end,"ghost")

 local function message()
  local item=results[picked]
  if not item then return "Choose a material first. You can change the quantity and time before you start." end
  local problem,hint=rankCheck(item)
  if problem then return problem end
  if ns:FarmProfile().coach.checkpoint then return "A run is saved. Resume it in Farm or manage your targets in Advanced." end
  if ns.farmSession then return "Keeps your current loot and elapsed time. Minutes are measured from the start of this session." end
  if ns.route or ns.db.farmResume then return "This will replace your current route. Saved routes stay in your library." end
  return (hint and hint.." " or "").."Starts the route and loot timer. Follow the tracker, then stop in Farm to review."
 end
 display=function()
  hideMap()
  favorite:SetShown(ns:FarmProfile().quickFavorite~=nil)
  previewBtn:SetShown(sites[site]~=nil)
  normal()
  local item,r=results[picked],sites[site]
  local goal=item and name(item)
  txt(title,goal or "Choose a material")
  txt(area,r and ns.GetMapName(r.map) or "No spot selected")
  txt(source,r and ((item.node and "Gather from " or item.kind=="Skin" and "Skin " or "Loot ")..r.title) or "Your suggested farm will appear here.")
  txt(proof,r and (item.node and fmt("%d mapped sites",r.spots) or fmt("%.1f%% drops in %d attempts",100*r.rate,r.samples)) or "")
  switch:SetShown(#sites>1)
  txt(siteCount,r and ((r.map==origin() and "Here" or "Travel needed").."   /   "..site.." of "..#sites) or "")
  txt(notice,item and not r and "No usable location. Try another material." or message())
  start:SetEnabled(r~=nil and not rankCheck(item) and not ns:FarmProfile().coach.checkpoint)
 end
 selectRow=function(index)
  local item=results[index]
  picked=index;site=1;sites=item and ns:QuickLocations(item) or {}
  preview=item and snapshot()
  for i,row in ipairs(cells) do
   local v=results[offset+i]
   row.b:SetShown(v~=nil)
   if v then
    txt(row.name,name(v))
    txt(row.sub,method(v)..(v.via and "   /   "..v.via or v.node and "   /   "..v.node or ""))
    row.b:SetSelected(picked==offset+i)
   end
  end
  local paging=#results>4
  prev:SetShown(paging);more:SetShown(paging)
  prev:SetEnabled(offset>0);more:SetEnabled(offset+4<#results)
  txt(pages,paging and fmt("Page %d of %d",offset/4+1,math.ceil(#results/4)) or "")
  empty:SetShown(#results==0)
  txt(count,#results>0 and (#results==1 and "1 match" or #results.." matches") or "Try an example")
  display()
 end
 reset=function(hint)
  raw=nil;results={};offset=0
  txt(empty,hint or "Search for a material, creature or zone. Try an example above. Choose a preset or enter your goal before starting.")
  selectRow(nil)
 end
 search=function(query)
  clearFocus()
  local list,hint=ns:QuickMaterials(query or find:GetText(),not query)
  if #list==0 then return reset(hint) end
  if not query and ns.RememberSearch then
   local q=ns.LibraryText(find:GetText())
   if q and q~="" then ns.RememberSearch(q) end
  end
  results,offset,raw=list,0,find:GetText()
  selectRow(1)
 end
 local function fail(s)normal();txt(notice,s)end
 submit=function()
  clearFocus()
  local item,r=results[picked],sites[site]
  if not item or not r or raw~=find:GetText() then return reset("Search again to check the new material.") end
  local q=parse(qty:GetText(),1000000,1)
  local m=parse(mins:GetText(),180,5)
  if not q then return fail("Choose a whole quantity from 1 to 1,000,000.") end
  if not m then return fail("Choose a whole number of minutes from 5 to 180.") end
  if not ready() then return reset("Check bundled data and the Data addon, then search again.") end
  if not same(preview,snapshot()) then return reset("Your zone, targets or route changed. Search again to review the new route.") end
  if ns.lapClock or ns.routeEditing or (InCombatLockdown and InCombatLockdown()) then
   return fail("Finish your timed lap, route edit or combat first.")
  end
  if preview.checkpoint then return fail("Resume your saved run in Farm first.") end
  local problem=rankCheck(item)
  if problem then return fail(problem) end
  local s=ns.farmSession
  if s and ns.CoachElapsed(s)>=m*60 then return fail("Your session has already run that long. Choose more minutes or stop it in Farm.") end
  if s and ns.CoachHave(s,item.id)>=q then return fail("Your session already meets this goal. Increase the quantity or review the run.") end
  if preview.route or preview.resume or preview.key or s then
   if not pending or pending.q~=q or pending.m~=m or pending.row~=r or GetTime()>pending.untilTime then
    pending={q=q,m=m,row=r,untilTime=GetTime()+8}
    txt(start,"Confirm change")
    return txt(notice,"Replace the current targets and route? "..(s and "Session loot and time stay." or "A new loot timer starts.").." Confirm within 8 seconds.")
   end
  end
  normal()
  local points=ns:CoachPoints(r)
  if #points==0 then return fail("No usable stops. Search again.") end
  for _,p in ipairs(points) do
   if not ns.ValidCoordinate(p.x) or not ns.ValidCoordinate(p.y) then return fail("Invalid route positions. Run /fgs check.") end
  end
  local ok,msg=ns:CoachPlan(item.id.."x"..q,m,item.kind)
  if not ok then return fail(msg) end
  ok,msg=ns:StartCoachSource(r,points)
  if not ok then
   local c=ns:FarmProfile().coach
   c.items,c.key,c.minutes,c.mode=preview.items,preview.key,preview.minutes,preview.mode
   return fail(msg)
  end
  if not s then ns:FarmCommand("start") else ns:RefreshFarmTracker() end
  ui:go("Farm","Follow the tracker to "..r.title..". Stop the session in Farm to review your loot.")
 end
 find:SetScript("OnEnterPressed",function()search()end)
 find:HookScript("OnTextChanged",function()if raw and raw~=find:GetText() then reset("Choose Search to find this material.") end end)
 for _,field in ipairs({qty,mins}) do
  field:SetScript("OnEnterPressed",clearFocus)
  field:HookScript("OnTextChanged",function()if panel and panel:IsShown() then hideMap() end;if pending then normal();txt(notice,message()) end end)
 end
 return {
  open=function(arg)
   closeTools()
   if type(arg)=="table" and arg.presets then
    if not raw or not same(preview,snapshot()) then reset() end
    return openTools(false)
   end
   if type(arg)=="table" and ns.ValidID(arg.id) then
    find:SetText(ns:ItemName(arg.id) or tostring(arg.id))
    search(tostring(arg.id))
    for i,item in ipairs(results) do
     if item.id==arg.id and item.kind==arg.kind and item.node==arg.node then
      offset=math.floor((i-1)/4)*4;selectRow(i)
      for j,r in ipairs(sites) do
       if r.map==arg.map and r.npc==arg.npc then
        if arg.repeatRun or arg.practice or ns:FavoriteIndex(arg) then qty:SetText(tostring(arg.qty));mins:SetText(tostring(arg.minutes)) end
        site=j;display();return
       end
      end
      return reset("This location has no mapped route. Search to see other locations.")
     end
    end
    return reset("This material is unavailable. Check your data settings.")
   elseif type(arg)=="string" and arg~="" then find:SetText(arg);search()
   elseif raw and same(preview,snapshot()) then display()
   else reset() end
  end,
  clear=function()clearFocus();normal();closeTools()end,
  wheel=function(d)if left:IsShown() then turn(d>0 and -4 or 4) end end,
  tick=function()if pending and GetTime()>pending.untilTime then fail("Confirmation expired. Check your choices and try again.") end end
 }
end
