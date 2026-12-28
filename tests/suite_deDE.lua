-- German client: translated names load and both languages search.
LOCALE_OVERRIDE = "deDE"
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
  o.RegisterEvent = function() end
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
UIParent = nil
GameTooltip = newObj()
DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) print("  chat> "..m) end }
C_Map = {
  GetBestMapForUnit = function() return 1429 end,
  GetPlayerMapPosition = function() return { GetXY = function() return PX or 0.3, PY or 0.85 end } end,
  GetMapInfo = function(id) return { name = ({[1429]="Elwynn Forest",[1415]="Eastern Kingdoms",[1436]="Westfall"})[id] or ("Map"..id), parentMapID = id ~= 1415 and 1415 or 0 } end,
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
C_AddOns = { LoadAddOn = function(name)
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
for _, f in ipairs(frames) do f:Fire("OnEvent", "PLAYER_LOGIN") end
local function check(c, msg) print((c and "PASS " or "FAIL ")..msg) if not c then FAILED=true end end
local function flush() for _ = 1, 3 do local t = timers; timers = {}; for _, fn in ipairs(t) do fn() end end end
local function fireAll(ev, ...) for _, f in ipairs(frames) do f:Fire("OnEvent", ev, ...) end end
local function rowsShown() local out = {} for _, f in ipairs(frames) do if rawget(f, "item") and f:IsShown() then out[#out+1] = f end end return out end
local function hexGUID(npc, spawnT) return string.format("Creature-0-1-0-1-%d-0000%06X", npc, spawnT % 8388608) end


check(ns:ResolveMob("tyrannoteufel") == 6500, "German name search finds Tyrant Devilsaur")
check(ns:MobInfo(6500).name == "Tyrannoteufelssaurier", "mob shows its German name")
check(ns:ResolveMob("tyrant devilsaur") == 6500, "English name still works on a German client")

-- the interface in German
local L = ns.L
check(ns.language == "deDE" and L["Settings"] == "Einstellungen", "interface texts are German")
check(L["A text nobody translated"] == "A text nobody translated", "untranslated texts fall back to English")
check(BINDING_NAME_FANTASYGLASSSPOTTER_TRACKTARGET == "Mein Ziel verfolgen", "key binding names are German")
ns:ToggleWindow("settings")
local seen = {}
for _, f in ipairs(frames) do if f._st and f._st.text then seen[f._st.text] = true end end
check(seen["Einstellungen"] and seen["Verfolgt"] and seen[L["Zones"]] and L["Zones"] ~= "Zones", "window shows German tabs and title")
check(string.format(L["You've seen it here %d time%s"], 3, "s") == "Hier 3-mal gesehen", "German drops the English plural: " .. string.format(L["You've seen it here %d time%s"], 3, "s"))
local okP, eP = pcall(ns.RunDiagnostics, ns)
check(okP, "diagnostics run on a German client " .. tostring(eP or ""))
print(FAILED and "SOME TESTS FAILED" or "ALL PASSED")
