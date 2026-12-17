-- Fantasy Glass Spotter: "fantasy glass" theme
-- Smoky indigo glass panels with a gold frame, a faint arcane inner edge,
-- a reflective sheen and gem corners. Built only from plain textures, so it
-- needs no art files and no Blizzard templates.

local ADDON, ns = ...
local T = {}
ns.Theme = T

T.FONT_TITLE = "Fonts\\MORPHEUS.TTF"
T.FONT = "Fonts\\FRIZQT__.TTF"
T.GOLD = { 0.95, 0.78, 0.42 }
T.GOLD_DIM = { 0.62, 0.50, 0.28 }
T.ARCANE = { 0.55, 0.78, 1.00 }
T.TEXT = { 0.92, 0.90, 0.84 }
T.MUTED = { 0.60, 0.62, 0.70 }

local WHITE = "Interface\\Buttons\\WHITE8x8"

local function color(r, g, b, a)
	if CreateColor then return CreateColor(r, g, b, a) end
	return { r = r, g = g, b = b, a = a }
end

-- vertical: bottom color -> top color. horizontal: left -> right.
function T.Gradient(tex, orient, r1, g1, b1, a1, r2, g2, b2, a2)
	tex:SetTexture(WHITE)
	local ok = tex.SetGradient and pcall(tex.SetGradient, tex, orient, color(r1, g1, b1, a1), color(r2, g2, b2, a2))
	if not ok then
		tex:SetColorTexture((r1 + r2) / 2, (g1 + g2) / 2, (b1 + b2) / 2, (a1 + a2) / 2)
	end
	return tex
end

-- four 1px lines, inset from the frame's edge
function T.Edge(frame, layer, sub, r, g, b, a, inset, size)
	inset, size = inset or 0, size or 1
	local lines = {}
	for i = 1, 4 do
		local t = frame:CreateTexture(nil, layer, nil, sub or 0)
		t:SetColorTexture(r, g, b, a)
		lines[i] = t
	end
	lines[1]:SetPoint("TOPLEFT", inset, -inset); lines[1]:SetPoint("TOPRIGHT", -inset, -inset); lines[1]:SetHeight(size)
	lines[2]:SetPoint("BOTTOMLEFT", inset, inset); lines[2]:SetPoint("BOTTOMRIGHT", -inset, inset); lines[2]:SetHeight(size)
	lines[3]:SetPoint("TOPLEFT", inset, -inset); lines[3]:SetPoint("BOTTOMLEFT", inset, inset); lines[3]:SetWidth(size)
	lines[4]:SetPoint("TOPRIGHT", -inset, -inset); lines[4]:SetPoint("BOTTOMRIGHT", -inset, inset); lines[4]:SetWidth(size)
	function lines:SetColor(r2, g2, b2, a2) for _, l in ipairs(self) do l:SetColorTexture(r2, g2, b2, a2) end end
	return lines
end

local function gem(frame, point, x, y, size)
	local g = frame:CreateTexture(nil, "OVERLAY", nil, 6)
	g:SetTexture(WHITE)
	g:SetVertexColor(T.GOLD[1], T.GOLD[2], T.GOLD[3], 1)
	g:SetSize(size, size)
	g:SetPoint("CENTER", frame, point, x, y)
	if g.SetRotation then pcall(g.SetRotation, g, math.rad(45)) end
	local core = frame:CreateTexture(nil, "OVERLAY", nil, 7)
	core:SetTexture(WHITE)
	core:SetVertexColor(T.ARCANE[1], T.ARCANE[2], T.ARCANE[3], 1)
	core:SetSize(size * 0.45, size * 0.45)
	core:SetPoint("CENTER", g, "CENTER")
	if core.SetRotation then pcall(core.SetRotation, core, math.rad(45)) end
end

-- kind: "window" (full frame, gems, glow), "panel" (sub-panel), "inset" (wells, inputs)
function T.Glass(frame, kind)
	kind = kind or "panel"
	local deco = {}
	if kind == "window" then
		-- soft arcane glow behind the window
		for i, a in ipairs({ 0.10, 0.06, 0.03 }) do
			local g = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
			g:SetColorTexture(0.35, 0.5, 1, a)
			g:SetPoint("TOPLEFT", -i * 3, i * 3)
			g:SetPoint("BOTTOMRIGHT", i * 3, -i * 3)
		end
	end
	local bg = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
	bg:SetAllPoints()
	if kind == "inset" then
		T.Gradient(bg, "VERTICAL", 0.02, 0.03, 0.07, 0.80, 0.04, 0.05, 0.11, 0.80)
	elseif kind == "window" then
		T.Gradient(bg, "VERTICAL", 0.03, 0.035, 0.09, 0.90, 0.09, 0.10, 0.22, 0.86)
	else
		T.Gradient(bg, "VERTICAL", 0.05, 0.06, 0.13, 0.55, 0.10, 0.12, 0.25, 0.50)
	end
	deco.bg = bg

	-- glass sheen on the upper part
	local sheen = frame:CreateTexture(nil, "BACKGROUND", nil, -6)
	sheen:SetPoint("TOPLEFT", 1, -1)
	sheen:SetPoint("TOPRIGHT", -1, -1)
	sheen:SetPoint("BOTTOM", frame, "CENTER", 0, kind == "inset" and 0 or 10)
	T.Gradient(sheen, "VERTICAL", 1, 1, 1, 0, 1, 1, 1, kind == "inset" and 0.03 or 0.07)

	if kind == "inset" then
		deco.border = T.Edge(frame, "BORDER", 0, 0.45, 0.55, 0.85, 0.35)
	else
		deco.border = T.Edge(frame, "BORDER", 0, T.GOLD[1], T.GOLD[2], T.GOLD[3], kind == "window" and 0.95 or 0.55)
		deco.inner = T.Edge(frame, "BORDER", 1, T.ARCANE[1], T.ARCANE[2], T.ARCANE[3], 0.22, 3)
	end
	if kind == "window" then
		gem(frame, "TOPLEFT", 0, 0, 9)
		gem(frame, "TOPRIGHT", 0, 0, 9)
		gem(frame, "BOTTOMLEFT", 0, 0, 9)
		gem(frame, "BOTTOMRIGHT", 0, 0, 9)
	end
	return deco
end

-- a gold line that fades out at both ends
function T.Divider(parent, width)
	local f = CreateFrame("Frame", nil, parent)
	f:SetSize(width, 1)
	local l = f:CreateTexture(nil, "ARTWORK")
	l:SetPoint("LEFT"); l:SetPoint("RIGHT", f, "CENTER"); l:SetHeight(1)
	T.Gradient(l, "HORIZONTAL", T.GOLD[1], T.GOLD[2], T.GOLD[3], 0, T.GOLD[1], T.GOLD[2], T.GOLD[3], 0.9)
	local r = f:CreateTexture(nil, "ARTWORK")
	r:SetPoint("LEFT", f, "CENTER"); r:SetPoint("RIGHT"); r:SetHeight(1)
	T.Gradient(r, "HORIZONTAL", T.GOLD[1], T.GOLD[2], T.GOLD[3], 0.9, T.GOLD[1], T.GOLD[2], T.GOLD[3], 0)
	return f
end

function T.Text(parent, size, kind, layer)
	local fs = parent:CreateFontString(nil, layer or "ARTWORK")
	if kind == "title" then
		fs:SetFont(T.FONT_TITLE, size or 18, "")
		fs:SetTextColor(T.GOLD[1], T.GOLD[2], T.GOLD[3])
		fs:SetShadowColor(0, 0, 0, 1)
		fs:SetShadowOffset(1, -1)
	else
		fs:SetFont(T.FONT, size or 12, "")
		local c = kind == "muted" and T.MUTED or (kind == "gold" and T.GOLD or T.TEXT)
		fs:SetTextColor(c[1], c[2], c[3])
		fs:SetShadowColor(0, 0, 0, 0.9)
		fs:SetShadowOffset(1, -1)
	end
	return fs
end

---------------------------------------------------------------------------
-- Button
---------------------------------------------------------------------------
function T.Button(parent, text, w, h)
	local b = CreateFrame("Button", nil, parent)
	b:SetSize(w or 100, h or 24)
	local bg = b:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints()
	T.Gradient(bg, "VERTICAL", 0.05, 0.06, 0.14, 0.85, 0.14, 0.16, 0.32, 0.85)
	local glow = b:CreateTexture(nil, "BACKGROUND", nil, 1)
	glow:SetAllPoints()
	T.Gradient(glow, "VERTICAL", 0.25, 0.45, 1, 0.35, 0.4, 0.6, 1, 0.05)
	glow:Hide()
	local sheen = b:CreateTexture(nil, "BACKGROUND", nil, 2)
	sheen:SetPoint("TOPLEFT", 1, -1); sheen:SetPoint("TOPRIGHT", -1, -1); sheen:SetHeight((h or 24) / 2)
	T.Gradient(sheen, "VERTICAL", 1, 1, 1, 0, 1, 1, 1, 0.09)
	local border = T.Edge(b, "BORDER", 0, T.GOLD_DIM[1], T.GOLD_DIM[2], T.GOLD_DIM[3], 0.9)
	local accent = b:CreateTexture(nil, "ARTWORK")
	accent:SetPoint("TOPLEFT", 1, -1); accent:SetPoint("BOTTOMLEFT", 1, 1); accent:SetWidth(3)
	accent:SetColorTexture(T.ARCANE[1], T.ARCANE[2], T.ARCANE[3], 1)
	accent:Hide()

	local fs = T.Text(b, 12, "gold")
	fs:SetPoint("CENTER", 0, 0)
	b:SetFontString(fs)
	b:SetText(text or "")

	local hover, selected = false, false
	local function paint()
		local lit = hover or selected
		glow:SetShown(lit)
		accent:SetShown(selected)
		if selected then
			border:SetColor(T.ARCANE[1], T.ARCANE[2], T.ARCANE[3], 0.95)
			fs:SetTextColor(1, 1, 1)
		elseif hover then
			border:SetColor(T.GOLD[1], T.GOLD[2], T.GOLD[3], 1)
			fs:SetTextColor(1, 0.92, 0.7)
		else
			border:SetColor(T.GOLD_DIM[1], T.GOLD_DIM[2], T.GOLD_DIM[3], 0.9)
			fs:SetTextColor(T.GOLD[1], T.GOLD[2], T.GOLD[3])
		end
	end
	b:HookScript("OnEnter", function() hover = true; paint() end)
	b:HookScript("OnLeave", function() hover = false; paint() end)
	b:SetScript("OnMouseDown", function() if b:IsEnabled() then fs:SetPoint("CENTER", 1, -1) end end)
	b:SetScript("OnMouseUp", function() fs:SetPoint("CENTER", 0, 0) end)
	b:SetScript("OnDisable", function() b:SetAlpha(0.4) end)
	b:SetScript("OnEnable", function() b:SetAlpha(1) end)
	function b:SetSelected(on) selected = on and true or false; paint() end
	b.label = fs
	paint()
	return b
end

---------------------------------------------------------------------------
-- Checkbox
---------------------------------------------------------------------------
function T.Check(parent, label, size)
	size = size or 16
	local cb = CreateFrame("CheckButton", nil, parent)
	cb:SetSize(size, size)
	local bg = cb:CreateTexture(nil, "BACKGROUND")
	bg:SetAllPoints()
	T.Gradient(bg, "VERTICAL", 0.02, 0.03, 0.07, 0.9, 0.08, 0.09, 0.18, 0.9)
	local border = T.Edge(cb, "BORDER", 0, T.GOLD_DIM[1], T.GOLD_DIM[2], T.GOLD_DIM[3], 1)
	local mark = cb:CreateTexture(nil, "ARTWORK")
	mark:SetPoint("TOPLEFT", 3, -3)
	mark:SetPoint("BOTTOMRIGHT", -3, 3)
	T.Gradient(mark, "VERTICAL", 0.3, 0.55, 1, 1, 0.7, 0.9, 1, 1)
	cb:SetCheckedTexture(mark)
	local fs = T.Text(cb, 12)
	fs:SetPoint("LEFT", cb, "RIGHT", 6, 0)
	fs:SetText(label or "")
	cb.label = fs
	cb:SetHitRectInsets(0, -(fs:GetStringWidth() + 10), 0, 0)
	cb:HookScript("OnEnter", function() border:SetColor(T.GOLD[1], T.GOLD[2], T.GOLD[3], 1) end)
	cb:HookScript("OnLeave", function() border:SetColor(T.GOLD_DIM[1], T.GOLD_DIM[2], T.GOLD_DIM[3], 1) end)
	return cb
end

---------------------------------------------------------------------------
-- Search box
---------------------------------------------------------------------------
function T.SearchBox(parent, w, h, placeholder)
	local eb = CreateFrame("EditBox", nil, parent)
	eb:SetSize(w, h or 22)
	eb:SetAutoFocus(false)
	eb:EnableMouse(true)
	eb:SetFont(T.FONT, 12, "")
	eb:SetTextColor(T.TEXT[1], T.TEXT[2], T.TEXT[3])
	eb:SetTextInsets(22, 20, 0, 0)
	T.Glass(eb, "inset")
	local border = T.Edge(eb, "BORDER", 2, T.GOLD_DIM[1], T.GOLD_DIM[2], T.GOLD_DIM[3], 0.8)
	local icon = eb:CreateTexture(nil, "ARTWORK")
	icon:SetSize(13, 13)
	icon:SetPoint("LEFT", 6, 0)
	icon:SetTexture("Interface\\Common\\UI-Searchbox-Icon")
	icon:SetVertexColor(T.GOLD[1], T.GOLD[2], T.GOLD[3])
	local ph = T.Text(eb, 12, "muted")
	ph:SetPoint("LEFT", 22, 0)
	ph:SetText(placeholder or "Search...")
	local clear = CreateFrame("Button", nil, eb)
	clear:SetSize(16, 16)
	clear:SetPoint("RIGHT", -3, 0)
	local cx = T.Text(clear, 13, "muted")
	cx:SetPoint("CENTER")
	cx:SetText("x")
	clear:SetScript("OnClick", function() eb:SetText(""); eb:ClearFocus() end)
	clear:SetScript("OnEnter", function() cx:SetTextColor(1, 1, 1) end)
	clear:SetScript("OnLeave", function() cx:SetTextColor(T.MUTED[1], T.MUTED[2], T.MUTED[3]) end)
	local function update()
		local empty = eb:GetText() == ""
		ph:SetShown(empty and not eb:HasFocus())
		clear:SetShown(not empty)
	end
	eb:HookScript("OnTextChanged", update)
	eb:HookScript("OnEditFocusGained", function() border:SetColor(T.ARCANE[1], T.ARCANE[2], T.ARCANE[3], 1); update() end)
	eb:HookScript("OnEditFocusLost", function() border:SetColor(T.GOLD_DIM[1], T.GOLD_DIM[2], T.GOLD_DIM[3], 0.8); update() end)
	eb:SetScript("OnEscapePressed", eb.ClearFocus)
	update()
	return eb
end

---------------------------------------------------------------------------
-- Scroll area with a slim gold scrollbar and mouse wheel
---------------------------------------------------------------------------
function T.Scroll(parent, contentWidth, step)
	step = step or 40
	local scroll = CreateFrame("ScrollFrame", nil, parent)
	local content = CreateFrame("Frame", nil, scroll)
	content:SetSize(contentWidth, 1)
	scroll:SetScrollChild(content)

	local bar = CreateFrame("Slider", nil, parent)
	bar:SetOrientation("VERTICAL")
	bar:SetWidth(6)
	bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 4, 0)
	bar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 4, 0)
	local track = bar:CreateTexture(nil, "BACKGROUND")
	track:SetPoint("TOP"); track:SetPoint("BOTTOM"); track:SetWidth(2)
	track:SetColorTexture(T.GOLD_DIM[1], T.GOLD_DIM[2], T.GOLD_DIM[3], 0.35)
	local thumb = bar:CreateTexture(nil, "ARTWORK")
	thumb:SetSize(6, 34)
	T.Gradient(thumb, "VERTICAL", T.GOLD_DIM[1], T.GOLD_DIM[2], T.GOLD_DIM[3], 1, T.GOLD[1], T.GOLD[2], T.GOLD[3], 1)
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
-- Window shell: glass frame, ornate title, divider, close button, drag
---------------------------------------------------------------------------
function T.Window(name, w, h, title)
	local f = CreateFrame("Frame", name, UIParent)
	f:SetSize(w, h)
	f:SetPoint("CENTER")
	f:SetFrameStrata("HIGH")
	f:SetMovable(true)
	f:EnableMouse(true)
	f:SetClampedToScreen(true)
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", f.StartMoving)
	f:SetScript("OnDragStop", f.StopMovingOrSizing)
	T.Glass(f, "window")

	local icon = f:CreateTexture(nil, "ARTWORK")
	icon:SetSize(24, 24)
	icon:SetPoint("TOPLEFT", 10, -7)
	icon:SetTexture(ns.LOGO)
	local t = T.Text(f, 20, "title")
	t:SetPoint("LEFT", icon, "RIGHT", 6, -1)
	t:SetText(title or "")
	f.title = t
	local div = T.Divider(f, w - 24)
	div:SetPoint("TOPLEFT", 12, -36)
	div:SetPoint("TOPRIGHT", -12, -36)

	local close = CreateFrame("Button", nil, f)
	close:SetSize(22, 22)
	close:SetPoint("TOPRIGHT", -8, -8)
	local cx = T.Text(close, 16, "gold")
	cx:SetPoint("CENTER", 0, 1)
	cx:SetText("x")
	close:SetScript("OnEnter", function() cx:SetTextColor(T.ARCANE[1], T.ARCANE[2], T.ARCANE[3]) end)
	close:SetScript("OnLeave", function() cx:SetTextColor(T.GOLD[1], T.GOLD[2], T.GOLD[3]) end)
	close:SetScript("OnClick", function() f:Hide() end)
	if name then tinsert(UISpecialFrames, name) end
	return f
end
