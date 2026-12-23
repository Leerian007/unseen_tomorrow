local root=app.fs.joinPath(app.fs.currentPath,"art_source","town_v1")
local log=io.open(root.."/verify.log","w")
local function check()
local count=0
for row in io.lines("assets/licenses/asset_manifest.csv") do
 local id,path,source,w,h,t=row:match("^([^,]+),([^,]+),([^,]+),.*,(%d+)x(%d+) ms=(.+)")
 if id then
 local s=app.open(source)
 local img=Image{fromFile=path}
 w,h=tonumber(w),tonumber(h)
 assert(s.width==w and s.height==h and img.width==w*#s.frames and img.height==h,id)
 local i=0
 for d in t:gmatch("%d+") do
 i=i+1
 assert(math.abs(s.frames[i].duration*1000-tonumber(d))<0.5,id)
 local a=Image(w,h);a:drawSprite(s,i)
 assert(not a:isEmpty(),id)
 for y=0,h-1 do for x=0,w-1 do assert(a:getPixel(x,y)==img:getPixel(x+w*(i-1),y),id) end end
 end
 assert(i==#s.frames,id);s:close();count=count+1;log:write(id.." OK\n")
 end
end
log:write(count.." checked\n")
end
local ok,e=xpcall(check,debug.traceback);log:write(ok and "PASS" or e);log:close()
