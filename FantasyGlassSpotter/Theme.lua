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
-- Palette: Frosted HUD
---------------------------------------------------------------------------
-- Reforged glass, ivory type, mint indicators and amber actions
local HUD = {
	bg = { 0.055, 0.114, 0.125 }, border = { 0.68, 0.82, 0.79 }, light = { 1, 1, 1 },
	plate = { 1, 1, 1 }, accent = { 0.55, 0.886, 0.776 },
	text = { 0.937, 0.949, 0.908 }, dim = { 0.713, 0.810, 0.790 }, faint = { 0.607, 0.725, 0.705 },
	btn = { 0.949, 0.82, 0.59 }, ink = { 0.09, 0.16, 0.14 },
}
-- fixed meanings, the same on every theme (money: gold, for prices and gold per hour)
local FIXED = { good = { 0.435, 0.890, 0.643 }, bad = { 1.00, 0.56, 0.56 }, warn = { 0.949, 0.761, 0.353 }, live = { 0.55, 0.85, 1.00 },
	money = { 0.95, 0.807, 0.549 } }
-- how strong the outlines and washes are (Frosted HUD: thin lines at a quarter, a 4% white wash)
T.LINE_A, T.WASH_A = 0.24, 0.045

T.P = {}                        -- the current palette: role -> { r, g, b }
local palettes={
 Tide={bg={.046,.090,.167},accent={.48,.817,1},border={.594,.748,.930},
  btn={.697,.859,1},ink={.04,.11,.20},dim={.704,.799,.895},faint={.606,.728,.844}},
 Ember={bg={.153,.089,.083},accent={1,.725,.478},border={.921,.773,.673},
  btn={1,.800,.553},ink={.173,.077,.044},dim={.87,.78,.73},faint={.816,.68,.62}},
 Contrast={bg={.015,.024,.037},accent={.43,1,.899},border={.94,.965,1},
  btn={1,.880,.512},ink={0,0,0},dim={.91,.945,1},faint={.84,.89,.94},text={1,1,1}}
}
local function scaled(c, k) return { math.min(1, c[1] * k), math.min(1, c[2] * k), math.min(1, c[3] * k) } end
local function mix(a, b, t) return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t } end

-- body (Inter), its medium and semibold weights, window titles (Cinzel), section labels (Space
-- Grotesk) and numbers (JetBrains Mono). Cinzel and Space Grotesk have Latin letters only, so
-- Russian uses Inter for those; Chinese and Korean use the game's own font throughout.
local CJK = { koKR = true, zhCN = true, zhTW = true }
local function defaultFonts()
	local loc = GetLocale and GetLocale()
	if CJK[loc] then
		local f = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
		return { body = f, medium = f, bold = f, title = f, section = f, num = f }
	end
	local F = MEDIA .. "Fonts\\"
	local ru = loc == "ruRU"
	return {
		body = F .. "Inter-Regular.ttf", medium = F .. "Inter-Medium.ttf", bold = F .. "Inter-SemiBold.ttf",
		title = ru and (F .. "Inter-SemiBold.ttf") or (F .. "Cinzel-SemiBold.ttf"),
		section = ru and (F .. "Inter-SemiBold.ttf") or (F .. "SpaceGrotesk-SemiBold.ttf"),
		num = F .. "JetBrainsMono-Medium.ttf",
	}
end

local function FG()
	local api = _G.FantasyGlassUI_API
	if type(api)=="table" and (tonumber(api.version) or 0) >= 1 then return api end
end
T.FGUI = FG
-- does Spotter take its colours and fonts from Fantasy Glass UI's theme? (off: Frosted HUD)
function T.UsesFGUI()
	return FG() ~= nil and ns.db ~= nil and ns.db.settings.fguiTheme == true
end

-- fill T.P (and the older constants) from Frosted HUD, or from Fantasy Glass UI's theme when chosen
function T.Refresh()
	local src = {}
	for k, v in pairs(HUD) do src[k] = v end
	local api = T.UsesFGUI() and FG()
 local settings=ns.db and ns.db.settings
 local palette=settings and palettes[settings.glassPalette]
 if palette and not api then for k,v in pairs(palette) do src[k]=v end end
	if api and api.GetColor then
		for _, role in ipairs({ "accent", "border", "bg", "text", "dim", "faint" }) do
			local ok, r, g, b = pcall(api.GetColor, role)
			if ok and type(r)=="number" and type(g)=="number" and type(b)=="number" and r>=0 and r<=1 and g>=0 and g<=1 and b>=0 and b<=1 then src[role] = { r, g, b } end
		end
		src.btn = src.accent
		src.ink = T.Pale(src.accent) and scaled(src.bg, 0.6) or { 1, 1, 1 }
	end
	local P = T.P
	for k, v in pairs(src) do P[k] = { v[1], v[2], v[3] } end
	for k, v in pairs(FIXED) do P[k] = v end
	-- derived surfaces
	P.inset = scaled(src.bg, 0.55)
	P.card = mix(src.bg, src.border, 0.10)
	P.field = scaled(src.bg, 1.45)
	P.light = src.light or { 1, 1, 1 }
	-- is the panel pale (a light theme)? then lettering is dark and washes are lighter
	T.light = (src.bg[1] + src.bg[2] + src.bg[3]) / 3 > 0.5

	T.FONTS = defaultFonts()
	if api and api.GetFonts then
		local ok, body, head = pcall(api.GetFonts)
		if ok and type(body) == "string" and body~="" then
   if head=="" then head=nil end
			T.FONTS.body, T.FONTS.medium, T.FONTS.bold = body, body, (type(head) == "string" and head) or body
			T.FONTS.title = (type(head) == "string" and head) or body
			T.FONTS.section = T.FONTS.bold
		end
	end
	T.FONT, T.FONT_TITLE, T.FONT_BOLD, T.FONT_NUM = T.FONTS.body, T.FONTS.title, T.FONTS.bold, T.FONTS.num
	T.FONT_MEDIUM, T.FONT_SECTION = T.FONTS.medium, T.FONTS.section

	-- older names, kept as live tables (accent replaces the old gold)
	T.GOLD = T.GOLD or {}; T.GOLD_DIM = T.GOLD_DIM or {}; T.ARCANE = T.ARCANE or {}; T.TEXT = T.TEXT or {}; T.MUTED = T.MUTED or {}
	for i = 1, 3 do
		T.GOLD[i], T.ARCANE[i] = P.accent[i], P.accent[i]
		T.GOLD_DIM[i] = P.border[i]
		T.TEXT[i], T.MUTED[i] = P.text[i], P.dim[i]
	end
end

-- is a color pale? (then lettering on it must be dark: some themes have a silver or white accent)
function T.Pale(c) return (0.299 * c[1] + 0.587 * c[2] + 0.114 * c[3]) > 0.62 end
T.Refresh()
-- the lettering color on a filled (primary) button or a selected chip
function T.Ink()
	local i = T.P.ink
	return i[1], i[2], i[3]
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
-- Shapes: rounded rectangles and pills drawn sliced, so corners stay round at any size
---------------------------------------------------------------------------
local UI = MEDIA .. "UI\\"
T.UI = UI
local SHAPES = {
	r6 = { "r6_fill", "r6_line", 8 }, r10 = { "r10_fill", "r10_line", 12 }, pill = { "pill_fill", "pill_line", 12 },
	pill_s = { "pills_fill", "pills_line", 8 }, pill_xs = { "pillxs_fill", "pillxs_line", 4 },
}
local function slice(tex, shape, line)
	local sh = SHAPES[shape] or SHAPES.r6
	if tex.SetTextureSliceMargins then
		tex:SetTexture(UI .. (line and sh[2] or sh[1]))
		local m = sh[3]
		pcall(tex.SetTextureSliceMargins, tex, m, m, m, m)
		if tex.SetTextureSliceMode then pcall(tex.SetTextureSliceMode, tex, 0) end
	else
		tex:SetTexture(WHITE)
	end
	return tex
end
T.Slice = slice

-- a filled shape and its outline on a frame: obj.fill and obj.line, colored with :Set(fill, line)
-- fill/line are { role, alpha } or nil (hidden)
function T.Shape(frame, shape, layer, sub)
	local fill = slice(frame:CreateTexture(nil, layer or "BACKGROUND", nil, sub or 0), shape)
	fill:SetAllPoints()
	local line = slice(frame:CreateTexture(nil, layer or "BACKGROUND", nil, (sub or 0) + 1), shape, true)
	line:SetAllPoints()
	local obj = { fill = fill, line = line }
	function obj:Set(f, l)
		local P = T.P
		if f then local c = P[f[1]] or P.text; fill:SetVertexColor(c[1], c[2], c[3], f[2]); fill:Show() else fill:Hide() end
		if l then local c = P[l[1]] or P.border; line:SetVertexColor(c[1], c[2], c[3], l[2]); line:Show() else line:Hide() end
	end
	return obj
end

-- a line icon from Media\UI (i_<name>), tinted by role
function T.Icon(parent, name, size, role, layer)
	local tex = parent:CreateTexture(nil, layer or "ARTWORK")
	tex:SetSize(size or 16, size or 16)
	tex:SetTexture(UI .. "i_" .. name)
	if role then T.Paint(tex, function(t, P) local c = P[role] or P.dim; t:SetVertexColor(c[1], c[2], c[3], 1) end) end
	return tex
end

---------------------------------------------------------------------------
-- Surfaces
---------------------------------------------------------------------------
-- kind: "window" (a top-level window: rounded navy glass, thin outline, soft shadow),
--       "panel" (a card inside a window: a faint wash and an outline), "inset" (a well: a little darker),
--       "flat" (nothing: an area of the window itself)
function T.Glass(frame, kind)
	kind = kind or "panel"
	local deco = {}
	if kind == "flat" then return deco end
	if kind == "window" then
		-- a soft shadow under the window
		for i, a in ipairs({ 0.20, 0.12, 0.07, 0.04 }) do
			local sh = slice(frame:CreateTexture(nil, "BACKGROUND", nil, -8), "r10")
			sh:SetVertexColor(0, 0, 0, a)
			sh:SetPoint("TOPLEFT", -i * 2, i * 2 - 3)
			sh:SetPoint("BOTTOMRIGHT", i * 2, -i * 2 - 3)
		end
		local shape = T.Shape(frame, "r10", "BACKGROUND", -7)
		T.Paint(shape, function(o) o:Set({ "bg", 0.96 }, { "border", T.LINE_A }) end)
		deco.shape = shape
		-- the faint light along the top edge
		local top = frame:CreateTexture(nil, "BORDER", nil, 2)
		top:SetPoint("TOPLEFT", 10, -1); top:SetPoint("TOPRIGHT", -10, -1); top:SetHeight(1)
		T.Fill(top, "light", 0.08)
		return deco
	end
	local shape = T.Shape(frame, "r6", "BACKGROUND", -7)
	T.Paint(shape, function(o)
		if kind == "inset" then o:Set({ "inset", 0.55 }, { "border", T.LINE_A })
		else o:Set({ "plate", T.WASH_A }, { "border", T.LINE_A }) end
	end)
	deco.shape = shape
	return deco
end

-- a hairline divider
function T.Divider(parent, width)
	local f = CreateFrame("Frame", nil, parent)
	f:SetSize(width or 1, 1)
	local l = f:CreateTexture(nil, "ARTWORK")
	l:SetAllPoints()
	T.Fill(l, "border", T.LINE_A)
	return f
end
-- a 1px vertical line
function T.VLine(parent)
	local l = parent:CreateTexture(nil, "BORDER")
	l:SetWidth(1)
	T.Fill(l, "border", T.LINE_A)
	return l
end

-- kind: nil (body), "medium", "strong" (semibold), "title" (Cinzel: window titles, a mob's name),
-- "section" (Space Grotesk capitals: a heading inside a page), "label" (small capitals, faint: column
-- headers), "accent"/"gold", "muted"/"dim", "faint", "money" (gold),
-- or "num", "num-money", "num-dim", "num-faint", "num-accent", "num-good", "num-warn" (monospaced numbers)
local KIND_ROLE = { gold = "accent", accent = "accent", section = "text", label = "faint", muted = "dim", dim = "dim", faint = "faint",
	money = "money", good = "good", warn = "warn", bad = "bad", title = "text", strong = "text", medium = "text" }
-- Opt-in fitting for fixed-width labels. Keep the original value intact for
-- copying, UTF-8 and item links. Measure only on change, resize or repaint.
local dismissLineTip
function T.Refit(f)
 local base,face=f.fitBase,f.fitFace
 if not base then return end
 if f.fitSmall then f:SetFont(face,base,"");f.fitSmall=nil end
 local width=f.GetUnboundedStringWidth or f.GetStringWidth
 local room=f:GetWidth()
 local need=width(f) or 0
 if room>1 and need>room then
  local target=math.max(f.fitMin,math.floor((room-1)*base/need))
  if target<base then
   f:SetFont(face,target,"");f.fitSmall=true
   need=width(f) or 0
  end
 end
 f.clipped=room>0 and (need>room or (f.IsTruncated and f:IsTruncated())) or false
 if f.fitHit then f.fitHit:SetShown(f.clipped) end
 -- A recycled row can change while the pointer stays still.
 if f.tipOwner and f.tipOwner.tipOpen then dismissLineTip(f.tipOwner) end
end

dismissLineTip=function(owner)
 if owner.tipOpen and GameTooltip and GameTooltip.Hide and
   (not GameTooltip.IsOwned or GameTooltip:IsOwned(owner)) then GameTooltip:Hide() end
 owner.tipOpen=nil
end
-- A single owner can expose several clipped values without covering drag handles.
function T.LineTips(owner,lines)
 for _,line in ipairs(lines) do line.tipOwner=owner end
 owner:HookScript("OnEnter",function(b)
  if not GameTooltip or not GameTooltip.SetOwner or not GameTooltip.AddLine or not GameTooltip.Show then return end
  local shown=false
  for _,line in ipairs(lines) do
   if line.clipped and line:IsShown() then
    if not shown then GameTooltip:SetOwner(b,"ANCHOR_TOP");shown=true end
    GameTooltip:AddLine(line:GetText(),1,1,1,true)
   end
  end
  if shown then b.tipOpen=true;GameTooltip:Show() end
 end)
 owner:HookScript("OnLeave",dismissLineTip)
 owner:HookScript("OnHide",dismissLineTip)
end

function T.FitLine(parent,f,minimum)
 if f.fitMin then return f end
 f.fitMin=minimum
 if parent then
  local hit=CreateFrame("Frame",nil,parent)
  hit:SetAllPoints(f);hit:EnableMouse(true)
  if hit.SetMouseClickEnabled then hit:SetMouseClickEnabled(false) end
  T.LineTips(hit,{f})
  f.fitHit=hit
 end
 local set=f.SetText
 f.SetText=function(self,value)
  set(self,value);T.Refit(self)
 end
 painted[f](f,T.P)
 return f
end

-- Reuse the row's mouse target. Long text must not eat the selection click.
function T.FitRow(button,mark,...)
 local lines={...}
 for _,line in ipairs(lines) do T.FitLine(nil,line,10) end
 T.LineTips(button,lines)
 if mark then
  local rail=button:CreateTexture(nil,"ARTWORK")
  rail:SetPoint("TOPLEFT",0,-5);rail:SetSize(3,button:GetHeight()-10)
  T.Fill(rail,"accent",1);rail:Hide()
  local selectRow=button.SetSelected
  function button:SetSelected(value)
   local on=value and true or false
   if self:IsSelected()==on then return end
   selectRow(self,on);rail:SetShown(on)
  end
  button.selectionRail=rail
 end
end

-- Keep first-run and diagnostic actions reachable on small UI canvases.
function T.FitDialog(dialog)
 local function fit(f)
  if not f:IsShown() then return end
  local w,h=UIParent:GetWidth(),UIParent:GetHeight()
  if w<=0 or h<=0 then return end
  local scale=ns.db and ns.db.settings and ns.db.settings.windowScale or 1
  f:SetScale(math.min(scale,w/(f:GetWidth()+24),h/(f:GetHeight()+24)))
 end
 dialog:HookScript("OnShow",fit)
 ns.OptionalEvent(dialog,"DISPLAY_SIZE_CHANGED");ns.OptionalEvent(dialog,"UI_SCALE_CHANGED")
 dialog:HookScript("OnEvent",fit)
 fit(dialog)
end

function T.Text(parent, size, kind, layer)
	local fs = parent:CreateFontString(nil, layer or "ARTWORK")
	local num = type(kind) == "string" and kind:match("^num%-?(.*)$")
	local role = num and ((num ~= "" and KIND_ROLE[num]) or "text") or KIND_ROLE[kind] or "text"
	local function font()
		if num then return T.FONT_NUM end
		if kind == "title" then return T.FONT_TITLE end
		if kind == "section" then return T.FONT_SECTION end
		if kind == "strong" or kind == "label" then return T.FONT_BOLD end
		if kind == "medium" then return T.FONT_MEDIUM end
		return T.FONT
	end
	T.Paint(fs, function(f, P)
		local face=font()
		f:SetFont(face, size or 12, "")
		if f.fitMin then
			f.fitFace,f.fitBase,f.fitSmall=face,size or 12,nil
			T.Refit(f)
		end
		local c = P[role] or P.text
		f:SetTextColor(c[1], c[2], c[3])
	end)
	fs:SetShadowColor(0, 0, 0, T.light and 0 or 0.5)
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
	-- the game's upper() leaves accented letters alone: é -> É, ç -> Ç, ö -> Ö, œ -> Œ by hand
	local out = text:upper():gsub("\195([\160-\190])", function(c)
		if c == "\183" then return "\195" .. c end
		return "\195" .. string.char(c:byte() - 32)
	end):gsub("\197\147", "\197\146")
	out = out:gsub("|C(%x%x%x%x%x%x%x%x)", function(h) return "|c" .. h:lower() end)
	out = out:gsub("|T([^|]*)|T", "|T%1|t"):gsub("|R", "|r"):gsub("|N", "|n")
	return out
end

-- a section heading: Space Grotesk capitals
function T.Section(parent, size) return T.Text(parent, size or 12, "section") end

---------------------------------------------------------------------------
-- Buttons
---------------------------------------------------------------------------
-- variant: nil (a plain button: faint wash and outline), "primary" (light, dark lettering),
-- "ghost" (no plate until hovered), "nav" (a sidebar item with a line icon), "icon" (a square
-- with just an icon). icon: a line icon's name (Media\UI\i_<name>), shown before the label.
function T.Button(parent, text, w, h, variant, iconName)
	local b = CreateFrame("Button", nil, parent)
	b:SetSize(w or 100, h or 30)
	local shape = T.Shape(b, variant == "nav" and "r6" or "r6", "BACKGROUND")
	local nav = variant == "nav"
	local icon = b:CreateTexture(nil, "ARTWORK")
	icon:SetSize(nav and 16 or 14, nav and 16 or 14)
	icon:Hide()
	b.icon = icon
	if variant == "icon" then iconName = iconName or text; text = "" end

	local fs = b:CreateFontString(nil, "OVERLAY")
	fs:SetShadowColor(0, 0, 0, 0)
	b:SetFontString(fs)
	b:SetText(text or "")
	b.label = fs
	b.fontSize = nav and 13 or 12

	local hover, selected, pressed = false, false, false
	local gameIcon = false
	local function paint()
		local P = T.P
		local font = nav and T.FONT_MEDIUM or T.FONT_BOLD
		-- long words (translations) shrink to fit the button rather than spill over its edges
		-- a label that doesn't fit at 10 px drops the icon (not on the sidebar) before shrinking further
		if rawget(b, "hasIcon") and not nav then icon:Show() end
		local function fit()
			local iconW = icon:IsShown() and ((nav and 16 or 14) + (fs:GetText() ~= "" and 6 or 0)) or 0
			local size = b.fontSize
			local room = (b:GetWidth() or 0) - (nav and 44 or (rawget(b, "labelX") and (rawget(b, "labelX") + 6) or 16)) - (nav and 0 or iconW)
			fs:SetFont(font, size, "")
			while room > 0 and size > 8 and (fs:GetStringWidth() or 0) > room do size = size - 1; fs:SetFont(font, size, "") end
			return size, iconW
		end
		local size, iconW = fit()
		if size < 10 and icon:IsShown() and not nav and fs:GetText() ~= "" then
			icon:Hide()
			size, iconW = fit()
		end
		local tx, ic
		if variant == "primary" then
			shape:Set({ "btn", (hover and 1 or 0.92) }, { "btn", 1 })
			tx = { T.Ink() }
			ic = tx
		elseif variant == "ghost" or variant == "icon" then
			shape:Set((hover or selected) and { "plate", selected and 0.08 or 0.06 } or nil, nil)
			tx = (hover or selected) and P.text or P.dim
			ic = tx
		elseif nav then
			shape:Set(selected and { "plate", 0.08 } or (hover and { "plate", 0.04 } or nil), nil)
			tx = (selected or hover) and P.text or P.dim
			ic = selected and P.text or (hover and P.dim or P.faint)
		else
			shape:Set({ "plate", selected and 0.12 or (hover and 0.08 or T.WASH_A) }, { "border", selected and 0.6 or (hover and 0.36 or T.LINE_A) })
			tx = P.text
			ic = P.dim
		end
		fs:SetTextColor(tx[1], tx[2], tx[3])
		if not gameIcon then icon:SetVertexColor(ic[1], ic[2], ic[3], 1) end
		-- label (and icon) placement
		local dy = pressed and -1 or 0
		fs:ClearAllPoints()
		icon:ClearAllPoints()
		if nav then
			icon:SetPoint("LEFT", 12, dy)
			fs:SetPoint("LEFT", 38, dy)
		elseif rawget(b, "labelX") then
			local lx = rawget(b, "labelX")
			if icon:IsShown() then icon:SetPoint("LEFT", lx, dy); fs:SetPoint("LEFT", icon, "RIGHT", 6, 0)
			else fs:SetPoint("LEFT", lx, dy) end
		elseif icon:IsShown() then
			local total = iconW + (fs:GetStringWidth() or 0)
			icon:SetPoint("LEFT", b, "CENTER", -total / 2, dy)
			fs:SetPoint("LEFT", icon, "RIGHT", fs:GetText() ~= "" and 6 or 0, 0)
		else
			fs:SetPoint("CENTER", 0, dy)
		end
	end
	b:HookScript("OnEnter", function() hover = true; paint() end)
	b:HookScript("OnLeave", function() hover = false; pressed = false; paint() end)
	b:HookScript("OnSizeChanged", function() paint() end) -- re-fit the label when the button grows or shrinks
	b:SetScript("OnMouseDown", function() if b:IsEnabled() then pressed = true; paint() end end)
	b:SetScript("OnMouseUp", function() pressed = false; paint() end)
	b:SetScript("OnDisable", function() b:SetAlpha(0.4) end)
	b:SetScript("OnEnable", function() b:SetAlpha(1) end)
	function b:SetSelected(on) selected = on and true or false; paint() end
	function b:IsSelected() return selected end
	local setText = b.SetText
	function b:SetText(t) setText(self, t); paint() end
	-- a line icon by name, or any game texture (shown in its own colours)
	function b:SetIcon(tex)
		if not tex then icon:Hide(); b.hasIcon = false; paint(); return end
		gameIcon = tex:find("[\\/]") ~= nil
		icon:SetTexture(gameIcon and tex or (UI .. "i_" .. tex))
		if gameIcon then icon:SetVertexColor(1, 1, 1, 1); icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) else icon:SetTexCoord(0, 1, 0, 1) end
		icon:Show()
		b.hasIcon = true
		paint()
	end
	if iconName then b:SetIcon(iconName) end
	T.Paint(b, paint)
	return b
end

-- a pill: a filter, or one choice among a few; selected = filled light with dark lettering.
-- w nil: as wide as its label
function T.Chip(parent, text, w, h)
	local b = CreateFrame("Button", nil, parent)
	h = h or 26
	b:SetHeight(h)
	local shape = T.Shape(b, "pill", "BACKGROUND")
	local fs = b:CreateFontString(nil, "OVERLAY")
	fs:SetPoint("CENTER", 0, 0)
	b:SetFontString(fs)
	b.label = fs
	b.fontSize = 12
	local hover, selected = false, false
	local fixedW = w
	local function paint()
		local P = T.P
		fs:SetFont(T.FONT_MEDIUM, b.fontSize, "")
		if fixedW then
			b:SetWidth(fixedW)
			local size = b.fontSize
			while size > 8 and (fs:GetStringWidth() or 0) > fixedW - 14 do size = size - 1; fs:SetFont(T.FONT_MEDIUM, size, "") end
		else
			b:SetWidth(math.floor((fs:GetStringWidth() or 0) + 26 + 0.5))
		end
		if selected then
			shape:Set({ "btn", hover and 1 or 0.94 }, { "btn", 1 })
			fs:SetTextColor(T.Ink())
		else
			shape:Set({ "plate", hover and 0.08 or T.WASH_A }, { "border", hover and 0.4 or T.LINE_A })
			local c = hover and P.text or P.dim
			fs:SetTextColor(c[1], c[2], c[3])
		end
	end
	b:HookScript("OnEnter", function() hover = true; paint() end)
	b:HookScript("OnLeave", function() hover = false; paint() end)
	b:SetScript("OnDisable", function() b:SetAlpha(0.4) end)
	b:SetScript("OnEnable", function() b:SetAlpha(1) end)
	function b:SetSelected(on) selected = on and true or false; paint() end
	function b:IsSelected() return selected end
	local setText = b.SetText
	function b:SetText(t) setText(self, t); paint() end
	b:SetText(text or "")
	T.Paint(b, paint)
	return b
end

-- a row of chips side by side, from left (or right) of an anchor point; returns the chips
function T.ChipRow(parent, list, gap)
	local out = {}
	for i, text in ipairs(list) do
		out[i] = T.Chip(parent, text)
		if i > 1 then out[i]:SetPoint("LEFT", out[i - 1], "RIGHT", gap or 6, 0) end
	end
	return out
end

---------------------------------------------------------------------------
-- Toggle switch (a CheckButton underneath: GetChecked / SetChecked / OnClick work as usual)
-- sub: a second, smaller line under the label
---------------------------------------------------------------------------
function T.Check(parent, label, size, sub)
	local cb = CreateFrame("CheckButton", nil, parent)
	cb:SetSize(30, 17)
	local track = T.Shape(cb, "pill_s", "BACKGROUND")
	local knob = cb:CreateTexture(nil, "ARTWORK")
	knob:SetSize(11, 11)
	knob:SetTexture(UI .. "dot")
	local fs = T.Text(cb, 13, "medium")
	fs:SetPoint("TOPLEFT", cb, "TOPRIGHT", 10, 1)
	fs:SetJustifyH("LEFT")
	fs:SetText(label or "")
	cb.label = fs
	if sub then
		local s2 = T.Text(cb, 11, "faint")
		s2:SetPoint("TOPLEFT", fs, "BOTTOMLEFT", 0, -2)
		s2:SetJustifyH("LEFT")
		s2:SetText(sub)
		cb.sub = s2
	end
	cb:SetHitRectInsets(0, -(fs:GetStringWidth() + 14), -3, -3)

	local hover = false
	local function paint()
		local P = T.P
		local on = cb:GetChecked()
		if on then
			track:Set({ "btn", 0.95 }, { "btn", 1 })
			knob:SetVertexColor(T.Ink())
		else
			track:Set({ "plate", hover and 0.08 or T.WASH_A }, { "border", hover and 0.45 or T.LINE_A + 0.06 })
			knob:SetVertexColor(P.faint[1], P.faint[2], P.faint[3], 1)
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

-- a checkbox (a CheckButton): a small rounded square, blue with a check when on
function T.Box(parent, size)
	local cb = CreateFrame("CheckButton", nil, parent)
	size = size or 14
	cb:SetSize(size, size)
	local box = cb:CreateTexture(nil, "BACKGROUND")
	box:SetAllPoints()
	box:SetTexture(UI .. "box")
	local tick = cb:CreateTexture(nil, "ARTWORK")
	tick:SetPoint("TOPLEFT", 1, -1); tick:SetPoint("BOTTOMRIGHT", -1, 1)
	tick:SetTexture(UI .. "check")
	local function paint()
		local P = T.P
		local on = cb:GetChecked()
		box:SetTexture(UI .. (on and "box_on" or "box"))
		if on then box:SetVertexColor(P.accent[1], P.accent[2], P.accent[3], 1) else box:SetVertexColor(P.dim[1], P.dim[2], P.dim[3], 0.8) end
		tick:SetShown(on and true or false)
		tick:SetVertexColor(1, 1, 1, 1)
	end
	local orig = cb.SetChecked
	cb.SetChecked = function(self, v) orig(self, v); paint() end
	cb:SetScript("PostClick", paint)
	T.Paint(cb, paint)
	return cb
end

---------------------------------------------------------------------------
-- Text field with a search icon
---------------------------------------------------------------------------
function T.SearchBox(parent, w, h, placeholder)
	local eb = CreateFrame("EditBox", nil, parent)
	eb:SetSize(w, h or 30)
	eb:SetAutoFocus(false)
	eb:EnableMouse(true)
	eb:SetTextInsets(30, 22, 0, 0)
	local shape = T.Shape(eb, "r6", "BACKGROUND")
	local icon = T.Icon(eb, "search", 14, nil)
	icon:SetPoint("LEFT", 10, 0)
	local ph = T.Text(eb, 12, "faint")
	ph:SetPoint("LEFT", 30, 0)
	ph:SetPoint("RIGHT", eb, "RIGHT", -22, 0)
	ph:SetJustifyH("LEFT")
	ph:SetWordWrap(false)
	ph:SetText(placeholder or L["Search..."])
	local clear = CreateFrame("Button", nil, eb)
	clear:SetSize(20, 20)
	clear:SetPoint("RIGHT", -4, 0)
	local cx = T.Icon(clear, "x", 12, "dim")
	cx:SetPoint("CENTER")
	clear:SetScript("OnClick", function() eb:SetText(""); eb:ClearFocus() end)
	clear:SetScript("OnEnter", function() cx:SetVertexColor(T.C("text")) end)
	clear:SetScript("OnLeave", function() cx:SetVertexColor(T.C("dim")) end)
	local function paint()
		local P = T.P
		eb:SetFont(T.FONT, 12, "")
		eb:SetTextColor(P.text[1], P.text[2], P.text[3])
		local focus = eb:HasFocus()
		shape:Set({ "plate", focus and 0.07 or T.WASH_A }, { "border", focus and 0.55 or T.LINE_A })
		icon:SetVertexColor(P.faint[1], P.faint[2], P.faint[3])
		local empty = eb:GetText() == ""
		ph:SetShown(empty and not focus)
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
	eb:SetSize(w, h or 26)
	eb:SetAutoFocus(false)
	eb:SetTextInsets(8, 8, 0, 0)
	local shape = T.Shape(eb, "r6", "BACKGROUND")
	T.Paint(eb, function(e, P)
		e:SetFont(T.FONT_NUM, 11, "")
		e:SetTextColor(P.text[1], P.text[2], P.text[3])
		shape:Set({ "inset", 0.6 }, { "border", T.LINE_A })
	end)
	eb:SetScript("OnEscapePressed", eb.ClearFocus)
	return eb
end

---------------------------------------------------------------------------
-- List row highlight / selection (call on a Button row): a rounded plate when hovered or selected
---------------------------------------------------------------------------
function T.RowStyle(row)
	local hl = slice(row:CreateTexture(nil, "BACKGROUND"), "r6")
	hl:SetAllPoints()
	T.Paint(hl, function(t, P) t:SetVertexColor(1, 1, 1, 0.04) end)
	row:SetHighlightTexture(hl)
	local sel = T.Shape(row, "r6", "BACKGROUND", 1)
	T.Paint(sel, function(o) o:Set({ "plate", 0.07 }, { "border", T.LINE_A }) end)
	-- row.sel:SetShown / row.bar:SetShown, as before (the bar is gone: the outline marks the selection)
	local proxy = {}
	function proxy:SetShown(v) sel.fill:SetShown(v); sel.line:SetShown(v) end
	function proxy:Show() self:SetShown(true) end
	function proxy:Hide() self:SetShown(false) end
	function proxy:IsShown() return sel.fill:IsShown() end
	local bar = { SetShown = function() end, Show = function() end, Hide = function() end, IsShown = function() return false end }
	proxy:Hide()
	row.sel, row.bar = proxy, bar
	return proxy, bar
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
	T.Fill(track, "light", 0.04)
	local thumb = bar:CreateTexture(nil, "ARTWORK")
	thumb:SetSize(4, 36)
	T.Fill(thumb, "light", 0.22)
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
-- Window shell: rounded glass, a header with the emblem, title (and a subtitle), close button, drag
---------------------------------------------------------------------------
T.HEADER_H = 52
function T.Window(name, w, h, title, subtitle)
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

	-- with Fantasy Glass UI's theme chosen (Settings > Advanced), it dresses the window (its rim,
	-- corners and Starcut); otherwise the Frosted HUD glass
	local dressed = T.UsesFGUI() and ns.FGUIStyle and ns.FGUIStyle(f)
	if not dressed then T.Glass(f, "window") end

	local icon = f:CreateTexture(nil, "ARTWORK")
	icon:SetSize(26, 26)
	icon:SetPoint("TOPLEFT", 16, -13)
	icon:SetTexture(UI .. "emblem")
	f.emblem = icon
	local t = T.Text(f, 17, "title")
	t:SetJustifyH("LEFT")
	t:SetWordWrap(false)
	f.title = t
	local sub = T.Text(f, 12, "faint")
	sub:SetJustifyH("LEFT")
	sub:SetWordWrap(false)
	sub:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -1)
	f.subtitle = sub
	-- the title sits in the middle of the header, or a little higher with a subtitle under it
	function f:SetSubtitle(text)
		sub:SetText(text or "")
		sub:SetShown(text ~= nil and text ~= "" and t:IsShown())
		t:ClearAllPoints()
		if text and text ~= "" then t:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, 5) else t:SetPoint("LEFT", icon, "RIGHT", 10, 0) end
	end
	t:SetText(title or "")
	f:SetSubtitle(subtitle)
	local div = T.Divider(f, w - 2)
	div:SetPoint("TOPLEFT", 1, -T.HEADER_H)
	div:SetPoint("TOPRIGHT", -1, -T.HEADER_H)
	f.headerLine = div

	local close = T.Button(f, "x", 28, 28, "icon")
	close.icon:SetSize(16, 16)
	close:SetPoint("TOPRIGHT", -12, -12)
	close:SetScript("OnClick", function() f:Hide() end)
	f.close = close
	if name then tinsert(UISpecialFrames, name) end
	return f
end
