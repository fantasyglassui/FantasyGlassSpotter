local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n=boot("../")
local calls=0
WorldMapFrame={GetMapID=function()return 1429 end}
OpenMapAPI={major=1,WorldFromMap=function()return math.huge,.2 end,
 MapFromWorld=function(id,x,y)calls=calls+1;assert(id==1429);return x,y end}
assert(not n.OpenMap.CanvasPos(1411,.1,.2) and calls==0)
OpenMapAPI.WorldFromMap=function()return -.25,1.2 end
local x,y=n.OpenMap.CanvasPos(1411,.1,.2)
assert(x==-.25 and y==1.2 and calls==1)
WorldMapFrame.GetMapID=function()return 0 end
assert(not n.OpenMap.CanvasPos(1411,.1,.2) and calls==1)
n.LibrarySearch=function()return {{kind="Mobs",id=9,name="Wolf"}} end
n.libraryIndex={materials={{id=10,kind="Skin",plan=true},{id=10,kind="Loot",plan=true}}}
n.foreverLoot={[10]={[9]={2,3}}}
n.foreverSpawns={[9]={[1429]={1,2}}}
n.foreverSkinning=nil
local function search()return n:SmartMaterials("mob:Wolf")end
local rows=search()
assert(#rows==1 and rows[1].kind=="Loot")
n.foreverSkinning={[10]={[9]={1}}}
assert(#search()==1)
n.foreverSkinning[10][9]={1,3}
assert(#search()==2)
n.foreverSpawns=nil
assert(#search()==0)
clean(n)
print("RC2 map projection and incomplete farm sources passed")
