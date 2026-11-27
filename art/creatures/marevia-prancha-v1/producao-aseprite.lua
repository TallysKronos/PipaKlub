local root=assert(app.params.root)
local id=assert(app.params.id)
local height=tonumber(assert(app.params.h))
local folder=root..'/art/creatures/'..id..'-prancha-v1'
local out=root..'/art/creatures/soulmonsters-overworld-v2/'..id
app.fs.makeAllDirectories(out)
local raw=Image{fromFile=folder..'/gerado-walk.png'}
local correctedRaw=nil

assert(raw.width==2172 and raw.height==724)
local pc=app.pixelColor
local palette={}
local hues={'102d2b','16433e','12574f','0f6f61','138976','19a889','34c6a0','5bdfb6','8aebcb','b5eed9','d9e4c6','efdfb9','fff0d2','bdac8f','998b70','7e6341','9f782c','ca9d3c','f0bf55','ffda7a','8b2c32','cc4a49','f17861','f9a584'}
for _,h in ipairs(hues)do
 palette[#palette+1]=pc.rgba(tonumber(h:sub(1,2),16),tonumber(h:sub(3,4),16),tonumber(h:sub(5,6),16),255)
end
local function approx(c)
 local r,g,b=pc.rgbaR(c),pc.rgbaG(c),pc.rgbaB(c)
 local best,bd
 for i,p in ipairs(palette) do
  local d=2*(r-pc.rgbaR(p))^2+3*(g-pc.rgbaG(p))^2+2*(b-pc.rgbaB(p))^2
  if not bd or d<bd then best,bd=p,d end
 end
 return best
end
local size=362
local function recoverCell(col,row)
 local x0,y0=col*size,row*size
 local active=(correctedRaw and row==1)and correctedRaw or raw
 local function pixel(x,y)return active:getPixel(x0+x,y0+y)end
 local exterior={}
 if id=='capiboia-tececorrente' then
  local todo={}
  local function push(x,y)
   if x<4 or y<4 or x>=size-4 or y>=size-4 then return end
   local key=y*size+x
   if exterior[key] then return end
   local c=pixel(x,y)
   local r,g,b=pc.rgbaR(c),pc.rgbaG(c),pc.rgbaB(c)
   if pc.rgbaA(c)<80 or (math.min(r,g,b)>76 and math.max(r,g,b)-math.min(r,g,b)<38) then
    exterior[key]=true
    todo[#todo+1]={x,y}
   end
  end
  for i=4,size-5 do push(4,i);push(size-5,i);push(i,4);push(i,size-5) end
  local head=1
  while head<=#todo do
   local at=todo[head];head=head+1
   push(at[1]-1,at[2]);push(at[1]+1,at[2]);push(at[1],at[2]-1);push(at[1],at[2]+1)
  end
 end
 local function removed(x,y,c)
  if x<4 or y<4 or x>=size-4 or y>=size-4 then return true end
  if id~='capiboia-tececorrente' then return pc.rgbaA(c)<205 end
  return exterior[y*size+x]==true
 end
 local minX,minY,maxX,maxY=size,size,0,0
 local kept={}
 for y=0,size-1 do for x=0,size-1 do
  local c=pixel(x,y)
  if not removed(x,y,c) then
   kept[y*size+x]=c
   minX=math.min(minX,x);minY=math.min(minY,y);maxX=math.max(maxX,x);maxY=math.max(maxY,y)
  end
 end end
 assert(minX<maxX and minY<maxY)
 return {kept=kept,l=minX,r=maxX,t=minY,b=maxY}
end
local function largest(img)
 local visited={}
 local main={}
 for y=0,111 do for x=0,111 do
  local key=y*112+x
  if not visited[key] and pc.rgbaA(img:getPixel(x,y))>0 then
   local queue={{x,y}};visited[key]=true;local index=1
   while index<=#queue do
    local p=queue[index];index=index+1
    for dy=-1,1 do for dx=-1,1 do
     local nx,ny=p[1]+dx,p[2]+dy;local nextKey=ny*112+nx
     if nx>=0 and nx<112 and ny>=0 and ny<112 and not visited[nextKey] and pc.rgbaA(img:getPixel(nx,ny))>0 then
      visited[nextKey]=true;queue[#queue+1]={nx,ny}
     end
    end end
   end
   if #queue>#main then main=queue end
  end
 end end
 local cleaned=Image(112,112,ColorMode.RGB)
 for _,p in ipairs(main) do cleaned:drawPixel(p[1],p[2],img:getPixel(p[1],p[2])) end
 return cleaned
end
local sprites={{},{}}
for row=0,1 do
 local cells={}
 local maxH=0
 for col=0,5 do local c=recoverCell(col,row);cells[#cells+1]=c;maxH=math.max(maxH,c.b-c.t+1) end
 local scale=height/maxH
 for col,c in ipairs(cells) do
  local target=Image(112,112,ColorMode.RGB)
  local center=(c.l+c.r)/2
  local band=math.floor((c.b-c.t+1)*scale+0.5)
  for dy=0,band-1 do for x=0,111 do
   local sx=math.floor(center+(x-55.5)/scale+0.5)
   local sy=math.min(c.b,c.t+math.floor((dy+0.5)/scale))
   local code=c.kept[sy*size+sx]
   if sx>=c.l and sx<=c.r and code then target:drawPixel(x,100-band+dy,approx(code)) end
  end end
  local cleaned=largest(target)
  if id=='capiboia-tececorrente' and row==0 then
   local flipped=Image(112,112,ColorMode.RGB)
   for y=0,111 do for x=0,111 do flipped:drawPixel(x,y,cleaned:getPixel(111-x,y))end end
   cleaned=flipped
  end
  sprites[row+1][col]=cleaned
 end
end
-- Use a shared palette actually present in the two selected rest views.
local allowed={}
local found={}
for v=1,2 do for y=0,111 do for x=0,111 do local c=sprites[v][1]:getPixel(x,y);if pc.rgbaA(c)>0 and not found[c]then found[c]=true;allowed[#allowed+1]=c end end end end
palette=allowed
for v=1,2 do for pose=1,6 do local im=sprites[v][pose]
 for y=0,111 do for x=0,111 do local c=im:getPixel(x,y);if pc.rgbaA(c)>0 then im:drawPixel(x,y,approx(c))end end end
end end
local sprite=Sprite(112,112,ColorMode.RGB)
sprite.layers[1].name='Sprites finais'
local outputIdle=Image(448,224,ColorMode.RGB)
local outputWalk=Image(672,224,ColorMode.RGB)
local static=Image(224,112,ColorMode.RGB)
local durations={{700,260,520,420},{140,100,110,140,100,110}}
local index=0
for action=1,2 do
 local n=action==1 and 4 or 6
 local atlas=action==1 and outputIdle or outputWalk
 for view=1,2 do
  for pose=1,n do
   local im
   if action==2 then
    im=sprites[view][pose]
   else
    local base=sprites[view][1]
    im=Image(base)
    if pose==2 or pose==3 then
     -- A paired, low contrast shade change on stable lower paper, away from facial marks.
     local best=nil
     for y=80,95 do
      for x=29,82 do
       local a=base:getPixel(x,y)
       local b=base:getPixel(x,y+1)
       if a==base:getPixel(x+1,y) and a~=b and pc.rgbaA(a)==255 and pc.rgbaA(b)==255 then
        local d=(pc.rgbaR(a)-pc.rgbaR(b))^2+(pc.rgbaG(a)-pc.rgbaG(b))^2+(pc.rgbaB(a)-pc.rgbaB(b))^2
        if d>40 and d<2200 and (not best or d<best.d) then best={x=x,y=y,b=b,d=d} end
       end
      end
     end
     assert(best,'missing suitable local material shade pair')
     im:drawPixel(best.x,best.y,best.b)
     im:drawPixel(best.x+1,best.y,best.b)
    end
    if pose==1 then static:drawImage(base,Point((view-1)*112,0))end
   end
   index=index+1
   if index>1 then sprite:newEmptyFrame() end
   local cel=sprite.layers[1]:cel(index)
   if cel then sprite:deleteCel(cel) end
   sprite:newCel(sprite.layers[1],index,im,Point(0,0))
   sprite.frames[index].duration=durations[action][pose]/1000
   atlas:drawImage(im,Point((pose-1)*112,(view-1)*112))
  end
  local tag=sprite:newTag(index-n+1,index)
  tag.name=(action==1 and 'idle-'or'walk-')..(view==1 and 'sw'or'nw')
 end
end
local slice=sprite:newSlice(Rectangle(0,0,112,112));slice.name='chao';slice.pivot=Point(56,100)
sprite:saveAs(folder..'/'..id..'-prancha.aseprite')
sprite:close()
outputIdle:saveAs(folder..'/idle.png')
outputWalk:saveAs(folder..'/walk.png')
static:saveAs(out..'/duas-vistas.png')
print(id..': final sprites exported')

local saved=app.open(folder..'/'..id..'-prancha.aseprite')
local atlasByAction={Image{fromFile=folder..'/idle.png'},Image{fromFile=folder..'/walk.png'}}
local frame=0
for action,atlas in ipairs(atlasByAction) do
 local n=action==1 and 4 or 6
 for row=0,1 do for pose=0,n-1 do
  frame=frame+1
  local flat=Image(112,112,ColorMode.RGB)
  flat:drawSprite(saved,frame)
  for y=0,111 do for x=0,111 do assert(flat:getPixel(x,y)==atlas:getPixel(pose*112+x,row*112+y)) end end
 end end
end
local proof=assert(io.open(folder..'/auditoria-aseprite.json','w'))
proof:write(json.encode({frames=frame,layers=#saved.layers,tags=#saved.tags,atlas_pixels_exact=true}))
proof:close()
saved:close()
