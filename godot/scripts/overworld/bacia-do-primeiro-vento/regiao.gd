extends Node3D

const Ecology := preload("res://scripts/overworld/bacia-do-primeiro-vento/ecologia.gd")
const Avatar := preload("res://scripts/avatar.gd")
const Water := preload("res://shaders/bacia_agua.gdshader")
const DATA := "res://assets/overworld/bacia-do-primeiro-vento/regiao.json"
const SHEETS := "res://assets/campaign/overworld-animations-v1/manifest.json"
const COMPASS := Vector3(24, 29, 24)
const WILDLIFE_NAMES := {"capivara-boia":"Capiboia", "aurorastro-jovem":"Aurorastro Jovem", "azulao":"Azulão", "mormaco":"Mormaço"}
const CAUTIOUS := ["carcara","azulao","caravento","fendafolha","dirum","alvaneve"]
var data: Dictionary
var width := 0
var depth := 0
var actor := Vector2.ZERO
var player: Sprite3D
var avatar: Node2D
var camera: Camera3D
var follower: Dictionary
var fauna: Array[Dictionary] = []
var entries := {}
var elapsed := 0.0
var overview := false
var zoom := 24.0
var hint: Label
var chapter: Label
var discoveries: Label
var map_dot: ColorRect
var map_box: TextureRect
var cave_roof: Node3D
var found := {}
var tracked := ""
var solid_grid := {}
var lake_water: ShaderMaterial
var spray: MultiMesh
var spray_sources: Array[Vector3] = []

func _ready() -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	entries = JSON.parse_string(FileAccess.get_file_as_string(SHEETS))
	width = data.w
	depth = data.h
	actor = Vector2(data.spawn.u, data.spawn.v)
	_environment()
	_build_ground()
	_build_structures()
	Ecology.add_flora(self, data.props, Callable(self,"height_at"))
	for p: Dictionary in data.props:
		if p.type in ["arvore","pinheiro","rocha"]: _register_solid(Vector3(p.u,p.scale*.34,p.v))
	_create_actors()
	_make_hud()
	_update_camera(1.0)
	_update_hud()
	print("Bacia pronta · ", width, " × ", depth, " · ", fauna.size(), " Soulmonsters selvagens animados")

func _register_solid(obstacle: Vector3) -> void:
	var key := Vector2i(floori(obstacle.x/4.0),floori(obstacle.z/4.0))
	if not solid_grid.has(key): solid_grid[key] = []
	solid_grid[key].append(obstacle)

func _cell(u: int, v: int) -> Dictionary:
	if u<0 or v<0 or u>=width or v>=depth: return {}
	return data.cells[v*width+u]

func _corner(u: int,v: int) -> float:
	return float(data.corners[v*(width+1)+u])

func terrain_y(u: float,v: float) -> float:
	return _sample(data.corners,u,v)

func _sample(field: Array,u: float,v: float) -> float:
	var x := clampi(floori(u),0,width-1)
	var z := clampi(floori(v),0,depth-1)
	var a := clampf(u-x,0,1)
	var b := clampf(v-z,0,1)
	var i := z*(width+1)+x
	var top := float(field[i])
	var bottom := float(field[i+width+2])
	if a>=b: return lerpf(top,bottom,b)+(float(field[i+1])-top)*(a-b)
	return lerpf(top,bottom,a)+(float(field[i+width+1])-top)*(b-a)

func height_at(u: float,v: float) -> float:
	var ground := terrain_y(u,v)
	for item: Dictionary in data.bridges:
		var across := absf(u-float(item.u))
		if absf(v-float(item.v))<=1.5 and across<=5.0:
			var bank := maxf(terrain_y(u,item.v-1.35),terrain_y(u,item.v+1.35))
			bank=maxf(bank,terrain_y(u,item.v))
			return maxf(float(item.height),bank)+.085
	return ground

func _environment() -> void:
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("#263e53")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("#dbe7ff")
	world.environment.ambient_light_energy = .48
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55,-125,0)
	sun.light_color = Color("#fff0ce")
	sun.light_energy = .47
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 85.0
	add_child(sun)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = zoom
	camera.far = 450
	add_child(camera)
	camera.make_current()

func _surface() -> SurfaceTool:
	var surf := SurfaceTool.new()
	surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	surf.set_smooth_group(-1)
	return surf

func _quad(surf: SurfaceTool, a: Vector3,b: Vector3,c: Vector3,d: Vector3,tint: Color) -> void:
	for p: Vector3 in [a,b,c,a,c,d]:
		surf.set_color(tint)
		surf.add_vertex(p)

func _put_surface(surf: SurfaceTool, material: Material, parent: Node3D = self) -> void:
	surf.generate_normals()
	var node := MeshInstance3D.new()
	node.mesh = surf.commit()
	node.material_override = material
	parent.add_child(node)

func _palette_at(u: int,v: int) -> Color:
	var tint := Color(0,0,0,0)
	for dz in [-1,0]:
		for dx in [-1,0]:
			var c := _cell(clampi(u+dx,0,width-1),clampi(v+dz,0,depth-1))
			var pigment: Color=Ecology.PALETTE[c.biome]
			# Encode trail coverage separately so grass never fades into road dust.
			pigment.a=float(c.path) if not c.bridge else 0.
			tint+=pigment*.25
	return tint

# Clip the same two triangles that support Kael to the actual shoreline.
func _wet_triangle(surface: SurfaceTool, points: Array, heights: Array) -> void:
	var polygon: Array[Vector3] = []
	var depths: Array[float] = []
	for i in 3:
		var j := (i+1)%3
		var da: float = heights[i]-points[i].y
		var db: float = heights[j]-points[j].y
		var a: Vector3 = Vector3(points[i].x,heights[i],points[i].z)
		var b: Vector3 = Vector3(points[j].x,heights[j],points[j].z)
		if da>0:
			polygon.append(a)
			depths.append(da)
		if (da>0)!=(db>0):
			polygon.append(a.lerp(b,da/(da-db)))
			depths.append(0)
	for k in range(1,polygon.size()-1):
		for ix in [0,k,k+1]:
			surface.set_color(Color(clampf(depths[ix]/2.1,0,1),0,0,1))
			surface.add_vertex(polygon[ix]+Vector3.UP*.008)

func _build_ground() -> void:
	var land := _surface()
	var liquid := _surface()
	var magma := _surface()
	var deck := _surface()
	var colors := PackedColorArray()
	var gradients := PackedVector2Array()
	for z in depth+1:
		for x in width+1:
			colors.append(_palette_at(x,z))
			var dx := (_corner(mini(width,x+1),z)-_corner(maxi(0,x-1),z))*.5
			var dz := (_corner(x,mini(depth,z+1))-_corner(x,maxi(0,z-1)))*.5
			gradients.append(Vector2(dx,dz))
	for v in depth:
		for u in width:
			var a := Vector3(u,_corner(u,v),v)
			var b := Vector3(u+1,_corner(u+1,v),v)
			var c := Vector3(u+1,_corner(u+1,v+1),v+1)
			var d := Vector3(u,_corner(u,v+1),v+1)
			var i := v*(width+1)+u
			var corners := [i,i+1,i+width+2,i+width+1]
			var p := [a,b,c,d]
			for ix in [0,1,2,0,2,3]:
				land.set_uv(gradients[corners[ix]])
				land.set_color(colors[corners[ix]])
				land.add_vertex(p[ix])
			var levels := [data.levels[corners[0]],data.levels[corners[1]],data.levels[corners[2]],data.levels[corners[3]]]
			var water_surface := magma if u>79 and v<42 else liquid
			if levels[0]>a.y or levels[1]>b.y or levels[2]>c.y or levels[3]>d.y:
				_wet_triangle(water_surface,[a,b,c],[levels[0],levels[1],levels[2]])
				_wet_triangle(water_surface,[a,c,d],[levels[0],levels[2],levels[3]])
			var side := Color("#515a61").lightened(sin(u*2.1+v*.47)*.08)
			if u==0: _quad(land,d,a,Vector3(u,-4,v),Vector3(u,-4,v+1),side)
			if u==width-1: _quad(land,b,c,Vector3(u+1,-4,v+1),Vector3(u+1,-4,v),side)
			if v==0: _quad(land,a,b,Vector3(u+1,-4,v),Vector3(u,-4,v),side)
			if v==depth-1: _quad(land,c,d,Vector3(u,-4,v+1),Vector3(u+1,-4,v+1),side)
	var soil := StandardMaterial3D.new()
	soil.vertex_color_use_as_albedo = true
	soil.roughness = 1
	soil.cull_mode = BaseMaterial3D.CULL_DISABLED
	var terrain_material := ShaderMaterial.new()
	terrain_material.shader = preload("res://shaders/bacia_relevo.gdshader")
	_put_surface(land,terrain_material)
	for bridge: Dictionary in data.bridges:
		for i in 25:
			var x := float(bridge.u)-5.+i*.4
			var z := float(bridge.v)
			var a := Vector3(x,height_at(x,z-1.35)+.035,z-1.35)
			var b := Vector3(x+.4,height_at(x+.4,z-1.35)+.035,z-1.35)
			var c := Vector3(x+.4,height_at(x+.4,z+1.35)+.035,z+1.35)
			var d := Vector3(x,height_at(x,z+1.35)+.035,z+1.35)
			_quad(deck,a,b,c,d,Color("#936c53").lightened(.04*(i%3)))
	_put_surface(deck,soil)
	var fluid := ShaderMaterial.new()
	fluid.shader = Water
	lake_water=fluid
	_put_surface(liquid,fluid)
	var lava := ShaderMaterial.new()
	lava.shader = preload("res://shaders/bacia_magma.gdshader")
	_put_surface(magma,lava)

func _block(parent: Node3D, at: Vector3,size: Vector3, color: Color, tilt := 0.0) -> void:
	var block := MeshInstance3D.new()
	var cube := BoxMesh.new()
	cube.size = size
	block.mesh = cube
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	block.material_override = material
	block.position = at
	block.rotation.y = tilt
	parent.add_child(block)

# A shared mesh collects broken talus, ice teeth and mineral deposits.
func _outcrop(surface: SurfaceTool,at: Vector3,size: Vector3,tint: Color,seed_value: float) -> void:
	var rings: Array = []
	for layer in 3:
		var ring: Array[Vector3] = []
		for i in 7:
			var a := TAU*i/7.+seed_value*.51
			var footprint := 1.+.19*sin(i*2.7+seed_value)
			var radius := [1.,.89,.49][layer] as float
			var y := [-.45,.55,.90][layer] as float
			var corner := Vector3(cos(a)*radius*footprint,y+.13*sin(a+seed_value+layer),sin(a)*radius*footprint)
			corner.x+=.21*layer
			var vertex := at+size*corner
			if layer==0: vertex.y=minf(vertex.y,terrain_y(vertex.x,vertex.z)-.22)
			ring.append(vertex)
		rings.append(ring)
	for i in 7:
		var next := (i+1)%7
		for k in 2:
			_quad(surface,rings[k][i],rings[k+1][i],rings[k+1][next],rings[k][next],tint.lightened(.028*((i+3*k)%4)))
		for p: Vector3 in [rings[2][i],rings[2][next],at+Vector3(.4,1.,0)*size]:
			surface.set_color(tint.lightened(.15))
			surface.add_vertex(p)

func _add_geology() -> void:
	var rock := _surface()
	for p: Dictionary in data.props:
		if not (p.type in ["rocha","fumaca"] or (p.type=="cristal" and p.biome=="vulcao")): continue
		var at := Vector3(p.u,terrain_y(p.u,p.v),p.v)
		var tint := Color("#664e55") if p.biome=="vulcao" else Color("#788289")
		if p.biome=="geleira": tint=Color("#a7c5d1")
		var r := float(p.scale)
		_outcrop(rock,at,Vector3(.66+.24*sin(p.r),.38+.17*cos(p.r),.48)*r,tint,p.r)
	var settings := [
		# Center, scatter radius, count, widest block, tallest column, color
		[Vector2(58,33.8),3.1,17,1.35,2.6,"#53666f"],[Vector2(65.7,32.7),2.4,13,1.05,2.2,"#657782"],
		[Vector2(50,7.5),4.1,19,1.1,4.6,"#91c7d9"],[Vector2(58.6,8.5),2.4,12,.85,3.2,"#92d3e5"],
		[Vector2(95,26.5),3.8,20,1.02,2.45,"#514551"],[Vector2(109.6,31.9),2.1,10,.68,1.4,"#694e51"],
		[Vector2(90.2,49.2),2.35,14,1.35,2.3,"#62616e"],[Vector2(92.8,56.3),1.8,11,1.1,2.2,"#62616e"],
		[Vector2(71.6,69),2.25,13,.86,.55,"#bba88a"],[Vector2(51.5,74.2),2.25,12,.94,.81,"#799087"]]
	for cluster in settings:
		var center: Vector2=cluster[0]
		for i in int(cluster[2]):
			var angle := i*2.4+center.x
			var pos := center+Vector2(cos(angle),sin(angle))*float(cluster[1])*sqrt(float(i)/float(cluster[2]))
			var cell := _cell(floori(pos.x),floori(pos.y))
			if cell.route or cell.bridge: continue
			var y := terrain_y(pos.x,pos.y)
			var scale_factor := .57+.42*(.5+.5*sin(i*4.31))
			var radius := float(cluster[3])*scale_factor
			_outcrop(rock,Vector3(pos.x,y,pos.y),Vector3(radius,float(cluster[4])*scale_factor,radius*.84),Color(cluster[5]),i+center.y)
			if cell.water==null: _register_solid(Vector3(pos.x,radius*.8,pos.y))
	var basalt := ShaderMaterial.new()
	basalt.shader=preload("res://shaders/bacia_pedra.gdshader")
	_put_surface(rock,basalt)

func _make_spray() -> void:
	# Each point is on the water level used by both the mesh and swimming fauna.
	for site in [Vector2(62.1,33.45),Vector2(70.8,70.2),Vector2(70.1,69.75)]:
		spray_sources.append(Vector3(site.x,_sample(data.levels,site.x,site.y),site.y))
	var droplet := SphereMesh.new()
	droplet.radial_segments=6
	droplet.rings=2
	var mat := StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color("#c6eaeb")
	droplet.material=mat
	spray=MultiMesh.new()
	spray.transform_format=MultiMesh.TRANSFORM_3D
	spray.mesh=droplet
	spray.instance_count=36
	var batch := MultiMeshInstance3D.new()
	batch.multimesh=spray
	batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(batch)
	_update_spray()

func _update_spray() -> void:
	for i in spray.instance_count:
		var site_id := i%3
		var impact := site_id==0
		var phase := fposmod(elapsed*(.95 if impact else .39)+i*.618,1.)
		var angle := i*2.40
		var drift := Vector3(cos(angle),0,sin(angle))*(.12+phase*.51)
		if impact: drift.x+=sin(i*7.3)*1.2
		var h := sin(phase*PI)*(.65+.08*(i%5)) if impact else phase*(.65+.09*(i%4))
		var pos := spray_sources[site_id]+drift+Vector3.UP*h
		var r := maxf(.005,sin(phase*PI))*(.16 if impact else .095)
		spray.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(r*1.5,r,r)),pos))

func _build_structures() -> void:
	_add_geology()
	_make_spray()
	var wood := Color("#624e48")
	for bridge: Dictionary in data.bridges:
		for i in 9:
			var plank_x := float(bridge.u)-3.2+i*.8
			for side in [-1.,1.]:
				var edge_z: float = float(bridge.v)+side*1.31
				var edge_y := height_at(plank_x,edge_z)
				_block(self,Vector3(plank_x,edge_y-.11,edge_z),Vector3(.79,.28,.13),Color("#594642"))
		for x in [-3.45,-1.15,1.15,3.45]:
			for side in [-1,1]:
				var u := float(bridge.u)+float(x)
				var v := float(bridge.v)+float(side)*1.32
				_block(self,Vector3(u,height_at(u,v)+.48,v),Vector3(.13,.96,.14),wood)
		for side in [-1,1]:
			_block(self,Vector3(bridge.u,bridge.height+.69,bridge.v+float(side)*1.32),Vector3(6.9,.14,.13),wood)
	_build_gallery()
	for p in [Vector2(23,77),Vector2(24,80),Vector2(28,81)]:
		var y := height_at(p.x,p.y)
		_block(self,Vector3(p.x,y+.65,p.y),Vector3(2.2,1.5,1.62),Color("#556d73"),.07)
		_block(self,Vector3(p.x,y+1.55,p.y),Vector3(2.42,.34,1.88),Color("#668e91"),.07)
		_block(self,Vector3(p.x,y+1.77,p.y),Vector3(1.51,.08,1.12),Color("#294a67"),.07)
		_block(self,Vector3(p.x+.87,y+.76,p.y-.25),Vector3(.19,.91,.78),Color("#8eb9bd"),.07)
		for i in 4:
			_block(self,Vector3(p.x-.53+i*.34,y+1.823,p.y),Vector3(.025,.018,1.03),Color("#79adc0"),.07)
		_block(self,Vector3(p.x,y+1.04,p.y+.83),Vector3(1.58,.47,.09),Color("#214a67"))
		_block(self,Vector3(p.x-.25,y+1.07,p.y+.89),Vector3(.69,.075,.04),Color("#68d4d3"))
		if p.x==23:
			_block(self,Vector3(p.x-.85,y+2.62,p.y),Vector3(.085,2.2,.085),Color("#546576"))
			_block(self,Vector3(p.x-.86,y+3.24,p.y),Vector3(1.16,.075,.13),Color("#d7c3a0"))
			_block(self,Vector3(p.x-.85,y+3.73,p.y),Vector3(.16,.23,.16),Color("#f5ae53"))
		_register_solid(Vector3(p.x,1.2,p.y))
	for item: Dictionary in data.landmarks:
		var p := Vector2(item.u+.5,item.v+.5)
		var beacon := Label3D.new()
		beacon.text = item.name
		beacon.pixel_size = .013
		beacon.font_size = 38
		beacon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		beacon.modulate = Color("#ffedc2")
		beacon.outline_size = 11
		beacon.position = Vector3(p.x,height_at(p.x,p.y)+1.6,p.y)
		beacon.visibility_range_end = 45
		add_child(beacon)

func _build_gallery() -> void:
	cave_roof = Node3D.new()
	add_child(cave_roof)
	var arch := _surface()
	for i in 7:
		var x := 89.0+i*1.04
		var z := 48.85+.31*cos(i*2.)
		_outcrop(arch,Vector3(x,terrain_y(x,z),z),Vector3(1.42,2.15+sin(i),1.14),Color("#586267"),i*.84)
	var ribs: Array = []
	for i in 10:
		var ring: Array[Vector3] = []
		var x := 88.55+i*.86
		for j in 9:
			var a := PI*j/8.
			var grain := sin(i*2.18+j*.81)*.21
			var z := 52.55+cos(a)*(2.9+grain)
			var foot := terrain_y(x,z)
			ring.append(Vector3(x+grain,foot-.3+sin(a)*(3.45+grain),z))
		ribs.append(ring)
	for i in 9:
		for j in 8:
			var a: Vector3=ribs[i][j]
			var b: Vector3=ribs[i+1][j]
			var c: Vector3=ribs[i+1][j+1]
			var d: Vector3=ribs[i][j+1]
			var rock := Color("#55566c").lightened(.045*((i*7+j*3)%5))
			_quad(arch,a,b,c,d,rock.darkened(.36))
			var outer: Array[Vector3]=[]
			for p: Vector3 in [a,b,c,d]:
				var dz := (p.z-52.55)/2.9
				var crown := 2.0+1.12*cos((p.x-92.)*.57)+.45*sin(p.z*1.34)
				outer.append(p+Vector3(.32*sin(p.z),crown*(1.-absf(dz)*.65),dz*(1.7+.65*sin(p.x)) ))
			_quad(arch,outer[3],outer[2],outer[1],outer[0],rock)
			if i==0: _quad(arch,d,a,outer[0],outer[3],rock)
			if i==8: _quad(arch,b,c,outer[2],outer[1],rock)
		for side in [-1.,1.]:
			_register_solid(Vector3(88.9+i*.86,.64,52.55+side*3.05))
	var basalt := ShaderMaterial.new()
	basalt.shader=preload("res://shaders/bacia_pedra.gdshader")
	_put_surface(arch,basalt,cave_roof)

func _make_sprite() -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	add_child(sprite)
	return sprite

func _critter(p: Dictionary, scale_factor: float) -> Dictionary:
	var tex: Dictionary = entries.get(p.species,{})
	if tex.is_empty(): return {}
	var sprite := _make_sprite()
	var state := {"species":p.species, "sprite":sprite, "home":Vector2(p.u,p.v), "pos":Vector2(p.u,p.v),"seed":p.u*.37+p.v*.19,"biome":p.biome,
		"idle":load(tex.idle), "walk":load(tex.walk), "aquatic":p.get("aquatic",false), "counts":tex.get("frame_counts",{"idle":8,"walk":8})}
	var frame_height: float = state.idle.get_height() / 2.0
	sprite.pixel_size = scale_factor/frame_height
	sprite.offset.y = frame_height*.46
	return state

func _create_actors() -> void:
	player = _make_sprite()
	var target := SubViewport.new()
	target.size = Vector2i(100,114)
	target.transparent_bg = true
	target.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	player.add_child(target)
	avatar = Avatar.new()
	avatar.position = Vector2(50,105)
	target.add_child(avatar)
	player.texture = target.get_texture()
	player.pixel_size = .028
	player.offset = Vector2(0,48)
	follower = _critter({"species":"rabbito","u":actor.x+1.0,"v":actor.y+1.0,"biome":""},1.45)
	for p: Dictionary in data.wildlife:
		var state := _critter(p,2.45 if p.species=="mormaco" else 1.35)
		if not state.is_empty(): fauna.append(state)
	_update_sprite_positions(0)

func _walkable(p: Vector2) -> bool:
	var cell := _cell(floori(p.x),floori(p.y))
	if cell.is_empty() or p.x<.55 or p.x>width-.55 or p.y<.55 or p.y>depth-.55:
		return false
	var bed := terrain_y(p.x,p.y)
	if _sample(data.levels,p.x,p.y)>bed or maxf(absf(terrain_y(p.x+.35,p.y)-bed),absf(terrain_y(p.x,p.y+.35)-bed))>.68:
		var is_bridge := false
		for b: Dictionary in data.bridges:
			if absf(p.x-float(b.u))<4.6 and absf(p.y-float(b.v))<=1.35: is_bridge=true
		if not is_bridge: return false
	var grid := Vector2i(floori(p.x/4.0),floori(p.y/4.0))
	for v in range(grid.y-1,grid.y+2):
		for u in range(grid.x-1,grid.x+2):
			for obstacle: Vector3 in solid_grid.get(Vector2i(u,v),[]):
				if p.distance_squared_to(Vector2(obstacle.x,obstacle.z))<pow(obstacle.y+.20,2):return false
	return true

func _move(from: Vector2, motion: Vector2) -> Vector2:
	var updated := from
	var p := updated+Vector2(motion.x,0)
	if _walkable(p): updated=p
	p = updated+Vector2(0,motion.y)
	if _walkable(p): updated=p
	return updated

func _update_sprite_positions(delta: float) -> void:
	player.position = Vector3(actor.x,height_at(actor.x,actor.y)+.035,actor.y)
	if not follower.is_empty():
		var current: Vector2 = follower.pos
		var moving := current.distance_to(actor)>1.8
		if moving:
			var step := current.direction_to(actor)*minf(5.6*delta,current.distance_to(actor)-1.45)
			follower.pos = _move(current,step)
			if current.distance_to(actor)>7.5: follower.pos=actor
		_animate(follower,moving,actor.x<current.x)
	for a: Dictionary in fauna:
		var p: Vector2 = a.pos
		var home: Vector2 = a.home
		var t := elapsed*.26+float(a.seed)
		var desired := home+Vector2(cos(t),sin(t*.91))*2.25
		var alert: bool = a.species in CAUTIOUS and p.distance_to(actor)<2.8
		if alert:
			desired = home + (p-actor).limit_length(1.0)*3.15
		var next := p.move_toward(desired,delta*(2.5 if alert else 1.1))
		var c := _cell(floori(next.x),floori(next.y))
		if a.aquatic:
			if c.get("biome")==a.biome and _sample(data.levels,next.x,next.y)>terrain_y(next.x,next.y)+.35: a.pos=next
		elif c.get("biome")==a.biome and _walkable(next): a.pos=next
		_animate(a,p.distance_squared_to(a.pos)>0.00001,desired.x<p.x)

func _animate(a: Dictionary,moving: bool,flip: bool) -> void:
	var sprite: Sprite3D = a.sprite
	var key := "walk" if moving else "idle"
	var sheet: Texture2D = a[key]
	sprite.texture = sheet
	sprite.hframes = int(a.counts[key])
	sprite.vframes = 2
	sprite.frame = int(elapsed*(9.0 if moving else 4.0)+float(a.seed))%sprite.hframes
	sprite.flip_h = flip
	if a.aquatic:
		lake_water.set_shader_parameter("mormaco" if a.species=="mormaco" else "capiboia",a.pos)
	var y := _sample(data.levels,a.pos.x,a.pos.y)-.22 if a.aquatic else height_at(a.pos.x,a.pos.y)
	sprite.position = Vector3(a.pos.x,y+.025,a.pos.y)

func _update_camera(delta: float) -> void:
	var focus := Vector3(width*.5,3,depth*.5) if overview else player.position+Vector3.UP*1.22
	var target := focus+COMPASS*2.8
	camera.position = camera.position.lerp(target,1-exp(-delta*7.0))
	camera.look_at_from_position(camera.position,camera.position-COMPASS)
	camera.size = lerpf(camera.size,123.0 if overview else zoom,1-exp(-delta*8))

func _screen_motion() -> Vector2:
	var v := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	v += Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	return v.limit_length(1.0)

func _physics_process(delta: float) -> void:
	elapsed += delta
	_update_spray()
	var v := _screen_motion()
	var shift := Input.is_physical_key_pressed(KEY_SHIFT)
	var w := Vector2(v.x+v.y,v.y-v.x).normalized()*v.length()
	var before := actor
	actor = _move(actor,w*delta*(9.2 if shift else 5.5))
	avatar.moving = before.distance_squared_to(actor)>.00001
	avatar.running = shift and avatar.moving
	if avatar.moving: avatar.face_motion(v)
	_update_sprite_positions(delta)
	_update_camera(delta)
	if is_instance_valid(cave_roof):
		cave_roof.visible = overview or not Rect2(88.3,49.9,8.45,5.3).has_point(actor)
	_update_hud()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.physical_keycode:
		KEY_M: overview = not overview
		KEY_EQUAL,KEY_KP_ADD: zoom = maxf(14,zoom-4)
		KEY_MINUS,KEY_KP_SUBTRACT: zoom = minf(48,zoom+4)
		KEY_E: _inspect()
		KEY_ESCAPE: get_tree().change_scene_to_file("res://scenes/campaign.tscn")

func _label_at(parent: Control,value: String,size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	parent.add_child(l)
	return l

func _make_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var ui := Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	var panel := PanelContainer.new()
	var theme_box := StyleBoxFlat.new()
	theme_box.bg_color = Color("#101f30ee")
	theme_box.border_color = Color("#74c8ae")
	theme_box.set_border_width_all(1)
	theme_box.set_corner_radius_all(8)
	theme_box.content_margin_top = 9
	theme_box.content_margin_bottom = 10
	theme_box.content_margin_left = 14
	theme_box.content_margin_right = 14
	panel.add_theme_stylebox_override("panel",theme_box)
	panel.position = Vector2(20,18)
	ui.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	_label_at(stack,"BACIA DO PRIMEIRO VENTO",22,Color("#ecf4ef"))
	chapter = _label_at(stack,"",15,Color("#a5e2cb"))
	discoveries = _label_at(stack,"",13,Color("#c1d5df"))
	var help := _label_at(ui,"WASD / setas   Mover     Shift   Correr     E   Observar     M   Vista geral     + / −   Zoom",15,Color("#e1eef5"))
	help.position = Vector2(21,145)
	help.add_theme_color_override("font_outline_color",Color("#102033"))
	help.add_theme_constant_override("outline_size",6)
	hint = _label_at(ui,"",17,Color("#fff0c9"))
	hint.add_theme_color_override("font_outline_color",Color("#101927"))
	hint.add_theme_constant_override("outline_size",7)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_left = 22
	hint.offset_right = -30
	hint.offset_top = -62
	hint.offset_bottom = -18
	var atlas := Image.create_empty(width,depth,false,Image.FORMAT_RGB8)
	for z in depth:
		for x in width:
			var c := _cell(x,z)
			atlas.set_pixel(x,z,(Ecology.LAVA if c.lava else Ecology.WATER) if c.water!=null and not c.bridge else Ecology.shade(c,x,z))
	map_box = TextureRect.new()
	map_box.texture = ImageTexture.create_from_image(atlas)
	map_box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	map_box.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_box.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	map_box.offset_left = -193
	map_box.offset_right = -20
	map_box.offset_top = 18
	map_box.offset_bottom = 152
	map_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(map_box)
	for l: Dictionary in data.landmarks:
		var dot := ColorRect.new()
		dot.color = Color("#fff0bf")
		dot.size = Vector2(4,4)
		dot.position = Vector2(float(l.u)/width*173,float(l.v)/depth*134)
		map_box.add_child(dot)
	map_dot = ColorRect.new()
	map_dot.color = Color("#fa6754")
	map_dot.size = Vector2(6,6)
	map_box.add_child(map_dot)

func _nearest() -> Dictionary:
	for l: Dictionary in data.landmarks:
		if actor.distance_to(Vector2(l.u+.5,l.v+.5))<3.2: return l
	return {}

func _wildlife_nearby() -> Dictionary:
	var nearest := {}
	var distance := 3.5
	for a: Dictionary in fauna:
		var gap: float = a.pos.distance_to(actor)
		if gap<distance:
			nearest=a
			distance=gap
	return nearest

func _species_name(a: Dictionary) -> String:
	return WILDLIFE_NAMES.get(a.species,str(a.species).capitalize())

func _inspect() -> void:
	var l := _nearest()
	if l.is_empty():
		var a := _wildlife_nearby()
		if not a.is_empty(): tracked = a.species
		return
	found[l.name] = true
	hint.text = l.note

func _update_hud() -> void:
	var c := _cell(floori(actor.x),floori(actor.y))
	chapter.text = str(c.get("biome","")).replace("planicie","Campos").capitalize()+"   ·   Cota %.1f" % height_at(actor.x,actor.y)
	discoveries.text = "Marcos observados   %d / %d" % [found.size(),data.landmarks.size()]
	map_dot.position = Vector2(actor.x/width*173,actor.y/depth*134)-Vector2(3,3)
	var l := _nearest()
	if l.is_empty():
		var a := _wildlife_nearby()
		if a.is_empty(): hint.text = "Siga a trilha ou procure um marco no mapa."
		elif tracked==a.species: hint.text = _species_name(a)+" · Soulmonster selvagem deste habitat."
		else: hint.text = "E   ·   Observar "+_species_name(a)
	elif found.has(l.name): hint.text = l.note
	else: hint.text = "E   ·   Observar "+str(l.name)
