-- Review keeps one selected character run across the three views and Tools.
-- All panes are built once. Idle ticks reuse the displayed quote snapshot.
local _,ns=...
local fmt,clock=string.format,ns.RunTime
local function money(v)
 if not v then return "--" end
 return (v<0 and "-" or "")..ns.LiveMoney(math.abs(v))
end
-- Preserve small fee and cost differences in the breakdown. Only round
-- for display. The sale decision always uses the full copper amount.
local function detailed(v)
 if not v then return "--" end
 local n=math.floor(math.abs(v)+.5)
 if n>=1e9 then return money(v) end
 local sign=v<0 and n>0 and "-" or ""
 if n>=10000 then return sign..fmt("%dg %02ds %02dc",math.floor(n/10000),math.floor(n/100)%100,n%100) end
 if n>=100 then return sign..fmt("%ds %02dc",math.floor(n/100),n%100) end
 return sign..n.."c"
end
local function unitText(v)
 if not v then return "--" end
 return v<100 and fmt("%.2fc",v) or detailed(v)
end
local function shortPrice(v)
 if v>=1e7 then return fmt("%.0fkg",v/1e7) end
 if v>=1e4 then return fmt("%.0fg",v/1e4) end
 if v>=100 then return fmt("%.0fs",v/100) end
 return money(v)
end
local function selected(b,on)
 if b:IsSelected()~=on then b:SetSelected(on) end
end
local function toggle(b,on)
 if b:IsEnabled()~=on then b:SetEnabled(on) end
end
local function sourceText(t)
 if t.source=="Auctionator cached" then return "Auctionator cache" end
 if t.source=="manual" then return "Manual price" end
 return t.source=="unknown" and "No auction quote" or t.source
end
local function itemName(id)return ns:ItemName(id) or ("Item "..id)end
local function small(v)
 if v>=1000000 then return fmt("%.1fM",v/1000000) end
 if v>=1000 then return fmt("%.1fk",v/1000) end
 return tostring(v)
end

function ns:MakeRunReview(f,ui,w)
 local box,btn,text,block,stripe,txt=w.box,w.btn,w.text,w.block,w.stripe,w.txt
 local eyebrow,title=w.pageHeader(f)
 local pages,tabs={},{}
 local page,offset,showValue=1,0,false
 local target,liveStamp,head
 local filterMissing,quantity,onlyFarm=false,false,false
 local at,selection,focus=1,nil,nil
 local cached,order,unknown,sorted
 local function forget()
  cached,sorted,focus=nil,nil,nil
 end
 local function rowsFor(d,byQty,missing)
  if not d then return {} end
  if cached~=d or order~=byQty or unknown~=missing then
   cached,order,unknown=d,byQty,missing
   sorted=ns:ReviewLootRows(d,byQty,missing)
  end
  return sorted
 end
 local function fresh()ui.home:tick()end
 local function open(k)
  page=k
  fresh()
 end
 local function move(n)
  offset=math.max(0,offset+n);selection=nil;at=1;fresh()
 end
 local latest=btn(f,507,77,100,31,"Latest",function()move(-offset)end)
 local newer=btn(f,615,77,96,31,"Newer",function()move(-1)end)
 local older=btn(f,719,77,99,31,"Older",function()move(1)end)
 for i,label in ipairs({"Overview","Loot","Profit",ns.MakeSessionReport and "Report" or nil}) do
  local k=i
  local b=btn(f,22+(i-1)*109,119,103,30,label,function()open(k)end,"ghost",({"chart","leaf","coin"})[i])
  tabs[i]=b
  local p=box(f,22,159,796,281)
  p.left=box(p,0,0,469,281,"panel");p.right=box(p,484,0,312,281,"panel")
  p:Hide();pages[i]=p
 end
 local report=pages[4] and ns:MakeSessionReport(pages[4],ui,w)
 local status=ns.Theme.FitLine(f,text(f,462,127,354,12,"accent","","RIGHT"),10)
 local more=box(f,22,451,796,92,"panel")
 local notice=ns.Theme.FitLine(more,text(more,15,12,766,12,"dim"),10)
 local inspect=btn(more,15,39,145,36,"Run costs",function()
  if target then return ui:tool("Runs",target) end
  ui:tool(ns.farmSession and "LiveLoot" or "History")
 end,"primary")
 local x=167
 for _,spec in ipairs({{"Lap yield","Yield",109},{"Switch results","Results",141},{"Samples","Samples",106},{"Prices","Prices",101},{"Best farms","Best",128}}) do
  local id=spec[2]
  btn(more,x,39,spec[3],36,spec[1],function()ui:tool(id)end)
  x=x+spec[3]+7
 end

 -- A one-minute bar has two views of the same confirmed loot. The price
 -- series is after auction fees, before any session-wide trip costs.
 local left,right=pages[1].left,pages[1].right
 local titleChart=text(left,16,14,263,11,"label")
 local unitsButton=btn(left,286,8,78,27,"Items",function()showValue=false;fresh()end)
 local valueButton=btn(left,370,8,83,27,"Value",function()showValue=true;fresh()end)
 local peak=text(left,16,40,217,12,"accent")
 local window=text(left,232,40,220,11,"dim","","RIGHT")
 local bars={}
 for i=1,12 do
  local x1=16+(i-1)*37
  local t=left:CreateTexture(nil,"ARTWORK")
  t:SetPoint("BOTTOMLEFT",x1,116);t:SetSize(29,1)
  bars[i]={bar=t,count=text(left,x1-3,171,35,10,"num-dim","","CENTER")}
 end
 stripe(left,15,165,438,1,"border",.25)
 local empty=block(left,29,83,409,68,14,"dim")
 empty:SetJustifyH("CENTER")
 stripe(left,16,192,437,1,"border",.24)
 for i,k in ipairs({"Elapsed","Loot estimate","Net / hour"}) do
  text(left,16+(i-1)*148,203,141,11,"label",k)
 end
 local elapsed=text(left,16,220,141,18,"num")
 local amount=text(left,164,220,141,18,"num-money")
 local rate=text(left,312,220,141,18,"num-money")
 local caption=ns.Theme.FitLine(left,text(left,16,253,437,11,"dim"),10)
 local goals=box(right,0,0,312,216)
 local setGoals=w.goals(goals)
 local top=box(right,0,0,312,216)
 text(top,16,14,280,11,"label","Top drops by value")
 local topRows={}
 for i=1,3 do
  local line=box(top,16,41+(i-1)*45,280,43)
  topRows[i]={root=line,label=ns.Theme.FitLine(line,text(line,0,0,177,13,"medium"),10),value=text(line,179,0,100,13,"num-money","","RIGHT"),
   count=text(line,0,19,276,11,"dim")}
 end
 local noDrops=block(top,16,55,280,98,14,"dim")
 local detailLink=btn(top,16,181,280,30,"Inspect loot",function()open(2)end,"ghost")
 btn(right,16,232,280,34,"Back to Farm",function()ui:go("Farm")end,"primary")
 local function overview(run)
  local d=run and run.ledger
  local chart=run and run.chart
  local priced=run and run.values
  toggle(valueButton,priced~=nil and not run.private)
  local byValue=showValue and priced~=nil and not run.private
  selected(unitsButton,not byValue);selected(valueButton,byValue)
  local series=byValue and priced or chart
  local max=0
  for _,v in ipairs(series or {}) do max=math.max(max,v) end
  local len=series and #series or 0
  for i,pair in ipairs(bars) do
   local n=series and series[i-12+len]
   pair.bar:SetShown(n~=nil and n>0)
   txt(pair.count,n and (byValue and shortPrice(n) or small(n)) or "")
   if n and n>0 then
    local role=i==12 and "money" or "accent"
    if role~=pair.role then ns.Theme.Fill(pair.bar,role,.94);pair.role=role end
    local h=math.max(2,math.floor(101*n/max))
    if pair.h~=h then pair.h=h;pair.bar:SetHeight(h) end
   end
  end
  txt(titleChart,byValue and "Loot value per minute" or "Items per minute")
  txt(peak,max>0 and ("Peak   "..(byValue and money(max) or max)) or "")
  txt(window,len>0 and ("Last "..len.." min   /   Newest at right") or "")
  txt(empty,max>0 and "" or not run and "Start a session on Farm to see your confirmed loot here." or
   not chart and "This run has totals only." or run.private and "Recording is off for part or all of this session." or
   byValue and "No priced drops in this interval." or "No recorded drops in this interval.")
  local unpriced=d and d.units>0 and run.unknown==d.units
  txt(elapsed,clock(run and run.elapsed))
  txt(amount,unpriced and "--" or money(run and run.earn))
  txt(rate,unpriced and "--" or money(run and run.rate))
  txt(caption,unpriced and "No priced items. Check Unpriced in Loot." or
   run and (run.partial and "Partial estimate. " or "").."Loot after fees. Net rate also deducts trip costs." or "Confirmed drops only.")
  local targets=run and run.goals and #run.goals>0 or false
  goals:SetShown(targets);top:SetShown(not targets)
  if targets then setGoals(run.goals,"","Target progress")
  else
   local list=rowsFor(d,false,false)
   for i,line in ipairs(topRows) do
    local r=list[i]
    line.root:SetShown(r~=nil)
    if r then
     txt(line.label,itemName(r.id));txt(line.value,money(r.value))
     txt(line.count,r.n.." units   /   "..r.choice)
    end
   end
   txt(noDrops,#list>0 and "" or not run and "Start a session or choose farming targets in Plan." or
    not d and "No item breakdown was saved for this run." or "Waiting for confirmed personal loot.")
   detailLink:SetShown(d~=nil and #list>0)
  end
 end

 -- Select by item ID. Repricing must not redirect an edit to a different
 -- row when the order changes or an unpriced item gains a quote.
 local list,pane=pages[2].left,pages[2].right
 local function reorder(q,u)
  quantity,filterMissing=q,u
  at,selection=1,nil;fresh()
 end
 local byValue=btn(list,13,10,102,28,"By value",function()reorder(false,filterMissing)end)
 local byCount=btn(list,121,10,108,28,"By quantity",function()reorder(true,filterMissing)end)
 local unpriced=btn(list,235,10,111,28,"Unpriced",function()reorder(quantity,not filterMissing)end)
 local size=text(list,351,17,103,12,"dim","","RIGHT")
 local cells={}
 for i=1,4 do
  local cell={}
  local b=btn(list,11,45+(i-1)*47,447,44,"",function()
   if cell.id then selection=cell.id;fresh() end
  end,"ghost")
  cell.button=b
  cell.icon=b:CreateTexture(nil,"ARTWORK")
  cell.icon:SetSize(29,29);cell.icon:SetPoint("TOPLEFT",7,-7);cell.icon:SetTexCoord(.08,.92,.08,.92)
  cell.name=text(b,46,5,229,13,"strong")
  cell.sub=text(b,46,23,259,11,"dim")
  cell.n=text(b,282,6,64,12,"num","","RIGHT")
  cell.sale=text(b,351,6,87,13,"num-money","","RIGHT")
  cell.share=text(b,309,23,129,11,"dim","","RIGHT")
  ns.Theme.FitRow(b,true,cell.name,cell.n,cell.sale,cell.sub)
  cells[i]=cell
 end
 local listEmpty=block(list,34,96,401,101,14,"dim")
 listEmpty:SetJustifyH("CENTER")
 local pagination=text(list,16,247,220,12,"dim")
 local pagesCount=1
 local function turn(d)
  if at+d<1 or at+d>pagesCount then return end
  at=at+d;selection=nil;fresh()
 end
 local previous=btn(list,246,238,99,29,"Previous",function()turn(-1)end)
 local moreLoot=btn(list,351,238,103,29,"More loot",function()turn(1)end)
 local itemTitle=ns.Theme.FitLine(pane,text(pane,16,13,280,16,"strong"),12)
 local origin=text(pane,16,38,280,12,"accent")
 local values={}
 for i,key in ipairs({"Auction / unit","After fee / unit","Vendor / unit","Best per unit","Stack estimate"}) do
  local y=69+(i-1)*24
  text(pane,16,y,151,12,"dim",key)
  values[i]=text(pane,169,y,126,13,i==5 and "num-money" or "num","","RIGHT")
 end
 stripe(pane,16,60,279,1,"border",.25)
 local foot=block(pane,16,193,280,36,11,"dim")
 local edit=btn(pane,16,233,280,33,"Edit current price",function()
  if focus then ui:open("Prices",focus) end
 end,"primary")
 local function loot(run)
  local d=run and run.ledger
  local rows=rowsFor(d,quantity,filterMissing)
  local clipped=d and d.kinds>#d.items
  selected(byValue,not quantity);selected(byCount,quantity);selected(unpriced,filterMissing)
  toggle(byValue,d~=nil);toggle(byCount,d~=nil);toggle(unpriced,d~=nil)
  pagesCount=math.max(1,math.ceil(#rows/4))
  if selection then
   for i,r in ipairs(rows) do if r.id==selection then at=math.ceil(i/4);break end end
  end
  at=math.min(at,pagesCount)
  local chosen
  for i,cell in ipairs(cells) do
   local r=rows[(at-1)*4+i]
   cell.button:SetShown(r~=nil)
   if r then
    if cell.id~=r.id then
     cell.id=r.id
     cell.icon:SetTexture(ns.ItemIcon and ns.ItemIcon(r.id) or "Interface\\Icons\\INV_Misc_Bag_10")
    end
    txt(cell.name,itemName(r.id))
    txt(cell.sub,r.choice.."   /   "..sourceText(r.item))
    txt(cell.n,"x"..r.n);txt(cell.sale,money(r.value))
    txt(cell.share,r.value and run.earn>0 and fmt("%.1f%% of value",100*r.value/run.earn) or "")
    if not chosen or r.id==selection then chosen=r end
   else cell.id=nil end
  end
  selection=chosen and chosen.id;focus=selection
  for _,cell in ipairs(cells) do selected(cell.button,focus~=nil and cell.id==focus) end
  txt(size,d and fmt("%d / %d types",#rows,d.kinds) or "")
  txt(pagination,#rows>0 and ("Page "..at.." of "..pagesCount..(clipped and "    /    Saved subset" or "")) or "")
  toggle(previous,at>1);toggle(moreLoot,at<pagesCount)
  txt(listEmpty,#rows>0 and "" or not run and "No session selected." or
   not d and "Item details were not saved for this run. Its original totals are available under Profit." or
   d.kinds==0 and "No confirmed items in this session." or "All recorded items have a vendor or auction value.")
  txt(itemTitle,chosen and itemName(chosen.id) or "Item breakdown")
  txt(origin,chosen and ("Item "..chosen.id.."   /   "..sourceText(chosen.item)) or "Select an item")
  local t=chosen and chosen.item
  txt(values[1],unitText(t and t.price));txt(values[2],unitText(chosen and chosen.auction))
  txt(values[3],unitText(t and t.vendor));txt(values[4],unitText(chosen and chosen.unit))
  txt(values[5],detailed(chosen and chosen.value))
  txt(foot,not chosen and "" or fmt("%.2f%% auction fee. ",d.fee)..
   (run.live and "Price edits update live estimates." or "Price edits leave this saved result unchanged."))
  toggle(edit,chosen~=nil)
 end

 -- Sale proceeds are estimates. Only deduct the fee for stacks assigned
 -- to auction and subtract the entered trip expense once per run.
 local bill,compare=pages[3].left,pages[3].right
 local mix=text(bill,16,13,270,11,"label","Estimated sale mix")
 local vendorBar=stripe(bill,16,31,437,4,"money",.85)
 local auctionBar=stripe(bill,16,31,437,4,"accent",1)
 local lastWidth
 local fee=text(bill,281,13,170,12,"accent","","RIGHT")
 local totals,labels={},{}
 for i,label in ipairs({"Auction stacks before fee","Auction fees","Vendor stacks","Estimated proceeds","Entered travel expense","Estimated net","Net per hour"}) do
  local y=40+(i-1)*28
  if i==4 or i==6 then stripe(bill,16,y-6,437,1,"border",.28) end
  labels[i]=text(bill,16,y,257,13,i>=6 and "strong" or "medium",label)
  totals[i]=ns.Theme.FitLine(bill,text(bill,277,y,174,i>=6 and 16 or 13,i>=6 and "num-money" or "num","","RIGHT"),11)
 end
 local billHint=block(bill,16,237,437,39,11,"dim")
 local all=btn(compare,14,10,137,28,"All farms",function()onlyFarm=false;fresh()end)
 local same=btn(compare,158,10,140,28,"Same farm",function()onlyFarm=true;fresh()end)
 local comparison=text(compare,16,52,280,17,"num-money")
 local sample=block(compare,16,76,280,49,12,"dim")
 stripe(compare,16,132,279,1,"border",.24)
 text(compare,16,144,139,12,"dim","Auction only")
 text(compare,16,169,139,12,"dim","Cash change")
 local auction=text(compare,153,144,142,12,"num","","RIGHT")
 local cash=text(compare,153,169,142,12,"num","","RIGHT")
 local explanation=block(compare,16,193,280,36,11,"dim")
 local costs=btn(compare,16,233,280,33,"Run costs",function()ui:tool("Runs",target)end)
 local function profit(run)
  local d=run and run.ledger
  txt(fee,d and fmt("Fee   %.2f%%",d.fee) or "")
  local share=d and run.earn>0 and math.min(1,d.vendor/run.earn)
  local width=share and math.floor(437*(1-share)+.5) or 0
  if lastWidth~=width then
   lastWidth=width
   auctionBar:SetShown(width>0)
   if width>0 then auctionBar:SetWidth(width) end
  end
  vendorBar:SetShown(share and width<437 or false)
  local pct=share and math.floor(share*100+.5)
  txt(mix,pct and fmt("Auction %d%%    /    Vendor %d%%",100-pct,pct) or "Estimated sale mix")
  txt(totals[1],detailed(d and d.gross));txt(totals[2],detailed(d and -d.gross*d.fee/100))
  txt(totals[3],detailed(d and d.vendor));txt(totals[4],detailed(run and run.earn))
  txt(totals[5],detailed(run and -run.cost));txt(totals[6],detailed(run and run.net))
  txt(totals[7],detailed(run and run.rate))
  txt(labels[6],run and run.partial and "Known net only" or "Estimated net")
  txt(labels[7],run and run.partial and "Known net per hour" or "Net per hour")
  txt(billHint,not run and "Start a session on Farm to track proceeds and travel expenses." or
   not d and "Only the original combined proceeds were saved. A separate vendor and fee breakdown is unavailable." or
   run.partial and (run.live and "Unpriced items are excluded. Set prices in Loot to update the estimate." or
    "Items without a price at session close are excluded. The estimate covers only known prices and costs.") or
   "The better known sale price is used for each item. The estimate assumes all listed stacks sell.")
  txt(auction,detailed(run and run.auction));txt(cash,run and run.cash==nil and "Unavailable" or detailed(run and run.cash))
  txt(explanation,run and ("Cash change is separate from net. "..(run.missing and (run.missing.." units without an auction price.") or "No auction breakdown saved.")) or "")
  local count,seconds,reference,identified
  if run then count,seconds,reference,identified=ns:ReviewBaseline(run,onlyFarm) end
  toggle(all,run~=nil);toggle(same,run~=nil)
  selected(same,onlyFarm);selected(all,not onlyFarm)
  local why=not run and "No runs yet" or onlyFarm and not identified and "No verified mob farm" or
   run.partial and "Partial estimate" or run.elapsed<60 and "First minute" or not reference and "No comparable runs"
  if why then
   txt(comparison,why)
   txt(sample,not run and "Review a session to compare hourly estimates." or
    onlyFarm and not identified and "Requires personal kills on one mapped mob route in its zone." or
    "Comparison needs fully priced runs of at least one minute each.")
  else
   local delta=run.rate-reference
   txt(comparison,(delta>0 and "+" or "")..money(delta).."/h vs average")
   txt(sample,fmt("%s/h across %d other runs (%s). Weighted by time. Fully priced runs of 1 min or longer.",money(reference),count,clock(seconds)))
  end
  txt(costs,run and run.live and "Edit live cost" or "See run costs")
  toggle(costs,run~=nil)
 end

 local review={}
 function review.wheel(d)
  if page==2 then turn(d>0 and -1 or 1) end
 end
 function review.hide()
  forget()
 end
 function review.tick(reset)
  local runs=ns:FarmProfile().runs
  local s=ns.farmSession
  local stamp=s and s.start
  if reset then
   page=reset=="report" and report and 4 or reset=="loot" and 2 or reset=="profit" and 3 or 1
   offset,at,selection=0,1,nil
   filterMissing,quantity,onlyFarm,showValue=false,false,false,false
   forget()
  elseif head~=runs[1] or liveStamp~=stamp then
   -- Keep an older selection by identity when a new run is inserted.
   local wanted=offset>0 and target
   offset=0
   if wanted then
    for i,r in ipairs(runs) do if r==wanted then offset=i-(s and 0 or 1);break end end
   end
   if offset==0 then at,selection=1,nil end
   forget()
  end
  head,liveStamp=runs[1],stamp
  local total=#runs+(s and 1 or 0)
  offset=math.max(0,math.min(offset,total-1))
  toggle(older,offset<total-1);toggle(newer,offset>0);toggle(latest,offset>0)
  local current=offset==0 and s or nil
  target=not current and runs[offset+(s and 0 or 1)] or nil
  local run=ns:ReviewSnapshot(target,current)
  if current then
   txt(eyebrow,"LIVE SESSION    /    "..w.zone(s.startMap))
   txt(title,ns.route and ns.route.label or "Free farming")
  elseif target then
   txt(eyebrow,fmt("SESSION %d OF %d    /    %s%s",offset+1,total,type(target.at)=="number" and date("%d %b   %H:%M",math.floor(target.at)) or "Date unavailable",target.auto and "    /    AUTO" or ""))
   txt(title,target.detail and target.detail.label or w.zone(target.map))
  else
   txt(eyebrow,"SESSION REVIEW");txt(title,"No runs yet")
  end
  local d=run and run.ledger
  local stats=run and fmt("%d kills    /    %s%d unpriced",run.kills,d and (d.units.." units    /    ") or "",run.unknown)
  txt(status,stats or "Your personal farming sessions")
  txt(inspect,current and "Live loot" or target and "Run costs" or "Session history")
  local note=not run and "Choose Farm to start a session, or open your account history." or
   run.private and "Live only. This run will keep its totals without an item breakdown." or
   not d and "Original totals preserved. No detailed item breakdown was recorded." or
   d.kinds>#d.items and fmt("Showing %d of %d item types. Totals include every item. Prices reflect the end of this run.",#d.items,d.kinds) or
   current and "Live estimates update with loot and prices. Enter travel expenses under Profit." or
   "Item values use prices at session close. Current price edits apply to live and future sessions."
  if page==1 and report and target and not target.auto and run.goals and #run.goals==1 and d and d.kinds==#d.items and ns.db.settings.record then
   local result=ns:SessionReport(run)
   note=(result.note:find("Personal best",1,true) and result.note.."  " or "").."Open Report to compare target pace, try another spot or repeat this run."
  end
  txt(notice,note)
  for i,b in ipairs(tabs) do
   selected(b,i==page)
   pages[i]:SetShown(i==page)
  end
  if page==1 then overview(run) elseif page==2 then loot(run) elseif page==4 then report(run) else profit(run) end
 end
 return review
end
