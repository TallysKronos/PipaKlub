extends Node2D

const REGIONS := {
	"planicie": ["freyalince", "planicieFreyalinceVencida", "planicie-c"],
	"caverna": ["juramentauro", "grutaEstratonteVencido", "caverna-c"],
	"vulcao": ["trovabode", "vulcaoTricordioVencido", "vulcao-a"],
	"serra-gelada": ["runalce", "geleiraBorealvoVencido", "serra-gelada-c"],
	"abismo": ["marenove", "abismoCoromarVencido", "abismo-d"],
}
const SOUND := "res://assets/overworld/kits/desastres-regionais/"
var subject: Node2D
var species: String
var victory_flag: String
var arena: bool
var elapsed := 0.0
var intensity := 0.0
var cleared := false
var quiet_motion := false
var sound := AudioStreamPlayer.new()
var plumes: Array[Sprite2D] = []

static func install(view: Node2D) -> Node2D:
	var parts: PackedStringArray = view.area_id.rsplit("-", true, 1)
	var region := parts[0]
	if parts.size() != 2 or not REGIONS.has(region) or parts[1] not in ["a","b","c","d"]:
		return null
	var info: Array = REGIONS[region]
	var layer := preload("res://scripts/overworld/regional_disaster.gd").new()
	layer.name = "DesastreRegional"
	layer.subject = view
	layer.species = info[0]
	layer.victory_flag = info[1]
	layer.arena = view.area_id == info[2]
	layer.z_index = 100
	view.terrain.add_child(layer)
	layer._place_plumes()
	return layer

func _place_plumes() -> void:
	var path := SOUND + species + ".png"
	var texture: Texture2D = preload("res://scripts/pixelgen_sprites.gd").load_texture(path)
	var sites: Array = [subject.model.data.spawn]
	sites.append_array(subject.model.data.get("forest", {}).get("shots", []))
	var used: Array[Vector2] = []
	for site: Dictionary in sites:
		var anchor := Vector2(site.u + .5,site.v + .5)
		for shift: Vector2 in [Vector2(2,-3),Vector2(-3,-2),Vector2(3,2),Vector2(-2,3)]:
			var point := anchor + shift
			if not subject.model.point_walkable(point): continue
			var ground: Vector2 = subject.model.project(point)
			if used.any(func(other:Vector2): return ground.distance_to(other) < 190): continue
			var plume := Sprite2D.new()
			plume.texture = texture
			plume.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			plume.position = subject.model.project(point,false)
			plume.offset = Vector2(0,-68 - subject.model.height_at(point)*64)
			plume.material = ShaderMaterial.new()
			plume.material.shader = preload("res://scripts/overworld/regional_plume.gdshader")
			plume.material.set_shader_parameter("curl", -1.0 if species == "runalce" else 1.0)
			plume.hide()
			subject.actors.add_child(plume)
			plumes.append(plume)
			used.append(ground)
			break

func _ready() -> void:
	var path := SOUND + species + ".wav"
	sound.stream = load(path) if ResourceLoader.exists(path) else AudioStreamWAV.load_from_file(path)
	if sound.stream:
		sound.bus = "Ambience"
		sound.volume_db = -60
		add_child(sound)
		sound.finished.connect(sound.play)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(delta: float) -> void:
	var paused := bool(subject.get("paused")) if "paused" in subject else false
	sound.stream_paused = paused
	if paused: return
	quiet_motion = bool(subject.get("reduced_motion")) if "reduced_motion" in subject else false
	var target := 0.0 if cleared else (1.0 if arena else .68)
	intensity = move_toward(intensity, target, delta * .65)
	for i in plumes.size():
		var plume := plumes[i]
		var phase := elapsed * (1.35 if species == "juramentauro" else .95) + i * 2.3
		var crest := .5 + .5 * sin(phase)
		plume.visible = intensity > .01
		plume.modulate.a = intensity * (.33 + .57 * crest) * (.5 if quiet_motion else 1.)
		plume.material.set_shader_parameter("phase", phase * 2.)
		plume.material.set_shader_parameter("breath", (.08 if species in ["trovabode","juramentauro"] else .035) * sin(phase))
	if intensity <= 0:
		if sound.playing: sound.stop()
		if visible: hide()
		return
	show()
	elapsed += delta * (.28 if quiet_motion else 1.)
	if sound.stream and not sound.playing: sound.play()
	sound.volume_db = linear_to_db(intensity * (.30 + .10 * sin(elapsed * .85)))
	queue_redraw()

func _draw() -> void:
	var inverse := get_global_transform_with_canvas().affine_inverse()
	var viewport := get_viewport_rect()
	var bounds := Rect2(inverse * viewport.position, inverse * viewport.end - inverse * viewport.position).abs()
	var pulse := .5 + .5 * sin(elapsed * .85)
	var strength := intensity * (.65 + .35 * pulse)
	var tint: Color
	match species:
		"freyalince": tint = Color("#af965a")
		"juramentauro": tint = Color("#977575")
		"trovabode": tint = Color("#a55243")
		"runalce": tint = Color("#b8dcef")
		_: tint = Color("#186985")
	draw_rect(bounds, Color(tint, .08 * strength))
	# A repeating world-space field follows the map when the camera pans.
	# Particles remain sparse around Kael, even at the most intense point.
	var tile := Vector2(580,360)
	var lo := Vector2i((bounds.position / tile).floor()) - Vector2i.ONE
	var hi := Vector2i((bounds.end / tile).floor()) + Vector2i.ONE
	for y in range(lo.y, hi.y + 1):
		for x in range(lo.x, hi.x + 1):
			var origin := Vector2(x,y) * tile
			var seed_phase := float(posmod(x * 43 + y * 71, 91))
			for i in (4 if quiet_motion else 12):
				var phase := i * .618034 + seed_phase * .17
				var t := fposmod(elapsed * (.22 + .035 * (i % 4)) + phase, 1.)
				var start := origin + Vector2(fposmod(phase * 345.1, tile.x), fposmod(phase * 713.7, tile.y))
				if bounds.grow(165).has_point(start):
					_air(start,t,strength * sin(t * PI),i)
	if not quiet_motion:
		for i in plumes.size():
			var plume := plumes[i]
			var site := plume.position + plume.offset + Vector2(0,68)
			if bounds.grow(160).has_point(site):
				_surge(site, fposmod(elapsed / 5.8 + i*.37, 1.), strength*.66)

func _air(start:Vector2, t:float, a:float, i:int) -> void:
	match species:
		"freyalince":
			var p := start + Vector2(150*t, sin(t*TAU+i)*13 - 22*t)
			var width := 2 + absf(cos(t*TAU))*5
			draw_colored_polygon(PackedVector2Array([p+Vector2(-width,2),p+Vector2(-2,-2),p+Vector2(width,-3),p+Vector2(2,2)]), Color(.86,.8,.33,a))
		"juramentauro":
			var p := start + Vector2(9*t, 95*t*t)
			draw_circle(p,2 + i%3,Color(.78,.70,.62,a*.8))
			draw_line(p,p-Vector2(1,4),Color(.96,.82,.64,a*.5),1)
		"trovabode":
			var p := start + Vector2(32*t + 8*sin(t*TAU),-115*t)
			draw_line(p,p+Vector2(-2,5),Color(1,.54,.20,a),2)
			draw_rect(Rect2(p + Vector2(12,-8),Vector2(4,3)),Color(.27,.22,.24,a))
		"runalce":
			var p := start + Vector2(-194*t,40*t + 4*sin(t*TAU))
			draw_line(p,p+Vector2(9+i%10,-3),Color(.89,.98,1,a),1+i%2)
		"marenove":
			var p := start + Vector2(75*t+10*sin(TAU*t+i),-72*t)
			var r := 2 + (i%4)
			draw_arc(p,r,.2,5.5,10,Color(.63,.94,1,a*.8),1)
			draw_rect(Rect2(p-Vector2(1,r),Vector2(2,2)),Color(.91,1,1,a))

func _surge(site:Vector2,t:float,strength:float) -> void:
	var a := strength * pow(sin(PI*t),2)
	match species:
		"freyalince":
			for j in 7:
				var h := float(j)/6
				var r := 9 + 34*h
				var p := site + Vector2(28*t+10*sin(h*3+t*5),-76*h)
				_curl(p, Vector2(r,4+5*h),t*10+h*4,3.8,Color(.91,.86,.62,a*.68))
		"juramentauro":
			for j in 7:
				var f := fposmod(t*1.7+j*.11,1.)
				var p := site + Vector2((j-3)*7 + f*(j-3)*3, -76+f*f*76)
				draw_colored_polygon(PackedVector2Array([p,p+Vector2(5,-2),p+Vector2(7,2),p+Vector2(2,5)]),Color(.66,.53,.48,a))
				draw_circle(p-Vector2(0,8),3,Color(.80,.72,.64,a*.35))
		"trovabode":
			for j in 6:
				var f := fposmod(t + j*.16,1.)
				var p := site + Vector2(42*f+sin(j*3.)*14,-95*f)
				draw_circle(p,5+14*f,Color(.33,.27,.31,a*.30*(1-f)))
				draw_line(p+Vector2(-4,6),p+Vector2(-5,11),Color(1,.49,.16,a*(1-f)),2)
		"runalce":
			for j in 4:
				var p := site + Vector2(-120*t+8*j,7*j)
				_curl(p,Vector2(61+j*6,7),1.1+t,2.7,Color(.85,.96,1,a*(.40-j*.06)))
		"marenove":
			for j in 4:
				var f := fposmod(t+j*.23,1.)
				_curl(site+Vector2(34*f,-24*f),Vector2(65,16)*(1.-.78*f),4*t+j,3.6,Color(.51,.91,.93,a*.58))

func _curl(center:Vector2,radius:Vector2,angle:float,length:float,tint:Color) -> void:
	var points := PackedVector2Array()
	for j in 17:
		var theta := angle + length*j/16.
		points.append((center + Vector2(cos(theta),sin(theta))*radius).round())
	draw_polyline(points,tint,2)
