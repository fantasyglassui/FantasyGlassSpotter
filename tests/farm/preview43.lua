local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance=boot("../")
local moves,xpos=0
OpenMapAPI={major=1,IsStitched=function()return true end,
 WorldFromMap=function(_,x,y)return x,y end,
 ShowWorld=function(x)moves=moves+1;xpos=x;return true end}
n.MobInfo=function()return {name="Wolf"} end
n.MapsFor=function()return {[1429]=true} end
n.PointsFor=function()return {{x=.4,y=.3}} end
local function preview()n:Preview(99,1429)end
WorldMapFrame=nil
preview();n:PreviewMany({99})
local f=CreateFrame("Frame")
WorldMapFrame=f
function f:GetMapID()return self.map end
function f:SetMapID(id)self.map=id end
preview();n:ClearPreview();advance(.2)
preview();f:Hide();advance(.2);f:Show()
preview();f.map=1411;advance(.2)
preview();n:PreviewMany({99});advance(.2)
local combat=false
InCombatLockdown=function()return combat end
preview();combat=true;advance(.2);preview();combat=false;advance(.2)
assert(moves==0)
preview();n:Preview(99,1429,{x=.7,y=.2});advance(.2)
assert(moves==1 and xpos==.7)
preview();advance(.2);assert(moves==2 and xpos==.4)
function f:SetMapID()error("map not ready")end
preview();n:PreviewMany({99});advance(.2);assert(moves==2)
OpenMapAPI=nil
function f:SetMapID(id)self.map=id end
preview();advance(.2);assert(f.map==1429 and moves==2)
clean(n)
print("RC3 preview supersession, exact rare location, combat and map recovery passed")
