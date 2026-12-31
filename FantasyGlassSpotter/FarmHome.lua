-- Home is built on first use. Only an explicit category selection queries data.
local _,ns=...
local fmt=string.format
function ns:FarmHelp(button,title,body)
 button:HookScript("OnEnter",function(b)
  local tip=GameTooltip
  if not tip or not tip.SetOwner or not tip.AddLine or not tip.Show then return end
  tip:SetOwner(b,"ANCHOR_TOP")
  tip:AddLine(title,1,1,1,true)
  tip:AddLine(type(body)=="function" and body() or body,.75,.9,.85,true)
  tip:Show()
 end)
 local function clear(b)
  if GameTooltip and GameTooltip.IsOwned and GameTooltip:IsOwned(b) and GameTooltip.Hide then GameTooltip:Hide() end
 end
 button:HookScript("OnLeave",clear);button:HookScript("OnHide",clear)
 return button
end

function ns:FarmLanding()
 local c=self:FarmProfile().coach
 if self.farmSession or self.route or self.db.farmResume or c.checkpoint or c.key then return "Farm" end
 return "Home"
end

local categories={
 {"Herbs","herb","Gathering","Pick a herb to preview its locations. Known profession ranks filter out plants above your skill.","INV_Misc_Flower_02"},
 {"Ore","ore","Gathering","Pick a vein to plan a mining loop. Site counts measure map coverage. Nodes may already be picked.","INV_Ore_Copper_01"},
 {"Creatures and leather","loot","Creature drops","Select a drop, or switch to Skinning. The rates use community observations from at least 20 attempts.","INV_Misc_Pelt_Wolf_01"},
 {"Gold","gold","Estimated returns","Whole runs include other loot and subtract trip costs. Only fully priced, single-target runs of at least one minute qualify.","INV_Misc_Coin_01"},
 {"My favorite farms","favorite","My favorite farms","Save up to 16 farms from Preview. Each keeps its location, quantity and time. My farm opens the first entry.","INV_Misc_Note_01"}
}
local function selection(item,site)
 return {id=item.id,kind=item.kind,node=item.node,map=site.map,npc=site.npc}
end
function ns:MakeFarmHome(f,ui,w)
 local box,text,txt,btn,block=w.box,w.text,w.txt,w.btn,w.block
 local function line(parent,x,y,width,size,role)
  return ns.Theme.FitLine(parent,text(parent,x,y,width,size,role),10)
 end
 local function go(key,arg)return function()ui:go(key,arg)end end
 local main=box(f,0,0,840,562)
 text(main,22,65,515,23,"title","What would you like to farm?")
 btn(main,540,58,131,35,"Quick plan",go("Quick"))
 local tour=btn(main,679,58,139,35,"Show me how",go("Home","tour"),"primary")
 ns:FarmHelp(tour,"Practice a farm","Choose a material and preview a route. Practice leaves your current session and saved routes untouched.")
 local menu=box(main,22,112,267,428,"panel")
 local pane=box(main,301,112,517,428,"inset")
 local tabs,rows={},{}
 local cat,kind,list,offset,localOnly,refresh,paint
 text(menu,17,17,230,12,"label","Farm by goal")
 for i,c in ipairs(categories) do
  local b=btn(menu,12,46+(i-1)*61,243,53,"",function()refresh(i)end,"ghost")
  local icon=b:CreateTexture(nil,"ARTWORK")
  icon:SetSize(30,30);icon:SetPoint("LEFT",11,0);icon:SetTexture("Interface\\Icons\\"..c[5])
  text(b,53,17,185,14,"strong",c[1])
  ns:FarmHelp(b,c[1],c[4]);tabs[i]=b
 end
 btn(menu,13,370,241,38,"Open dashboard",go("Farm"))
 local heading=line(pane,18,18,325,18,"strong")
 local help=block(pane,18,57,480,55,13,"dim")
 local idle=box(pane,16,122,485,285)
 local advice={
  {"Farm near me","near","Current zone. Sorted by distance to recorded sites when available. One choice per node or creature. Select a row to plan."},
  {"For you","personal","Your favorite, frequent goals, profession ranks and current zone guide these picks. Hover over a row to see why."},
  {"Repeat a run","repeat","Newest single-item runs first. Open a draft, check the source and choose Start farm. Older runs use an estimated time budget."}
 }
 for j,v in ipairs(advice) do
  local b=btn(idle,8,5+(j-1)*54,221,44,v[1],function()refresh(j+5)end,j==1 and "primary" or "ghost")
  ns:FarmHelp(b,v[1],v[3])
  block(idle,242,9+(j-1)*54,232,42,13,"dim",({"Explore this zone","Use my skills and history","Reopen a previous goal"})[j])
 end
 local resume=btn(idle,8,170,464,40,"Continue farming",go("Farm"))
 local overview=btn(pane,364,12,135,32,"All choices",function()refresh(nil)end)
 btn(idle,8,229,221,38,"Practice a run",go("Home","tour"),"primary")
 btn(idle,241,229,231,38,"View settings",go("Settings","Basics"))
 local noResults=block(pane,25,157,460,116,15,"dim")
 local zone=btn(pane,364,12,135,32,"",function()localOnly=not localOnly;refresh(cat,true)end)
 local method=btn(pane,16,375,128,35,"Skinning",function()kind=kind=="skin" and "loot" or "skin";refresh(cat,true)end)
 local saved=btn(pane,16,375,136,35,"Saved routes",go("Plan","saved"))
 local review=btn(pane,16,375,136,35,"Review runs",go("Summary"))
 local search=btn(pane,25,279,208,36,"Search by name",go("Quick"))
 local removing,confirm
 local manage=btn(pane,364,12,135,32,"Remove",function()
  removing=not removing;confirm=nil;refresh(5,true)
 end)
 local editing,editor,openEditor
 local function closeEdit()
  editing=nil
  if editor then editor:Hide() end
  pane:Show()
 end
 local editButton
 editButton=btn(pane,235,12,120,32,"Organize",function()
  local on=not editing
  refresh(5,true)
  if on then
   editing=true
   txt(help,"Choose a favorite to rename it, change its position or make it your My farm shortcut.")
   txt(editButton,"Cancel")
   manage:Hide()
  end
 end)
 local function organize(v)
  if not editor then
   local chosen,position
   editor=box(main,301,112,517,428,"inset")
   text(editor,18,18,470,18,"strong","Edit favorite")
   local item=line(editor,18,55,477,15,"accent")
   local detail=line(editor,18,80,477,13,"dim")
   text(editor,18,120,475,13,"label","Display name   /   Leave blank to use the item name")
   local field=ns.Theme.Field(editor,478,35)
   field:SetPoint("TOPLEFT",18,-143);field:SetMaxLetters(40)
   editor:SetScript("OnHide",function()field:ClearFocus()end)
   local order=text(editor,18,202,477,14,"strong")
   local note=block(editor,18,291,478,60,13,"dim")
   local up,down,top
   local function move(i)
    local n=#ns:FarmProfile().quickFarms
    position=math.max(1,math.min(i,n))
    txt(order,fmt("Position %d of %d",position,n))
    up:SetEnabled(position>1);down:SetEnabled(position<n);top:SetEnabled(position>1)
    txt(note,position==1 and "My farm will open this favorite. Saving a new farm also puts it first." or "Changes apply when you save. Your active route and session stay unchanged.")
   end
   up=btn(editor,18,231,127,36,"Move up",function()move(position-1)end)
   down=btn(editor,151,231,136,36,"Move down",function()move(position+1)end)
   top=btn(editor,293,231,203,36,"Make first",function()move(1)end)
   local function back(i)
    refresh(5)
    offset=math.floor(((i or 1)-1)/4)*4
    paint()
   end
   local function save()
    local ok,msg=ns:EditFavorite(chosen,field:GetText(),position)
    if not ok then return txt(note,msg) end
    back(position)
   end
   local function cancel()back(ns:FavoriteIndex(chosen))end
   btn(editor,18,365,170,39,"Cancel",cancel)
   btn(editor,195,365,301,39,"Save changes",save,"primary")
   field:SetScript("OnEnterPressed",save)
   field:SetScript("OnEscapePressed",cancel)
   openEditor=function(row)
    chosen=row.fav
    txt(item,(ns:ItemName(chosen.id) or chosen.node or "Item "..chosen.id).."   /   "..row.stat)
    txt(detail,row.note)
    field:SetText(chosen.label or "")
    move(ns:FavoriteIndex(chosen))
    pane:Hide();editor:Show()
   end
  end
  openEditor(v)
 end

 local function choose(v)
  if not v then return end
  if v.run then
   local draft=ns:RepeatDraft(v.run)
   if not draft then return txt(help,"This goal is unavailable. Open Review or search for another material in Quick plan.") end
   return ui:go("Quick",draft)
  end
  if cat==6 and (ns.PlayerMapPos() or ns.CurrentMap())~=v.map then return refresh(6) end
  if v.fav then
   if not ns:FavoriteIndex(v.fav) then return refresh(5) end
   if cat==5 and editing then return organize(v) end
   if cat==5 and removing then
    if confirm and confirm.fav==v.fav and GetTime()<confirm.expires then
     ns:ChangeFavorite(v.fav,true)
     return refresh(5)
    end
    confirm={fav=v.fav,expires=GetTime()+6}
    return txt(help,"Click the same farm again within six seconds to remove it, or choose Cancel.")
   end
   return ui:go("Quick",v.fav)
  end
  if v.mode then
   return ui:go("Quick",{id=v.id,kind=v.mode,node=v.mode=="Gather" and v.title or nil,map=v.map,npc=v.npc})
  end
  -- An archived starting zone alone cannot identify the source of a drop.
  return ui:go("Quick",tostring(v.id))
 end
 for i=1,4 do
  local b=btn(pane,12,113+(i-1)*63,493,58,"",function()choose(list[offset+i])end,"ghost")
  ns:FarmHelp(b,"Why this farm?",function()
   local v=list[offset+i]
   return v and (v.note or v.sub) or "Choose a farm to see its route."
  end)
  local title=text(b,12,7,318,15,"strong")
  local sub=text(b,12,31,464,12,"dim")
  local stat=text(b,338,9,139,13,"accent","","RIGHT")
  ns.Theme.FitRow(b,true,title,sub,stat)
  rows[i]={b=b,title=title,sub=sub,stat=stat}
 end
 local function turn(delta)
  if offset+delta>=0 and offset+delta<#list then offset=offset+delta;paint() end
 end
 local prev=btn(pane,186,375,93,35,"Previous",function()turn(-4)end)
 local nextPage=btn(pane,405,375,93,35,"Next",function()turn(4)end)
 local pages=text(pane,283,384,118,12,"dim","","CENTER")
 paint=function()
  for i,row in ipairs(rows) do
   local v=list[offset+i]
   row.b:SetShown(v~=nil)
   if v then txt(row.title,v.title);txt(row.sub,v.sub);txt(row.stat,v.stat) end
  end
  prev:SetShown(#list>4);nextPage:SetShown(#list>4)
  prev:SetEnabled(offset>0);nextPage:SetEnabled(offset+4<#list)
  txt(pages,#list>4 and fmt("%d / %d",offset/4+1,math.ceil(#list/4)) or "")
 end
 refresh=function(i,keep)
  closeEdit()
  cat=i;offset=keep and i==5 and offset or 0;list={}
  heading:SetWidth(i==5 and 207 or 325)
  txt(editButton,"Organize")
  if not keep or i~=5 then removing=nil;confirm=nil end
  editButton:SetShown(i==5 and not removing and #ns:FarmProfile().quickFarms>0)
  manage:SetShown(i==5 and #ns:FarmProfile().quickFarms>0)
  txt(manage,removing and "Cancel" or "Remove")
  local extra=i and advice[i-5]
  local c=extra or categories[i]
  overview:SetShown(extra~=nil)
  resume:SetShown(not c and ns:FarmLanding()=="Farm")
  if not keep then kind=c and c[2];localOnly=false end
  for j,b in ipairs(tabs) do b:SetSelected(j==i) end
  idle:SetShown(not c);zone:SetShown(c~=nil and i<5)
  saved:SetShown(i==5);review:SetShown(i==4 or i==8);method:SetShown(i==3)
  txt(method,kind=="skin" and "Show drops" or "Skinning")
  txt(zone,localOnly and "All zones" or "Only this zone")
  txt(heading,extra and extra[1] or c and (kind=="skin" and "Skinning" or c[3]) or "Ready to farm")
  txt(help,extra and extra[3] or c and c[4] or "Pick a category on the left or try a suggestion below. Know the item? Use Quick plan to search by name.")
  local reason
  if extra then
   if ns.FarmAdvice then list,reason=ns:FarmAdvice(kind) else reason="Missing farming assistance. Run /fgs check." end
  elseif i==5 then
   if removing then txt(help,"Select the farm to remove. Your saved routes and active session will stay unchanged.") end
   for _,v in ipairs(ns:FarmProfile().quickFarms) do
    local source=v.node or ns:NpcName(v.npc) or ("NPC "..v.npc)
    local where=ns.GetMapName(v.map).."   /   "..v.kind.."   /   "..source
    local item=ns:ItemName(v.id) or v.node or ("Item "..v.id)
    list[#list+1]={fav=v,title=v.label or item,sub=(v.label and item.."   /   " or "")..where,note=where,stat=fmt("%d in %d min",v.qty,v.minutes)}
   end
   reason="No favorite yet. Choose a material, then Preview and Save favorite. Your saved routes are available below."
  elseif i==4 then
   list=ns:FarmReturnRanks(localOnly)
   reason="No qualifying runs here. Complete a timed farm with one target and prices for every drop. Open Review to check missing prices."
  elseif c then
   local hint
   list,hint=ns:FarmPicks(kind,localOnly)
   reason=not ns.db.settings.bundled and "Bundled data is off. Enable it to use recommendations, or open your saved routes." or
    localOnly and "No matching farms here. Choose All zones to widen your search." or
    "No suitable farms found. Check your profession rank and run /fgs check."
  end
  local empty=c~=nil and #list==0
  noResults:SetShown(empty);search:SetShown(empty and ns.db.settings.bundled==true)
  txt(noResults,reason or "")
  if empty and not ns.db.settings.bundled and i~=4 and i~=8 then saved:Show();method:Hide() end
  paint()
 end
 local practice
 return {open=function(arg)
   main:SetShown(arg~="tour")
   if arg=="tour" then
    if not practice then practice=ns:PracticeFarm(f,ui,w) end
    practice.open()
   else
    if practice then practice.hide() end
    refresh(type(arg)=="number" and (arg==5 or advice[arg-5]) and arg or nil)
   end
  end,
  hide=function()closeEdit();if practice then practice.hide() end;list={} end,
  wheel=function(d)if main:IsShown() and pane:IsShown() then turn(d>0 and -4 or 4) end end}
end

function ns:PracticeFarm(parent,ui,w)
 local box,text,txt,btn,block=w.box,w.text,w.txt,w.btn,w.block
 local f=box(parent,0,0,840,562)
 text(f,22,63,510,21,"title","Practice your first farm")
 btn(f,667,57,151,35,"Exit tutorial",function()ui:go("Home")end)
 local left=box(f,22,112,302,427,"inset")
 local right=box(f,336,112,482,427,"panel")
 text(left,18,18,258,12,"accent","Practice only")
 local steps={}
 for i,t in ipairs({"Pick an item","Set your goal","Read the route","Finish a run"}) do
  steps[i]=text(left,18,44+(i-1)*40,268,15,"strong")
  steps[i].caption=t
 end
 local guide=block(left,18,222,261,130,14,"dim")
 local title=text(right,18,19,444,18,"strong")
 local note=block(right,18,58,444,72,14,"dim")
 local hint=block(right,18,309,445,51,12,"accent")
 local page,item,r,show,render,passed
 local choices={}
 local qty=ns.Theme.Field(right,188,36)
 local mins=ns.Theme.Field(right,188,36)
 qty:SetPoint("TOPLEFT",20,-176);mins:SetPoint("TOPLEFT",258,-176)
 local ql=text(right,20,148,185,13,"label","Quantity")
 local ml=text(right,258,148,185,13,"label","Minutes")
 local function blur()qty:ClearFocus();mins:ClearFocus()end
 local function pick(id,kind)
  local matches,msg=ns:QuickMaterials(tostring(id))
  for _,v in ipairs(matches) do
   if v.kind==kind then
    local place=ns:QuickLocations(v)[1]
    if place then item,r=v,place;return show(2) end
   end
  end
  txt(hint,msg or "No matching route. Try another example or check your Data addon.")
 end
 for i,v in ipairs({{"Linen Cloth",2589,"Loot"},{"Copper Ore",2770,"Gather"},{"Peacebloom",2447,"Gather"}}) do
  choices[i]=btn(right,20,124+(i-1)*57,441,46,v[1],function()pick(v[2],v[3])end)
 end
 local back=btn(left,18,365,266,42,"Back",function()show(page-1)end)
 local wrong=btn(right,20,148,441,40,"Stop route",function()
  txt(hint,"Stopping the route only removes directions. Try the option that ends loot tracking.")
 end)
 local correct=btn(right,20,203,441,40,"Stop session",function()
  passed=true;txt(hint,"Correct. Stop session opens Review. Nothing in your game has changed.")
  show(4)
 end)
 local nextStep=btn(right,18,366,444,42,"",function()
  if page==2 then
   for _,v in ipairs({{qty,1,1000000},{mins,5,180}}) do
    local s=strtrim(v[1]:GetText())
    if not s:match("^%d+$") or tonumber(s)<v[2] or tonumber(s)>v[3] then return txt(hint,"Enter a whole quantity from 1 to 1,000,000 and 5 to 180 minutes.") end
   end
   show(3)
  elseif page==3 then show(4)
  elseif page==4 and passed then
   local target=selection(item,r)
   target.practice=true;target.qty=tonumber(qty:GetText());target.minutes=tonumber(mins:GetText())
   ui:go("Quick",target)
  end
 end,"primary")
 show=function(i)
  blur();page=i
  for j,t in ipairs(steps) do txt(t,(i==j and ">  " or j<i and "Done   " or "    ")..j.."   "..t.caption) end
  for _,b in ipairs(choices) do b:SetShown(i==1) end
  for _,b in ipairs({qty,mins,ql,ml}) do b:SetShown(i==2) end
  if render then render(nil) end
  back:SetShown(i>1);wrong:SetShown(i==4 and not passed);correct:SetShown(i==4 and not passed)
  nextStep:SetShown(i==2 or i==3 or i==4 and passed)
  txt(hint,"")
  if i==1 then
   txt(title,"What would you like to collect?")
   txt(note,"Choose an example. Spotter will find a real location from the installed community data.")
   txt(guide,"You can leave at any time. Practice never starts a timer, changes a waypoint or replaces your current route.")
  elseif i==2 then
   txt(title,ns:ItemName(item.id) or item.name)
   txt(note,"Try 10 items in 15 minutes, or use your own numbers.")
   txt(guide,"Quantity is how many items you want to collect. Minutes is your time budget. Neither number guarantees a result.")
   txt(nextStep,"Preview route")
  elseif i==3 then
   txt(title,ns.GetMapName(r.map))
   txt(note,r.title.."   /   Gold marks the first stop.")
   local pts=ns:CoachPoints(r)
   local solver=ns.RouteSolver
   local dist=solver.yardsFn(r.map)
   local map,x,y=ns.PlayerMapPos()
   local stops=solver.solve(solver.cluster(pts,dist,ns.MapYards(r.map)),dist,map==r.map and {x=x,y=y} or nil)
   render=render or ns:RunMap(right,18,106,445,195)
   local art=render({mapID=r.map,stops=stops,idx=1})
   txt(hint,fmt("%d stops   /   %s",#stops,art and "Zone map" or "Pins only"))
   txt(guide,"Follow the tracker to each stop. Use Next to skip a location or Pause to hold the route. Another spot in Quick plan offers alternatives.")
   txt(nextStep,"Try the last step")
  else
   txt(title,passed and "Ready for your own farm" or "How do you finish and review loot?")
   txt(note,passed and "Open this example as a draft in Quick plan. Check the goal and location before choosing Start farm." or "Choose the control that ends loot tracking and opens Review.")
   txt(guide,"A route gives directions. A session counts loot and time. You can use them independently.")
   if passed then txt(hint,"Correct. Your current route and session are unchanged.") end
   txt(nextStep,"Open practice draft")
  end
 end
 return {open=function()passed=false;qty:SetText("10");mins:SetText("15");f:Show();show(1)end,hide=function()blur();f:Hide()end}
end
