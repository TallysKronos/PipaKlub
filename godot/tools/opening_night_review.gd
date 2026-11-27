extends SceneTree
## Exercise the real opening controller using a disposable slot.
const State = preload("res://scripts/campaign/state.gd")
const Story = preload("res://scripts/campaign/opening_bedroom.gd")
const House = preload("res://scripts/campaign/kael_house_interior.gd")
const BedActor = preload("res://scripts/campaign/opening_bed_actor.gd")
const OUT := "res://../art/casa-kael-v2/interior/prologo/"
const RECORD := "res://../.local/qa/prologo-noturno-acordar-frames/"
var app: Control
var checks := 0
var failed := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ",message)

func wait_step(step: int, timeout: float = 16.0) -> bool:
	var end := Time.get_ticks_msec() + ceili(timeout*1000)
	while Time.get_ticks_msec() < end:
		if app.current_step == step and not app.opening_busy:
			return true
		await process_frame
	check(false,"opening step %d did not settle" % step)
	return false

func shot(label: String) -> void:
	await RenderingServer.frame_post_draw
	var rgb := root.get_texture().get_image()
	rgb.save_png(OUT+label+".png")

func advance() -> void:
	var step: int = app.current_step
	var lines: Array = app.content.opening[mini(step,13)].get("lines",[])
	while app.opening_line+1<lines.size():
		app.opening_page_index=maxi(0,app.opening_pages.size()-1)
		app.next.pressed.emit()
		if app._opening_story().get("action","")=="question":
			check(app.stage.get_node_or_null("OpeningQuestion")!=null,"unknown creature answers the name question with a question mark")
			await shot("11-interrogacao")
		if not await wait_step(step):return
	app.opening_page_index = maxi(0,app.opening_pages.size()-1)
	app.next.pressed.emit()

func interact_here(cell: Vector2, expected: String) -> void:
	var room = app.room
	room.actor = House.point(cell)
	check(room._safe(room.actor),"interaction cell fits room collision: "+expected)
	room._process(0)
	check(room.near==expected,"proximity selects "+expected)
	var key := InputEventKey.new()
	key.physical_keycode=KEY_E
	key.pressed=true
	room._unhandled_input(key)

func night_glass_active() -> bool:
	for location in Story.GLASS_NIGHT:
		var glass := app.room.get_node_or_null("KaelHouseInteriorFloor/"+location+"/NightGlass") as Sprite2D
		if glass == null or not glass.visible or not is_equal_approx(glass.modulate.a,1.0):
			return false
		if glass.texture != Story.GLASS_NIGHT[location]:
			return false
	return true

func run() -> void:
	root.size=Vector2i(1280,720)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	app=load("res://scripts/campaign/front_end.gd").new()
	var folder:=ProjectSettings.globalize_path("res://../.local/qa/prologo-noturno-"+State.new_id())
	app.session._store=load("res://scripts/campaign/save_store.gd").new(folder)
	app.preferences.storage_path=folder+"/preferences.cfg"
	root.add_child(app)
	check(app.session.start("slot-1").status=="ok","disposable slot created")
	check(app.opening.finish_broadcast(0).status=="ok","broadcast still hands off to the opening")
	app._show_opening()
	if not await wait_step(2):quit(1);return
	check(app.room.data.get("kaelHouseV2",false),"opening uses the painted bedroom")
	await advance()
	if not await wait_step(3):quit(1);return
	interact_here(Story.DESK,"desk")
	for step in range(4,9):
		if not await wait_step(step):quit(1);return
		check(app.session.snapshot().player.partners.is_empty(),"partner stays unregistered before birth")
		if step==6:
			check(app.room.actor.distance_to(Story.at(Story.WARDROBE))<1 and not app.room.mother_sprite.visible,"Kael takes the tail at the wardrobe while Heleana is absent")
			await shot("00-rabiola-escondida")
		if step==7:
			check(app.room.actor.distance_to(Story.at(Story.DESK))<1,"Kael brings the tail back to the desk for the test")
		if step==8:
			check(app.next.text=="Avançar","spoken Larixa command leads into lights-off sequence")
			check(night_glass_active(),"outside is already night before Larixa turns off the bedroom lights")
			await shot("01-pipa-na-bancada")
		await advance()
	var deadline := Time.get_ticks_msec()+18000
	var sleeping := false
	var cocoon := false
	var running := false
	var run_is_safe := true
	var mother_entry := false
	var run_start := Vector2.INF
	var poses: Array[int] = []
	var cue_seen := false
	var stood_at_bed := false
	var recording := "--record" in OS.get_cmdline_user_args()
	var frame_number := 0
	var next_frame := 0
	if recording:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(RECORD))
	while app.opening_busy and Time.get_ticks_msec()<deadline:
		if app.current_step != 9:
			await process_frame
			continue
		var room = app.room
		var kit = app.stage.get_node_or_null("OpeningDeskFX")
		var bed_actor = app.stage.get_node_or_null("KaelBedPerformance")
		var cue = app.stage.get_node_or_null("WakeExclamation")
		if is_instance_valid(bed_actor) and bed_actor.visible and not poses.has(bed_actor.pose):
			poses.append(bed_actor.pose)
			if bed_actor.pose == BedActor.Pose.SEATED:
				await shot("08-kael-senta")
		if not cue_seen and is_instance_valid(cue) and cue.visible:
			cue_seen = true
			check(not room.avatar.visible and bed_actor.pose == BedActor.Pose.ASLEEP,"hatch cue appears over Kael while he is still lying down")
			await shot("07-kael-acorda")
		if not stood_at_bed and cue_seen and room.avatar.visible:
			stood_at_bed = true
			check(room.actor.distance_to(Story.at(Story.BED_EXIT))<1 and room._safe(room.actor),"standing sprite takes over at the planted feet beside the bed")
		if not sleeping and not room.avatar.visible and room.modulate.is_equal_approx(Story.NIGHT):
			sleeping=true
			check(night_glass_active(),"both openings swap to their night sprites")
			await shot("02-quarto-escuro")
		if not cocoon and is_instance_valid(kit) and kit.egg > 1.1 and kit.egg < 1.5:
			cocoon=true
			check(not is_instance_valid(room.companion),"creature is hidden before shell opens")
			await shot("03-ovo-na-bancada")
		if is_instance_valid(room.companion) and room.companion.visible and not room.mother_sprite.visible:
			run_is_safe = run_is_safe and room._safe(room.companion_point)
			if not run_start.is_finite():
				run_start=room.companion_point
			elif not running and room.companion_point.distance_to(run_start)>125:
				running=true
				await shot("04-corrida")
		if not mother_entry and room.mother_sprite.visible:
			mother_entry=true
			check(running,"Heleana enters after the creature runs")
		if recording and Time.get_ticks_msec() >= next_frame:
			next_frame = Time.get_ticks_msec()+83
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(RECORD+"%04d.png" % frame_number)
			frame_number+=1
		await process_frame
	check(sleeping and cocoon and running and mother_entry,"sleep, egg, run and stair entrance all played")
	check(poses == [BedActor.Pose.ASLEEP,BedActor.Pose.BRACED,BedActor.Pose.SEATED,BedActor.Pose.RISING],"Kael uses all four poses in order")
	check(cue_seen and stood_at_bed,"wake cue and standing handoff both played")
	check(run_is_safe,"newborn route stays on walkable floor")
	if not await wait_step(9):quit(1);return
	check(app.session.snapshot().player.partners.is_empty(),"birth animation does not register the partner before naming")
	await shot("05-heleana-no-quarto")
	await advance()
	if not await wait_step(10):quit(1);return
	check(night_glass_active(),"both night sprites persist through naming")
	await shot("06-escolher-nome")
	check(app.next.disabled,"naming requires a player-entered name")
	check(app.room.get_meta("opening_question_shown",false),"Heleana asks the creature before requesting the player's name")
	app.name_input.text="Brisa"
	app.name_input.text_changed.emit("Brisa")
	app.next.pressed.emit()
	if not await wait_step(11):quit(1);return
	var player: Dictionary = app.session.snapshot().player
	check(player.partners.size()==1 and player.partners[0].personalName=="Brisa","partner stores the player's chosen name")
	check(app.speech.text=="Seu nome é Brisa!","Kael announces the chosen name")
	await shot("09-nome-escolhido")
	app.next.pressed.emit()
	var link_seen:=false
	for i in 1000:
		await process_frame
		var link=app.stage.get_node_or_null("OpeningSoulLink")
		if is_instance_valid(link) and link.elapsed>.8 and not link_seen:
			link_seen=true
			await shot("10-vinculo-almatico")
		if not app.opening_busy:break
	check(link_seen and app.room.get_meta("opening_link_done",false),"soul strands link the newly named partner to Kael")
	check(player.flags.ancientTailReceived and player.flags.ancientTailAttached,"rabiola continuity flags are preserved")
	check(app.opening.name_partner("Outro").status=="wrong_step","birth can only register once")
	check(app.speech.text=="O que foi isso?","Kael reacts after the link, before hearing the partner")
	app.next.pressed.emit()
	await wait_step(11)
	check(app.opening_panel.speaker=="Brisa · pensamento" and app.speech.text=="Estamos conectados.","mental voice uses the player-chosen name")
	await shot("12-primeira-voz-mental")
	await advance()
	if not await wait_step(12):quit(1);return
	check(app.room.data.upperFloor and app.room.modulate==Color.WHITE,"morning starts upstairs with normal lighting")
	check(not app.room.mother_sprite.visible and app.room.companion.visible,"morning bedroom contains only Kael and companion")
	check(app.session.snapshot().player.flags.get("openingNightEnded",false),"chapter ending is durable")
	await shot("13-amanhecer-no-quarto")
	interact_here(House.STAIR_END,"stairs")
	if not await wait_step(13):quit(1);return
	check(not app.room.data.upperFloor and app.room.mother_sprite.visible,"mother waits downstairs")
	await advance()
	if not await wait_step(14):quit(1);return
	check(app.session.snapshot().player.inventory.get("modulo-registro-almatico",0)==1,"mother hands over one sealed letter")
	await shot("14-carta-recebida")
	app._show_bag()
	await process_frame
	var bag=app.page.get_child(0)
	bag.select_item("modulo-registro-almatico")
	check(bag.use_button.text=="Examinar registros","letter has its own reading action")
	bag.use_button.pressed.emit()
	await process_frame
	check(not app.session.snapshot().player.flags.get("heleanaLetterRead",false),"mother stops opening the letter indoors without learning the secret")
	app._show_saved()
	if not await wait_step(14):quit(1);return
	interact_here(House.ENTRY,"exit")
	for i in 600:
		await process_frame
		if is_instance_valid(app.park) and not is_instance_valid(app.scene_loading):
			break
	check(app.session.snapshot().checkpoint.get("scene")=="quintal" and is_instance_valid(app.park),"opening hands back to the city")
	print("PRÓLOGO NOTURNO: ",checks," checks; ",failed," failures")
	app.session.close_session()
	quit(1 if failed else 0)
