-- Fantasy Glass Spotter with a mock of Fantasy Glass UI's API.

-- Fantasy Glass UI's public API, as its API.md describes it
FGUI_CALLS = {}
local accent = { 0.80, 0.40, 1.00 }
FantasyGlassUI_API = {
  version = 1,
  GetColor = function(role)
    local c = ({ accent = accent, border = { 0.42, 0.38, 0.60 }, bg = { 0.07, 0.06, 0.14 }, text = { 0.94, 0.92, 1 }, dim = { 0.76, 0.72, 0.9 }, faint = { 0.54, 0.5, 0.68 } })[role]
    return c[1], c[2], c[3]
  end,
  GetFonts = function() return "Interface\\AddOns\\FantasyGlassUI\\Media\\Tomorrow-Medium.ttf", "Interface\\AddOns\\FantasyGlassUI\\Media\\Tomorrow-SemiBold.ttf" end,
  Style = function(frame) FGUI_CALLS.style = (FGUI_CALLS.style or 0) + 1; return true end,
  StarcutSkinWindow = function(frame) FGUI_CALLS.starcut = (FGUI_CALLS.starcut or 0) + 1; return true end,
  OnThemeChanged = function(fn) FGUI_THEME_CB = fn end,
  RegisterToolWindow = function(label, fn, meta) FGUI_CALLS.tools = FGUI_CALLS.tools or {}; FGUI_CALLS.tools[meta and meta.id or "?"] = fn; if meta and meta.id == "fgspotter:window" then FGUI_TOOL = fn end; return "plugin1" end,
  RegisterInfoPiece = function(key, label, fn) FGUI_INFO = fn; return key end,
  RegisterPanel = function(frame, key) FGUI_CALLS.panels = (FGUI_CALLS.panels or 0) + 1; return true end,
  RegisterGuideTopic = function(t) FGUI_CALLS.guide = t.title; return 1 end,
  Toast = function(title, text) FGUI_CALLS.toast = text end,
}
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
  o.CreateFontString = function() return newObj() end
  o.RegisterEvent = function(_, ev) REGISTERED = REGISTERED or {}; REGISTERED[ev] = true end
  o._st = st
  return o
end
local frames = {}
CreateFrame = function(_, name) local f = newObj(); frames[#frames+1] = f; if name then _G[name] = f end; return f end
strsplit = function(sep, s) local out = {} for p in (s..sep):gmatch("(.-)%"..sep) do out[#out+1]=p end return table.unpack(out) end
strtrim = function(s) return (s:gsub("^%s+",""):gsub("%s+$","")) end
tinsert = table.insert; wipe = function(t) for k in pairs(t) do t[k]=nil end return t end
time = os.time; date = os.date; math.atan2 = math.atan2 or math.atan
SlashCmdList = {}; UISpecialFrames = {}; StaticPopupDialogs = {}; StaticPopup_Show = function() end
IsShiftKeyDown = function() return SHIFT end; InCombatLockdown = function() return false end
GetCursorPosition = function() return 10, 10 end; GetCVar = function() return "0" end; IsIndoors = function() return false end
local timers = {}
C_Timer = { After = function(_, fn) timers[#timers+1] = fn end }
GetTime = function() return NOW end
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
C_ChatInfo = { RegisterAddonMessagePrefix = function() return true end, SendAddonMessage = function(p, m, ch) SENT[#SENT+1] = {m, ch} end }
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
local DATA = {"Spawns.lua","Routes.lua","Loot.lua","Nodes.lua","Forever.lua","Community.lua","Names_deDE.lua"}
C_AddOns = { GetAddOnMetadata = function(name, field) if field == "Version" then return "9.9.9" end end, LoadAddOn = function(name)
  LOADS = (LOADS or 0) + 1
  for _, f in ipairs(DATA) do
    local p = "FantasyGlassSpotter_Data/"..f
    local fn, err = load(FILES[p], "@"..f); assert(fn, err); fn("FantasyGlassSpotter_Data", {})
  end
  return true
end }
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
local function flush() for _ = 1, 3 do local t = timers; timers = {}; for _, fn in ipairs(t) do fn() end end end
local function fireAll(ev, ...) for _, f in ipairs(frames) do f:Fire("OnEvent", ev, ...) end end
local function rowsShown() local out = {} for _, f in ipairs(frames) do if rawget(f, "item") and f:IsShown() then out[#out+1] = f end end return out end
local function hexGUID(npc, spawnT) return string.format("Creature-0-1-0-1-%d-0000%06X", npc, spawnT % 8388608) end


-- with Fantasy Glass UI: Spotter keeps its own Frosted HUD look until the player chooses the theme
local T = ns.Theme
check(math.abs(T.P.accent[1] - 0.55) < 1e-3 and T.FONT:find("Inter%-Regular"), "Frosted HUD by default, even with Fantasy Glass UI")
ns.db.settings.fguiTheme = true
T.Refresh(); T.Repaint()
check(math.abs(T.P.accent[1] - 0.80) < 1e-6 and math.abs(T.P.accent[3] - 1.0) < 1e-6, "accent taken from Fantasy Glass UI's theme")
check(T.FONT:find("Tomorrow%-Medium") and T.FONT_TITLE:find("Tomorrow%-SemiBold"), "fonts taken from Fantasy Glass UI")
check(FGUI_CALLS.tools and FGUI_CALLS.tools["fgspotter:window"] and FGUI_CALLS.tools["fgspotter:farming"] and FGUI_CALLS.guide, "spotter and farming on the Tools tab, and in the guide")
SlashCmdList.FANTASYGLASSSPOTTER("")
check(FGUI_CALLS.style and FGUI_CALLS.starcut, "window dressed by Fantasy Glass UI (Style and Starcut)")
-- a theme change repaints what is already on screen
local probe = T.Text(UIParent, 12, "accent")
local r1 = select(1, probe._st and probe:GetText() or 0)
accent[1], accent[2], accent[3] = 0.20, 0.90, 0.60
FGUI_THEME_CB()
check(math.abs(T.P.accent[2] - 0.90) < 1e-6, "theme change updates the palette")
check(T.Hex("accent") == "|cff33e699", "colored text follows the new accent: "..T.Hex("accent"))
-- alerts become toasts (when its notices are switched on)
ns.db.settings.alert = true
ns.db.settings.fguiToasts = true
ns:Alert("k1", 448, "Hogger is nearby!")
check(FGUI_CALLS.toast and FGUI_CALLS.toast:find("Hogger is nearby"), "alerts shown as Fantasy Glass UI toasts")
-- info bar piece
wipe(ns.db.tracked)
check(FGUI_INFO() == nil, "info bar piece hidden with nothing to show")
ns:Track(448)
check(FGUI_INFO() and FGUI_INFO():find("1|r tracked"), "info bar piece: "..tostring(FGUI_INFO()))
ns:UpdateTimerPanel()
check(FGUI_CALLS.panels and FGUI_CALLS.panels >= 1, "timer panel registered for /fgui move")
print(FAILED and "SOME TESTS FAILED" or "ALL PASSED")
