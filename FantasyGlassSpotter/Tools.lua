-- Fantasy Glass Spotter: keeping it light, and knowing how it's doing
-- Pausing the scan where there's nothing to farm (dungeons, battlegrounds, cities), /fgs perf
-- (memory and what costs time), settings for one character, and a data health report (zones
-- where the data is thin, so you know where your recordings help most).

local ADDON, ns = ...
local L = ns.L

---------------------------------------------------------------------------
-- Pause the scan in dungeons, raids, battlegrounds, arenas and cities
---------------------------------------------------------------------------
local paused, pauseWhy = false, nil

local function where()
	if IsInInstance then
		local ok, inside, kind = pcall(IsInInstance)
		if ok and inside then
			if kind == "pvp" or kind == "arena" then return "battleground" end
			return "instance"
		end
	end
	if IsResting then
		local ok, resting = pcall(IsResting)
		if ok and resting then return "city" end
	end
	return nil
end

local function update()
	if not ns.db then return end
	local why = ns.db.settings.pauseScan and where() or nil
	local was = paused
	paused, pauseWhy = why ~= nil, why
	if paused ~= was and ns.db.settings.pauseScan and ns.debugPause then
		ns:Print(paused and (L["Scanning paused: "] .. why) or L["Scanning again."])
	end
end
ns.UpdateScanPause = update

-- true while recording and scanning nameplates is paused (and why: instance, battleground or city)
function ns:ScanPaused()
	return paused, pauseWhy
end

local pauser = CreateFrame("Frame")
for _, e in ipairs({ "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "PLAYER_UPDATE_RESTING" }) do
	pcall(pauser.RegisterEvent, pauser, e)
end
pauser:SetScript("OnEvent", function()
	local ok, err = pcall(update)
	if not ok then ns:LogError("scan pause", err) end
end)

---------------------------------------------------------------------------
-- Settings for this character only
---------------------------------------------------------------------------
local function charKey()
	local name = UnitName and UnitName("player") or "?"
	local realm = GetRealmName and GetRealmName() or "?"
	return tostring(name) .. "-" .. tostring(realm)
end

local function copy(v)
	if type(v) ~= "table" then return v end
	local t = {}
	for k, x in pairs(v) do t[k] = copy(x) end
	return t
end

-- the shared settings while this character uses its own (put back before the game saves)
local shared
local incomplete={}

function ns:UsesCharacterSettings() return shared ~= nil end

function ns:OtherSettings()
 if shared then return shared end
 local own=self.db.charSettings
 local key=charKey()
 local target=type(own)=="table" and own[key] or nil
 if type(target)=="table" then return target end
 if (type(own)=="table" and own[key]~=nil) or
    (type(self.db.charSettingsOn)=="table" and self.db.charSettingsOn[key]==true) then return incomplete end
 return self.db.settings
end

function ns:UseCharacterSettings(on)
	local db = self.db
	local key = charKey()
	db.charSettings = type(db.charSettings)=="table" and db.charSettings or {}
	if on and not shared then
		local own = db.charSettings[key]
		-- A new character starts with the displayed account values. An older
		-- character never acquires account permissions it did not have.
		if self:OtherSettings()==db.settings then
			own=copy(db.settings)
		else
			if type(own)~="table" then own={} end
			for k,v in pairs(db.settings) do
				if own[k]==nil and not self.IsPermission(k) then own[k]=copy(v) end
			end
		end
		self.NormalizeSettings(own,true)
		db.charSettings[key]=own
		shared = db.settings
		db.settings = own
		db.charSettingsOn = type(db.charSettingsOn)=="table" and db.charSettingsOn or {}
		db.charSettingsOn[key] = true
	elseif not on and shared then
		if type(db.charSettingsOn)=="table" then db.charSettingsOn[key] = nil end
		db.settings = shared
		shared = nil
	else
		return
	end
	update()
 if self.InterfaceScopeChanged then self:InterfaceScopeChanged() end
	self:Notify()
end

-- at login: switch to this character's settings if it has its own
function ns:LoadCharacterSettings()
	local key = charKey()
	local on = type(self.db.charSettingsOn)=="table" and self.db.charSettingsOn[key]
	if on==true and not shared then self:UseCharacterSettings(true) end
end

-- Close the session and restore account settings in one logout handler.
-- Separate frames can otherwise archive under the wrong recording policy.
local closeFarm
function ns.SetFarmLogoutHandler(fn) closeFarm=fn end
local saver = CreateFrame("Frame")
saver:RegisterEvent("PLAYER_LOGIN")
saver:RegisterEvent("PLAYER_LOGOUT")
saver:SetScript("OnEvent", function(_, event)
	if not ns.db then return end
	if event == "PLAYER_LOGIN" then
		local ok, err = pcall(ns.LoadCharacterSettings, ns)
		if not ok then ns:LogError("character settings", err) end
		update()
	else
		local ok,err=true
		if closeFarm and ns.farmSession then ok,err=pcall(closeFarm) end
		-- Restore even when a provider or a checkpoint fails during close.
		if shared then
			ns.db.settings=shared
			shared=nil
		end
		if not ok then
			ns.farmSession=nil
			ns:LogError("farm PLAYER_LOGOUT",err)
		end
	end
end)

---------------------------------------------------------------------------
-- /fgs perf: memory, and how long the busy parts take
---------------------------------------------------------------------------
local PERF_SECONDS = 30
local timed = {}       -- [name] = { calls, ms, max }
local restore = {}

local function clock() return debugprofilestop and debugprofilestop() or (GetTime() * 1000) end

local function wrap(name, fn)
	local st = { calls = 0, ms = 0, max = 0 }
	timed[name] = st
	return function(...)
		local t0 = clock()
		local a, b, c, d = fn(...)
		local dt = clock() - t0
		st.calls, st.ms = st.calls + 1, st.ms + dt
		if dt > st.max then st.max = dt end
		return a, b, c, d
	end
end

-- frames that run every frame or two register here (Learn, minimap pins, rare markers, route)
ns.perfFrames = ns.perfFrames or {}

local METHODS = { "RefreshWorldMap", "RecordUnit", "AddSighting", "ScanAuctionHouse", "BestFarmSpots", "BestGatherSpots", "RefreshList" }

local function memoryKB()
	if not (UpdateAddOnMemoryUsage and GetAddOnMemoryUsage) then return nil end
	pcall(UpdateAddOnMemoryUsage)
	local ok, main = pcall(GetAddOnMemoryUsage, "FantasyGlassSpotter")
	local ok2, data = pcall(GetAddOnMemoryUsage, "FantasyGlassSpotter_Data")
	return ok and main or nil, ok2 and data or nil
end

local function count(t) local n = 0; for _ in pairs(t or {}) do n = n + 1 end return n end

function ns:PerfReport(seconds)
	local lines = {}
	local main, data = memoryKB()
	if main then
		lines[#lines + 1] = string.format(L["Memory: %.1f MB (spawn database %s)"], (main + (data or 0)) / 1024,
			data and data > 0 and string.format("%.1f MB", data / 1024) or L["not loaded"])
	end
	local db = self.db
	lines[#lines + 1] = string.format(L["Saved: %d mobs you recorded, %d kills, %d rare sightings, %d farming sessions"],
		count(db.mobs), count(db.kills), #db.rareLog, #db.goldHistory)
	local list = {}
	for name, st in pairs(timed) do if st.calls > 0 then list[#list + 1] = { name, st } end end
	table.sort(list, function(a, b) return a[2].ms > b[2].ms end)
	local total = 0
	for _, e in ipairs(list) do total = total + e[2].ms end
	if seconds and seconds > 0 then
		lines[#lines + 1] = string.format(L["Time used: %.2f ms a second (%.3f%% of a 60 fps frame budget)"], total / seconds, total / seconds / 1000 * 100)
	end
	for i, e in ipairs(list) do
		if i > 8 then break end
		local st = e[2]
		lines[#lines + 1] = string.format("  %s: %d %s, %.1f ms (%s %.2f ms)", e[1], st.calls, L["calls"], st.ms, L["longest"], st.max)
	end
	if #list == 0 and seconds then lines[#lines + 1] = L["  Nothing ran while measuring."] end
	return lines
end

function ns:StartPerf(seconds)
	if self.perfRunning then self:Print(L["Already measuring..."]); return end
	seconds = seconds or PERF_SECONDS
	self.perfRunning = true
	wipe(timed)
	for _, m in ipairs(METHODS) do
		local fn = rawget(self, m)
		if type(fn) == "function" then restore[#restore + 1] = { self, m, fn }; self[m] = wrap(m, fn) end
	end
	for name, frame in pairs(self.perfFrames) do
		local fn = frame:GetScript("OnUpdate")
		if fn then
			local w = wrap(name, fn)
			frame:SetScript("OnUpdate", w)
			restore[#restore + 1] = { frame, "OnUpdate", fn, true }
		end
	end
	self:Print(string.format(L["Measuring for %d seconds. Play normally..."], seconds))
	ns.After(seconds, function() ns:StopPerf(seconds) end)
end

function ns:StopPerf(seconds)
	if not self.perfRunning then return end
	self.perfRunning = nil
	for _, r in ipairs(restore) do
		if r[4] then r[1]:SetScript("OnUpdate", r[3]) else r[1][r[2]] = r[3] end
	end
	wipe(restore)
	self:Print(L["Performance:"])
	for _, line in ipairs(self:PerfReport(seconds)) do self:Print(line) end
end

---------------------------------------------------------------------------
-- Data health: zones where Spotter knows little
---------------------------------------------------------------------------
local MIN_MOBS = 5

function ns:DataHealth()
	if not self:EnsureData() then return {} end
	local zones = {}
	local function zone(m)
		local z = zones[m]
		if not z then z = { mapID = m, mobs = 0, spots = 0, chances = 0, timed = 0, recorded = 0 }; zones[m] = z end
		return z
	end
	for npcID in pairs(self.bundled) do
		local maps = self:MapsFor(npcID)
		if next(maps) then
			local chance = false
			for _, itemID in ipairs(self:DropsOf(npcID)) do
				if self:DropRate(itemID, npcID) then chance = true; break end
			end
			local respawn = self:RespawnEstimate(npcID) ~= nil
			for m in pairs(maps) do
				local z = zone(m)
				z.mobs = z.mobs + 1
				z.spots = z.spots + #self:PointsFor(npcID, m)
				if chance then z.chances = z.chances + 1 end
				if respawn then z.timed = z.timed + 1 end
				local mine = self.db.mobs[npcID]
				if mine and mine.maps[m] then z.recorded = z.recorded + 1 end
			end
		end
	end
	local out = {}
	for _, z in pairs(zones) do
		if z.mobs >= MIN_MOBS then
			z.name = self.GetMapName(z.mapID)
			z.perMob = z.spots / z.mobs
			z.chanceShare = z.chances / z.mobs
			z.timedShare = z.timed / z.mobs
			-- 0 = nothing known, 1 = good: spots (3 a mob is plenty), drop chances, respawn times
			z.score = math.min(1, z.perMob / 3) * 0.5 + z.chanceShare * 0.35 + z.timedShare * 0.15
			out[#out + 1] = z
		end
	end
	table.sort(out, function(a, b) if a.score ~= b.score then return a.score < b.score end return a.name < b.name end)
	return out
end

function ns:HealthLine(z)
	local thin = {}
	if z.perMob < 1.5 then thin[#thin + 1] = L["few spawn spots"] end
	if z.chanceShare < 0.25 then thin[#thin + 1] = L["few drop chances"] end
	if z.timedShare < 0.1 then thin[#thin + 1] = L["few respawn times"] end
	return string.format(L["%s: %d mobs, %.1f spots each, %d%% with drop chances, %d%% with respawn times"], z.name, z.mobs, z.perMob,
		math.floor(z.chanceShare * 100 + 0.5), math.floor(z.timedShare * 100 + 0.5))
		.. (#thin > 0 and (ns.Hex("bad") .. "  (" .. table.concat(thin, ", ") .. ")|r") or "")
end

function ns:PrintDataHealth(all)
	local list = self:DataHealth()
	if #list == 0 then self:Print(L["No spawn data loaded."]); return end
	if all then
		local lines = {}
		for _, z in ipairs(list) do lines[#lines + 1] = (self:HealthLine(z):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
		self:ShowCopyText(L["Data health, thinnest first"], table.concat(lines, "\n"),
			L["Zones where your recordings help most come first. Spend time there with recording on, and send your data with Contribute."])
		return
	end
	self:Print(L["Zones with the thinnest data (your recordings help most here):"])
	for i = 1, math.min(8, #list) do self:Print("  " .. self:HealthLine(list[i])) end
	self:Print(L["Every zone: /fgs health all"])
end
