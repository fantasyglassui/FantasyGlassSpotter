-- Group farming shares the dashboard's layout, typography and clock.
-- Construct each page once, only when the player actually visits it.
local _,ns=...
local fmt=string.format
local function zone(m)return m and (ns.GetMapName(m) or "Map "..m) or "Unknown zone" end
local function coords(p)return fmt("%.1f, %.1f",p.x*100,p.y*100) end
local function elapsed(t)return ns.FormatDuration(ns.Now()-t).." ago" end
local function enable(b,on)b:SetEnabled(not not on)end
local function label(b,s)if b:GetText()~=s then b:SetText(s) end end
local function group()
 local ch=ns.Share.GroupChannel()
 return ch=="RAID" and "Raid" or ch=="PARTY" and "Party" or "Solo"
end
local function reports(f,ui,w)
 local box,btn,text,block,txt=w.box,w.btn,w.text,w.block,w.txt
 local list=box(f,22,123,460,420,"panel")
 local pane=box(f,493,123,325,420,"panel")
 local rows,view,idx,page={}, "All",1,1
 local stamp,home,expires,spawn,pending,msg,untilT
 local buttons,pool={},{}
 local load,paint,step,action,pin,clock
 local note=text(list,15,55,430,12,"dim")
 local empty=block(list,30,145,400,115,15,"dim");empty:SetJustifyH("CENTER")
 local count=text(list,15,380,221,12,"dim")
 local back=btn(list,270,372,80,31,"Prev",function()step(-1)end)
 local more=btn(list,357,372,88,31,"Next",function()step(1)end)
 for i,key in ipairs({"All","Party","Here","Camps"}) do
  local k=key
  buttons[k]=btn(list,13+(i-1)*110,12,103,31,k=="Party" and "Group only" or k,function()
   view=k;load()
  end)
 end
 for i=1,6 do
  local slot=i
  local b=btn(list,10,77+(i-1)*47,440,44,"",function()
   if pending then return end
   idx=(page-1)*6+slot;msg=nil;paint()
  end,"ghost")
  pool[i]={b=b,name=text(b,13,5,274,14,"medium"),sub=text(b,13,25,326,11,"dim"),
   kind=text(b,299,6,128,12,"accent","","RIGHT"),age=text(b,344,25,83,11,"dim","","RIGHT")}
  pool[i].line=w.stripe(b,0,5,3,34,"money",1)
  ns.Theme.FitRow(b,false,pool[i].name,pool[i].sub,pool[i].kind)
 end
 local title=ns.Theme.FitLine(pane,text(pane,15,14,295,17,"strong"),12)
 local detail=ns.Theme.FitLine(pane,text(pane,15,40,295,12,"accent"),10)
 local map=ns:FarmPreview(pane,33,65)
 local hero=box(pane,15,65,295,169,"inset")
 local icon=ns.Theme.Icon(hero,"share",32,"accent");icon:SetPoint("TOP",0,-21)
 local help=block(hero,17,67,261,92,14,"medium");help:SetJustifyH("CENTER")
 local info=text(pane,15,247,295,13,"medium")
 local status=block(pane,15,270,295,54,12,"dim")
 local one=btn(pane,14,329,145,33,"Waypoint",function()action(true)end,"primary")
 local two=btn(pane,166,329,145,33,"Mob details",function()action(false)end)
 local meet=btn(pane,14,369,145,33,"Meet here",function()pin(false)end)
 local stop=btn(pane,166,369,145,33,"Share stop",function()pin(true)end)
 local function message(s)
  msg,untilT=s,GetTime()+6
 end
 clock=function()
  if msg and GetTime()>=untilT then msg=nil end
  for i,v in ipairs(pool) do
   local r=rows[(page-1)*6+i]
   if r and r.t then txt(v.age,elapsed(r.t)) end
  end
  local r=rows[idx]
  if pending then
   local seconds=math.ceil(pending.expires-GetTime())
   enable(one,seconds>0)
   txt(status,seconds>0 and ("Send this point to "..pending.ch.." members using Spotter? Confirm within "..seconds.."s.") or
    "Preview expired. Cancel to select a new point.")
   return
  end
  local s=ns.db.settings
  local state=not s.acceptShared and "Receiving is off. Change it in Sharing." or
   not s.shareParty and "Party sharing is off. Guild settings are separate." or
   not ns.Share.GroupChannel() and "Join a party or raid to send a meeting point." or
   "Meeting points and stops go only to your group."
  txt(status,msg or (r and r.t and ("Reported "..elapsed(r.t)..". Check the location in game.") or state))
  enable(stop,ns.route and ns.route.stops[ns.route.idx])
 end
 paint=function()
  local r=rows[idx]
  for k,b in pairs(buttons) do b:SetSelected(view==k) end
  local camps=view=="Camps"
  txt(note,camps and "Watched mobs and active camps. Camping adds a watch." or
   "Recent reports   /   15 minutes   /   Session only")
  txt(empty,#rows>0 and "" or camps and "Watch a rare to coordinate a camp with your group." or
   view=="Here" and "No recent reports in your zone." or "No recent reports. Check Sharing or send your group a meeting point.")
  txt(count,fmt("%d entries    /    Page %d of %d",#rows,page,math.max(1,math.ceil(#rows/6))))
  enable(back,not pending and page>1);enable(more,not pending and page*6<#rows)
  for i,v in ipairs(pool) do
   local index=(page-1)*6+i
   local rec=rows[index]
   v.b:SetShown(rec~=nil)
   if rec then
    v.b:SetSelected(index==idx);v.line:SetShown(index==idx)
    txt(v.name,ns:GroupRowName(rec))
    txt(v.sub,rec.channel and (rec.who.."   /   "..rec.channel.."   /   "..zone(rec.map)) or rec.who)
    txt(v.kind,camps and (rec.active and "Camping" or "Watched") or rec.kind)
    txt(v.age,"")
   end
  end
  local m=pending and pending.m or r and r.map
  local p=pending or r
  hero:SetShown(not m)
  if m then map(m,{p}) else map(nil) end
  if not m then
   txt(help,r and ("Camping here\n"..r.who) or "Select a report to check its origin, age and map position.")
  end
  meet:SetShown(not pending);stop:SetShown(not pending)
  if pending then
   txt(title,pending.stop and "Share current stop" or "Share my position")
   txt(detail,"Preview   /   "..pending.ch)
   txt(info,zone(m).."   /   "..coords(p))
   label(one,"Send pin");label(two,"Cancel");enable(two,true)
  else
   txt(title,r and ns:GroupRowName(r) or "Group coordination")
   txt(detail,r and (r.channel and (r.who.."   /   "..r.channel) or "Camp assignments") or "Party and raid waypoints")
   txt(info,m and (zone(m).."   /   "..coords(p)) or r and ("NPC "..r.npc) or "Check your sharing preferences")
   label(one,camps and r and (ns:IsCamping(r.npc) and "Stop camping" or "Camp") or "Waypoint")
   label(two,r and r.npc and "Mob details" or "Rare farming")
   enable(one,r);enable(two,true)
  end
  clock()
 end
 load=function(keep)
  local old=keep and rows[idx]
  pending=nil
  stamp,home,spawn=ns.groupRevision,ns.PlayerMapPos(),ns.spawnRevision
  rows,expires=ns:GroupRows(view);idx=1
  if old then
   for i,r in ipairs(rows) do
    if old==r or (r.kind=="Camp" and old.npc==r.npc) then idx=i;break end
   end
  end
  page=math.ceil(idx/6);paint()
 end
 step=function(d)
  if pending or d==0 or page+d<1 or (page+d-1)*6>=#rows then return end
  page=page+d;idx=(page-1)*6+1;msg=nil;paint()
 end
 pin=function(route)
  local q,err=ns:PrepareGroupPin(route)
  if not q then message(err);return clock() end
  pending=q;msg=nil;paint()
 end
 action=function(first)
  if pending then
   if first then local _,why=ns:SendGroupPin(pending);message(why) end
   return load(true)
  end
  local r=rows[idx]
  if r and not ns:GroupRowValid(r) then message("Report changed. Check the current list.");return load() end
  if not first then
   ns.libraryReturn="Group"
   if r and r.npc then return ns:OpenSpawnBook("nearby",r.npc,r.map) end
   return ns:OpenSpawnBook("rares")
  end
  if not r then return end
  if r.kind=="Camp" then ns:ToggleCamp(r.npc);return load(true) end
  local ok=ns:WaypointAt(r.map,r.x,r.y,ns:GroupRowName(r))
  message(ok==false and "Waypoint unavailable." or "Waypoint requested for the selected report.")
  clock()
 end
 return {open=function()msg=nil;load()end,
  hide=function()pending=nil;map(nil);rows={} end,
  wheel=function(d)step(d>0 and -1 or 1)end,
  tick=function()
   if not pending and (stamp~=ns.groupRevision or expires and ns.Now()>=expires or
    view=="Camps" and spawn~=ns.spawnRevision or view=="Here" and home~=ns.PlayerMapPos()) then return load(true) end
   clock()
  end}
end
local function routes(f,ui,w)
 local box,btn,text,block,txt=w.box,w.btn,w.text,w.block,w.txt
 local tools=box(f,22,123,351,420,"panel")
 local pane=box(f,384,123,434,420,"panel")
 local title=text(pane,16,16,402,17,"strong")
 local sub=text(pane,16,41,402,12,"accent")
 local render=ns:RunMap(pane,16,68,402,210)
 local hint=block(pane,18,292,398,59,13,"medium")
 local blank=block(pane,50,147,334,102,15,"dim","Paste a route code to inspect the circuit before replacing your route.")
 blank:SetJustifyH("CENTER")
 local draft,notice,untilT,serial,open=nil,nil,0,0,false
 local paint,request
 text(tools,17,16,317,11,"label","YOUR ROUTE")
 local active=text(tools,17,39,317,16,"strong")
 local progress=text(tools,17,65,317,12,"accent")
 local copy=btn(tools,16,94,153,33,"Copy route",function()ns:ShareRoute()end)
 btn(tools,177,94,157,33,"Saved routes",function()ui:tool("Routes")end)
 w.stripe(tools,16,149,318,1,"border",.4)
 text(tools,17,169,317,11,"label","ROUTE EXCHANGE")
 block(tools,17,194,317,92,13,"medium","Copy a code to share manually. It includes the route label, zone, node names and stop order. Check the label before sending it to a friend.")
 btn(tools,16,283,318,36,"Paste route code",function()request()end,"primary")
 local message=block(tools,17,339,317,67,12,"dim")
 local confirm=btn(pane,16,365,198,36,"Load route",function()
  local ok,why=ns:UseGroupRoute(draft)
  draft=nil
  if ok then return ui:go("Farm") end
  notice,untilT=why,GetTime()+7;paint()
 end,"primary")
 local discard=btn(pane,222,365,196,36,"Discard",function()draft=nil;notice=nil;paint()end)
 request=function()
  serial=serial+1;draft,notice=nil,nil;paint()
  local token=serial
  ns:AskPaste("Preview route","Paste a complete FGSR1 route code. Preview leaves your active route in place.",function(code)
   if token~=serial or not open then return true end
   local q,err=ns:PreviewGroupRoute(code)
   draft,notice,untilT=q,err,GetTime()+8
   paint();return true
  end,"Preview")
 end
 paint=function()
  local r=ns.route
  if notice and GetTime()>=untilT then notice=nil end
  txt(active,r and (r.saved or r.label or "Active route") or "No active route")
  txt(progress,r and (zone(r.mapID).."   /   Stop "..r.idx.." of "..#r.stops) or "Load a saved loop to share it.")
  enable(copy,r)
  local show=draft and draft.def or r
  txt(title,draft and show.label or "Current circuit")
  blank:SetShown(not show)
  local art=render(show)
  txt(sub,show and (zone(show.mapID).."   /   "..#show.stops.." stops"..(art and "" or "   /   Pins only")) or "")
  confirm:SetShown(not not draft);discard:SetShown(not not draft)
  txt(message,notice or "Share sightings separately in Community. Only you can choose to load a route.")
  if draft then
   local left=math.ceil(draft.expires-GetTime())
   enable(confirm,left>0)
   local impact=ns.lapClock and "Loading ends lap timing." or r and "Loading replaces the active route." or "Your session stays unchanged."
   txt(hint,left>0 and ("Preview   /   "..(show.kind or "Custom").."   /   First stop "..coords(show.stops[1]).."\n"..impact.." Confirm within "..left.."s.") or
    "Preview expired. Paste the code again to review it.")
  else
   txt(hint,show and "Inspect your current loop here. A pasted route stays separate until you choose Load route." or "")
  end
 end
 return {open=function()open=true;notice=nil;paint()end,tick=paint,
  hide=function()serial=serial+1;open=false;draft=nil;render(nil)end}
end

local function sharing(f,ui,w)
 local box,btn,text,block,txt=w.box,w.btn,w.text,w.block,w.txt
 local options=box(f,22,123,470,420,"panel")
 local detail=box(f,503,123,315,420,"panel")
 text(options,16,15,435,11,"label","LIVE SHARING   /   CURRENT SETTINGS")
 local flags={
  {"shareParty","Party and raid","Share tracked and rare reports, camps and manual group pins."},
  {"shareGuild","Guild","Share tracked sightings and kills, including rares."},
  {"network","Realm network","Exchange farming records and rare reports with Spotter users."},
  {"acceptShared","Receive reports","Accept live reports and catch-up data from enabled channels."},
  {"groupRareAlerts","Shared rare alerts","Apply your alert preferences to incoming rare reports."}}
 local buttons={}
 local stats={}
 local paint,notice,untilT
 for i,v in ipairs(flags) do
  local key=v[1];local y=41+(i-1)*67
  local b=btn(options,10,y,450,62,"",function()
   local s=ns.db.settings
   if key=="network" and not s.network and (ns.db.net or {}).blocked then
    notice,untilT="Client blocked this channel. Check /fgs report.",GetTime()+6
   else
    s[key]=not s[key]
    if key=="acceptShared" and not s[key] then ns.Network.StopReceiving() end
    ns:Notify();notice=nil
   end
   paint()
  end,"ghost")
  text(b,13,9,319,14,"strong",v[2])
  text(b,13,34,425,11,"dim",v[3])
  buttons[i]={b=b,t=text(b,340,10,94,12,"accent","","RIGHT")}
 end
 text(options,18,391,440,11,"dim","Turning off reception leaves outgoing sharing enabled.")
 text(detail,16,15,284,11,"label","CONNECTIONS")
 for i=1,7 do stats[i]=text(detail,16,43+29*(i-1),285,13,i==1 and "accent" or "medium") end
 local note=block(detail,16,252,284,66,12,"dim")
 local sync=btn(detail,15,325,285,33,"Request catch-up",function()
  local ok=ns.Network.AskCatchUp()
  notice,untilT=ok and "Requested a realm update. Peers may be offline." or "Unavailable or requested in the last six hours.",GetTime()+6
  paint()
 end)
 btn(detail,15,366,285,33,"Interface settings",function()
  ui:go("Settings","Interface")
 end)
 paint=function()
  local s,net=ns.db.settings,ns.Network
  local store=ns.db.net or {}
  local incoming,outgoing=net.SyncStatus()
  for i,v in ipairs(flags) do
   local cell=buttons[i]
   local enabled=not not s[v[1]]
   if cell.last~=enabled then cell.b:SetSelected(enabled);cell.last=enabled end
   txt(cell.t,enabled and "ON" or "OFF")
  end
  local realm=store.blocked and "Blocked by client" or not s.network and "Off" or net.Active() and "Joined" or "Not joined"
  txt(stats[1],group().."   /   "..(ns.Share.Ready() and "Messages ready" or "Messages unavailable"))
  txt(stats[2],"Guild   /   "..(IsInGuild and IsInGuild() and "Member" or "No guild"))
  txt(stats[3],"Realm   /   "..realm)
  txt(stats[4],fmt("Realm traffic   %d sent   /   %d received",net.stats.sent,net.stats.received))
  txt(stats[5],fmt("New spot reports   %d",net.stats.spotsConfirmed))
  txt(stats[6],incoming and ("Receiving update   /   "..incoming.." messages") or outgoing and ("Sending update   /   "..outgoing.." left") or "Catch-up   /   Idle")
  txt(stats[7],store.syncDone and ("Last update   "..elapsed(store.syncDone)) or "No completed update")
  if notice and GetTime()>=untilT then notice=nil end
  txt(note,notice or "Catch-up requests are limited to one every six hours. Previous observations stay saved when sharing is off.")
  enable(sync,net.Active() and s.network and s.acceptShared and not incoming and
   (not store.syncAsked or time()-store.syncAsked>=21600))
 end
 return {open=function()notice=nil;paint()end,tick=paint}
end

local function data(f,ui,w)
 local box,btn,text,block,txt=w.box,w.btn,w.text,w.block,w.txt
 local pack=box(f,22,123,388,420,"panel")
 local saved=box(f,421,123,397,420,"panel")
 text(pack,16,16,261,11,"label","INSTALLED COMMUNITY DATA")
 local state=text(pack,16,53,356,18,"strong")
 local origin=text(pack,16,81,356,12,"dim")
 local refresh
 btn(pack,277,10,98,30,"Recheck",function()refresh()end)
 local lines={}
 for i,label in ipairs({"Mapped mobs","Spawn positions","Gathering pins","Rare mobs","Loot links","Skinning links"}) do
  local y=118+(i-1)*34
  text(pack,17,y,213,14,"medium",label)
  lines[i]=text(pack,239,y,130,15,"accent","","RIGHT")
  w.stripe(pack,17,y+23,352,1,"border",.20)
 end
 local detail=block(pack,17,322,354,39,12,"dim")
 btn(pack,16,366,170,34,"Drop evidence",function()ui:tool("Sources")end)
 btn(pack,194,366,178,34,"Gathering",function()ns.libraryReturn="Group";ns:OpenGatherBook()end)
 text(saved,16,16,363,11,"label","SAVED OBSERVATIONS")
 text(saved,16,46,363,13,"dim","Personal and shared records on this account")
 text(saved,16,87,120,11,"label","ORIGIN")
 text(saved,159,87,94,11,"label","MOB PINS","RIGHT")
 text(saved,260,87,119,11,"label","NODE PINS","RIGHT")
 local counts={}
 for i,k in ipairs({"Yours","Shared","Both","Unclassified"}) do
  local y=116+(i-1)*31
  text(saved,16,y,134,13,"medium",k)
  counts[i]={text(saved,159,y,94,13,"accent","","RIGHT"),text(saved,260,y,119,13,"accent","","RIGHT")}
 end
 local finds=text(saved,16,252,363,13,"accent")
 block(saved,16,281,364,75,12,"dim","Sightings exports recorded positions and timing samples. Contribute prepares a code for review. Both use manual copying. Private Field finds stay separate.")
 btn(saved,16,366,177,34,"Sightings",function()ns:ToggleShare()end)
 btn(saved,201,366,180,34,"Contribute",function()ns:ToggleContribute()end)
 refresh=function()
  local q=ns:CommunitySummary()
  local a=q.pack
  txt(state,a and (a.complete and "v41   /   Checks passed" or "v41   /   Review needed") or "Data unavailable")
  txt(origin,a and ("Pack ID   "..a.digest:sub(1,16)) or "Enable the matching Data addon and bundled data.")
  for i,k in ipairs({"mapped","mobs","nodes","rare","loot","skins"}) do txt(lines[i],a and tostring(a[k]) or "-") end
  txt(detail,a and fmt("%d flags   /   %d duplicates   /   %d chest pins",a.flags,a.duplicates,a.chest) or "Local records remain available.")
  for i,k in ipairs({"mine","shared","both","unknown"}) do
   txt(counts[i][1],tostring(q.mobs[k]));txt(counts[i][2],tostring(q.nodes[k]))
  end
  txt(finds,fmt("Private finds on this character   /   %d",q.finds))
 end
 return {open=refresh}
end

local builders={Reports=reports,Routes=routes,Sharing=sharing,Community=data}
function ns:MakeGroupView(f,ui,w)
 local title=w.text(f,22,67,253,11,"accent")
 w.text(f,21,86,240,23,"title","Group farming")
 local pages,buttons={},{}
 local current,tab,change
 for i,k in ipairs({"Reports","Routes","Sharing","Community"}) do
  local key=k
  buttons[k]=w.btn(f,267+(i-1)*139,75,133,34,k,function()change(key)end,"ghost")
 end
 local function tick()
  w.txt(title,group().."    /    "..(ns.db.settings.acceptShared and "Receiving enabled" or "Receiving off"))
  if current and current.tick then current.tick() end
 end
 local function hide()
  if current then
   if current.hide then current.hide() end
   current.frame:Hide();current=nil
  end
 end
 change=function(k)
  hide()
  tab=builders[k] and k or tab or "Reports"
  if not pages[tab] then
   local p=w.box(f,0,0,840,562)
   pages[tab]=builders[tab](p,ui,w)
   pages[tab].frame=p
  end
  for id,b in pairs(buttons) do b:SetSelected(tab==id) end
  current=pages[tab];current.frame:Show();current.open()
  tick()
 end
 return {open=change,hide=hide,tick=tick,wheel=function(d)if current and current.wheel then current.wheel(d)end end}
end
