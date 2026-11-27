extends SceneTree
## Deterministic capture of the actual gameplay controls/renderers; no player save.
const View = preload("res://scripts/campaign/workshop_view.gd")
const Birth = preload("res://scripts/campaign/workshop_birth_view.gd")
const DT := .05
var folder := "res://../tmp/holo-record-fullscreen"
var frame := 0
var view: Control

class CaptureView extends View:
	# Offline capture must continue if the tool host changes window focus.
	func _notification(what: int) -> void:
		if what != NOTIFICATION_WM_WINDOW_FOCUS_OUT: super(what)

func _initialize() -> void: run.call_deferred()

func capture() -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	picture.resize(960,540,Image.INTERPOLATE_LANCZOS)
	picture.save_png(folder.path_join("frame-%04d.png" % frame))
	frame += 1

func hold(count: int) -> void:
	for i in count:
		view._process(DT)
		await capture()

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	root.size = Vector2i(1280,720)
	view = CaptureView.new()
	view.configure("comum",7)
	root.add_child(view)
	view.set_process(false)
	view.paused = false
	await hold(20)
	for stage in [0,2]:
		for i in 4:
			view._select(i)
			var from := Vector2(1021+(i%2)*150,254+(i/2)*122)
			var target: Vector2 = view.model.geometry().points[i] if stage == 0 else view.model.geometry().paper_centers[i]
			view.dragging = true
			for step in 8:
				view.cursor = from.lerp(target,float(step+1)/8)
				await hold(1)
			view.dragging = false
			view._attempt_at(target)
			await hold(12 if i == 3 else 5)
	await hold(6)
	for i in 4:
		view._select(i)
		view._begin_action()
		var window: Array = view.model.run.step.windows[i]
		while view.model.run.step.fill < (window[0]+window[1])/2:
			await hold(1)
		view._release_action()
		await hold(12 if i == 3 else 4)
	view._begin_action()
	while view.model.run.step.fill < .87: await hold(1)
	view._release_action()
	var outcome: Dictionary = view.model.run.outcome.duplicate(true)
	await hold(4)
	view.queue_free()
	await process_frame
	var birth := Birth.new()
	birth.partner_model = "rabbito"
	birth.partner_name = "Rabbito"
	birth.outcome = outcome
	root.add_child(birth)
	birth.reveal.set_process(false)
	birth.reveal.creature.set_process(false)
	birth.reveal.stage.ghost.set_process(false)
	for i in 125:
		birth.reveal._process(DT)
		birth.reveal.creature._process(DT)
		await capture()
	for i in 24: await capture()
	birth.queue_free()
	await process_frame
	print("HOLO RECORD ",frame," frames at 20 fps")
	quit()
