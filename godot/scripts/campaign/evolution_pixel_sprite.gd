extends Control
## Approved animation poses at an integer pixel scale, never concept illustrations.
const Follow = preload("res://scripts/campaign/companion_follow.gd")
var model_id := ""
var elapsed := 0.0
var frozen := false
var ink := 0.0
var transmute := -1.0
var egg_window := false
var egg_opening := 0.0
var stage_origin := Vector2.ZERO
var frames := 1
var durations: Array = []
var atlas: Texture2D
var cell := Vector2(112, 112)
var paint := Sprite2D.new()

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_NEAREST
	paint.centered = false
	paint.texture_filter = TEXTURE_FILTER_NEAREST
	paint.region_enabled = true
	paint.region_filter_clip_enabled = true
	var shader := ShaderMaterial.new()
	shader.shader = preload("res://shaders/evolution_pixel.gdshader")
	paint.material = shader
	add_child(paint)
	configure(model_id)

func configure(id: String) -> void:
	model_id = id
	var key: String = Follow.OVERWORLD_ALIASES.get(id, id)
	var entry: Dictionary = Follow.animation_manifest.get(key, {})
	if not entry.is_empty():
		atlas = load(entry.idle)
		cell = Follow.cell_size(id)
		frames = int(entry.get("frame_counts", {}).get("idle", 8))
		durations = entry.get("idle_durations", [])
	else:
		atlas = Follow.overworld_texture(id)
		cell = Follow.cell_size(id)
		frames = 1
		durations = []
	if paint.is_inside_tree():
		paint.texture = atlas
		update_pose()

func frame_index() -> int:
	if frozen: return 0
	if durations.size() != frames: return int(elapsed * 5.0) % frames
	var total := 0.0
	for duration: float in durations: total += duration
	var clock := fmod(elapsed, maxf(.01, total))
	for index in frames:
		clock -= float(durations[index])
		if clock < 0: return index
	return 0

func _process(delta: float) -> void:
	if not frozen: elapsed += delta
	update_pose()

func update_pose() -> void:
	if not paint.is_inside_tree(): return
	var zoom := maxf(1.0, floorf(minf(size.x / cell.x, size.y / cell.y)))
	paint.scale = Vector2.ONE * zoom
	paint.position = ((size - cell * zoom) * .5).floor()
	paint.region_rect = Rect2(frame_index() * cell.x, 0, cell.x, cell.y)
	paint.material.set_shader_parameter("light_amount", absf(ink))
	paint.material.set_shader_parameter("transmute", transmute)
	paint.material.set_shader_parameter("stage_origin",stage_origin)
	paint.material.set_shader_parameter("egg_window", egg_window)
	paint.material.set_shader_parameter("egg_opening", egg_opening)
	paint.material.set_shader_parameter("cell_uv_height", cell.y / maxf(1.0,atlas.get_height()) if atlas != null else .5)
	paint.material.set_shader_parameter("ink", Color("deeff4") if ink >= 0 else Color("142e40"))
