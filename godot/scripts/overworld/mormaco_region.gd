extends RefCounted
## Kit v2: geometric support and ordering share the movement model.
const ROOT="res://assets/overworld/kits/pantano-v2/"
const SURFACE=preload("res://shaders/overworld/mormaco_surface.gdshader")
const Bridge=preload("res://scripts/overworld/mormaco_bridge.gd")
const Arena=preload("res://scripts/overworld/mormaco_arena.gd")
const LAKE_CREST = [49.0,76.0,83.0,0.0,0.0,0.0,0.0,0.0,0.0,5.0,39.0]
const LAKE_TERRACE = [23.0,27.0,32.0,0.0,0.0,0.0,0.0,0.0,0.0,0.0,12.0]
static var textures:Dictionary={}
class Steam extends Sprite2D:
 var clock=0.0
 var world: Node
 func _process(delta:float):
  if world.get("paused")==true or world.get("reduced_motion")==true:return
  clock=fmod(clock+delta,1.28)
  frame=floori(clock/.32)

class Canopy extends Node2D:
 var world: Node
 var cover: Rect2
 func _process(delta:float):
  var under:bool=cover.has_point(world.player) or (world.follower_root.visible and cover.has_point(world.follower))
  modulate.a=move_toward(modulate.a,.22 if under else 1.0,delta*5.0)

static func texture(name:String)->Texture2D:
 if not textures.has(name):
  var file=ROOT+name
  if ResourceLoader.exists(file,"Texture2D"):
   textures[name]=load(file) as Texture2D
  else:
   var source=ProjectSettings.globalize_path(file)
   textures[name]=ImageTexture.create_from_image(Image.load_from_file(source)) if FileAccess.file_exists(source) else null
 return textures[name]

static func iso(p:Vector2,z:float=0.0)->Vector2:return Vector2((p.x-p.y)*32,(p.x+p.y)*16-z)

static func node(view,at:Vector2)->Node2D:
 var n=Node2D.new();n.position=iso(at);n.set_meta("scenery",true);view.actors.add_child(n);return n

static func quad(parent:Node2D,world:Array,color:Color,mat:Material=null,uvs:Array=[])->Polygon2D:
 var p=Polygon2D.new();var points=PackedVector2Array()
 for v in world:points.append(iso(v[0],v[1])-parent.position)
 p.polygon=points;p.color=color;p.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
 if mat!=null:
  p.texture=texture("atlas.png");p.material=mat
  var tex=PackedVector2Array()
  for v in uvs:tex.append(v)
  p.uv=tex
 parent.add_child(p);return p

static func line(parent:Node2D,points:Array,color:Color,width:float=1.0):
 var l=Line2D.new();l.width=width;l.default_color=color;l.antialiased=false
 for p in points:l.add_point(iso(p[0],p[1])-parent.position)
 parent.add_child(l)

static func material(mask:Texture2D,kind:float=0,slot:float=0)->ShaderMaterial:
 var m=ShaderMaterial.new();m.shader=SURFACE;m.set_shader_parameter("atlas",texture("atlas.png"));m.set_shader_parameter("ground_mask",mask);m.set_shader_parameter("kind",kind);m.set_shader_parameter("slot",slot);return m

static func build(view):
 var model=view.model
 var outline=PackedVector2Array()
 for p in model.data.blockout.waterContour:outline.append(Vector2(p[0],p[1]))
 var im=Image.create(int(model.data.w),int(model.data.h),false,Image.FORMAT_RGBA8)
 for v in int(model.data.h):
  for u in int(model.data.w):
   var point=Vector2(u+.5,v+.5);var depth=0.0
   if Geometry2D.is_point_in_polygon(point,outline):
    depth=100.0
    for i in outline.size():depth=minf(depth,point.distance_to(Geometry2D.get_closest_point_to_segment(point,outline[i],outline[(i+1)%outline.size()])))
   var cell:Dictionary=model.cell_at(Vector2i(u,v))
   im.set_pixel(u,v,Color(1 if cell.material=="terra" else 0,1 if cell.material=="mato" else 0,clampf(depth/4.0,0,1),1))
 var mask=ImageTexture.create_from_image(im)
 var ground=material(mask);var cliff=material(mask,1,2);var water=material(mask,2,5);var fringe=material(mask,1,8)
 water.set_shader_parameter("has_bridge",model.data.blockout.area!="c")
 if view.get("reduced_motion")==true:water.set_shader_parameter("fixed_time",0.0)
 var roots_count=0
 var depth:float=float(model.data.blockout.waterElevation)
 var is_lake:bool=model.data.blockout.area=="c"
 water.set_shader_parameter("lake",is_lake)
 ground.set_shader_parameter("lake",is_lake)
 var lake_rock=material(mask,3,2) if is_lake else null
 var water_node=node(view,Vector2.ZERO);water_node.z_index=-5
 var water_world=[];var water_uv=[]
 for p in outline:water_world.append([p,depth]);water_uv.append(p*64)
 quad(water_node,water_world,Color.WHITE,water,water_uv)
 for v in int(model.data.h):
  for u in int(model.data.w):
   var c:Dictionary=model.cell_at(Vector2i(u,v));var a=Vector2(u,v)
   var corners=PackedVector2Array([a,a+Vector2(1,0),a+Vector2.ONE,a+Vector2(0,1)])
   var n=node(view,a+Vector2(.5,.5))
   # Every cut surface and water aperture uses the exact same contour.
   var tops=[] if c.material=="ponte" or c.get("ramp")!=null else Geometry2D.clip_polygons(corners,outline)
   for shape in tops:
    var world=[];var uv=[]
    for p in shape:world.append([p,model.surface_height(c,p-a)*64]);uv.append(p*64)
    var top=quad(n,world,Color.WHITE,ground,uv)
    var arena_ground:bool=is_lake and ((a.x<33 and a.y<20) or Rect2(22,26,5,2).has_point(a))
    if arena_ground or (model.data.blockout.area=="a" and Rect2(7,25,12,12).has_point(a)):top.z_index=-2
   if c.material=="agua":continue
   for pair in [[corners[1],corners[2],Vector2i(1,0)],[corners[2],corners[3],Vector2i(0,1)]]:
    var nb:Dictionary=model.cell_at(Vector2i(u,v)+pair[2])
    if not nb.is_empty() and nb.material=="agua":continue
    var heights=[];var bottoms=[]
    for p in [pair[0],pair[1]]:
     heights.append(model.surface_height(c,p-a)*64)
     bottoms.append(-32.0 if nb.is_empty() else model.surface_height(nb,p-Vector2(Vector2i(u,v)+pair[2]))*64)
    if heights[0]<=bottoms[0]+.01 and heights[1]<=bottoms[1]+.01:continue
    var w=[[pair[0],heights[0]],[pair[1],heights[1]],[pair[1],minf(bottoms[1],heights[1])],[pair[0],minf(bottoms[0],heights[0])]]
    var uv=[]
    for p in w:uv.append(Vector2((p[0].x+p[0].y)*32,p[1]))
    quad(n,w,Color(.88,.83,.8) if pair[2].x==1 else Color(.69,.70,.74),cliff,uv)
    if c.get("ramp")==null and (nb.is_empty() or nb.get("ramp")==null):
     var edge_uv=[]
     for p in [pair[0],pair[1]]:edge_uv.append(Vector2((p.x+p.y)*32,0))
     quad(n,[[pair[0],heights[0]],[pair[1],heights[1]],[pair[1],heights[1]-12],[pair[0],heights[0]-12]],Color.WHITE,fringe,[edge_uv[0],edge_uv[1],edge_uv[1]+Vector2(0,12),edge_uv[0]+Vector2(0,12)])
     if heights[0]-bottoms[0]>=64 and posmod(u*11+v*5,17)==0 and roots_count<8:
      var root=Sprite2D.new();root.texture=texture("pecas/raizes.png");root.centered=false;root.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
      root.position=iso((pair[0]+pair[1])*.5,heights[0])-n.position-Vector2(24,-2);n.add_child(root);roots_count+=1
   if c.get("ramp")!=null:
    stairs(view,a,c)
 # A lake bank uses shared crest, bench and shoulder vertices through each bend.
 if is_lake:
  var bank_ground:=material(mask)
  bank_ground.set_shader_parameter("lake",true)
  bank_ground.set_shader_parameter("scenic_vegetation",true)
  lake_bank(view,outline,depth,lake_rock,bank_ground)
 for i in range(0 if is_lake else outline.size()):
  var a=outline[i];var b=outline[(i+1)%outline.size()];var steps=maxi(1,ceili(a.distance_to(b)*2))
  for k in steps:
   var p=a.lerp(b,float(k)/steps);var q=a.lerp(b,float(k+1)/steps);var mid=(p+q)*.5
   if model.data.blockout.area!="c" and Rect2(33,18,3,9).grow(.12).has_point(mid):continue
   var tangent=(q-p).normalized();var normal=Vector2(tangent.y,-tangent.x)
   if Geometry2D.is_point_in_polygon(mid+normal*.15,outline):normal=-normal
   # A near bank's inner wall faces away from the camera. Rendering it on top
   # of the dry floor produces triangular chips and false holes at the shore.
   if normal.dot(Vector2.ONE)>=-.001:continue
   var h=model.height_at(mid+normal*.2)*64
   if h<=depth+.1:continue
   var n=node(view,mid+normal*.03)
   quad(n,[[p,h],[q,h],[q,depth],[p,depth]],Color(.88,.83,.8),cliff,[Vector2(p.x*32,h),Vector2(q.x*32,h),Vector2(q.x*32,depth),Vector2(p.x*32,depth)])
   var along=p.distance_to(q)*36.0
   var edge_x=(p.x+p.y)*32.0
   var grass_depth=minf(9.0,h-depth)
   quad(n,[[p,h],[q,h],[q,h-grass_depth],[p,h-grass_depth]],Color("f2edce"),fringe,[Vector2(edge_x,0),Vector2(edge_x+along,0),Vector2(edge_x+along,grass_depth),Vector2(edge_x,grass_depth)])
 # Add trees only to intended solid ground; roots never sit inside the canal.
 for v in range(1,int(model.data.h),4):
  for u in range(1,int(model.data.w),4):
   var at=Vector2(u+.5+(1 if (v/4)%2==0 else 0),v+.5)
   var c:Dictionary=model.cell_at(Vector2i(at))
   if c.is_empty() or c.material!="bosque":continue
   if is_lake and Rect2(28,7,11,7).has_point(at):continue
   if is_lake and lake_tree_near(at,model.data.blockout.get("treeBeds",[])):continue
   if not clear_of_anchors(model,at,150):continue
   if model.data.blockout.area=="a" and Rect2(iso(at,model.height_at(at)*64)-Vector2(96,214),Vector2(192,224)).intersects(Rect2(-850,440,400,340)):continue
   var near_water=false
   for d in [Vector2(-1,0),Vector2(1,0),Vector2(0,-1),Vector2(0,1)]:
    var nb=model.cell_at(Vector2i(at+d))
    if nb.is_empty() or nb.material=="agua" or nb.level!=c.level:near_water=true
   if not near_water:sprite(view,"arvore",at,Vector2(96,214),true)
 # Small coherent groups, biased to boundaries and terraces rather than paths.
 for v in range(4,int(model.data.h)-3,3):
  for u in range(4,int(model.data.w)-3,3):
   var c:Dictionary=model.cell_at(Vector2i(u,v))
   if c.material not in ["grama","bosque"] or not clear_of_anchors(model,Vector2(u+.5,v+.5),70):continue
   var path_near=false
   for d in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
    var nb=model.cell_at(Vector2i(u,v)+d)
    if not nb.is_empty() and nb.material in ["terra","ponte"]:path_near=true
   if not path_near and posmod(u*13+v*7,5)==0:sprite(view,"rochas" if posmod(u+v,7)==0 else "vegetacao",Vector2(u+.5,v+.5),Vector2(56,66) if posmod(u+v,7)==0 else Vector2(64,55),false)
 if model.data.blockout.area!="c":Bridge.build(view, node, quad, line)
 if model.data.blockout.area=="b":dress_crossing(view)
 if model.data.blockout.area=="a":
  post(view)
  field_station(view)
  dock(view,Vector2(15,18));dock(view,Vector2(15,25))
 if model.data.blockout.area=="c":
  lake_shelf(view,outline,depth)
  Arena.build(view,node,quad,line,platform,depth)
  dress_arena(view)
  fragment(view,Vector2(35,27))
  for at in [Vector2(21.7,9.7),Vector2(29.4,11.8)]:
   var n=node(view,at)
   var steam=Steam.new()
   steam.world=view
   steam.texture=texture("pecas/vapor.png")
   steam.hframes=4
   steam.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
   steam.position=Vector2(0,-depth-33)
   steam.scale=Vector2(2,2)
   steam.modulate=Color("dde9caad")
   n.add_child(steam)
 if not is_lake:sensor(view,Vector2(37.7,17.8),0)

static func lake_bank(view,outline:PackedVector2Array,depth:float,cliff:Material,ground:Material):
 var section:Array[Dictionary]=[]
 var tree_sites:Array[Dictionary]=[]
 for edge:int in [9,10,0,1,2]:
  var next:=(edge+1)%outline.size()
  var start:=outline[edge]
  var finish:=outline[next]
  var slices:=ceili(start.distance_to(finish)*3.0)
  var from:=bank_corner(outline,edge)
  var to:=bank_corner(outline,next)
  for slice in range(slices+1):
   if slice==0 and not section.is_empty():continue
   var t:=float(slice)/slices
   var point:=start.lerp(finish,t)
   var offset:=from.lerp(to,t)
   var base:float=view.model.height_at(point+offset*.21)*64.0
   var crest:=lerpf(LAKE_CREST[edge],LAKE_CREST[next],t)
   crest+=sin(t*TAU)*minf(3.0,crest*.10)
   var rise:=lerpf(LAKE_TERRACE[edge],LAKE_TERRACE[next],t)
   var bench:=point+offset*lerpf(.07,.91,smoothstep(0.0,58.0,crest))
   var shoulder:=bench+offset*lerpf(.08,1.38,smoothstep(0.0,56.0,crest))
   var crown:=bench.lerp(shoulder,.70)
   var profile:={"point":point,"bench":bench,"crown":crown,"shoulder":shoulder,"base":base,"crest":base+crest,"top":base+crest+rise,"bed":depth+17.0+2.5*sin((point.x-point.y)*1.2)}
   section.append(profile)
   if edge in [0,1] and slice==roundi(slices*.56):tree_sites.append(profile)
 # Each face participates in the same sort as actors at its own terrain contact.
 for index in section.size()-1:
  var a:=section[index]
  var b:=section[index+1]
  var back:Vector2=a.shoulder
  var end:Vector2=b.shoulder
  var crown_a:Vector2=a.crown
  var crown_b:Vector2=b.crown
  var p:Vector2=a.bench
  var q:Vector2=b.bench
  var bank:=lake_sort_strip(view,p,q)
  quad(bank,[[crown_a,a.top],[crown_b,b.top],[end,b.base+.5],[back,a.base+.5]],Color("a4b583"),ground,[crown_a*64,crown_b*64,end*64,back*64])
  quad(bank,[[p,a.top],[q,b.top],[crown_b,b.top],[crown_a,a.top]],Color("b6c18f"),ground,[p*64,q*64,crown_b*64,crown_a*64])
  bank_rock_strip(bank,p,q,a.top,b.top,a.crest,b.crest,Color("8f9990"),cliff)
  if maxf(a.top-a.crest,b.top-b.crest)>2.0:
   bank_rock_lip(bank,p,q,a.top,b.top,index)
 for index in section.size()-1:
  var a:=section[index]
  var b:=section[index+1]
  var p:Vector2=a.point
  var q:Vector2=b.point
  var u:Vector2=a.bench
  var v:Vector2=b.bench
  var bank:=lake_sort_strip(view,p,q)
  quad(bank,[[p,a.crest],[q,b.crest],[v,b.crest],[u,a.crest]],Color("c1cd98"),ground,[p*64,q*64,v*64,u*64])
  bank_rock_strip(bank,p,q,a.crest,b.crest,a.bed,b.bed,Color("a2a19a"),cliff)
  bank_rock_strip(bank,p,q,a.bed,b.bed,depth,depth,Color("607a70"),cliff)
  bank_rock_lip(bank,p,q,a.crest,b.crest,index)
  if index%13==6 and minf(a.crest,b.crest)>38.0:
   bank_plant(bank,"raizes",(p+q)*.5,lerpf(a.crest,b.crest,.5),Vector2(24,1))
 for anchor in tree_sites:
  var left:Vector2=anchor.bench
  var right:Vector2=anchor.crown
  lake_tree(view,left.lerp(right,.53),anchor.top,.83,Color("cfddba"))

static func lake_sort_strip(view,p:Vector2,q:Vector2)->Node2D:
 var bank:=node(view,p if p.x+p.y>=q.x+q.y else q)
 bank.set_meta("lake_sort_bank",true)
 return bank

static func lake_tree_near(at:Vector2,beds:Array)->bool:
 for bed in beds:
  if at.distance_to(Vector2(bed[0]+.5,bed[1]+.5))<2.4:return true
 return false

static func lake_tree(view,at:Vector2,height:float,size:float,tint:Color):
 var trunk:=node(view,at)
 trunk.set_meta("lake_sort_tree",height)
 var art:=bank_plant(trunk,"arvore",at,height,Vector2(96,214)*size)
 art.name="Art"
 art.scale=Vector2.ONE*size
 art.modulate=tint
 view.occluders.append(trunk)

static func bank_corner(outline:PackedVector2Array,index:int)->Vector2:
 var incoming:=(outline[index]-outline[posmod(index-1,outline.size())]).normalized()
 var outgoing:=(outline[(index+1)%outline.size()]-outline[index]).normalized()
 var a:=Vector2(incoming.y,-incoming.x)
 var b:=Vector2(outgoing.y,-outgoing.x)
 var middle:=(a+b).normalized()
 return middle/maxf(.78,middle.dot(b))

static func bank_rock_strip(bank:Node2D,p:Vector2,q:Vector2,a:float,b:float,bottom_a:float,bottom_b:float,tint:Color,cliff:Material):
 if a<=bottom_a+.01 and b<=bottom_b+.01:return
 var x:float=(p.x-p.y)*32.0
 var y:float=(q.x-q.y)*32.0
 quad(bank,[[p,a],[q,b],[q,bottom_b],[p,bottom_a]],tint,cliff,[Vector2(x,a),Vector2(y,b),Vector2(y,bottom_b),Vector2(x,bottom_a)])

static func bank_rock_lip(bank:Node2D,p:Vector2,q:Vector2,a:float,b:float,index:int):
 var lip:=2.5
 quad(bank,[[p,a],[q,b],[q,b-lip],[p,a-lip]],Color("718844"))
 var tuft:=p.lerp(q,.24)
 var top:=lerpf(a,b,.24)
 var next:=p.lerp(q,.59)
 var end:=lerpf(a,b,.59)
 var fall:=3.0+float(posmod(index*7,5))
 quad(bank,[[tuft,top-lip],[next,end-lip],[next,end-fall],[tuft,top-fall]],Color("596b3b"))

static func bank_plant(bank:Node2D,name:String,at:Vector2,height:float,pivot:Vector2)->Sprite2D:
 var art:=Sprite2D.new()
 art.texture=texture("pecas/"+name+".png")
 art.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
 art.centered=false
 art.position=iso(at,height)-bank.position-pivot
 bank.add_child(art)
 return art

static func dress_arena(view):
 var beds:Array=view.model.data.blockout.get("treeBeds",[])
 for index in beds.size():
  var bed:Array=beds[index]
  var at:=Vector2(bed[0]+.5,bed[1]+.5)
  lake_tree(view,at,view.model.height_at(at)*64.0,[1.0,1.14,.84,1.20,1.03,.96,.88,.92][index%8],Color("a7bb9a"))
 for group in [
  [Vector2(18.1,25.7),"rochas"],[Vector2(19.05,25.95),"vegetacao"],[Vector2(21.65,26.32),"vegetacao"],
  [Vector2(22.95,26.41),"rochas"],[Vector2(27.8,25.9),"vegetacao"],[Vector2(29.4,25.65),"rochas"],
  [Vector2(30.6,25.1),"vegetacao"],[Vector2(32.48,24.2),"vegetacao"],[Vector2(33.9,23.75),"rochas"],
  [Vector2(35.2,20.85),"vegetacao"],[Vector2(35.1,17.5),"rochas"],[Vector2(15.2,22.7),"vegetacao"]]:
  var name:String=group[1]
  var rock:=name=="rochas"
  sprite(view,name,group[0],Vector2(56,66) if rock else Vector2(64,55),false)
 var apron=node(view,Vector2(25.1,28.3))
 apron.z_index=-1
 for stone in [[23.04,27.02,.51],[23.55,27.0,.43],[24.12,27.2,.40],[24.63,27.04,.37],[25.2,27.13,.43],[25.75,27.1,.48]]:
  shelf_stone(apron,Vector2(stone[0],stone[1]),0.0,float(stone[2]),2.0,int(stone[0]))
 for at in [Vector2(17.4,24.48),Vector2(18.92,25.1),Vector2(20.24,26.1),Vector2(27.7,26.28),Vector2(30.18,25.6),Vector2(32.5,24.16),Vector2(34.05,22.68),Vector2(34.6,20.3)]:
  reeds(view,at)

static func reeds(view,at:Vector2):
 var n=node(view,at)
 for index in 8:
  var foot:=at+Vector2(float(index%4-2)*.11,float(index/4)*.16)
  var lean:=Vector2((index%3-1)*.20,(index%4-2)*.15)
  var height:=11+posmod(index*17,24)
  var mid:=foot+lean*.24
  var tip:=foot+lean
  line(n,[[foot,0],[mid,height*.49],[tip,height]],Color("537841"),2)
  line(n,[[mid,height*.49],[tip,height]],Color("acb95d"),1)
  if index in [1,3,7]:
   line(n,[[tip,height-4],[tip,height+2]],Color("92513e"),3)
   line(n,[[tip+Vector2(-.023,0),height-3],[tip+Vector2(-.023,0),height+2]],Color("be7951"),1)

static func lake_shelf(view,outline:PackedVector2Array,depth:float):
 var shelf=node(view,Vector2.ZERO)
 shelf.z_index=-4
 var from:=outline[4].lerp(outline[5],.68)
 var to:=outline[5].lerp(outline[6],.78)
 var shore:=[from,outline[5],to]
 var inner:=[from+Vector2(-1.45,-.24),outline[5]+Vector2(-2.75,-1.05),to+Vector2(-.60,-1.65)]
 var heights:=[depth+18.0,depth+37.0,depth+15.0]
 for edge in 2:
  for index in 5:
   var start:=index*.2
   var finish:=(index+1)*.2
   var a:Vector2=shore[edge].lerp(shore[edge+1],start)
   var b:Vector2=shore[edge].lerp(shore[edge+1],finish)
   var c:Vector2=inner[edge].lerp(inner[edge+1],finish)
   var d:Vector2=inner[edge].lerp(inner[edge+1],start)
   var z1:=lerpf(heights[edge],heights[edge+1],start)
   var z2:=lerpf(heights[edge],heights[edge+1],finish)
   quad(shelf,[[d,z1],[c,z2],[c,depth],[d,depth]],Color("666b53"))
   quad(shelf,[[a,-1],[b,-1],[c,z2],[d,z1]],Color("7f785b"))
   for row in 3:
    var inward:=.24+row*.30
    var st:=.26 if (index+row)%2==0 else .68
    var at:=a.lerp(b,st).lerp(d.lerp(c,st),inward)
    var base:=lerpf(-1.0,lerpf(z1,z2,st),inward)
    var size:=.30+float((index+row*2)%4)*.085
    shelf_stone(shelf,at,base,size,float(row+2),index+row)
   if index in [1,3]:
    shelf_stone(shelf,d.lerp(c,.5).lerp(a.lerp(b,.5),-.20),depth,.37,8.0,index)

static func shelf_stone(parent:Node2D,at:Vector2,base:float,size:float,rise:float,tone:int):
 var a:=at+Vector2(-.62,-.40)*size
 var b:=at+Vector2(.46,-.52)*size
 var c:=at+Vector2(.84,-.06)*size
 var d:=at+Vector2(.58,.47)*size
 var e:=at+Vector2(-.24,.57)*size
 var f:=at+Vector2(-.79,.14)*size
 var top:=base+rise
 var light:=Color("b0a081") if tone%3==0 else Color("958d72")
 quad(parent,[[c,top-1],[d,top-1],[d,base],[c,base]],Color("756c59"))
 quad(parent,[[d,top-1],[e,top],[f,top-1],[f,base],[e,base],[d,base]],Color("645f53"))
 quad(parent,[[a,top-2],[b,top],[c,top-1],[d,top-1],[e,top],[f,top-1]],light)
 line(parent,[[f,top-1],[a,top-2],[b,top],[c,top-1]],Color("c3b194"))

static func clear_of_anchors(model,at:Vector2,margin:float)->bool:
 var pos=iso(at,model.height_at(at)*64)
 for e in model.data.events:
  if e.type=="item" or e.type=="saida" or e.type=="entrada" or e.type=="interacao":
   var p=Vector2(e.u+.5,e.v+.5);var delta=pos-iso(p,model.height_at(p)*64)
   if absf(delta.x)<margin and delta.y>-45 and delta.y<240:return false
 return true

static func sprite(view,name:String,at:Vector2,pivot:Vector2,occludes:bool)->Node2D:
 var n=node(view,at);var art=Sprite2D.new();art.name="Art";art.centered=false;art.texture=texture("pecas/"+name+".png");art.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
 if name=="arvore":n.set_meta("lake_sort_tree",view.model.height_at(at)*64.0)
 art.position=-pivot-Vector2(0,view.model.height_at(at)*64)
 n.add_child(art)
 var shadow=Polygon2D.new();var pts=PackedVector2Array()
 for i in 16:pts.append(Vector2(cos(i*TAU/16)*12,sin(i*TAU/16)*3)-Vector2(0,view.model.height_at(at)*64+8))
 shadow.polygon=pts;shadow.color=Color(.08,.16,.15,.18);n.add_child(shadow);n.move_child(shadow,0)
 if occludes:view.occluders.append(n)
 return n

static func dress_crossing(view):
 # Group silhouettes along the channel and at the foot of the terraces.
 var clusters=[
  ["vegetacao",Vector2(31.45,18.4)],["rochas",Vector2(30.2,17.6)],
  ["vegetacao",Vector2(27.65,18.25)],["vegetacao",Vector2(38.0,18.1)],
  ["rochas",Vector2(39.75,17.5)],["vegetacao",Vector2(40.7,18.3)],
  ["vegetacao",Vector2(37.5,27.0)],["rochas",Vector2(38.6,27.7)],
  ["vegetacao",Vector2(29.45,26.7)],["rochas",Vector2(27.4,27.5)],
  ["vegetacao",Vector2(36.6,12.5)],["vegetacao",Vector2(41.8,14.5)],
 ]
 for cluster in clusters:
  var at:Vector2=cluster[1]
  var cell:Dictionary=view.model.cell_at(Vector2i(at))
  if cell.get("material")!="grama" or cell.get("ramp")!=null or not view.model.point_walkable(at):continue
  sprite(view,cluster[0],at,Vector2(56,66) if cluster[0]=="rochas" else Vector2(64,55),false)

static func stairs(view,a:Vector2,c:Dictionary):
 const TREADS=[Color("c6b79d"),Color("ccbea3"),Color("d1c3aa"),Color("c7b99f")]
 var model=view.model
 var next:Dictionary=model.cell_at(Vector2i(a)+Vector2i.RIGHT)
 var is_outer:bool=next.get("ramp")==null
 for k in 4:
  var near_edge=a+Vector2(0,(k+1)*.25)
  var far_edge=a+Vector2(0,k*.25)
  var top:float=model.surface_height(c,Vector2(.5,k*.25))*64
  var bottom:float=model.surface_height(c,Vector2(.5,(k+1)*.25))*64
  var right=Vector2.RIGHT
  var step_node=node(view,near_edge+Vector2(.5,-.01))
  quad(step_node,[[far_edge,top],[far_edge+right,top],[near_edge+right,top],[near_edge,top]],TREADS[(k+int(a.y))%4])
  quad(step_node,[[near_edge,top],[near_edge+right,top],[near_edge+right,bottom],[near_edge,bottom]],Color("897b6b"))
  if is_outer:
   quad(step_node,[[far_edge+right,top],[near_edge+right,top],[near_edge+right,bottom],[far_edge+right,bottom]],Color("a19079"))
  line(step_node,[[near_edge,top],[near_edge+right,top]],Color("e9dcc2"))
  line(step_node,[[near_edge,bottom+1],[near_edge+right,bottom+1]],Color("6e6559"))
  var seam=far_edge+Vector2(.38 if k%2==0 else .61,0)
  line(step_node,[[seam,top],[seam+Vector2(0,.25),top]],Color("ac9e87"))

static func dock(view,at:Vector2):
 var n=node(view,at+Vector2(1.5,.5))
 platform(n,at,Vector2(3,1),1,-5,Color("9ba9a8"),Color("53656b"),Color("384b56"))
 for strip in range(1,12):
  var p:=at+Vector2(strip*.25,0)
  line(n,[[p,1],[p+Vector2.DOWN,1]],Color("768988"))
 for offset in [Vector2(.07,0),Vector2(2.93,0)]:
  var p:Vector2=at+offset
  var q:=p+Vector2(0,.96)
  for foot in [p,q]:
   line(n,[[foot,-5],[foot,28]],Color("3c4e57"),3)
   line(n,[[foot+Vector2(-.025,0),1],[foot+Vector2(-.025,0),28]],Color("a1b1ad"))
  for height in [16,28]:
   line(n,[[p,height],[q,height]],Color("475c65"),3)
   line(n,[[p,height+1],[q,height+1]],Color("a5b5b0"))

static func platform(parent:Node2D,at:Vector2,size:Vector2,top:float,bottom:float,cap:Color,near:Color,side:Color):
 var b:=at+Vector2(size.x,0)
 var c:=at+size
 var d:=at+Vector2(0,size.y)
 quad(parent,[[b,top],[c,top],[c,bottom],[b,bottom]],side)
 quad(parent,[[c,top],[d,top],[d,bottom],[c,bottom]],near)
 quad(parent,[[at,top],[b,top],[c,top],[d,top]],cap)

static func post(view):
 var n=node(view,Vector2(14,34));var atlas=texture("atlas.png")
 platform(n,Vector2(7.96,28.96),Vector2(6.08,5.08),2,-3,Color("969697"),Color("6f767b"),Color("505b65"))
 var faces=[{"w":[[Vector2(8,34),130],[Vector2(14,34),130],[Vector2(14,34),0],[Vector2(8,34),0]],"uv":[Vector2(0,128),Vector2(192,128),Vector2(192,258),Vector2(0,258)]},
 {"w":[[Vector2(14,29),130],[Vector2(14,34),130],[Vector2(14,34),0],[Vector2(14,29),0]],"uv":[Vector2(192,128),Vector2(352,128),Vector2(352,258),Vector2(192,258)]}]
 for face_spec in faces:
  var panel=quad(n,face_spec.w,Color.WHITE)
  panel.texture=atlas
  panel.uv=PackedVector2Array(face_spec.uv)
  if face_spec == faces[0]:
   panel.texture=texture("pecas/posto-referencia.png")
   panel.uv=PackedVector2Array([Vector2(94,161),Vector2(334,128),Vector2(334,274),Vector2(94,303)])
 var a=Vector2(7.8,28.8);var b=Vector2(14.2,28.8);var c=Vector2(14.2,34.2);var d=Vector2(7.8,34.2)
 quad(n,[[a,135],[b,135],[c,135],[d,135]],Color("f0dcc0"));quad(n,[[b,135],[c,135],[c,128],[b,128]],Color("485476"));quad(n,[[c,135],[d,135],[d,128],[c,128]],Color("303b58"))
 line(n,[[a,135],[b,135],[c,135],[d,135],[a,135]],Color("f7f3ee"),2)
 for seam in [9.0,10.3,11.6,12.9]:
  line(n,[[Vector2(seam,29.05),135],[Vector2(seam,33.98),135]],Color("d9c7ad"))
  line(n,[[Vector2(seam+.045,29.05),135],[Vector2(seam+.045,33.98),135]],Color("f9e9d2"))
 line(n,[[Vector2(8.0,33.91),135],[Vector2(14.02,33.91),135],[Vector2(14.02,29.0),135]],Color("c2b29b"))
 for mount in [Vector2(9.2,29.7),Vector2(11.76,29.7),Vector2(9.2,31),Vector2(11.76,31)]:
  platform(n,mount-Vector2(.1,.14),Vector2(.28,.28),138,135,Color("72858d"),Color("39485a"),Color("2b3a4c"))
  line(n,[[mount,138],[mount,150 if mount.y<30 else 170]],Color("334458"),4)
 var solar=quad(n,[[Vector2(9,29.5),149],[Vector2(12,29.5),149],[Vector2(12,31.2),172],[Vector2(9,31.2),172]],Color.WHITE)
 solar.texture=atlas;solar.uv=PackedVector2Array([Vector2(352,128),Vector2(432,128),Vector2(432,184),Vector2(352,184)])
 line(n,[[Vector2(9,29.5),149],[Vector2(12,29.5),149],[Vector2(12,31.2),172],[Vector2(9,31.2),172],[Vector2(9,29.5),149]],Color("d5dadd"),2)
 platform(n,Vector2(12,34),Vector2(2,.66),95,90,Color("596e82"),Color("35475b"),Color("263849"))
 var threshold=node(view,Vector2(13.2,34.65))
 platform(threshold,Vector2(12.42,34),Vector2(1.26,.65),4,0,Color("aab0ae"),Color("7a858a"),Color("606e76"))
 line(threshold,[[Vector2(12.45,34.54),4],[Vector2(13.65,34.54),4]],Color("d1d4cb"))
static func field_station(view):
 # Deck shares the walk plane. Fascia and plinths are visible at its perimeter.
 var wood=Color("b9a38a")
 var edge=Color("645f5c")
 var side=Color("80807a")
 var metal=Color("30465e")
 var flash=Color("657887")
 var plinth=node(view,Vector2(8,35))
 for foot in [Vector2(8.15,35.06),Vector2(13.87,35.06),Vector2(17.68,33.99)]:
  platform(plinth,foot-Vector2(.17,.16),Vector2(.36,.33),4,-2,Color("a2a49a"),edge,side)
 for panel in [Rect2(8,34,6,1.28),Rect2(14,31,4,3.28),Rect2(15.85,25.97,1.3,3.15)]:
  var deck=node(view,panel.end+Vector2(.035,.035))
  deck.z_index=-1
  platform(deck,panel.position,panel.size,1,-5,wood,edge,side)
  for index in range(ceili(panel.size.x/.23)):
   var a:Vector2=panel.position+Vector2(index*.23,0)
   var b:=a+Vector2(0,panel.size.y)
   line(deck,[[a,1],[b,1]],Color("907b6d"))
   line(deck,[[a+Vector2(.04,0),1],[b+Vector2(.04,0),1]],Color("cfb8a0"))
  var from:Vector2=panel.position+Vector2(0,panel.size.y)
  line(deck,[[from,1],[from+Vector2(panel.size.x,0),1]],Color("e2c9a9"),2)
 var apron=node(view,Vector2(13.25,35.73))
 for index in 3:
  platform(apron,Vector2(11.05,35.46-index*.14),Vector2(2.2,.21),float(index)-.5,float(index)-2.5,Color("d2bd9e"),edge,side)
 var ramp=node(view,Vector2(10.44,36.02))
 var r0=Vector2(8.48,35.08)
 var r1=Vector2(10.1,36.0)
 var r2=Vector2(8.48,36.0)
 var r3=Vector2(10.1,35.08)
 quad(ramp,[[r0,1],[r3,1],[r1,0],[r2,0]],Color("a0a4a0"))
 for strip in 10:
  var t:=strip*.1
  line(ramp,[[r0.lerp(r2,t),1-t],[r3.lerp(r1,t),1-t]],flash)
 for side_pair in [[r0,r2],[r3,r1]]:
  var a:Vector2=side_pair[0]
  var b:Vector2=side_pair[1]
  for foot in [a,b]:
   line(ramp,[[foot,1],[foot,24]],metal,3)
  line(ramp,[[a,25],[b,24]],metal,3)
  line(ramp,[[a,26],[b,25]],Color("c3c9c2"))

 var wing=Canopy.new()
 wing.world=view
 wing.cover=Rect2(13.7,30.55,4.75,3.78)
 wing.position=iso(Vector2(17.95,33.82))
 view.actors.add_child(wing)
 var rear=Vector2(14,31.08)
 var outer=Vector2(17.97,31.08)
 for foot in [rear,outer,Vector2(14.05,33.88),Vector2(17.93,33.88)]:
  platform(wing,foot-Vector2(.093,.093),Vector2(.186,.186),103,2,flash,metal,Color("20334a"))
  platform(wing,foot-Vector2(.15,.15),Vector2(.30,.30),9,1,flash,metal,Color("233247"))
  line(wing,[[foot,85],[foot+Vector2(-.34 if foot.x>16 else .34,0),108]],metal,5)
 var bench=node(view,Vector2(15.38,31.95))
 platform(bench,Vector2(14.20,31.13),Vector2(2.25,.72),48,42,Color("ebd5af"),Color("a3866c"),Color("795e55"))
 platform(bench,Vector2(14.26,31.18),Vector2(2.11,.60),15,10,Color("829399"),metal,Color("22394f"))
 for foot in [Vector2(14.3,31.73),Vector2(16.33,31.73),Vector2(16.33,31.25)]:
  line(bench,[[foot,3],[foot,42]],metal,4)
  line(bench,[[foot+Vector2(-.028,0),4],[foot+Vector2(-.028,0),41]],flash)
 for index in 4:
  var jar:=Vector2(14.38+index*.22,31.35)
  platform(bench,jar,Vector2(.12,.15),60-index%2*3,48,Color("dae4d7"),Color("81b4ad"),Color("548384"))
  line(bench,[[jar+Vector2(0,.15),52],[jar+Vector2(.12,.15),52]],Color("d3ede0"))
 platform(bench,Vector2(15.43,31.28),Vector2(.71,.4),56,48,flash,metal,Color("20354a"))
 platform(bench,Vector2(15.59,31.27),Vector2(.46,.21),69,56,Color("48667b"),metal,Color("20354a"))
 quad(bench,[[Vector2(15.63,31.49),66],[Vector2(16.00,31.49),66],[Vector2(16.00,31.49),59],[Vector2(15.63,31.49),59]],Color("5bb5ae"))
 line(bench,[[Vector2(15.69,31.5),62],[Vector2(15.83,31.5),64],[Vector2(15.96,31.5),62]],Color("c1e5d4"))
 var cabinet=node(view,Vector2(17.0,31.87))
 platform(cabinet,Vector2(16.55,31.14),Vector2(.87,.72),64,1,Color("70879a"),metal,Color("25364b"))
 for height in [23,42,60]:
  line(cabinet,[[Vector2(16.61,31.87),height],[Vector2(17.36,31.87),height]],Color("29384e"),2)
  line(cabinet,[[Vector2(16.86,31.88),height-6],[Vector2(17.11,31.88),height-6]],Color("afc1c3"))
 sprite(view,"resgate",Vector2(17.63,31.93),Vector2(40,92),false)

 var canopy=Canopy.new()
 canopy.world=view
 canopy.cover=Rect2(13.7,30.55,4.75,3.78)
 canopy.position=iso(Vector2(18.4,34.25))
 view.actors.add_child(canopy)
 var p=Vector2(13.92,30.85)
 var q=Vector2(18.18,30.85)
 var r=Vector2(18.18,34.19)
 var s=Vector2(13.92,34.19)
 quad(canopy,[[p,120],[q,120],[r,108],[s,108]],Color("eeD9bd"))
 quad(canopy,[[q,120],[r,108],[r,100],[q,112]],Color("405877"))
 quad(canopy,[[r,108],[s,108],[s,100],[r,100]],metal)
 line(canopy,[[p,120],[q,120],[r,108],[s,108]],Color("f8ebd7"),2)
 for seam in [14.74,15.82,16.9,17.98]:
  line(canopy,[[Vector2(seam,30.91),120],[Vector2(seam,34.15),108]],Color("cdbcaa"))
  line(canopy,[[Vector2(seam+.045,30.91),120],[Vector2(seam+.045,34.15),108]],Color("f9e6cf"))
 line(canopy,[[Vector2(15.1,34.16),102],[Vector2(16.25,34.16),102]],Color("a17d57"),4)
 line(canopy,[[Vector2(15.14,34.17),102],[Vector2(16.21,34.17),102]],Color("ffe1a0"),2)
 sensor(view,Vector2(17.68,27.22),0)

static func sensor(view,at:Vector2,base:float):
 var on_ground:=is_zero_approx(base)
 var n=node(view,at);base+=view.model.height_at(at)*64
 if on_ground:
  platform(n,at-Vector2(.29,.25),Vector2(.58,.5),4,0,Color("a9a597"),Color("807e70"),Color("686a62"))
 line(n,[[at,base+4],[at,base+53]],Color("3b4e5b"),4)
 line(n,[[at+Vector2(-.025,0),base+5],[at+Vector2(-.025,0),base+52]],Color("9fafaf"))
 platform(n,at+Vector2(.02,.01),Vector2(.29,.24),base+29,base+14,Color("d0d3ca"),Color("9daead"),Color("6c8086"))
 for slit in range(3):
  var z:=base+18+slit*3
  line(n,[[at+Vector2(.075,.25),z],[at+Vector2(.23,.25),z]],Color("62757d"))
 var west:=at+Vector2(-.22,.12)
 var east:=at+Vector2(.22,-.12)
 line(n,[[west,base+47],[east,base+47]],Color("637e86"),2)
 for point in [west,east]:
  platform(n,point-Vector2(.07,.07),Vector2(.14,.14),base+50,base+45,Color("b1c0ba"),Color("6e8287"),Color("425d68"))

static func fragment(view,at:Vector2):
 var n=node(view,at);var h=view.model.height_at(at)*64
 quad(n,[[at,h],[at+Vector2(.7,0),h],[at+Vector2(.7,0),h+28],[at,h+28]],Color("9da9b5"))
 line(n,[[at+Vector2(.2,0),h+14],[at+Vector2(.35,0),h+22],[at+Vector2(.5,0),h+14],[at+Vector2(.35,0),h+6],[at+Vector2(.2,0),h+14]],Color("627493"))
