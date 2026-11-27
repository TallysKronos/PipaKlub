extends Control
signal finished
signal unveiled
const Stage = preload("res://scripts/campaign/evolution_pixel_stage.gd")
const Evo = preload("res://scripts/campaign/evolution.gd")
var source_form := ""
var target_form := ""
var sound: Node
var reduced_motion := false
var birth_mode := false
var done := false
var elapsed := 0.0
var opened := false
var stage: Node2D
var viewport := SubViewport.new()
var screen := TextureRect.new()
var caption := Label.new()
var creature: Control:
	get: return stage.creature if is_instance_valid(stage) else null

func _ready() -> void:
	custom_minimum_size = Vector2(384, 216)
	size_flags_vertical = SIZE_EXPAND_FILL
	mouse_filter = MOUSE_FILTER_STOP
	clip_contents = true
	texture_filter = TEXTURE_FILTER_NEAREST
	viewport.size = Vector2i(384, 216)
	viewport.disable_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(viewport)
	stage = Stage.new()
	stage.from_id = source_form
	stage.to_id = target_form
	stage.reduced_motion = reduced_motion
	stage.birth_mode = birth_mode
	viewport.add_child(stage)
	screen.texture = viewport.get_texture()
	screen.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(screen)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 22)
	caption.add_theme_color_override("font_color", Color("deeff4"))
	caption.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(caption)
	caption.hide()
	if is_instance_valid(sound): sound.play_event("workshop.soul_charge")
	resized.connect(_layout)
	_layout()
	update_presentation()

func _layout() -> void:
	# Grow the native background instead of stretching pixels or boxing the scene.
	var zoom := maxf(1.0, floorf(minf(size.x/384.0,size.y/216.0)))
	viewport.size = Vector2i(ceilf(size.x/zoom),ceilf(size.y/zoom))
	stage.position = ((Vector2(viewport.size)-Vector2(384,216))*.5).floor()
	screen.size = Vector2(viewport.size)*zoom
	screen.position = ((size-screen.size)*.5).floor()
	stage.queue_redraw()
	stage.update_stage()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Stage.SKY)

func _unhandled_input(event: InputEvent) -> void:
	if not done and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		skip()

func _process(delta: float) -> void:
	if done: return
	elapsed = Stage.END if birth_mode and reduced_motion else elapsed+delta
	update_presentation()
	if not opened and elapsed >= Stage.REVEAL:
		opened = true
		unveiled.emit()
		if is_instance_valid(sound): sound.play_event("workshop.birth")
	if elapsed >= Stage.END: skip()

func update_presentation() -> void:
	if not is_instance_valid(stage): return
	stage.elapsed = Stage.END if reduced_motion else elapsed
	stage.update_stage()
	if reduced_motion or elapsed >= 5.15:
		caption.text = Evo.display_name(target_form, target_form) + (" · Elo conectado!" if birth_mode else " · Novo Elo!")
	elif elapsed >= Stage.REVEAL:
		caption.text = "O Elo abre uma nova forma!"
	elif elapsed >= 2.05:
		caption.text = "Uma nova vida pulsa dentro da luz…"
	else:
		caption.text = "A alma encontra sua pipa…" if birth_mode else "O Elo de " + Evo.display_name(source_form, source_form) + " está despertando"

func skip() -> void:
	if done: return
	done = true
	finished.emit()
