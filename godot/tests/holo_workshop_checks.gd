extends SceneTree
const Model = preload("res://scripts/campaign/holo_workshop_model.gd")
const Legacy = preload("res://scripts/campaign/workshop_model.gd")
const State = preload("res://scripts/campaign/state.gd")
const View = preload("res://scripts/campaign/workshop_view.gd")
const Birth = preload("res://scripts/campaign/workshop_birth_view.gd")
var checks := 0
var failures := 0
var finished_count := 0
var saved_count := 0

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL ",message)

func valid(model: RefCounted) -> void:
	check(State.valid_workshop(JSON.parse_string(JSON.stringify(model.run))),"JSON save valid at stage "+str(model.run.stage))

func rods(model: RefCounted) -> void:
	for point in model.geometry().rods:
		model.run.clock = 0.0
		check(model.place_rod(point).ok,"rod fits")
	valid(model)

func paper(model: RefCounted) -> void:
	for i in model.geometry().paper_centers.size():
		check(model.place_paper(i,model.geometry().paper_centers[i]).ok,"paper fits")
	valid(model)

func knots(model: RefCounted) -> void:
	for i in model.geometry().points.size():
		model.hold_knot(i)
		var band: Array = model.run.step.windows[i]
		var guard := 0
		while model.run.step.fill < (band[0]+band[1])/2 and guard < 1000:
			model.tick(.005)
			guard += 1
		check(model.release_knot().ok,"knot ties")
	valid(model)

func _initialize() -> void: run.call_deferred()

func run() -> void:
	for kind in ["comum","incomum","raro"]:
		var model := Model.new(kind,67)
		valid(model)
		check(model.visible_stage() == 0,"starts at 1/3")
		rods(model)
		check(model.run.stage == 2 and model.visible_stage() == 1,"rods then paper")
		check(not model.place_paper(0,Vector2.ZERO).ok and model.run.step.covered.is_empty(),"bad paper cannot advance")
		model.place_paper(0,model.geometry().paper_centers[0])
		check(not model.place_paper(0,model.geometry().paper_centers[0]).ok,"duplicate ignored")
		var restored := Model.new()
		restored.restore(JSON.parse_string(JSON.stringify(model.run)))
		check(restored.run.step.covered.size() == 1 and int(restored.run.step.covered[0]) == 0,"partial paper survives reload")
		for i in range(1,restored.geometry().paper_centers.size()): restored.place_paper(i,restored.geometry().paper_centers[i])
		model = restored
		check(model.run.stage == 1 and model.visible_stage() == 2,"paper then knots")
		model.hold_knot(0)
		model.tick(.05)
		restored = Model.new()
		restored.restore(model.run)
		check(restored.run.step.holding == -1 and restored.run.materials == model.run.materials,"reload releases held knot without loss")
		model = restored
		knots(model)
		check(model.run.stage == 4 and model.run.grades.size() == 3,"no flight stage or fake grade")
		model.hold_soul()
		var guard := 0
		while model.run.step.fill < .88 and guard < 1000:
			model.tick(.005)
			guard += 1
		model.release_soul()
		check(model.run.stage == 5 and model.run.outcome.type == "born","soul connects and partner born")
		check(model.run.outcome.craftBonus.totalPercent <= 12,"bonus capped")
		valid(model)
	# Legacy partial knots/paper and flight preserve their completed work.
	for old_stage in [0,1,2,3,4,5]:
		var old := Legacy.new()
		old.run.stage = old_stage
		old.run.grades = []
		for i in old_stage: old.run.grades.append(.8)
		if old_stage == 5:
			old.run.step = {"holding":false,"fill":0.0}
			old.run.outcome = {"type":"broken"}
		else: old._start_stage()
		if old_stage == 1:
			old.run.step.tied = [0]
			old.run.step.scores = [.8]
		var migrated := Model.new()
		migrated.restore(old.run)
		check(migrated.run.protocol == "holo-v1","legacy migrated "+str(old_stage))
		valid(migrated)
		if old_stage in [1,2]:
			paper(migrated)
			check(migrated.run.stage == (1 if old_stage == 1 else 4),"cached knots preserved")
			if old_stage == 1: check(migrated.run.step.tied == [0],"partial knot preserved")
	var view := View.new()
	view.configure("comum",7)
	root.add_child(view)
	view.set_anchors_preset(Control.PRESET_TOP_LEFT)
	view.set_process(false)
	view.progress_changed.connect(func(_state): saved_count += 1)
	view.finished.connect(func(_outcome): finished_count += 1)
	for size_value in [Vector2(960,540),Vector2(1280,720),Vector2(1600,900),Vector2(1920,1080)]:
		view.size = size_value
		view._layout()
		for control in [view.action,view.guide,view.instruction,view.pause_button]+view.parts:
			check(Rect2(Vector2.ZERO,size_value).encloses(Rect2(control.position,control.size)),"control inside safe canvas "+str(size_value))
	view.size = Vector2(1280,720)
	view._layout()
	view.paused = false
	view.staging_time = 0
	for i in 4: view._activate_piece()
	check(view.model.run.stage == 2 and saved_count == 4,"action inputs save every rod")
	view.staging_time = 0
	for i in 4: view._activate_piece()
	check(view.model.run.stage == 1,"action inputs apply paper")
	view.staging_time = 0
	view._begin_action()
	view._pause()
	check(view.model.run.step.holding == -1 and view.model.run.materials.linha == 3,"pause releases without material loss")
	view.paused = false
	knots(view.model)
	view._checkpoint_if_needed()
	view.staging_time = 0
	view._begin_action()
	while view.model.run.step.fill < .88: view.model.tick(.005)
	view.storage_blocked = true
	view.model.release_soul()
	view._checkpoint_if_needed(true)
	check(finished_count == 0,"blocked save prevents birth")
	view.storage_blocked = false
	view._checkpoint_if_needed(true)
	view._checkpoint_if_needed(true)
	check(finished_count == 1,"birth emitted exactly once after successful checkpoint")
	view.queue_free()
	var birth := Birth.new()
	birth.partner_model = "azulao"
	birth.partner_name = "Azulão"
	root.add_child(birth)
	birth.reveal.set_process(false)
	check(not birth.portrait.visible,"no hands or portrait in birth")
	check(birth.reveal.size == birth.size and birth.reveal.position == Vector2.ZERO,"birth fills screen")
	check(not birth.panel.visible and not birth.bonus_panel.visible,"no results over cinematic")
	for moment in [0.0,1.0,2.8,3.8,4.6,5.4]:
		birth.reveal.elapsed = moment
		birth.reveal.update_presentation()
		check(birth.reveal.creature.visible == (moment >= 4.65),"creature waits inside cocoon "+str(moment))
	for id in ["basica","mata","raio","rabbito","azulao","lacertubo","doberman-c"]:
		birth.reveal.stage.creature.configure(id)
		check(birth.reveal.creature.atlas != null,"workshop partner pixel atlas "+id)
	birth.queue_free()
	await process_frame
	var app: Control = load("res://tests/fixtures/park_frontend_fixture.gd").new()
	app.session._store = preload("res://scripts/campaign/save_store.gd").new(ProjectSettings.globalize_path("res://").get_base_dir().path_join("tmp/holo-live-"+State.new_id()))
	root.add_child(app)
	check(app.session.start("slot-1").status == "ok","isolated frontend session")
	var snapshot: Dictionary = app.session.snapshot()
	snapshot.player.journey = {"lesson":5,"phase":"choose"}
	check(app.session.checkpoint({"kind":"starter"},snapshot.player).status == "ok","starter checkpoint")
	check(app.journey.choose("azulao").status == "ok","starter starts new workshop")
	app._show_workshop()
	var live: Control = app.workshop
	live.set_process(false)
	live.paused = false
	live.staging_time = 0
	check(live.model.run.protocol == "holo-v1","real frontend uses holographic model")
	for i in 4: live._activate_piece()
	check(app.session.snapshot().player.workshop.state.stage == 2,"frontend persists rods")
	app._show_workshop()
	live = app.workshop
	live.set_process(false)
	live.paused = false
	live.staging_time = 0
	check(live.model.run.stage == 2,"reopen resumes paper stage")
	for i in 4: live._activate_piece()
	live.staging_time = 0
	knots(live.model)
	live._checkpoint_if_needed(true)
	live.staging_time = 0
	live._begin_action()
	while live.model.run.step.fill < .88: live.model.tick(.005)
	live._release_action()
	await process_frame
	await process_frame
	check(app.session.snapshot().player.partners.size() == 1,"real birth committed once")
	check(app.session.snapshot().checkpoint.kind == "world","returns to world checkpoint")
	check(app.last_scene_key == "workshop:birth","frontend opens new birth presentation")
	var birth_count := 0
	for child in app.get_children():
		if child is Birth:
			birth_count += 1
			check(child.partner_model == "azulao" and not child.portrait.visible,"real birth uses approved pixel form without hands")
	check(birth_count == 1,"one birth presentation")
	app.queue_free()
	await process_frame
	print("HOLO WORKSHOP ",checks," checks; ",failures," failures")
	quit(1 if failures else 0)
