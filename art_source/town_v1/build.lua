local root=app.fs.joinPath(app.fs.currentPath,"art_source","town_v1")
local out=app.fs.normalizePath(root.."/../../assets/")
local log=io.open(root.."/build.log","w")
local function run()
local manifest=io.open(out.."/licenses/asset_manifest.csv","w")
manifest:write("asset_id,file,source,author,license,attribution,modified,commercial_use,notes\n")
local F,R,S,C=math.floor,math.random,math.sin,math.cos
local ink,deep,shade,stone,light,white,brown,gold,cyan,red,purple="101321","171927","30354A","596273","9497A4","EDE7D9","97654A","E8B46A","68C6BE","D66D59","9D7CC8"
local wood,oak,brass,cream,teal,ice="392735","60404a","bf8152","ffe4a0","34727a","b4fff1"
local cache={}
local function col(h)
 if type(h)=="number" then return h end
 if not cache[h] then cache[h]=app.pixelColor.rgba(tonumber(h:sub(1,2),16),tonumber(h:sub(3,4),16),tonumber(h:sub(5,6),16),tonumber(h:sub(7,8),16) or 255) end
 return cache[h]
end
local im,s,w,h,frame,layers,ox,oy
local function layer(n)
 if not layers[n] then local l=next(layers) and s:newLayer() or s.layers[1];l.name=n;layers[n]=l end
 local l=layers[n];local cel=l:cel(frame) or s:newCel(l,frame,Image(w,h))
 im=cel.image;ox,oy=0,0
end
local function box(x,y,a,b,c)
 x,y=F(x+ox),F(y+oy)
 local u,v=math.min(w,x+F(a)),math.min(h,y+F(b));x,y=math.max(x,0),math.max(y,0)
 if u>x and v>y then local z=col(c);for yy=y,v-1 do for xx=x,u-1 do im:drawPixel(xx,yy,z) end end end
end
local function dot(x,y,c) box(x,y,1,1,c) end
local function line(x,y,a,b,c,t)
 local n=math.max(1,math.ceil(math.max(math.abs(a-x),math.abs(b-y))))
 for i=0,n do box(x+(a-x)*i/n+.5,y+(b-y)*i/n+.5,t or 1,t or 1,c) end
end
local function disk(x,y,r,c)
 for j=-r,r do local d=F(math.sqrt(r*r-j*j));box(x-d,y+j,d*2+1,1,c) end
end
local function poly(c,...)
 local p={...};local a,b=9999,-9999
 for i=2,#p,2 do a=math.min(a,p[i]);b=math.max(b,p[i]) end
 for y=a,b do local xs={}
 for i=1,#p,2 do local j=i%#p+2;if j>#p then j=1 end
 local u,v=p[i+1],p[j+1]
 if (u<=y and y<v) or (v<=y and y<u) then table.insert(xs,F(.5+p[i]+(y-u)*(p[j]-p[i])/(v-u))) end end
 table.sort(xs);for i=1,#xs,2 do box(xs[i],y,xs[i+1]-xs[i]+1,1,c) end end
end
local function star(x,y,c) box(x-2,y,5,1,c);box(x,y-3,1,7,c) end
local function glow(x,y,r,c)
 for i=r,1,-1 do disk(x,y,i,c..string.format("%02x",F(125*(1-i/r)^2))) end
end
local pics={}
local function make(path,W,H,ms,fn)
 w,h=W,H;s=Sprite(w,h);layers={};local sheet=Image(w*#ms,h)
 local id=path:match("[^/]+$"):gsub("^@","");log:write(id.."\n");log:flush()
 for i,t in ipairs(ms) do frame=i;if i>1 then s:newEmptyFrame() end
 s.frames[i].duration=t/1000;layer("Base");fn(i)
 local a=Image(w,h);a:drawSprite(s,i);sheet:drawImage(a,Point((i-1)*w,0));if i==1 then pics[id]=a end end
 if #ms>1 then s:newTag(1,#ms).name=id end
 s:saveAs(root.."/"..id..".aseprite")
 if path:sub(1,1)=="@" then sheet:saveAs(root.."/"..id..".png")
 else
 app.fs.makeAllDirectories(app.fs.filePath(out.."/"..path))
 sheet:saveAs(out.."/"..path..".png")
 manifest:write(id..",assets/"..path..".png,art_source/town_v1/"..id..".aseprite,Codex AI-assisted original,pending review,pending,no,pending,"..w.."x"..h.." ms="..table.concat(ms,"/").."\n")
 end
 s:close()
end
local function stamp(id,x,y) im:drawImage(pics[id],Point(x,y)) end
local one={100}
make("backgrounds/town_far",640,360,one,function()
 math.randomseed(881)
 local stops={{0,25,29,57},{76,69,67,112},{145,154,101,136},{194,247,157,122},{266,76,69,102},{360,28,33,55}}
 for j=2,#stops do local a,b=stops[j-1],stops[j]
 for y=a[1],b[1]-1 do local k=F((y-a[1])/3)*3/(b[1]-a[1])
 box(0,y,640,1,app.pixelColor.rgba(F(a[2]*(1-k)+k*b[2]),F(a[3]*(1-k)+k*b[3]),F(a[4]*(1-k)+k*b[4]),255)) end end
 layer("Vesper")
 for i=1,270 do local x,y=R(640),R(142);dot(x,y,i%4==0 and white or "aca0ba");if i%32==0 then star(x,y,cream) end end
 glow(368,74,76,"ffd690");disk(368,74,31,"ffd7ad");disk(368,74,29,"fff0cb")
 for i=1,30 do local x,y=R(-45,650),R(78,186)
 for j=1,14 do local d=R(0,75);box(x+d,y+F(d/10)+R(-3,3),R(8,70),R(1,4),i%2==0 and "ffbd9d66" or "6c527b76") end end
 layer("Ridges")
 for j,c in ipairs({"995f78","755572","554766"}) do
 for x=0,639 do local y=161+j*17+F(16*S(x/55+j)+9*S(x/18)+4*S(x/7)+R(3))
 box(x,y,1,360-y,c) end end
 for i=1,11 do local x,y=R(213,345),R(85,135);line(x-3,y-1,x,y+1,shade);line(x,y+1,x+3,y-2,shade) end
end)
make("backgrounds/town_near",640,360,one,function()
 math.randomseed(202)
 for j,c in ipairs({"644e6b","453e5d","302f4b"}) do
 layer("District "..j)
 for x=-10,660,13 do local y=R(140,193)+j*23;local a=R(7,17);local b=R(9,39)
 if x>240 and x<320 and j==1 then y=160;b=R(26,71) end
 box(x-a,y,a*2,300,c);poly(c,x-a-2,y,x,y-b,x+a+2,y);box(x-1,y-b-8,2,12,c)
 for k=x-a+3,x+a-2,5 do for l=y+5,280,10 do if R(4)==1 then box(k,l,2,4,R(3)==1 and gold or "a5757b") end end end
 end
 for y=0,42 do box(0,199+j*26+y,640,1,"877592"..string.format("%02x",y*2)) end
 end
 layer("Cypresses")
 for _,x in ipairs({1,17,32,57,177,186,410,424,609,628,638}) do local y=R(113,217)
 for k=y,288 do local d=F((k-y)/10);box(x-d-R(3),k,d*2+R(5),1,"212439") end end
end)
local function arch(x,y,r,b,c)
 disk(x,y,r,c);box(x-r,y,2*r+1,b,c)
end
local function window(x,y,r,b,on)
 arch(x,y,r+3,b+3,deep);arch(x,y,r+1,b+1,on and brass or stone);arch(x,y,r,b,on and gold or ink)
 if on then box(x-r,y+4,2*r+1,b-4,cream) end
 box(x-1,y-r,2,b+r,wood);box(x-r,y+2,r*2+1,2,wood);box(x-r-4,y+b,r*2+9,3,wood);box(x-r-4,y+b,r*2+9,1,brown)
end
local function stonework(x,y,a,b)
 box(x,y,a,b,"292638")
 for j=y,y+b-7,7 do for i=x+((j-y)%2)*7-14,x+a-1,14 do
 local u=math.max(x,i);local d=math.min(x+a,i+13)-u
 if d>0 then box(u,j,d,6,({"414156","484659","514b5d","3c3c52"})[R(4)]);box(u,j,d,1,"60586a") end end end
end
local function roof(x,y,a,b)
 poly(ink,x-a,y+b,x,y,x+a,y+b)
 for i=4,b-1,5 do local d=F(i*a/b)
 box(x-d,y+i,d*2+1,4,"292a42")
 for k=x-d,x+d-4,6 do box(k,y+i,5,3,({"44405a","393750","32334c"})[R(3)]) end end
 line(x-a,y+b,x,y,brown,3);line(x,y,x+a,y+b,wood,4);line(x-a,y+b,x,y,brass)
 box(x-1,y-11,3,14,wood);disk(x,y-8,2,gold)
end
make("sprites/props/door",32,64,one,function()
 arch(16,18,15,46,ink);arch(16,18,13,45,brown);arch(16,18,11,45,wood)
 for i=7,26,4 do box(i,20,3,42,oak) end
 disk(16,18,8,ink);disk(16,18,6,gold);star(16,18,white)
 for j=29,58,23 do box(5,j,22,3,deep);dot(8,j+1,gold);dot(24,j+1,gold) end
 disk(23,41,2,gold)
end)
make("sprites/props/lamp",32,48,one,function()
 box(15,0,2,18,ink);disk(16,16,4,brass);poly(ink,6,23,16,13,26,23)
 box(9,22,14,17,wood);box(11,23,10,13,gold);box(14,24,4,11,white);box(8,36,16,2,brass);disk(16,40,2,brown)
 layer("Amber");glow(16,29,16,"ffb735")
end)
for n=1,2 do local ok=n==1
make("sprites/props/clock_"..(ok and "intact" or "broken"),144,272,one,function()
 math.randomseed(13)
 stonework(29,95,86,177)
 for _,x in ipairs({28,103}) do box(x,86,13,186,deep);box(x+2,88,6,184,stone);box(x+2,88,2,184,light)
 for y=98,270,24 do box(x-2,y,17,4,shade);box(x-2,y,17,1,brown) end
 roof(x+6,52,12,40) end
 for _,y in ipairs({94,161,211,259}) do box(22,y,101,8,ink);box(23,y,99,3,brown);box(23,y,99,1,brass) end
 for x=50,94,22 do window(x,182,6,23,ok) end
 stamp("door",56,208)
 layer("Spire")
 for x=46,98,26 do window(x,69,8,25,ok) end
 roof(72,12,40,43);box(30,54,85,5,wood);box(31,54,83,1,gold)
 layer("Mechanism")
 for i=0,23 do local a=i*math.pi/12;disk(72+34*C(a),128+34*S(a),4,wood) end
 for i,c in ipairs({ink,brass,brown,wood,gold,deep}) do disk(72,128,37-i*2,c) end
 for i=0,59 do local a=i*math.pi/30;local d=i%5==0 and 19 or 24
 line(72+d*C(a),128+d*S(a),72+25*C(a),128+25*S(a),i%5==0 and cream or brown,i%5==0 and 2 or 1) end
 disk(72,128,15,oak);disk(72,128,14,deep)
 line(72,128,60,119,gold,2);line(72,128,ok and 80 or 69,ok and 110 or 149,cream,2);disk(72,128,4,brass);disk(72,128,2,cyan)
 if not ok then layer("Fracture");poly(ink,85,91,76,115,84,126,70,146,80,167,81,145,97,128,85,113,96,90)
 line(85,92,76,115,cyan);line(76,115,84,126,cyan);line(84,126,70,146,teal)
 for i=1,16 do dot(R(76,99),R(87,165),cyan) end end
end)
make("sprites/props/home_"..(ok and "intact" or "ruined"),192,192,one,function()
 math.randomseed(6)
 stonework(12,157,168,35)
 if ok then
 stonework(140,24,20,68);box(137,21,26,6,deep)
 box(12,91,168,71,oak)
 for y=95,158,6 do box(12,y,168,1,wood);box(R(13,127),y+1,46,1,brown) end
 for x=14,178,40 do box(x,91,6,72,wood);box(x,91,1,72,brass) end
 layer("Slate")
 roof(96,14,93,82);box(3,94,186,9,ink);box(3,94,186,2,brown)
 poly(wood,46,100,96,37,146,100);poly(oak,55,97,96,44,137,97)
 line(42,101,96,32,ink,5);line(96,32,150,101,ink,5);line(42,101,96,32,gold);line(96,32,150,101,brass)
 window(97,71,10,20,true)
 layer("Hearth")
 for _,x in ipairs({37,156}) do window(x,125,12,28,true);glow(x,136,29,"ff9735") end
 stamp("door",81,114);stamp("lamp",49,103)
 for i=0,2 do box(75-i*6,177+i*5,44+i*12,5,shade);box(75-i*6,177+i*5,44+i*12,1,light) end
 else
 stonework(139,68,20,99);stonework(18,112,35,56);window(36,128,8,24,false)
 line(11,95,128,169,ink,8);line(11,95,128,169,oak,4);line(104,172,172,100,wood,7);line(104,172,172,100,brown)
 for i=1,65 do local x=R(9,170);local y=R(153,183)-F(math.abs(x-90)/5);box(x,y,15,8,deep);box(x,y,13,5,stone);box(x,y,10,1,light) end
 end
end)
end
local function limb(x,y,a,b,c,t)
 line(x-1,y-1,a-1,b-1,ink,t+2);line(x,y,a,b,c,t)
end
local function actor(guard,move,times)
 local id=guard and "guard" or "player"
 make("sprites/"..(guard and "enemies" or id).."/"..id.."_"..move,48,48,times,function(i)
 local walk=move=="run" or move=="patrol";local atk=move=="attack";local dying=move=="death";local hurt=move=="hurt"
 local step=(i-1)*math.pi/3
 local x=23+(atk and ({-2,-3,2,3,2,0})[i] or hurt and i-5 or dying and -i or 0)
 local y=24+(walk and F(2*math.abs(S(step))) or dying and ({0,3,6,8,10})[i] or hurt and 2 or atk and ({1,2,1,3,2,0})[i] or (move=="jump" or move=="fall") and i-2 or i%4==3 and 1 or 0)
 local metal=guard and "aa7254" or "98b6c4";local trim=guard and gold or white;local cloth=guard and "9c3842" or teal
 for j=-1,1,2 do
 local a=walk and F(9*j*C(step)) or move=="jump" and j*6 or move=="fall" and -j*4 or j*(atk and 6 or 4)
 local b=40-(walk and math.max(0,F(7*j*S(step))) or move=="jump" and (j==1 and 8 or 3) or move=="fall" and (j==1 and 2 or 6) or 0)
 local u,v=x-2+F(a/2)+2,math.min(b-3,y+10)
 limb(x-2,y+4,u,v,shade,4);limb(u,v,x+a-2,b,stone,3);box(x+a-3,b,7,4,ink);box(x+a-2,b,5,1,brown)
 end
 layer("Mantle")
 local d=walk and 19 or 15;local f=F(S(i*1.6)*2)-(walk and 6 or 0)
 poly(ink,x-5,y-4,x-d,y+11+f,x-3,y+9,x+6,y+12,x+4,y)
 poly(cloth,x-4,y-4,x-d+2,y+9+f,x-4,y+6,x+3,y+8,x+3,y)
 line(x-6,y,x-d+3,y+8+f,guard and red or cyan)
 box(x-6,y-4,13,12,ink);box(x-4,y-3,10,8,stone);box(x+2,y-3,4,6,metal)
 box(x-5,y+4,11,2,wood);box(x+1,y+4,3,2,gold)
 layer("Helm")
 local z=x+(walk and 2 or hurt and -2 or dying and -i or 0)
 local k=y-(guard and 12 or 10)
 if guard then
 poly(ink,z-6,k,z-4,k-9,z+4,k-4,z+7,k+5)
 box(z-4,k-7,2,5,gold);box(z-7,k-8,5,2,red)
 else
 poly(ink,z-9,k+1,z-4,k-7,z+4,k-6,z+7,k+5,z-7,k+6)
 line(z-7,k-1,z-4,k-5,ice)
 end
 disk(z,k,6,ink);disk(z,k,5,metal);box(z-5,k,11,5,shade);box(z-2,k,9,3,ink)
 box(z+2,k+1,4,1,guard and red or ice);box(z-2,k-4,6,1,trim)
 box(z-2,k-2,9,2,metal);box(z-2,k-2,9,1,trim);line(z,k,z+1,k+5,metal)
 if guard then box(z-6,k+4,12,3,brown);box(z-4,k+5,9,1,gold) end
 box(x-7,y-5,13,4,cloth);box(x-5,y-5,10,1,guard and red or cyan);disk(x+4,y-3,1,gold)
 disk(x-5,y,guard and 6 or 4,ink);disk(x-5,y,guard and 5 or 3,metal);box(x-8,y,7,3,shade);box(x-7,y-2,5,1,trim)
 layer("Weapon")
 local a,b=x+6,y+4;local angle=.72
 if atk then angle=({-1.75,-2.2,-.63,.09,.58,.83})[i];a=x+({0,-3,6,6,7,6})[i];b=y+({-7,-8,-4,0,4,4})[i]
 elseif walk then angle=2.88;b=y+5;a=x-2
 elseif dying then angle=.18;b=math.min(42,y+7) end
 if guard and atk and i<=2 then star(x+11,y-12,red) end
 local dx,dy=C(angle),S(angle);local len=atk and 14 or 13
 limb(a,b,a+dx*len,b+dy*len,metal,2);line(a,b,a+dx*len,b+dy*len,trim)
 line(a-3*dy,b+3*dx,a+3*dy,b-3*dx,gold,2);limb(x+1,y,a,b,stone,3);box(a,b,3,3,metal)
 if atk and (i==3 or i==4) then
 layer("Slash")
 for j=0,23 do local q=angle-j*.057;local r=19-j*.16;box(x+r*C(q),y+r*S(q),j<11 and 2 or 1,2,guard and red or ice) end end
 if dying and i>=4 then layer("Shards");for j=1,13 do dot(5+(j*13)%25,34-j*2+i,guard and red or ice) end end
 if hurt or dying then for j=1,4 do dot(9+j*5-i,31-j*4+i,guard and red or cyan) end end
 end)
end
for _,g in ipairs({false,true}) do
 actor(g,"idle",{180,140,180,140});actor(g,g and "patrol" or "run",g and {110,110,110,110,110,110} or {75,75,75,75,75,75})
 actor(g,"attack",g and {200,250,70,70,120,140} or {50,50,50,50,80,80})
 actor(g,"hurt",{60,80,90});actor(g,"death",{70,90,90,130,350})
end
actor(false,"jump",{80,110});actor(false,"fall",{110,110})
for _,sad in ipairs({false,true}) do
make("sprites/npc/lian_"..(sad and "grieving" or "waiting"),48,48,{250,200,250,220},function(i)
 local y=21+(sad and 9 or 0)+(i==3 and 1 or 0)
 poly(ink,19,y-3,29,y-3,37,44,10,44)
 poly("69516f",20,y,28,y,34,42,13,42)
 poly("b88682",21,y,25,y,26,41,16,41);line(14,41,33,41,gold)
 layer("Hair")
 local x=sad and 18 or 23
 disk(x,y-7,7,ink);disk(x,y-7,6,"c8ad9c");disk(x+5,y-10,4,light)
 box(x-6,y-8,8,8,"e4a77f");box(x-5,y-6,2,1,i==4 and brown or wood);if i==2 then dot(x-4,y-5,sad and ice or cream) end
 line(x-5,y-10,x+5,y-6,white,2);line(x+3,y-6,x+6,y+3,light,3)
 poly("713d58",16,y-1,29,y-3,34,y+9,21,y+4);line(17,y,31,y+7,gold)
 limb(26,y+2,19,y+6,"9c6270",4);box(16,y+5,5,3,cream)
 if sad then box(13,y+1,6,5,white);line(13,y+1,16,y+4,brown) else box(13,y+4,5,6,brown);box(14,y+5,3,4,cream);dot(15,y+5,white) end
end)
end
make("sprites/props/white_flower",16,16,one,function()
 line(8,15,6,4,teal);line(8,13,13,9,cyan);line(7,11,3,8,teal)
 for i=0,4 do disk(6+3*C(i*1.257),5+3*S(i*1.257),2,white) end;disk(6,5,1,gold)
end)
make("sprites/props/letter",16,16,one,function()
 box(0,3,16,11,wood);box(1,4,14,9,white);line(1,4,8,9,brown);line(8,9,14,4,brown);disk(8,9,2,red)
end)
make("sprites/props/time_crystal",48,64,one,function()
 glow(24,29,24,cyan);disk(24,30,18,brass);disk(24,30,16,0)
 poly(teal,24,6,34,27,24,51,14,27);poly(cyan,24,6,24,51,14,27);poly(ice,24,6,20,28,14,27)
 line(24,6,34,27,ice);star(24,28,white)
 for j=0,2 do box(15-j*4,49+j*5,18+j*8,5,shade);box(15-j*4,49+j*5,18+j*8,1,gold) end
end)
for _,ok in ipairs({true,false}) do
make("tilesets/bridge_"..(ok and "intact" or "broken"),160,80,one,function()
 for x=0,144,16 do if ok or x<32 or x>=128 then
 box(x,32,16,11,ink);box(x,32,15,7,ok and brown or stone);box(x,32,15,2,ok and gold or light);box(x+2,37,12,1,wood)
 if x%32==0 or x==144 then box(x+4,9,6,49,wood);box(x+4,9,2,46,brown);box(x+3,10,8,3,brass);box(x+3,43,8,3,brass) end
 if (ok and x%32==0 and x<128) or x==0 or x==128 then line(x+7,16,x+23,19,wood,2);line(x+23,19,x+39,16,wood,2) end
 end end
 if ok then line(135,16,151,16,wood,2) end
 for j=0,1 do local x=j*155;local d=1-j*2
 limb(x,73,x+d*(ok and 54 or 22),43,oak,4);line(x,73,x+d*(ok and 54 or 22),43,brown)
 if not ok then line(x+d*29,42,x+d*35,61,oak,3) end end
end)
end
make("tilesets/town_16px",64,32,one,function()
 math.randomseed(75)
 for x=0,48,16 do
 box(x,0,16,16,ink);box(x,0,15,9,stone);box(x,0,16,2,light);box(x,0,R(7,14),1,white);box(x+1,6,14,2,shade)
 for j=0,1 do box(x,16+j*8,16,8,ink);box(x+(j==1 and 1 or 0),16+j*8,15,7,j==1 and "252738" or "343445");box(x+2,16+j*8,R(5,13),1,"45475a") end
 for i=1,8 do dot(x+R(1,14),R(2,7),shade);dot(x+R(1,14),R(17,30),deep) end end
end)
make("tilesets/platform",64,16,one,function()
 box(0,0,64,9,wood);box(0,0,64,2,gold);box(0,3,64,3,brown)
 for x=3,60,16 do box(x,2,5,11,shade);dot(x+2,4,cream) end
end)
make("vfx/timeline_shift",96,96,{65,65,65,65,65,65},function(i)
 local r=i*7
 for j=0,180 do local a=j*.035+i*.3;if j%30<29-i*3 then dot(48+r*C(a),48+r*S(a),i%2==0 and cyan or purple) end end
 for j=1,8 do local a=j*.785+i*.1;star(48+r*C(a),48+r*S(a),i<4 and ice or purple) end
end)
make("vfx/clock_motes",64,64,{125,125,125,125},function(i)
 for j=1,12 do local x,y=j*23%58+3,(j*17-i*3)%48+8;if (j+i)%4==0 then star(x,y,gold) else dot(x,y,cyan) end end
end)
local function panel(a,b)
 box(0,0,a,b,ink);box(2,2,a-4,b-4,brown);box(3,3,a-6,b-6,deep)
 for _,x in ipairs({5,a-6}) do for _,y in ipairs({5,b-6}) do disk(x,y,3,wood);star(x,y,gold) end end
end
make("ui/dialogue_panel",448,80,one,function() panel(w,h) end)
make("ui/quest_book",256,160,one,function()
 panel(w,h);for _,x in ipairs({10,130}) do box(x,11,116,138,brown);box(x,10,115,136,"d7b691");box(x+3,12,110,132,"ebd4ad");line(x+10,33,x+105,33,brown);star(x+57,33,brown) end
end)
make("ui/hp",96,24,one,function()
 panel(w,h);for x=16,80,16 do poly(brown,x,3,x+7,12,x,21,x-7,12);poly(red,x,5,x+5,12,x,19,x-5,12);line(x,6,x-3,11,cream) end
end)
for _,ok in ipairs({true,false}) do
local state=ok and "intact" or "broken"
make("@preview_"..state,640,360,one,function()
 stamp("town_far",0,0);layer("District");stamp("town_near",0,0)
 if not ok then layer("Twilight");box(0,0,640,360,"172c5688") end
 layer("Clock");stamp("clock_"..state,50,16)
 layer("Home");stamp(ok and "home_intact" or "home_ruined",432,96)
 layer("Bridge");stamp("bridge_"..state,224,256)
 layer("Quay")
 math.randomseed(67)
 for x=0,639,16 do if x<224 or x>=384 then
 for y=288,352,16 do local u,v=R(0,3)*16,y==288 and 0 or 16;for dy=0,15 do for dx=0,15 do im:drawPixel(x+dx,y+dy,pics.town_16px:getPixel(u+dx,v+dy)) end end end end end
 for _,x in ipairs({18,403,601}) do
 box(x-3,202,7,86,ink);box(x-2,204,2,82,brown);box(x-7,282,15,6,ink);box(x-4,276,9,2,brass)
 disk(x,201,4,brass);line(x,220,x+16,207,ink,2);box(x,206,26,3,ink)
 if ok or x==18 then stamp("lamp",x+5,208);layer("Light "..x);glow(x+21,237,44,"ffab46") end end
 layer("Footlights")
 for _,x in ipairs({125,527}) do if x==125 or ok then glow(x,259,42,"ff964b") end end
 layer("Anchor");stamp("time_crystal",136,224)
 layer("Cast")
 stamp("player_idle",177,244);stamp(ok and "lian_waiting" or "lian_grieving",456,244)
 if not ok then stamp("letter",486,274);for _,x in ipairs({501,515,544,583}) do stamp("white_flower",x,272) end end
 layer("Ivy")
 for _,x in ipairs({0,7,41,60,120,222,389,394,410,467,562,633}) do
 for j=0,8 do local y=289+R(0,26);local a=x+R(-6,6);line(x,289,a,y,"243744");box(a-1,y,4,3,j%3==0 and "416061" or "263d47") end end
 layer("HUD");stamp("hp",12,8)
end)
end

manifest:close()
end
local ok,e=xpcall(run,debug.traceback);log:write(ok and "OK" or e);log:close()
