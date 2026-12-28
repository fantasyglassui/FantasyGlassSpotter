-- Fantasy Glass Spotter: market prices from the Auction House
-- With the Auction House open, a scan reads every listing at once (the game allows one every
-- 15 minutes) and keeps a market price per item: the price the cheapest 15% of units are
-- listed at, so one stack listed far too cheap doesn't set it. Prices are kept per realm and
-- faction. Items with no Auction House price use what a vendor pays.

local ADDON, ns = ...
local L = ns.L

local SHARE = 0.15            -- market price: where the cheapest 15% of listed units end
local SCAN_EVERY = 15 * 60    -- the game's limit on full scans
local CHUNK = 2000            -- listings read per frame, so the game doesn't stall
local QUIET = 1.5             -- seconds without new data before the listings are read
local TREND_GAP = 3 * 3600    -- a scan this much older is kept to compare prices with

local ahOpen = false
local scan
local updates
local function valid(v)
 return type(v)=="number" and v>=0 and v<1e12
end
function ns.CanReadListings()
 local api=C_AuctionHouse
 return updates and type(api)=="table" and type(api.ReplicateItems)=="function"
  and type(api.GetNumReplicateItems)=="function" and type(api.GetReplicateItemInfo)=="function"
end

local function key()
	local realm = GetRealmName and GetRealmName() or "?"
	local faction = UnitFactionGroup and UnitFactionGroup("player") or "?"
	return tostring(realm) .. "-" .. tostring(faction)
end
ns.MarketKey = key

local function store()
	local m = ns.db.market
	local k = key()
	if type(m[k]) ~= "table" then m[k] = { prices = {}, t = 0 } end
	local s=m[k]
	if not valid(s.t) then s.t=0 end
	if not valid(s.asked) or s.asked>time() then s.asked=nil end
	return s
end

-- what a vendor pays for one (copper), if the game knows the item yet
function ns:VendorPrice(itemID)
	return self.VendorQuote(itemID)
end

-- one item's price (copper each), where it came from ("ah" or "vendor"), and the scan's age in
-- seconds (Auction House prices only); nil when neither is known
function ns:MarketPrice(itemID)
	if not (itemID and self.db) then return nil end
	if self.db.settings.priceSource ~= "vendor" then
		local s = self.db.market[key()]
		local p = type(s)=="table" and type(s.prices)=="table" and s.prices[itemID]
		if valid(p) and p > 0 then return p, "ah", valid(s.t) and s.t > 0 and (time() - s.t) or nil end
	end
	local v = self:VendorPrice(itemID)
	if v then return v, "vendor" end
	return nil
end

-- how an item's price moved since the scan before: change (0.12 = up 12%), seconds between the scans
function ns:PriceTrend(itemID)
	local s = self.db and self.db.market[key()]
	if type(s)~="table" or type(s.prices)~="table" or type(s.prev)~="table" then return end
	local now,before=s.prices[itemID],s.prev[itemID]
	if not (valid(now) and valid(before) and before>0 and valid(s.t) and valid(s.prevT)) then return end
	return (now-before)/before,s.t-s.prevT
end

-- "up 12%" / "down 8%" / "steady", coloured
function ns:TrendText(itemID)
	local change, gap = self:PriceTrend(itemID)
	if not change then return nil end
	local pct = math.floor(math.abs(change) * 100 + 0.5)
	if pct < 3 then return ns.Hex("faint") .. L["steady"] .. "|r" end
	return (change > 0 and (ns.Hex("good") .. string.format(L["up %d%%"], pct)) or (ns.Hex("bad") .. string.format(L["down %d%%"], pct)))
		.. "|r" .. ns.Hex("faint") .. " " .. string.format(L["since %s ago"], ns.FormatDuration(gap)) .. "|r"
end

-- the last scan on this realm and faction: time, listings read, items priced (nil if none)
function ns:MarketScanInfo()
	local s = self.db and self.db.market[key()]
	if not (type(s)=="table" and valid(s.t) and s.t>0) then return nil end
	return s.t,valid(s.listings) and math.floor(s.listings) or 0,valid(s.items) and math.floor(s.items) or 0
end

function ns:AuctionHouseOpen() return ahOpen end

-- is an item worth farming? "Best: Murloc Forager, 1 in 4 kills · 45s each" (nil when no chance counted)
function ns:ItemWorthText(itemID)
	local best, bestChance
	for _, id in ipairs(self:DroppersOf(itemID)) do
		local c = self:DropRate(itemID, id)
		if c and c > 0 and (not bestChance or c > bestChance) then best, bestChance = id, c end
	end
	if not best then return nil end
	local each = self:MarketPrice(itemID)
	local per = math.max(1, math.floor(1 / bestChance + 0.5))
	local name = self:NpcName(best) or (L["NPC "] .. best)
	local text = ns.Hex("faint") .. L["Best: "] .. "|r" .. name .. ns.Hex("faint") .. " · "
		.. (per == 1 and L["almost every kill"] or string.format(L["1 in %d kills"], per))
	if each then text = text .. " · " .. ns.Hex("money") .. string.format(L["%s each"], ns.MoneyText(each, true)) .. "|r" .. ns.Hex("faint")
		.. " · " .. string.format(L["~%s a kill"], ns.MoneyText(each * bestChance, true)) end
	return text .. "|r"
end

-- what one kill of a mob is worth on average: its drops (chance x price, for drops players
-- counted) and, separately, skinning it; nil when nothing it gives has a chance and a price
function ns:MobWorth(npcID)
	if not npcID then return nil end
	local loot, skin, any = 0, 0, false
	for _, itemID in ipairs(self:DropsOf(npcID)) do
		local chance = self:DropRate(itemID, npcID)
		local each = chance and self:MarketPrice(itemID)
		if each then loot = loot + chance * each; any = true end
	end
	for _, sk in ipairs(self.SkinsOf and self:SkinsOf(npcID) or {}) do
		local each = self:MarketPrice(sk[1])
		if each then skin = skin + sk[2] * each; any = true end
	end
	if not any then return nil end
	return loot, skin
end

---------------------------------------------------------------------------
-- Money as text: 12g 34s 56c (with the game's coin icons when it has them)
---------------------------------------------------------------------------
function ns.MoneyText(copper, plain)
	copper = math.floor((copper or 0) + 0.5)
	if not plain then
		local f = (C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString) or GetCoinTextureString
		if f then
			-- big amounts read better without the copper
			local shown = copper >= 10000 and copper - copper % 100 or copper
			local ok, txt = pcall(f, shown, 12)
			if ok and type(txt) == "string" and txt ~= "" then return txt end
		end
	end
	local g, s, c = math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100
	if g > 0 then return string.format("%dg %ds", g, s) end
	if s > 0 then return string.format("%ds %dc", s, c) end
	return string.format("%dc", c)
end

---------------------------------------------------------------------------
-- Scanning
---------------------------------------------------------------------------
local function finish(units, listings)
	local s = store()
	local prices, items = {}, 0
	for itemID, list in pairs(units) do
		-- list: { price, count, price, count, ... } -> sorted by price
		local pairsList = {}
		local total = 0
		for i = 1, #list, 2 do
			pairsList[#pairsList + 1] = { list[i], list[i + 1] }
			total = total + list[i + 1]
		end
		table.sort(pairsList, function(a, b) return a[1] < b[1] end)
		local want, got, price = math.max(1, total * SHARE), 0, nil
		for _, p in ipairs(pairsList) do
			got = got + p[2]
			price = p[1]
			if got >= want then break end
		end
		if price then
			prices[itemID] = math.floor(price + 0.5)
			items = items + 1
		end
	end
	scan = nil
	if items == 0 then
		ns.UpdateScanButton()
		ns:Print(L["The Auction House sent no listings. Try again in a few minutes."])
		return
	end
	-- the previous scan's prices stay for comparing (once a scan is at least 3 hours old), so prices
	-- show whether they've gone up or down
	if s.t and s.t > 0 and time() - s.t >= TREND_GAP and type(s.prices)=="table" then
		local prev = {}
		for id, p in pairs(s.prices) do if prices[id] then prev[id] = p end end
		s.prev, s.prevT = prev, s.t
	end
	s.prices, s.t, s.listings, s.items = prices, time(), listings, items
	ns.farmPriceRevision=(ns.farmPriceRevision or 0)+1
	if ns.ForgetFarmSpots then ns:ForgetFarmSpots() end
	ns.UpdateScanButton()
	ns:Print(string.format(L["Auction House scanned: %d listings, prices for %d items."], listings, items))
	if ns.UpdateGoldPanel then ns:UpdateGoldPanel() end
end

-- Every callback belongs to a single scan. Never publish partial listings
-- after a close, a timeout, a client error or a change of market.
local function cancel(job,msg)
 if not job or scan~=job then return end
 scan=nil
 ns.UpdateScanButton()
 if msg then ns:Print(msg) end
end
local failed="Auction scan interrupted. Previous prices are unchanged."
local function stage(job,fn)
 if scan~=job then return end
 if not ahOpen or job.api~=C_AuctionHouse or job.key~=key() or not ns.CanReadListings() then
  return cancel(job,failed)
 end
 local ok=pcall(fn,job)
 if not ok then cancel(job,failed) end
end
local function readListings(job)
 local n=job.api.GetNumReplicateItems()
 if not valid(n) or n%1~=0 then return cancel(job,failed) end
 local units,i={},0
 local function step()
  local stop=math.min(n,i+CHUNK)
  while i<stop do
   local _,_,count,_,_,_,_,_,_,buyout,_,_,_,_,_,_,id=job.api.GetReplicateItemInfo(i)
   if ns.ValidID(ns.clean(id)) and valid(ns.clean(count)) and count>0 and count%1==0
    and valid(ns.clean(buyout)) and buyout>0 then
    local list=units[id]
    if not list then list={};units[id]=list end
    list[#list+1]=buyout/count
    list[#list+1]=count
   end
   i=i+1
  end
  if job~=scan then return end
  if i<n then ns.After(0,function()stage(job,step)end) else finish(units,n) end
 end
 step()
end
local function received(job)
 job.last=GetTime()
 if job.waiting then return end
 job.waiting=true
 local function check()
  if scan~=job then return end
  if GetTime()-job.last<QUIET then ns.After(QUIET,check);return end
  job.reading=true
  stage(job,readListings)
 end
 ns.After(QUIET,check)
end

function ns:ScanAuctionHouse()
 if not ns.CanReadListings() then return self:Print(L["This client doesn't let add-ons scan the Auction House."]) end
 if not ahOpen then return self:Print(L["Open the Auction House first, then scan."]) end
 if scan then return self:Print(L["Already scanning the Auction House..."]) end
 local s=store()
 local wait=s.asked and (s.asked+SCAN_EVERY-time()) or 0
 if wait>0 then
  return self:Print(string.format(L["The game allows one full Auction House scan every 15 minutes: try again in %s."],ns.FormatDuration(wait)))
 end
 local job={api=C_AuctionHouse,key=key()}
 scan=job
 local old=s.asked
 s.asked=time()
 self:Print(L["Scanning the Auction House... (the game may pause for a moment)"])
 local ok,accepted=pcall(job.api.ReplicateItems)
 if not ok or accepted==false then
  if scan==job then s.asked=old;cancel(job,failed) end
  return
 end
 ns.UpdateScanButton()
 -- Keep the server cooldown on accepted requests, even without a reply.
 ns.After(45,function()
  if scan==job and not job.reading then cancel(job,"Auction scan timed out. Previous prices are unchanged.") end
 end)
end

-- a button on the Auction House window
local button
local function placeButton()
	local frame = AuctionHouseFrame or AuctionFrame
	if not frame or button then return end
	local T = ns.Theme
	button = T.Button(frame, L["Spotter: scan prices"], 150, 22, "primary")
	button:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", -4, 2)
	button:SetScript("OnClick", function() ns:ScanAuctionHouse() end)
	button:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(L["Market prices for Fantasy Glass Spotter"])
		GameTooltip:AddLine(L["Reads every listing at once, for gold per hour and item values. The game allows one full scan every 15 minutes."], 1, 1, 1, true)
		local t, _, items = ns:MarketScanInfo()
		if t then
			GameTooltip:AddLine(string.format(L["Last scan: %s ago, %d items"], ns.FormatDuration(time() - t), items), 0.6, 0.8, 1)
		else
			GameTooltip:AddLine(L["Not scanned yet on this realm"], 0.6, 0.8, 1)
		end
		GameTooltip:Show()
	end)
	button:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

function ns.UpdateScanButton()
	if not button then return end
	button:SetEnabled(scan == nil)
	button:SetText(scan and L["Scanning..."] or L["Spotter: scan prices"])
end

local f = CreateFrame("Frame")
local function listen(event)return ns.OptionalEvent(f,event) end
updates=listen("AUCTION_HOUSE_SHOW") and listen("AUCTION_HOUSE_CLOSED") and listen("REPLICATE_ITEM_LIST_UPDATE")
f:SetScript("OnEvent", function(_, event)
	if not ns.db then return end
	local ok, err = pcall(function()
		if event == "AUCTION_HOUSE_SHOW" then
			ahOpen = true
			if ns.CanReadListings() then placeButton() end
			ns.UpdateScanButton()
			local s = store()
			if ns.CanReadListings() and ns.db.settings.autoScan and (not s.t or time() - s.t > 3600) and not scan
				and (not s.asked or time() - s.asked >= SCAN_EVERY) then
				ns:ScanAuctionHouse()
			end
		elseif event == "AUCTION_HOUSE_CLOSED" then
			ahOpen = false
			cancel(scan)
		elseif event == "REPLICATE_ITEM_LIST_UPDATE" and scan and not scan.reading then
			received(scan)
		end
	end)
	if not ok then ns:LogError("market " .. event, err) end
end)
