extends RefCounted
## Renderiza sólidos de Blender uma vez por modelo na câmera 2:1 do mapa.
## O canvas da campanha compõe a saída com os atores e o terreno animado.
const ROOT := "res://assets/overworld/kits/kronasta-blender/"
const PIXELS := 45.254834
static var wall_meshes: Dictionary
static var wall_finishes: Dictionary
static var arenas: Dictionary
static var dressing: Dictionary
static var cliff_atlas: Texture2D
static var painted_atlas: Texture2D
static var boardwalk: ShaderMaterial
static var paved_surfaces: Dictionary
static var profiles: Dictionary
static var maps: Dictionary
static var forms: Dictionary

static func prepare(view) -> void:
	if not view.art_preview or OS.get_environment("KRONASTA_GEOMETRIA") == "1":
		return
	if maps.is_empty():
		maps = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "mapas.json"))
	if not maps.has(view.area_id):
		return
	if arenas.is_empty():
		arenas = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "arenas.json"))
	if dressing.is_empty():
		dressing = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "detalhes.json"))
	if profiles.is_empty():
		profiles = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "escarpas.json"))
	if forms.is_empty():
		forms = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "formas.json"))
	view.terrain.set_meta("regional_models", maps[view.area_id])
	view.terrain.set_meta("regional_views", {})

static func atlas_texture(file: String) -> Texture2D:
	var path := ROOT+file
	if ResourceLoader.exists(path):
		return load(path)
	var image := Image.load_from_file(path)
	return ImageTexture.create_from_image(image) if image != null else null

static func paint_ground(material: ShaderMaterial) -> void:
	if painted_atlas == null:
		painted_atlas = atlas_texture("materiais-pintados.png")
	material.set_shader_parameter("paint_atlas",painted_atlas)
	material.set_shader_parameter("painted",true)

static func paint_deck(target: Polygon2D, fragment: PackedVector2Array) -> void:
	if boardwalk == null:
		boardwalk = ShaderMaterial.new()
		boardwalk.shader = preload("res://shaders/kronasta_tablado.gdshader")
	target.material = boardwalk
	use_cell_uv(target,fragment)

static func use_cell_uv(target: Polygon2D, fragment: PackedVector2Array) -> void:
	target.texture = painted_atlas
	target.color = Color.WHITE
	var texels := PackedVector2Array()
	for point in fragment:
		texels.append(point*painted_atlas.get_size())
	target.uv = texels

static func paving(panel: Vector2) -> ShaderMaterial:
	if not paved_surfaces.has(panel):
		var surface := ShaderMaterial.new()
		surface.shader = preload("res://shaders/kronasta_paving_paint.gdshader")
		paint_ground(surface)
		surface.set_shader_parameter("swatch",panel)
		surface.set_shader_parameter("period",5.8 if panel==Vector2.ONE else 1.85 if panel==Vector2(2,0) else 4.0)
		paved_surfaces[panel]=surface
	return paved_surfaces[panel]

static func dress(view) -> void:
	if not view.terrain.has_meta("regional_models"):
		return
	var cache: Dictionary = view.terrain.get_meta("regional_views")
	var tiles: Dictionary = arenas.get(view.area_id,{})
	for key: String in tiles:
		var coords := key.split(",")
		var uv := Vector2(int(coords[0]),int(coords[1]))
		var node := Node2D.new()
		node.position = view.model.project(uv,false) + Vector2(0,2.1)
		view.actors.add_child(node)
		var elevation: float = view.model.height_at(uv+Vector2(.5,.5))*64
		for patch: Array in tiles[key]:
			var polygon := Polygon2D.new()
			var points := PackedVector2Array()
			for p: Array in patch[1]:
				var vertex: Vector2 = view.model.project(uv+Vector2(p[0],p[1]),false)
				points.append(vertex-node.position-Vector2(0,elevation))
			polygon.polygon = points
			polygon.color = Color(str(patch[0]))
			node.add_child(polygon)
	for row: Array in dressing[view.area_id]:
		var key: String = row[0]
		if not cache.has(key):
			cache[key] = render_form(view.terrain,forms[key],key)
		var foot := Vector2(row[1],row[2])
		var node := Node2D.new()
		node.position = view.model.project(foot,false)
		view.actors.add_child(node)
		var sprite := Sprite2D.new()
		sprite.name = "Art"
		sprite.centered = false
		sprite.texture = cache[key].texture
		sprite.scale = Vector2.ONE*float(row[3])
		sprite.position = Vector2(cache[key].origin)*float(row[3]) + view.model.project(foot)-node.position
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		node.add_child(sprite)
		if key.begins_with("marco:"):
			view.occluders.append(node)

static func place(view, piece: Dictionary) -> bool:
	if not view.terrain.has_meta("regional_models"):
		return false
	# Objetos de missão e balizas usam o estado animado da campanha.
	if piece.asset in ["bau", "pipa-presa", "submerso-marker", "gelo-marker"] or piece.interact != null:
		return false
	var entries: Dictionary = view.terrain.get_meta("regional_models")
	var entry: Array = entries.get(str(int(piece.id)), [])
	if entry.is_empty():
		return false
	var size_factor := float(entry[1])
	if piece.asset == "arvore":
		var clearance: int = view.Forest._hidden_behind(view.model, piece.u, piece.v)
		if clearance <= 2:
			return true
		if clearance <= 4:
			size_factor *= .73
	var cache: Dictionary = view.terrain.get_meta("regional_views")
	var key := str(entry[0])
	if not cache.has(key):
		cache[key] = render_form(view.terrain, forms[key],key)
	var frame: Dictionary = cache[key]
	var center := Vector2(piece.u + piece.fu * .5, piece.v + piece.fv * .5)
	var front := center
	if piece.asset in ["bambuzal-casa", "feira-banca", "gelo-prop"] and piece.fu >= 3:
		front = Vector2(piece.u + piece.fu, piece.v + piece.fv)
	var root := Node2D.new()
	view.actors.add_child(root)
	root.position = view.model.project(front, false)
	root.set_meta("scenery", true)
	root.set_meta("piece", piece)
	var foot: Vector2 = view.model.project(center) - root.position
	var shadow := Polygon2D.new()
	var ellipse := PackedVector2Array()
	for i in 16:
		var a := i * TAU / 16.
		ellipse.append(Vector2(cos(a)*piece.fu*13, sin(a)*piece.fv*6))
	shadow.polygon = ellipse
	shadow.color = Color(.08,.15,.22,.21)
	shadow.position = foot
	root.add_child(shadow)
	var art := Sprite2D.new()
	art.name = "Art"
	art.texture = frame.texture
	art.centered = false
	art.scale = Vector2.ONE * size_factor
	art.position = foot + Vector2(frame.origin) * size_factor
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(art)
	if piece.fu >= 2 or piece.asset == "arvore":
		view.occluders.append(root)
	if front != center:
		view.piece_nodes[str(piece.id)] = root
	return true

static func render_form(parent: Node, data: Dictionary, key: String) -> Dictionary:
	var builder := SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points := PackedVector3Array()
	var right := Vector3(1,0,-1).normalized()
	var toward := Vector3(sqrt(.375),.5,sqrt(.375))
	var up := toward.cross(right)
	var bounds := Rect2(Vector2.ZERO,Vector2.ZERO)
	for v: Array in data.vertices:
		var p := Vector3(v[0],v[2],-float(v[1]))
		points.append(p)
		bounds = bounds.expand(Vector2(p.dot(right),-p.dot(up))*PIXELS)
	for i in data.faces.size():
		var face: Array = data.faces[i]
		var normal := (points[face[1]]-points[face[0]]).cross(points[face[2]]-points[face[0]]).normalized()
		var color := Color(str(data.colors[i]))
		for j in range(1,face.size()-1):
			for idx in [face[0],face[j+1],face[j]]:
				builder.set_color(color)
				builder.set_normal(normal)
				builder.add_vertex(points[idx])
	var origin := bounds.position.floor() - Vector2(2,2)
	var size_px := Vector2i((bounds.end-origin).ceil()) + Vector2i(2,2)
	var viewport := SubViewport.new()
	viewport.size = size_px
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	parent.add_child(viewport)
	var prop := MeshInstance3D.new()
	prop.mesh = builder.commit()
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://shaders/kronasta_forma_pintada.gdshader")
	paint.set_shader_parameter("patina",.30 if key.get_slice(":",0) in ["house","shelter","stall","mill","bench"] else .85)
	prop.material_override = paint
	viewport.add_child(prop)
	var center_px := origin + Vector2(size_px)*.5
	var aim := (right*center_px.x-up*center_px.y)/PIXELS
	var camera := Camera3D.new()
	viewport.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = size_px.y/PIXELS
	camera.position = aim + toward*16.
	camera.look_at(aim)
	var environment := Environment.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(.83,.88,1)
	environment.ambient_light_energy = .53
	camera.environment = environment
	var sun := DirectionalLight3D.new()
	viewport.add_child(sun)
	sun.rotation_degrees = Vector3(-55,-34,0)
	sun.light_energy = .94
	return {"texture":viewport.get_texture(), "origin":origin}

## A mesma malha de escarpa do .blend, ajustada às alturas exatas da borda.
static func cliff(view, node: Node2D, u: int, v: int, side: String, corners: Array) -> bool:
	if not view.terrain.has_meta("regional_models"):
		return false
	var region: String = view.area_id.left(-2)
	var phase := posmod(u+v,3)
	var shape: Dictionary = profiles[region+str(phase)]
	var wall := MeshInstance2D.new()
	wall.position = corners[0] - node.position
	node.add_child(wall)
	var drop_a: Vector2 = corners[3]-corners[0]
	var drop_b: Vector2 = corners[2]-corners[1]
	var edge: Vector2 = corners[1]-corners[0]
	var along := posmod(v if side=="u" else u,8)
	var top_phase := fposmod(Vector2(corners[0]).y-(u+v+1)*16.,256.)
	var cache_key := [region, side, phase, along, top_phase, edge.y, drop_a.y, drop_b.y]
	if not wall_finishes.has(region):
		var finish := ShaderMaterial.new()
		finish.shader = preload("res://shaders/kronasta_blender_cliff.gdshader")
		if cliff_atlas == null:
			cliff_atlas = atlas_texture("escarpas-pintadas.png")
		var panels := {"planicie":Vector2.ZERO,"caverna":Vector2.RIGHT,"vulcao":Vector2.DOWN,"serra-gelada":Vector2.ONE,"abismo":Vector2.RIGHT}
		finish.set_shader_parameter("strata",cliff_atlas)
		finish.set_shader_parameter("panel",panels[region])
		finish.set_shader_parameter("drowned",region=="abismo")
		wall_finishes[region] = finish
	wall.material = wall_finishes[region]
	if wall_meshes.has(cache_key):
		wall.mesh = wall_meshes[cache_key]
		return true
	var points := PackedVector3Array()
	var outward := Vector2(32 if side=="u" else -32,16)
	for p: Array in shape.points:
		var top: Vector2 = corners[0].lerp(corners[1],p[0])
		var foot: Vector2 = corners[3].lerp(corners[2],p[0])
		var xy: Vector2 = top.lerp(foot,p[2])+outward*float(p[1])-corners[0]
		points.append(Vector3(xy.x,xy.y,0))
	var builder := SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in shape.faces.size():
		var c := Color(str(shape.colors[i]))
		if side=="v":
			c=c.darkened(.16)
		var q: Array = shape.faces[i]
		for k in [q[0],q[1],q[2],q[0],q[2],q[3]]:
			builder.set_color(c)
			var t := float(shape.points[k][0])
			builder.set_uv(Vector2((along+t)/4.,(top_phase+points[k].y-16.*t)/128.))
			builder.add_vertex(points[k])
	wall.mesh = builder.commit()
	wall_meshes[cache_key] = wall.mesh
	return true
