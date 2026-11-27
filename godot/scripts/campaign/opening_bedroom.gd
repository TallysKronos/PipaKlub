extends RefCounted
## Staging for the revised opening in the painted house.
const House = preload("res://scripts/campaign/kael_house_interior.gd")
const Stage = preload("res://scripts/campaign/opening_staging.gd")
const Follow = preload("res://scripts/campaign/companion_follow.gd")
const Props = preload("res://scripts/campaign/opening_bedroom_fx.gd")
const BedActor = preload("res://scripts/campaign/opening_bed_actor.gd")
const GLASS_NIGHT := {
	"Painted_janela": preload("res://assets/campaign/kael-interior-painted/janela-noite.png"),
	"Painted_varanda": preload("res://assets/campaign/kael-interior-painted/varanda-noite.png")
}
const DESK := Vector2(2.45,5.03)
const DESK_PROP := Vector2(1.17,4.83)
const WARDROBE := Vector2(6.48,1.93)
const BOX_ON_WARDROBE := Vector2(6.48,.91)
const BED := Vector2(3.66,6.02)
const BED_EXIT := Vector2(4.03,8.80)
const HATCH := Vector2(2.13,4.86)
const RABBIT_STOP := Vector2(5.88,6.11)
const MOTHER_STOP := Vector2(7.14,5.86)
const NIGHT := Color("414c78")
const LANDING_LIGHT := Color("a2adcf")

static func at(cell: Vector2) -> Vector2:
	return House.point(cell)

static func map(step: int) -> Dictionary:
	var upstairs := step <= 12
	var data := House.room_data(upstairs)
	if upstairs:
		data.hotspots = [House._spot("desk","Montar a pipa",DESK),
			House._spot("stairs","Descer para a sala",House.STAIR_END)]
		var landing := at(House.STAIR_END)
		data.layout.blocking.mother = [landing.x,landing.y]
	return data

static func start(step: int) -> Array:
	var cell := House.STAIR_START
	if step <= 3: cell = Vector2(8.65,3.42)
	elif step == 7: cell = WARDROBE
	elif step <= 9: cell = DESK
	elif step <= 12: cell = BED_EXIT
	elif step >= 13: cell = Vector2(6.05,9.55)
	var point := at(cell)
	return [point.x,point.y]

static func play(room: Node2D, step: int, reduced_motion: bool, hatch_sound: Callable) -> void:
	if not Stage.alive(room):return
	room.can_walk = false
	room.avatar.show()
	room.companion_follow = step >= 12
	set_night_glass(room,1.0 if step < 12 else 0.0)
	if step in [9,10,11]:
		room.modulate = LANDING_LIGHT
		set_night_glass(room,1.0)
	else:
		room.modulate = Color.WHITE
	if step in [0,1]:
		room.face_actor(at(Vector2(10.2,.85)))
	elif step==2:
		if is_instance_valid(room.opening_tv):room.opening_tv.finish_cinematic()
	elif step==3:
		if is_instance_valid(room.opening_tv):room.opening_tv.stop_broadcast()
	elif step == 4:
		await Stage.walk(room,"kael",[at(DESK)],250)
		if not Stage.alive(room):return
		room.face_actor(at(DESK_PROP))
		var kit := desk_overlay(room)
		kit.craft = 0
		kit.queue_redraw()
		await Stage.wait(room,.50 if not reduced_motion else .12)
		if not Stage.alive(room):return
		kit.craft = 1
		kit.queue_redraw()
	elif step in [5,6,7,8]:
		var kit := desk_overlay(room)
		kit.craft = 2 if step == 8 else 1
		kit.queue_redraw()
		if step == 6:
			await Stage.walk(room,"kael",[at(Vector2(3.66,5.03)),at(Vector2(5.40,3.8)),at(WARDROBE)],405)
			if not Stage.alive(room):return
			room.face_actor(at(BOX_ON_WARDROBE))
			await Stage.pass_item(room,at(BOX_ON_WARDROBE),room.actor,
				preload("res://scripts/campaign/hud.gd").icon("tail"),22,118)
		elif step == 7:
			await Stage.walk(room,"kael",[at(Vector2(5.40,3.8)),at(Vector2(3.66,5.03)),at(DESK)],405)
			if not Stage.alive(room):return
			room.face_actor(at(DESK_PROP))
			kit.craft = 2
			kit.queue_redraw()
		elif step == 8:
			await Stage.wait(room,.42)
	elif step == 9:
		await night_birth(room,reduced_motion,hatch_sound)
	elif step == 10:
		place_partner(room,RABBIT_STOP)
		place_mother(room,MOTHER_STOP)
	elif step == 11:
		place_partner(room,RABBIT_STOP)
		place_mother(room,MOTHER_STOP)
		room.trail.assign([room.companion_point,room.actor])
	elif step == 12:
		room.mother_sprite.hide()
		set_night_glass(room,0.0)
		start_morning_follow(room)
	elif step >= 13:
		place_mother(room,Vector2(6.0,6.0))
		if not room.get_meta("opening_morning",false):
			place_partner(room,Vector2(12.95,9.75))
			room.trail.assign([room.companion_point,room.actor])
			room.set_meta("opening_morning",true)
	if Stage.alive(room):
		room.can_walk = step in [3,12,14]
		room.opening_pose()

static func start_morning_follow(room: Node2D) -> void:
	# Begin on the same side of the bed: a straight trail from the old hatch
	# position crossed the bed's collision and stranded the companion.
	var point:Vector2=room.actor
	for offset:Vector2 in [Vector2(-80,0),Vector2(0,80),Vector2(80,0),Vector2(0,-80)]:
		var candidate:Vector2=room.actor+offset
		if room._safe(candidate) and room._companion_segment(candidate,room.actor):
			point=candidate
			break
	place_partner(room,(point-at(Vector2.ZERO))/96.0)
	room.trail.assign([room.companion_point,room.actor])
	room.companion_follow=true

static func beat(room: Node2D, action: String) -> void:
	if action=="recognition":
		room.face_mother(room.companion_point)
		await Stage.wait(room,.65)
	elif action=="question":
		var cue := preload("res://scripts/campaign/opening_soul_link.gd").new()
		cue.name="OpeningQuestion"
		cue.question = true
		cue.to = room.position+room.project(room.companion_point)
		cue.z_index = 201
		room.get_parent().add_child(cue)
		room.set_meta("opening_question_shown",true)
		await Stage.wait(room,1.0)
		if is_instance_valid(cue):cue.queue_free()
	elif action=="yawn":
		room.avatar.item_pose(.4,room.avatar.facing)
		await Stage.wait(room,.45)
		if Stage.alive(room):room.avatar.stop_item()

static func soul_link(room: Node2D) -> void:
	room.can_walk=false
	room.face_actor(room.companion_point)
	var fx := preload("res://scripts/campaign/opening_soul_link.gd").new()
	fx.name="OpeningSoulLink"
	fx.from=room.position+room.project(room.actor)-Vector2(0,38)
	fx.to=room.position+room.project(room.companion_point)-Vector2(0,19)
	fx.z_index=201
	room.get_parent().add_child(fx)
	while fx.elapsed<2.6:
		await room.get_tree().process_frame
		if not Stage.alive(room):return
		if not room.story_paused:
			fx.elapsed+=minf(room.get_process_delta_time(),.05)
			fx.queue_redraw()
	fx.queue_free()
	if not Stage.alive(room):return
	room.set_meta("opening_link_done",true)
	room.companion_follow=false
	room.can_walk=false

static func desk_overlay(room: Node2D) -> Node2D:
	var sprite := Props.new()
	sprite.name = "OpeningDeskFX"
	sprite.position = room.position+room.project(at(DESK_PROP))-Vector2(0,51)
	room.get_parent().add_child(sprite)
	return sprite

static func set_night_glass(room: Node2D, amount: float) -> void:
	for texture_name in GLASS_NIGHT:
		var window := room.get_node_or_null("KaelHouseInteriorFloor/"+texture_name) as Sprite2D
		if window == null:
			continue
		var variant := window.get_node_or_null("NightGlass") as Sprite2D
		if variant == null:
			variant = Sprite2D.new()
			variant.name = "NightGlass"
			variant.texture = GLASS_NIGHT[texture_name]
			variant.centered = false
			variant.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			window.add_child(variant)
		variant.visible = amount > 0.0
		variant.modulate.a = amount

static func place_partner(room: Node2D, cell: Vector2) -> void:
	if not is_instance_valid(room.companion):
		room.add_companion()
		if Follow.setup_overworld_art(room.companion,"rabbito",room.avatar.scale.y):
			room.companion_frames.clear()
	room.companion.show()
	room.companion.modulate.a = 1
	room.companion_point = at(cell)
	room.companion.position = room.project(room.companion_point)
	room.opening_pose()

static func place_mother(room: Node2D, cell: Vector2) -> void:
	room.mother_point = at(cell)
	room.mother_reveal = 1
	room.mother_sprite.show()
	room.face_mother(room.actor)
	room.opening_pose()

static func night_birth(room: Node2D, reduced_motion: bool, hatch_sound: Callable) -> void:
	var kit := desk_overlay(room)
	kit.craft = 2
	kit.queue_redraw()
	room.modulate = Color.WHITE
	set_night_glass(room,0.0)
	await Stage.walk(room,"kael",[at(Vector2(3.66,5.03)),at(BED)],480)
	if not Stage.alive(room):return
	room.avatar.hide()
	var bed := room.get_node("Kael_cama/Painted_cama") as Sprite2D
	var sleeping := BedActor.new()
	sleeping.name = "KaelBedPerformance"
	sleeping.bed_texture = bed.texture
	sleeping.position = room.position+bed.position
	sleeping.floor_point = room.position+room.project(at(BED_EXIT))-sleeping.position
	room.get_parent().add_child(sleeping)
	var fade := 4 if reduced_motion else 13
	for i in fade:
		var amount := float(i+1)/fade
		room.modulate = Color.WHITE.lerp(NIGHT,amount)
		sleeping.modulate = room.modulate
		kit.modulate = room.modulate
		set_night_glass(room,1.0)
		await Stage.wait(room,.045)
		if not Stage.alive(room):return
	await Stage.wait(room,.45 if reduced_motion else .86)
	if not Stage.alive(room):return
	var elapsed := 0.0
	var born := false
	var tree := room.get_tree()
	while elapsed < 3.05:
		kit.egg = elapsed
		kit.craft = -1
		kit.modulate = Color.WHITE
		kit.queue_redraw()
		if not born and elapsed >= 2.59:
			born = true
			place_partner(room,HATCH)
			hatch_sound.call()
			sleeping.show_cue()
		await tree.process_frame
		if not Stage.alive(room):return
		if not room.story_paused:
			elapsed += minf(room.get_process_delta_time(),.05)*(1.65 if reduced_motion else 1.0)
	kit.queue_free()
	await Stage.wait(room,.13)
	if not Stage.alive(room):return
	sleeping.hide_cue()
	for beat in [[BedActor.Pose.BRACED,.23],[BedActor.Pose.SEATED,.26],[BedActor.Pose.RISING,.18]]:
		sleeping.set_pose(beat[0])
		await Stage.wait(room,float(beat[1]))
		if not Stage.alive(room):return
	sleeping.hide()
	sleeping.queue_free()
	room.actor = at(BED_EXIT)
	room.avatar.facing = "se"
	room.opening_pose()
	room.avatar.show()
	await Stage.wait(room,.12)
	if not Stage.alive(room):return
	await dash(room,[Vector2(3.65,4.86),Vector2(5.7,3.25),Vector2(8,4.5),Vector2(7.65,6.5),Vector2(5.9,7.22),RABBIT_STOP])
	if not Stage.alive(room):return
	place_mother(room,House.STAIR_END)
	for i in 7:
		room.modulate = NIGHT.lerp(LANDING_LIGHT,float(i+1)/7.0)
		await Stage.wait(room,.04)
		if not Stage.alive(room):return
	await Stage.walk(room,"mother",[at(Vector2(11.75,3.85)),at(Vector2(9,4)),at(MOTHER_STOP)],465)
	if Stage.alive(room):
		room.face_actor(room.mother_point)
		room.face_mother(room.companion_point)

static func dash(room: Node2D, waypoints: Array) -> void:
	var tree := room.get_tree()
	for cell: Vector2 in waypoints:
		var target := at(cell)
		var start: Vector2 = room.companion_point
		var distance := start.distance_to(target)
		var travelled := 0.0
		while travelled < distance:
			await tree.process_frame
			if not Stage.alive(room):return
			if room.story_paused:continue
			var dt := minf(room.get_process_delta_time(),.05)
			var step := minf(distance-travelled,430.0*dt)
			travelled += step
			var point := start.lerp(target,travelled/distance)
			var movement: Vector2 = room.project(point)-room.project(room.companion_point)
			room.companion_point = point
			room.companion.position = room.project(point)
			var facing := preload("res://scripts/kael_video_avatar.gd").facing_for(movement,"se")
			Follow.animate(room.companion,dt,step,128)
			Follow.orient(room.companion,facing)
			room.face_actor(point)
			room.opening_pose()
	Follow.animate(room.companion,.1,0,128)
