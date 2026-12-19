-- Fantasy Glass Spotter: the look, "Frosted HUD": Fantasy Glass UI's navy glass panels (a 1-pixel
-- rim, a light top edge, a soft shadow) and Cinzel window titles, with a HUD's small uppercase
-- section labels and monospaced numbers. With Fantasy Glass UI installed the colors and fonts come
-- from the player's theme (FantasyGlassUI_API) and follow every theme change.

local ADDON, ns = ...
local L = ns.L
local T = {}
ns.Theme = T

local WHITE = "Interface\\Buttons\\WHITE8x8"
local MEDIA = "Interface\\AddOns\\FantasyGlassSpotter\\Media\\"
T.WHITE = WHITE

---------------------------------------------------------------------------
-- Palette
---------------------------------------------------------------------------
-- Frosted HUD: navy glass with the Azure accent
local SMOKE = {
	bg = { 0.063, 0.075, 0.110 }, border = { 0.42, 0.47, 0.58 }, light = { 1, 1, 1 },
	plate = { 0.17, 0.20, 0.27 }, accent = { 0.353, 0.659, 0.941 },
	text = { 0.933, 0.941, 0.965 }, dim = { 0.753, 0.776, 0.831 }, faint = { 0.60, 0.63, 0.706 },
}
-- fixed meanings, the same on every theme (money: gold, for prices and gold per hour)
local FIXED = { good = { 0.44, 0.89, 0.64 }, bad = { 1.00, 0.56, 0.56 }, warn = { 0.95, 0.76, 0.35 }, live = { 0.55, 0.85, 1.00 },
	money = { 0.914, 0.714, 0.29 } }

T.P = {}                        -- the current palette: role -> { r, g, b }
local function scaled(c, k) return { math.min(1, c[1] * k), math.min(1, c[2] * k), math.min(1, c[3] * k) } end
local function mix(a, b, t) return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t } end

-- body, window titles, bold and numbers; Cinzel has Latin letters only, so Russian titles use Exo 2,
-- and Chinese and Korean use the game's own font throughout
local CJK = { koKR = true, zhCN = true, zhTW = true }
local function defaultFonts()
	local loc = GetLocale and GetLocale()
	if CJK[loc] then
		local f = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
		return f, f, f, f
	end
	local bold = MEDIA .. "Fonts\\Exo2-SemiBold.ttf"
	local title = loc == "ruRU" and bold or (MEDIA .. "Fonts\\Cinzel-SemiBold.ttf")
	return MEDIA .. "Fonts\\Exo2-Medium.ttf", title, bold, MEDIA .. "Fonts\\JetBrainsMono-Medium.ttf"
end

local function FG()
	local api = _G.FantasyGlassUI_API
	if api and (api.version or 0) >= 1 then return api end
end
T.FGUI = FG

-- fill T.P (and the older constants) from Fantasy Glass UI's theme, or Glass: Smoke
function T.Refresh()
	local src = {}
	for k, v in pairs(SMOKE) do src[k] = v end
	local api = FG()
	if api and api.GetColor then
		for _, role in ipairs({ "accent", "border", "bg", "text", "dim", "faint" }) do
			local ok, r, g, b = pcall(api.GetColor, role)
			if ok and type(r) == "number" then src[role] = { r, g, b } end
		end
		src.plate = mix(src.bg, src.border, 0.35)
	end
	local P = T.P
	for k, v in pairs(src) do P[k] = { v[1], v[2], v[3] } end
	for k, v in pairs(FIXED) do P[k] = v end
	-- derived surfaces, as Fantasy Glass UI derives them from the panel color
	P.inset = scaled(src.bg, 0.55)
	P.card = mix(src.bg, src.border, 0.10)
	P.field = scaled(src.bg, 1.45)
	P.light = src.light or { 1, 1, 1 }
	-- is the panel pale (a light theme)? then lettering is dark and washes are lighter
	T.light = (src.bg[1] + src.bg[2] + src.bg[3]) / 3 > 0.5

	T.FONT, T.FONT_TITLE, T.FONT_BOLD, T.FONT_NUM = defaultFonts()
	if api and api.GetFonts then
		local ok, body, head = pcall(api.GetFonts)
		if ok and type(body) == "string" then
			T.FONT = body
			T.FONT_TITLE = (type(head) == "string" and head) or body
			T.FONT_BOLD = T.FONT_TITLE
		end
	end

	-- older names, kept as live tables (accent replaces the old gold)
	T.GOLD = T.GOLD or {}; T.GOLD_DIM = T.GOLD_DIM or {}; T.ARCANE = T.ARCANE or {}; T.TEXT = T.TEXT or {}; T.MUTED = T.MUTED or {}
	for i = 1, 3 do
		T.GOLD[i], T.ARCANE[i] = P.accent[i], P.accent[i]
		T.GOLD_DIM[i] = P.border[i]
		T.TEXT[i], T.MUTED[i] = P.text[i], P.dim[i]
	end
end
T.Refresh()

-- is a color pale? (then lettering on it must be dark: some themes have a silver or white accent)
function T.Pale(c) return (0.299 * c[1] + 0.587 * c[2] + 0.114 * c[3]) > 0.62 end
-- the lettering color for something filled with the accent
function T.Ink()
	if T.Pale(T.P.accent) then local b = T.P.bg; return b[1] * 0.6, b[2] * 0.6, b[3] * 0.6 end
	return 1, 1, 1
end

function T.C(role, a)
	local c = T.P[role] or T.P.text
	return c[1], c[2], c[3], a
end

-- "|cffRRGGBB" for a role, for colored text inside strings
function T.Hex(role)
	local c = T.P[role] or T.P.text
	return string.format("|cff%02x%02x%02x", math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5))
end
ns.Hex = T.Hex

---------------------------------------------------------------------------
-- Live painting: everything painted through T.Paint is painted again after a theme change
---------------------------------------------------------------------------
local painted = setmetatable({}, { __mode = "k" })
function T.Paint(obj, fn)
	painted[obj] = fn
	fn(obj, T.P)
	return obj
end

function T.Repaint()
	for obj, fn in pairs(painted) do pcall(fn, obj, T.P) end
end

local function color(r, g, b, a)
	if CreateColor then return CreateColor(r, g, b, a) end
	return { r = r, g = g, b = b, a = a }
end

-- vertical: bottom color -> top color. horizontal: left -> right.
function T.Gradient(tex, orient, r1, g1, b1, a1, r2, g2, b2, a2)
	tex:SetTexture(WHITE)
	local ok = tex.SetGradient and pcall(tex.SetGradient, tex, orient, color(r1, g1, b1, a1), color(r2, g2, b2, a2))
	if not ok then tex:SetColorTexture((r1 + r2) / 2, (g1 + g2) / 2, (b1 + b2) / 2, (a1 + a2) / 2) end
	return tex
end

-- a flat texture in a role's color, kept in the theme
function T.Fill(tex, role, a)
	tex:SetTexture(WHITE)
	return T.Paint(tex, function(t, P) local c = P[role] or P.text; t:SetVertexColor(c[1], c[2], c[3], a or 1) end)
end

-- four 1px lines, inset from the frame's edge
function T.Edge(frame, layer, sub, r, g, b, a, inset, size)
	inset, size = inset or 0, size or 1
	local lines = {}
	for i = 1, 4 do
		local t = frame:CreateTexture(nil, layer, nil, sub or 0)
		t:SetTexture(WHITE)
		t:SetVertexColor(r, g, b, a)
		lines[i] = t
	end
	lines[1]:SetPoint("TOPLEFT", inset, -inset); lines[1]:SetPoint("TOPRIGHT", -inset, -inset); lines[1]:SetHeight(size)
	lines[2]:SetPoint("BOTTOMLEFT", inset, inset); lines[2]:SetPoint("BOTTOMRIGHT", -inset, inset); lines[2]:SetHeight(size)
	lines[3]:SetPoint("TOPLEFT", inset, -inset); lines[3]:SetPoint("BOTTOMLEFT", inset, inset); lines[3]:SetWidth(size)
	lines[4]:SetPoint("TOPRIGHT", -inset, -inset); lines[4]:SetPoint("BOTTOMRIGHT", -inset, inset); lines[4]:SetWidth(size)
	function lines:SetColor(r2, g2, b2, a2) for _, l in ipairs(self) do l:SetVertexColor(r2, g2, b2, a2) end end
	function lines:SetRole(role, a2)
		local owner = self
		T.Paint(self, function(_, P) local c = P[role] or P.border; owner:SetColor(c[1], c[2], c[3], a2 or 1) end)
	end
	return lines
end

---------------------------------------------------------------------------
-- Surfaces
---------------------------------------------------------------------------
-- kind: "window" (a top-level window: panel, rim, light top edge, soft shadow),
--       "panel" (a card inside a window), "inset" (a well: lists, fields, maps)
function T.Glass(frame, kind)
	kind = kind or "panel"
	local deco = {}
	if kind == "window" then
		-- soft shadow under the window
		for i, a in ipairs({ 0.22, 0.12, 0.06 }) do
			local s = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
			s:SetTexture(WHITE)
			s:SetVertexColor(0, 0, 0, a)
			s:SetPoint("TOPLEFT", -i * 2, i * 2 - 2)
			s:SetPoint("BOTTOMRIGHT", i * 2, -i * 2 - 2)
		end
	end
	local bg = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
	bg:SetAllPoints()
	if kind == "window" then T.Fill(bg, "bg", 0.94)
	elseif kind == "inset" then T.Fill(bg, "inset", 0.55)
	else T.Fill(bg, "card", 0.55) end
	deco.bg = bg

	-- the bright top edge of a glass pane
	if kind ~= "inset" then
		local top = frame:CreateTexture(nil, "BORDER", nil, 2)
		top:SetPoint("TOPLEFT", 1, -1); top:SetPoint("TOPRIGHT", -1, -1); top:SetHeight(1)
		T.Fill(top, "light", kind == "window" and 0.16 or 0.07)
		local sheen = frame:CreateTexture(nil, "BACKGROUND", nil, -6)
		sheen:SetPoint("TOPLEFT", 1, -1); sheen:SetPoint("TOPRIGHT", -1, -1); sheen:SetHeight(kind == "window" and 60 or 28)
		T.Paint(sheen, function(t, P) local l = P.light; T.Gradient(t, "VERTICAL", l[1], l[2], l[3], 0, l[1], l[2], l[3], kind == "window" and 0.045 or 0.03) end)
	end

	deco.border = T.Edge(frame, "BORDER", 0, 1, 1, 1, 1)
	deco.border:SetRole(kind == "window" and "border" or "border", kind == "window" and 0.9 or (kind == "inset" and 0.35 or 0.45))
	if kind == "window" then
		-- a dark line outside the rim, so the window sits on any background
		local outer = T.Edge(frame, "BACKGROUND", -5, 0, 0, 0, 0.6, -1)
		deco.outer = outer
	end
	return deco
end

-- a hairline divider
function T.Divider(parent, width)
	local f = CreateFrame("Frame", nil, parent)
	f:SetSize(width, 1)
	local l = f:CreateTexture(nil, "ARTWORK")
	l:SetAllPoints()
	T.Fill(l, "border", 0.45)
	return f
end

-- kind: nil (body), "title" (heading font), "gold"/"accent" (accent color), "muted"/"dim", "faint"
-- kind: nil (text), "title" (Cinzel: window titles, a mob's name), "strong" (bold), "section" (a small
-- uppercase label in the accent color), "label" (the same, faint: column headers), "accent"/"gold", "muted"/"dim", "faint", "money" (gold color),
-- or "num", "num-money", "num-dim", "num-faint", "num-accent" (monospaced numbers)
local KIND_ROLE = { gold = "accent", accent = "accent", section = "accent", label = "faint", muted = "dim", dim = "dim", faint = "faint", money = "money" }
function T.Text(parent, size, kind, layer)
	local fs = parent:CreateFontString(nil, layer or "ARTWORK")
	local num = type(kind) == "string" and kind:match("^num%-?(.*)$")
	local role = num and (num ~= "" and KIND_ROLE[num] or (num == "" and "text") or "text") or KIND_ROLE[kind] or "text"
	local function font()
		if num then return T.FONT_NUM end
		if kind == "title" then return T.FONT_TITLE end
		if kind == "strong" or kind == "section" or kind == "label" then return T.FONT_BOLD end
		return T.FONT
	end
	T.Paint(fs, function(f, P)
		f:SetFont(font(), size or 12, "")
		local c = P[role] or P.text
		f:SetTextColor(c[1], c[2], c[3])
	end)
	fs:SetShadowColor(0, 0, 0, T.light and 0 or 0.8)
	fs:SetShadowOffset(1, -1)
	if kind == "section" or kind == "label" then
		-- section labels are written in capitals
		local set = fs.SetText
		fs.SetText = function(self, text) return set(self, type(text) == "string" and T.Upper(text) or text) end
	end
	return fs
end

-- capitals, keeping the game's color, texture and line-break codes working
function T.Upper(text)
	local out = text:upper()
	out = out:gsub("|C(%x%x%x%x%x%x%x%x)", function(h) return "|c" .. h:lower() end)
	out = out:gsub("|T([^|]*)|T", "|T%1|t"):gsub("|R", "|r"):gsub("|N", "|n")
	return out
end

-- a section label: small, bold, uppercase, in the accent color
function T.Section(parent, size) return T.Text(parent, size or 11, "section") end

---------------------------------------------------------------------------
-- Buttons
---------------------------------------------------------------------------
-- variant: nil (glass plate), "primary" (accent), "ghost" (no plate until hovered), "nav" (sidebar item)
function T.Button(parent, text, w, h, variant)
	local b = CreateFrame("Button", nil, parent)
	b:SetSize(w or 100, h or 24)
	local plate = b:CreateTexture(nil, "BACKGROUND")
	plate:SetAllPoints()
	local shine = b:CreateTexture(nil, "BACKGROUND", nil, 1)
	shine:SetAllPoints()
	local wash = b:CreateTexture(nil, "BACKGROUND", nil, 2)
	wash:SetAllPoints()
	wash:SetTexture(WHITE)
	wash:Hide()
	local border = T.Edge(b, "BORDER", 0, 1, 1, 1, 1)
	local bar = b:CreateTexture(nil, "ARTWORK")
	bar:SetPoint("TOPLEFT", 0, 0); bar:SetPoint("BOTTOMLEFT", 0, 0); bar:SetWidth(3)
	bar:SetTexture(WHITE)
	bar:Hide()
	local icon
	if variant == "nav" then
		icon = b:CreateTexture(nil, "ARTWORK")
		icon:SetSize(16, 16)
		icon:SetPoint("LEFT", 12, 0)
		icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		b.icon = icon
	end

	local fs = b:CreateFontString(nil, "OVERLAY")
	fs:SetShadowColor(0, 0, 0, 0.8)
	fs:SetShadowOffset(1, -1)
	if variant == "nav" then
		fs:SetPoint("LEFT", 36, 0)
		fs:SetJustifyH("LEFT")
	else
		fs:SetPoint("CENTER", 0, 0)
	end
	b:SetFontString(fs)
	b:SetText(text or "")
	b.label = fs
	b.fontSize = (variant == "nav") and 13 or 12

	local hover, selected, pressed = false, false, false
	local function paint()
		local P = T.P
		local a, bd, tx, l = P.accent, P.border, P.text, P.light
		-- long words (translations) shrink to fit the button rather than spill over its edges
		local size, room = b.fontSize, (b:GetWidth() or 0) - ((rawget(b, "labelX") or (variant == "nav" and 36) or 4) + 4)
		fs:SetFont(T.FONT, size, "")
		while room > 0 and size > 8 and (fs:GetStringWidth() or 0) > room do size = size - 1; fs:SetFont(T.FONT, size, "") end
		if variant == "primary" then
			local pale = T.Pale(a)
			plate:SetTexture(WHITE)
			if pale then plate:SetVertexColor(a[1], a[2], a[3], hover and 0.95 or 0.82)
			else plate:SetVertexColor(a[1], a[2], a[3], hover and 0.55 or 0.40) end
			shine:Show(); T.Gradient(shine, "VERTICAL", l[1], l[2], l[3], 0, l[1], l[2], l[3], 0.14)
			border:SetColor(a[1], a[2], a[3], 0.95)
			fs:SetTextColor(T.Ink())
			fs:SetShadowColor(0, 0, 0, pale and 0 or 0.8)
			wash:Hide()
		elseif variant == "ghost" or variant == "nav" then
			plate:SetTexture(WHITE); plate:SetVertexColor(0, 0, 0, 0)
			shine:Hide()
			local on = selected or hover
			wash:SetShown(on)
			wash:SetVertexColor(a[1], a[2], a[3], (selected and 0.20 or 0.10) * (T.Pale(a) and 0.6 or 1))
			border:SetColor(a[1], a[2], a[3], (variant == "ghost" and hover) and 0.5 or 0)
			bar:SetShown(selected and variant == "nav")
			bar:SetVertexColor(a[1], a[2], a[3], 1)
			local c = selected and tx or (hover and tx or P.dim)
			fs:SetTextColor(c[1], c[2], c[3])
			if icon then icon:SetDesaturated(not (selected or hover)); icon:SetAlpha((selected or hover) and 1 or 0.7) end
		else
			plate:SetTexture(WHITE); plate:SetVertexColor(P.plate[1], P.plate[2], P.plate[3], 0.55)
			shine:Show(); T.Gradient(shine, "VERTICAL", l[1], l[2], l[3], 0, l[1], l[2], l[3], 0.12)
			wash:SetShown(hover or selected)
			local k = T.Pale(a) and 0.45 or 1
			wash:SetVertexColor(a[1], a[2], a[3], (selected and 0.32 or 0.22) * k)
			if selected then border:SetColor(a[1], a[2], a[3], 1) else border:SetColor(bd[1], bd[2], bd[3], hover and 1 or 0.85) end
			fs:SetTextColor(tx[1], tx[2], tx[3])
		end
		-- labelX: a label that starts at the left (menus, nav); otherwise it's centered
		local lx = rawget(b, "labelX") or (variant == "nav" and 36) or nil
		fs:ClearAllPoints()
		if lx then fs:SetPoint("LEFT", lx, pressed and -1 or 0) else fs:SetPoint("CENTER", 0, pressed and -1 or 0) end
	end
	b:HookScript("OnEnter", function() hover = true; paint() end)
	b:HookScript("OnLeave", function() hover = false; pressed = false; paint() end)
	b:SetScript("OnMouseDown", function() if b:IsEnabled() then pressed = true; paint() end end)
	b:SetScript("OnMouseUp", function() pressed = false; paint() end)
	b:SetScript("OnDisable", function() b:SetAlpha(0.4) end)
	b:SetScript("OnEnable", function() b:SetAlpha(1) end)
	function b:SetSelected(on) selected = on and true or false; paint() end
	local setText = b.SetText
	function b:SetText(t) setText(self, t); paint() end
	function b:SetIcon(tex) if icon then icon:SetTexture(tex) end end
	T.Paint(b, paint)
	return b
end

-- a small pill used as a filter or a toggle among a few choices
function T.Chip(parent, text, w, h)
	local b = T.Button(parent, text, w, h or 20)
	b.fontSize = 11
	return b
end

---------------------------------------------------------------------------
-- Toggle switch (a CheckButton underneath: GetChecked / SetChecked / OnClick work as usual)
---------------------------------------------------------------------------
function T.Check(parent, label, size)
	local h = math.max(14, (size or 16) - 2)
	local w = h * 2
	local cb = CreateFrame("CheckButton", nil, parent)
	cb:SetSize(w, h)
	local track = cb:CreateTexture(nil, "BACKGROUND")
	track:SetAllPoints()
	track:SetTexture(WHITE)
	local edge = T.Edge(cb, "BORDER", 0, 1, 1, 1, 1)
	local knob = cb:CreateTexture(nil, "ARTWORK")
	knob:SetSize(h - 6, h - 6)
	knob:SetTexture(WHITE)
	local fs = T.Text(cb, 12)
	fs:SetPoint("LEFT", cb, "RIGHT", 8, 0)
	fs:SetText(label or "")
	cb.label = fs
	cb:SetHitRectInsets(0, -(fs:GetStringWidth() + 12), -2, -2)

	local hover = false
	local function paint()
		local P = T.P
		local on = cb:GetChecked()
		if on then
			track:SetVertexColor(P.accent[1], P.accent[2], P.accent[3], 0.85)
			edge:SetColor(P.accent[1], P.accent[2], P.accent[3], 1)
			knob:SetVertexColor(T.Ink())
		else
			track:SetVertexColor(P.field[1], P.field[2], P.field[3], 0.9)
			edge:SetColor(P.border[1], P.border[2], P.border[3], hover and 1 or 0.8)
			knob:SetVertexColor(P.dim[1], P.dim[2], P.dim[3], 1)
		end
		knob:ClearAllPoints()
		knob:SetPoint(on and "RIGHT" or "LEFT", on and -3 or 3, 0)
	end
	local orig = cb.SetChecked
	cb.SetChecked = function(self, v) orig(self, v); paint() end
	cb:SetScript("PostClick", paint)
	cb:HookScript("OnEnter", function() hover = true; paint() end)
	cb:HookScript("OnLeave", function() hover = false; paint() end)
	T.Paint(cb, paint)
	return cb
end

---------------------------------------------------------------------------
-- Text field with a search icon
---------------------------------------------------------------------------
function T.SearchBox(parent, w, h, placeholder)
	local eb = CreateFrame("EditBox", nil, parent)
	eb:SetSize(w, h or 22)
	eb:SetAutoFocus(false)
	eb:EnableMouse(true)
	eb:SetTextInsets(24, 20, 0, 0)
	local bg = eb:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints()
	T.Fill(bg, "field", 0.9)
	local border = T.Edge(eb, "BORDER", 0, 1, 1, 1, 1)
	local icon = eb:CreateTexture(nil, "ARTWORK")
	icon:SetSize(12, 12)
	icon:SetPoint("LEFT", 7, 0)
	icon:SetTexture("Interface\\Common\\UI-Searchbox-Icon")
	local ph = T.Text(eb, 12, "faint")
	ph:SetPoint("LEFT", 24, 0)
	ph:SetPoint("RIGHT", eb, "RIGHT", -22, 0)
	ph:SetJustifyH("LEFT")
	ph:SetWordWrap(false)
	ph:SetText(placeholder or L["Search..."])
	local clear = CreateFrame("Button", nil, eb)
	clear:SetSize(18, 18)
	clear:SetPoint("RIGHT", -2, 0)
	local cx = T.Text(clear, 14, "dim")
	cx:SetPoint("CENTER", 0, 1)
	cx:SetText("\195\151") -- ×
	clear:SetScript("OnClick", function() eb:SetText(""); eb:ClearFocus() end)
	clear:SetScript("OnEnter", function() cx:SetTextColor(T.C("text")) end)
	clear:SetScript("OnLeave", function() cx:SetTextColor(T.C("dim")) end)
	local function paint()
		local P = T.P
		eb:SetFont(T.FONT, 12, "")
		eb:SetTextColor(P.text[1], P.text[2], P.text[3])
		local c = eb:HasFocus() and P.accent or P.border
		border:SetColor(c[1], c[2], c[3], eb:HasFocus() and 1 or 0.7)
		icon:SetVertexColor(P.dim[1], P.dim[2], P.dim[3])
		local empty = eb:GetText() == ""
		ph:SetShown(empty and not eb:HasFocus())
		clear:SetShown(not empty)
	end
	eb:HookScript("OnTextChanged", paint)
	eb:HookScript("OnEditFocusGained", paint)
	eb:HookScript("OnEditFocusLost", paint)
	eb:SetScript("OnEscapePressed", eb.ClearFocus)
	T.Paint(eb, paint)
	return eb
end

-- a plain single-line field (no icon)
function T.Field(parent, w, h)
	local eb = CreateFrame("EditBox", nil, parent)
	eb:SetSize(w, h or 22)
	eb:SetAutoFocus(false)
	eb:SetTextInsets(8, 8, 0, 0)
	local bg = eb:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints()
	T.Fill(bg, "field", 0.9)
	local border = T.Edge(eb, "BORDER", 0, 1, 1, 1, 1)
	T.Paint(eb, function(e, P)
		e:SetFont(T.FONT, 11, "")
		e:SetTextColor(P.accent[1], P.accent[2], P.accent[3])
		border:SetColor(P.border[1], P.border[2], P.border[3], 0.7)
	end)
	eb:SetScript("OnEscapePressed", eb.ClearFocus)
	return eb
end

---------------------------------------------------------------------------
-- List row highlight / selection (call on a Button row)
---------------------------------------------------------------------------
function T.RowStyle(row)
	local hl = row:CreateTexture(nil, "BACKGROUND")
	hl:SetAllPoints()
	T.Fill(hl, "accent", 0.10)
	row:SetHighlightTexture(hl)
	local sel = row:CreateTexture(nil, "BACKGROUND", nil, 1)
	sel:SetAllPoints()
	T.Fill(sel, "accent", 0.18)
	local bar = row:CreateTexture(nil, "ARTWORK")
	bar:SetPoint("TOPLEFT"); bar:SetPoint("BOTTOMLEFT"); bar:SetWidth(2)
	T.Fill(bar, "accent", 1)
	sel:Hide(); bar:Hide()
	row.sel, row.bar = sel, bar
	return sel, bar
end

---------------------------------------------------------------------------
-- Scroll area with a slim scrollbar and mouse wheel
---------------------------------------------------------------------------
function T.Scroll(parent, contentWidth, step)
	step = step or 40
	local scroll = CreateFrame("ScrollFrame", nil, parent)
	local content = CreateFrame("Frame", nil, scroll)
	content:SetSize(contentWidth, 1)
	scroll:SetScrollChild(content)

	local bar = CreateFrame("Slider", nil, parent)
	bar:SetOrientation("VERTICAL")
	bar:SetWidth(4)
	bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 5, 0)
	bar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 5, 0)
	local track = bar:CreateTexture(nil, "BACKGROUND")
	track:SetAllPoints()
	T.Fill(track, "border", 0.18)
	local thumb = bar:CreateTexture(nil, "ARTWORK")
	thumb:SetSize(4, 36)
	T.Fill(thumb, "accent", 0.7)
	bar:SetThumbTexture(thumb)
	bar:SetMinMaxValues(0, 0)
	bar:SetValueStep(1)
	bar:SetValue(0)
	bar:SetScript("OnValueChanged", function(_, v) scroll:SetVerticalScroll(v) end)

	scroll:EnableMouseWheel(true)
	scroll:SetScript("OnMouseWheel", function(_, delta)
		local lo, hi = bar:GetMinMaxValues()
		bar:SetValue(math.max(lo, math.min(hi, bar:GetValue() - delta * step)))
	end)

	local obj = { scroll = scroll, content = content, bar = bar }
	function obj:Update(reset)
		local max = math.max(0, content:GetHeight() - scroll:GetHeight())
		bar:SetMinMaxValues(0, max)
		bar:SetShown(max > 0)
		if reset or bar:GetValue() > max then bar:SetValue(0) end
		scroll:SetVerticalScroll(bar:GetValue())
	end
	scroll:SetScript("OnSizeChanged", function() obj:Update() end)
	return obj
end

---------------------------------------------------------------------------
-- Window shell: glass panel, header with the emblem and title, close button, drag
---------------------------------------------------------------------------
function T.Window(name, w, h, title)
	local f = CreateFrame("Frame", name, UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
	f:SetSize(w, h)
	f:SetPoint("CENTER")
	f:SetFrameStrata("HIGH")
	f:SetMovable(true)
	f:EnableMouse(true)
	f:SetClampedToScreen(true)
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", f.StartMoving)
	f:SetScript("OnDragStop", f.StopMovingOrSizing)

	-- With Fantasy Glass UI, the window is dressed by it (its rim, corners and Starcut), and follows its
	-- theme; otherwise by our own glass panel.
	local dressed = ns.FGUIStyle and ns.FGUIStyle(f)
	if not dressed then T.Glass(f, "window") end

	local icon = f:CreateTexture(nil, "ARTWORK")
	icon:SetSize(22, 22)
	icon:SetPoint("TOPLEFT", 12, -10)
	icon:SetTexture(ns.LOGO)
	local t = T.Text(f, 16, "title")
	t:SetPoint("LEFT", icon, "RIGHT", 8, 0)
	t:SetText(title or "")
	f.title = t
	local div = T.Divider(f, w - 2)
	div:SetPoint("TOPLEFT", 1, -41)
	div:SetPoint("TOPRIGHT", -1, -41)

	local close = T.Button(f, "\195\151", 26, 26, "ghost") -- ×
	close.fontSize = 16
	close:SetPoint("TOPRIGHT", -8, -8)
	close:SetScript("OnClick", function() f:Hide() end)
	f.close = close
	if name then tinsert(UISpecialFrames, name) end
	return f
end
