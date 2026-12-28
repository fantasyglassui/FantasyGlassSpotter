-- Exercise only the controls a player can see, including nested tools.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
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
local p=n:FarmProfile()
p.compact=false
local cash,reads,vreads=140000,0,0
local vendor={[2589]=100,[2592]=2500,[4306]=500}
GetMoney=function()return cash end
C_Item=C_Item or {}
C_Item.GetItemInfo=function(id)
 vreads=vreads+1
 return "Item "..id,nil,nil,nil,nil,nil,nil,nil,nil,nil,vendor[id]
end
local original=n.FarmUnitPrice
function n:FarmUnitPrice(id)
 reads=reads+1
 return original(self,id)
end
local function loot(id,num,seq)
 return n:RecordFarmLoot("You receive |Hitem:"..id.."|h[Material]|hx"..num..".",seq)
end
n.db.settings.record=true
n.db.farmAuctionFee=10
n.db.farmPrices={[2589]=10000,[2592]=2000,[9999]=0}
cmd("review");top=FantasyGlassSpotterFarmDashboard;check()
assert(has("No runs yet") and not button("Value"):IsEnabled())
click("Loot");assert(not button("Edit current price"):IsEnabled())
click("Profit");assert(not button("See run costs"):IsEnabled())
n:FarmCommand("start")
local s=assert(n.farmSession)
cash=cash-1200
assert(loot(2589,2,1) and not loot(2589,2,1) and loot(2592,3,2))
advance(62)
assert(loot(4306,2,3) and loot(4338,4,4) and loot(9999,1,5))
s.expense=30000
local read=reads
local a=n:ReviewSnapshot(nil,s)
assert(reads==read+5)
local d=a.ledger
assert(d.units==12 and d.kinds==5 and a.partial and a.unknown==4 and a.missing==6)
assert(d.gross==20000 and d.vendor==8500 and a.earn==26500 and a.auction==23400)
assert(a.net==-3500 and a.rate==-3500*3600/a.elapsed and a.cash==-1200)
assert(a.chart[1]==5 and a.chart[2]==7 and a.values[1]==25500 and a.values[2]==1000)
local rows=n:ReviewLootRows(d)
assert(rows[1].id==2589 and rows[1].choice=="Auction" and rows[2].choice=="Vendor")
assert(rows[3].value==1000 and rows[4].value==0 and rows[5].value==nil)
assert(n:ReviewLootRows(d,true)[1].id==4338 and #n:ReviewLootRows(d,false,true)==1)
read=reads
local merchants=vreads
for i=1,15 do assert(n:ReviewSnapshot(nil,s).ledger==d) end
assert(reads==read and vreads==merchants)
n.db.farmAuctionFee=100
local b=n:ReviewSnapshot(nil,s)
assert(b.earn==8700 and b.auction==0 and b.unknown==4 and reads==read)
n.db.farmAuctionFee=10
cmd("review overview");check()
assert(has("Peak   7") and has("4 unpriced"))
click("Value");assert(button("Value"):IsSelected())
click("Inspect loot");assert(button("Loot"):IsSelected() and has("Item 2589"))
click("More loot");assert(has("Item 4338"))
top.scripts.OnMouseWheel(top,1);assert(has("Item 2589"))
top.scripts.OnMouseWheel(top,-1);assert(has("Item 4338"))
click("Previous");click("By quantity");assert(has("Item 4338"))
click("Unpriced");assert(has("Item 4338") and not button("More loot"):IsEnabled())
click("Edit current price");assert(find("EditBox","4338"))
click("Dashboard");assert(button("Loot"):IsSelected() and has("Item 4338"))
cmd("review profit");check()
assert(button("Profit"):IsSelected() and has("Known net only") and has("Partial estimate"))
click("Same farm");assert(has("No verified mob farm"))
click("Edit live cost")
local cost=assert(find("EditBox","30000"))
cost:SetText("29000");click("Set live cost");assert(s.expense==29000)
click("Dashboard");assert(button("Profit"):IsSelected())
cmd("review loot");check()
assert(button("Loot"):IsSelected() and not button("Unpriced"):IsSelected())
local widgets=#frames
read=reads
for i=1,10 do tick() end
assert(reads==read and widgets==#frames)
-- Session close refreshes quotes. A new manual price or fee cannot rewrite a saved run.
vendor[4306]=550
n:FarmCommand("stop");tick()
local r=assert(p.runs[1])
local frozen=assert(r.detail.sales)
assert(frozen.cash==-1200 and frozen.fee==10 and frozen.chart[2]==1100)
assert(r.value==26600 and r.expense==29000 and r.unknown==4 and r.detail.net==23400)
vendor[4306]=10000
n:FarmCommand("price 4338 1234")
n.db.farmAuctionFee=32
read=reads
a=n:ReviewSnapshot(r)
assert(a.net==-2400 and a.unknown==4 and a.auction==23400 and a.ledger.fee==10 and reads==read)
click("Unpriced");assert(has("Item 4338") and has("leave this saved result unchanged"))
click("Profit");click("See run costs");click("Dashboard")
assert(button("Profit"):IsSelected() and has("4 unpriced"))
-- Damage to optional details does not drop a valid run or the older chart.
local item=frozen.items[1]
local saved=item.n
item.n=-1
local old=n:ReadRunDetail(r.detail,r)
assert(not old.sales and old.chart[2]==7)
item.n=saved
frozen.chart[1]=1e18
local restored=n:ReadRunDetail(r.detail,r)
assert(restored.sales and not restored.sales.chart)
frozen.chart[1]=25500
frozen.vendor=frozen.vendor+100
assert(not n:ReadRunDetail(r.detail,r).sales)
frozen.vendor=frozen.vendor-100
-- Pre-DEV05 runs keep their original totals and only their original series.
p.runs[2]={value=1234,expense=234,kills=4,unknown=0,elapsed=61,samples=0,at=time(),detail=old}
p.runs[3]={value=2100,expense=0,kills=2,unknown=0,elapsed=60,samples=0,at=time()}
tick();click("Older");assert(has("Only the original") and n:ReviewSnapshot(p.runs[2]).net==1000)
click("Overview");assert(has("Peak   7") and not button("Value"):IsEnabled())
click("Older");assert(has("totals only"))
click("Loot");assert(has("Item details were not saved") and not button("Edit current price"):IsEnabled())
-- Keep that particular run selected if a new run begins and then closes.
n:FarmCommand("start");tick()
assert(has("SESSION 4 OF 4"))
n.db.settings.record=false
assert(loot(2589,1,10))
n:FarmCommand("stop");tick()
assert(has("SESSION 4 OF 4") and not p.runs[1].detail)
n:FarmCommand("start")
assert(loot(2589,1,11))
n.db.settings.record=true
assert(loot(2592,1,12))
assert(n:ReviewSnapshot(nil,n.farmSession).private)
n:FarmCommand("stop")
assert(not p.runs[1].detail.sales and p.runs[1].detail.chart[1]==1)
click("Latest");assert(has("SESSION 1 OF 5"))
-- The value series is optional on very diverse minutes. Unit counts and
-- the sale mix still include all drops, including omitted item types.
n.db.farmAuctionFee=0
n:FarmCommand("start")
for i=1,80 do
 if i<=50 then n.db.farmPrices[20000+i]=i end
 assert(loot(20000+i,1,100+i))
end
s=n.farmSession
assert(s.unitMinutes[1].overflow and not s.unitMinutes[1].units)
a=n:ReviewSnapshot(nil,s)
assert(#a.ledger.items==80 and a.chart[1]==80 and not a.values and a.earn==1275 and a.unknown==30)
n:FarmCommand("stop");tick()
local big=assert(p.runs[1].detail.sales)
assert(#big.items==32 and big.kinds==80 and big.units==80 and big.gross==1275 and not big.chart)
assert(#n:ReviewLootRows(big,true,true)==8 and n:ReviewLootRows(big)[1].id==20050)
assert(has("32 of 80") and has("30 unpriced"))
click("Overview");assert(not button("Value"):IsEnabled() and has("Peak   80"))
-- Only match another identified mob on the same map. Ignore short,
-- partially priced and currently selected rows. Weight the others by time.
local real=p.runs
local function past(sec,net,id,unk,map)
 return {elapsed=sec,value=net+200,expense=200,npc=id,map=map or 1424,unknown=unk or 0,kills=3,at=time(),samples=1}
end
p.runs={past(60,13000,42),past(60,10000,42),past(180,10000,42),past(59,10000,42),
 past(90,12000,42,1),past(120,4000,43),past(120,6000,42,0,1429)}
local sel=n:ReviewSnapshot(p.runs[1])
local count,seconds,hour,identified=n:ReviewBaseline(sel,true)
assert(count==2 and seconds==240 and hour==300000 and identified)
count,seconds,hour=n:ReviewBaseline(sel,false)
assert(count==4 and seconds==480 and hour==225000)
cmd("review profit");click("Same farm");assert(has("across 2 other runs"))
click("All farms");assert(has("across 4 other runs"))
p.runs=real
-- Live repricing reuses the same widget pool and updates the missing filter.
n:FarmCommand("start")
assert(loot(20077,3,1200))
cmd("review loot");click("Unpriced");assert(has("Item 20077"))
n:FarmCommand("price 20077 1234");tick()
assert(n:ReviewSnapshot(nil,n.farmSession).earn==3702)
assert(has("All recorded items") and not button("Edit current price"):IsEnabled())
advance(61)
logout(n,emit)
n,cmd,emit,advance,_,frames=boot("../")
p=n:FarmProfile()
assert(#p.runs==7 and p.runs[1].auto and p.runs[1].detail.sales.gross==3702)
assert(#p.runs[2].detail.sales.items==32 and not p.runs[2].detail.sales.chart)
assert(not p.runs[3].detail.sales and not p.runs[4].detail)
a=n:ReviewSnapshot(p.runs[5])
assert(a.net==-2400 and a.values[2]==1100 and a.cash==-1200 and a.unknown==4)
assert(p.runs[6].detail.chart[2]==7 and not p.runs[7].detail)
cmd("review profit");top=FantasyGlassSpotterFarmDashboard
assert(has("vs average"))
clean(n)
print("Reforged DEV05 review, loot pricing, fee and cost, history, privacy, bounds, reload and comparisons passed")
