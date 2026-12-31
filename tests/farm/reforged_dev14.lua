-- Exercise the dashboard and simulated client failure modes before RC3.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local sent={}
C_ChatInfo={RegisterAddonMessagePrefix=function()return true end,SendAddonMessage=function(...)sent[#sent+1]={...};return true end}
local n,cmd,emit,advance,_,frames=boot("../")
local widget=getmetatable(UIParent)
local top
function widget:SetPoint(p,x,y,dx,dy)
 if p=="TOPLEFT" and type(x)=="number" then self.x,self.y=x,-y
 elseif p=="TOPLEFT" and x==self.parent and y=="TOPLEFT" then self.x,self.y=dx,-dy end
end
function widget:SetScale(v)self.scale=v end
UIParent:SetSize(720,480)
local function on(w)
 while w and w.shown do
  if w==top then return true end
  w=w.parent
 end
 return false
end
local function find(kind,name)
 for _,w in ipairs(frames) do
  if w.kind==kind and on(w) and w:GetText()==name then return w end
 end
end
local function button(name) return find("Button",name) end
local function has(part)
 for _,w in ipairs(frames) do
  if w.kind=="FontString" and on(w) and tostring(w.text):find(part,1,true) then return true end
 end
end
local function check()
 clean(n)
 local visible={}
 for _,w in ipairs(frames) do
  if (w.kind=="Button" or w.kind=="EditBox") and w.x and on(w) then
   local a,x,y=w,0,0
   while a~=top do x=x+(a.x or 0);y=y+(a.y or 0);a=a.parent end
   local r,b=x+w.w,y+w.h
   assert(x>=0 and y>=0 and r<=840 and b<=562,w:GetText().." out of bounds")
   for _,v in ipairs(visible) do
    assert(r<=v.x or x>=v.r or b<=v.y or y>=v.b,w:GetText().." overlaps "..v.title)
   end
   visible[#visible+1]={x=x,y=y,r=r,b=b,title=w:GetText()}
  end
 end
 assert(button("Plan") and button("Farm") and button("Review") and button("Tools") and button("Browse"))
end
local function click(w)
 if type(w)=="string" then w=assert(button(w),"missing "..w) end
 assert(on(w) and w:IsEnabled(),w:GetText())
 w.scripts.OnClick(w)
 check()
end
local function tick()
 advance(1);top.scripts.OnUpdate(top,1);clean(n)
end
function widget:HighlightText()end
for m in ("SetOrientation SetMinMaxValues SetVerticalScroll SetValueStep SetThumbTexture SetChecked Enable Disable SetFocus"):gmatch("%S+") do widget[m]=function()end end
function widget:SetValue(v)self.value=v end
function widget:GetValue()return self.value or 0 end
function widget:GetChecked()return false end
function widget:GetFont()return "Inter",self.size or 12,"" end
local function row(title)
 for _,w in ipairs(frames) do
  if w.kind=="FontString" and on(w) and w.parent.kind=="Button" and w:GetText()==title then return w,w.parent end
 end
 error("Missing row "..title)
end
assert(n.ReforgedBuild=="Reforged" and n:EnsureData() and n.foreverPack.version==42)
cmd("compat");top=FantasyGlassSpotterFarmDashboard;check()
assert(has("Wallet available") and has("Auction scan unavailable"))
assert(n:CheckInstallation().title=="Checks passed")
-- A compact row never needs a separate mouse target. A stale tip must
-- disappear when the row is returned to the pool or used for another name.
local label=string.rep("W",68)
n.db.savedRoutes[label]={label=label,mapID=1429,kind="item",stops={{x=.42,y=.5},{x=.45,y=.52}}}
cmd("plan");check()
local t,b=row(label)
click(b)
assert(t.clipped and not t.fitHit and b.selectionRail:IsShown())
local tooltip=GameTooltip
GameTooltip={SetOwner=function(self,w)self.owner=w end,AddLine=function(self,text)self.text=text end,
 Show=function(self)self.shown=true end,Hide=function(self)self.shown=nil end,
 IsOwned=function(self,w)return w==self.owner end}
b.scripts.OnEnter(b);assert(GameTooltip.shown and GameTooltip.text==label)
t:SetText("short");assert(not GameTooltip.shown and not t.clipped and t.size==14)
GameTooltip=tooltip
local profile=string.rep("W",32)
assert(n:SaveInterfaceProfile(profile))
cmd("profiles");check()
t,b=row(profile);click(b);assert(b.selectionRail:IsShown())

-- Accept localized self loot, reject false single drops and duplicate lines.
LOOT_ITEM_SELF="You receive %s."
LOOT_ITEM_SELF_MULTIPLE="You receive %sx%d."
LOOT_ITEM_PUSHED_SELF_MULTIPLE="You receive %2$dx %1$s."
local link="|cffffffff|Hitem:2589:0|h[Linen Cloth]|h|r"
local function receipt(value,id)return n:RecordFarmLoot("You receive "..value..".",id) end
cmd("farm start")
local s=assert(n.farmSession)
assert(receipt(link,1) and receipt(link.."x3",2) and receipt("2x "..link,3))
assert(not receipt(link,1))
assert(not receipt("-2x "..link) and not receipt("2.5x "..link))
assert(receipt("|cnITEM_QUALITY_COMMON:|Hitem:777:0|h[Cloth]|h|r") and s.loot[777]==1)
for _,bad in ipairs({"xx","x-1","x0","x100001","x2.5",link,"x2 "..link}) do assert(not receipt(link..bad)) end
assert(not receipt("|Hitem:2589|h[Linen]") and s.loot[2589]==6)
COMBATLOG_OBJECT_TYPE_NPC=2048;bit=nil
local guid="Creature-0-1-2-3-6-AC"
assert(not n:RecordFarmCombat("PARTY_KILL","Player-1-1",guid,1,false))
assert(n:RecordFarmCombat("PARTY_KILL","Player-1-1",guid,2049,false))
assert(not n:RecordFarmCombat("PARTY_KILL","Player-1-1",guid,nil,true) and s.personalKills==1)
advance(61)
local wallet=GetMoney
GetMoney=function()error("loading")end
assert(n:FarmSummary(s,true).net==nil)
cmd("review profit");check();assert(has("Unavailable"))
cmd("farm stop")
local p=n:FarmProfile()
local h=assert(n.db.farmHistory[1])
assert(not n.farmSession and h.cashUnavailable and h.kills==1 and n:ReviewSnapshot(p.runs[1]).cash==nil)
cmd("farm start");GetMoney=wallet;advance(65);cmd("farm stop")
assert(n.db.farmHistory[1].cashUnavailable)
cmd("farm start");advance(65);cmd("farm stop")
assert(not n.db.farmHistory[1].cashUnavailable and n:ReviewSnapshot(p.runs[1]).cash==0)

-- A rejected scan is immediately retryable. Only a complete scan can
-- replace the previous good quote. Live estimates refresh at publication.
GetItemInfo=function()return "Linen",0,0,0,0,0,0,0,0,0,21 end
C_Item={GetItemInfo=function()error("busy")end}
assert(n:VendorPrice(2589)==21)
local key=n.MarketKey()
local cache={prices={[2589]=500}}
n.db.market[key]=cache
n.db.settings.autoScan=false
n.db.settings.priceSource="market"
assert(n:MarketPrice(2589)==500)
cmd("farm start");assert(receipt(link))
s=n.farmSession
assert(n:FarmSummary(s,true).loot==500)
local count,price,calls=2,1200,0
local api={ReplicateItems=function()error("later")end,GetNumReplicateItems=function()return count end,
 GetReplicateItemInfo=function()calls=calls+1;return "mat",0,3,0,0,0,0,0,0,price,0,0,0,0,0,0,2589 end}
C_AuctionHouse=api
assert(n.CanReadListings())
emit("AUCTION_HOUSE_SHOW")
n:ScanAuctionHouse();assert(not cache.asked)
api.ReplicateItems=function()return false end
n:ScanAuctionHouse();assert(not cache.asked)
local accepted=0
api.ReplicateItems=function()accepted=accepted+1 end
local function scan()
 n:ScanAuctionHouse();emit("REPLICATE_ITEM_LIST_UPDATE");advance(2)
end
scan()
assert(accepted==1 and calls==2 and n:MarketPrice(2589)==400 and n:FarmSummary(s,true).loot==400)
n.db.settings.priceSource="vendor";assert(n:FarmSummary(s,true).unknown==1 and n:ReviewSnapshot(nil,s).earn==21)
n.db.settings.priceSource="market";assert(n:FarmSummary(s,true).loot==400)
advance(901);n:ScanAuctionHouse();advance(46)
emit("REPLICATE_ITEM_LIST_UPDATE");advance(2);n:ScanAuctionHouse()
assert(accepted==2 and calls==2 and n:MarketPrice(2589)==400)
local info=api.GetReplicateItemInfo
api.GetReplicateItemInfo=function()error("interrupted")end
advance(901);scan();assert(accepted==3 and n:MarketPrice(2589)==400)
api.GetReplicateItemInfo=info
count,price=2001,300
advance(901);scan()
assert(calls==2002)
emit("AUCTION_HOUSE_CLOSED");advance(1)
assert(calls==2002 and n:MarketPrice(2589)==400)
advance(901);emit("AUCTION_HOUSE_SHOW");scan();advance(1)
assert(calls==4003 and n:MarketPrice(2589)==100)
cmd("farm stop");clean(n)
-- Even a short loot-only run survives an interrupted wallet read at logout.
cmd("farm start");assert(receipt(link));GetMoney=nil
logout(n,emit)
n,cmd,emit,advance,_,frames=boot("../")
assert(n.db.farmHistory[1].cashUnavailable and n.db.farmHistory[1].auto)
assert(n:ReviewSnapshot(n:FarmProfile().runs[1]).cash==nil and n:MarketPrice(2589)==100)
clean(n)
FantasyGlassSpotterDB=nil;FantasyGlassSpotterFarmDB=nil
n,cmd,emit,advance,_,frames=boot("../","limited")
assert(n.missingEvents.LOOT_READY and n.missingEvents.NAME_PLATE_UNIT_ADDED and n.missingEvents.BAG_UPDATE_DELAYED)
assert(n:ReportText():find("GROUP_JOINED",1,true) and not n.CanReadListings())
emit("AUCTION_HOUSE_SHOW");n:ScanAuctionHouse();assert(accepted==5)
cmd("live");cmd("farm start");assert(receipt(link));cmd("farm stop");clean(n)
print("DEV14 partial clients, receipt validation, wallet and reload, scan recovery, cache refresh and row selection passed")
