extends Node2D
const Tokens = preload("res://scripts/campaign/ui_tokens.gd")
const HouseArt=preload("res://scripts/campaign/house_modern.gd")
const KaelInterior=preload("res://scripts/campaign/kael_house_interior.gd")
const ProfessorArt=preload("res://scripts/campaign/professor_interior_v2.gd")
const ShopArt=preload("res://scripts/campaign/shop_modern.gd")
const Controls = preload("res://scripts/campaign/controls.gd")
const CompanionFollow = preload("res://scripts/campaign/companion_follow.gd")
const RETALHO_IDLE := preload("res://assets/campaign/retalho-v1/overworld-idle-eight.png")
const RETALHO_WALK := "res://assets/campaign/retalho-v1/overworld-walk-eight.png"
var retalho_walk: Texture2D
const Locomotion = preload("res://scripts/campaign/locomotion.gd")
## Uses the original room coordinates, footprints and 2:1 projection.
signal interacted(id: String)
const Avatar = preload("res://scripts/avatar.gd")
const NpcPixels = preload("res://scripts/npc_pixel_sprite.gd")
var data: Dictionary
var actor := Vector2.ZERO
var can_walk := false
var target_hotspot := ""
var avatar: Node2D
var props: Array[Dictionary] = []
var camera: Dictionary
var near := ""
var outlined_person: Sprite2D
const InteractionOutline = preload("res://scripts/overworld/interaction_outline.gd")
var companion: Sprite2D
var companion_frames: Array = []
var companion_point := Vector2.ZERO
var trail: Array[Vector2] = []
var clock := 0.0
var mother_sprite: Sprite2D
var mother_point := Vector2.ZERO
var mother_facing := 0
var mother_walking := false
var mother_stair:=0
var mother_reveal := 1.0
var story_paused := false
var cinematic_actor_moving := false
var companion_follow := true
var retalho_follower := false
var retalho_resident:Sprite2D
var retalho_point:=Vector2.ZERO
var retalho_goal:=Vector2.ZERO
var retalho_wait:=0.0
var retalho_direction:=0
var opening_tv: Node2D
var target_marker: Node2D

func configure(room: Dictionary, point: Array, walk: bool, target: String, mother: bool, partner: bool) -> void:
	for child in get_children():
		child.free()
	props.clear()
	retalho_follower=false
	retalho_resident=null
	outlined_person = null
	companion = null
	mother_sprite = null
	companion_frames.clear()
	trail.clear()
	data = ProfessorArt.room_data(room) if ProfessorArt.applies(room) else HouseArt.room_data(room)
	target_marker=Node2D.new()
	target_marker.z_index=250
	target_marker.draw.connect(_draw_target)
	add_child(target_marker)
	camera = data.camera
	actor = Vector2(point[0], point[1])
	var house_v2: bool = data.get("kaelHouseV2", false)
	if house_v2 and not _safe(actor):
		actor = KaelInterior.point(KaelInterior.STAIR_END if data.upperFloor else KaelInterior.ENTRY)
	if ProfessorArt.applies(data):actor = ProfessorArt.resume_point(actor, data.blocked)
	if ShopArt.applies(data):actor=preload("res://scripts/campaign/shop_data.gd").resume_point(actor)
	can_walk = walk
	target_hotspot = target
	if house_v2:
		KaelInterior.Render.build_floor(self)
	elif ShopArt.applies(data):
		ShopArt.build_floor(self)
	elif ProfessorArt.applies(data):
		ProfessorArt.build_floor(self)
	elif HouseArt.applies(data):
		HouseArt.build_floor(self)
	else:
		var floor_sprite := Sprite2D.new()
		floor_sprite.texture = load("res://assets/campaign/" + data.floorImage)
		floor_sprite.centered = false
		floor_sprite.z_index = 0
		add_child(floor_sprite)
	for prop in data.props:
		var sprite:Node2D
		if house_v2:
			sprite=KaelInterior.Render.create_prop(self,prop)
		elif ShopArt.applies(data):
			sprite=ShopArt.create_prop(self,prop)
		elif ProfessorArt.applies(data):
			sprite=ProfessorArt.create_prop(self,prop)
		elif HouseArt.applies(data):
			sprite=HouseArt.create_prop(self,prop)
		else:
			sprite=Sprite2D.new()
			sprite.texture = load("res://assets/campaign/" + prop.image)
			sprite.centered = false
			sprite.position = Vector2(prop.rect[0], prop.rect[1])
			sprite.scale = Vector2(prop.rect[2], prop.rect[3]) / sprite.texture.get_size()
		add_child(sprite)
		props.append({"node": sprite, "rect": prop.footprint, "layer": "flat" if prop.kind == "flat" else "wall" if prop.kind.begins_with("wall") else ""})
	avatar = Avatar.new()
	add_child(avatar)
	avatar.scale = Vector2.ONE if ShopArt.applies(data) or ProfessorArt.applies(data) else Vector2.ONE * .80 * Avatar.BODY_SCALE * float(camera.scale)
	if house_v2:
		avatar.scale = Vector2.ONE
	props.append({"node": avatar, "rect": {}, "layer": "", "actor": true})
	if mother:
		var npc := Sprite2D.new()
		if data.get("id") == "professor":
			NpcPixels.setup(npc,"professor",NpcPixels.height_for("professor",avatar.scale.y))
		else:
			NpcPixels.setup(npc,"mae",NpcPixels.height_for("mae",avatar.scale.y))
		var location: Array = data.layout.blocking.mother
		mother_point=Vector2(location[0],location[1])
		mother_sprite=npc
		npc.position = project(Vector2(location[0], location[1]))
		add_child(npc)
		props.append({"node": npc, "rect": _foot(Vector2(location[0], location[1])), "layer": ""})
	if ShopArt.applies(data):ShopArt.add_owner(self)
	if partner:add_companion()
	_update_order()

func add_companion() -> void:
	if not is_instance_valid(companion):
		var rabbit := Sprite2D.new()
		rabbit.texture = load("res://assets/rabbito.png")
		var atlas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/rabbito.json"))
		var frame: Dictionary = atlas.frames[atlas.animations.idle[0]].frame
		rabbit.region_enabled = true
		rabbit.region_rect = Rect2(frame.x, frame.y, frame.w, frame.h)
		rabbit.offset = Vector2(0, -100)
		rabbit.scale = Vector2.ONE * .27 * float(camera.scale)
		companion_point = actor + Vector2(-60, 30)
		if not _safe(companion_point):
			companion_point = actor
		rabbit.position = project(companion_point)
		companion = rabbit
		for key in atlas.animations.idle:
			companion_frames.append(atlas.frames[key].frame)
		trail.append(actor)
		add_child(rabbit)
		props.append({"node": rabbit, "rect": _foot(companion_point), "layer": "", "follower": true})
	_update_order()

func opening_pose() -> void:
	avatar.position=project(actor)
	if is_instance_valid(mother_sprite):
		NpcPixels.animate_walk(mother_sprite,mother_walking,clock,mother_stair!=0)
		mother_sprite.position=project(mother_point)+Vector2(0,(1.0-mother_reveal)*40.0*float(camera.scale))
		if data.get("id")!="professor":
			if mother_sprite.material!=null:
				NpcPixels.reveal(mother_sprite,mother_reveal)
		for item in props:
			if item.node==mother_sprite:item.rect=_foot(mother_point)
	_update_order()

func face_actor(target: Vector2) -> void:
	var direction := project(target)-project(actor)
	avatar.face_motion(direction)

func face_mother(target: Vector2) -> void:
	var direction := project(target)-project(mother_point)
	mother_facing=(2 if direction.x>0 else 1) if absf(direction.x)>absf(direction.y) else (3 if direction.y<0 else 0)
	if is_instance_valid(mother_sprite):NpcPixels.face_motion(mother_sprite,direction)

func enable_stair_reveal() -> void:
	if not is_instance_valid(mother_sprite) or mother_sprite.material!=null:return
	NpcPixels.reveal(mother_sprite,mother_reveal)

func set_story_paused(value: bool) -> void:
	story_paused=value
	_update_person_outline()
	avatar.set_process(not value)
	if value:avatar.moving=false; avatar.running=false
	if is_instance_valid(opening_tv):
		if opening_tv.has_method("set_cinematic_paused"):opening_tv.set_cinematic_paused(value or not opening_tv.visible)
		else:opening_tv.set_process(not value and opening_tv.visible)

func project(p: Vector2) -> Vector2:
	if ShopArt.applies(data):return ShopArt.visible_point(p)
	if ProfessorArt.applies(data):return ProfessorArt.visible_point(p)
	var point := Vector2((p.x - p.y) * .82, (p.x + p.y) * .41) if data.get("projection") == "street" else Vector2((p.x - p.y) / 3, (p.x + p.y) / 6)
	return (point - Vector2(camera.x, camera.y)) * float(camera.scale)

func _foot(p: Vector2) -> Dictionary:
	var u: float = (p.x - data.layout.floor.x) / 96
	var v: float = (p.y - data.layout.floor.y) / 96
	return {"u0": u - .12, "u1": u + .12, "v0": v - .12, "v1": v + .12}

func _behind(a: Dictionary, b: Dictionary) -> bool:
	return a.u1 <= b.u0 + .000001 or a.v1 <= b.v0 + .000001

func _update_order() -> void:
	avatar.position = project(actor)
	if ShopArt.applies(data):
		position = ShopArt.camera_offset(actor)
	if data.get("projection") == "street":
		position = Vector2(480, 320) - avatar.position
	var rest: Array[Dictionary] = []
	var ordered: Array[Dictionary] = []
	for layer in ["wall", "flat"]:
		for item in props:
			if item.layer == layer:
				ordered.append(item)
	for item in props:
		if item.get("actor", false):
			item.rect = _foot(actor)
		if item.get("follower", false):
			item.rect = _foot(companion_point)
		if item.layer == "":
			rest.append(item)
	while not rest.is_empty():
		var pick := -1
		for i in rest.size():
			var blocked := false
			for j in rest.size():
				if i != j and _behind(rest[j].rect, rest[i].rect) and not _behind(rest[i].rect, rest[j].rect):
					blocked = true
					break
			if not blocked:
				pick = i
				break
		if pick < 0:
			pick = 0
			for i in rest.size():
				if rest[i].rect.u1 + rest[i].rect.v1 < rest[pick].rect.u1 + rest[pick].rect.v1:
					pick = i
		ordered.append(rest.pop_at(pick))
	for i in ordered.size():
		ordered[i].node.z_index = i + 1

func _safe(p: Vector2) -> bool:
	for dx in [-14, 0, 14]:
		for dy in [-14, 0, 14]:
			var inside := false
			for r in data.walkable:
				inside = inside or Rect2(r[0], r[1], r[2], r[3]).has_point(p + Vector2(dx, dy))
			if not inside:
				return false
	for r in data.blocked:
		if Rect2(r[0] - 14, r[1] - 14, r[2] + 28, r[3] + 28).has_point(p):
			return false
	return true

func _process(delta: float) -> void:
	if not is_instance_valid(avatar):
		return
	if story_paused:return
	clock += delta
	if is_instance_valid(target_marker):target_marker.queue_redraw()
	if is_instance_valid(mother_sprite):opening_pose()
	_step_retalho_resident(delta)
	if is_instance_valid(companion) and companion_follow:
		if not retalho_follower and not companion_frames.is_empty():
			var frame:Dictionary=companion_frames[int(clock*12)%companion_frames.size()]
			companion.region_rect=Rect2(frame.x,frame.y,frame.w,frame.h)
		if trail.is_empty() or trail.back().distance_to(actor) > 8:
			trail.append(actor)
		var companion_before := companion_point
		companion_point=CompanionFollow.advance(companion_point,trail,minf(delta,.05),720.0,70.0,_companion_segment)
		if not retalho_follower: CompanionFollow.animate(companion,delta,companion_before.distance_to(companion_point),128.0)
		companion.position = project(companion_point)
		if retalho_follower:_step_retalho_pose(companion,companion_before,companion_point)
		else:CompanionFollow.orient(companion,avatar.facing)
		_update_order()
	near = ""
	var nearest := INF
	for spot in data.hotspots:
		if target_hotspot!="*" and spot.id!=target_hotspot:continue
		var distance:=Vector2(spot.x,spot.y).distance_to(actor)
		var reach:=150.0 if spot.id=="stairs" else 110.0
		if distance<=reach and distance<nearest:
			near=spot.id;nearest=distance
	_update_person_outline()
	avatar.running=false
	avatar.moving = cinematic_actor_moving
	if not can_walk:
		return
	Locomotion.update()
	var input := Controls.direction()
	if input.length() < .1:
		return
	# Invert the room projection so screen directions match the player's input.
	var travel := Vector2(1.5 * input.x + 3 * input.y, 3 * input.y - 1.5 * input.x)
	if ProfessorArt.applies(data):
		travel *= ProfessorArt.FLOOR.size / ProfessorArt.CELLS
	var world := travel.normalized() * input.length() * 360 * Locomotion.multiplier() * minf(delta, .05)
	var steps := maxi(1, ceili(world.length() / 4))
	var before := actor
	for i in steps:
		var move := world / steps
		var previous:=actor
		if _safe(actor + move):
			actor += move
		elif _safe(actor + Vector2(move.x, 0)):
			actor.x += move.x
		elif _safe(actor + Vector2(0, move.y)):
			actor.y += move.y
		if actor!=previous and is_instance_valid(companion) and companion_follow:
			if trail.is_empty():trail.append(previous)
			trail.append(actor)
	avatar.moving = actor.distance_to(before)>.01
	avatar.running=avatar.moving and Locomotion.requested()
	if avatar.moving:avatar.face_motion(project(actor)-project(before))
	if is_instance_valid(companion) and not retalho_follower:
		CompanionFollow.orient(companion,avatar.facing)
	_update_order()

func _companion_segment(from:Vector2,to:Vector2) -> bool:
	var samples:=maxi(1,ceili(from.distance_to(to)/4.0))
	for i in range(1,samples+1):
		if not _safe(from.lerp(to,float(i)/samples)):return false
	return true

func _unhandled_input(event: InputEvent) -> void:
	if can_walk and Controls.pressed(event, "interact") and not near.is_empty() and (near == target_hotspot or target_hotspot == "*"):
		get_viewport().set_input_as_handled()
		interacted.emit(near)

func _draw_target() -> void:
	if not can_walk:return
	for spot in data.get("hotspots",[]):
		if spot.id!=target_hotspot:continue
		var at:=project(Vector2(spot.x,spot.y))
		var color:=Tokens.CEU
		target_marker.draw_arc(at,20,0,TAU,32,color,2,true)
		target_marker.draw_colored_polygon(PackedVector2Array([at+Vector2(-7,-38),at+Vector2(7,-38),at+Vector2(0,-27)]),color)


func _face_retalho(sprite:Sprite2D,facing:String,phase := 0)->void:
	var index:=maxi(0,NpcPixels.DIRECTIONS.find(facing))
	var stride := phase == 1 or phase == 3
	sprite.texture=retalho_walk if stride else RETALHO_IDLE
	var row := floori(index/4.0)+(2 if phase==3 else 0)
	sprite.region_rect=Rect2((index%4)*64,row*96,64,96)
	sprite.flip_h=false
	sprite.set_meta("retalho_facing",facing)

func _step_retalho_pose(sprite:Sprite2D,before:Vector2,after:Vector2)->void:
	var facing := str(sprite.get_meta("retalho_facing","se"))
	var distance := before.distance_to(after)
	if distance < .01:
		_face_retalho(sprite,facing)
		return
	facing=preload("res://scripts/kael_video_avatar.gd").facing_for(project(after)-project(before),facing)
	var travel := fposmod(float(sprite.get_meta("retalho_stride",0.0))+distance,88.0)
	sprite.set_meta("retalho_stride",travel)
	_face_retalho(sprite,facing,floori(travel/22.0))

func _style_retalho(sprite:Sprite2D)->void:
	if retalho_walk == null: retalho_walk=load(RETALHO_WALK)
	sprite.region_enabled=true
	sprite.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.offset=Vector2(0,-44)
	sprite.scale=Vector2.ONE*(NpcPixels.height_for("mae",avatar.scale.y)/82.0)
	_face_retalho(sprite,"se")

func equip_retalho_follower()->void:
	retalho_follower=true
	_style_retalho(companion)

func add_retalho_resident()->void:
	if is_instance_valid(retalho_resident):return
	# Pick a spot with room for a patrol, using the same footprints as Kael.
	var start:=Vector2.INF
	for rect in data.walkable:
		var center:=Rect2(rect[0],rect[1],rect[2],rect[3]).get_center()
		if _safe(center) and center.distance_to(mother_point)>72 and (not start.is_finite() or center.distance_to(mother_point)<start.distance_to(mother_point)):
			start=center
	if not start.is_finite():return
	retalho_point=start
	retalho_goal=start
	retalho_wait=.65
	retalho_resident=Sprite2D.new()
	retalho_resident.name="RetalhoResidente"
	_style_retalho(retalho_resident)
	retalho_resident.position=project(start)
	add_child(retalho_resident)
	props.append({"node":retalho_resident,"rect":_foot(start),"layer":""})
	_update_order()

func _step_retalho_resident(delta:float)->void:
	if not is_instance_valid(retalho_resident):return
	if retalho_point.distance_to(retalho_goal)<1.0:
		_step_retalho_pose(retalho_resident,retalho_point,retalho_point)
		retalho_wait-=delta
		if retalho_wait>0:return
		retalho_wait=.75
		for index in 8:
			retalho_direction=(retalho_direction+1)%8
			var candidate:=retalho_point+Vector2.RIGHT.rotated(retalho_direction*PI/4.0)*132.0
			if candidate.distance_to(mother_point)<66 or candidate.distance_to(actor)<54:continue
			if _companion_segment(retalho_point,candidate):
				retalho_goal=candidate
				break
		return
	var next:=retalho_point.move_toward(retalho_goal,125.0*minf(delta,.05))
	if next.distance_to(actor)<32 or next.distance_to(mother_point)<44:
		retalho_goal=retalho_point
		_step_retalho_pose(retalho_resident,retalho_point,retalho_point)
		return
	_step_retalho_pose(retalho_resident,retalho_point,next)
	retalho_point=next
	retalho_resident.position=project(next)
	for item in props:
		if item.node==retalho_resident:item.rect=_foot(next)
	_update_order()

func _update_person_outline() -> void:
	var target: Sprite2D
	if can_walk and not story_paused:
		match near:
			"mother", "professor": target = mother_sprite
			"counter": target = get_node_or_null("ShopOwner/Art") as Sprite2D
	if outlined_person == target:
		return
	InteractionOutline.set_active(outlined_person, false)
	outlined_person = target
	InteractionOutline.set_active(outlined_person, true)
