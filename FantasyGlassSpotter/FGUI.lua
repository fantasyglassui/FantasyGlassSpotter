-- Fantasy Glass Spotter: working with Fantasy Glass UI (FantasyGlassUI_API, see its API.md).
-- Everything here is optional. Spotter keeps its own Frosted HUD look unless the player chooses
-- "Use my Fantasy Glass UI theme" (Settings > Advanced); the Tools tab, info bar, notices and guide
-- work either way.

local ADDON, ns = ...
local L = ns.L
local T = ns.Theme

local function FG() return T.FGUI() end
function ns.HasFGUI() return FG() ~= nil end

-- Dress a window with Fantasy Glass UI's own style (and Starcut). Returns true if it did.
function ns.FGUIStyle(frame)
	local api = FG()
	if not api or not api.Style or not frame.SetBackdrop then return false end
	frame:SetBackdrop({ bgFile = T.WHITE, edgeFile = T.WHITE, edgeSize = 1 })
	local ok, styled = pcall(api.Style, frame, 0.95)
	if not ok or styled == false then
		frame:SetBackdrop(nil)
		return false
	end
	if api.StarcutSkinWindow then pcall(api.StarcutSkinWindow, frame, "window") end
	return true
end

-- Let a panel of ours be moved with /fgui move and saved with the player's layout
function ns.FGUIRegisterPanel(frame, key, label)
	local api = FG()
	if api and api.RegisterPanel then pcall(api.RegisterPanel, frame, key, label) end
end

-- A notice in Fantasy Glass UI's corner toasts. Returns true if shown.
function ns.FGUIToast(title, text, icon)
	local api = FG()
	if not api or not api.Toast or ns.db.settings.fguiToasts == false then return false end
	return pcall(api.Toast, title, text, icon or ns.LOGO)
end

-- what the info bar shows: a rare that's up right now, else your tracked count
local function infoText()
	if not ns.db then return nil end
	for _, e in pairs(ns.liveRares or {}) do
		return T.Hex("live") .. L["Rare up:|r "] .. e.name
	end
	local n = 0
	for _ in pairs(ns.db.tracked) do n = n + 1 end
	if n == 0 then return nil end
	return T.Hex("accent") .. n .. L["|r tracked"]
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
	local api = FG()
	if not api then return end
	-- colors and fonts from the player's theme (when chosen), and again on every change
	T.Refresh()
	T.Repaint()
	if api.OnThemeChanged then
		pcall(api.OnThemeChanged, function()
			if not T.UsesFGUI() then return end
			T.Refresh()
			T.Repaint()
			ns:Notify()
		end)
	end
	if api.RegisterToolWindow then
		pcall(api.RegisterToolWindow, L["Fantasy Glass Spotter"], function() ns:ToggleWindow() end,
			{ id = "fgspotter:window", category = "The world" })
	end
	if api.RegisterToolWindow then
  pcall(api.RegisterToolWindow, L["Spotter farming"], function() ns:ToggleFarmDashboard() end,
    {id="fgspotter:farming",category="The world"})
 end
 if api.RegisterInfoPiece then
		pcall(api.RegisterInfoPiece,"fgspotter:run",L["Spotter: farming"],function()
   local s=ns.farmSession
   if s then return string.format(L["%d kills  /  %.1f min"],s.personalKills or 0,(GetTime()-s.start)/60) end
  end)
  pcall(api.RegisterInfoPiece, "fgspotter:rares", L["Spotter: rares"], infoText)
	end
	if api.RegisterGuideTopic then
		pcall(api.RegisterGuideTopic, {
			title = L["Fantasy Glass Spotter"],
			text = L["Mob spawns, rares, patrol routes, herbs, ore and farming routes on your maps. Open it with /fgs or its minimap button."],
			keys = "spawn spawns mob mobs rare rares respawn farm farming route herb herbs ore mining herbalism chest track spotter",
			command = "/fgs",
		})
	end
end)
