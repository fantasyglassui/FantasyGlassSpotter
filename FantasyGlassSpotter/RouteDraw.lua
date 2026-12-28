-- Fantasy Glass Spotter: line drawing for patrol routes

local ADDON, ns = ...
local Lines = {}
ns.Lines = Lines

local function hexRGB(hex)
	return tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255
end

-- route color for a mob: its tracking icon's color, else pale gold
function ns:RouteColor(npcID)
	local icon = self.db.tracked[npcID]
	if icon then return hexRGB(self.ICON_COLORS[icon] or "ffffff") end
	return 0.95, 0.78, 0.42
end

-- patrol paths for a mob: { [uiMapID] = { {x1,y1,x2,y2,...}, ... } }, coords 0-100
-- the database's, plus patrols learned from play (yours and other players')
function ns:RoutesFor(npcID)
	if not self.db.settings.routes then return nil end
	local base = self.db.settings.bundled and self:EnsureData() and self.routes and self.routes[npcID]
	local learned = self.db.patrols[npcID]
	if not learned then return base end
	local out = {}
	if base then
		for m, paths in pairs(base) do
			local copy = {}
			for i, path in ipairs(paths) do copy[i] = path end
			out[m] = copy
		end
	end
	for m, list in pairs(learned) do
		out[m] = out[m] or {}
		for _, e in ipairs(list) do
			local flat = {}
			for i, v in ipairs(e.p) do flat[i] = v * 100 end
			table.insert(out[m], flat)
		end
	end
	return out
end

-- Pools of Line objects on one parent frame: a dark "halo" layer under a colored "core" layer
function Lines.New(parent, layer)
	local o = { parent = parent, pools = { {}, {} }, used = { 0, 0 } }
 -- World map redraws can keep active lines in place. Small preview
 -- windows still use Begin() alone to clear their entire pool.
 local previous={0,0}
 function o:Begin(retain)
  for k=1,2 do
   previous[k]=math.max(previous[k],self.used[k])
   self.used[k]=0
  end
  if not retain then self:Finish() end
 end
 function o:Finish()
  for k=1,2 do
   for i=self.used[k]+1,previous[k] do self.pools[k][i]:Hide() end
   previous[k]=self.used[k]
  end
 end
	-- k: 1 halo, 2 core. x/y are pixel offsets from rel's TOPLEFT (y negative = down)
	function o:Add(k, rel, x1, y1, x2, y2, r, g, b, a, thickness)
		if not self.parent.CreateLine then return end
		self.used[k] = self.used[k] + 1
		local l = self.pools[k][self.used[k]]
		if not l then
			l = self.parent:CreateLine(nil, layer or "ARTWORK", nil, k == 1 and 1 or 3)
			self.pools[k][self.used[k]] = l
		end
  if l.fgsRel~=rel or l.fgsX1~=x1 or l.fgsX2~=x2 or l.fgsY1~=y1 or l.fgsY2~=y2 then
   l:ClearAllPoints()
   l:SetStartPoint("TOPLEFT",rel,x1,y1)
   l:SetEndPoint("TOPLEFT",rel,x2,y2)
   l.fgsRel,l.fgsX1,l.fgsY1,l.fgsX2,l.fgsY2=rel,x1,y1,x2,y2
  end
  if l.fgsWidth~=(thickness or 2) then l:SetThickness(thickness or 2); l.fgsWidth=thickness or 2 end
  if l.fgsR~=r or l.fgsG~=g or l.fgsB~=b or l.fgsA~=a then
   l:SetColorTexture(r,g,b,a or 0.8)
   l.fgsR,l.fgsG,l.fgsB,l.fgsA=r,g,b,a
  end
  if self.used[k]>previous[k] then l:Show() end
	end
	return o
end

-- Draw a mob's routes. project(srcMap, x, y) -> px, py (pixels from rel TOPLEFT, y down positive) or nil
function Lines.DrawRoutes(lines, rel, npcID, project, thickness, alpha)
	local routes = ns:RoutesFor(npcID)
	if not routes then return 0 end
	local r, g, b = ns:RouteColor(npcID)
	local n = 0
	for srcMap, paths in pairs(routes) do
		for _, flat in ipairs(paths) do
			local px, py
			for i = 1, #flat - 1, 2 do
				local x, y = project(srcMap, flat[i] / 100, flat[i + 1] / 100)
				if x and px then
					-- dark halo under a colored core so routes read on any map art
					lines:Add(1, rel, px, -py, x, -y, 0, 0, 0, (alpha or 0.8) * 0.6, thickness + 2)
					lines:Add(2, rel, px, -py, x, -y, r, g, b, alpha or 0.8, thickness)
					n = n + 1
				end
				px, py = x, y
			end
		end
	end
	return n
end
