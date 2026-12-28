-- Fantasy Glass Spotter: glass map markers (art: Media\Pins, drawn by tools/pins.py)
-- A dark glass disc with a tinted rim: a mob's mark (or a small gem) inside, a crown for elites,
-- sparkles for rares; herbs, ore and chests show their item inside a green circle, a copper diamond or a
-- gold square (shape and colour both, for colour-blind players).
-- Used by the world map and minimap; "Glass map markers" off in Settings brings back the plain icons.

local ADDON, ns = ...

local P = {}
ns.PinArt = P

local DIR = "Interface\\AddOns\\FantasyGlassSpotter\\Media\\Pins\\"
local SILVER = { 0.82, 0.85, 0.92 }
local ELITE = { 0.95, 0.75, 0.35 }
local RARE = { 0.62, 0.82, 1.00 }
P.KIND_COLOR = { herb = { 0.50, 0.90, 0.50 }, ore = { 0.95, 0.65, 0.40 }, chest = { 0.95, 0.80, 0.40 } }
P.SCALE = 1.35            -- glass markers are drawn this much larger than the plain icons

local markColors = {}
local function markColor(mark)
	local c = markColors[mark]
	if c then return c end
	local hex = ns.ICON_COLORS and ns.ICON_COLORS[mark]
	if not hex then return SILVER end
	c = { tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255 }
	markColors[mark] = c
	return c
end

function P.On()
	return not (ns.db and ns.db.settings.glassPins == false)
end

-- the glass layers, made once per pin
local function build(pin)
	if rawget(pin, "gBase") then return end
	pin.gGlow = pin:CreateTexture(nil, "ARTWORK", nil, 0)
	pin.gGlow:SetTexture(DIR .. "glow")
	pin.gGlow:SetBlendMode("ADD")
	pin.gGlow:SetPoint("CENTER")
	pin.gBase = pin:CreateTexture(nil, "ARTWORK", nil, 1)
	pin.gBase:SetTexture(DIR .. "base")
	pin.gBase:SetAllPoints()
	pin.gIcon = pin:CreateTexture(nil, "ARTWORK", nil, 2)       -- an item, rounded
	pin.gIcon:SetAllPoints()
	if type(pin.CreateMaskTexture) == "function" and type(pin.gIcon.AddMaskTexture) == "function" then
		local m = pin:CreateMaskTexture()
		m:SetTexture(DIR .. "mask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
		m:SetAllPoints()
		pin.gIcon:AddMaskTexture(m)
		pin.gMasked = true
	end
	pin.gMark = pin:CreateTexture(nil, "ARTWORK", nil, 2)       -- a mob's mark or the gem
	pin.gMark:SetPoint("CENTER")
	pin.gRim = pin:CreateTexture(nil, "ARTWORK", nil, 3)
	pin.gRim:SetAllPoints()
end

local function showGlass(pin, on)
	local tex, border = rawget(pin, "tex"), rawget(pin, "border")
	if tex then tex:SetShown(not on) end
	if border then border:SetShown(not on) end
	if rawget(pin, "gBase") then
		pin.gBase:SetShown(on); pin.gRim:SetShown(on)
		if not on then pin.gIcon:Hide(); pin.gMark:Hide(); pin.gGlow:Hide() end
	end
end

-- a mob's marker; size is the pin's size, mark its raid mark (nil: not marked), class its rank
function P.Mob(pin, size, mark, class)
	build(pin)
	showGlass(pin, true)
	local rare = class == "rare" or class == "rareelite"
	local elite = class == "elite" or class == "rareelite" or class == "worldboss"
	pin.gRim:SetTexture(DIR .. (rare and "rim_rare" or elite and "rim_elite" or "rim"))
	local c = mark and markColor(mark) or (rare and RARE) or (elite and ELITE) or SILVER
	pin.gRim:SetVertexColor(c[1], c[2], c[3])
	pin.gIcon:Hide()
	pin.gMark:SetTexture(mark and (ns.ICON_PATH .. mark) or (DIR .. "gem"))
	local g = mark and 0.56 or 0.44
	pin.gMark:SetSize(size * g, size * g)
	pin.gMark:Show()
	if mark then
		pin.gGlow:SetSize(size * 1.7, size * 1.7)
		pin.gGlow:SetVertexColor(c[1], c[2], c[3], 0.35)
		pin.gGlow:Show()
	else
		pin.gGlow:Hide()
	end
end

-- a herb, vein or chest: its item inside a rim in the kind's colour
function P.Node(pin, icon, kind)
	build(pin)
	showGlass(pin, true)
	-- herbs round, ore a diamond, chests a square: told apart by shape as well as colour
	pin.gRim:SetTexture(DIR .. (kind == "ore" and "rim_diamond" or kind == "chest" and "rim_square" or "rim"))
	local c = P.KIND_COLOR[kind] or SILVER
	pin.gRim:SetVertexColor(c[1], c[2], c[3])
	pin.gMark:Hide()
	pin.gGlow:Hide()
	pin.gIcon:SetTexture(icon)
	if rawget(pin, "gMasked") then
		pin.gIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	else
		-- no masks on this client: a smaller square icon inside the ring
		pin.gIcon:ClearAllPoints()
		pin.gIcon:SetPoint("TOPLEFT", pin, "TOPLEFT", pin:GetWidth() * 0.25, -pin:GetHeight() * 0.25)
		pin.gIcon:SetPoint("BOTTOMRIGHT", pin, "BOTTOMRIGHT", -pin:GetWidth() * 0.25, pin:GetHeight() * 0.25)
		pin.gIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	end
	pin.gIcon:Show()
end

-- back to the plain icon (pin.tex)
function P.Plain(pin)
	showGlass(pin, false)
end

-- These frames stay in the same pool and on the same parent. Cache only
-- visual inputs. Tooltip data and distances still change on every draw.
function P.Place(pin,parent,anchor,x,y,level)
 if pin.fgsX~=x or pin.fgsY~=y then
  pin:ClearAllPoints()
  pin:SetPoint("CENTER",parent,anchor,x,y)
  pin.fgsX,pin.fgsY=x,y
 end
 if level and pin.fgsLevel~=level then pin:SetFrameLevel(level); pin.fgsLevel=level end
 if not pin:IsShown() then pin:Show() end
end

function P.Style(pin,glass,size,mark,class,icon,isNode)
 if pin.fgsGlass==glass and pin.fgsSize==size and pin.fgsMark==mark and
    pin.fgsClass==class and pin.fgsIcon==icon and pin.fgsNode==isNode then return end
 if pin.fgsSize~=size then pin:SetSize(size,size) end
 if glass then
  if isNode then P.Node(pin,icon,class) else P.Mob(pin,size,mark,class) end
 else
  if pin.fgsGlass~=false then P.Plain(pin) end
  pin.tex:SetTexture(isNode and icon or ns.ICON_PATH..icon)
 end
 pin.fgsGlass,pin.fgsSize,pin.fgsMark,pin.fgsClass,pin.fgsIcon,pin.fgsNode=glass,size,mark,class,icon,isNode
end

function P.Opacity(pin,alpha)
 if pin.fgsAlpha~=alpha then pin:SetAlpha(alpha); pin.fgsAlpha=alpha end
end
