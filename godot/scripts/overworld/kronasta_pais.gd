extends Node2D

signal return_requested
signal pause_requested

const Controls := preload("res://scripts/campaign/controls.gd")
const SoulGate := preload("res://scripts/overworld/soul_gate.gd")
const Preferences := preload("res://scripts/campaign/preferences.gd")
const COLOR_SHADER := preload("res://shaders/soul_realm_color.gdshader")
const DAYLIGHT := {
	"bacia":Vector3(1.,.64,-.48),
	"campina":Vector3(1.1,.68,-.65),
	"serra":Vector3(-.58,.27,.95),
	"ferro":Vector3(.98,.26,-.66),
	"veredas":Vector3(.15,.83,.30),
	"matriz":Vector3(.48,.50,.22),
	"costa":Vector3(1.08,.76,-.45),
}
const RETURN_GATE := Vector2(7.5,10.7)
const REALM_KEEPERS := {
	"campina-a":"Fagulha", "campina-b":"Colmura", "campina-c":"Feirito",
	"serra-a":"Pinhalvo", "serra-b":"Nevina", "serra-c":"Clarigelo",
	"ferro-a":"Ferrun", "ferro-b":"Brasun", "ferro-c":"Vaguilho",
	"veredas-a":"Junquin", "veredas-b":"Remal", "veredas-c":"Uruburi",
	"matriz-a":"Tramito", "matriz-b":"Horálio", "matriz-c":"Cartavento",
	"costa-a":"Velume", "costa-b":"Marelo", "costa-c":"Barlavim",
}

const Habitat := preload("res://scripts/overworld/kronasta_habitat.gd")
const Journal := preload("res://scripts/overworld/kronasta_caderno.gd")
const Sector := preload("res://scripts/overworld/bacia_ponte_2d.gd")
const DIR := "res://assets/overworld/kronasta-pais/"
const INWARD := {"norte":Vector2.DOWN,"sul":Vector2.UP,"leste":Vector2.LEFT,"oeste":Vector2.RIGHT}
var country: Dictionary
var borders: Dictionary
var boxes: Dictionary
var current: Sector
var hud := CanvasLayer.new()
var location_label := Label.new()
var chart := ColorRect.new()
var paper := TextureRect.new()
var pin := Control.new()
var visited := {}
var note := Label.new()
var travel_note := ""
var journal := Journal.new()
var habitat: Habitat
var field_data: Dictionary
var mission_note := ""
var mission_note_until := 0.
var last_mission := ""
var station_icon: Polygon2D
var campaign_mode := false
var partner_model := ""
var campaign_state: Dictionary
var persist: Callable
var paused := false
var return_gate: Node2D
var world_style := "pixel"
var scanlines := false
var color_layer := CanvasLayer.new()
var color_material := ShaderMaterial.new()

func _ready() -> void:
	country=JSON.parse_string(FileAccess.get_file_as_string(DIR+"pais.json"))
	borders=JSON.parse_string(FileAccess.get_file_as_string(DIR+"fronteiras.json"))
	boxes=JSON.parse_string(FileAccess.get_file_as_string(DIR+"carta.json"))
	add_color_filter()
	add_child(hud)
	hud.layer=4
	hud.add_child(location_label)
	location_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	location_label.offset_left=16
	location_label.offset_top=-38
	location_label.add_theme_constant_override("outline_size",6)
	hud.add_child(chart)
	chart.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	chart.color=Color("#12232c")
	chart.add_child(paper)
	paper.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	paper.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	paper.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	paper.offset_bottom=-34
	paper.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	chart.add_child(pin)
	pin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pin.mouse_filter=Control.MOUSE_FILTER_IGNORE
	pin.draw.connect(draw_position)
	chart.add_child(note)
	note.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	note.offset_top=-34
	note.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	chart.hide()
	field_data=JSON.parse_string(FileAccess.get_file_as_string(DIR+"vida.json"))
	for key: String in country.residents:
		var resident: Array=country.residents[key]
		var mission: Dictionary=field_data.missions[key]
		if campaign_mode:
			mission.brief=str(mission.brief).replace(resident[1],REALM_KEEPERS[key])
			resident[1]=REALM_KEEPERS[key]
		mission.resident=resident[1]
	hud.add_child(journal)
	journal.build(field_data.missions,country.sectors,visited)
	journal.visibility_changed.connect(sync_controls)
	journal.entries.item_selected.connect(track_request)
	if campaign_mode:
		for id: String in campaign_state.visited:visited[id]=true
		journal.progress=campaign_state.progress.duplicate()
		last_mission=campaign_state.tracked
		var point: Array=campaign_state.position
		enter(campaign_state.sector,"",Vector2(point[0],point[1]))
	else:
		enter("bacia")
	paper.texture=current.tex(DIR+("atlas-soulmonsters.png" if campaign_mode else "atlas-nacional.png"))
	if campaign_mode and current.sector_id=="bacia" and journal.stage("bacia")==-1:
		mission_note="O terminal da estação tem um pedido de campo. O ressonador ao lado leva de volta ao laboratório."
		mission_note_until=current.time+8.
		current.update_field_label()

func add_color_filter() -> void:
	color_layer.layer=1
	add_child(color_layer)
	var surface:=ColorRect.new()
	color_layer.add_child(surface)
	surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	surface.mouse_filter=Control.MOUSE_FILTER_IGNORE
	color_material.shader=COLOR_SHADER
	surface.material=color_material
	update_color_filter()

func update_color_filter() -> void:
	color_material.set_shader_parameter("style",Preferences.WORLD_STYLES.find(world_style))
	color_material.set_shader_parameter("scanlines",scanlines)

func enter(id: String, previous := "", resume := Vector2.INF) -> void:
	var spec: Dictionary=country.sectors[id]
	color_material.set_shader_parameter("daylight",DAYLIGHT[spec.province])
	if current:
		remove_child(current)
		current.queue_free()
	current=Sector.new()
	current.horizon_strips=borders[id]
	current.sector_id=id
	current.sector_name=spec.name
	current.country_pieces=country.pieces
	current.resident=country.residents.get(id,[])
	current.campaign_controls=campaign_mode
	current.partner_model=partner_model
	if campaign_mode and not current.resident.is_empty():
		current.resident_species=field_data.habitat[spec.province][1]
	for gate: Dictionary in spec.exits:
		var sign:=gate.duplicate()
		sign.label=country.sectors[gate.to].name
		current.exits.append(sign)
		if gate.to==previous:
			var inside: Vector2=INWARD[gate.side]
			current.actor=Vector2(gate.x,gate.y)+inside*1.1
			current.companion=current.actor-inside*.8
	current.departed.connect(travel.bind(id),CONNECT_DEFERRED)
	visited[id]=true
	add_child(current)
	return_gate=null
	if resume.is_finite():
		if current.can_stand(resume):
			current.actor=resume
		elif id!="bacia":
			var center: Dictionary=current.plan.landmarks[0]
			current.actor=Vector2(center.u+.5,center.v+.5)
		var trailing:=current.actor+Vector2(-.65,.2)
		current.companion=trailing if current.can_stand(trailing) else current.actor
	if campaign_mode and id=="bacia":
		return_gate=SoulGate.new()
		current.add_child(return_gate)
		current.place(return_gate,RETURN_GATE)
		current.props.append(return_gate)
	current.cam.make_current()
	mission_note_until=0.
	var station: Sprite2D=current.props.back() if not current.resident.is_empty() else null
	habitat=Habitat.new()
	habitat.build(current,field_data.habitat[spec.province],field_data.missions)
	if station==null:station=habitat.station_sprite
	station_icon=Polygon2D.new()
	station_icon.polygon=PackedVector2Array([Vector2(0,-5),Vector2(4,0),Vector2(0,5),Vector2(-4,0)])
	station_icon.color=Color("#a9ede3")
	station_icon.z_index=3
	station_icon.position.y=station.get_rect().position.y-8
	if not current.resident_species.is_empty():
		var bounds:=current.prop_bounds(station)
		station_icon.position.y=(bounds.position.y-station.position.y-7.0)/station.scale.y
		station_icon.scale=Vector2.ONE/station.scale
	station.add_child(station_icon)
	current.field_prompt=field_prompt
	current.field_interact=field_interact
	update_markers()
	current.update_pose(false)
	sync_controls()
	var province: String=country.provinces[spec.province][0]
	var title: String=spec.name if province==spec.name else province+"  /  "+spec.name
	location_label.text=("Mundo dos Soulmonsters   ·   " if campaign_mode else "")+title+"     ·     Tab  Atlas   ·   J  Caderno"
	travel_note=title+"     ·     "+str(visited.size())+" / "+str(country.sectors.size())+" setores visitados     ·     Tab  Voltar"

func travel(destination: String, origin: String) -> void:
	if current.sector_id!=origin:return
	var previous_position:=current.actor
	var already_visited:=visited.has(destination)
	enter(destination,origin)
	if not persist_progress():
		if not already_visited:visited.erase(destination)
		enter(origin,"",previous_position)
		announce_save_error()

func state() -> Dictionary:
	return {"sector":current.sector_id,"position":[current.actor.x,current.actor.y],
		"progress":journal.progress.duplicate(),"visited":visited.keys(),"tracked":last_mission}

func persist_progress() -> bool:
	return not persist.is_valid() or persist.call(state())

func announce_save_error() -> void:
	mission_note="Não foi possível gravar. O progresso anterior foi preservado."
	mission_note_until=current.time+6.

func set_paused(value: bool) -> void:
	paused=value
	sync_controls()

func draw_position() -> void:
	if not current or not paper.texture: return
	var r: Array=boxes[current.sector_id]
	var uv:=current.actor/Vector2(current.plan.w,current.plan.h)
	var atlas_size:=paper.texture.get_size()
	var fit:=minf(paper.size.x/atlas_size.x,paper.size.y/atlas_size.y)
	var pos:=paper.position+(paper.size-atlas_size*fit)*.5+(Vector2(r[0],r[1])+uv*Vector2(r[2],r[3]))*fit
	var target:=journal.destination(last_mission) if not last_mission.is_empty() else ""
	if not target.is_empty() and target!=current.sector_id:
		var dest: Array=boxes[target]
		var goal:=paper.position+(paper.size-atlas_size*fit)*.5+(Vector2(dest[0],dest[1])+Vector2(dest[2],dest[3])*.5)*fit
		var diamond:=PackedVector2Array([goal+Vector2.UP*9,goal+Vector2.RIGHT*9,goal+Vector2.DOWN*9,goal+Vector2.LEFT*9])
		pin.draw_colored_polygon(diamond,Color("#ffdd86"))
	pin.draw_circle(pos,7,Color("#25323f"))
	pin.draw_circle(pos,5,Color("#fff7df"))
	pin.draw_circle(pos,3,Color("#e4573d"))

func show_atlas(value: bool) -> void:
	chart.visible=value
	if value:
		note.text=travel_note
		if not last_mission.is_empty() and not journal.destination(last_mission).is_empty():
			note.text=journal.objectives(last_mission)+"     ·     Tab  Voltar"
	sync_controls()
	pin.queue_redraw()

func _input(event: InputEvent) -> void:
	if paused:return
	if campaign_mode and Controls.pressed(event,"map"):
		journal.hide()
		show_atlas(not chart.visible)
		get_viewport().set_input_as_handled()
		return
	if campaign_mode and event is InputEventJoypadButton and event.pressed:
		if event.button_index==JOY_BUTTON_LEFT_SHOULDER:
			toggle_journal()
			get_viewport().set_input_as_handled()
			return
		if Controls.cancel(event) and (journal.visible or chart.visible):
			journal.hide()
			show_atlas(false)
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_J or (journal.visible and event.keycode==KEY_ESCAPE):
			toggle_journal()
			get_viewport().set_input_as_handled()
		elif event.keycode==KEY_TAB or (chart.visible and event.keycode==KEY_ESCAPE):
			journal.hide()
			show_atlas(not chart.visible)
			get_viewport().set_input_as_handled()

func toggle_journal() -> void:
	if journal.visible:
		journal.hide()
	else:
		show_atlas(false)
		journal.show()
		journal.refresh(last_mission if not last_mission.is_empty() else current.sector_id)

func _unhandled_input(event: InputEvent) -> void:
	if campaign_mode and not paused and Controls.cancel(event):
		get_viewport().set_input_as_handled()
		pause_requested.emit()

func _process(_delta: float) -> void:
	if current:
		color_layer.visible=(world_style!="original" or scanlines) and not current.plain and not chart.visible and not journal.visible
		if color_layer.visible and world_style=="manga":
			var size_px:=get_viewport_rect().size
			var offset: Vector2=current.cam.position*current.cam.zoom-size_px*.5
			color_material.set_shader_parameter("print_origin",offset.round())
	if is_instance_valid(return_gate):
		return_gate.modulate.a=.45 if current.actor.distance_to(RETURN_GATE)<.72 else 1.
	if not paused and habitat and not chart.visible and not journal.visible:
		habitat.tick(current.time)

func track_request(index: int) -> void:
	var key: String=journal.visible_ids[index]
	if not journal.destination(key).is_empty():last_mission=key

func sync_controls() -> void:
	if not current:return
	var exploring:=not paused and not chart.visible and not journal.visible
	current.set_physics_process(exploring)
	current.set_process_unhandled_key_input(exploring)

func update_markers() -> void:
	for mark in habitat.markers:
		mark.icon.visible=journal.stage(mark.mission)==mark.index
	var stage:=journal.stage(current.sector_id)
	station_icon.visible=stage==-1 or stage==field_data.missions[current.sector_id].steps.size()

func nearby_target() -> Dictionary:
	var closest: Dictionary={}
	var distance:=Habitat.FIELD_RADIUS
	for mark in habitat.markers:
		if journal.stage(mark.mission)!=mark.index:continue
		var d:=current.actor.distance_to(habitat.target_position(mark))
		if d<distance:
			closest=mark
			distance=d
	return closest

func interact_label() -> String:
	return Controls.prompt("interact") if campaign_mode else "E"

func near_gate() -> bool:
	return campaign_mode and current.sector_id=="bacia" and current.actor.distance_to(RETURN_GATE)<1.13

func field_prompt() -> String:
	if near_gate():
		return "%s   ·   Voltar ao laboratório" % Controls.prompt("interact")
	var target:=nearby_target()
	if not target.is_empty():
		return "%s   ·   %s  %s" % [target.name,interact_label(),{"flora":"Registrar","fauna":"Observar","sinal":"Conferir"}[target.kind]]
	if current.time<mission_note_until:return mission_note
	if current.actor.distance_to(habitat.station)>Habitat.GIVER_RADIUS:return ""
	var key: String=current.sector_id
	var stage:=journal.stage(key)
	var mission: Dictionary=field_data.missions[key]
	if stage==-1:return "%s   ·   %s  Novo pedido" % [journal.giver(key),interact_label()]
	if stage==mission.steps.size():return "%s   ·   %s  Entregar registro" % [journal.giver(key),interact_label()]
	if stage>=0 and not journal.complete(key):return "%s   ·   %s  Relembrar pedido" % [journal.giver(key),interact_label()]
	return ""

func field_interact() -> bool:
	if near_gate():
		return_requested.emit()
		return true
	var previous_progress:=journal.progress.duplicate()
	var previous_tracking:=last_mission
	var target:=nearby_target()
	var key: String=current.sector_id
	if not target.is_empty():
		key=target.mission
		if not journal.record(key,target.index):return false
		announce(str(target.name)+" registrado.\n"+journal.objectives(key),key)
	elif current.actor.distance_to(habitat.station)>Habitat.GIVER_RADIUS:
		return false
	elif journal.accept(key):
		announce(str(field_data.missions[key].title)+"\n"+str(field_data.missions[key].brief)+"\n"+journal.objectives(key),key,13.)
	elif journal.deliver(key):
		announce("Registro acrescentado ao caderno\n"+str(field_data.missions[key].reward),key)
	elif not journal.complete(key):
		announce(str(field_data.missions[key].title)+"\n"+journal.objectives(key),key)
	else:
		return false
	if journal.progress!=previous_progress and not persist_progress():
		journal.progress=previous_progress
		last_mission=previous_tracking
		announce_save_error()
	update_markers()
	return true

func announce(message: String,key: String,duration := 7.) -> void:
	last_mission=key
	mission_note=message+"   ·   J  Caderno"
	mission_note_until=current.time+duration
