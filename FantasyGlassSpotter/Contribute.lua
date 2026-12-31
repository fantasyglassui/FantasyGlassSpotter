-- Fantasy Glass Spotter: contribute data
-- Opt-in: makes a code with what your recordings add to the bundled database (mobs it doesn't know,
-- spawn spots it doesn't have, measured respawn times). Nothing is sent anywhere: you paste the code
-- into a form on GitHub yourself, and good spots are added to the next release for everyone.

local ADDON, ns = ...
local L = ns.L

ns.CONTRIBUTE_URL = "https://spotter.fantasyglassui.com/#send" -- the Spotter website's Send your data page
local CODE = "FGSC1"

local function safeName(s)
	-- spaces become "_" so the code is one unbroken word (easy to copy, and whitespace can't split it)
	return (tostring(s or ""):gsub("[=~:;|,%^\r\n_]", " "):gsub("%s", "_"))
end

-- returns code, stats { mobs, newMobs, spots, respawns } (code is nil when there is nothing to add)
function ns:ContributionCode()
	self:EnsureData()
	local parts = { CODE, "v=" .. tostring(self.version), "loc=" .. tostring(GetLocale and GetLocale() or "?") }
	local stats = { mobs = 0, newMobs = 0, spots = 0, respawns = 0, patrols = 0, moved = 0, confirmed = 0, drops = 0, skins = 0, levels = 0, nodeSpots = 0, nodeConfirmed = 0, nodeRespawns = 0 }
	local ids = {}
	for id in pairs(self.db.mobs) do ids[#ids + 1] = id end
	table.sort(ids)
	for _, id in ipairs(ids) do
		local mob = self.db.mobs[id]
		local known = self.bundled and self.bundled[id]
		local maps = {}
		for mapID, pts in pairs(mob.maps) do
			local list = {}
			if not ns.IsSpotMap(mapID) then pts = {} end -- older saved spots on a continent map stay out
			for _, p in ipairs(pts) do
				if (p.mine or not p.others or (p.net or 0) >= 1) and self:IsNewSpot(id, mapID, p) then
					list[#list + 1] = string.format("%d.%d.%d", math.floor(p.x * 1000 + 0.5), math.floor(p.y * 1000 + 0.5), math.min(p.n or 1, 99))
				end
			end
			if #list > 0 then
				table.sort(list)
				maps[#maps + 1] = mapID .. ":" .. table.concat(list, ",")
				stats.spots = stats.spots + #list
			end
		end
		if #maps > 0 then
			table.sort(maps)
			local head = id .. "=" .. safeName(mob.name) .. "^" .. (mob.minLevel or 0) .. "^" .. (mob.maxLevel or 0) .. "^" .. safeName(mob.class or "")
			parts[#parts + 1] = head .. "~" .. table.concat(maps, "~")
			stats.mobs = stats.mobs + 1
			if not known then stats.newMobs = stats.newMobs + 1 end
		end
	end
	-- patrols you walked (and ones the network passed on): P<npcID>=<mapID>:x.y,x.y,...
	for id, maps in pairs(self.db.patrols) do
		for mapID, list in pairs(maps) do
			for _, e in ipairs(list) do
				local pts = {}
				for i = 1, #e.p - 1, 2 do pts[#pts + 1] = math.floor(e.p[i] * 1000 + 0.5) .. "." .. math.floor(e.p[i + 1] * 1000 + 0.5) end
				parts[#parts + 1] = "P" .. id .. "=" .. mapID .. ":" .. table.concat(pts, ",")
				stats.patrols = stats.patrols + 1
			end
		end
	end
	-- database spots you keep finding empty: X<npcID>=<mapID>:x.y,x.y,...
	for id, maps in pairs(self:MovedSpots()) do
		for mapID, flat in pairs(maps) do
			local pts = {}
			for i = 1, #flat - 1, 2 do pts[#pts + 1] = math.floor(flat[i] * 1000 + 0.5) .. "." .. math.floor(flat[i + 1] * 1000 + 0.5) end
			parts[#parts + 1] = "X" .. id .. "=" .. mapID .. ":" .. table.concat(pts, ",")
			stats.moved = stats.moved + #pts
		end
	end
	for id, samples in pairs(self.db.respawn) do
		if #samples > 0 then
			parts[#parts + 1] = "R" .. id .. "=" .. table.concat(samples, ",")
			stats.respawns = stats.respawns + 1
		end
	end
	-- database spots you saw the mob at (C<npcID>=<mapID>:x.y,...), from the last 60 days
	local conf, now = {}, time()
	for key, e in pairs(self.db.confirm or {}) do
		local id, m, x, y = key:match("^(%d+):(%d+):(%d+):(%d+)$")
		if id and now - (e.t or 0) < 60 * 86400 then
			local k = id .. "=" .. m
			conf[k] = conf[k] or {}
			table.insert(conf[k], x .. "." .. y)
		end
	end
	local ckeys = {}
	for k in pairs(conf) do ckeys[#ckeys + 1] = k end
	table.sort(ckeys)
	for _, k in ipairs(ckeys) do
		table.sort(conf[k])
		parts[#parts + 1] = "C" .. k .. ":" .. table.concat(conf[k], ",")
		stats.confirmed = stats.confirmed + #conf[k]
	end
	-- what mobs dropped when you looted them (D<npcID>=<looted>:item.count,...)
	local dids = {}
	for id in pairs(self.db.drops or {}) do dids[#dids + 1] = id end
	table.sort(dids)
	for _, id in ipairs(dids) do
		local e = self.db.drops[id]
		if (e.k or 0) > 0 then
			local items = {}
			for item, c in pairs(e.i or {}) do items[#items + 1] = item .. "." .. c end
			table.sort(items)
			parts[#parts + 1] = "D" .. id .. "=" .. e.k .. ":" .. table.concat(items, ",")
			stats.drops = stats.drops + 1
		end
	end
	-- what skinning mobs gave you, in the drops format with the mob's ID moved up by ns.SKIN_CODE_OFFSET
	-- (D<90000000 + npcID>=<skinned>:item.count,...), so the website's submit service takes it as it is
	local sids = {}
	for id in pairs(self.db.skins or {}) do sids[#sids + 1] = id end
	table.sort(sids)
	for _, id in ipairs(sids) do
		local e = self.db.skins[id]
		if (e.k or 0) > 0 then
			local items = {}
			for item, c in pairs(e.i or {}) do items[#items + 1] = item .. "." .. c end
			table.sort(items)
			parts[#parts + 1] = "D" .. (ns.SKIN_CODE_OFFSET + id) .. "=" .. e.k .. ":" .. table.concat(items, ",")
			stats.skins = stats.skins + 1
		end
	end
	-- levels you saw outside the database's range (L<npcID>=min,max)
	for _, id in ipairs(ids) do
		local mob, b = self.db.mobs[id], self.bundled and self.bundled[id]
		if b and mob.minLevel and mob.maxLevel and (mob.minLevel < (b[2] or 0) or mob.maxLevel > (b[3] or 0)) then
			parts[#parts + 1] = "L" .. id .. "=" .. mob.minLevel .. "," .. mob.maxLevel
			stats.levels = stats.levels + 1
		end
	end
	-- herbs and ore: spots the database lacks (GS<node>=<mapID>:x.y.picks,...), database spots you gathered at
	-- (GC<node>=<mapID>:x.y,...) and how long they took to come back (GR<node>=seconds,...)
	local names = {}
	for name in pairs(self.db.nodeSpots or {}) do names[#names + 1] = name end
	table.sort(names)
	for _, name in ipairs(names) do
		local mids = {}
		for mapID in pairs(self.db.nodeSpots[name]) do mids[#mids + 1] = mapID end
		table.sort(mids)
		for _, mapID in ipairs(mids) do
			local pts = {}
			for _, p in ipairs(self.db.nodeSpots[name][mapID]) do
				if (p.mine or p.others) and ns.IsSpotMap(mapID) then
					pts[#pts + 1] = string.format("%d.%d.%d", math.floor(p.x * 1000 + 0.5), math.floor(p.y * 1000 + 0.5), math.max(1, math.min(p.n or 1, 99)))
				end
			end
			if #pts > 0 then
				parts[#parts + 1] = "GS" .. safeName(name) .. "=" .. mapID .. ":" .. table.concat(pts, ",")
				stats.nodeSpots = stats.nodeSpots + #pts
			end
		end
	end
	local nconf = {}
	for key, e in pairs(self.db.nodeConfirm or {}) do
		local name, m, x, y = key:match("^(.+)|(%d+)|(%d+)|(%d+)$")
		if name and now - (e.t or 0) < 60 * 86400 then
			local k = safeName(name) .. "=" .. m
			nconf[k] = nconf[k] or {}
			table.insert(nconf[k], x .. "." .. y)
		end
	end
	local nkeys = {}
	for k in pairs(nconf) do nkeys[#nkeys + 1] = k end
	table.sort(nkeys)
	for _, k in ipairs(nkeys) do
		table.sort(nconf[k])
		parts[#parts + 1] = "GC" .. k .. ":" .. table.concat(nconf[k], ",")
		stats.nodeConfirmed = stats.nodeConfirmed + #nconf[k]
	end
	local rnames = {}
	for name, list in pairs(self.db.nodeRespawn or {}) do if #list > 0 then rnames[#rnames + 1] = name end end
	table.sort(rnames)
	for _, name in ipairs(rnames) do
		local vals = {}
		for _, v in ipairs(self.db.nodeRespawn[name]) do vals[#vals + 1] = math.floor(v + 0.5) end
		parts[#parts + 1] = "GR" .. safeName(name) .. "=" .. table.concat(vals, ",")
		stats.nodeRespawns = stats.nodeRespawns + 1
	end
	if stats.mobs == 0 and stats.respawns == 0 and stats.patrols == 0 and stats.moved == 0
		and stats.confirmed == 0 and stats.drops == 0 and stats.skins == 0 and stats.levels == 0
		and stats.nodeSpots == 0 and stats.nodeConfirmed == 0 and stats.nodeRespawns == 0 then return nil, stats end
	return table.concat(parts, ";"), stats
end

---------------------------------------------------------------------------
-- Window
---------------------------------------------------------------------------
local win, box, link, status, summary

local function selectAll(eb) eb:SetFocus(); eb:HighlightText() end

local function make()
	local code, st = ns:ContributionCode()
	if not code then
		box:SetText("")
		summary:SetText(ns.Hex("faint") .. L["Your recordings don't add anything to the database yet. Explore, and come back later!"] .. "|r")
		return
	end
	box:SetText(code)
	summary:SetText(string.format(L["%d mobs (%d the database doesn't know), %d new spawn spots, respawn times for %d mobs."],
		st.mobs, st.newMobs, st.spots, st.respawns)
		.. " " .. string.format(L["%d patrols, %d spots that look moved."], st.patrols, st.moved)
		.. " " .. string.format(L["%d database spots confirmed, drops from %d mobs."], st.confirmed, st.drops)
		.. " " .. string.format(L["Herbs and ore: %d new spots, %d confirmed."], st.nodeSpots, st.nodeConfirmed))
	selectAll(box)
	status:SetText(L["Code selected: press Ctrl+C (Cmd+C on a Mac) to copy it."])
end

local function build()
	local T = ns.Theme
	win = T.Window("FantasyGlassSpotterContributeFrame", 560, 482, L["Contribute data"])
	win:SetFrameStrata("DIALOG")

	local intro = T.Text(win, 12)
	intro:SetPoint("TOPLEFT", 16, -64)
	intro:SetPoint("RIGHT", -16, 0)
	intro:SetJustifyH("LEFT")
	intro:SetText(L["The bundled database comes from Classic, so some WoW: Forever mobs and spots are missing. Your recordings can fill the gaps for everyone."]
		.. "\n\n" .. L["Make a code, copy it, open the page and paste it there. The code holds only mob names, levels, drops and map positions: nothing about you or your character. Nothing is sent unless you paste it yourself."])
	intro:SetJustifyV("TOP")

	local makeB = T.Button(win, L["Make my code"], 130, 26, "primary")
	makeB:SetPoint("TOPLEFT", intro, "BOTTOMLEFT", -2, -12) -- below the intro, however many lines it takes
	makeB:SetScript("OnClick", make)
	summary = T.Text(win, 11, "dim")
	summary:SetPoint("LEFT", makeB, "RIGHT", 10, 0)
	summary:SetPoint("RIGHT", win, "RIGHT", -16, 0)
	summary:SetJustifyH("LEFT")

	local frame = CreateFrame("Frame", nil, win)
	frame:SetPoint("TOPLEFT", makeB, "BOTTOMLEFT", 0, -10)
	frame:SetPoint("BOTTOMRIGHT", -14, 108)
	T.Glass(frame, "inset")
	local sf = CreateFrame("ScrollFrame", nil, frame)
	sf:SetPoint("TOPLEFT", 8, -8)
	sf:SetPoint("BOTTOMRIGHT", -8, 8)
	box = CreateFrame("EditBox", nil, sf)
	box:SetMultiLine(true)
	box:SetAutoFocus(false)
	box:SetFont(T.FONT, 11, "")
	box:SetTextColor(T.C("dim"))
	box:SetWidth(500)
	sf:SetScrollChild(box)
	sf:EnableMouseWheel(true)
	sf:SetScript("OnMouseWheel", function(self, d)
		self:SetVerticalScroll(math.max(0, math.min(self:GetVerticalScrollRange(), self:GetVerticalScroll() - d * 30)))
	end)
	sf:SetScript("OnMouseDown", function() selectAll(box) end)
	box:SetScript("OnEscapePressed", box.ClearFocus)
	-- the code can't be edited by hand: typing puts it back
	box:SetScript("OnTextChanged", function(self, user) if user then make() end end)

	local linkLabel = T.Text(win, 11, "muted")
	linkLabel:SetPoint("BOTTOMLEFT", 16, 86)
	linkLabel:SetText(L["Page to send it to (open it in your web browser):"])
	link = T.Field(win, 400, 22)
	link:SetPoint("BOTTOMLEFT", 14, 58)
	link:SetText(ns.CONTRIBUTE_URL)
	link:SetCursorPosition(0)
	link:SetScript("OnTextChanged", function(self, user) if user then self:SetText(ns.CONTRIBUTE_URL); selectAll(self) end end)
	link:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
	local copyLink = T.Button(win, L["Copy link"], 100, 24)
	copyLink:SetPoint("LEFT", link, "RIGHT", 6, 0)
	copyLink:SetScript("OnClick", function()
		selectAll(link)
		status:SetText(L["Link selected: press Ctrl+C (Cmd+C on a Mac) to copy it."])
	end)

	status = T.Text(win, 11)
	status:SetPoint("BOTTOMLEFT", 16, 18)
	status:SetPoint("RIGHT", -16, 0)
	status:SetJustifyH("LEFT")

	win:SetScript("OnShow", function() box:SetText(""); summary:SetText(""); status:SetText("") end)
	win:Hide()
end

function ns:ToggleContribute()
	if not win then build() end
	win:SetShown(not win:IsShown())
end
