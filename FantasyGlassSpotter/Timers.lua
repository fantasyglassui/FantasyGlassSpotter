-- Fantasy Glass Spotter: kills, respawn timers, spawn age, and rare detection (vignettes)

local ADDON, ns = ...
local L = ns.L
local clean = ns.clean
local KILL_RADIUS = 80   -- yards: a kill this close to a spawn point counts for it
local band = bit and bit.band

---------------------------------------------------------------------------
-- Time helpers
---------------------------------------------------------------------------
local function now() return (GetServerTime and GetServerTime()) or time() end
ns.Now = now

function ns.FormatDuration(sec)
	sec = math.max(0, math.floor(sec + 0.5))
	if sec < 60 then return sec .. "s" end
	if sec < 3600 then return math.floor(sec / 60) .. "m" end
	local h = math.floor(sec / 3600)
	local m = math.floor((sec % 3600) / 60)
	if h >= 48 then return math.floor(h / 24) .. "d" end
	return m > 0 and (h .. "h " .. m .. "m") or (h .. "h")
end

-- When a creature spawned, read from its GUID (estimated; the low 23 bits of the
-- spawn ID hold the server time of the spawn). Returns spawnTime, ageSeconds.
function ns.SpawnTimeFromGUID(guid)
	guid = clean(guid)
	if type(guid) ~= "string" or not band then return nil end
	local unitType, _, _, _, _, _, spawnUID = strsplit("-", guid)
	if (unitType ~= "Creature" and unitType ~= "Vehicle") or not spawnUID or #spawnUID < 6 then return nil end
	local low = tonumber(spawnUID:sub(5), 16)
	if not low then return nil end
	local t0 = now()
	local t = t0 - (t0 % 8388608) + band(low, 0x7fffff)
	if t > t0 then t = t - 8388607 end
	local age = t0 - t
	if age < 0 or age > 3 * 86400 then return nil end
	return t, age
end

function ns:AlertSuffix(guid)
	local _, age = ns.SpawnTimeFromGUID(guid)
	return age and (L[" (spawned "] .. ns.FormatDuration(age) .. L[" ago)"]) or ""
end

local function dist(mapID, x1, y1, x2, y2)
	local w, h = ns.MapYards(mapID)
	if not w then return math.sqrt((x1 - x2) ^ 2 + (y1 - y2) ^ 2) * 1000 end
	return math.sqrt(((x1 - x2) * w) ^ 2 + ((y1 - y2) * h) ^ 2)
end

---------------------------------------------------------------------------
-- Kills
---------------------------------------------------------------------------
-- Keep group reports out of the local samples and automatic route decisions.
local reports,reportRing,cursor={},{},1
local function groupReport(id)
 local r=reports[id]
 if r and now()>=r.t and now()-r.t<86400 then return r end
end
local killedGUID, killRing, killCursor = {}, {}, 1

function ns:RecordKill(npcID, mapID, x, y, t, guid, shared)
	if not (self.ValidID(npcID) and self.ValidID(mapID) and self.ValidCoordinate(x) and self.ValidCoordinate(y)) then return end
 if shared then
  if type(t)~="number" or not (t>=now()-86400 and t<=now()+60 and t%1==0) then return end
  if reports[npcID] and reports[npcID].t>=t then return end
  if not reports[npcID] then
   local old=reportRing[cursor]; if old then reports[old]=nil end
   reportRing[cursor]=npcID;cursor=cursor%256+1
  end
  reports[npcID]={t=t,m=mapID,x=x,y=y}
  return
 end
 if guid then
		if killedGUID[guid] then return end
		local old=killRing[killCursor]; if old then killedGUID[old]=nil end
        killRing[killCursor]=guid; killCursor=killCursor%20000+1
        killedGUID[guid] = true
	end
	t = t or now()
	local list = self.db.kills[npcID] or {}
	-- skip duplicates (e.g. the same kill shared by a party member)
	for _, k in ipairs(list) do
		if k.m == mapID and math.abs(k.t - t) < 20 and dist(mapID, k.x, k.y, x, y) < KILL_RADIUS then return end
	end
	list[#list + 1] = { t = t, m = mapID, x = x, y = y, verified = true }
	while #list > 12 do table.remove(list, 1) end
	self.db.kills[npcID] = list
	if not shared and self.farmSession then self.farmSession.kills = self.farmSession.kills + 1 end
	if not shared and self.Share then self.Share.BroadcastKill(npcID, mapID, x, y, t) end
	self:Notify()
end

-- most recent kill near a point
function ns:LastKillNear(npcID, mapID, x, y)
	local best
	for _, k in ipairs(self.db.kills[npcID] or {}) do
		if k.m == mapID and dist(mapID, k.x, k.y, x, y) <= KILL_RADIUS and (not best or k.t > best.t) then best = k end
	end
	return best
end

function ns:LastKill(npcID)
	local best
	for _, k in ipairs(self.db.kills[npcID] or {}) do
		if not best or k.t > best.t then best = k end
	end
	return best
end

-- median measured respawn time, and how many measurements: yours first, then the Spotter network's,
-- then the measurements bundled with the data (Community.lua)
function ns:RespawnEstimate(npcID)
	local own, n = self:OwnRespawn(npcID)
	if own then return own, n end
	if self.Network then
		local secs, count = self.Network.Respawn(npcID)
		if secs then return secs, count end
	end
	local c = self.communityRespawn and self.communityRespawn[npcID]
	if c then return c[1], c[2] end
	return nil, 0
end

-- your own measurements only
function ns:OwnRespawn(npcID)
	local samples = self.db.respawn[npcID]
	if not samples or #samples == 0 then return nil, 0 end
	local s = {}
	for i, v in ipairs(samples) do s[i] = v end
	table.sort(s)
	local mid = math.floor((#s + 1) / 2)
	local med = (#s % 2 == 1) and s[mid] or (s[mid] + s[mid + 1]) / 2
	return med, #s
end

-- Local estimates use only measurements associated with nearby kill positions.
function ns:LocalRespawnEstimate(npcID,mapID,x,y)
 local values={}
 for _,s in ipairs((self.db.localRespawn or {})[npcID] or {}) do
  if type(s)=='table' and s.m==mapID and self.ValidCoordinate(s.x) and self.ValidCoordinate(s.y) and type(s.v)=='number' and s.v>=15 and s.v<=172800 and dist(mapID,s.x,s.y,x,y)<=KILL_RADIUS then values[#values+1]=s.v end
 end
 table.sort(values); local n=#values; if n==0 then return nil,0 end
 local function median()
  return (values[math.floor((n+1)/2)]+values[math.ceil((n+1)/2)])/2
 end
 local estimate=median()
 for i,v in ipairs(values) do values[i]=math.abs(v-estimate) end
 table.sort(values)
 return estimate,n,median()
end
-- For a spawn point: "killed 4m ago", and whether it's probably still down.
-- returns text or nil, probablyDown(bool)
function ns:PointStatus(npcID, mapID, x, y)
	local k = self:LastKillNear(npcID, mapID, x, y)
	if not k then
  local report=groupReport(npcID)
  if report and report.m==mapID and dist(mapID,report.x,report.y,x,y)<=KILL_RADIUS then
   return L["Group member killed it "] .. ns.FormatDuration(now()-report.t) .. L[" ago"], false
  end
  return nil,false
 end
	local since = now() - k.t
	if since < 0 or since > 86400 then return nil, false end
	local est, count, spread = self:LocalRespawnEstimate(npcID,mapID,x,y)
	local text = L["Killed here "] .. ns.FormatDuration(since) .. L[" ago"]
	if k.verified == false then return text, false end
	-- this spot's own timings when there are enough, else the mob's usual respawn
	if count >= 3 and spread and spread > est * .35 then return text .. L[", respawn varies here"], false end
	if count < 3 then est = self:RespawnEstimate(npcID) end
	if est then
		local left = est - since
		if left > 0 then
			return text .. L[", back in ~"] .. ns.FormatDuration(left), true
		end
		return text .. L[", should be back"], false
	end
	return text, false
end

-- one-line summary for the detail panel
function ns:TimerSummary(npcID)
	local parts = {}
	local est, n = self:RespawnEstimate(npcID)
	if est then parts[#parts + 1] = L["Respawn ~"] .. ns.FormatDuration(est) .. " (" .. n .. L[" measured)"] end
	local k = self:LastKill(npcID)
	if k and now() - k.t < 86400 then parts[#parts + 1] = L["last kill "] .. ns.FormatDuration(now() - k.t) .. L[" ago"] end
	if #parts == 0 then return nil end
	return table.concat(parts, "  -  ")
end

-- a newly seen spawn after a kill nearby = one respawn measurement
table.insert(ns.sightingHooks, function(npcID, guid, name, mapID, x, y)
	local spawnT = ns.SpawnTimeFromGUID(guid)
	if not spawnT then return end
	local best
	for _, k in ipairs(ns.db.kills[npcID] or {}) do
		if k.verified ~= false and k.m == mapID and k.t < spawnT and dist(mapID, k.x, k.y, x, y) <= KILL_RADIUS * 1.5
			and (not best or k.t > best.t) then best = k end
	end
	if not best or best.used then return end
	local sample = spawnT - best.t
	if sample < 15 or sample > 2 * 86400 then return end
	local samples = ns.db.respawn[npcID] or {}
	samples[#samples + 1] = math.floor(sample)
	while #samples > 20 do table.remove(samples, 1) end
	ns.db.respawn[npcID] = samples
 if type(ns.db.localRespawn)~='table' then ns.db.localRespawn={} end
 local localSamples=ns.db.localRespawn[npcID] or {}; ns.db.localRespawn[npcID]=localSamples
 localSamples[#localSamples+1]={m=best.m,x=best.x,y=best.y,v=math.floor(sample),verified=true}
 while #localSamples>60 do table.remove(localSamples,1) end
	best.used = true
 if ns.Network then ns.Network.ShareRespawn(npcID) end
end)

local function checkDead(unit)
	if not UnitExists(unit) then return end
	local dead = clean(UnitIsDead(unit))
	if dead ~= true then return end
	local guid = clean(UnitGUID(unit))
	local npcID = ns.NpcIDFromGUID(guid)
	if not npcID or killedGUID[guid] then return end
	local mapID, x, y = ns.PlayerMapPos()
	if mapID then ns:RecordKill(npcID, mapID, x, y, nil, guid) end
end

---------------------------------------------------------------------------
-- Rares: one place every rare sighting goes through (markers, nameplates,
-- party). Handles the alert mode, the per-rare cooldown and the rare log.
---------------------------------------------------------------------------
local LOG_MAX = 300
local LOG_MERGE = 120 -- seconds: the same rare seen again within this updates its entry

-- source: "marker" (rare marker / vignette), "nameplate", or "party:<name>"
function ns:RareSeen(npcID, name, mapID, x, y, guid, source)
	local t = now()
	name = name or self:NpcName(npcID) or (L["NPC "] .. npcID)

	-- rare log
	local log = self.db.rareLog
	local last = log[1]
	if last and last.id == npcID and t - last.t < LOG_MERGE then
		last.t, last.m, last.x, last.y = t, mapID, x, y
		if source == "marker" then last.src = source end
	else
		table.insert(log, 1, { id = npcID, name = name, t = t, m = mapID, x = x, y = y, src = source })
		if self.CountRareHour then self:CountRareHour(npcID, t) end
		while #log > LOG_MAX do table.remove(log) end
	end

	if self.FireAPI then self:FireAPI("RARE_SPOTTED", npcID, name, mapID, x, y, source) end

	-- alert, by mode and cooldown (tracked mobs have their own alert)
	local s = self.db.settings
	if self.db.tracked[npcID] then self:Notify(); return end
	local mode = s.rareAlerts or "all"
	local wanted = mode == "all" or (mode == "watchlist" and self.db.watchlist[npcID])
	if wanted then
		local cd = (s.rareCooldown or 10) * 60
		local lastAlert = self.db.rareAlerted[npcID]
		if not lastAlert or t - lastAlert >= cd then
			self.db.rareAlerted[npcID] = t
			local where = string.format("%s (%.1f, %.1f)", ns.GetMapName(mapID), x * 100, y * 100)
			local by = source and source:match("^party:(.+)")
			local text = by and string.format(L["%s spotted rare %s in %s"], by, name, where)
				or string.format(L["Rare: %s in %s%s"], name, where, guid and ns:AlertSuffix(guid) or "")
			self:Alert(nil, npcID, text, { kind = by and "group" or "rare", guid = guid, name = name, mapID = mapID, x = x, y = y,
				label = by and string.format(L["Rare, spotted by %s"], by) or nil })
		end
	end
	self:Notify()
end

function ns:ToggleWatch(npcID)
	local w = self.db.watchlist
	w[npcID] = not w[npcID] or nil
	local info = self:MobInfo(npcID)
	self:Print((w[npcID] and L["Watching "] or L["Stopped watching "]) .. (info and info.name or npcID)
		.. ((w[npcID] and (self.db.settings.rareAlerts or "all") ~= "watchlist") and L[" (set rare alerts to Watchlist to only hear about watched rares)"] or ""))
	self:Notify()
end

-- rares seen by nameplate / target count too
table.insert(ns.sightingHooks, function(npcID, guid, name, mapID, x, y, class)
	if class == "rare-marker" then return end -- handled by the marker scan
	local info = ns:MobInfo(npcID)
	if ns:IsRareClass(class) or (info and ns:IsRareClass(info.class)) then
		ns:RareSeen(npcID, name, mapID, x, y, guid, "nameplate")
	end
end)

---------------------------------------------------------------------------
-- Live rare markers (vignettes): current positions while visible
---------------------------------------------------------------------------
ns.liveRares = {}   -- [vignetteGUID] = { id, name, m, x, y, atlas, t }
local seenVignette = {}

local function scanVignettes()
	local V = C_VignetteInfo
	local live = ns.liveRares
	if not ns.db.settings.vignettes or not V or not V.GetVignettes then
		if next(live) then wipe(live); if ns.MarkMapDirty then ns:MarkMapDirty() end end
		return
	end
	local mapID = C_Map.GetBestMapForUnit("player")
	local present = {}
	local changed = false
	for _, vg in ipairs(V.GetVignettes() or {}) do
		local info = V.GetVignetteInfo(vg)
		local guid = info and clean(info.objectGUID)
		local npcID = ns.NpcIDFromGUID(guid)
		if npcID and mapID then
			local pos = V.GetVignettePosition and V.GetVignettePosition(vg, mapID)
			local x, y
			if pos then x, y = pos:GetXY() end
			x, y = clean(x), clean(y)
			if x and y then
				present[vg] = true
				local name = clean(info.name) or ns:NpcName(npcID) or (L["NPC "] .. npcID)
				local e = live[vg]
				if not e or e.x ~= x or e.y ~= y or e.m ~= mapID then
					live[vg] = { id = npcID, name = name, m = mapID, x = x, y = y, atlas = clean(info.atlasName), t = now(), guid = guid }
					changed = true
				end
				if not seenVignette[vg] then
					seenVignette[vg] = true
					if not ns:SeenGUID(guid) then
						ns:MarkSeen(guid)
						-- marker positions are the mob's real position, better than ours
						if ns.db.settings.record then ns:AddSighting(npcID, mapID, x, y, { name = name, q = 2 }) end
						ns:RunSightingHooks(npcID, guid, name, mapID, x, y, "rare-marker")
					end
					if ns.db.tracked[npcID] then
						ns:Alert(guid, npcID, string.format(L["%s spotted at %.1f, %.1f!%s"], name, x * 100, y * 100, ns:AlertSuffix(guid)),
							{ kind = "tracked", guid = guid, name = name, mapID = mapID, x = x, y = y })
					end
					ns:RareSeen(npcID, name, mapID, x, y, guid, "marker")
				end
			end
		end
	end
	for vg in pairs(live) do
		if not present[vg] then live[vg] = nil; changed = true end
	end
	if changed and ns.MarkMapDirty then ns:MarkMapDirty() end
end
ns.ScanVignettes = scanVignettes

-- rares move: poll positions once a second while any marker is up
local poll = CreateFrame("Frame")
local pollT = 0
ns.perfFrames = ns.perfFrames or {}
ns.perfFrames["rare markers"] = poll
poll:SetScript("OnUpdate", function(_, elapsed)
	pollT = pollT + elapsed
	if pollT < 1 then return end
	pollT = 0
	if ns.db and next(ns.liveRares) then
		local ok, err = pcall(scanVignettes)
		if not ok then ns:LogError("rare markers", err) end
	end
end)

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(self, event, unit)
	if event == "PLAYER_LOGIN" then
		self:RegisterEvent("UNIT_HEALTH")
		self:RegisterEvent("PLAYER_TARGET_CHANGED")
		-- these may not exist on every client. (The combat log is off-limits to add-ons on
		-- this client: registering for it triggers WoW's "blocked action" warning.)
		pcall(self.RegisterEvent, self, "VIGNETTES_UPDATED")
		pcall(self.RegisterEvent, self, "VIGNETTE_MINIMAP_UPDATED")
		return
	end
	if event == "UNIT_HEALTH" then
		if unit == "target" or (type(unit) == "string" and unit:find("^nameplate")) then
			local ok, err = pcall(checkDead, unit)
			if not ok then ns:LogError("kill check", err) end
		end
	elseif event == "PLAYER_TARGET_CHANGED" then
		local ok, err = pcall(checkDead, "target")
		if not ok then ns:LogError("kill check", err) end
	elseif event == "VIGNETTES_UPDATED" or event == "VIGNETTE_MINIMAP_UPDATED" then
		local ok, err = pcall(scanVignettes)
		if not ok then ns:LogError("rare markers", err) end
	end
end)
