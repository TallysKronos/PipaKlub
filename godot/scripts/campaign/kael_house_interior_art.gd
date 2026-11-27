extends RefCounted
## Native isometric planes. Furniture bases and collision share the data footprints.
const INK := Color("303b58")
const BLUE := Color("2b5ba5")
const WOOD := Color("c59a70")
const WALL := Color("f0dcc0")
const HONEY := Color("ffdfa7")
const CONTACT := Color(0.15, 0.19, 0.29, .19)
const HousePrimitives = preload("res://scripts/campaign/house_modern.gd")
const PAINTED := {
	"cama": preload("res://assets/campaign/kael-interior-painted/cama.png"),
	"bancada": preload("res://assets/campaign/kael-interior-painted/bancada.png"),
	"cadeira-estudo": preload("res://assets/campaign/kael-interior-painted/cadeira-estudo.png"),
	"armario": preload("res://assets/campaign/kael-interior-painted/armario.png"),
	"tv": preload("res://assets/campaign/kael-interior-painted/tv.png"),
	"estante": preload("res://assets/campaign/kael-interior-painted/estante.png"),
	"sofa": preload("res://assets/campaign/kael-interior-painted/sofa.png"),
	"mesa-centro": preload("res://assets/campaign/kael-interior-painted/mesa-centro.png"),
	"mesa-jantar": preload("res://assets/campaign/kael-interior-painted/mesa-jantar.png"),
	"cadeira": preload("res://assets/campaign/kael-interior-painted/cadeira.png"),
	"geladeira": preload("res://assets/campaign/kael-interior-painted/geladeira.png"),
	"vaso": preload("res://assets/campaign/kael-interior-painted/vaso.png"),
	"cozinha": preload("res://assets/campaign/kael-interior-painted/cozinha.png"),
	"quadro": preload("res://assets/campaign/kael-interior-painted/quadro.png"),
	"janela": preload("res://assets/campaign/kael-interior-painted/janela.png"),
	"varanda": preload("res://assets/campaign/kael-interior-painted/varanda.png")
}

## Floor-contact pixels from casa_kael_pintura_interior.gd, after native reprojection.
const FLOOR_CONTACT := {
	"sofa":Vector2(39,124), "mesa-centro":Vector2(35,76), "mesa-jantar":Vector2(76,97),
	"geladeira":Vector2(45,159), "cama":Vector2(103,138), "bancada":Vector2(37,156),
	"armario":Vector2(54,159), "tv":Vector2(56,96), "estante":Vector2(21,126)
}

static func paint_sprite(root: Node2D, id: String, anchor: Vector2, horizontal_origin: float, flip: bool = false) -> void:
	var sprite := Sprite2D.new()
	sprite.name = "Painted_" + id
	sprite.texture = PAINTED[id]
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = false
	var offset: Vector2 = FLOOR_CONTACT.get(id,Vector2(sprite.texture.get_width()*horizontal_origin,sprite.texture.get_height()))
	sprite.position = (anchor - offset).round()
	sprite.flip_h = flip
	root.add_child(sprite)

static func p(room, u: float, v: float, height: float = 0) -> Vector2:
	return (room.project(Vector2(384 + u * 96, 288 + v * 96)) - Vector2(0, height)).round()

static func face(root: Node2D, points: Array, color: Color) -> void:
	HousePrimitives.poly(root, PackedVector2Array(points), color, false)

static func stroke(root: Node2D, a: Vector2, b: Vector2, color: Color, width: float = 1) -> void:
	var edge := Line2D.new()
	edge.points = PackedVector2Array([a,b])
	edge.default_color = color
	edge.width = width
	root.add_child(edge)

static func pixels(root: Node2D, at: Vector2, size: Vector2, color: Color) -> void:
	face(root,[at,at+Vector2(size.x,0),at+size,at+Vector2(0,size.y)],color)

static func top(room, root: Node2D, r: Rect2, z: float, color: Color) -> void:
	face(root,[p(room,r.position.x,r.position.y,z),p(room,r.end.x,r.position.y,z),p(room,r.end.x,r.end.y,z),p(room,r.position.x,r.end.y,z)],color)

static func panel(room, root: Node2D, a: Vector2, b: Vector2, low: float, high: float, color: Color) -> void:
	face(root,[p(room,a.x,a.y,low),p(room,b.x,b.y,low),p(room,b.x,b.y,high),p(room,a.x,a.y,high)],color)

static func box(room, root: Node2D, r: Rect2, low: float, high: float, color: Color) -> void:
	var corner := r.end
	panel(room,root,Vector2(r.end.x,r.position.y),corner,low,high,color.darkened(.24))
	panel(room,root,Vector2(r.position.x,r.end.y),corner,low,high,color.darkened(.10))
	top(room,root,r,high,color.lightened(.12))
	stroke(root,p(room,r.position.x,r.end.y,high),p(room,r.end.x,r.end.y,high),color.lightened(.23))
	stroke(root,p(room,r.end.x,r.end.y,high),p(room,r.end.x,r.end.y,low),color.darkened(.32))
	stroke(root,p(room,r.position.x,r.end.y,low),p(room,r.end.x,r.end.y,low),color.darkened(.39))
	stroke(root,p(room,r.end.x,r.end.y,low),p(room,r.end.x,r.position.y,low),color.darkened(.39))

static func rug_art(room, root: Node2D, r: Rect2) -> void:
	top(room,root,r,.1,Color("8a99b0"))
	top(room,root,r.grow(-.075),.1,Color("f0dcc0"))
	top(room,root,r.grow(-.24),.1,Color("5f80a8"))
	top(room,root,r.grow(-.32),.1,Color("7294bb"))
	for side in [r.position.x+.34,r.end.x-.35]:
		for i in ceili((r.size.y-.7)/.19):
			var v := r.position.y+.35+i*.19
			top(room,root,Rect2(side-.045,v,.09,.096),.2,Color("9bb6ca"))
	for corner in [r.position+Vector2(.38,.39),r.end-Vector2(.38,.45)]:
		top(room,root,Rect2(corner-Vector2(.13,.10),Vector2(.26,.20)),.2,Color("ecd4aa"))

static func build_floor(room) -> void:
	var root := Node2D.new()
	root.name = "KaelHouseInteriorFloor"
	room.add_child(root)
	var upstairs: bool = room.data.upperFloor
	var stair: Rect2 = room.data.stair
	panel(room,root,Vector2(0,11),Vector2(15,11),-11,0,Color("9da9b5"))
	panel(room,root,Vector2(15,0),Vector2(15,11),-11,0,Color("788497"))
	for u in range(0,15):
		for v in range(0,11):
			var tile := Rect2(u,v,1,1)
			var color := (Color("d9c2a6") if upstairs else Color("d8d0c2")).darkened(float((u*13+v*11)%5)*.012)
			if upstairs and tile.intersects(stair):
				# Split tiles at the well so the floor surface ends exactly at the rail.
				for section in [Rect2(0,0,stair.position.x,11),Rect2(stair.end.x,0,15-stair.end.x,11),
					Rect2(stair.position.x,0,stair.size.x,stair.position.y),
					Rect2(stair.position.x,stair.end.y,stair.size.x,11-stair.end.y)]:
					var cut: Rect2 = tile.intersection(section)
					if cut.has_area():top(room,root,cut,0,color)
			else:
				top(room,root,tile,0,color)
			var seam := Color("bdb5aa")
			if not upstairs or not tile.intersects(stair):
				stroke(root,p(room,u,v),p(room,u+1,v),seam)
				stroke(root,p(room,u,v),p(room,u,v+1),seam)
				if upstairs:
					for lane in [0.30,0.66]:
						stroke(root,p(room,u,v+lane),p(room,u+1,v+lane),Color("b99f87"))
				elif (u*7+v*3)%5==0:
					stroke(root,p(room,u+.37,v+.45),p(room,u+.61,v+.45),Color("e5ddd0"))
	# One set of projected daylight bands, confined to the living/study side.
	for i in 3:
		var v := 1.7+float(i)*1.34
		face(root,[p(room,.1,v),p(room,4.35,v+1.14),p(room,4.35,v+1.91),p(room,.1,v+.89)],Color(1.0,.92,.72,.24))
	panel(room,root,Vector2(0,0),Vector2(0,11),0,136,Color("ddc4ac"))
	panel(room,root,Vector2(0,0),Vector2(15,0),0,136,WALL)
	panel(room,root,Vector2(0,0),Vector2(0,11),0,9,Color("a88e80"))
	panel(room,root,Vector2(0,0),Vector2(15,0),0,9,Color("b69c89"))
	stroke(root,p(room,0,11,136),p(room,0,0,136),Color("f7f3ee"),3)
	stroke(root,p(room,0,0,136),p(room,15,0,136),Color("f7f3ee"),3)
	paint_sprite(root,"janela",p(room,0,6.00,60),0)
	paint_sprite(root,"quadro",p(room,8.45 if upstairs else 5.9,0,72),1)
	var rug := Rect2(2.48,1.95,2.72,3.25) if not upstairs else Rect2(5.1,4.3,4.7,3.25)
	rug_art(room,root,rug)
	for prop in room.data.props:
		if prop.id not in ["escada","batente"]:
			var footprint: Rect2 = prop.bounds
			if FLOOR_CONTACT.has(prop.id):
				var sprite_width: float = PAINTED[prop.id].get_width()
				var size_ratio := minf(1.0,sprite_width/((footprint.size.x+footprint.size.y)*32.0))
				var base_size := footprint.size*size_ratio
				footprint = Rect2(footprint.end-base_size,base_size)
			top(room,root,Rect2(footprint.position+Vector2(.09,.11),footprint.size+Vector2(.11,.09)),.15,CONTACT)
	if not upstairs:
		top(room,root,Rect2(stair.position+Vector2(.02,-.85),stair.size+Vector2(.31,.94)),.15,CONTACT)
		top(room,root,Rect2(4.95,10.72,2.2,.52),.15,Color("788497"))
		for bounds in [Rect2(0,10.88,4.95,.12),Rect2(7.15,10.88,5.1,.12)]:
			box(room,root,bounds,0,13,WALL)
	else:
		paint_sprite(root,"varanda",p(room,14.55,0,1),1)

static func stair_art(room, root: Node2D) -> void:
	var r: Rect2 = room.data.stair
	var upstairs: bool = room.data.upperFloor
	if upstairs:
		top(room,root,r,.6,Color("253448"))
		var opening := PackedVector2Array([p(room,r.position.x,r.position.y),p(room,r.end.x,r.position.y),
			p(room,r.end.x,r.end.y),p(room,r.position.x,r.end.y)])
		for i in range(16,-1,-1):
			var v0 := lerpf(r.position.y,r.end.y,float(i)/17)
			var v1 := lerpf(r.position.y,r.end.y,float(i+1)/17)
			var z := -float(i)*8
			var tread := PackedVector2Array([p(room,r.position.x,v0,z),p(room,r.end.x,v0,z),
				p(room,r.end.x,v1,z),p(room,r.position.x,v1,z)])
			for clipped in Geometry2D.intersect_polygons(tread,opening):
				HousePrimitives.poly(root,clipped,WOOD.darkened(.12+float(i)*.037),false)
	else:
		box(room,root,Rect2(r.position.x,3.45,r.size.x,.9),0,136,Color("b98a60"))
		for i in 17:
			var v0 := lerpf(r.position.y,r.end.y,float(i)/17)
			var v1 := lerpf(r.position.y,r.end.y,float(i+1)/17)
			var z := (17-i)*8.0
			var tread := Rect2(r.position.x,v0,r.size.x,v1-v0)
			box(room,root,tread,0,z,Color("b58562"))
			panel(room,root,Vector2(r.position.x,v1),Vector2(r.end.x,v1),z-8,z-2,Color("ac7551"))
			top(room,root,tread,z,Color("e3b77e") if i%3 else Color("d8a873"))
			stroke(root,p(room,r.position.x+.02,v1-.025,z),p(room,r.end.x-.02,v1-.025,z),HONEY)
			stroke(root,p(room,r.position.x+.23,v0+.08,z),p(room,r.position.x+.98,v0+.08,z),Color("be8c63"))
		# A solid stringer with a beveled edge supports the stair along its outer face.
		var u := r.end.x
		panel(room,root,Vector2(u,3.45),Vector2(u,r.end.y),0,5,Color("846451"))
		face(root,[p(room,u,3.48,130),p(room,u,r.end.y,4),p(room,u,r.end.y,8),p(room,u,3.48,136)],Color("8d654e"))
		stroke(root,p(room,u,3.48,136),p(room,u,r.end.y,8),Color("e0b683"))
	for u in [r.position.x+.05,r.end.x-.05] if upstairs else [r.end.x-.05]:
		var first := Vector2.ZERO
		var last := Vector2.ZERO
		for i in 5:
			var v := lerpf(r.position.y,r.end.y,float(i)/4)
			var z := 0.0 if upstairs else lerpf(136,8,float(i)/4)
			var at := p(room,u,v,z+42)
			stroke(root,p(room,u,v,z),at,INK,3)
			stroke(root,p(room,u,v,z+3)-Vector2(1,0),at-Vector2(1,0),Color("7487a1"))
			if i==0:first=at
			last=at
		stroke(root,first,last,INK,4)
		stroke(root,first-Vector2(0,2),last-Vector2(0,2),Color("8a99b0"))
		var inner := Vector2(0,15)
		stroke(root,first+inner,last+inner,Color("465877"),2)
	if upstairs:
		stroke(root,p(room,r.position.x,r.end.y,42),p(room,r.end.x,r.end.y,42),INK,4)

static func create_prop(room, prop: Dictionary) -> Node2D:
	var root := Node2D.new()
	root.name = "Kael_" + str(prop.id)
	var r: Rect2 = prop.bounds
	var h: float = prop.height
	if PAINTED.has(prop.id):
		var left := p(room,r.position.x,r.end.y)
		var right := p(room,r.end.x,r.position.y)
		var near := p(room,r.end.x,r.end.y)
		if FLOOR_CONTACT.has(prop.id):
			paint_sprite(root,prop.id,near,.5)
			return root
		var center := (left.x+right.x)*.5
		var depth := near.y
		if prop.id == "cozinha":
			center -= 6
		if prop.id == "cadeira-estudo" or prop.id == "vaso":
			depth -= 7
		var flip: bool = prop.id == "cadeira" and r.position.y < 3.0
		paint_sprite(root,prop.id,Vector2(center,depth),.5,flip)
		return root
	if prop.id == "escada":
		stair_art(room,root)
	elif prop.id == "batente":
		for u in [r.position.x,r.end.x-.12]:
			box(room,root,Rect2(u,r.position.y,.12,.16),0,h,INK)
		box(room,root,Rect2(r.position.x,r.position.y,r.size.x,.16),h,h+5,BLUE)
	return root
