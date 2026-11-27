extends SceneTree
const Ritual = preload("res://scripts/campaign/evolution_ritual.gd")
const Art = preload("res://scripts/campaign/evolution_pixel_sprite.gd")
const Evo = preload("res://scripts/campaign/evolution.gd")
var checks := 0
var failures := 0
var completions := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", message)

func _initialize() -> void: run.call_deferred()

func run() -> void:
	for atlas in [Ritual.Stage.FX_PLATFORM, Ritual.Stage.FX_COLUMN, Ritual.Stage.FX_RINGS, Ritual.Stage.FX_EGG, Ritual.Stage.FX_EGG_BACK, Ritual.Stage.FX_RIBBON_BACK, Ritual.Stage.FX_RIBBON_FRONT]:
		check(atlas.get_size() == Vector2(3072,192), "VFX atlas: 16 untrimmed cells")
	var art := Art.new()
	art.size = Vector2(112,112)
	root.add_child(art)
	art.set_process(false)
	for id: String in Evo.data().forms:
		art.configure(id)
		check(art.atlas != null, id + " has pixel animation")
		check(art.atlas.get_size() == Vector2(art.frames * art.cell.x, art.cell.y * 2), id + " atlas contract")
		for moment in [0.0, .2, .7, 1.3, 2.7]:
			art.elapsed = moment
			art.update_pose()
			check(art.paint.region_rect.position.y == 0 and art.paint.region_rect.end.x <= art.atlas.get_width(), id + " front pose stays in atlas")
	art.queue_free()
	var ritual := Ritual.new()
	ritual.source_form = "rabbito"
	ritual.target_form = "rastro-dos-ventos"
	root.add_child(ritual)
	ritual.set_process(false)
	ritual.creature.set_process(false)
	ritual.stage.ghost.set_process(false)
	ritual.finished.connect(func(): completions += 1)
	for bounds in [Vector2(864,330),Vector2(1184,510),Vector2(1504,690),Vector2(1824,870)]:
		ritual.size = bounds
		ritual._layout()
		check(Rect2(ritual.screen.position,ritual.screen.size).encloses(Rect2(Vector2.ZERO, bounds)), "stage fills " + str(bounds))
		check(is_equal_approx(ritual.screen.size.x/ritual.viewport.size.x,floorf(ritual.screen.size.x/ritual.viewport.size.x)), "integer presentation scale")
		check(not ritual.caption.visible,"no caption over cinematic")
		check(ritual.stage.ghost.paint.material.get_shader_parameter("stage_origin") == ritual.stage.position,"petal clipping follows fullscreen center")
	for moment in [0.0,1.5,2.8,3.5,4.8,6.1]:
		ritual.elapsed = moment
		ritual.update_presentation()
		check(ritual.stage.current_id == ("rabbito" if moment < 3.35 else "rastro-dos-ventos"), "correct form at " + str(moment))
		if moment == 2.8: check(not ritual.creature.visible,"egg conceals the form swap")
		if moment == 6.1: check(ritual.creature.visible and ritual.creature.ink == 0,"reveal keeps original palette")
	ritual.elapsed = 1.0
	ritual.update_presentation()
	check(ritual.creature.transmute > 0 and ritual.creature.transmute < 1, "rising light converts the source progressively")
	ritual.elapsed = 3.8
	ritual.update_presentation()
	check(ritual.stage.ghost.visible and ritual.stage.ghost.model_id == "rastro-dos-ventos" and ritual.stage.ghost.ink == 1.0, "opening contains the evolved silhouette in light")
	check(not ritual.creature.visible, "evolved body waits for the paper to open")
	ritual.elapsed = 2.8
	ritual.update_presentation()
	check(not ritual.stage.ghost.visible, "closed egg has no silhouette window")
	check(ritual.stage.ghost.egg_window, "opening silhouette is clipped between petal seams")
	for moment in [3.85,4.0,4.2,4.4,4.64]:
		ritual.elapsed = moment
		ritual.update_presentation()
		check(not ritual.creature.visible, "no unmasked limbs behind fading petals at " + str(moment))
		check(ritual.stage.ghost.egg_opening > 0, "opening mask follows the petal pose")
	await record(ritual)
	ritual.elapsed = 6.19
	ritual._process(.02)
	ritual.skip()
	check(completions == 1,"natural completion and skip resolve only once")
	ritual.queue_free()
	var quiet := Ritual.new()
	quiet.source_form = "azulao"
	quiet.target_form = "azulfazo"
	quiet.reduced_motion = true
	root.add_child(quiet)
	quiet.set_process(false)
	check(quiet.creature.model_id == "azulfazo" and quiet.creature.ink == 0 and quiet.creature.frozen,"reduced motion is still, complete and in full color")
	quiet.queue_free()
	await process_frame
	print("EVOLUTION PIXEL ", checks," checks; ",failures," failures")
	quit(1 if failures else 0)

func record(ritual: Control) -> void:
	var folder := OS.get_environment("EVOLUTION_PIXEL_CAPTURES")
	if folder.is_empty() or DisplayServer.get_name() == "headless": return
	DirAccess.make_dir_recursive_absolute(folder.path_join("frames"))
	for index in 63:
		var moment := index * .1
		ritual.elapsed = moment
		ritual.update_presentation()
		ritual.creature.elapsed = moment
		ritual.creature.update_pose()
		await process_frame
		await RenderingServer.frame_post_draw
		check(ritual.viewport.get_texture().get_image().save_png(folder.path_join("frames/%03d.png" % index)) == OK,"capture animation pose")
