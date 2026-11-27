extends RefCounted
## Pixel-aligned modular bridge. Each rail span sorts with its own ground anchor.
const WOOD = [Color("d3af7e"), Color("dabb8d"), Color("d5b383"), Color("ddbf91")]
const STEEL_DARK = Color("283640")
const STEEL = Color("4a626e")
const STEEL_LIGHT = Color("9bafb0")
const STONE = Color("aea08d")
const STONE_LIGHT = Color("d9cbb2")
const STONE_SHADE = Color("796e64")

static func build(view, place: Callable, face: Callable, stroke: Callable) -> void:
 var water: float = view.model.data.blockout.waterElevation
 for row in 18:
  var v := 18.0 + row * .5
  var floor_node: Node2D = place.call(view, Vector2(34.5,v+.25))
  var west := Vector2(33,v)
  var east := Vector2(36,v)
  var west_end := west + Vector2(0,.5)
  var east_end := east + Vector2(0,.5)
  var timber: Color=WOOD[posmod(row*7+row/3,WOOD.size())]
  face.call(floor_node,[[west,0],[east,0],[east_end,0],[west_end,0]],timber)
  stroke.call(floor_node,[[west_end,0],[east_end,0]],Color("a27f59"))
  stroke.call(floor_node,[[west+Vector2(0,.07),0],[east+Vector2(0,.07),0]],timber.lightened(.10))
  face.call(floor_node,[[west,0],[west+Vector2(.14,0),0],[west_end+Vector2(.14,0),0],[west_end,0]],timber.darkened(.12))
  var knot := west+Vector2(.45+posmod(row*13,20)*.105,.22)
  stroke.call(floor_node,[[knot,0],[knot+Vector2(.15+posmod(row,3)*.07,0),0]],timber.darkened(.14))
  for x in [33.19,35.81]:
   stroke.call(floor_node,[[Vector2(x,v+.35),0],[Vector2(x+.07,v+.35),0]],Color("88705b"))

 # The supports sit on either side of the water aperture. The cap reaches the
 # deck and keeps its top flush with the walking surface.
 var banks: Array = [19.6,25.2] if view.model.data.blockout.area=="b" else [19.35,24.95]
 for bank in banks:
  var support:Node2D=place.call(view,Vector2(34.5,bank))
  support.z_index=-1
  slab(support,face,Vector2(32.83,bank-.28),Vector2(3.34,.56),-4,water-17,STONE,STONE_SHADE,STONE_LIGHT)
  slab(support,face,Vector2(32.74,bank-.38),Vector2(3.52,.76),0,-6,STONE_LIGHT,STONE,STONE_LIGHT)
  var brace_z:float=water-5
  for side in [33.07,35.93]:
   var from:=Vector2(side,bank)
   var to:=Vector2(side,bank+(.92 if bank<22 else -.92))
   face.call(support,[[from,brace_z],[to,-8],[to,-14],[from,brace_z-5]],STEEL_DARK)
   stroke.call(support,[[from,brace_z+1],[to,-9]],STEEL_LIGHT)
 for side in [33.0,36.0]:
  for row in range(18,27):
   var a:=Vector2(side,row)
   var b:=a+Vector2.DOWN
   var rail:Node2D=place.call(view,(a+b)*.5)
   face.call(rail,[[a,0],[b,0],[b,-9],[a,-9]],STEEL_DARK)
   stroke.call(rail,[[a,-2],[b,-2]],STEEL_LIGHT)
   stroke.call(rail,[[a,-6],[b,-6]],STEEL)
   for height in [14,24,34]:
    face.call(rail,[[a,height+2],[b,height+2],[b,height-1],[a,height-1]],STEEL_DARK)
    stroke.call(rail,[[a,height+1],[b,height+1]],STEEL_LIGHT if height==34 else STEEL)
   if row%2==0:
    upright(rail,face,stroke,a,side)
  var last:=Vector2(side,27)
  upright(place.call(view,last),face,stroke,last,side)

static func upright(parent:Node2D,face:Callable,stroke:Callable,at:Vector2,side:float)->void:
 var inset:=.105 if side<34 else -.105
 var base:=at+Vector2(minf(0,inset)-.03,-.09)
 slab(parent,face,base,Vector2(.17,.18),2,0,STEEL,STEEL_DARK,STEEL_LIGHT)
 stroke.call(parent,[[at,2],[at,36]],STEEL_DARK,4.0)
 stroke.call(parent,[[at+Vector2(-.035,0),4],[at+Vector2(-.035,0),35]],STEEL_LIGHT)

static func slab(parent:Node2D,face:Callable,at:Vector2,size:Vector2,top:float,bottom:float,near:Color,shadow:Color,cap:Color)->void:
 var b:=at+Vector2(size.x,0)
 var c:=at+size
 var d:=at+Vector2(0,size.y)
 face.call(parent,[[b,top],[c,top],[c,bottom],[b,bottom]],shadow)
 face.call(parent,[[c,top],[d,top],[d,bottom],[c,bottom]],near)
 face.call(parent,[[at,top],[b,top],[c,top],[d,top]],cap)
