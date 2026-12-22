-- Drive the actual planner and dashboard callbacks against all native v33 records.
local ns={L=setmetatable({},{__index=function(_,k)return k end})}
local noop=function()end
GetLocale=function()return "enUS" end
CreateFrame=function()return {RegisterEvent=noop,SetScript=noop}end
for _,name in ipairs({"Core","Integrity","RouteControl","FarmTelemetry","Farming","FarmPlanner","FarmViews","FarmDashboard"}) do
 assert(loadfile(name..".lua"))("test",ns)
end
local path="../FantasyGlassSpotter_Data/"
for line in io.lines(path.."FantasyGlassSpotter_Data.toc") do
 local file=line:match("^([%w_]+%.lua)%s*$")
 if file then assert(loadfile(path..file))("FantasyGlassSpotter_Data",{}) end
end
ns.db={settings={bundled=true},mobs={},farmPrices={[2589]=100,[2592]=300,[4234]=250}}
ns.GetMapName=function(m)return "Zone "..m end
ns.PlayerMapPos=function()return 1429,.4,.5 end
ns.MapYards=function()return 5000,3500 end
ns.Print=noop
local passed,total=ns:SelfTest(); assert(passed==total and total==24)
local links=0
for _,kind in ipairs({false,true}) do
 local data=kind and ns.foreverSkinning or ns.foreverLoot
 for id,sources in pairs(data) do
  local rows=ns:BuildFarmPlan(tostring(id),kind,"Yield")
  local seen={}
  for _,r in ipairs(rows) do
   local s=assert(sources[r.npc])
   assert(r.samples==s[2] and math.abs(r.units-100*s[3]/s[2])<1e-7)
   seen[r.npc]=true
  end
  for npc in pairs(sources) do assert(seen[npc]);links=links+1 end
 end
end
assert(links==4676)
local buttons,routes,boxes,drawn={},{},{},{}
local function widget()
 return {
  SetScale=noop,RegisterEvent=noop,EnableMouseWheel=noop,SetClipsChildren=noop,
  ClearAllPoints=noop,SetAllPoints=noop,SetColorTexture=noop,SetTexture=noop,Show=noop,
  SetPoint=noop,SetMaxLetters=noop,SetWordWrap=noop,SetJustifyH=noop,SetWidth=noop,Disable=noop,
  SetSize=noop,ClearFocus=noop,SetEnabled=noop,SetSelected=noop,CreateTexture=widget,
  GetText=function(s)return s.text or "" end,
  SetText=function(s,t)s.text=t end,
  SetShown=function(s,v)s.shown=v end,Hide=function(s)s.shown=false end,
  SetScript=function(s,k,f)s[k]=f end,HookScript=function(s,k,f)s[k]=f end
 }
end
CreateFrame=widget
ns.Theme={Text=widget,Window=widget,Fill=noop,Divider=widget,
 Button=function(_,name)
  local w=widget(); buttons[name]=w
  if name=="Route" then routes[#routes+1]=w end
  return w
 end,
 SearchBox=function() local w=widget();boxes[#boxes+1]=w;return w end}
GameTooltip={IsOwned=function(s,b)return s.owner==b end,
 SetOwner=function(s,b)s.owner=b end,SetText=noop,AddLine=function(_,v)drawn[#drawn+1]=v end,
 Show=noop,Hide=function(s)s.owner=nil end}
local out
ns.StartRoute=function(_,byMap,label,opts)out={points=byMap[opts.mapID],opts=opts}end
ns:ToggleFarmDashboard()
local input=boxes[1]
input:SetText("2589");input:OnTextChanged();buttons.Loot:OnClick()
local rows=ns:BuildFarmPlan("2589",false,"Yield")
assert(#rows>9)
buttons.Next:OnClick();routes[1]:OnEnter();assert(GameTooltip.owner==routes[1])
routes[1]:OnClick();assert(out.opts.npc==rows[10].npc and out.opts.mapID==rows[10].map)
routes[1]:OnLeave();assert(not GameTooltip.owner)
input:SetText("2589,2592");input:OnTextChanged();assert(not routes[1].shown)
buttons.Loot:OnClick()
local sort=buttons["Sort: Yield"]
sort:OnClick();assert(sort.text=="Sort: Value")
local plan=ns:BuildFarmPlan("2589,2592",false,"Value")[1]
assert(plan.coverage==2 and plan.net>0)
routes[1]:OnClick();assert(out.opts.mapID==plan.map and out.opts.kind=="item" and #out.points>0)
sort:OnClick();assert(sort.text=="Sort: Nearby")
sort:OnClick();assert(not routes[1].shown)
sort:OnClick();input:SetText("Heavy Leather");buttons.Skinning:OnClick()
assert(routes[1].shown);routes[1]:OnClick();assert(out.opts.npc and ns.foreverSkinning[4234][out.opts.npc])
print("DEV38 v33 dashboard, pagination, hover, sort, skinning and all native relationships passed",links)
