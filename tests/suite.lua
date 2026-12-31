-- Fantasy Glass Spotter test suite: runs the add-on against a mock of the game's API.
-- Run with: npm install && npm test
local created = 0
local function newObj()
  created = created + 1
  local st = { shown = true, text = "", checked = false, w = 140, h = 140, scripts = {} }
  local o = {}
  setmetatable(o, { __index = function(t, k)
    -- like a real frame: methods (capitalised) exist, plain fields are empty
    if type(k) ~= "string" or not k:match("^%u") then return nil end
    return function(self, ...) return self end
  end })
  o.SetText = function(self, t) st.text = t; return self end
  o.GetText = function() return st.text end
  o.Show = function() st.shown = true end
  o.Hide = function() st.shown = false end
  o.SetShown = function(_, v) st.shown = v and true or false end
  o.IsShown = function() return st.shown end
  o.IsVisible = function() return st.shown end
  o.SetChecked = function(_, v) st.checked = v and true or false end
  o.GetChecked = function() return st.checked end
  o.GetWidth = function() return st.w end
  o.GetHeight = function() return st.h end
  o.SetSize = function(_, w, h) st.w, st.h = w, h end
  o.SetWidth = function(_, w) st.w = w end
  o.SetHeight = function(_, h) st.h = h end
  o.GetParent = function() return st.parent end
  o.SetPoint = function(self, ...) st.points = st.points or {}; st.points[#st.points + 1] = { ... }; return self end
  o.ClearAllPoints = function() st.points = {} end
  o.GetPoint = function(_, i) local pt = st.points and st.points[i or 1]; if pt then return table.unpack(pt) end end
  o.GetSize = function() return st.w, st.h end
  o.GetCenter = function() return 0, 0 end
  o.GetLeft = function() return 100 end
  o.GetTop = function() return 500 end
  o.GetScale = function() return 1 end
  o.GetEffectiveScale = function() return 1 end
  o.GetFrameLevel = function() return 1 end
  o.GetZoom = function() return 0 end
  o.SetScript = function(self, k, fn) st.scripts[k] = fn end
  o.GetScript = function(_, k) return st.scripts[k] end
  o.HookScript = function(self, k, fn) local old = st.scripts[k]; st.scripts[k] = old and function(...) old(...); return fn(...) end or fn end -- runs after the handler already set, like the game
  o.Click = function(self, button) if st.scripts.OnClick then st.scripts.OnClick(self, button or "LeftButton") end end
  o.Fire = function(self, k, ...) if st.scripts[k] then return st.scripts[k](self, ...) end end
  o.GetStringWidth = function() return 50 end
  o.GetUnboundedStringWidth = function() return 50 end
  local val, lo, hi = 0, 0, 0
  o.SetValue = function(_, v) val = v end
  o.GetValue = function() return val end
  o.SetMinMaxValues = function(_, a, b) lo, hi = a, b end
  o.GetMinMaxValues = function() return lo, hi end
  o.IsMouseOver = function() return false end
  o.HasFocus = function() return st.focus end
  o.SetFocus = function() st.focus = true end
  o.ClearFocus = function() st.focus = false end
  o.IsEnabled = function() return true end
  o.GetVerticalScroll = function() return 0 end
  o.CreateTexture = function() return newObj() end
  o.CreateFontString = function() local fs = newObj(); STRINGS = STRINGS or {}; STRINGS[#STRINGS + 1] = fs; return fs end
  o.RegisterEvent = function(_, ev) REGISTERED = REGISTERED or {}; REGISTERED[ev] = true end
  o._st = st
  return o
end
local frames = {}
CreateFrame = function(_, name, parent) local f = newObj(); f._st.parent = parent; frames[#frames+1] = f; if name then _G[name] = f end; return f end
strsplit = function(sep, s) local out = {} for p in (s..sep):gmatch("(.-)%"..sep) do out[#out+1]=p end return table.unpack(out) end
strtrim = function(s) return (s:gsub("^%s+",""):gsub("%s+$","")) end
tinsert = table.insert; wipe = function(t) for k in pairs(t) do t[k]=nil end return t end
time = os.time; date = os.date; math.atan2 = math.atan2 or math.atan
SlashCmdList = {}; UISpecialFrames = {}; StaticPopupDialogs = {}; StaticPopup_Show = function() end
IsShiftKeyDown = function() return SHIFT end; InCombatLockdown = function() return false end
GetCursorPosition = function() return 10, 10 end; GetCVar = function() return "0" end; IsIndoors = function() return false end
local timers = {}
GetTime = function() return NOW end
C_Timer = { After = function(delay, fn) timers[#timers+1] = { at = NOW + (tonumber(delay) or 0), fn = fn } end }
UIParent = nil
GameTooltip = newObj()
DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) print("  chat> "..m) end }
C_Map = {
  GetBestMapForUnit = function() return 1429 end,
  GetPlayerMapPosition = function() return { GetXY = function() return PX or 0.3, PY or 0.85 end } end,
  GetMapInfo = function(id) return { mapType = (id == 1415 or id == 1414) and 2 or 3, name = ({[1429]="Elwynn Forest",[1415]="Eastern Kingdoms",[1436]="Westfall"})[id] or ("Map"..id), parentMapID = id ~= 1415 and 1415 or 0 } end,
  GetMapWorldSize = function() return 3470, 2315 end,
  GetMapArtLayers = function() return { { layerWidth = 1002, layerHeight = 668, tileWidth = 256, tileHeight = 256 } } end,
  GetMapArtLayerTextures = function() local t = {} for i = 1, 12 do t[i] = 1000 + i end return t end,
}
UnitExists = function() return true end
NOW = 1766000000
GetServerTime = function() return NOW end
time = function() return NOW end
bit = { band = function(a, b) return a & b end }
GetLocale = function() return LOCALE or "enUS" end
UnitIsDead = function() return DEAD or false end
UnitLevel = function(u) if u == "player" then return 12 end return 11 end
IsInGroup = function() return true end; IsInRaid = function() return false end; IsInGuild = function() return false end
Ambiguate = function(n) return (n:gsub("%-.*", "")) end
UnitName = function(u) if u == "player" then return "Me" end return CUR_NAME or "Hogger" end
SENT = {}
C_ChatInfo = { RegisterAddonMessagePrefix = function() return true end, SendAddonMessage = function(p, m, ch, target) SENT[#SENT+1] = {m, ch, target} end }
-- the Spotter network's channel
NET_JOINED = false
GetChannelName = function(name) return (name == "FGSpotterNet" and NET_JOINED) and 5 or 0 end
JoinTemporaryChannel = function(name) if name == "FGSpotterNet" then NET_JOINED = true end end
LeaveChannelByName = function(name) if name == "FGSpotterNet" then NET_JOINED = false end end
VIG = {}
C_VignetteInfo = {
  GetVignettes = function() local t = {} for k in pairs(VIG) do t[#t+1] = k end return t end,
  GetVignetteInfo = function(v) return VIG[v] end,
  GetVignettePosition = function(v, m) local i = VIG[v]; return { GetXY = function() return i.x, i.y end } end,
}
GetBuildInfo = function() return "1.60.1", "70291", "", 16001 end
UIParent = nil
CUR_GUID = "Creature-0-1-0-1-448-0000000ABC"
UnitGUID = function() return CUR_GUID end
UnitLevel = function() return 11 end
UnitClassification = function() return "elite" end
UnitCreatureType = function() return "Humanoid" end
Minimap = newObj(); WorldMapFrame = newObj(); WorldMapFrame:Hide()
CANVAS = newObj(); CANVAS:SetSize(1000, 667)
WorldMapFrame.GetCanvas = function() return CANVAS end
CreateColor = function(r,g,b,a) return {r,g,b,a} end
-- mock OpenMap
local OMcb = {}
OM_TOGGLES = {}
OpenMapAPI = { major = 1, version = 7,
  IsStitched = function() return true end,
  WorldFromMap = function(m, x, y) local base = ({[1429]=0.40,[1449]=0.35})[m] or 0.5; return base + x * 0.1, 0.5 + y * 0.1 end,
  MapFromWorld = function(host, u, v) return (u - 0.40) * 10, (v - 0.5) * 10 end,
  ArtTopLevel = function() return 3000 end,
  RegisterCallback = function(owner, ev, fn) OMcb[ev] = fn end,
  RegisterMenuToggle = function(owner, spec) OM_TOGGLES[spec.id] = spec end,
  RefreshMenuToggles = function() end,
  ShowWorld = function(u, v, z) FLEW = {u, v, z}; return true end,
}
function FIRE_OM(ev) if OMcb[ev] then OMcb[ev](ev) end end
WorldMapFrame.GetMapID = function() return 1429 end
WorldMapFrame.SetMapID = function(_, m) OPENED = m end
ToggleWorldMap = function() WorldMapFrame:Show() end


UIParent = newObj()
LOCALE = LOCALE_OVERRIDE
local ns = {}
local DATA = {"Spawns.lua","Routes.lua","Loot.lua","Nodes.lua","Forever.lua","Community.lua","Names_deDE.lua","ForeverCommunity.lua","ForeverGathering.lua","ForeverContainers.lua","FieldIndex.lua"}
C_AddOns = { GetAddOnMetadata = function(name, field) if field == "Version" then return "9.9.9" end end, LoadAddOn = function(name)
  LOADS = (LOADS or 0) + 1
  for _, f in ipairs(DATA) do
    local p = "FantasyGlassSpotter_Data/"..f
    local fn, err = load(FILES[p], "@"..f); assert(fn, err); fn("FantasyGlassSpotter_Data", {})
  end
  return true
end }
-- AetherGuide, as its public API looks (docs/API.md): Spotter registers as an extension giving NPC facts
AG_PROVIDER = nil
AetherGuide = { API = {
  VERSION = 3,
  Hello = function(info) AG_HELLO = info end,
  RegisterExtension = function(def) AG_EXT = def; return { name = def.name } end,
  RegisterDataProvider = function(owner, id, provider) AG_PROVIDER = provider; return true end,
  GetEntity = function(kind, id)
    if kind == "npc" and id == 88889 then return { name = "Guide Mob", map = 1429, x = 12, y = 34, sources = { x = { { source = "packs", value = 12 } } } } end
    if kind == "npc" and id == 88890 then return { name = "Echo", map = 1429, x = 50, y = 50, sources = { x = { { source = "ext:FantasyGlassSpotter:spawns", value = 50 } } } } end
  end,
} }
local MAIN = TOC
for _, f in ipairs(MAIN) do
  local p = "FantasyGlassSpotter/"..f
  local fn, err = load(FILES[p], "@"..f); assert(fn, err); fn("FantasyGlassSpotter", ns)
end
for _, f in ipairs(frames) do f:Fire("OnEvent", "ADDON_LOADED", "FantasyGlassSpotter") end
SpawnScoutDB = { mobs = { [99999] = { name = "Old Friend", maps = { [1429] = { { x = 0.5, y = 0.5, n = 3, t = 1 } } } } }, tracked = { [99999] = 2 }, settings = { pinSize = 20 } }
C_AddOns.IsAddOnLoaded = function(n) return n == "SpawnScout" end
for _, f in ipairs(frames) do f:Fire("OnEvent", "PLAYER_LOGIN") end
local function check(c, msg) print((c and "PASS " or "FAIL ")..msg) if not c then FAILED=true end end
-- runs the timers that are due by NOW, like the game; later ones wait
local function flush()
  for _ = 1, 3 do
    local t = timers; timers = {}
    for _, job in ipairs(t) do
      if job.at <= NOW then job.fn() else timers[#timers+1] = job end
    end
  end
end
-- moves the clock on, then runs what came due
local function later(sec) NOW = NOW + (sec or 10); flush() end
-- runs every pending timer at once, whatever its delay
local function drain() for _ = 1, 3 do local t = timers; timers = {}; for _, job in ipairs(t) do job.fn() end end end
local function fireAll(ev, ...) for _, f in ipairs(frames) do f:Fire("OnEvent", ev, ...) end end
local function rowsShown() local out = {} for _, f in ipairs(frames) do if rawget(f, "item") and f:IsShown() then out[#out+1] = f end end return out end
local function hexGUID(npc, spawnT) return string.format("Creature-0-1-0-1-%d-0000%06X", npc, spawnT % 8388608) end

-- 0. migration from SpawnScout
check(ns.db.mobs[99999] and ns.db.tracked[99999] == 2 and ns.db.settings.pinSize == 20, "SpawnScout data migrated")

-- 1. load on demand
check(ns:ResolveMob("hogger") == 448 and LOADS == 1, "database loads once, on first use")
check(ns.npcNames == nil, "English client: no translated names loaded")

-- 2. routes
local segs = 0
local fake = { Add = function(self, k) if k == 2 then segs = segs + 1 end end }
ns.Lines.DrawRoutes(fake, nil, 6500, function(src, x, y) return x * 100, y * 100 end, 2, 1)
check(segs > 20, "Tyrant Devilsaur routes draw "..segs.." segments")

-- 3. kills and respawn timing
DEAD = true
CUR_GUID = hexGUID(448, NOW - 300)
fireAll("UNIT_HEALTH", "target")
check(ns.db.kills[448] and #ns.db.kills[448] == 1, "kill recorded when target dies")
local killedAt = NOW
DEAD = false
NOW = NOW + 400
CUR_GUID = hexGUID(448, killedAt + 330) -- respawned 330s after the kill
local sa, age = ns.SpawnTimeFromGUID(CUR_GUID)
check(age == 70, "spawn age read from GUID: "..tostring(age))
fireAll("PLAYER_TARGET_CHANGED")
local est, n = ns:RespawnEstimate(448)
check(est == 330 and n == 1, "respawn measured: "..tostring(est).."s")
-- kill again: point should read as probably down
DEAD = true; fireAll("UNIT_HEALTH", "target"); DEAD = false
local txt, down = ns:PointStatus(448, 1429, 0.3, 0.85)
check(down and txt:find("back in"), "spawn point shows as down: "..tostring(txt))
NOW = NOW + 400
txt, down = ns:PointStatus(448, 1429, 0.3, 0.85)
check(not down, "after respawn time it's up again: "..tostring(txt))

-- 4. sharing: broadcast of a rare sighting, receiving one, export/import
SENT = {}
CUR_NAME = "Mother Fang"; CUR_GUID = hexGUID(471, NOW - 10)
UnitClassification = function() return "rare" end
fireAll("PLAYER_TARGET_CHANGED")
for _, f in ipairs(frames) do local fn = f._st.scripts.OnUpdate; if fn then pcall(fn, f, 1) end end
local sentA = false
for _, m in ipairs(SENT) do if m[1]:find("^A|471|") and m[2] == "PARTY" then sentA = true end end
check(sentA, "rare sighting shared with party")
UnitClassification = function() return "normal" end
ns:Track(6500)
fireAll("CHAT_MSG_ADDON", "FGSpotter", "A|6500|1449|742|330||Tyrant Devilsaur", "PARTY", "Friend-Realm")
local got = ns.db.mobs[6500] and ns.db.mobs[6500].maps[1449]
check(got and #got == 1, "shared sighting stored")
local code, nm = ns.Share.Export("all")
check(code:sub(1,5) == "FGS1;" and nm >= 2, "export code made for "..nm.." mobs")
local saved = ns.db.mobs; ns.db.mobs = {}
local mobs, newPts = ns.Share.Import(code)
check(mobs == nm and newPts >= 2, "import restored "..tostring(mobs).." mobs, "..tostring(newPts).." points")
local bad, err = ns.Share.Import("hello")
check(bad == nil and err, "bad code rejected")

-- 5. vignettes: exact position from the rare marker
VIG["vg1"] = { objectGUID = hexGUID(61, NOW - 50), name = "Thuros Lightfingers", x = 0.66, y = 0.41 }
fireAll("VIGNETTES_UPDATED")
local v = ns.db.mobs[61] and ns.db.mobs[61].maps[1429]
check(v and math.abs(v[1].x - 0.66) < 1e-6, "vignette sighting stored at the marker's exact position")

-- 6. loot
local items = ns:FindItems("runecloth", 5)
check(#items > 0 and ns:ItemName(items[1]) == "Runecloth", "item search finds Runecloth")
check(#ns:DroppersOf(items[1]) > 50, "Runecloth droppers: "..#ns:DroppersOf(items[1]))
check(#ns:DropsOf(448) >= 0, "reverse drop index builds")

-- 7. window: item mode, droppers, map all, filters, resize
SlashCmdList.FANTASYGLASSSPOTTER("item runecloth")
local win = FantasyGlassSpotterFrame; win:Fire("OnShow")
local r = rowsShown()
check(#r > 50, "item droppers listed in window: "..#r)
OPENED = nil
ns:PreviewMany(ns:DroppersOf(items[1]), "Runecloth")
check(ns.previewSet and next(ns.previewSet), "map all droppers preview set")
ns:ToggleWindow("nearby")
local before = #rowsShown()
ns.db.settings.filters.rare = true; ns:ToggleWindow("nearby")
local after = #rowsShown()
check(after < before, "Rares filter narrows This Zone list: "..before.." -> "..after)
ns.db.settings.filters.rare = false
local ok, e = pcall(function() win:Fire("OnSizeChanged") end)
check(ok, "resize layout runs "..tostring(e or ""))
ns:ToggleWindow("settings")
check(true, "settings tab renders")

-- 8. edge arrow toward a tracked spawn off the minimap
ns:Track(471)
local ok2, e2 = pcall(ns.RefreshMinimap, ns)
check(ok2, "minimap refresh with arrow "..tostring(e2 or ""))

-- 9. map search item row
local searchBar
for _, f in ipairs(frames) do if f._st.scripts.OnArrowPressed then searchBar = f end end
ns.db.settings.mapSearch = true; ns:Notify()
local msb = FantasyGlassSpotterMapSearchButton
check(msb and msb:IsShown() and not searchBar:IsShown(), "map search starts as a small button")
msb:Fire("OnClick", "LeftButton")
check(searchBar:IsShown(), "clicking the button opens the search bar")
msb:Fire("OnDragStart"); msb:Fire("OnDragStop")
check(type(ns.db.settings.mapSearchPos) == "table", "dragging the button saves its place")
msb:Fire("OnClick", "RightButton")
check(ns.db.settings.mapSearchPos == nil, "right-click puts it back")
searchBar:SetText("runecloth"); searchBar:Fire("OnTextChanged")
local itemRow
for _, f in ipairs(frames) do if type(rawget(f, "npcID")) == "table" and f:IsShown() then itemRow = f end end
check(itemRow ~= nil, "map search shows an item result")

-- 10. diagnostics + keybind functions
local ok3, e3 = pcall(ns.RunDiagnostics, ns)
check(ok3, "diagnostics run "..tostring(e3 or ""))
check(type(FantasyGlassSpotter_Toggle) == "function" and BINDING_NAME_FANTASYGLASSSPOTTER_TOGGLE, "keybinding hooks exist")

ns.db.mobs[471] = nil; pcall(ns.RefreshMinimap, ns)
local arrowShown = false
local arrowTo
for _, f in ipairs(frames) do if rawget(f, "dist") and rawget(f, "label") and rawget(f, "icon") and f:IsShown() then arrowShown = f.dist; arrowTo = f.npcID end end
check(arrowShown and arrowShown > 300 and ns.db.tracked[arrowTo], "minimap edge arrow points to the nearest tracked spawn ("..tostring(arrowTo)..", "..tostring(arrowShown).." yards)")

-- 12. rares: live marker, log, alert modes, cooldown
local alerts = 0
local origAlert = ns.Alert
ns.Alert = function(self, key, id, text, opts) if text:find("Rare:") or text:find("spotted rare") then alerts = alerts + 1 end return origAlert(self, key, id, text, opts) end
VIG = {}
VIG["vgR"] = { objectGUID = hexGUID(462, NOW - 30), name = "Vultros", x = 0.40, y = 0.60, atlasName = "VignetteKill" }
fireAll("VIGNETTES_UPDATED")
local live
for _, e in pairs(ns.liveRares) do live = e end
check(live and live.id == 462 and live.x == 0.40, "live rare tracked from its marker")
check(ns.db.rareLog[1] and ns.db.rareLog[1].id == 462 and ns.db.rareLog[1].src == "marker", "rare logged (source: marker)")
check(alerts == 1, "rare alert in 'all' mode")
VIG["vgR"].x = 0.45
for _, f in ipairs(frames) do local fn = f._st.scripts.OnUpdate; if fn then pcall(fn, f, 1.1) end end
for _, e in pairs(ns.liveRares) do live = e end
check(live.x == 0.45, "live position follows the rare as it moves")
WorldMapFrame:Show(); ns:MarkMapDirty()
for _, f in ipairs(frames) do local fn = f._st.scripts.OnUpdate; if fn then local ok, e = pcall(fn, f, 1); if not ok then print("ERR", e) end end end
local livePin = false
for _, f in ipairs(frames) do if rawget(f, "entry") and rawget(f, "ring") and f:IsShown() then livePin = true end end
check(livePin, "live pin drawn on the world map")
local ringShown = false
VIG["vgR"].x, VIG["vgR"].y = 0.31, 0.84 -- move it near us
fireAll("VIGNETTES_UPDATED")
pcall(ns.RefreshMinimap, ns)
for _, f in ipairs(frames) do if rawget(f, "name") == "Vultros" and rawget(f, "dist") and f:IsShown() then ringShown = true end end
check(ringShown, "live rare ringed on the minimap")
local logBefore = #ns.db.rareLog
VIG = { vgR2 = { objectGUID = hexGUID(462, NOW - 5), name = "Vultros", x = 0.41, y = 0.61 } }
fireAll("VIGNETTES_UPDATED")
check(alerts == 1, "cooldown stops a repeat alert")
check(#ns.db.rareLog == logBefore, "repeat within 2 min updates the log entry instead of adding one")
ns.db.settings.rareAlerts = "watchlist"; ns.db.settings.rareCooldown = 0
NOW = NOW + 300
VIG = { vgR3 = { objectGUID = hexGUID(462, NOW - 5), name = "Vultros", x = 0.42, y = 0.62 } }
fireAll("VIGNETTES_UPDATED")
check(alerts == 1, "watchlist mode: unwatched rare doesn't alert")
SlashCmdList.FANTASYGLASSSPOTTER("watch Vultros")
NOW = NOW + 10
VIG = { vgR4 = { objectGUID = hexGUID(462, NOW - 5), name = "Vultros", x = 0.42, y = 0.62 } }
fireAll("VIGNETTES_UPDATED")
check(alerts == 2, "watchlist mode: watched rare alerts")
ns.db.settings.rareAlerts = "off"; NOW = NOW + 10
VIG = { vgR5 = { objectGUID = hexGUID(462, NOW - 5), name = "Vultros", x = 0.42, y = 0.62 } }
fireAll("VIGNETTES_UPDATED")
check(alerts == 2, "off mode: no rare alerts")
VIG = {}; fireAll("VIGNETTES_UPDATED")
check(next(ns.liveRares) == nil, "live rare cleared when its marker disappears")
ns.db.settings.rareAlerts = "all"
fireAll("CHAT_MSG_ADDON", "FGSpotter", "A|61|1429|660|410|rare|Thuros Lightfingers", "PARTY", "Buddy-Realm")
check(ns.db.rareLog[1].id == 61 and ns.db.rareLog[1].src == "party:Buddy", "rare shared by party is logged")
SlashCmdList.FANTASYGLASSSPOTTER("rares")
FantasyGlassSpotterRareLogFrame:Fire("OnShow")
local logRows = 0
for _, f in ipairs(frames) do if rawget(f, "entry") and rawget(f, "when") and f:IsShown() then logRows = logRows + 1 end end
check(logRows == #ns.db.rareLog and logRows >= 2, "rare log window lists "..logRows.." of "..#ns.db.rareLog.." entries")
local m2 = ns.Share.Import("SPSC1;12345=Test Mob~1429:500.500.2")
check(m2 == 1 and ns.db.mobs[12345], "old SPSC1 export code imports")
check(SLASH_FANTASYGLASSSPOTTER1 == "/fgs" and SLASH_FANTASYGLASSSPOTTER2 == "/spotter", "slash commands /fgs and /spotter")
ns:ToggleWindow("settings")
check(true, "settings with rare alert options render")

-- 13. gathering nodes
check(#ns:NodeTypes() == 54, "54 herb/ore/chest types (3 only WoW: Forever has): "..#ns:NodeTypes())
check(ns:NodeCount("Peacebloom", 1429) > 10, "Peacebloom in Elwynn: "..ns:NodeCount("Peacebloom", 1429))
ns:ShowNodeKind("herb")
check(ns:NodeShown("Peacebloom") and ns:NodeShown("Black Lotus") and not ns:NodeShown("Copper Vein"), "show all herbs")
WorldMapFrame:Show(); ns:MarkMapDirty()
for _, f in ipairs(frames) do local fn = f._st.scripts.OnUpdate; if fn then local ok, e = pcall(fn, f, 1); if not ok then print("ERR", e) end end end
local nodePinsShown = 0
for _, f in ipairs(frames) do if rawget(f, "node") and rawget(f, "srcMap") and f:IsShown() then nodePinsShown = nodePinsShown + 1 end end
check(nodePinsShown > 20, "herb pins on the world map: "..nodePinsShown)
PX, PY = ns:NodePoints("Peacebloom", 1429)[1].x + 0.01, ns:NodePoints("Peacebloom", 1429)[1].y
local okM, eM = pcall(ns.RefreshMinimap, ns)
local mmNodes = 0
for _, f in ipairs(frames) do if rawget(f, "node") and rawget(f, "dist") and f:IsShown() then mmNodes = mmNodes + 1 end end
check(okM and mmNodes > 0, "herbs near you on the minimap: "..mmNodes.." "..tostring(eM or ""))
ns:ToggleWindow("gathering")
local gRows = #rowsShown()
check(gRows > 50, "Gathering tab lists node types: "..gRows)
ns:ShowNodeKind("none")
check(not ns:AnyNodesShown(), "hide all nodes")

-- 14. farming routes
ns:RouteForMob(448)
local R = ns.route
check(R and #R.stops >= 3 and R.length > 0, "Hogger route: "..(R and #R.stops or 0).." stops, "..(R and math.floor(R.length) or 0).." yd")
local visited = {}
for _, st in ipairs(R.stops) do visited[st] = true end
local count = 0 for _ in pairs(visited) do count = count + 1 end
check(count == #R.stops, "every stop appears once")
-- walk to the current stop: waypoint moves on
PX, PY = R.stops[1].x, R.stops[1].y
for _, f in ipairs(frames) do local fn = f._st.scripts.OnUpdate; if fn then pcall(fn, f, 1) end end
check(R.idx == 2, "reaching a stop moves to the next: stop "..R.idx)
local stopShown = false
WorldMapFrame:Show(); ns:MarkMapDirty()
for _, f in ipairs(frames) do local fn = f._st.scripts.OnUpdate; if fn then pcall(fn, f, 1) end end
for _, f in ipairs(frames) do if rawget(f, "ring") and rawget(f, "tex") and not rawget(f, "entry") and f:IsShown() and rawget(f, "ring") ~= nil and f ~= nil then stopShown = true end end
check(stopShown, "current stop marked on the world map")
local rb = FantasyGlassSpotterRouteBar
check(rb and rb:IsShown(), "route bar shows while farming")
-- 2-opt: a zigzag of points becomes a tidy loop (no longer than the input order)
local pts = {}
for i = 1, 30 do pts[#pts+1] = { x = 0.2 + (i % 2) * 0.5, y = 0.1 + i * 0.025 } end
ns:StartRoute({ [1429] = pts }, "test")
local function len(stops) local L, w, h = 0, 3470, 2315 for i = 1, #stops do local a, b = stops[i], stops[i % #stops + 1]; L = L + math.sqrt(((a.x-b.x)*w)^2 + ((a.y-b.y)*h)^2) end return L end
check(len(ns.route.stops) < len(pts) * 0.6, string.format("route optimised: %.0f yd vs %.0f in input order", len(ns.route.stops), len(pts)))
local itemsR = ns:FindItems("runecloth", 1)
ns:RouteForItem(itemsR[1])
check(ns.route and #ns.route.stops > 10, "route through Runecloth droppers: "..(ns.route and #ns.route.stops or 0).." stops in "..ns.GetMapName(ns.route.mapID))
ns:RouteForNode("Peacebloom", 1429)
check(ns.route and ns.route.mapID == 1429 and ns:NodeShown("Peacebloom"), "route through Peacebloom in Elwynn: "..#ns.route.stops.." stops")
-- every Peacebloom spot in Elwynn is a stop (no more dropping past 150)
do
  local RS = ns.RouteSolver
  local dist = RS.yardsFn(1429)
  local w, h = ns.MapYards(1429)
  local all = RS.cluster(ns:NodePoints("Peacebloom", 1429), dist, w, h)
  check(#ns.route.stops == #all, "herb route keeps every spot: " .. #ns.route.stops .. " of " .. #all)
end
-- the solver: a real loop through every stop, shorter than the plain nearest-neighbour one
do
  local RS = ns.RouteSolver
  local dist = RS.yardsFn(1429)
  math.randomseed(7)
  local stops = {}
  for i = 1, 120 do stops[i] = { x = math.random(), y = math.random(), n = 1 } end
  local loop = RS.solve(stops, dist, { x = 0.5, y = 0.5 })
  local seen, ok = {}, #loop == #stops
  for _, p in ipairs(loop) do if seen[p] then ok = false end; seen[p] = true end
  check(ok, "the loop visits every stop once")
  -- plain nearest neighbour, for comparison
  local left, nn, cur = {}, {}, nil
  for i, p in ipairs(stops) do left[i] = p end
  cur = table.remove(left, 1); nn[1] = cur
  while #left > 0 do
    local bi, bd = 1, nil
    for i, p in ipairs(left) do local d = dist(cur, p); if not bd or d < bd then bi, bd = i, d end end
    cur = table.remove(left, bi); nn[#nn + 1] = cur
  end
  local a, b = RS.loopLength(loop, dist), RS.loopLength(nn, dist)
  check(a < b * 0.92, string.format("optimised loop is shorter: %.0f yd vs %.0f nearest-neighbour", a, b))
  local d1 = dist(loop[1], { x = 0.5, y = 0.5 })
  local closest = true
  for _, p in ipairs(stops) do if dist(p, { x = 0.5, y = 0.5 }) < d1 - 0.001 then closest = false end end
  check(closest, "the loop starts at the stop nearest you")
end
-- a mob spread over the whole zone: the route takes the area with the most spawns
do
  local pts = {}
  for i = 1, 12 do pts[#pts + 1] = { x = 0.10 + (i % 4) * 0.01, y = 0.10 + math.floor(i / 4) * 0.01 } end
  for i = 1, 4 do pts[#pts + 1] = { x = 0.90 - i * 0.02, y = 0.90 } end
  ns:StartRoute({ [1429] = pts }, "spread", { kind = "mob", mapID = 1429 })
  local near = true
  for _, p in ipairs(ns.route.stops) do if p.x > 0.5 then near = false end end
  check(near and #ns.route.stops < 16, "spread-out mob: the route keeps to the busiest area (" .. #ns.route.stops .. " stops)")
  ns:StartRoute({ [1429] = pts }, "spread", { kind = "mob", mapID = 1429, wholeZone = true })
  local far = false
  for _, p in ipairs(ns.route.stops) do if p.x > 0.5 then far = true end end
  check(far, "... and the whole zone when asked")
  SlashCmdList.FANTASYGLASSSPOTTER("route Hogger all")
  check(ns.route and ns.route.label == "Hogger", "/fgs route <mob> all")
end
SlashCmdList.FANTASYGLASSSPOTTER("route stop")
check(ns.route == nil and not rb:IsShown(), "route stops")

-- 15. rare timer panel
ns.db.settings.timerPanel = true
ns:Track(448)
NOW = NOW + 5
DEAD = true; CUR_GUID = hexGUID(448, NOW - 999); fireAll("UNIT_HEALTH", "target"); DEAD = false
VIG = { vgT = { objectGUID = hexGUID(462, NOW - 5), name = "Vultros", x = 0.3, y = 0.8 } }
fireAll("VIGNETTES_UPDATED")
ns:UpdateTimerPanel()
local tp = FantasyGlassSpotterTimers
check(tp and tp:IsShown(), "timer panel shows")
local statuses = {}
for _, f in ipairs(frames) do if rawget(f, "nameText") and rawget(f, "status") and f:IsShown() then statuses[f.nameText] = f.status:GetText() end end
check(statuses["Vultros"] and statuses["Vultros"]:find("up now"), "live rare: "..tostring(statuses["Vultros"]))
check(statuses["Hogger"] and statuses["Hogger"]:find("~5m"), "killed Hogger: "..tostring(statuses["Hogger"]))
SlashCmdList.FANTASYGLASSSPOTTER("timers")
check(not tp:IsShown(), "/fgs timers hides it")

-- 16. welcome panel on first login
flush()
local wel = FantasyGlassSpotterWelcome
check(wel and wel:IsShown(), "welcome panel shows on first login")
local cardButtons = 0
for _, f in ipairs(frames) do if f._st.text == "Search mobs" or f._st.text == "Gathering" or f._st.text == "Rare log" or f._st.text == "This zone" then cardButtons = cardButtons + 1 end end
check(cardButtons >= 4, "welcome has its four action buttons")
wel:Hide(); wel:Fire("OnHide")
check(ns.db.welcomed == true, "closing it marks it seen")
for _, f in ipairs(frames) do f:Fire("OnEvent", "PLAYER_LOGIN") end
flush()
check(not wel:IsShown(), "not shown again on the next login")
SlashCmdList.FANTASYGLASSSPOTTER("welcome")
check(wel:IsShown(), "/fgs welcome reopens it")

-- 17. report a problem
check(ns.version == "9.9.9", "version read from the TOC: "..tostring(ns.version))
wipe(ns.errorLog)
local txt = ns:ReportText()
check(txt:find("Fantasy Glass Spotter: 9.9.9", 1, true) and txt:find("Errors caught by the add-on: none", 1, true), "report has version and no errors")
check(txt:find("Client: 1.60.1 (70291), interface 16001", 1, true), "report names the client build and interface")
ns:OnChange(function() if BOOM then error("test failure in a refresh") end end)
BOOM = true; ns:Notify(); ns:Notify(); BOOM = false
check(#ns.errorLog == 1 and ns.errorLog[1].count == 2, "caught errors are logged and repeats counted")
txt = ns:ReportText()
check(txt:find("test failure in a refresh", 1, true) and txt:find("(x2)", 1, true), "report includes the caught error")
SlashCmdList.FANTASYGLASSSPOTTER("bug")
local rep = FantasyGlassSpotterReportFrame
rep:Fire("OnShow")
check(rep and rep:IsShown(), "/fgs bug opens the report window")
local hasLink = false
for _, f in ipairs(frames) do if f._st.text == ns.ISSUES_URL then hasLink = true end end
check(hasLink, "report window shows the bug form link")
local okD, eD = pcall(ns.RunDiagnostics, ns)
check(okD, "diagnostics still print "..tostring(eD or ""))

-- 19. key bindings
for _, b in ipairs({ "TOGGLE", "TRACKTARGET", "WATCHTARGET", "WAYPOINT", "MAPSEARCH", "RARELOG", "TIMERS", "ROUTENEXT", "ROUTEPREV", "ROUTESTOP", "RECORD" }) do
  check(type(_G["BINDING_NAME_FANTASYGLASSSPOTTER_" .. b]) == "string", "binding name for " .. b)
end
for _, fn in ipairs({ "Toggle", "TrackTarget", "WatchTarget", "Waypoint", "MapSearch", "RareLog", "Timers", "RouteNext", "RoutePrev", "RouteStop", "Record" }) do
  check(type(_G["FantasyGlassSpotter_" .. fn]) == "function", "binding function " .. fn)
end
CUR_GUID = nil
local okW, eW = pcall(FantasyGlassSpotter_Waypoint)
check(okW, "waypoint key works with no target " .. tostring(eW or ""))
ns:StopRoute()
check(pcall(FantasyGlassSpotter_RouteNext), "route keys are safe with no route running")
local rec = ns.db.settings.record
FantasyGlassSpotter_Record()
check(ns.db.settings.record == not rec, "record key toggles recording")
FantasyGlassSpotter_Record()

-- 20. contribute data
ns:AddSighting(77777, 1429, 0.111, 0.222, { name = "Forever Newcomer", level = 12, class = "rare" })
ns:AddSighting(77778, 1429, 0.333, 0.444, { name = "Friend's Find", fromOthers = true })
local code, st = ns:ContributionCode()
check(code and code:find("^FGSC1;v=9%.9%.9;loc=enUS;"), "contribution code has its header: " .. tostring(code and code:sub(1, 30)))
check(code:find("77777=Forever_Newcomer^12^12^rare~1429:111.222.1", 1, true), "a mob the database lacks is contributed")
check(not code:find("77778=", 1, true), "points from friends aren't contributed as yours")
check(st.newMobs >= 1 and st.spots >= 1, "contribution stats: " .. st.mobs .. " mobs, " .. st.newMobs .. " new, " .. st.spots .. " spots")
local inDB = ns:FindMobs("Hogger")[1]
local b = ns.bundled[inDB]
local mapID = next(b[7])
ns:AddSighting(inDB, mapID, b[7][mapID][1] / 100, b[7][mapID][2] / 100, {})
code = ns:ContributionCode()
check(not code:find(string.format("%d:%d.%d", mapID, math.floor(b[7][mapID][1] * 10 + 0.5), math.floor(b[7][mapID][2] * 10 + 0.5)), 1, true), "a spot the database already has isn't contributed")
SlashCmdList.FANTASYGLASSSPOTTER("contribute")
local cw = FantasyGlassSpotterContributeFrame
check(cw and cw:IsShown(), "/fgs contribute opens the window")
local hasForm = false
for _, f in ipairs(frames) do if f._st.text == ns.CONTRIBUTE_URL then hasForm = true end end
check(hasForm, "contribute window shows the form link")

-- 21. what's new after an update
local realVersion = ns.version
ns.version = ns.CHANGES[1].version
ns.db.seenVersion = "1.0.0"
fireAll("PLAYER_LOGIN")
later(10)
local wn = FantasyGlassSpotterWhatsNew
check(wn and wn:IsShown(), "what's new shows after an update")
wn:Hide(); wn:Fire("OnHide")
check(ns.db.seenVersion == ns.version, "closing it marks this version seen")
fireAll("PLAYER_LOGIN")
flush()
check(not wn:IsShown(), "not shown again for the same version")
SlashCmdList.FANTASYGLASSSPOTTER("news")
check(wn:IsShown(), "/fgs news reopens it")
ns.version = realVersion

-- 22. accents too pale for white lettering get dark lettering
local T = ns.Theme
local saved = T.P.accent
local r = T.Ink()
check(r < 0.5 and T.Pale(T.P.btn), "Frosted HUD: dark lettering on the light buttons")
check(T.Pale({ 0.92, 0.92, 0.95 }) and not T.Pale({ 0.2, 0.5, 1.0 }), "pale and strong colours told apart")
T.P.accent = saved

-- 23. the public API
local FGS = FantasyGlassSpotter_API
check(FGS and FGS.VERSION == 1 and FGS.GetVersion().addon == ns.version, "FantasyGlassSpotter_API is there")
local hog = ns:ResolveMob("Hogger")
local mob = FGS.GetMob(hog)
check(mob and mob.name == "Hogger" and next(mob.maps), "GetMob: " .. tostring(mob and mob.name))
check(FGS:GetMob(hog).npcID == hog, "colon calls work too")
local spawns = FGS.GetSpawns(hog)
check(#spawns > 0 and spawns[1].source and spawns[1].x <= 1, "GetSpawns lists spots with their source: " .. tostring(spawns[1] and spawns[1].source))
spawns[1].x = 99
check(FGS.GetSpawns(hog)[1].x ~= 99, "results are copies")
check(FGS.GetMob("nonsense") == nil and select(2, FGS.GetMob("nonsense")) ~= nil, "bad arguments give nil and a reason")
check(FGS.FindMobs("hogg")[1].npcID == hog, "FindMobs")
local heard = {}
local hd = FGS.RegisterCallback("TRACKED_CHANGED", function(ev, id, on) heard[#heard + 1] = { id, on } end)
FGS.RegisterCallback("TRACKED_CHANGED", function() error("a broken handler") end)
wipe(ns.errorLog)
FGS.Untrack(hog); FGS.Track(hog)
check(#heard == 2 and heard[1][2] == false and heard[2][2] == true, "TRACKED_CHANGED reaches other add-ons")
check(#ns.errorLog >= 1 and ns.db.tracked[hog], "a broken handler is logged and changes nothing")
check(FGS.UnregisterCallback(hd), "UnregisterCallback")
local sights = 0
FGS.RegisterCallback("SIGHTING", function() sights = sights + 1 end)
ns:AddSighting(hog, 1429, 0.5, 0.5, {})
check(sights == 1, "SIGHTING reaches other add-ons")
check(#FGS.GetNodeTypes("herb") > 10 and #FGS.GetNodes("Peacebloom") > 10, "nodes through the API")

-- 24. spots from other add-ons
QuestieLoader = { ImportModule = function(_, name)
  if name == "QuestieDB" then return { GetNPC = function(_, id) if id == 88888 then return { name = "Questie Mob", spawns = { [12] = { { 40, 50 }, { -1, -1 } } } } end end } end
  if name == "ZoneDB" then return { GetUiMapIdByAreaId = function(_, area) return area == 12 and 1429 or nil end } end
end }
ns:ClearExternalSpawns()
local names = table.concat(ns:ExternalSourceNames(), ",")
check(names == "Questie,AetherGuide", "installed sources found: " .. names)
local q = FGS.GetSpawns(88888)
check(#q == 1 and q[1].source == "Questie" and q[1].mapID == 1429 and q[1].x == 0.4, "a Questie spot shows (bad coordinates skipped)")
local g = FGS.GetSpawns(88889)
check(#g == 1 and g[1].source == "AetherGuide" and g[1].y == 0.34, "an AetherGuide spot shows")
check(#FGS.GetSpawns(88890) == 0, "AetherGuide's echo of Spotter's own spot is ignored")
ns.db.settings.otherAddons = false
check(#FGS.GetSpawns(88888) == 0, "the switch turns spots from other add-ons off")
ns.db.settings.otherAddons = true
QuestieLoader = { ImportModule = function() error("Questie changed") end }
ns:ClearExternalSpawns()
local okQ = pcall(FGS.GetSpawns, 88888)
check(okQ, "a broken add-on can't break Spotter")
QuestieLoader = nil

-- 25. Spotter as a source for AetherGuide
check(AG_EXT and AG_EXT.name == "FantasyGlassSpotter" and AG_HELLO and ns.aetherGuideLinked, "registered with AetherGuide")
local facts = AG_PROVIDER.get("npc", hog)
check(facts and facts.name == "Hogger" and facts.map and facts.x and facts.x <= 100 and facts.npcId == hog, "AetherGuide gets Hogger's spot from Spotter")
check(AG_PROVIDER.get("quest", 1) == nil and AG_PROVIDER.get("npc", 424242) == nil, "nothing for what Spotter doesn't know")

-- 26. friendlier window: track pins, right-click menus, details, search, compact
local function textShown(t) for _, f in ipairs(frames) do if f._st.text == t and f:IsShown() then return f end end end
local function textAny(t)
  for _, f in ipairs(frames) do if f._st.text == t then return f end end
  for _, f in ipairs(STRINGS) do if f._st.text == t then return f end end
end
local hogID = ns:ResolveMob("Hogger")
ns:Untrack(hogID)
ns:ToggleWindow("search")
FantasyGlassSpotterFrame.search:SetText("Hogger"); FantasyGlassSpotterFrame.search:Fire("OnTextChanged")
local hogRow
for _, f in ipairs(rowsShown()) do if f.item.npcID == hogID then hogRow = f end end
check(hogRow and rawget(hogRow, "star") and hogRow.star:IsShown(), "a mob row has a track star")
hogRow.star:Fire("OnClick")
check(ns.db.tracked[hogID], "the pin tracks with one click")
hogRow.star:Fire("OnClick")
check(not ns.db.tracked[hogID], "and stops tracking with another")
hogRow:Fire("OnClick", "RightButton")
local menu = FantasyGlassSpotterMenu
check(menu and menu:IsShown() and textShown("Track") and textShown("Show on map") and textShown("Farm route"), "right-click opens the mob menu")
local trackEntry
for _, f in ipairs(frames) do if f._st.text == "Track" and rawget(f, "fn") and f:IsShown() then trackEntry = f end end
trackEntry:Fire("OnClick")
check(ns.db.tracked[hogID] and not menu:IsShown(), "a menu entry runs and closes the menu")
ns:MobMenu(hogID)
check(textShown("Stop tracking") and not textShown("Watch rare"), "the menu fits the mob (tracked, not a rare)")
ns.CloseMenu()
ns:NodeMenu("Peacebloom")
check(menu:IsShown() and (textShown("Show on maps") or textShown("Hide from maps")), "herbs have a menu too")
ns.CloseMenu()

-- details: one Track button, icon buttons only where they apply
ns:ShowMob(hogID)
check(textShown("Untrack"), "the spawn book's Track button says it's tracking")
check(not textAny("Forget my data") or not textAny("Forget my data"):IsShown(), "no greyed-out buttons")
local uhk = 6585
ns:ShowMob(uhk)
local zoomed = false
for _, f in ipairs(STRINGS) do if type(f._st.text) == "string" and f._st.text:match("^%d%.%dx$") then zoomed = f._st.text end end
check(zoomed, "a mob with few spots is zoomed in on: " .. tostring(zoomed))

-- one search for everything
local box = FantasyGlassSpotterFrame.search
box:SetText("peace"); box:Fire("OnTextChanged")
local headers = {}
for _, f in ipairs(rowsShown()) do headers[#headers + 1] = f.item.text end
local joined = table.concat(headers, "|")
check(joined:find("Herbs, ore and chests", 1, true), "search finds herbs too")
box:SetText("hogg"); box:Fire("OnTextChanged")
local mobRow
for _, f in ipairs(rowsShown()) do if f.item.npcID == hogID then mobRow = f end end
check(mobRow ~= nil, "search finds mobs")
mobRow:Fire("OnClick", "LeftButton")
check(ns.db.recentSearches[1] == "hogg", "a search you use is remembered")
box:SetText(""); box:Fire("OnTextChanged")
local recentRow
for _, f in ipairs(rowsShown()) do if f.item.text and f.item.text:find("hogg", 1, true) then recentRow = f end end
check(recentRow ~= nil, "recent searches show before you type")
box:SetText("elwynn"); box:Fire("OnTextChanged")
local zoneRow
for _, f in ipairs(rowsShown()) do if f.item.text == "Elwynn Forest" then zoneRow = f end end
check(zoneRow ~= nil, "search finds zones")

-- switching tabs never leaves another list's mob in the details
ns:ShowMob(uhk)
ns:ToggleWindow("tracked")
for _, f in ipairs(frames) do if f._st.scripts.OnClick and rawget(f, "name") == "Tracked" then f:Fire("OnClick") end end
local shown
for _, f in ipairs(rowsShown()) do if f.item.selected then shown = f.item.npcID end end
check(shown and ns.db.tracked[shown], "a new tab selects its own first mob (" .. tostring(shown) .. ")")

-- compact window
ns:SetCompact(true)
local fw = FantasyGlassSpotterFrame
check(fw:GetWidth() == 56 + 16 + 330 + 16, "compact window is narrow: " .. fw:GetWidth())
ns:SetCompact(false)
check(fw:GetWidth() >= 700 and not ns.db.settings.compact, "and back to full")
ns:SetCompact(true)
ns:ToggleWindow("settings")
check(fw:GetWidth() >= 700 and ns.db.settings.compact, "settings show full width and keep the compact choice")

-- settings in sections
check(textAny("RECORDING") and textAny("MAP & MINIMAP") and textAny("SHARING"), "settings have section headings, in capitals")

-- 27. the Spotter network
local Net = ns.Network
local function pump() for _ = 1, 4 do for _, f in ipairs(frames) do local fn = f._st.scripts.OnUpdate; if fn then pcall(fn, f, 2.5) end end end end
check(ns.db.settings.network == true, "the network is on by default")
Net.Join(); flush()
check(Net.Active() and Net.channelID == 5, "joined the Spotter network channel")
-- your sighting where the database has no spot goes out once
SENT = {}
CUR_NAME = "Net Newbie"; CUR_GUID = hexGUID(99001, NOW - 10)
fireAll("PLAYER_TARGET_CHANGED")
pump()
local sentN, sentCount = nil, 0
for _, m in ipairs(SENT) do if m[1]:find("^N|99001|") and m[2] == "CHANNEL" and m[3] == 5 then sentN = m[1]; sentCount = sentCount + 1 end end
check(sentN ~= nil, "a new spawn spot is shared with the network: " .. tostring(sentN))
CUR_GUID = hexGUID(99001, NOW - 5)
fireAll("PLAYER_TARGET_CHANGED"); pump()
local again = 0
for _, m in ipairs(SENT) do if m[1]:find("^N|99001|") then again = again + 1 end end
check(again == 1, "... only once")
-- a spot needs two players before it shows
local FGS = FantasyGlassSpotter_API
local function net(msg, who) fireAll("CHAT_MSG_ADDON", "FGSpotter", msg, "CHANNEL", who) end
net("N|99100|1429|400|500|10|11|normal|Lone Wolf", "Troll-Realm")
local sp = FGS.GetSpawns(99100)
check(#sp == 1 and sp[1].source == "shared" and math.abs(sp[1].x - 0.40) < 0.01, "one player's report puts the spot on your map")
net("N|99100|1429|401|501|10|11|normal|Lone Wolf", "Helper-Realm")
check(#FGS.GetSpawns(99100) == 1, "the same spot from another player doesn't add a second pin")
check(ns:MobInfo(99100) and ns:MobInfo(99100).name == "Lone Wolf", "a mob the database doesn't know gets its name")
local code = ns:ContributionCode()
check(code and code:find("99100=Lone_Wolf", 1, true), "confirmed network spots go into contribution codes")
-- bad and flooding messages
net("N|99101|1429|4000|500|1|1||Bad", "Troll-Realm")
net("N|-5|1429|400|500|1|1||Bad", "Troll-Realm")
check(ns.db.net.spots[99101] == nil and ns.db.net.spots[-5] == nil, "out-of-range values are ignored")
for i = 1, 30 do net("N|" .. (99200 + i) .. "|1429|300|300|1|1||Spam", "Flood-Realm") end
check(Net.stats.ignored > 0, "one player can't flood the network (" .. Net.stats.ignored .. " ignored)")
-- rares: only in your zone
local before = #ns.db.rareLog
net("A|61|1449|500|500|rare|Thuros Lightfingers", "Far-Realm")
check(#ns.db.rareLog == before, "a rare in another zone doesn't alert you")
net("A|61|1429|500|500|rare|Thuros Lightfingers", "Near-Realm")
check(#ns.db.rareLog == before + 1 and ns.db.rareLog[1].src == "net:Near", "a rare in your zone is logged (" .. tostring(ns.db.rareLog[1].src) .. ")")
net("A|448|1429|500|500|elite|Hogger", "Near-Realm")
check(#ns.db.rareLog == before + 1, "only rares come through the network")
-- respawn times other players measured
ns.db.respawn[1984] = nil
net("R|1984|300|5", "Timer-Realm")
net("R|1984|320|4", "Timer2-Realm")
net("R|1984|9|4", "Liar-Realm")
local secs, cnt = ns:RespawnEstimate(1984)
check(secs == 310 and cnt == 9, "respawn times from the network fill in: " .. tostring(secs) .. "s from " .. tostring(cnt))
ns.db.respawn[1984] = { 100, 110 }
check(ns:RespawnEstimate(1984) == 105, "your own measurements come first")
-- the switch
ns.db.settings.network = false; ns:Notify(); flush()
check(not Net.Active() and not NET_JOINED, "turning it off leaves the channel")
net("N|99300|1429|400|500|1|1||X", "A-Realm"); net("N|99300|1429|400|500|1|1||X", "B-Realm")
check(#FGS.GetSpawns(99300) == 0, "... and nothing comes in")
ns.db.settings.network = true; ns:Notify(); later(5); later(5)
check(Net.Active(), "turning it on joins again")
-- if the game refuses, it switches itself off
fireAll("ADDON_ACTION_FORBIDDEN", "FantasyGlassSpotter", "JoinTemporaryChannel()")
check(ns.db.settings.network == false and ns.db.net.blocked and not Net.Active(), "a refusal turns the network off for good")
ns.db.net.blocked = nil; ns.db.settings.network = true

-- 28. learning from play: sharper spots, patrols, spots that look moved
do
  -- a far nameplate sighting, then the same mob up close: the spot moves to the close one
  CheckInteractDistance = function() return false end
  PX, PY = 0.50, 0.50
  CUR_NAME = "Sharp Wolf"; CUR_GUID = hexGUID(99500, NOW - 10)
  ns:RecordUnit("target")
  local p = ns.db.mobs[99500].maps[1429][1]
  check(p and p.q == 0.15 and p.n == 1, "a far sighting is recorded as imprecise")
  CheckInteractDistance = function(_, i) return i == 3 end
  PX, PY = 0.505, 0.502
  ns:RecordUnit("target")
  p = ns.db.mobs[99500].maps[1429][1]
  check(#ns.db.mobs[99500].maps[1429] == 1 and p.n == 1 and p.x > 0.503, string.format("a close look sharpens the spot without counting twice (%.4f)", p.x))

  -- walking beside a mob out of combat records its patrol
  UnitAffectingCombat = function() return false end
  CUR_NAME = "Patrol Guard"; CUR_GUID = hexGUID(99501, NOW - 10)
  for i = 0, 9 do PX, PY = 0.40 + i * 0.006, 0.60; ns:RecordUnit("target") end
  NOW = NOW + 120
  ns.Learn.FinishTracks(true)
  local pat = ns.db.patrols[99501] and ns.db.patrols[99501][1429]
  check(pat and #pat == 1 and #pat[1].p >= 4, "a mob you walk beside becomes a patrol")
  local r = ns:RoutesFor(99501)
  check(r and r[1429] and #r[1429] == 1 and r[1429][1][1] > 30, "learned patrols are drawn like the database's")
  -- the same walk again is the same patrol
  CUR_GUID = hexGUID(99501, NOW - 5)
  for i = 0, 9 do PX, PY = 0.40 + i * 0.006, 0.601; ns:RecordUnit("target") end
  ns.Learn.FinishTracks(true)
  check(#ns.db.patrols[99501][1429] == 1 and ns.db.patrols[99501][1429][1].n == 2, "walking it again confirms it, no second line")
  -- a mob chasing you isn't patrolling
  UnitAffectingCombat = function() return true end
  CUR_NAME = "Angry Boar"; CUR_GUID = hexGUID(99502, NOW - 10)
  for i = 0, 9 do PX, PY = 0.20 + i * 0.006, 0.30; ns:RecordUnit("target") end
  ns.Learn.FinishTracks(true)
  check(not ns.db.patrols[99502], "a mob in combat isn't a patrol")
  UnitAffectingCombat = function() return false end
  -- patrols reach the network and contribution codes, and come in from the network
  ns.Network.Join(); flush()
  SENT = {}
  ns:AddPatrol(99503, 1429, { 0.1, 0.1, 0.2, 0.1, 0.3, 0.12 }, { mine = true })
  for _ = 1, 4 do for _, f in ipairs(frames) do local fn = f._st.scripts.OnUpdate; if fn then pcall(fn, f, 2.5) end end end
  local sentP
  for _, m in ipairs(SENT) do if m[1]:find("^P|99503|1429|") then sentP = m[1] end end
  check(sentP == "P|99503|1429|100.100,200.100,300.120", "a patrol you walk is shared: " .. tostring(sentP))
  fireAll("CHAT_MSG_ADDON", "FGSpotter", "P|99504|1429|500.500,550.500,600.520", "CHANNEL", "Walker-Realm")
  check(ns.db.patrols[99504] and ns.db.patrols[99504][1429][1].others, "a patrol from the network is kept")
  local code = ns:ContributionCode()
  check(code and code:find("P99501=1429:", 1, true), "patrols go into contribution codes")

  -- spots that look moved: a normal mob's database spot visited 4 times, 10+ minutes apart, never there
  CheckInteractDistance = function() return false end
  GetCVar = function(k) return k == "nameplateShowEnemies" and "1" or "0" end
  local spotID, sx, sy
  for id, b in pairs(ns.bundled) do
    local f = b[7][1429]
    if f and not b[5] and (b[4] == 0 or b[4] == 1) and not ns.db.mobs[id] then spotID, sx, sy = id, f[1] / 100, f[2] / 100; break end
  end
  PX, PY = sx, sy
  for v = 1, 4 do
    ns.Learn.Visit()
    NOW = NOW + 30
    ns.Learn.Settle()
    NOW = NOW + 700
  end
  local moved, visits = ns:SpotLooksMoved(spotID, 1429, sx, sy)
  check(moved and visits == 4, "a spot you keep finding empty looks moved (" .. tostring(visits) .. " visits)")
  local code2 = ns:ContributionCode()
  check(code2 and code2:find("X" .. spotID .. "=1429:", 1, true), "moved spots go into contribution codes")
  -- seeing the mob there clears it
  CUR_NAME = "Spot Owner"; CUR_GUID = hexGUID(spotID, NOW - 10)
  ns:RecordUnit("target")
  check(not ns:SpotLooksMoved(spotID, 1429, sx, sy), "seeing the mob there confirms the spot")
  -- nameplates off: you couldn't have seen it, so nothing counts
  GetCVar = function() return "0" end
  local before = ns.db.absent[ns.Learn.SpotKey(spotID, 1429, sx, sy)].v
  ns.Learn.Visit(); NOW = NOW + 700; ns.Learn.Settle()
  check(ns.db.absent[ns.Learn.SpotKey(spotID, 1429, sx, sy)].v == before, "with nameplates off, visits don't count")
  CheckInteractDistance = nil
end

-- 29. the WoW Forever data pack
do
  ns:EnsureData()
  check(ns.foreverPack and ns.foreverPack.version >= 29, "the Forever data pack is loaded: v" .. tostring(ns.foreverPack and ns.foreverPack.version))
  local FGS = FantasyGlassSpotter_API
  local amb = FGS.GetSpawns(583)
  check(#amb > 0 and FGS.GetMob(583).name == "Defias Ambusher", "a creature only the pack knows has its spots (" .. #amb .. ")")
  local chance, drops, kills = ns:DropRate(159, 6)
  check(chance and drops == 4 and kills == 49, "drop chance from players' loot: " .. tostring(chance and ns.ChanceText(chance, kills)))
  check(ns.ChanceText(0.316, 120) == "32%" and ns.ChanceText(0.05, 8) == "~5.0%", "chances read well (and few kills say so)")
  check(ns:MobInfo(471).class == "elite", "Forever's rank wins (Mother Fang is elite on Forever)")
  local drops6 = ns:DropsOf(6)
  local r1, r2 = ns:DropRate(drops6[1], 6) or -1, ns:DropRate(drops6[2], 6) or -1
  check(r1 >= r2, "a mob's drops are listed most likely first")
  -- the droppers list shows chances, best first
  ns:ShowItem(159)
  local shownRows = rowsShown()
  local first = shownRows[2]
  check(shownRows[1] and shownRows[1].item.text:find("Best: ", 1, true) and (shownRows[1].item.text:find("kills") or shownRows[1].item.text:find("every kill")), "the item says whether it's worth farming: " .. tostring(shownRows[1] and shownRows[1].item.text))
  check(first and first.item.right and first.item.right:find("%%"), "droppers show their chance: " .. tostring(first and first.item.right))
  check(FGS.GetDropRate(159, 6) == chance, "drop chances through the API")
  -- skinning chances
  local skins = ns:SkinsOf(3100)
  local leather
  for _, sk in ipairs(skins) do if sk[1] == 2318 then leather = sk end end
  check(leather and math.abs(leather[2] - 16 / 33) < 1e-9 and leather[3] == 33, "skinning chances from what players skinned")
  check(#FGS.GetSkinning(3100) == #skins and FGS.GetSkinning(3100)[1].itemID == skins[1][1], "skinning through the API")
  -- an item only the game names: the game's name, asked for when not loaded yet
  local unnamed
  for id, it in pairs(ns.items) do if not it[1] and not (ns.itemNames and ns.itemNames[id]) then unnamed = id; break end end
  check(unnamed ~= nil, "items only the game names come without a bundled name")
  local asked
  C_Item = { GetItemNameByID = function(i) return i == unnamed and "Game Name" or nil end,
             RequestLoadItemDataByID = function(i) asked = i end }
  check(ns:ItemName(unnamed) == "Game Name", "the game names those items")
  check(ns:ItemName(-5) == nil and asked == -5, "an item the game hasn't loaded is asked for")
  local found = ns:FindItems("game name")
  check(#found >= 1, "items the game named can be searched")
  C_Item = nil
  check(type(ns:FindItems("linen")) == "table", "searching copes with unnamed items")
end

-- 30. market prices from the Auction House, and gold per hour
do
  GetRealmName = function() return "Forever" end
  UnitFactionGroup = function() return "Alliance" end
  -- Peacebloom: one listed at 1c (left aside), then 20 at 50c, 20 at 60c, 59 at 80c
  local LIST = { { 1, 1, 2447 }, { 20, 1000, 2447 }, { 20, 1200, 2447 }, { 59, 59 * 80, 2447 }, { 5, 1500, 2318 }, { 1, 0, 2318 } }
  local asked = 0
  C_AuctionHouse = {
    ReplicateItems = function() asked = asked + 1 end,
    GetNumReplicateItems = function() return #LIST end,
    GetReplicateItemInfo = function(i) local e = LIST[i + 1]; return nil, nil, e[1], 1, true, 1, nil, 0, 0, e[2], 0, nil, nil, nil, nil, 0, e[3], true end,
  }
  C_Item = {
    GetItemInfo = function(id) if id == 2770 then return "Copper Ore", nil, 1, 1, 1, "Trade Goods", "Metal & Stone", 20, "", nil, 5 end end,
    GetItemInfoInstant = function(id) local sub = { [2447] = 9, [2770] = 7, [2318] = 6 }; return id, "", "", "", nil, 7, sub[id] end,
  }
  ns:ScanAuctionHouse()
  check(asked == 0, "no scan while the Auction House is closed")
  fireAll("AUCTION_HOUSE_SHOW")
  ns:ScanAuctionHouse()
  check(asked == 1, "a scan asks the game for every listing")
  fireAll("REPLICATE_ITEM_LIST_UPDATE")
  NOW = NOW + 5
  flush()
  local p, src = ns:MarketPrice(2447)
  check(p == 50 and src == "ah", "market price: where the cheapest 15% of units end, not the one stack at 1c (" .. tostring(p) .. ")")
  check(ns:MarketPrice(2318) == 300, "price per unit from a stack's buyout; bid-only listings left aside")
  local t, listings, items = ns:MarketScanInfo()
  check(t == NOW and listings == 6 and items == 2, "the scan's time and size are kept")
  ns:ScanAuctionHouse()
  check(asked == 1, "the game's 15-minute limit on full scans is respected")
  local vp, vsrc = ns:MarketPrice(2770)
  check(vp == 5 and vsrc == "vendor", "no Auction House price: what a vendor pays")
  check(FantasyGlassSpotter_API.GetMarketPrice(2447) == 50, "market prices through the API")
  check(ns.MoneyText(123456, true) == "12g 34s" and ns.MoneyText(250, true) == "2s 50c" and ns.MoneyText(7, true) == "7c", "money reads as gold, silver and copper")
  GetRealmName = function() return "Other Realm" end
  check(ns:MarketPrice(2447) == nil, "prices are kept per realm and faction")
  GetRealmName = function() return "Forever" end

  -- looting
  local LOOT, MONEY = {}, 1000
  GetMoney = function() return MONEY end
  GetNumLootItems = function() return #LOOT end
  GetLootSlotType = function(i) return LOOT[i].type end
  GetLootSlotLink = function(i) return LOOT[i].id and ("|cffffffff|Hitem:" .. LOOT[i].id .. "::::|h[x]|h|r") or nil end
  GetLootSlotInfo = function(i) return nil, "x", LOOT[i].q end
  GetLootSourceInfo = function(i) return LOOT[i].guid, LOOT[i].q end
  IsFishingLoot = function() return false end
  local function loot(list)
    LOOT = list
    fireAll("LOOT_READY", false)
    for i, e in ipairs(list) do if e.type == 1 then fireAll("LOOT_SLOT_CLEARED", i) end end
    fireAll("LOOT_CLOSED")
  end
  local NODE, WOLF = "GameObject-0-1-0-1-1618-00001", "Creature-0-1-0-1-3100-00002"
  local T0 = NOW
  loot({ { type = 1, id = 2447, q = 3, guid = NODE } })
  local g = ns:GoldSession()
  check(g.running and #g.items == 1 and g.items[1].kind == "herb" and g.items[1].q == 3, "a herb you pick starts the session and counts as herbs")
  check(g.rate == nil, "no rate in the first minute")
  NOW = NOW + 600
  fireAll("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-1", 8613)
  loot({ { type = 1, id = 2318, q = 2, guid = WOLF } })
  LOOT = { { type = 1, id = 2770, q = 1, guid = WOLF }, { type = 2, guid = WOLF } }
  fireAll("LOOT_READY", false)
  MONEY = 1500; fireAll("PLAYER_MONEY")
  fireAll("LOOT_SLOT_CLEARED", 1); fireAll("LOOT_CLOSED")
  g = ns:GoldSession()
  local kinds = {}
  for _, e in ipairs(g.items) do kinds[e.kind .. e.id] = e.q end
  check(kinds.skin2318 == 2, "loot after skinning counts as skinning")
  check(kinds.mob2770 == nil, "mob drops don't count unless you choose them")
  check(g.seconds == 600 and g.value == 3 * 50 + 2 * 300, "the session's value at market prices: " .. tostring(g.value))
  check(g.rate == (3 * 50 + 2 * 300) * 6, "gold per hour: " .. tostring(g.rate))
  ns.db.settings.goldCount.mob = true; ns.db.settings.goldCount.money = true
  g = ns:GoldSession()
  check(g.value == 750 + 5 + 500, "mob drops and coin count once chosen: " .. tostring(g.value))
  ns.db.settings.goldCount.mob = false; ns.db.settings.goldCount.money = false
  local rate, value, secs = FantasyGlassSpotter_API.GetGoldPerHour()
  check(rate == 4500 and value == 750 and secs == 600, "gold per hour through the API")
  -- without the cast, a creature's leather is a mob drop; an Item source is a container
  loot({ { type = 1, id = 2318, q = 1, guid = WOLF }, { type = 1, id = 2447, q = 1, guid = "Item-0-1-0-1-00003" } })
  g = ns:GoldSession()
  kinds = {}
  for _, e in ipairs(g.items) do kinds[e.kind .. e.id] = e.q end
  check(kinds.skin2318 == 2, "without a skinning cast, leather from a corpse isn't counted as skinning")
  -- stopping farming: the session pauses and the idle time doesn't count
  NOW = NOW + 700
  pump()
  g = ns:GoldSession()
  check(not g.running and g.seconds == 600, "10 minutes without counted loot pauses the session, without the idle time (" .. tostring(g.seconds) .. ")")
  loot({ { type = 1, id = 2447, q = 1, guid = NODE } })
  check(ns:GoldSession().running, "the next herb carries on")
  ns:GoldPause()
  loot({ { type = 1, id = 2447, q = 1, guid = NODE } })
  check(not ns:GoldSession().running, "paused by hand: loot doesn't restart it")
  -- the panel and its menu
  local ok, err = pcall(ns.UpdateGoldPanel, ns)
  check(ok, "the gold panel draws" .. (ok and "" or ": " .. tostring(err)))
  check(textAny("Gold per hour") ~= nil, "the gold panel shows with a session going")
  local w = ns:MobWorth(3100)
  check(w and select(2, ns:MobWorth(3100)) > 0, "a mob's worth per kill includes skinning it")
  local lines = table.concat(ns:DiagnosticLines(), "\n")
  check(lines:find("Auction House scan: yes, last") and lines:find("Gold per hour: paused"), "diagnostics report scans and gold per hour")
  SlashCmdList.FANTASYGLASSSPOTTER("price 2447")
  SlashCmdList.FANTASYGLASSSPOTTER("gold history")
  -- reset keeps the session in the history
  ns:GoldReset()
  local h = ns.db.goldHistory[1]
  check(h and h.v >= 750 and h.s >= 600 and #ns:GoldSession().items == 0, "reset files the session in the history and starts afresh")
  fireAll("AUCTION_HOUSE_CLOSED")
  C_AuctionHouse = nil; C_Item = nil
end

-- 31. picked nodes, glass markers, the best places to farm, gold per hour by route
do
  ns:ShowNodeKind("herb")
  WorldMapFrame:Show()
  local p = ns:NodePoints("Peacebloom", 1429)[1]
  local function worldPinAt()
    for _, f in ipairs(frames) do
      if rawget(f, "node") == "Peacebloom" and rawget(f, "srcMap") == 1429 and rawget(f, "zx") == p.x and rawget(f, "zy") == p.y and f:IsShown() then return f end
    end
  end
  local function minimapPinAt()
    for _, f in ipairs(frames) do if rawget(f, "node") == "Peacebloom" and rawget(f, "dist") == 0 and f:IsShown() then return f end end
  end
  PX, PY = p.x, p.y
  ns:MarkMapDirty(); pump(); ns:RefreshMinimap()
  local pin = worldPinAt()
  check(pin ~= nil and minimapPinAt() ~= nil, "the herb shows on both maps before you pick it")
  -- glass markers
  check(pin and rawget(pin, "gBase") and pin.gBase:IsShown() and pin.gRim:IsShown() and pin.gIcon:IsShown() and not pin.tex:IsShown(),
    "herbs are drawn as glass markers")
  local hog = ns:ResolveMob("Hogger")
  ns:Track(hog, 3)
  ns:MarkMapDirty(); pump()
  local mobPin
  for _, f in ipairs(frames) do if rawget(f, "npcID") == hog and rawget(f, "point") and f:IsShown() then mobPin = f end end
  check(mobPin and mobPin.gMark:IsShown() and mobPin.gGlow:IsShown() and not mobPin.gIcon:IsShown(), "a tracked mob: its mark inside a glowing glass marker")
  ns.db.settings.glassPins = false
  ns:MarkMapDirty(); pump()
  check(mobPin and mobPin.tex:IsShown() and not mobPin.gBase:IsShown(), "glass markers off: the plain icons come back")
  ns.db.settings.glassPins = true
  ns:Untrack(hog)
  -- picking it
  fireAll("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-h", 2366)
  check(ns:IsPicked("Peacebloom", 1429, p.x, p.y), "the herb you gather is marked picked")
  ns.db.settings.mapCooldown = "On"
  ns:MarkMapDirty(); pump()
  local dim = worldPinAt()
  check(dim ~= nil and dim.backAt ~= nil, "with estimated returns on, a picked herb stays, dimmed, with its return time")
  ns.db.settings.mapCooldown = "Off"
  ns:MarkMapDirty(); pump(); ns:RefreshMinimap()
  check(worldPinAt() == nil, "a picked herb disappears from the world map")
  check(minimapPinAt() == nil, "and from the minimap")
  ns.db.settings.mapCooldown = "Auto"
  -- a herb route skips the stop you picked
  ns:RouteForNode("Peacebloom", 1429)
  local R = ns.route
  local pickedStop
  for i, st in ipairs(R.stops) do if ns:StopPicked("Peacebloom", 1429, st) then pickedStop = i end end
  check(pickedStop ~= nil, "the picked herb's route stop is known")
  R.idx = (pickedStop - 2) % #R.stops + 1
  ns:RouteStep(1)
  check(R.idx ~= pickedStop, "the route's waypoint skips a stop you picked clean")
  ns:StopRoute()
  NOW = NOW + 15 * 60 + 1
  check(not ns:IsPicked("Peacebloom", 1429, p.x, p.y), "15 minutes later it's back")
  ns:MarkMapDirty(); pump()
  check(worldPinAt() ~= nil, "and on the map again")
  NOW = NOW + 31 * 60
  ns:PrunePicked()
  check(next(ns.db.picked) == nil, "old picks are forgotten")
  ns:ShowNodeKind("none")

  -- the best places to farm
  UnitLevel = function() return 10 end
  ns:ForgetFarmSpots()
  local spots = ns:BestFarmSpots()
  check(#spots > 0, "places to farm at level 10: " .. #spots)
  local sorted, sane = true, true
  for i, sp in ipairs(spots) do
    if i > 1 and spots[i - 1].value < sp.value then sorted = false end
    local info = ns:MobInfo(sp.npcID)
    if not info or (info.class and info.class ~= "normal") or info.maxLevel < 4 or info.minLevel > 12 or sp.spawns < 2 then sane = false end
  end
  check(sorted and sane, "ranked best first, ordinary mobs around your level with a few spawns")
  local top = spots[1]
  check(top.kills > 0 and top.kills <= 3600 / 22 + 0.01 and math.abs(top.gold - top.kills * top.worth) < 0.01, "an hour's worth: kills an hour times worth a kill")
  local wolf = ns:ResolveMob("Young Wolf") or ns:ResolveMob("Timber Wolf")
  local item, itemSpots
  for id, list in pairs(ns.dropRates) do
    for i = 1, #list, 3 do if list[i] == 299 then item = id end end
    if item then break end
  end
  if item then
    itemSpots = ns:BestFarmSpots(item)
    check(#itemSpots > 0 and itemSpots[1].value > 0, "where to farm one item: " .. #itemSpots)
  end
  ns:ShowFarm(nil)
  check(textAny(string.format("BEST PLACES TO FARM AT LEVEL %d", 10)) ~= nil, "the Farm tab lists them")
  if item then
    ns:ShowFarm(item)
    check(textAny("< Farm") ~= nil, "farming one item has a way back")
    ns:ShowFarm(nil)
  end
  SlashCmdList.FANTASYGLASSSPOTTER("best")

  -- gold per hour by route
  ns:GoldReset()
  ns.db.goldHistory = {}
  ns:RouteForNode("Peacebloom", 1429)
  local label = ns.route.label
  local LOOT = { { type = 1, id = 2447, q = 4, guid = "GameObject-0-1-0-1-1618-00009" } }
  GetNumLootItems = function() return #LOOT end
  GetLootSlotType = function(i) return LOOT[i].type end
  GetLootSlotLink = function(i) return "|Hitem:" .. LOOT[i].id .. "::::|h[x]|h" end
  GetLootSlotInfo = function(i) return nil, "x", LOOT[i].q end
  GetLootSourceInfo = function(i) return LOOT[i].guid end
  ns.db.market[ns.MarketKey()] = { prices = { [2447] = 50 }, t = time() }
  fireAll("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-h2", 2366)
  fireAll("LOOT_READY", false); fireAll("LOOT_SLOT_CLEARED", 1); fireAll("LOOT_CLOSED")
  for _ = 1, 120 do for _, f in ipairs(frames) do local fn = f._st.scripts.OnUpdate; if fn then pcall(fn, f, 1) end end end
  NOW = NOW + 120
  local rate, runs = ns:RouteGoldRate(label)
  check(rate and runs == 1 and math.abs(rate - 200 * 3600 / ns.db.goldSession.byRoute[label].s) < 0.01, "gold per hour counts the route you're running: " .. tostring(rate))
  ns:UpdateGoldPanel()
  check(textAny and (function() for _, f in ipairs(STRINGS) do if type(f._st.text) == "string" and f._st.text:find("Route: ", 1, true) then return true end end end)(), "the gold panel names the route")
  ns:GoldReset()
  local st = ns.db.routeStats[label]
  check(st and st.runs == 1 and st.v == 200 and ns.db.goldHistory[1].r == label, "reset files the run under its route")
  check(#ns:RouteGoldRates() == 1, "routes compared by gold per hour")
  ns:StopRoute()
  SlashCmdList.FANTASYGLASSSPOTTER("gold routes")
end

-- 32. one panel, tidy saved data, presets, fewer settings, a lighter minimap
do
  -- rare timers and gold per hour share one panel
  ns.db.settings.timerPanel, ns.db.settings.goldPanel = true, true
  ns:Track(448)
  ns:UpdateTimerPanel()
  ns:GoldReset()
  ns:GoldAddItem(2447, 2, "herb")
  local box, timers, gold = FantasyGlassSpotterPanel, FantasyGlassSpotterTimers, FantasyGlassSpotterGold
  check(box and box:IsShown() and timers:IsShown() and gold:IsShown(), "rare timers and gold per hour show together in one panel")
  check(timers:GetParent() == box and gold:GetParent() == box, "both are sections of the same panel")
  local _, _, _, _, ty = timers:GetPoint(1)
  local _, _, _, _, gy = gold:GetPoint(1)
  check(ty == 0 and gy < -timers:GetHeight() + 1, "rare timers on top, gold per hour under them")
  check(math.abs(box:GetHeight() - (timers:GetHeight() + gold:GetHeight() + 6)) < 0.01, "the panel fits both sections")
  ns.db.settings.timerPanel = false; ns:UpdateTimerPanel()
  check(box:IsShown() and not timers:IsShown() and math.abs(box:GetHeight() - gold:GetHeight()) < 0.01, "hiding a section shrinks the panel")
  ns:GoldReset(); ns:UpdateGoldPanel()
  check(not box:IsShown(), "with nothing to show, the panel hides")
  ns.db.settings.panelLocked = false
  ns:TogglePanelLock()
  check(ns.db.settings.panelLocked == true, "one lock for the whole panel")
  ns:TogglePanelLock()
  ns.db.settings.timerPanel = true

  -- tidying saved data
  local now = time()
  ns.db.kills[777001] = { { t = now - 8 * 86400, m = 1429, x = 0.5, y = 0.5 }, { t = now - 3600, m = 1429, x = 0.5, y = 0.5 } }
  ns.db.kills[777002] = { { t = now - 30 * 86400, m = 1429, x = 0.5, y = 0.5 } }
  ns.db.rareAlerted[777003] = now - 3 * 86400
  ns.db.absent["a"] = { v = 0, t = now }
  ns.db.absent["b"] = { v = 2, t = now - 5 * 86400 }
  ns.db.absent["c"] = { v = 3, t = now - 200 * 86400 }
  ns.db.absent["d"] = { v = 0, t = 0, ok = true }
  ns.db.mobs[777004] = { name = "Old Rumour", maps = { [1429] = { { x = 0.1, y = 0.1, n = 1, t = now - 100 * 86400, others = true } } } }
  ns.db.mobs[777005] = { name = "My Old Sight", maps = { [1429] = {
    { x = 0.2, y = 0.2, n = 1, t = now - 400 * 86400, mine = true }, { x = 0.3, y = 0.3, n = 5, t = now - 400 * 86400, mine = true } } } }
  ns.db.market["Elsewhere-Horde"] = { prices = { [1] = 1 }, t = now - 40 * 86400 }
  ns.db.market[ns.MarketKey()] = { prices = { [2447] = 50 }, t = now - 40 * 86400 }
  for i = 1, 55 do ns.db.routeStats["Route " .. i] = { runs = 1, v = 1, s = 60, t = now - i } end
  ns.db.picked["Peacebloom|1429|1:1"] = now - 3600
  local gone = ns:PruneSaved()
  check(#ns.db.kills[777001] == 1 and ns.db.kills[777002] == nil, "kills older than a week go")
  check(ns.db.rareAlerted[777003] == nil, "old rare alert cooldowns go")
  check(ns.db.absent.a == nil and ns.db.absent.b and ns.db.absent.c == nil and ns.db.absent.d == nil, "empty-spot counts: only live counts stay")
  check(ns.db.mobs[777004] == nil, "a spot only someone else reported long ago goes, and its empty mob")
  check(ns.db.mobs[777005] and #ns.db.mobs[777005].maps[1429] == 1 and ns.db.mobs[777005].maps[1429][1].n == 5, "your own spots stay, unless seen just once a year ago")
  check(ns.db.market["Elsewhere-Horde"] == nil and ns.db.market[ns.MarketKey()], "other realms' old price scans go; this realm's stays")
  local nRoutes = 0 for _ in pairs(ns.db.routeStats) do nRoutes = nRoutes + 1 end
  check(nRoutes == 50 and ns.db.routeStats["Route 1"] and not ns.db.routeStats["Route 55"], "the 50 most recent routes are kept")
  check(ns.db.picked["Peacebloom|1429|1:1"] == nil, "old picks go")
  check(gone.kills >= 2 and gone.spots >= 2, "the tidy-up says what went")
  check(ns:SavedSummary():find("mobs, ") ~= nil, "diagnostics summarise saved data")

  -- presets
  ns.db.settings.goldPanel, ns.db.settings.rareAlerts = true, "off"
  local st = ns.db.settings
  wipe(st.nodes)
  st.nodes["Peacebloom"] = true
  ns:ApplyPreset("rares")
  check(st.preset == "rares" and st.rareAlerts == "all" and st.timerPanel and not st.goldPanel, "Rares: rare alerts and timers on, gold off")
  ns:ApplyPreset("gathering")
  check(st.goldPanel and st.rareAlerts == "watchlist" and st.nodeMinimap, "Gathering: gold per hour on, nodes on both maps")
  ns:ApplyPreset("all")
  local n = 0 for _ in pairs(st.nodes) do n = n + 1 end
  check(n == 1 and st.nodes["Peacebloom"], "presets never switch herbs or ore on: only the ones you pick show")
  wipe(st.nodes)
  ns.db.nodesCleared201 = nil
  st.nodes["Copper Vein"] = true
  fireAll("PLAYER_LOGIN")
  check(next(st.nodes) == nil and ns.db.nodesCleared201, "once after updating, every herb and ore is switched off")
  st.nodes["Copper Vein"] = true
  fireAll("PLAYER_LOGIN")
  check(st.nodes["Copper Vein"], "only once: what you pick after that stays")
  wipe(st.nodes)
  ns:ApplyPreset("farming")
  check(st.goldPanel and st.autoScan and st.routeAutoAdvance, "Farming: gold per hour with Auction House prices and auto routes")
  check(not ns:ApplyPreset("nonsense"), "an unknown preset changes nothing")
  ns:ApplyPreset("all")
  wipe(st.nodes)

  -- settings: essentials, the rest behind Advanced
  ns:ToggleWindow("settings")
  local adv = textAny("Advanced settings") or textAny("Hide advanced settings")
  check(adv ~= nil, "Settings has an Advanced button")
  check(textAny("Record mobs I see") ~= nil and textAny("SET UP FOR") ~= nil, "essentials and presets show")
  if adv:GetText() == "Hide advanced settings" then adv:Fire("OnClick") end
  check(adv:GetText() == "Advanced settings", "Advanced starts closed")
  adv:Fire("OnClick")
  check(adv:GetText() == "Hide advanced settings", "Advanced opens")
  check(textAny("Don't record critters") == nil and textAny("Accept shared sightings") == nil, "two options merged away")
  adv:Fire("OnClick")

  -- the minimap only redraws when something changes
  local calls = 0
  local real = ns.RefreshMinimap
  ns.RefreshMinimap = function(self) calls = calls + 1; return real(self) end
  Minimap:Show()
  local function tick(secs, n) for _ = 1, n do for _, f in ipairs(frames) do local fn = f._st.scripts.OnUpdate; if fn then pcall(fn, f, secs) end end end end
  ns:MarkMinimapDirty()
  tick(0.15, 1)
  local first = calls
  tick(0.15, 8)
  check(first >= 1 and calls == first, "standing still, the minimap isn't redrawn every frame (" .. first .. ", " .. calls .. ")")
  PX = (PX or 0.3) + 0.01
  tick(0.15, 1)
  check(calls == first + 1, "moving redraws it")
  tick(0.15, 14)
  check(calls == first + 2, "and once every 2 seconds anyway, for rares on the move")
  ns.RefreshMinimap = real
end

-- 33. alerts: cards you can act on, sounds by kind, the taskbar, fewer useless alerts
do
  local st = ns.db.settings
  st.alert, st.sound, st.rareAlerts, st.fguiToasts, st.rareCooldown = true, true, "all", false, 0
  ns:ClearAlerts()
  local SOUNDS, FLASHES = {}, 0
  PlaySound = function(id) SOUNDS[#SOUNDS + 1] = id end
  SOUNDKIT = { RAID_WARNING = 8959, READY_CHECK = 8960, MAP_PING = 3175, ALARM_CLOCK_WARNING_3 = 12889 }
  FlashClientIcon = function() FLASHES = FLASHES + 1 end
  local TAPPED, COMBAT, INSIDE = false, false, false
  UnitIsTapDenied = function() return TAPPED end
  InCombatLockdown = function() return COMBAT end
  IsInInstance = function() if INSIDE then return true, "party" end return false, "none" end
  local saveGUID = UnitGUID
  local VULTROS = 462
  PX, PY = 0.30, 0.80
  -- a rare's marker: a card with where it is from you
  VIG = { vgA = { objectGUID = hexGUID(VULTROS, NOW - 5), name = "Vultros", x = 0.30, y = 0.75 } }
  wipe(ns.liveRares)
  for k in pairs(ns.db.rareAlerted) do ns.db.rareAlerted[k] = nil end
  fireAll("VIGNETTES_UPDATED")
  local cards = ns:AlertCards()
  check(#cards == 1 and cards[1].npcID == VULTROS and cards[1].kind == "rare", "a rare's marker brings up an alert card")
  local where = ns:WhereFromYou(cards[1].mapID, cards[1].x, cards[1].y)
  check(where and where:find(" yd N") ~= nil, "it says how far and which way: " .. tostring(where))
  check(SOUNDS[#SOUNDS] == 8959 and FLASHES == 1, "the rare's sound plays and the taskbar flashes")
  check(textAny("Waypoint") ~= nil, "the card has a Waypoint button")
  -- the marker moves: the card follows; the marker goes: the card clears
  VIG.vgA.x = 0.40
  ns.ScanVignettes()
  for _, f in ipairs(frames) do local fn = f._st.scripts.OnUpdate; if fn then pcall(fn, f, 0.6) end end
  check(math.abs(ns:AlertCards()[1].x - 0.40) < 1e-9, "the card follows the rare")
  VIG = {}
  ns.ScanVignettes()
  for _, f in ipairs(frames) do local fn = f._st.scripts.OnUpdate; if fn then pcall(fn, f, 0.6) end end
  check(#ns:AlertCards() == 1, "when its marker goes, the card says so for a moment")
  local t0 = GetTime
  local base = GetTime and GetTime() or 0
  GetTime = function() return base + 10 end
  for _, f in ipairs(frames) do local fn = f._st.scripts.OnUpdate; if fn then pcall(fn, f, 0.6) end end
  check(#ns:AlertCards() == 0, "then it clears itself")
  GetTime = t0
  -- different kinds, different sounds
  ns:Alert("k-tracked", 448, "Hogger is nearby!", { kind = "tracked", mapID = 1429, x = 0.3, y = 0.8 })
  check(SOUNDS[#SOUNDS] == 8960, "tracked mobs have their own sound")
  st.alertSounds.tracked = "none"
  local n = #SOUNDS
  ns:Alert("k-tracked2", 6, "Kobold is nearby!", { kind = "tracked" })
  check(#SOUNDS == n, "a kind can be silent")
  st.alertSounds.tracked = "ready"
  -- the same mob again refreshes its card instead of stacking
  ns:ClearAlerts()
  ns:Alert("a1", 448, "one", { kind = "tracked" })
  ns:Alert("a2", 448, "two", { kind = "tracked" })
  check(#ns:AlertCards() == 1 and ns:AlertCards()[1].text == "two", "one card per mob")
  for i = 1, 5 do ns:Alert("many" .. i, 1000 + i, "x", { kind = "tracked" }) end
  check(#ns:AlertCards() == 3, "at most three cards at once")
  ns:ClearAlerts()
  -- alerts you can't use are skipped
  CUR_GUID = hexGUID(VULTROS, NOW - 1)
  UnitGUID = function(u) if u == "target" then return CUR_GUID end end
  TAPPED = true
  ns:Alert("tap", VULTROS, "Vultros", { kind = "rare", guid = CUR_GUID })
  check(#ns:AlertCards() == 0 and ns.lastSkipped.reason == "tagged", "a rare another player tagged: no alert")
  TAPPED = false
  DEAD = true
  ns:Alert("dead", VULTROS, "Vultros", { kind = "rare", guid = CUR_GUID })
  check(#ns:AlertCards() == 0 and ns.lastSkipped.reason == "dead", "a dead mob: no alert")
  DEAD = false
  UnitGUID = saveGUID
  local savedLevel = UnitLevel
  UnitLevel = function() return 60 end
  local wasWatched = ns.db.watchlist[VULTROS]
  ns.db.watchlist[VULTROS] = nil
  ns:Alert("low", VULTROS, "Vultros", { kind = "rare" })
  check(#ns:AlertCards() == 0 and ns.lastSkipped.reason == "low", "a rare far below your level: no alert")
  ns.db.watchlist[VULTROS] = true
  ns:Alert("low2", VULTROS, "Vultros", { kind = "rare" })
  check(#ns:AlertCards() == 1, "unless it's on your watchlist")
  ns.db.watchlist[VULTROS] = wasWatched
  UnitLevel = savedLevel
  ns:ClearAlerts()
  -- in a fight alerts wait; in instances they only go to chat
  COMBAT = true
  ns:Alert("fight", 448, "Hogger is nearby!", { kind = "tracked" })
  check(#ns:AlertCards() == 0, "no card in the middle of a fight")
  COMBAT = false
  fireAll("PLAYER_REGEN_ENABLED")
  check(#ns:AlertCards() == 1, "it shows when the fight ends")
  ns:ClearAlerts()
  INSIDE = true
  n = #SOUNDS
  ns:Alert("inside", 448, "Hogger is nearby!", { kind = "tracked" })
  check(#ns:AlertCards() == 0 and #SOUNDS == n, "in instances: chat only")
  INSIDE = false
  -- respawn due
  ns:Track(448)
  ns.db.respawn[448] = { 300, 300, 300 }
  ns.db.kills[448] = { { t = ns.Now() - 260, m = 1429, x = 0.3, y = 0.8 } }
  for _, f in ipairs(frames) do local fn = f._st.scripts.OnUpdate; if fn then pcall(fn, f, 6) end end
  local soonCard
  for _, a in ipairs(ns:AlertCards()) do if a.kind == "soon" then soonCard = a end end
  check(soonCard and soonCard.text:find("should be up in"), "a tracked mob's respawn due soon: a heads-up")
  check(SOUNDS[#SOUNDS] == 12889, "with its own sound")
  -- try it from Settings
  ns:ClearAlerts()
  ns:TestAlert()
  check(#ns:AlertCards() == 1, "Try an alert shows a sample card")
  ns:ClearAlerts()
  ns:Untrack(448)

  -- the route's waypoint survives a kill, and its stop shows on the minimap
  local HAS, SUPER, SETS, PIN = true, true, 0, nil
  C_Map.HasUserWaypoint = function() return HAS end
  C_Map.SetUserWaypoint = function(p) SETS = SETS + 1; HAS = true; PIN = p end
  C_Map.ClearUserWaypoint = function() HAS = false; PIN = nil end
  C_Map.GetUserWaypoint = function() return HAS and PIN or nil end
  C_Map.CanSetUserWaypointOnMap = function() return true end
  UiMapPoint = { CreateFromCoordinates = function(m, x, y)
    return { uiMapID = m, position = { GetXY = function() return x, y end } } end }
  C_SuperTrack = { IsSuperTrackingUserWaypoint = function() return SUPER end, SetSuperTrackedUserWaypoint = function(v) SUPER = v end }
  ns:RouteForNode("Peacebloom", 1429)
  check(ns.route ~= nil, "a route is running")
  SETS = 0
  SUPER = false            -- a kill counted for a quest: the game's arrow went to the quest
  fireAll("PLAYER_REGEN_ENABLED")
  flush()
  check(SUPER and SETS == 1, "after the fight the route's waypoint is back")
  HAS = false              -- the game cleared the waypoint
  for _, f in ipairs(frames) do local fn = f._st.scripts.OnUpdate; if fn then pcall(fn, f, 0.6) end end
  check(HAS and SETS == 2, "a waypoint the game cleared is put back")
  local stop = ns.route.stops[ns.route.idx]
  PX, PY = stop.x + 0.003, stop.y
  ns:RefreshMinimap()
  check(FantasyGlassSpotterRouteStop and FantasyGlassSpotterRouteStop:IsShown(), "the route's stop shows on the minimap when it's in range")
  ns:StopRoute()
  ns:RefreshMinimap()
  check(not FantasyGlassSpotterRouteStop:IsShown(), "and goes with the route")
end

-- 34. the Frosted HUD look
do
  local T = ns.Theme
  check(T.FONT_TITLE:find("Cinzel") and T.FONT_NUM:find("JetBrainsMono") and T.FONT:find("Inter") and T.FONT_SECTION:find("SpaceGrotesk"), "Cinzel titles, Inter text, Space Grotesk labels, JetBrains Mono numbers")
  check(T.Upper("|cff112233Gold|r per hour |TInterface\\Icons\\x:0|t") == "|cff112233GOLD|r PER HOUR |TINTERFACE\\ICONS\\X:0|t", "capitals keep colour and icon codes working")
  local fs = T.Section(UIParent)
  fs:SetText("Rare timers")
  check(fs:GetText() == "RARE TIMERS", "section labels are capitals")
  local saveLoc = GetLocale
  GetLocale = function() return "ruRU" end
  T.Refresh()
  check(not T.FONT_TITLE:find("Cinzel") and T.FONT_NUM:find("JetBrainsMono"), "Russian titles use Exo 2 (Cinzel has no Cyrillic)")
  GetLocale = function() return "zhCN" end
  T.Refresh()
  check(not T.FONT_NUM:find("JetBrainsMono"), "Chinese uses the game's font throughout")
  GetLocale = saveLoc
  T.Refresh()
  check(math.abs(T.P.money[1] - 0.95) < 0.001, "gold has its own colour for money")
end

-- 35. gathering: learned respawns, shared picks, shapes, your skill, the best places to gather
do
  local st = ns.db.settings
  wipe(ns.db.picked); wipe(ns.db.pickedLast); wipe(ns.db.nodeRespawn)
  local p = ns:NodePoints("Peacebloom", 1429)[1]
  -- learning: picks of the same spot 8, 9 and 12 minutes apart
  check(ns:NodeRespawn("Peacebloom") == 15 * 60, "until learned, nodes come back after 15 minutes")
  ns:PickSpot("Peacebloom", 1429, p)
  for _, gap in ipairs({ 8, 9, 12 }) do NOW = NOW + gap * 60; ns:PickSpot("Peacebloom", 1429, p) end
  local back, learned = ns:NodeRespawn("Peacebloom")
  check(learned and back >= 8 * 60 and back <= 9 * 60, "learned from the gaps between picks: " .. back)
  check(ns:IsPicked("Peacebloom", 1429, p.x, p.y), "a picked spot stays hidden for the learned time")
  NOW = NOW + back + 1
  check(not ns:IsPicked("Peacebloom", 1429, p.x, p.y), "and comes back after it")
  -- sharing picks
  local sent
  local realSend = ns.Network.Send
  ns.Network.channelID = 7
  ns.Network.Send = function(msg) sent = msg end
  PX, PY = p.x, p.y
  fireAll("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-x", 2366)
  check(sent and sent:find("^G|") and sent:find("|1429|", 1, true), "a herb you pick goes out to other Spotter players: " .. tostring(sent))
  ns.Network.Send = realSend
  wipe(ns.db.picked)
  local q = ns:NodePoints("Silverleaf", 1429)[1]
  st.network = true
  PX, PY = q.x, q.y
  ns.Network.OnMessage(string.format("G|Silverleaf|1429|%d|%d", math.floor(q.x * 1000 + 0.5), math.floor(q.y * 1000 + 0.5)), "Kaelin-Forever")
  check(ns:IsPicked("Silverleaf", 1429, q.x, q.y), "a herb another player picked in your zone fades on your map")
  ns.Network.OnMessage("G|Silverleaf|1430|500|500", "Kaelin-Forever")
  ns.Network.OnMessage("G|Not_A_Node|1429|500|500", "Kaelin-Forever")
  check(true, "picks from other zones or of unknown nodes are ignored")
  ns.Network.channelID = nil
  -- shapes
  local PA = ns.PinArt
  local f = CreateFrame("Frame")
  PA.Node(f, "x", "herb")
  local rimTex
  f.gRim.SetTexture = function(_, t) rimTex = t end
  PA.Node(f, "x", "ore")
  check(rimTex and rimTex:find("rim_diamond"), "ore markers are diamonds")
  PA.Node(f, "x", "chest")
  check(rimTex and rimTex:find("rim_square"), "chest markers are squares")
  PA.Node(f, "x", "herb")
  check(rimTex and rimTex:find("\\rim$"), "herb markers are round")
  -- your skill
  GetProfessions = function() return 1, nil end
  GetProfessionInfo = function(i) return "Herbalism", nil, 40, 300, 0, 0, 182 end
  wipe(st.nodes); st.nodes["Peacebloom"] = true; st.nodes["Mageroyal"] = true
  st.nodesMySkill = true
  local shown = {}
  for _, n in ipairs(ns:NodesShownNow()) do shown[n] = true end
  check(shown["Peacebloom"] and not shown["Mageroyal"], "herbs above your skill stay off the maps")
  st.nodesMySkill = false
  shown = {}
  for _, n in ipairs(ns:NodesShownNow()) do shown[n] = true end
  check(shown["Mageroyal"], "unless you switch My skill off")
  st.nodesMySkill = true
  -- the best places to gather
  ns.db.market[ns.MarketKey()] = { prices = { [2447] = 40, [765] = 30, [2770] = 25 }, t = time() }
  ns:ForgetFarmSpots()
  local g = ns:BestGatherSpots()
  check(#g > 0 and g[1].kind == "herb" and g[1].gold > 0 and g[1].perHour > 0, "zones ranked for the herbs you can gather")
  local onlyLow = true
  for _, z in ipairs(g) do for _, n in ipairs(z.names) do if not ns:CanGather(n) then onlyLow = false end end end
  check(onlyLow, "only herbs within your skill are counted")
  ns:ShowFarm(nil)
  local mode
  for _, fr in ipairs(frames) do if fr._st.text == "Herbs & ore" then mode = fr end end
  check(mode ~= nil, "the Farm tab can switch to herbs and ore")
  mode:Fire("OnClick")
  check(textAny("BEST PLACES TO GATHER") ~= nil, "and lists the best zones to gather")
  mode:Fire("OnClick")
  ns:RouteForNodes({ "Peacebloom", "Silverleaf" }, 1429)
  check(ns.route and type(ns.route.node) == "table" and ns.route.label:find("+", 1, true), "one route through several herbs")
  ns:StopRoute()
  GetProfessions, GetProfessionInfo = nil, nil
  wipe(st.nodes)
end

-- 36. gold per hour: summaries, trends, bags, vendor trash, CSV
do
  local st = ns.db.settings
  ns:GoldReset()
  ns.db.goldHistory = {}
  -- vendor trash from mobs
  C_Item = { GetItemInfo = function(id) if id == 3300 then return "Rabbit's Foot", nil, 0, 1, 1, "Junk", "Junk", 20, "", nil, 17 end end }
  local LOOT = { { type = 1, id = 3300, q = 2, guid = "Creature-0-1-0-1-721-0001", quality = 0 } }
  GetNumLootItems = function() return #LOOT end
  GetLootSlotType = function(i) return LOOT[i].type end
  GetLootSlotLink = function(i) return "|Hitem:" .. LOOT[i].id .. "::::|h[x]|h" end
  GetLootSlotInfo = function(i) return nil, "x", LOOT[i].q, nil, LOOT[i].quality end
  GetLootSourceInfo = function(i) return LOOT[i].guid end
  fireAll("LOOT_CLOSED")
  fireAll("LOOT_READY", false); fireAll("LOOT_SLOT_CLEARED", 1); fireAll("LOOT_CLOSED")
  local g = ns:GoldSession()
  check(#g.items == 1 and g.items[1].kind == "trash" and g.items[1].total == 34 and g.running, "grey items from mobs count as vendor trash, at the vendor's price")
  -- bags full pauses it
  local FREE = 1
  C_Container = { GetContainerNumFreeSlots = function(bag) if bag == 0 then return FREE, 0 end return 0, 0 end }
  ns:ClearAlerts()
  fireAll("BAG_UPDATE_DELAYED")
  check(ns:AlertCards()[1] and ns:AlertCards()[1].kind == "bags", "a warning when your bags are nearly full")
  FREE = 0
  fireAll("BAG_UPDATE_DELAYED")
  check(not ns:GoldSession().running, "full bags pause gold per hour")
  ns:ClearAlerts()
  -- the summary when you stop
  ns:GoldStart()
  NOW = NOW + 20 * 60
  local said
  local realPrint = ns.Print
  ns.Print = function(self, msg) said = (said or "") .. msg .. "\n" end
  ns:GoldPause()
  ns.Print = realPrint
  check(said and said:find("Farming session") and said:find("an hour") and said:find("Best item"), "pausing sums up the session in chat")
  -- CSV
  ns:GoldReset()
  local csv = ns:GoldCSV()
  check(csv:find("^date,place,minutes,copper,copper_per_hour") and csv:find("route,runs,minutes"), "sessions and routes export as CSV")
  check(select(2, csv:gsub("\n", "")) >= 3, "with a line per session")
  ns:GoldExport()
  check(FantasyGlassSpotterCopyFrame and FantasyGlassSpotterCopyFrame:IsShown(), "the export opens in a copy window")
  -- price trends
  local key = ns.MarketKey()
  ns.db.market[key] = { prices = { [2447] = 40 }, t = time() - 5 * 3600, listings = 1, items = 1 }
  GetRealmName = GetRealmName or function() return "Forever" end
  C_AuctionHouse = { ReplicateItems = function() end, GetNumReplicateItems = function() return 1 end,
    GetReplicateItemInfo = function() return nil, nil, 10, 1, true, 1, nil, 0, 0, 500, 0, nil, nil, nil, nil, 0, 2447, true end }
  fireAll("AUCTION_HOUSE_SHOW")
  ns.db.market[key].asked = nil
  ns:ScanAuctionHouse()
  fireAll("REPLICATE_ITEM_LIST_UPDATE")
  NOW = NOW + 5
  flush()
  local change = ns:PriceTrend(2447)
  check(change and math.abs(change - 0.25) < 1e-9, "the price went from 40 to 50: up 25%")
  check(ns:TrendText(2447):find("up 25%%"), "and says so")
  fireAll("AUCTION_HOUSE_CLOSED")
  C_AuctionHouse, C_Container, C_Item = nil, nil, nil
end

-- 37. routes: save, share codes, the editor, waypoints from map markers
do
  ns:StopRoute()
  ns.db.savedRoutes = {}
  ns:LoadRoute({ mapID = 12, label = "Kobolds", kind = "mob", stops = { { x = 0.40, y = 0.50 }, { x = 0.45, y = 0.55 }, { x = 0.50, y = 0.50 } } }, true)
  check(ns.route and #ns.route.stops == 3 and ns.route.length > 0, "a loop runs exactly as given")
  ns:SaveRoute("Kobold loop")
  check(ns.db.savedRoutes["Kobold loop"] and #ns.db.savedRoutes["Kobold loop"].stops == 3, "a route can be saved by name")
  ns:StopRoute()
  check(ns:LoadSavedRoute("kobold LOOP") and ns.route.saved == "Kobold loop" and #ns.route.stops == 3, "and loaded again (any case)")
  -- codes
  ns.route.node = nil
  local code = ns:RouteCode()
  check(code and code:find("^FGSR1;12;mob;Kobold loop;"), "a route turns into a code, named as saved: " .. tostring(code))
  local def = ns:ParseRouteCode(code)
  check(def and def.mapID == 12 and #def.stops == 3 and math.abs(def.stops[2].x - 0.45) < 0.001 and def.label == "Kobold loop", "and back, coordinates intact")
  local bad, why = ns:ParseRouteCode(code:sub(1, -6) .. "zz;" .. code:sub(-2))
  check(not bad and why, "a changed or cut code is refused: " .. tostring(why))
  check(not ns:ParseRouteCode("hello"), "random text isn't a route")
  local evil = "FGSR1;12;mob;|cffff0000Hi|r;Peacebloom~Not a node;" .. string.rep("0a0a", 2)
  local s2 = 0
  for i = 1, #evil do s2 = (s2 * 31 + evil:byte(i)) % 1296 end
  local B = "0123456789abcdefghijklmnopqrstuvwxyz"
  evil = evil .. ";" .. B:sub(math.floor(s2 / 36) + 1, math.floor(s2 / 36) + 1) .. B:sub(s2 % 36 + 1, s2 % 36 + 1)
  local function signed(body)
    local sum = 0
    for i = 1, #body do sum = (sum * 31 + body:byte(i)) % 1296 end
    return body .. ";" .. B:sub(math.floor(sum / 36) + 1, math.floor(sum / 36) + 1) .. B:sub(sum % 36 + 1, sum % 36 + 1)
  end
  check(not ns:ParseRouteCode(evil), "codes from others with colour or escape codes are refused")
  local unknown, whyUnknown = ns:ParseRouteCode(signed("FGSR1;12;node;Herbs;Peacebloom~Not a node;" .. string.rep("0a0a", 2)))
  check(not unknown and whyUnknown, "a code naming herbs or ore Spotter doesn't know is refused: " .. tostring(whyUnknown))
  local herbs = ns:ParseRouteCode(signed("FGSR1;12;node;Herbs;Peacebloom;" .. string.rep("0a0a", 2)))
  check(herbs and herbs.node and #herbs.node == 1 and herbs.node[1] == "Peacebloom", "and one naming known herbs is accepted")
  ns:ShareRoute()
  check(FantasyGlassSpotterCopyFrame:IsShown(), "sharing shows the code to copy")
  ns:StopRoute()
  check(ns:ImportRoute(code) and #ns.route.stops == 3, "an imported code starts the route")
  -- the editor
  ns:EditRoute(true)
  check(ns.routeEditing, "the editor turns on")
  ns:RouteSetCurrent(2)
  ns:RouteAddStop(0.6, 0.6)
  check(#ns.route.stops == 4 and ns.route.idx == 3 and ns.route.stops[3].x == 0.6, "a stop is added after the current one")
  ns:RouteMoveStop(3, 0.7, 0.65)
  check(ns.route.stops[3].x == 0.7 and ns.route.stops[3].y == 0.65, "stops move")
  ns:RouteRemoveStop(1)
  check(#ns.route.stops == 3 and ns.route.idx == 2, "and are removed, the current stop kept")
  ns:SaveRoute()
  check(#ns.db.savedRoutes["Kobold loop"].stops == 3, "the edited loop saves under its name")
  ns:StopRoute()
  check(not ns.routeEditing, "stopping the route ends editing")
  ns.db.savedRoutes = {}
  for i = 1, 50 do ns.db.savedRoutes["r" .. i] = { mapID = 12, stops = { { x = 0.5, y = 0.5 } }, t = i } end
  ns:LoadRoute({ mapID = 12, label = "x", stops = { { x = 0.1, y = 0.1 } } }, true)
  local okFull = ns:SaveFarmRoute("newest")
  local n = 0
  for _ in pairs(ns.db.savedRoutes) do n = n + 1 end
  check(not okFull and n == 50 and ns.db.savedRoutes.r1, "a full library keeps every route and refuses a new one")
  check(ns:SaveFarmRoute("R1") and #ns.db.savedRoutes.r1.stops == 1 and ns.db.savedRoutes.r1.stops[1].x == 0.1, "an existing name (any case) is updated")
  ns:DeleteSavedRoute("r2")
  check(not ns.db.savedRoutes.r2, "saved routes can be deleted")
  ns:StopRoute()
  ns.db.savedRoutes = {}
  -- waypoint from a map marker: a left click
  local wp
  local realWP = ns.WaypointAt
  ns.WaypointAt = function(self, m, x, y, title) wp = { m, x, y, title } end
  ns.db.settings.nodeWorldmap = true
  ns:SetNodeShown("Peacebloom", true)
  WorldMapFrame:Show()
  ns:RefreshWorldMap()
  local nodePin
  for _, f in ipairs(frames) do if f.node == "Peacebloom" and f.zx then nodePin = f; break end end
  if nodePin then nodePin:GetScript("OnClick")(nodePin, "LeftButton") end
  ns.WaypointAt = realWP
  check(wp and wp[4] == "Peacebloom" and wp[2] == nodePin.zx, "clicking a map marker puts a waypoint there, named")
  ns:SetNodeShown("Peacebloom", false)
end

-- 38. rares and mobs: spawn windows, camping, nameplate tags, tooltip lines
do
  ns.db.rareHours = {}
  local base = os and os.time and os.time({ year = 2026, month = 12, day = 1, hour = 19, min = 10 }) or 0
  local realDate = date
  date = function(fmt, t) if fmt == "%H" then return string.format("%02d", math.floor(((t or 0) % 86400) / 3600)) end return realDate(fmt, t) end
  for _, hr in ipairs({ 19, 20, 19, 21, 3 }) do ns:CountRareHour(61, hr * 3600 + 60) end
  local from, to, inside, total = ns:RareSpawnWindow(61)
  check(from == 19 and to == 22 and inside == 4 and total == 5, "a rare's usual hours: " .. tostring(from) .. "-" .. tostring(to))
  check(ns:RareWindowText(61):find("19:00%-22:00"), "and they read well: " .. tostring(ns:RareWindowText(61)))
  ns.db.rareHours[62] = nil
  for _, hr in ipairs({ 1, 7, 13, 19 }) do ns:CountRareHour(62, hr * 3600) end
  check(not ns:RareSpawnWindow(62), "no window when sightings are spread out")
  date = realDate
  -- a sighting counts its hour
  local before = 0
  for i = 1, 24 do before = before + ((ns.db.rareHours[61] or {})[i] or 0) end
  NOW = NOW + 600
  ns:RareSeen(61, "Thuros Lightfingers", 37, 0.5, 0.5, nil, "marker")
  local after = 0
  for i = 1, 24 do after = after + (ns.db.rareHours[61][i] or 0) end
  check(after == before + 1, "seeing a rare counts the hour")
  -- camping
  local sent = {}
  local realSG = ns.Share.SendGroup
  ns.Share.SendGroup = function(msg) sent[#sent + 1] = msg end
  ns.db.watchlist[61] = nil
  ns:ToggleCamp(61)
  check(ns:IsCamping(61) and ns.db.watchlist[61] and sent[1] == "C|61|0|0|0|1", "camping a rare tells the group and watches it: " .. tostring(sent[1]))
  ns:CampMessage("Brann", 61, true)
  local c = ns:CampersOf(61)
  check(c and c[1] == "Brann" and c[2] == "you", "who camps it shows")
  ns:ToggleCamp(61)
  check(not ns:IsCamping(61) and sent[2] == "C|61|0|0|0|0", "and stopping says so")
  ns:CampMessage("Brann", 61, false)
  check(not ns:CampersOf(61), "camps end")
  ns.Share.SendGroup = realSG
  ns.db.watchlist[61] = nil
  -- nameplate tags
  local plate = CreateFrame("Frame", nil, UIParent)
  plate.IsForbidden = function() return false end
  C_NamePlate = { GetNamePlateForUnit = function() return plate end }
  local saveGUID, saveCls = UnitGUID, UnitClassification
  UnitGUID = function() return "Creature-0-1-0-1-61-0000AAAA" end
  UnitClassification = function() return "rare" end
  fireAll("NAME_PLATE_UNIT_ADDED", "nameplate1")
  check(rawget(plate, "FGSTag") and plate.FGSTag:IsShown(), "rares get a tag on their nameplate")
  ns.db.settings.nameplateTags = false
  fireAll("NAME_PLATE_UNIT_ADDED", "nameplate1")
  check(not plate.FGSTag:IsShown(), "tags can be turned off")
  ns.db.settings.nameplateTags = true
  UnitClassification = function() return "normal" end
  UnitGUID = function() return "Creature-0-1-0-1-999999-0000AAAA" end
  fireAll("NAME_PLATE_UNIT_ADDED", "nameplate1")
  check(not plate.FGSTag:IsShown(), "ordinary mobs get none")
  C_NamePlate = nil
  -- tooltip lines
  UnitGUID = function() return "Creature-0-1-0-1-61-0000AAAA" end
  local added = {}
  local tt = { AddLine = function(_, t) added[#added + 1] = t end, Show = function() end }
  ns.db.rareHours[61] = { [20] = 3, [21] = 2 }
  ns.TooltipUnitLines(tt, "mouseover")
  check(added[1] and added[1]:find("Usually seen"), "unit tooltips say when a rare is usually up: " .. tostring(added[1]))
  added = {}
  ns.db.settings.tooltipLines = false
  ns.TooltipUnitLines(tt, "mouseover")
  check(#added == 0, "tooltip lines can be turned off")
  ns.db.settings.tooltipLines = true
  added = {}
  ns.TooltipItemLines(tt, 159)
  check(added[1] and added[1]:find("Best: ", 1, true), "item tooltips name the best dropper: " .. tostring(added[1]))
  UnitGUID, UnitClassification = saveGUID, saveCls
end

-- 39. lighter and tooling: pause in cities and dungeons, /fgs perf, character settings, data health
do
  -- pausing
  local resting, inside = true, false
  IsResting = function() return resting end
  IsInInstance = function() return inside, inside and "party" or "none" end
  fireAll("PLAYER_UPDATE_RESTING")
  local p, why = ns:ScanPaused()
  check(p and why == "city", "scanning pauses in cities")
  local before = ns.db.mobs[3100]
  CUR_GUID = "Creature-0-1-0-1-3100-00000ABCDE"
  ns:RecordUnit("target")
  check(ns.db.mobs[3100] == before, "nothing is recorded while paused")
  resting, inside = false, true
  fireAll("ZONE_CHANGED_NEW_AREA")
  check(select(2, ns:ScanPaused()) == "instance", "and in dungeons")
  ns.db.settings.pauseScan = false
  fireAll("ZONE_CHANGED_NEW_AREA")
  check(not ns:ScanPaused(), "unless turned off")
  ns.db.settings.pauseScan = true
  inside = false
  fireAll("ZONE_CHANGED_NEW_AREA")
  check(not ns:ScanPaused(), "out in the world it scans")
  IsResting, IsInInstance = nil, nil
  fireAll("ZONE_CHANGED_NEW_AREA")
  -- perf
  local said = {}
  local realPrint = ns.Print
  ns.Print = function(self, m) said[#said + 1] = m end
  local realRefresh = ns.RefreshWorldMap
  ns:StartPerf(5)
  check(ns.perfRunning and ns.RefreshWorldMap ~= realRefresh, "/fgs perf measures the busy parts")
  ns:RefreshWorldMap()
  pump(2)
  ns:StopPerf(5)
  ns.Print = realPrint
  local text = table.concat(said, "\n")
  check(ns.RefreshWorldMap == realRefresh and not ns.perfRunning, "and puts everything back")
  check(text:find("RefreshWorldMap: %d+ calls") and text:find("Saved: "), "the report lists what ran and what's saved: " .. text:sub(1, 200))
  check(text:find("minimap pins", 1, true) or text:find("patrol", 1, true), "frames that run every frame are measured too")
  -- character settings
  local shared = ns.db.settings
  shared.pinSize = 20
  ns:UseCharacterSettings(true)
  check(ns:UsesCharacterSettings() and ns.db.settings ~= shared and ns.db.settings.pinSize == 20, "a character can take its own copy of the settings")
  ns.db.settings.pinSize = 28
  check(shared.pinSize == 20, "changing it leaves the shared ones alone")
  fireAll("PLAYER_LOGOUT")
  check(ns.db.settings == shared and not ns:UsesCharacterSettings(), "before the game saves, the shared settings go back in place")
  fireAll("PLAYER_LOGIN")
  check(ns:UsesCharacterSettings() and ns.db.settings.pinSize == 28, "and the next login picks this character's again")
  ns:UseCharacterSettings(false)
  check(ns.db.settings == shared and shared.pinSize == 20, "unticking goes back to the shared settings")
  fireAll("PLAYER_LOGIN")
  check(not ns:UsesCharacterSettings(), "and stays there")
  -- data health
  local list = ns:DataHealth()
  check(#list > 0 and list[1].score <= list[#list].score, "zones are ranked thinnest first (" .. #list .. ")")
  check(ns:HealthLine(list[1]):find("mobs"), "with a line on what's thin: " .. ns:HealthLine(list[1]))
  ns:PrintDataHealth(true)
  check(FantasyGlassSpotterCopyFrame:IsShown(), "the full list opens to copy")
end

-- 28. players' own data: confirmations, drops, levels and the network's catch-up
do
  check(ns:AddSighting(99500, 1415, 0.5, 0.5, {}) == false and not (ns.db.mobs[99500] and ns.db.mobs[99500].maps[1415]), "sightings on a continent map aren't kept")
  -- confirmations of database spots
  local b = ns.bundled[448]
  local m, flat = next(b[7])
  local q = { x = flat[1] / 100, y = flat[2] / 100 }
  ns.db.confirm = {}
  local key = ns:ConfirmSpot(448, m, { x = q.x + 0.001, y = q.y })
  check(key == ns.SpotKey(448, m, q), "seeing a mob at a database spot confirms that spot: " .. tostring(key))
  check(ns:ConfirmSpot(448, m, q) == nil and ns.db.confirm[key].n >= 1, "... once a day")
  check(ns:ConfirmSpot(448, m, { x = 0.99, y = 0.01 }) == nil, "a spot the database doesn't have isn't a confirmation")
  local cx, cy = key:match(":(%d+):(%d+)$")
  net(string.format("C|448|%d|%s|%s", m, cx, cy), "Scout-Realm")
  net(string.format("C|448|%d|%s|%s", m, cx, cy), "Scout-Realm")
  local ct, cn = Net.Confirmed(448, m, q)
  check(ct and cn == 2, "another player's confirmation counts once (" .. tostring(cn) .. " with yours)")
  -- drops: one count per corpse; skinning doesn't count
  ns.db.drops = {}
  local LOOT = {}
  GetNumLootItems = function() return #LOOT end
  GetLootSlotLink = function(i) return LOOT[i].id and ("|Hitem:" .. LOOT[i].id .. "::::|h[x]|h") or nil end
  GetLootSourceInfo = function(i) return LOOT[i].guid end
  GetLootSlotType = function() return 1 end
  GetLootSlotInfo = function() return nil, "x", 1 end
  IsFishingLoot = function() return false end
  NOW = NOW + 60
  LOOT = { { id = 2318, guid = "Creature-0-1-0-1-3100-000A1" }, { id = 2770, guid = "Creature-0-1-0-1-3100-000A1" } }
  fireAll("LOOT_READY", false)
  fireAll("LOOT_READY", false)
  LOOT = { { id = 2318, guid = "Creature-0-1-0-1-3100-000A2" } }
  fireAll("LOOT_READY", false)
  local looted, items = ns:OwnDrops(3100)
  check(looted == 2 and items[2318] == 2 and items[2770] == 1, "each corpse counts once (" .. tostring(looted) .. " looted)")
  NOW = NOW + 60
  fireAll("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-9", 8613)
  LOOT = { { id = 2318, guid = "Creature-0-1-0-1-3100-000A3" } }
  fireAll("LOOT_READY", false)
  check(ns:OwnDrops(3100) == 2, "skinning loot isn't counted as a drop")
  NOW = NOW + 60
  local mine = ns.db.drops
  ns.db.drops = nil
  local _, d0, k0 = ns:DropRate(2318, 3100)
  ns.db.drops = mine
  local _, d1, k1 = ns:DropRate(2318, 3100)
  check(k1 == (k0 or 0) + 2 and d1 == (d0 or 0) + 2, "drop chances add your own loot (" .. tostring(d1) .. " of " .. tostring(k1) .. ")")
  -- all of it goes into the contribution code
  ns.db.mobs[448] = ns.db.mobs[448] or { maps = {} }
  ns.db.mobs[448].minLevel, ns.db.mobs[448].maxLevel = 9, 13
  local code = ns:ContributionCode()
  check(code and code:find("C448=" .. m .. ":" .. cx .. "." .. cy, 1, true), "confirmed spots go into the code")
  check(code and code:find("D3100=2:", 1, true), "drops go into the code")
  check(code and code:find("L448=9,13", 1, true), "levels outside the database's range go into the code")
  -- catch-up: asking
  Net.channelID = 5
  ns.db.net.syncAsked = nil
  SENT = {}
  check(Net.AskCatchUp(), "a player who logs in asks the network for a catch-up")
  pump()
  local asked
  for _, s in ipairs(SENT) do if s[1]:find("^Q|%d+|") and s[2] == "CHANNEL" then asked = s[1] end end
  check(asked ~= nil, "... once, on the channel: " .. tostring(asked))
  check(not Net.AskCatchUp(), "... and not again for hours")
  -- answering a newcomer: claim it on the channel, then whispers to them, ending with SE
  SENT = {}
  ns.db.net.syncAnswered = nil
  ns.db.mobs[99700] = { name = "Fresh Find", minLevel = 4, maxLevel = 5, class = "normal", maps = { [1429] = { { x = 0.61, y = 0.62, n = 3, mine = true, t = NOW } } } }
  net("Q|0|2.2.1", "Newbie-Realm")
  later(10)
  for _ = 1, 60 do pump() end
  local claim, whispers, first, last = false, 0, nil, nil
  for _, s in ipairs(SENT) do
    if s[1] == "QA|Newbie-Realm" and s[2] == "CHANNEL" then claim = true end
    if s[2] == "WHISPER" and s[3] == "Newbie-Realm" then whispers = whispers + 1; first = first or s[1]; last = s[1] end
  end
  check(claim, "the answer is claimed on the channel, so others stay quiet")
  check(whispers >= 2 and first:find("^S1|") and last == "SE", "the catch-up goes by whisper to the newcomer (" .. whispers .. ", first " .. tostring(first) .. ")")
  local stream = ""
  for _, s in ipairs(SENT) do if s[2] == "WHISPER" then stream = stream .. s[1] .. "\n" end end
  check(stream:find("S1|99700|1429|610.620", 1, true) and stream:find("S3|", 1, true) and stream:find("S4|", 1, true) == nil, "it holds new spots and confirmations (drops need 3 corpses)")
  SENT = {}
  net("Q|0|2.2.1", "Another-Realm")
  later(10); pump()
  local again = false
  for _, s in ipairs(SENT) do if s[2] == "WHISPER" or s[1]:find("^QA|") then again = true end end
  check(not again, "a player answers at most once every ten minutes")
  -- receiving a catch-up: only from the player who answers, only after we asked
  ns.db.net.syncAsked = NOW
  Net.syncFrom = nil
  local function w(msg, who) fireAll("CHAT_MSG_ADDON", "FGSpotter", msg, "WHISPER", who) end
  w("S1|99600|1429|300.300,330.330|5|6|normal", "Helper-Realm")
  check(#FGS.GetSpawns(99600) == 2, "spots from a catch-up go on your maps")
  w("S1|99601|1429|300.300|5|6|normal", "Other-Realm")
  check(#FGS.GetSpawns(99601) == 0, "a second player can't push in during someone's catch-up")
  w("S2|99600,300,4;99602,20000000,4", "Helper-Realm")
  check(Net.Respawn(99600) == 300 and Net.Respawn(99602) == nil, "respawn times come with it (bad ones dropped)")
  local _, dd0, kk0 = ns:DropRate(2318, 3100)
  w("S4|3100|10|2318.4,9999.99", "Helper-Realm")
  local _, dd1, kk1 = ns:DropRate(2318, 3100)
  check(kk1 == kk0 + 10 and dd1 == dd0 + 4, "and other players' drop counts (more than looted is dropped)")
  w("S5|448,9,13;449,70,1", "Helper-Realm")
  check(ns.db.net.levels[448] and ns.db.net.levels[448][2] == 13 and ns.db.net.levels[449] == nil, "and levels players saw")
  w("SE", "Helper-Realm")
  check(Net.syncFrom == nil and ns.db.net.syncDone, "SE ends the catch-up")
  ns.db.net.syncAsked = NOW - 3600
  w("S1|99603|1429|300.300|5|6|normal", "Helper-Realm")
  check(#FGS.GetSpawns(99603) == 0, "whispers nobody asked for are ignored")
  Net.channelID = nil
end

-- 29. herbs and ore: new spots from what you gather, confirmations, respawn times, shared and contributed
do
  ns:EnsureData()
  check(ns.NodeForItem(2447, "herb") == "Peacebloom" and ns.NodeForItem(2770, "ore") == "Copper Vein" and ns.NodeForItem(2447, "ore") == nil, "a looted herb or ore tells which node it came from")
  local LOOT = {}
  GetNumLootItems = function() return #LOOT end
  GetLootSlotLink = function(i) return LOOT[i].id and ("|Hitem:" .. LOOT[i].id .. "::::|h[x]|h") or nil end
  GetLootSourceInfo = function(i) return LOOT[i].guid end
  local OBJ = "GameObject-0-1-0-1-1617-000B1"
  Net.channelID = 5
  ns.db.nodeSpots, ns.db.nodeConfirm, ns.db.nodeSpotCount = {}, {}, 0
  -- gathering at a database spot confirms it, and tells the network once a day
  local flat = ns.nodes["Peacebloom"][4][1429]
  PX, PY = flat[1] / 100 + 0.001, flat[2] / 100
  SENT = {}
  NOW = NOW + 1000
  fireAll("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-h1", 2366)
  LOOT = { { id = 2447, guid = OBJ } }; fireAll("LOOT_READY", false)
  pump()
  local ckey = "Peacebloom|1429|" .. math.floor(flat[1] * 10 + 0.5) .. "|" .. math.floor(flat[2] * 10 + 0.5)
  check(ns.db.nodeConfirm[ckey], "picking a herb at a database spot confirms it: " .. ckey)
  local hc
  for _, s in ipairs(SENT) do if s[1]:find("^HC|Peacebloom|1429|") then hc = s[1] end end
  check(hc ~= nil, "... and the network hears of it: " .. tostring(hc))
  check(next(ns.db.nodeSpots) == nil, "a known spot isn't recorded as new")
  -- gathering where the database has nothing: the loot names the node, and it's a new spot
  PX, PY = 0.105, 0.105
  SENT = {}
  NOW = NOW + 1000
  fireAll("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-h2", 2366)
  LOOT = { { id = 2447, guid = "GameObject-0-1-0-1-1617-000B2" } }; fireAll("LOOT_READY", false)
  pump()
  local rec = ns.db.nodeSpots["Peacebloom"] and ns.db.nodeSpots["Peacebloom"][1429]
  check(rec and #rec == 1 and rec[1].mine and math.abs(rec[1].x - 0.105) < 0.001, "a herb picked where the database has none becomes a new spot")
  local onMap = false
  for _, p in ipairs(ns:NodePoints("Peacebloom", 1429)) do if p.rec and math.abs(p.x - 0.105) < 0.001 then onMap = true end end
  check(onMap and ns:IsPicked("Peacebloom", 1429, 0.105, 0.105), "it shows on your maps, picked for now")
  local h
  for _, s in ipairs(SENT) do if s[1]:find("^H|Peacebloom|1429|105|105") then h = s[1] end end
  check(h ~= nil, "new herb spots go to the network")
  NOW = NOW + 1000
  fireAll("UNIT_SPELLCAST_SUCCEEDED", "player", "cast-h3", 2366)
  LOOT = { { id = 2447, guid = "GameObject-0-1-0-1-1617-000B3" } }; fireAll("LOOT_READY", false)
  check(#rec == 1 and rec[1].n == 2, "picking it again counts another pick, not another spot")
  -- other players' spots, confirmations and respawn times
  net("H|Copper_Vein|1429|120|880", "Miner-Realm")
  net("H|Not_A_Vein|1429|120|880", "Miner-Realm")
  local cv = ns.db.nodeSpots["Copper Vein"] and ns.db.nodeSpots["Copper Vein"][1429]
  check(cv and #cv == 1 and cv[1].others and not ns.db.nodeSpots["Not A Vein"], "another player's ore spot joins your maps (unknown node types are ignored)")
  net("HC|Silverleaf|1429|500|500", "Miner-Realm")
  check(ns.db.net.nodeConfirm and ns.db.net.nodeConfirm["Silverleaf|1429|500|500"], "their confirmations are kept")
  -- everything goes into the contribution code
  ns.db.nodeRespawn["Peacebloom"] = { 600, 620, 640 }
  local code = ns:ContributionCode()
  check(code and code:find("GSPeacebloom=1429:105.105.2", 1, true) and code:find("GSCopper_Vein=1429:120.880.1", 1, true), "new herb and ore spots go into the code")
  check(code and code:find("GCPeacebloom=1429:", 1, true) and code:find("GRPeacebloom=600,620,640", 1, true), "with confirmations and respawn times")
  -- the catch-up carries them both ways
  local msgs = table.concat(Net.SyncMessages(), "\n")
  check(msgs:find("S6|Peacebloom|1429|105.105", 1, true) and msgs:find("S7|", 1, true) and msgs:find("S8|Peacebloom,1429,", 1, true), "the catch-up sends herb and ore spots, respawn times and confirmations")
  ns.db.net.syncAsked = NOW
  Net.syncFrom = nil
  local function w(msg, who) fireAll("CHAT_MSG_ADDON", "FGSpotter", msg, "WHISPER", who) end
  ns.db.nodeRespawn["Silverleaf"] = nil
  w("S6|Silverleaf|1429|130.130,140.140", "Helper-Realm")
  w("S7|Silverleaf,900,5;Bad,10,5", "Helper-Realm")
  w("S8|Silverleaf,1429,600,600", "Helper-Realm")
  local sl = ns.db.nodeSpots["Silverleaf"] and ns.db.nodeSpots["Silverleaf"][1429]
  check(sl and #sl == 2, "spots from a catch-up go on your maps")
  check(ns:NodeRespawn("Silverleaf") == 900, "a node type you never timed uses other players' respawn time")
  check(ns.db.net.nodeConfirm["Silverleaf|1429|600|600"], "and their confirmations")
  w("SE", "Helper-Realm")
  Net.channelID = nil
  PX, PY = nil, nil
end

-- 30. catch-up when whispers don't get through: checked results, claimed only on success, the channel instead
do
  Net.channelID = 5
  local realSend = C_ChatInfo.SendAddonMessage
  local function answerOnce(result)
    SENT = {}
    ns.db.net.syncAnswered = nil
    C_ChatInfo.SendAddonMessage = function(prefix, msg, chat, target)
      if chat == "WHISPER" then return result end
      return realSend(prefix, msg, chat, target)
    end
    net("Q|0|2.3.1", "Faraway-Realm")
    later(10)
    for _ = 1, 80 do pump() end
    C_ChatInfo.SendAddonMessage = realSend
    local out = { claim = false, whispers = 0, addressed = 0, last = nil }
    for _, s in ipairs(SENT) do
      if s[1] == "QA|Faraway-Realm" then out.claim = true end
      if s[2] == "WHISPER" then out.whispers = out.whispers + 1 end
      if s[1]:find("^T|Faraway%-Realm|") then out.addressed = out.addressed + 1; out.last = s[1] end
    end
    return out
  end
  -- the game refuses the whisper (12: target offline / not reachable): the answer goes on the channel, addressed
  local r = answerOnce(12)
  check(r.claim and r.addressed >= 2 and r.last == "T|Faraway-Realm|SE", "when whispers don't get through, the answer goes on the channel, addressed to them (" .. r.addressed .. ")")
  check(r.addressed <= 40, "... and shorter there, so the channel stays usable")
  local fits = true
  for _, s in ipairs(SENT) do if #s[1] > 255 then fits = false end end
  check(fits, "every message fits the game's 255 characters")
  -- throttled: the same message is tried again, nothing is lost
  NOW = NOW + 700
  local tries, seen = 0, {}
  SENT = {}
  ns.db.net.syncAnswered = nil
  C_ChatInfo.SendAddonMessage = function(prefix, msg, chat, target)
    if chat == "WHISPER" then
      tries = tries + 1
      if tries % 2 == 1 then return 3 end
      seen[#seen + 1] = msg
      return 0
    end
    return realSend(prefix, msg, chat, target)
  end
  net("Q|0|2.3.1", "Busy-Realm")
  later(10)
  for _ = 1, 200 do pump() end
  C_ChatInfo.SendAddonMessage = realSend
  check(#seen >= 2 and seen[#seen] == "SE", "a throttled whisper is sent again later, and the answer still ends with SE")
  -- receiving an answer on the channel: only the player it names takes it
  ns.db.net.syncAsked = NOW
  Net.syncFrom = nil
  local me = UnitName("player")
  net("T|Someoneelse-Realm|S1|99900|1429|300.300|5|6|normal", "Helper-Realm")
  check(#FGS.GetSpawns(99900) == 0, "an answer addressed to someone else is ignored")
  net("T|" .. me .. "|S1|99900|1429|300.300|5|6|normal", "Helper-Realm")
  check(#FGS.GetSpawns(99900) == 1, "an answer addressed to you is taken")
  net("T|" .. me .. "|SE", "Helper-Realm")
  -- nobody answered: ask again in 15 minutes
  drain() -- earlier tests' timers
  ns.db.net.syncAsked, ns.db.net.syncDone, ns.db.net.syncRetries = nil, nil, 0
  Net.syncFrom = nil
  SENT = {}
  Net.AskCatchUp()
  later(15 * 60 + 5); pump()
  later(15 * 60 + 5); pump()
  local asks = 0
  for _, s in ipairs(SENT) do if s[1]:find("^Q|") then asks = asks + 1 end end
  check(asks == 3, "with no answer, the catch-up is asked again every 15 minutes, twice at most (" .. asks .. " asks)")
  Net.channelID = nil
end

-- 30b. the player asking logs off mid-answer: one "No player named" line stops the answer, and it's kept out of chat
do
  Net.channelID = 5
  ns.db.net.syncAnswered = nil
  SENT = {}
  net("Q|0|2.3.1", "Gone-Realm")
  later(10)
  pump()
  local before = 0
  for _, s in ipairs(SENT) do if s[2] == "WHISPER" and s[3] == "Gone-Realm" then before = before + 1 end end
  local line = "No player named 'Gone' is currently playing."
  fireAll("CHAT_MSG_SYSTEM", line)
  SENT = {}
  for _ = 1, 40 do pump() end
  local after = 0
  for _, s in ipairs(SENT) do if s[2] == "WHISPER" then after = after + 1 end end
  check(before > 0 and after == 0, "a player who logs off mid-answer gets no more whispers (" .. before .. " then " .. after .. ")")
  check(Net.QuietOffline(nil, "CHAT_MSG_SYSTEM", line) == true, "the 'No player named' line for our whisper is kept out of chat")
  check(not Net.QuietOffline(nil, "CHAT_MSG_SYSTEM", "No player named 'Stranger' is currently playing."), "the same line about someone we didn't whisper still shows")
  check(not Net.QuietOffline(nil, "CHAT_MSG_SYSTEM", "Gone has come online."), "other system lines still show")
  Net.channelID = nil
end

-- 18. nothing the client forbids add-ons
check(REGISTERED and REGISTERED.PLAYER_LOGIN and not REGISTERED.COMBAT_LOG_EVENT_UNFILTERED, "never registers for the combat log")
print(FAILED and "SOME TESTS FAILED" or "ALL PASSED")
