extends Node2D

const DIR := "res://assets/overworld/bacia-2d/"
signal departed(destination: String)
const COUNTRY_DIR := "res://assets/overworld/kronasta-pais/"
const EXPLORATION_ZOOM := 2.6
const ACTOR_ART_SCALE := .56
const CAMERA_HEADROOM := Vector2(0,-19)
const CAMERA_LOOK_AHEAD := Vector2(15,7)
const CAMERA_RESPONSE := 7.0
var horizon_strips: Array=[]
var outskirts:=Node2D.new()
const Controls := preload("res://scripts/campaign/controls.gd")
const Follow := preload("res://scripts/campaign/companion_follow.gd")
var campaign_controls := false
var partner_model := ""
var equipped_art := false
var resident_species := ""
var resident_sprite: Sprite2D
var companion_last := Vector2.INF

var sector_id := "bacia"
var sector_name := "Bacia do Primeiro Vento"
var exits: Array = []
var country_pieces: Array = []
var leaving := false
var resident: Array = []
var resident_uv := Vector2.ZERO
var conversation_until := 0.
var field_prompt: Callable
var field_interact: Callable
const BUILDINGS := ["moinho","abrigo","fornos","cooperativa","mercado","observatorio","meteo","oficina","armazem","casa","torre","cartografia","cafe","clube","sobrado","clinica"]
const Avatar := preload("res://scripts/avatar.gd")
var plan: Dictionary
var tiles: Array[Sprite2D] = []
var props: Array[Node2D] = []
var kael := Avatar.new()
var partner := Sprite2D.new()
var cam := Camera2D.new()
var actor := Vector2(7.5,10.7)
var companion := Vector2(6.5,10.7)
var footprints: Array[Vector2] = []
var time := 0.
var atlas: Texture2D
var volumes: Texture2D
var sheets := {}
var plain := false
const CANOPIES := ["ipe","gameleira","angico","florida"]
var foliage: Array[Sprite2D] = []
var water: Array[Node2D] = []
var sky := Sprite2D.new()
var wildlife: Array[Sprite2D] = []
var last_fauna_time := 0.0
var lots: Array[Rect2] = []
var supports: Array[Vector3] = []
var arch: Sprite2D
var arch_uv := Vector2.ZERO
var overview := false
var camera_lead := Vector2.ZERO
var field_label := Label.new()
var note_until := 0.
var last_mark := ""
var flags: Array[Node2D] = []
var last_tick := -1
var textures := {}
const RADII := {"pinheiro":.22,"espigao":.45,"frente-gelo":.38,"parede-gelo":.38,"crista":.22,"basalto":.19}

func tex(path: String) -> Texture2D:
	var local_edit:=not campaign_controls and OS.has_feature("editor") and (path.begins_with(DIR) or path.begins_with(COUNTRY_DIR))
	if not local_edit and ResourceLoader.exists(path):return load(path)
	# O atalho de exploração também serve para revisar PNGs soltos do Mundo Studio.
	var source:=Image.new()
	if source.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK:
		return ImageTexture.create_from_image(source)
	push_error("Textura ausente em Kronasta: "+path)
	return null

func cell(p: Vector2) -> Dictionary:
	if p.x<0 or p.y<0 or p.x>=plan.w or p.y>=plan.h: return {}
	return plan.cells[floori(p.y)*int(plan.w)+floori(p.x)]

func altitude(p: Vector2) -> float:
	var c := cell(p)
	if c.is_empty(): return 0
	return float(c.get("deck",1)) if c.bridge else lerpf(c.left,c.right,fposmod(p.x,1.))

func project(p: Vector2) -> Vector2:
	return Vector2((p.x-p.y)*24,(p.x+p.y)*12-altitude(p))

func place(node: Node2D,p: Vector2) -> void:
	node.position=project(p).round()
	node.z_index=roundi((p.x+p.y)*16)

func _ready() -> void:
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	RenderingServer.set_default_clear_color(Color("#83ae77"))
	var area := DIR if sector_id=="bacia" else COUNTRY_DIR+sector_id+"/"
	plan=JSON.parse_string(FileAccess.get_file_as_string(area+"planta.json"))
	atlas=tex(area+"atlas.png")
	volumes=tex(area+"volumes.png")
	for c: Dictionary in plan.cells:
		var tile:=Sprite2D.new()
		tile.centered=false
		tile.texture=atlas
		tile.region_enabled=true
		tile.region_rect=Rect2(c.x*50,c.y*90,50,90)
		tile.offset=Vector2(-24,-44)
		tile.position=Vector2((c.x-c.y)*24,(c.x+c.y)*12)
		tile.z_index=(c.x+c.y)*16
		add_child(tile)
		tiles.append(tile)
		if (c.wet or c.zone=="lava") and not c.bridge:
			var surface:=Node2D.new()
			tile.add_child(surface)
			surface.draw.connect(draw_water.bind(surface,c))
			water.append(surface)
	for t: Array in plan.trees:
		var tree := decoration(CANOPIES[int(t[2])], Vector2(t[0],t[1]), 6)
		foliage.append(tree)
	for rect: Array in plan.get("lots",[]):
		lots.append(Rect2(rect[0],rect[1],rect[2]-rect[0],rect[3]-rect[1]))
	for t: Array in plan.props:
		var uv:=Vector2(t[0],t[1])
		var prop:=decoration(t[2],uv)
		if BUILDINGS.has(t[2]) and not plan.has("lots"):
			supports.append(Vector3(uv.x,uv.y,1.1))
		if RADII.has(t[2]):
			supports.append(Vector3(uv.x,uv.y,RADII[t[2]]))
		if t[2]=="arco":
			arch=prop
			arch_uv=uv
			arch.offset=Vector2(2,-40)
	for animal: Array in plan.fauna:
		wildlife.append(add_soulmon(animal[2],Vector2(animal[0],animal[1])))
	for c: Dictionary in plan.cells:
		if not c.bridge: continue
		for side in [0,1]:
			var northbound: bool=c.get("axis","u")=="v"
			var offset: float=-.5 if side==0 else 1.5
			var neighbor := cell(Vector2(c.x+offset,c.y+.5) if northbound else Vector2(c.x+.5,c.y+offset))
			if neighbor.get("bridge",false): continue
			var rail:=Node2D.new()
			add_child(rail)
			var p:=Vector2(c.x+side,c.y) if northbound else Vector2(c.x,c.y+side)
			if northbound:rail.scale.x=-1
			rail.position=Vector2((p.x-p.y)*24,(p.x+p.y)*12-float(c.get("deck",1)))
			rail.z_index=roundi((p.x+p.y+.5)*16)+1
			rail.draw.connect(draw_rail.bind(rail,northbound))
	var signs: Array = [Vector2(9.86,10.1),Vector2(13.17,11.96),Vector2(9.83,3.12),Vector2(13.17,3.94)] if sector_id=="bacia" else []
	for gate: Dictionary in exits:
		var beside := Vector2(0,.9) if gate.side in ["oeste","leste"] else Vector2(.9,0)
		signs.append(Vector2(gate.x,gate.y)+beside)
	for uv in signs:
		var flag:=Node2D.new()
		add_child(flag)
		place(flag,uv)
		flag.draw.connect(draw_flag.bind(flag))
		flags.append(flag)
		props.append(flag)
	if sector_id=="bacia": decoration("posto",Vector2(4.5,13.5))
	sky.texture=tex(DIR+"horizonte.png")
	sky.z_index=-1000
	add_child(sky)
	add_child(outskirts)
	outskirts.z_index=-900
	for strip: Array in horizon_strips:
		var neighbor_land:=Sprite2D.new()
		neighbor_land.centered=false
		neighbor_land.texture=tex(COUNTRY_DIR+sector_id+"/horizonte-"+str(strip[0])+".png")
		neighbor_land.position=Vector2(strip[1],strip[2])
		outskirts.add_child(neighbor_land)
	if not resident.is_empty():
		var plaza: Dictionary=plan.landmarks[0]
		resident_uv=Vector2(plaza.u,plaza.v)+Vector2(-.85,.75)
		if not resident_species.is_empty():
			resident_sprite=add_soulmon(resident_species,resident_uv)
		else:
			resident_sprite=Sprite2D.new()
			resident_sprite.texture=tex("res://assets/npc-ds/"+str(resident[0])+".png")
			resident_sprite.scale=Vector2.ONE*.47
			resident_sprite.offset.y=2-resident_sprite.texture.get_height()*.5
			add_child(resident_sprite)
			place(resident_sprite,resident_uv)
			props.append(resident_sprite)
	add_child(kael)
	kael.scale=Vector2.ONE*ACTOR_ART_SCALE
	add_child(partner)
	if campaign_controls:
		equipped_art=Follow.setup_overworld_art(partner,partner_model,kael.scale.y)
		partner.visible=equipped_art
	else:
		for key in ["idle","walk"]: sheets[key]=tex("res://assets/campaign/overworld-animations-v1/rabbito/"+key+".png")
		partner.scale=Vector2.ONE*.53
		partner.vframes=2
	add_child(cam)
	var interface_layer:=CanvasLayer.new()
	interface_layer.layer=2
	add_child(interface_layer)
	interface_layer.add_child(field_label)
	field_label.position=Vector2(16,14)
	field_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	field_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	field_label.offset_left=16
	field_label.offset_top=14
	field_label.offset_right=-16
	field_label.add_theme_font_size_override("font_size",18)
	field_label.add_theme_constant_override("outline_size",5)
	field_label.add_theme_color_override("font_outline_color",Color("#23353b"))
	update_pose(false)

func decoration(id: String, uv: Vector2, frames := 1) -> Sprite2D:
	if not textures.has(id): textures[id]=tex((COUNTRY_DIR if id in country_pieces else DIR)+id+".png")
	var sprite:=Sprite2D.new()
	sprite.texture=textures[id]
	sprite.hframes=frames
	sprite.offset.y=3-roundi(sprite.texture.get_height()*.5)
	add_child(sprite)
	place(sprite,uv)
	props.append(sprite)
	return sprite

func add_soulmon(id: String, uv: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	if not Follow.setup_overworld_art(sprite,id,ACTOR_ART_SCALE):
		sprite.free()
		return decoration(id,uv,8)
	Follow.animate(sprite,0.0,0.0)
	add_child(sprite)
	place(sprite,uv)
	props.append(sprite)
	return sprite

func animate_soulmon(sprite: Sprite2D, delta: float, motion: Vector2, legacy_frame: int) -> void:
	if sprite.has_meta("animation_model"):
		if motion.length_squared()>.00000001:
			sprite.set_meta("facing","sw" if motion.x-motion.y<0.0 else "se")
		Follow.animate(sprite,delta,motion.length(),.7)
	else:
		if motion.length_squared()>.00000001:
			sprite.flip_h=motion.x-motion.y<0.0
		sprite.frame=posmod(legacy_frame,sprite.hframes)

func prop_bounds(sprite: Sprite2D) -> Rect2:
	if sprite.has_meta("animation_model"):
		var bounds := Follow.visible_bounds(sprite)
		bounds.position += sprite.position
		return bounds
	return sprite.transform*sprite.get_rect()

func draw_rail(n: Node2D, on_pier: bool) -> void:
	if on_pier:
		n.draw_line(Vector2(0,2),Vector2(24,14),Color("#634d40"),4)
		n.draw_rect(Rect2(-2,1,4,12),Color("#51463f"))
		n.draw_rect(Rect2(0,1,2,10),Color("#896953"))
	n.draw_line(Vector2(0,-8),Vector2(24,4),Color("#594a43"),3)
	n.draw_line(Vector2(0,-9),Vector2(24,3),Color("#d5aa70"),1)
	n.draw_line(Vector2(0,-3),Vector2(24,9),Color("#80634c"),2)
	n.draw_rect(Rect2(-2,-12,4,13),Color("#735843"))
	n.draw_rect(Rect2(-2,-12,2,12),Color("#ad8557"))
	n.draw_rect(Rect2(-2,-13,4,2),Color("#e7c58a"))

func draw_flag(n: Node2D) -> void:
	n.draw_rect(Rect2(-2,-30,3,30),Color("#63503e"))
	n.draw_rect(Rect2(-2,-30,1,28),Color("#dfbe83"))
	n.draw_rect(Rect2(-3,-32,4,3),Color("#edc678"))
	var flutter:=roundi(sin(time*3+n.position.x)*1.5)
	var pennant:=PackedVector2Array([Vector2(1,-29),Vector2(10,-27+flutter),Vector2(12,-13+flutter),Vector2(6,-16),Vector2(1,-13)])
	n.draw_colored_polygon(pennant,Color("#326077"))
	n.draw_polyline(pennant,Color("#284a5c"),1)
	n.draw_polyline(PackedVector2Array([Vector2(3,-23),Vector2(5,-26),Vector2(8,-23),Vector2(6,-20),Vector2(3,-23)]),Color("#a7e3d2"),1)

func draw_water(n: Node2D,c: Dictionary) -> void:
	if plain:return
	var phase:=floori(time*7)
	if c.zone=="lava":
		var age:=posmod(phase+int(c.x)*3+int(c.y)*5,17)
		if age<8:
			var x:=posmod(int(c.x)*13+int(c.y)*3,18)-9
			n.draw_rect(Rect2(x,11-float(c.left),2+mini(age,7-age),1),Color("#ffd26d"))
		return
	# Faíscas de luz espaçadas. O deslocamento acompanha a corrente.
	for i in 3:
		var seed_value:=int(c.x)*31+int(c.y)*17+i*13
		var t:=posmod(seed_value+phase,21)
		if t>11:continue
		var px:=posmod(seed_value,15)-7-floori(t/4.)
		var py:=7+posmod(seed_value,8)-float(c.left)+floori(t/5.)
		var span:=1+mini(t,11-t)
		n.draw_rect(Rect2(px,py,span,1),Color("#8ad0c5"))
	var upstream:=cell(Vector2(c.x+.5,c.y-.5))
	if upstream.get("wet",false) and upstream.left-c.left>=6:
		# A célula que recebe a queda desenha o impacto sobre a própria água.
		for u in 24:
			var strand:=u+int(c.x)*24
			var reach:=3+roundi(1.6*sin(strand*.45+phase*.55))
			for v in range(reach):
				var pixel:=Vector2(u-v,roundi((u+v)*.5)-c.left)
				n.draw_rect(Rect2(pixel,Vector2(2,2)),Color("#d2f0dc") if v<2 else Color("#94d3ca"))
			if posmod(strand+phase,9)<4:
				var wake:=Vector2(u-reach-3,roundi((u+reach+3)*.5)-c.left)
				n.draw_rect(Rect2(wake,Vector2(3,1)),Color("#91cdc7"))
	var downstream:=cell(Vector2(c.x+.5,c.y+1.5))
	if not downstream.get("wet",false):return
	var drop_height:float=c.left-downstream.left
	if drop_height<6:return
	for i in 24:
		var lip:=Vector2(i-24,roundi(12+i*.5)-float(c.left))
		var along:=int(c.x)*24+i
		var band:=sin(along*.37)+.45*sin(along*1.07)
		var tint:=Color("#88d4d3") if band>.25 else Color("#57b6c6") if band>-.75 else Color("#3c98b0")
		n.draw_rect(Rect2(lip,Vector2(1,drop_height)),tint)
		var offset:=posmod(phase*3+roundi(4*sin(along*.32))+int(along/6)*7,int(drop_height))
		n.draw_rect(Rect2(lip+Vector2(0,offset),Vector2(1,minf(4,drop_height-offset))),Color("#b3e9df"))
		var froth:=roundi(1.5*sin(along*.4+phase*.6))
		n.draw_rect(Rect2(lip+Vector2(-2,drop_height-2+froth),Vector2(3,3)),Color("#dcf5de"))

func environment_tick() -> void:
	var screen:=get_viewport_rect().size/cam.zoom
	sky.scale=Vector2.ONE*maxf(screen.x/900.,screen.y/400.)
	sky.position=(cam.position*.91+Vector2(0,12)).round()
	if arch:
		var inside:=absf(actor.x-arch_uv.x)<1.15 and actor.y>arch_uv.y-1.65 and actor.y<arch_uv.y+.3
		arch.modulate.a=.38 if inside else 1.
	var tick:=floori(time*7)
	var elapsed := time-last_fauna_time
	var previous_time := last_fauna_time
	last_fauna_time=time
	if not resident_species.is_empty() and is_instance_valid(resident_sprite):
		animate_soulmon(resident_sprite,elapsed,Vector2.ZERO,tick)
	for i in wildlife.size():
		var sprite:=wildlife[i]
		var spec:Array=plan.fauna[i]
		var home:=Vector2(spec[0],spec[1])
		var uv := home
		var motion := Vector2.ZERO
		if spec[3]:
			var drift := Vector2(sin(time*.36+i)*.32,cos(time*.32+i)*.22)
			var previous_drift := Vector2(sin(previous_time*.36+i)*.32,cos(previous_time*.32+i)*.22)
			uv += drift
			motion = drift-previous_drift
		place(sprite,uv)
		animate_soulmon(sprite,elapsed,motion,tick+i)
	if tick==last_tick:return
	last_tick=tick
	for tree in foliage:
		var delay:=roundi(tree.position.x*.09+tree.position.y*.025)
		tree.frame=posmod(floori((tick+delay)/2.),6)
	for surface in water:surface.queue_redraw()
	for flag in flags:flag.queue_redraw()

func can_stand(p: Vector2) -> bool:
	var c:=cell(p)
	if c.is_empty(): return false
	if c.zone=="lava" or (c.wet and not c.bridge): return false
	for t: Array in plan.trees:
		if p.distance_squared_to(Vector2(t[0],t[1]))<.09:return false
	for lot in lots:
		if lot.has_point(p):return false
	for support in supports:
		if p.distance_squared_to(Vector2(support.x,support.y))<support.z*support.z:return false
	if sector_id=="bacia" and p.distance_to(Vector2(4.5,13.5))<.73:return false
	if arch and p.y>=arch_uv.y-1.4 and p.y<=arch_uv.y and absf(p.x-arch_uv.x)>1.0 and absf(p.x-arch_uv.x)<1.82:return false
	return true

func step_to(p: Vector2) -> bool:
	var c:=cell(p)
	if leaving: return false
	if c.is_empty():
		for gate: Dictionary in exits:
			var crosses: bool = (gate.side=="oeste" and p.x<0) or (gate.side=="leste" and p.x>=plan.w) or (gate.side=="norte" and p.y<0) or (gate.side=="sul" and p.y>=plan.h)
			if crosses and p.distance_to(Vector2(gate.x,gate.y))<1.5:
				leaving=true
				departed.emit(gate.to)
				break
		return false
	if not can_stand(p) or absf(altitude(p)-altitude(actor))>2.: return false
	if p.is_equal_approx(actor):return true
	actor=p
	footprints.append(p)
	while footprints.size()>1 and (actor.distance_to(companion)>1.05 or footprints.size()>96): companion=footprints.pop_front()
	return true

func update_pose(moving: bool) -> void:
	place(kael,actor)
	place(partner,companion)
	kael.moving=moving
	if equipped_art:
		var distance:=companion.distance_to(companion_last) if companion_last.is_finite() else 0.
		Follow.animate(partner,get_physics_process_delta_time(),distance,2.0)
		Follow.orient(partner,kael.facing)
		companion_last=companion
	elif not campaign_controls:
		partner.texture=sheets.walk if moving else sheets.idle
		partner.hframes=6 if moving else 4
		partner.frame=int(time*(9 if moving else 4))%partner.hframes
		partner.offset.y=-partner.texture.get_height()*.22
	outskirts.visible=not overview and not plain
	if overview:
		var size_px:=get_viewport_rect().size
		var total:=float(plan.w)+float(plan.h)
		cam.zoom=Vector2.ONE*minf(size_px.x/(total*24+100),size_px.y/(total*12+150))
		cam.position=Vector2((plan.w-plan.h)*12,total*6-20)
	else:
		cam.zoom=Vector2.ONE*EXPLORATION_ZOOM
		cam.position=(project(actor)+CAMERA_HEADROOM+camera_lead).round()
	update_field_label()
	environment_tick()

func nearby() -> Dictionary:
	var best: Dictionary={}
	var radius:=2.35
	for mark: Dictionary in plan.landmarks:
		var distance:=actor.distance_to(Vector2(mark.u,mark.v))
		if distance<radius:
			radius=distance
			best=mark
	return best

func update_field_label() -> void:
	var mark:=nearby()
	var prompt: String=field_prompt.call() if field_prompt.is_valid() and not plain else ""
	if overview:
		field_label.text=sector_name+"   ·   M  voltar"
	elif not prompt.is_empty():
		field_label.text=prompt
	elif not prompt.is_empty():
		field_label.text=prompt
	elif not resident.is_empty() and actor.distance_to(resident_uv)<1.9:
		if conversation_until>time:
			field_label.text=str(resident[1])+"\n"+str(resident[2]).replace(". ",".\n")
		else:
			field_label.text=str(resident[1])+"   ·   E  conversar"
	elif mark.is_empty():
		field_label.text=""
		for gate: Dictionary in exits:
			if actor.distance_to(Vector2(gate.x,gate.y))<3.5:
				field_label.text="Estrada para "+str(gate.get("label",gate.to))
				break
	elif mark.name==last_mark and time<note_until:
		field_label.text=mark.name+"\n"+mark.note
	else:
		field_label.text=mark.name+"   ·   E  observar"

func _physics_process(delta: float) -> void:
	time+=delta
	var dir:=Controls.direction() if campaign_controls else Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	var running:=Input.is_action_pressed("campaign_run") if campaign_controls else Input.is_key_pressed(KEY_SHIFT)
	var motion:=Vector2(dir.x+dir.y*2,dir.y*2-dir.x).normalized()*dir.length()*delta*(6.0 if running else 3.6)
	var previous:=actor
	if dir!=Vector2.ZERO and not overview:
		step_to(actor+Vector2(motion.x,0))
		step_to(actor+Vector2(0,motion.y))
		kael.face_motion(dir)
		if not equipped_art:partner.flip_h=dir.x<0
	var travelled:=project(actor)-project(previous)
	var ahead:=travelled.normalized()*CAMERA_LOOK_AHEAD
	camera_lead=camera_lead.lerp(ahead,1.-exp(-delta*CAMERA_RESPONSE))
	update_pose(previous!=actor)

func blockout(value: bool) -> void:
	plain=value
	for surface in water: surface.queue_redraw()
	for t in tiles:t.texture=volumes if value else atlas
	for prop in props:prop.visible=not value

func _unhandled_key_input(event: InputEvent) -> void:
	if campaign_controls and Controls.pressed(event,"interact"):
		get_viewport().set_input_as_handled()
		interact()
		return
	if campaign_controls or not event is InputEventKey or not event.pressed or event.echo:return
	match event.keycode:
		KEY_B:blockout(not plain)
		KEY_M:
			overview=not overview
			update_pose(false)
		KEY_E:interact()

func interact() -> void:
	if not overview and not plain and field_interact.is_valid() and field_interact.call():
		update_field_label()
		return
	if not resident.is_empty() and actor.distance_to(resident_uv)<1.9:
		conversation_until=0. if conversation_until>time else time+10.
		update_field_label()
		return
	var mark:=nearby()
	if not mark.is_empty():
		last_mark=mark.name
		note_until=time+6.
		update_field_label()
