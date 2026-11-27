extends SceneTree
const View = preload("res://scripts/campaign/workshop_view.gd")
const Birth = preload("res://scripts/campaign/workshop_birth_view.gd")
var directory := "res://../documentation/qa/oficina-holografica-v1"

func _initialize() -> void: run.call_deferred()

func shot(name_value: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(directory.path_join(name_value+".png"))

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	root.size = Vector2i(1280,720)
	var view := View.new()
	view.configure("comum",7)
	root.add_child(view)
	view.set_process(false)
	view.paused = false
	view.staging_time = 0
	view._sync_controls()
	await shot("01-varetas")
	for resolution in [Vector2i(960,540),Vector2i(1600,900),Vector2i(1920,1080)]:
		root.size = resolution
		await process_frame
		view._layout()
		await shot("margens-"+str(resolution.x))
	root.size = Vector2i(1280,720)
	await process_frame
	view._layout()
	for i in 4: view._activate_piece()
	view.staging_time = 0
	view._activate_piece()
	view._sync_controls()
	view.queue_redraw()
	await shot("02-papeis")
	for i in 3: view._activate_piece()
	view.staging_time = 0
	view._sync_controls()
	view.queue_redraw()
	await shot("03-linha")
	for i in 4:
		view.model.hold_knot(i)
		var band: Array = view.model.run.step.windows[i]
		while view.model.run.step.fill < (band[0]+band[1])/2: view.model.tick(.005)
		view.model.release_knot()
	view._checkpoint_if_needed()
	view.staging_time = 0
	view._begin_action()
	while view.model.run.step.fill < .88: view.model.tick(.005)
	view._sync_controls()
	view.queue_redraw()
	await shot("04-alma")
	view.queue_free()
	await process_frame
	var birth := Birth.new()
	birth.partner_model = "rabbito"
	birth.partner_name = "Rabbito"
	root.add_child(birth)
	birth.reveal.set_process(false)
	for resolution in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)]:
		root.size = resolution
		await process_frame
		await process_frame
		birth.reveal.elapsed = 2.8
		birth.reveal.update_presentation()
		await shot("nascimento-tela-cheia-"+str(resolution.x))
	root.size = Vector2i(1280,720)
	await process_frame
	for moment in [1.0,2.8,3.8,5.5]:
		birth.reveal.elapsed = moment
		birth.reveal.update_presentation()
		await shot("05-nascimento-"+str(moment).replace(".","-"))
	birth.reveal.skip()
	await shot("06-parceiro")
	birth.queue_free()
	await process_frame
	var ritual := preload("res://scripts/campaign/evolution_ritual.gd").new()
	ritual.source_form = "rabbito"
	ritual.target_form = "rastro-dos-ventos"
	root.add_child(ritual)
	ritual.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ritual.set_process(false)
	for resolution in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)]:
		root.size = resolution
		await process_frame
		await process_frame
		ritual.elapsed = 2.8
		ritual.update_presentation()
		await shot("evolucao-tela-cheia-"+str(resolution.x))
	ritual.queue_free()
	await process_frame
	print("HOLO PREVIEW saved ",ProjectSettings.globalize_path(directory))
	quit()
