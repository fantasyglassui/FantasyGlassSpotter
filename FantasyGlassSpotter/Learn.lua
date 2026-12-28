-- Fantasy Glass Spotter: learning from play
--   * a scan every 2 seconds looks at your target and nameplates again, so spots sharpen as you get closer
--   * patrols: a mob you walk beside (within 10 yards, out of combat) that covers 60+ yards becomes a
--     patrol line, drawn with the others, shared with the Spotter network and sent in Contribute data
--   * spots that look wrong: a database spot you've stood at 4 times, 10+ minutes apart, with nameplates
--     on and its mob never there, fades on your maps as "probably moved" and goes into Contribute data
-- Add-ons can't read an NPC's position, only yours, so everything here works from where you stand.

local ADDON, ns = ...
local L = ns.L

local SCAN_EVERY = 2
local SWEEP_EVERY = 5
local SAMPLE_YARDS = 12       -- a patrol sample when you've moved this far with the mob
local PATROL_MIN_YARDS = 60   -- how far a mob must walk to count as patrolling
local PATROL_IDLE = 40        -- seconds without seeing it before its path is finished
local PATROL_SAME_YARDS = 25  -- a path this close to a known one is the same patrol
local MAX_PATROLS = 4         -- learned paths kept per mob and map
local VISIT_YARDS = 20        -- standing this close to a spot is a visit
local VISIT_GAP = 600         -- visits count 10 minutes apart (a killed mob has time to come back)
local MOVED_VISITS = 4        -- visits without the mob before a spot looks moved
local SEEN_YARDS = 60         -- seeing the mob this close to a spot confirms it

local Learn = {}
ns.Learn = Learn

local function yards(mapID, x1, y1, x2, y2)
	local w, h = ns.MapYards(mapID)
	w, h = w or 1000, h or 667
	local dx, dy = (x1 - x2) * w, (y1 - y2) * h
	return math.sqrt(dx * dx + dy * dy)
end

---------------------------------------------------------------------------
-- patrols
---------------------------------------------------------------------------
local tracks = {} -- [guid] = { npc, map, pts = {x,y,...}, last, bad, span }

table.insert(ns.observeHooks, function(unit, guid, npcID, q, mapID, x, y)
	local t = tracks[guid]
	if t and t.map ~= mapID then t.bad = true end
	if q < 1 then return end -- only within 10 yards is your position close enough to the mob's
	if UnitAffectingCombat and UnitAffectingCombat(unit) then
		-- chasing or fleeing isn't patrolling
		if t then t.bad = true end
		return
	end
	if not t then
		t = { npc = npcID, map = mapID, pts = { x, y }, last = GetTime(), span = 0 }
		tracks[guid] = t
		return
	end
	t.last = GetTime()
	local n = #t.pts
	if yards(mapID, x, y, t.pts[n - 1], t.pts[n]) >= SAMPLE_YARDS then
		t.pts[n + 1], t.pts[n + 2] = x, y
		local d = yards(mapID, x, y, t.pts[1], t.pts[2])
		if d > t.span then t.span = d end
		if #t.pts > 120 then t.bad = true end
	end
end)

-- drop points that add nothing (within 3 yards of the straight line)
local function simplify(mapID, flat)
	local pts = {}
	for i = 1, #flat - 1, 2 do pts[#pts + 1] = { flat[i], flat[i + 1] } end
	if #pts <= 2 then return flat end
	local keep = { [1] = true, [#pts] = true }
	local w, h = ns.MapYards(mapID)
	w, h = w or 1000, h or 667
	local function rec(a, b)
		local ax, ay, bx, by = pts[a][1] * w, pts[a][2] * h, pts[b][1] * w, pts[b][2] * h
		local len = math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)
		local far, fd = nil, 0
		for i = a + 1, b - 1 do
			local px, py = pts[i][1] * w, pts[i][2] * h
			local d = len == 0 and math.sqrt((px - ax) ^ 2 + (py - ay) ^ 2) or math.abs((bx - ax) * (ay - py) - (ax - px) * (by - ay)) / len
			if d > fd then far, fd = i, d end
		end
		if far and fd > 3 then keep[far] = true; rec(a, far); rec(far, b) end
	end
	rec(1, #pts)
	local out = {}
	for i, p in ipairs(pts) do if keep[i] then out[#out + 1] = p[1]; out[#out + 1] = p[2] end end
	return out
end

-- how far a point is from a path (yards)
local function distToPath(mapID, x, y, flat)
	local best
	for i = 1, #flat - 3, 2 do
		local w, h = ns.MapYards(mapID)
		w, h = w or 1000, h or 667
		local ax, ay, bx, by = flat[i] * w, flat[i + 1] * h, flat[i + 2] * w, flat[i + 3] * h
		local px, py = x * w, y * h
		local vx, vy = bx - ax, by - ay
		local len2 = vx * vx + vy * vy
		local t = len2 > 0 and math.max(0, math.min(1, ((px - ax) * vx + (py - ay) * vy) / len2)) or 0
		local dx, dy = px - (ax + t * vx), py - (ay + t * vy)
		local d = math.sqrt(dx * dx + dy * dy)
		if not best or d < best then best = d end
	end
	return best or math.huge
end

local function pathLength(mapID, flat)
	local total = 0
	for i = 1, #flat - 3, 2 do total = total + yards(mapID, flat[i], flat[i + 1], flat[i + 2], flat[i + 3]) end
	return total
end

-- a learned patrol (flat x,y list, 0-1): merged with a matching one, else kept as a new path
-- opts: mine (you walked it), others (from another player), net (from the Spotter network)
function ns:AddPatrol(npcID, mapID, flat, opts)
	opts = opts or {}
	if #flat < 4 then return false end
	local all = self.db.patrols
	all[npcID] = all[npcID] or {}
	local list = all[npcID][mapID] or {}
	all[npcID][mapID] = list
	for _, known in ipairs(list) do
		local near = 0
		for i = 1, #flat - 1, 2 do
			if distToPath(mapID, flat[i], flat[i + 1], known.p) <= PATROL_SAME_YARDS then near = near + 1 end
		end
		if near >= (#flat / 2) * 0.8 then
			known.n = known.n + 1
			known.t = time()
			if opts.mine then known.mine = true end
			-- the longer walk shows more of the route
			if pathLength(mapID, flat) > pathLength(mapID, known.p) then known.p = flat end
			return false
		end
	end
	list[#list + 1] = { p = flat, n = 1, t = time(), mine = opts.mine or nil, others = opts.others or nil }
	if #list > MAX_PATROLS then
		local worst = 1
		for i, e in ipairs(list) do if e.n < list[worst].n or (e.n == list[worst].n and e.t < list[worst].t) then worst = i end end
		table.remove(list, worst)
	end
	if opts.mine and ns.Network then ns.Network.SharePatrol(npcID, mapID, flat) end
	self:Notify()
	return true
end

local function finishTracks(force)
	local now = GetTime()
	for guid, t in pairs(tracks) do
		if force or now - t.last > PATROL_IDLE then
			tracks[guid] = nil
			if not t.bad and #t.pts >= 8 and t.span >= PATROL_MIN_YARDS and ns.db.settings.record then
				ns:AddPatrol(t.npc, t.map, simplify(t.map, t.pts), { mine = true })
			end
		end
	end
end
Learn.FinishTracks = finishTracks

---------------------------------------------------------------------------
-- spots that look wrong
---------------------------------------------------------------------------
local index = {} -- [mapID] = { grid = { [cell] = { {npc, x, y, key}, ... } }, cw, ch }

local function spotKey(npcID, mapID, x, y)
	return npcID .. ":" .. mapID .. ":" .. math.floor(x * 1000 + 0.5) .. ":" .. math.floor(y * 1000 + 0.5)
end
Learn.SpotKey = spotKey

-- the database's spots on a map, for mobs that should always be there (not rares, bosses or friendly NPCs)
local RARE_OR_BOSS = { [2] = true, [3] = true, [4] = true }
local function mapIndex(mapID)
	local idx = index[mapID]
	if idx then return idx end
	local w, h = ns.MapYards(mapID)
	w, h = w or 1000, h or 667
	idx = { grid = {}, cw = 100 / w, ch = 100 / h }
	for id, b in pairs(ns.bundled or {}) do
		local flat = b[7][mapID]
		if flat and not b[5] and not RARE_OR_BOSS[b[4]] then
			for i = 1, #flat - 1, 2 do
				local x, y = flat[i] / 100, flat[i + 1] / 100
				local key = math.floor(x / idx.cw) * 10000 + math.floor(y / idx.ch)
				local cell = idx.grid[key]
				if not cell then cell = {}; idx.grid[key] = cell end
				cell[#cell + 1] = { id, x, y, spotKey(id, mapID, x, y) }
			end
		end
	end
	index={[mapID]=idx} -- only the active zone is queried by spot learning
	return idx
end

local function nearby(mapID, x, y, radius)
	local idx = mapIndex(mapID)
	local gx, gy = math.floor(x / idx.cw), math.floor(y / idx.ch)
	local out = {}
	for dx = -1, 1 do
		for dy = -1, 1 do
			local cell = idx.grid[(gx + dx) * 10000 + gy + dy]
			if cell then
				for _, s in ipairs(cell) do
					if yards(mapID, x, y, s[2], s[3]) <= radius then out[#out + 1] = s end
				end
			end
		end
	end
	return out
end

-- you can only miss a mob if you'd have seen its nameplate
local function canJudge()
	if not ns.db.settings.record or not ns.bundled then return false end
	if UnitIsDeadOrGhost and UnitIsDeadOrGhost("player") then return false end
	if UnitOnTaxi and UnitOnTaxi("player") then return false end
	if GetCVar and GetCVar("nameplateShowEnemies") ~= "1" then return false end
	return true
end

local function visit()
	if not canJudge() then return end
	local mapID, x, y = ns.PlayerMapPos()
	if not mapID then return end
	local absent, now = ns.db.absent, time()
	for _, s in ipairs(nearby(mapID, x, y, VISIT_YARDS)) do
		local e = absent[s[4]]
		if not e then
			e = { v = 0, t = 0 }
			absent[s[4]] = e
		end
		if not e.ok and now - e.t >= VISIT_GAP then
			-- give the mob a moment: it counts as missing only if it isn't seen on this visit
			e.pending = now
		end
	end
end

-- seeing a mob confirms its database spots around you
table.insert(ns.observeHooks, function(unit, guid, npcID, q, mapID, x, y)
	if not ns.bundled then return end
	local absent = ns.db.absent
	for _, s in ipairs(nearby(mapID, x, y, SEEN_YARDS)) do
		if s[1] == npcID then
			local e = absent[s[4]]
			if e then e.ok, e.pending, e.v = true, nil, 0 else absent[s[4]] = { v = 0, t = 0, ok = true } end
		end
	end
end)

-- a visit that ended without the mob showing up counts
local function settleVisits()
	local now = time()
	for key, e in pairs(ns.db.absent) do
		if e.pending and now - e.pending >= SWEEP_EVERY * 2 then
			e.pending = nil
			if not e.ok then e.v, e.t = e.v + 1, now end
		end
	end
end

function ns:SpotLooksMoved(npcID, mapID, x, y)
	if not next(self.db.absent) then return false,0 end
 local e = self.db.absent[spotKey(npcID, mapID, x, y)]
	return e ~= nil and not e.ok and e.v >= MOVED_VISITS, e and e.v or 0
end

-- every database spot that looks moved: { [npcID] = { [mapID] = { x1, y1, ... } } } (0-1)
function ns:MovedSpots()
	local out = {}
	for key, e in pairs(self.db.absent) do
		if not e.ok and e.v >= MOVED_VISITS then
			local id, m, x, y = key:match("^(%d+):(%d+):(%d+):(%d+)$")
			id, m = tonumber(id), tonumber(m)
			if id then
				out[id] = out[id] or {}
				out[id][m] = out[id][m] or {}
				local t = out[id][m]
				t[#t + 1] = tonumber(x) / 1000
				t[#t + 1] = tonumber(y) / 1000
			end
		end
	end
	return out
end

---------------------------------------------------------------------------
-- the scan
---------------------------------------------------------------------------
local scanAcc, sweepAcc = 0, 0
local plates={}
for i=1,40 do plates[i]="nameplate"..i end
local frame = CreateFrame("Frame")
ns.perfFrames = ns.perfFrames or {}
ns.perfFrames["patrol & spot learning"] = frame
frame:SetScript("OnUpdate", function(_, elapsed)
	if not ns.db or (ns.ScanPaused and ns:ScanPaused()) then return end
	scanAcc, sweepAcc = scanAcc + elapsed, sweepAcc + elapsed
	if scanAcc >= SCAN_EVERY then
		scanAcc = 0
		if UnitExists("target") then ns:RecordUnit("target") end
		for i = 1, 40 do
			local u = plates[i]
			if UnitExists(u) then ns:RecordUnit(u) end
		end
	end
	if sweepAcc >= SWEEP_EVERY then
		sweepAcc = 0
		local ok, err = pcall(function()
			finishTracks(false)
			settleVisits()
			visit()
		end)
		if not ok then ns:LogError("learning", err) end
	end
end)

-- the database loads on demand: rebuild the spot index then
ns:OnChange(function() if ns.bundled and not Learn.indexedFor then Learn.indexedFor = ns.bundled; wipe(index) end end)
function Learn.ResetIndex() wipe(index) end
Learn.Visit, Learn.Settle = visit, settleVisits
