extends SceneTree
const Skill = preload("res://scripts/campaign/pipeiro_skills.gd")
const Identity = preload("res://scripts/campaign/pipeiro_identity.gd")
const Profile = preload("res://scripts/campaign/hud_pipeiro_identity.gd")
const TreeView = preload("res://scripts/campaign/hud_pipeiro_skills.gd")
const Workshop = preload("res://scripts/campaign/holo_workshop_model.gd")
const Encounter = preload("res://scripts/campaign/encounter_model.gd")
const State = preload("res://scripts/campaign/state.gd")
var failures := 0
var checks := 0
const OUTPUT := "res://../documentation/qa/perfil-habilidades"

func _initialize() -> void: run.call_deferred()

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",message)

func settle() -> void:
	for frame in 6: await process_frame

func capture(filename: String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUTPUT.path_join(filename+".png"))

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	var app: Control = load("res://tests/fixtures/park_frontend_fixture.gd").new()
	app.session._store = preload("res://scripts/campaign/save_store.gd").new(ProjectSettings.globalize_path("res://../tmp/profile-"+State.new_id()).simplify_path())
	root.add_child(app)
	check(app.session.start("slot-1").status=="ok","isolated slot")
	var player: Dictionary = app.session.snapshot().player
	player.journey={"lesson":5,"phase":"complete"}
	player.tamerXp=1500
	player.coins=420
	player.partners=[{"id":"partner","modelId":"rabbito","xp":0,"condition":{"line":100,"structure":100}}]
	player.equippedPartnerId="partner"
	player.profileMessage="Cada voo começa com um nó."
	player.flags.pipeiroDocumentsSeen=true
	Identity.issue_into(player)
	Identity.award_district(player,0,"mikka","Insígnia do Morro do Sol")
	var point := {"kind":"world","scene":"park-clearing","position":[336,784]}
	check(app.session.checkpoint(point,player).status=="ok","legacy profile opens")
	var total := Skill.available(player)
	check(total==Identity.tamer_level(1500)-1,"one point per level")
	check(not Skill.enhance(player,"folego"),"locked branch cannot spend")
	for resolution in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)]:
		root.size=resolution
		if DisplayServer.get_name()!="headless": DisplayServer.window_set_size(resolution)
		app._show_identity()
		await settle()
		var profile: Control
		for child in app.get_children():
			if child is Profile: profile=child
		check(is_instance_valid(profile) and profile.name_label.text=="Kael","profile route and name")
		for button in profile.find_children("*","Button",true,false):
			if button.is_visible_in_tree(): check(profile.get_global_rect().encloses(button.get_global_rect()),"profile button fits")
		await capture("perfil-%d" % resolution.x)
		if resolution.x==1280:
			profile.edit_profile()
			await settle()
			var name_input: LineEdit=profile.editor.find_child("ProfileName",true,false)
			var message_input: LineEdit=profile.editor.find_child("ProfileMessage",true,false)
			check(is_instance_valid(name_input) and is_instance_valid(message_input),"profile edit builds both fields")
			name_input.text="Kael dos Ventos"
			message_input.text="De olho em Kronasta."
			profile.editor.find_children("*","OptionButton",true,false)[0].select(1)
			profile.editor.confirmed.emit()
			await settle()
			var edited: Dictionary=app.session.snapshot().player
			check(edited.name=="Kael dos Ventos" and edited.profileMessage=="De olho em Kronasta." and edited.profilePortrait=="aventura","profile editing persists fields")
			edited.name="Kael"
			check(app.session.checkpoint(point,edited).status=="ok","restore name for capture")
			app._show_identity()
			await settle()
			for child in app.get_children():
				if child is Profile: profile=child
		profile.skills_requested.emit()
		await settle()
		var view: Control
		for child in app.get_children():
			if child is TreeView: view=child
		check(is_instance_valid(view) and view.nodes.size()==9,"tree route and all nine nodes")
		for button in view.find_children("*","Button",true,false):
			check(view.get_global_rect().encloses(button.get_global_rect()),"tree button fits")
		for node in view.nodes.values():
			check(node.artwork != null and node.artwork.get_size() == Vector2(192, 192), "dedicated skill icon loaded")
		if resolution.x == 960:
			for id in Skill.SKILLS:
				view.select_skill(id)
				await settle()
				for field in [view.title_text, view.explanation, view.effect_text, view.requirement]:
					check(field.get_visible_line_count() == field.get_line_count(), "all skill detail lines visible for %s: %s" % [id, field.text])
			var placements: Array = view.nodes.values()
			for i in placements.size():
				for j in range(i + 1, placements.size()):
					check(not placements[i].get_global_rect().intersects(placements[j].get_global_rect()), "skill cards do not overlap")
		view.select_skill("acabamento")
		check(view.upgrade.disabled,"prerequisite shown in UI")
		view.nodes.manobra.grab_focus()
		await capture("habilidades-%d" % resolution.x)
		if resolution.x==1920:
			for id in ["manobra","manobra","folego","esquiva","rabiolas","rabiolas","trilha","rastros","encaixe","encaixe","nos","acabamento"]:
				view.select_skill(id)
				view.upgrade.pressed.emit()
			view.nodes.folego.grab_focus()
			await settle()
			check(not view.nodes.folego.locked and view.nodes.folego.rank == 1, "unlocked skill updates the tree")
			await capture("habilidades-ramos-abertos")
	player=app.session.snapshot().player
	check(Skill.available(player)==total-12,"points spent through campaign UI")
	check(app.session.resume_slot("slot-1").status=="ok" and Skill.rank(app.session.snapshot().player,"encaixe")==2,"ranks reload from disk")
	check(Skill.wild_drop(player,{"intro":true,"misses":0},.30),"drop chance increases from 25% to 31%")
	check(Skill.wild_drop(player,{"intro":true,"misses":6},.90),"drop guarantee comes one win sooner")
	check(is_equal_approx(Skill.encounter_distance(player),.95),"shorter wild encounter distance")
	var base := Workshop.new("comum",7)
	var skilled := Workshop.new("comum",7)
	skilled.apply_skills(player)
	var position: Vector2=base.geometry().points[0]+Vector2(0,-51)
	check(not base.place_rod(position).ok and skilled.place_rod(position).ok,"workshop tolerance affects actual placement")
	var ordinary_window := base._window()
	var skill_window := skilled._window()
	check(skill_window[1]-skill_window[0]>ordinary_window[1]-ordinary_window[0],"knot window expands")
	var baseline_finish := Workshop.new("comum",7)
	var skilled_finish := Workshop.new("comum",7)
	skilled_finish.apply_skills(player)
	baseline_finish._settle(.65)
	skilled_finish._settle(.65)
	check(is_equal_approx(skilled_finish.run.outcome.craftBonus.totalPercent-baseline_finish.run.outcome.craftBonus.totalPercent,1),"craft finish grants permanent bonus")
	var model := Encounter.new(player.partners[0],{"modelId":"basica","level":2})
	var plain := model.snapshot()
	player.encounter={"id":State.new_id(),"kind":"wild","scene":"park-clearing","dropRoll":.5,"returnPoint":[336,784],"state":plain.duplicate(true)}
	check(app.session.checkpoint({"kind":"encounter"},player).status=="ok","battle checkpoint accepts skill stats")
	var battle: Dictionary = app.session.snapshot().player.encounter.state
	check(is_equal_approx(battle.p.stats.speed,plain.p.stats.speed*1.04) and is_equal_approx(battle.p.stats.regen,plain.p.stats.regen*1.05),"battle stats receive earned bonuses")
	check(is_equal_approx(battle.p.pipeiroDodgeScale,.92) and battle.q.stats==plain.q.stats,"dodge recharge earned for player only")
	check(app.encounters.save_battle(battle).status=="ok" and app.session.snapshot().player.encounter.state.p.stats==battle.p.stats,"saving a battle does not compound bonuses")
	var morro := preload("res://scripts/campaign/morro_model.gd").new(player.partners[0])
	var round_state := morro.snapshot()
	Skill.apply_battle(player,round_state)
	morro.restore(round_state)
	morro._new_round()
	check(is_equal_approx(morro.p.pipeiroDodgeScale,.92) and is_equal_approx(morro.p.stats.speed,battle.p.stats.speed),"championship retains bonuses across rounds")
	app.queue_free()
	await settle()
	print("PROFILE AND SKILLS ",checks," checks; ",failures," failures")
	quit(1 if failures else 0)
