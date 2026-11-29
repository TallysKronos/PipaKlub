extends Control
const GuardianWeather = preload("res://scripts/overworld/guardian_weather.gd")
const Tokens = preload("res://scripts/campaign/ui_tokens.gd")
const Controls = preload("res://scripts/campaign/controls.gd")
const Layout = preload("res://scripts/campaign/hud_layout.gd")
signal save_requested(state: Dictionary)
signal finish_requested
signal leave_requested
const Model = preload("res://scripts/campaign/encounter_model.gd")
const Ink = preload("res://scripts/campaign/battle_ink.gd")
const Field=preload("res://scripts/campaign/battle_field.gd")
const CornerHud=preload("res://scripts/campaign/battle_corner_hud.gd")
const BattleSkin = preload("res://scripts/campaign/battle_hud_skin.gd")
const AttackCues = preload("res://scripts/campaign/battle_attack_cues.gd")
var flee_hold:=0.0
var flee_pointer:=false
var flee_release:=true
var flee_button:Button
var launch_age:=0.0
var round_wipe_number:=0
var selected_action := "cut"
var round_caption: Control
var boss_intro:Control
var signature_banner:Control
const ACTION_COPY := {"cut": "Cortar a linha do oponente em um cruzamento.", "skill": "Usar a habilidade do seu parceiro.", "dodge": "Esquivar e abrir uma oportunidade de contra-ataque.", "line": "Preparar um puxão para disputar a linha.", "guard": "Proteger-se no momento do impacto.", "signature": "Pulo do Elo · Marque o alvo e acerte a área."}
const Hud = preload("res://scripts/campaign/hud.gd")
var pointer_held: Dictionary = {}
var pointer_tapped: Dictionary = {}
var require_action_release := false
var model: RefCounted
var content: Dictionary
var rai_ally:Texture2D
var textures: Array[Texture2D] = []
var art_ids: Array[String] = []
var foreground: Texture2D = preload("res://assets/campaign/battle-ink/foreground-veredas-v1.png")
var background: Texture2D
var banner: Texture2D
var paused := false
var blocked := false
var clock := 0.0
var sprite_clock:=0.0
var sprite_states:Dictionary={}
var sprite_hurt_until:Dictionary={}
var save_clock := 0.0
var controls: Label
var resume_button: Button
var finish_button: Button
var guardian_frame: Texture2D
var panel_styles: Array[StyleBox] = []
var actions: BoxContainer
var battle_pause: Control
var move_cards: Array[Dictionary] = []
var command_row: HBoxContainer
var status_row: HBoxContainer
var bottom_panel: PanelContainer
var footer_contents: VBoxContainer
const ImpactEffects = preload("res://scripts/campaign/hud_impacts.gd")
const RewardPreview = preload("res://scripts/campaign/hud_rewards.gd")
const SkySignals = preload("res://scripts/campaign/battle_signals.gd")
var live_age := 0.0
var impacts := ImpactEffects.new()
var reward_player: Dictionary = {}
var reward_encounter: Dictionary = {}
var reward_card: PanelContainer
var reduced_motion := false
var result_age := 0.0
var result_summary: Dictionary = {}
var result_wipe_started := false
var result_header:Control
var practice_tip: PanelContainer
var practice_hint: Label

func is_practice() -> bool:
	return reward_encounter.get("kind") == "practice"

func configure(data: Dictionary, state: Dictionary) -> void:
	content = data
	model = Model.new()
	model.restore(state)
	var assets := {"rabbito": "rabbito", "basica": "basic-carcara", "mata": "basic-mata-verde", "azulao": "basic-azulao", "raio": "basic-raio-de-sol", "doberman-c": "doberman-c", "retalho-original":"retalho-original", "rai":"rai", "lacertubo": "lacertubo"}
	art_ids.assign([assets.get(model.model_id, preload("res://scripts/campaign/evolution.gd").art(model.model_id)), model.enemy_model_id if model.enemy_model_id.begins_with("rascunho-") or model.enemy_model_id in ["rabiolava","platyx-draft","retalho-original","pipa-dragao-desatada","mormaco-possuido","tufanocorte","eremor"] else assets.get(model.enemy_model_id, model.enemy_model_id if content.combat.has(model.enemy_model_id) else "lacertubo")])
	# Presentation-only alias preserves the saved encounter and existing Raio mechanics.
	if model.enemy_model_id=="raio" and model.q.get("name","")=="Trovareta":art_ids[1]="trovareta"
	if model.q.has("mormacoForm"):
		if model.q.get("tylerAlly",false):rai_ally=load("res://assets/campaign/tyler-clareira-v1/rai.png")
		if model.q.mormacoForm!="possessed":art_ids[1]="mormaco-normal"
	if is_practice(): art_ids[1] = "nozinho"
	for index in art_ids.size():
		var path: String = "res://assets/campaign/" + _combat_art(index).image
		textures.append(preload("res://scripts/pixelgen_sprites.gd").load_texture(path) if GuardianWeather.REGION.has(art_ids[index]) else load(path))
	background = preload("res://scripts/pixelgen_sprites.gd").load_texture("res://assets/campaign/guardioes-nordicos-v1/%s-arena.webp" % model.enemy_model_id) if GuardianWeather.REGION.has(model.enemy_model_id) else load(arena_path(reward_encounter))
	guardian_frame = load("res://assets/campaign/guardian-frame.png")
	panel_styles.assign([_panel("dark"), _panel("danger")])

const DISTRICT_ARENAS := {
	"industrial": "res://assets/campaign/vila-operaria-arena-wide-v1.png",
	"aracati": "res://assets/campaign/aracati-arena-wide-v1.png",
	"bosque": "res://assets/campaign/bosque-arena-wide-v1.png",
	"pantano": "res://assets/campaign/pantano-arena-wide-v1.png",
	"bambuzal": "res://assets/campaign/bambuzal-arena-wide-v1.png",
	"beira-canal": "res://assets/campaign/beira-canal-arena-wide-v1.png",
	"feira": "res://assets/campaign/feira-arena-wide-v1.png",
	"cais": "res://assets/campaign/cais-arena-wide-v1.png",
	"lajes": "res://assets/campaign/lajes-arena-wide-v1.png",
	"centro": "res://assets/campaign/centro-arena-wide-v1.png",
	"porto": "res://assets/campaign/porto-arena-wide-v1.png",
	"mirante": "res://assets/campaign/mirante-arena-wide-v1.png",
}

static func district_arena_path(area_id: String) -> String:
	var separator := area_id.rfind("-")
	return DISTRICT_ARENAS.get(area_id.left(separator), "") if separator >= 0 else ""

static func arena_path(encounter: Dictionary) -> String:
	if encounter.get("kind") == "practice": return "res://assets/campaign/rooftop-arena-wide-v2.png"
	var scene: String = encounter.get("scene", "")
	if scene.begins_with("kronasta-coracao-"): return "res://assets/campaign/elo-arena.png"
	if scene == "kronasta-industrial-d" or encounter.get("kind") == "warehouse-story": return "res://assets/campaign/galpao-arena-wide-v2.png"
	var district_arena := district_arena_path(scene.trim_prefix("kronasta-"))
	if not district_arena.is_empty(): return district_arena
	if scene == "kronasta-estadio-a": return "res://assets/campaign/estadio-arena-wide-v1.png"

	if scene.begins_with("kronasta-montanha-") or scene.begins_with("serra-gelada-") or encounter.get("kind") == "tufanocorte-story": return "res://assets/campaign/serra-arena-wide-v1.png"
	return "res://assets/campaign/veredas-arena-wide-v2.png"

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	impacts.reduced_motion = reduced_motion
	impacts.pilot = model.has_method("uses_soulflight_pilot") and model.uses_soulflight_pilot()
	model.damage_applied.connect(impacts.add)
	model.damage_applied.connect(func(event:Dictionary):sprite_hurt_until[0 if event.get("player",false) else 1]=sprite_clock+(.24 if impacts.pilot else .7))
	model.combat_feedback.connect(impacts.add)
	signature_banner=load("res://scripts/campaign/signature_banner.gd").new()
	signature_banner.reduced_motion=reduced_motion
	add_child(signature_banner)
	model.signature_started.connect(signature_banner.announce)
	if model.q.get("boss",false):
		boss_intro=load("res://scripts/campaign/boss_presentation.gd").new()
		boss_intro.face=Ink.portrait(textures[1],art_ids[1])
		boss_intro.title=str(model.q.get("name",boss_intro.title))
		if model.q.has("name"):boss_intro.subtitle=""
		if model.enemy_model_id=="mormaco-possuido":boss_intro.title="Mormaço";boss_intro.subtitle="O primeiro Vento"
		if GuardianWeather.REGION.has(model.enemy_model_id):
			boss_intro.encounter_art = preload("res://scripts/pixelgen_sprites.gd").load_texture("res://assets/campaign/guardioes-nordicos-v1/%s-encontro.webp" % model.enemy_model_id)
			boss_intro.subtitle = GuardianWeather.REGION[model.enemy_model_id][0]
		boss_intro.guardian = model.enemy_model_id
		boss_intro.reduced_motion=reduced_motion
		boss_intro.remaining=model.intro
		boss_intro.visible=model.intro>0 and model.outcome.is_empty()
		add_child(boss_intro)
	var bottom := VBoxContainer.new()
	footer_contents=bottom
	bottom.add_theme_constant_override("separation", 6)
	bottom_panel = PanelContainer.new()
	bottom_panel.anchor_top = .70 if size.x >= 1100 else .63
	bottom_panel.anchor_right = 1
	bottom_panel.anchor_bottom = 1
	bottom_panel.offset_left = 24
	bottom_panel.offset_right = -24
	bottom_panel.offset_bottom = -12
	bottom_panel.theme_type_variation = "RecorteEmptyPanel"
	add_child(bottom_panel)
	var scroll := ScrollContainer.new()
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	bottom_panel.add_child(scroll)
	bottom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(bottom)
	command_row = HBoxContainer.new()
	command_row.alignment = BoxContainer.ALIGNMENT_END
	command_row.add_theme_constant_override("separation", 8)
	resized.connect(_layout_actions)
	bottom.add_child(command_row)
	var entries := [["Espaço", "Cortar", "attack", "attackCooldown", 12], ["Q", "Habilidade", "energy", "skillCooldown", 25], ["Shift", "Esquiva", "dodge", "dodgeCooldown", 18], ["R", "Puxão", "puxao", "lineCooldown", 28], ["G", "Guarda", "line", "guardCooldown", 0]]
	if model.has_method("uses_soulflight_pilot") and model.uses_soulflight_pilot():
		entries[1][1] = "Giro de Vento"
		entries[2][1] = "Impulso"
		entries[3] = ["R", "Rebicar", "puxao", "lineCooldown", 12]
	if not preload("res://scripts/campaign/evolution.gd").signature(model.model_id).is_empty(): entries.append(["F", "Especial", "team", "signatureCooldown", 40])
	for entry in entries:
		var command := VBoxContainer.new()
		command.add_theme_constant_override("separation", 2)
		command.size_flags_horizontal = Control.SIZE_SHRINK_END
		command_row.add_child(command)
		var art = load("res://scripts/campaign/hud_action.gd").new()
		art.icon_id = entry[2]
		art.title = entry[1]
		art.cost = entry[4]
		command.add_child(art)
		var action_id: String = {"attackCooldown": "cut", "skillCooldown": "skill", "dodgeCooldown": "dodge", "lineCooldown": "line", "guardCooldown": "guard", "signatureCooldown": "signature"}[entry[3]]
		art.action_id = action_id
		art.mouse_entered.connect(func(): selected_action = action_id)
		art.focus_entered.connect(func(): selected_action = action_id)
		art.tooltip_text = "" # Combat tips belong to pause/lesson, not hover popups.
		art.held_changed.connect(func(held: bool):
			if paused or blocked: return
			pointer_held[action_id] = held
			if held: pointer_tapped[action_id] = true)
		var label := Label.new()
		label.add_theme_font_size_override("font_size", 18)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.hide()
		command.add_child(label)
		move_cards.append({"label": label, "tile": art, "key": entry[0], "name": entry[1], "cooldown": entry[3], "cost": entry[4], "node": command})
	controls = Label.new()
	controls.add_theme_font_size_override("font_size", 18)
	controls.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_row = HBoxContainer.new()
	bottom.add_child(status_row)
	controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var description_panel := PanelContainer.new()
	description_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	description_panel.add_theme_stylebox_override("panel",BattleSkin.style())
	status_row.add_child(description_panel)
	description_panel.add_child(controls)
	resume_button = Button.new()
	resume_button.text = "Pausar"
	resume_button.pressed.connect(func():
		if blocked:
			save_requested.emit(model.snapshot())
			if blocked: return
		paused = not paused
		if paused:require_action_release=true
		pointer_held.clear()
		pointer_tapped.clear()
		if not paused: resume_button.release_focus()
		resume_button.text = "Retomar" if paused else "Pausar")
	resume_button.theme_type_variation = "RecorteSecondaryButton"
	resume_button.custom_minimum_size.x = 150
	_skin_battle_button(resume_button)
	add_child(resume_button)
	flee_button=Button.new()
	Hud.navigation_button(flee_button,true)
	_skin_battle_button(flee_button)
	flee_button.add_theme_font_size_override("font_size",14)
	flee_button.button_down.connect(func():flee_pointer=true)
	flee_button.button_up.connect(func():flee_pointer=false)
	add_child(flee_button)
	resume_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	resume_button.offset_left = 20
	resume_button.offset_top = -58
	resume_button.offset_right = 150
	resume_button.offset_bottom = -18
	resume_button.custom_minimum_size.y = 40
	finish_button = Button.new()
	finish_button.text = "Continuar"
	Hud.navigation_button(finish_button,false,"back")
	finish_button.icon=Controls.glyph("accept")
	Controls.events.changed.connect(func():finish_button.icon=Controls.glyph("accept"))
	_skin_battle_button(finish_button,true)
	finish_button.visible = false
	finish_button.pressed.connect(func(): finish_requested.emit())
	bottom.add_child(finish_button)
	var row := VBoxContainer.new()
	actions = row
	bottom.add_child(row)
	var options := [["Voltar ao menu" if is_practice() else "Salvar e voltar ao menu", "menu"]]
	if not is_practice(): options.append(["Fugir sem recompensa", "flee"])
	for option in options:
		var button := Button.new()
		button.text = option[0]
		Hud.navigation_button(button,true,"save" if option[1]=="menu" else "back")
		_skin_battle_button(button)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var id: String = option[1]
		button.pressed.connect(func():
			paused = true
			if id == "flee" and model.outcome.is_empty(): model.outcome = "fled"
			save_requested.emit(model.snapshot())
			if not blocked:
				if id == "menu": leave_requested.emit()
				else: finish_requested.emit())
		row.add_child(button)
	battle_pause = load("res://scripts/campaign/battle_pause_screen.gd").new()
	battle_pause.pilot = impacts.pilot
	add_child(battle_pause)
	battle_pause.hide()
	actions.reparent(battle_pause.button_slot,false)
	for button: Button in actions.get_children():
		button.custom_minimum_size.y = 50
		button.add_theme_font_size_override("font_size",22)
	if is_practice():
		practice_tip = PanelContainer.new()
		practice_tip.add_theme_stylebox_override("panel",BattleSkin.style(BattleSkin.CYAN))
		practice_tip.mouse_filter = MOUSE_FILTER_IGNORE
		var copy := VBoxContainer.new()
		copy.mouse_filter = MOUSE_FILTER_IGNORE
		practice_tip.add_child(copy)
		var speaker := Label.new()
		speaker.text = "SR. ASSIS"
		speaker.theme_type_variation = "RecorteAccentText"
		speaker.add_theme_color_override("font_color",BattleSkin.CYAN)
		copy.add_child(speaker)
		practice_hint = Label.new()
		practice_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		practice_hint.add_theme_font_size_override("font_size", 17)
		copy.add_child(practice_hint)
		add_child(practice_tip)
	_layout_actions()
	footer_contents.minimum_size_changed.connect(_layout_actions.call_deferred)

func _skin_battle_button(button: Button, primary: bool = false) -> void:
	button.set_meta("recorte_decorated",true)
	var normal := BattleSkin.FACET if primary else BattleSkin.PANEL
	button.add_theme_stylebox_override("normal",BattleSkin.style(BattleSkin.CYAN if primary else BattleSkin.EDGE,normal))
	button.add_theme_stylebox_override("hover",BattleSkin.style(BattleSkin.CYAN,BattleSkin.FACET))
	button.add_theme_stylebox_override("pressed",BattleSkin.style(BattleSkin.WHITE,BattleSkin.PANEL))
	button.add_theme_stylebox_override("disabled",BattleSkin.style(BattleSkin.EDGE,BattleSkin.INK))
	var focus := BattleSkin.style(BattleSkin.WHITE,Color.TRANSPARENT)
	focus.draw_center = false
	button.add_theme_stylebox_override("focus",focus)
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		button.add_theme_color_override(state,BattleSkin.WHITE)

## Pause sits under the pilot plate, on the safe column; on a controller the + / Menu
## button does the same, and the glyph shows which.
func _place_resume() -> void:
	resume_button.custom_minimum_size = Vector2(150,40)
	var pilot:Rect2=CornerHud.regions(size).pilot
	resume_button.offset_left=pilot.position.x
	resume_button.offset_right=pilot.position.x+150
	resume_button.offset_top=-size.y+pilot.end.y+Layout.space("s")
	resume_button.offset_bottom=resume_button.offset_top+40
	resume_button.icon=Controls.glyph("pause")
	resume_button.expand_icon=true
	resume_button.add_theme_constant_override("icon_max_width",26)
	resume_button.add_theme_font_size_override("font_size",Layout.type("small"))

func _layout_actions() -> void:
	if not is_instance_valid(bottom_panel): return
	var fighting: bool = model.outcome.is_empty() and not paused and not blocked
	if is_instance_valid(resume_button):
		var showing_pause: bool = (paused or blocked) and model.outcome.is_empty()
		battle_pause.visible = showing_pause
		bottom_panel.visible = not showing_pause
		if showing_pause:
			battle_pause.context.text = "TREINO COM SR. ASSIS" if is_practice() else "BATALHA EM ANDAMENTO"
			battle_pause.notice.text = "Não foi possível salvar. Tente novamente para continuar." if blocked else "O duelo continua de onde você parou."
		var target:Node=battle_pause.button_slot if showing_pause else self
		if resume_button.get_parent()!=target:
			var focused:=resume_button.has_focus()
			resume_button.reparent(target,false)
			resume_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT if showing_pause else Control.PRESET_BOTTOM_LEFT)
			if showing_pause:
				battle_pause.button_slot.move_child(resume_button,0)
				resume_button.custom_minimum_size = Vector2(0,58)
				resume_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				resume_button.add_theme_font_size_override("font_size",25)
				Hud.focus_later(resume_button)
			if target==self:_place_resume()
			if focused and get_parent().get("pause_overlay")==null:Hud.focus_later(resume_button)
	bottom_panel.anchor_top = 1
	if resume_button.get_parent()==self:_place_resume()
	var result:bool=not model.outcome.is_empty()
	if is_instance_valid(flee_button):
		flee_button.visible=not is_practice() and not result and model.get("actors")==null and not paused and not blocked
		flee_button.text="Segure para fugir"
		flee_button.icon=Controls.glyph("interact")
		flee_button.expand_icon=true
		flee_button.add_theme_constant_override("icon_max_width",28)
		flee_button.add_theme_font_size_override("font_size",Layout.type("small"))
		# Above the partner card, on the same safe column as every other corner.
		var partner_box:Rect2=CornerHud.regions(size).partner
		flee_button.size=Vector2(248,40)
		flee_button.position=Vector2(partner_box.position.x,partner_box.position.y-flee_button.size.y-Layout.space("s"))
	if is_instance_valid(practice_tip):
		practice_tip.visible = fighting and not practice_hint.text.is_empty()
		var partner: Rect2 = CornerHud.regions(size).partner
		practice_tip.size = Vector2(minf(390, partner.size.x), 0)
		practice_tip.position = Vector2(partner.position.x, partner.position.y - practice_tip.size.y - 12)
	# Decorative strokes extend outside the content box. Only item lists scroll/clip.
	footer_contents.get_parent().clip_contents=not result
	var panel_width:=minf(1180,size.x-80) if result else size.x-48
	bottom_panel.offset_left=(size.x-panel_width)/2
	bottom_panel.offset_right=-(size.x-panel_width)/2
	finish_button.size_flags_horizontal=Control.SIZE_SHRINK_END
	finish_button.custom_minimum_size=Vector2(240,48)
	if is_instance_valid(reward_card):reward_card.custom_minimum_size.y=clampf(size.y*.56,390,490)
	var safe:=Layout.safe_rect(size)
	bottom_panel.offset_bottom = -(size.y-safe.end.y) if fighting else -12
	if fighting:
		bottom_panel.offset_left=safe.position.x
		bottom_panel.offset_right=-(size.x-safe.end.x)
	# The pause line has no place on the result screen: losing window focus pauses
	# the view, and the bar would otherwise slide under the VITÓRIA header.
	status_row.visible = false
	# Paused, the footer covers the corner status drawn under it instead of letting
	# the partner card show between the buttons.
	var covering:bool=(paused or blocked) and not result
	if covering!=bool(bottom_panel.get_meta("covering",false)):
		bottom_panel.set_meta("covering",covering)
		if covering:bottom_panel.add_theme_stylebox_override("panel",BattleSkin.style())
		else:bottom_panel.remove_theme_stylebox_override("panel")
	var height:=size.y*.12 if fighting else maxf(140,footer_contents.get_combined_minimum_size().y+8)
	bottom_panel.offset_top=bottom_panel.offset_bottom-height
	var unit := size.y / 1080.0
	command_row.add_theme_constant_override("separation", roundi(12 * unit))
	for command in move_cards:
		command.tile.custom_minimum_size = Vector2(112,128) * unit
		command.tile.size = command.tile.custom_minimum_size


func _physics_process(delta: float) -> void:
	_layout_actions()
	_step_flee(delta)
	if paused or blocked:
		pointer_held.clear()
		pointer_tapped.clear()
		require_action_release=true
	elif require_action_release:
		var held:bool=ACTION_COPY.keys().any(func(action:String):return Controls.held(action) or bool(pointer_held.get(action,false)))
		held = held or (impacts.pilot and Controls.held("interact"))
		if not held:require_action_release=false
	clock += delta
	if not paused and not blocked:sprite_clock+=delta
	if model.get("intermission")!=null and model.intermission>0 and round_wipe_number!=model.round_number:
		round_wipe_number=model.round_number
		var wipe=load("res://scripts/campaign/recorte_ink_wipe.gd").new()
		add_child(wipe)
		wipe.z_index=50
		wipe.finished.connect(wipe.queue_free,CONNECT_ONE_SHOT)
		wipe.play(Tokens.CEU if model.round_message.begins_with(model.p.name+" venceu") else Tokens.RABIOLA,reduced_motion,false)
	if not paused and not blocked:
		if model.intro>0 or (model.get("intermission")!=null and model.intermission>0):launch_age=0
		else:launch_age+=delta
	if not paused and not blocked and model.intro <= 0: live_age += delta
	impacts.step(delta) # Paint expires even while gameplay is paused.
	signature_banner.advance(delta,paused or blocked,not model.outcome.is_empty())
	if not paused and not blocked and model.outcome.is_empty():
		var previous_form:String=model.q.get("mormacoForm","")
		var direction := Controls.direction()
		if impacts.pilot:
			model.pilot_ceiling = _pilot_flight_ceiling()
		model.tick(delta, {"x": direction.x, "y": direction.y, "cut": _action_held("cut"), "skill": _action_held("skill"), "dodge": _action_held("dodge"), "line": _action_held("line"), "guard": _action_held("guard"), "signature": _action_held("signature"), "reel": Controls.reel_axis(), "heal": impacts.pilot and _action_held("interact")})
		pointer_tapped.clear()
		save_clock += delta
		if previous_form!=model.q.get("mormacoForm","") or save_clock>=5 or not model.outcome.is_empty():
			save_clock = 0
			save_requested.emit(model.snapshot())
	finish_button.visible = not model.outcome.is_empty()
	if is_instance_valid(boss_intro):
		boss_intro.remaining=model.intro
		boss_intro.visible=model.intro>0 and model.outcome.is_empty() and not paused and not blocked
		boss_intro.queue_redraw()
		if model.intro>0:require_action_release=true
	if model.q.get("mormacoForm","")!="ambush":_update_result(delta)
	for command in move_cards:
		command.node.visible = model.outcome.is_empty() and not paused and not (model.q.get("boss",false) and model.intro>0)
		var cooldown: float = model.p[command.cooldown]
		var action: String = {"attackCooldown": "cut", "skillCooldown": "skill", "dodgeCooldown": "dodge", "lineCooldown": "line", "guardCooldown": "guard", "signatureCooldown": "signature"}[command.cooldown]
		if impacts.pilot and action == "signature":
			var lasso: bool = model.pilot_lasso_ready()
			command.name = "Laço de Vento" if lasso else "Pulo do Elo"
			command.cost = model.PILOT_LASSO_COST if lasso else 40
			command.tile.title = command.name
			command.tile.cost = command.cost
		command.label.text = "%s · %d energia" % [command.name, command.cost]
		command.tile.selected = action == selected_action
		command.tile.key_text = Controls.prompt(action)
		command.tile.cooldown = cooldown
		command.tile.charge = clampf(float(model.p.lineMove.get("elapsed",0)) / 1.05,0,1) if action == "line" else 0.0
		command.tile.active = model.p.guardTime > 0 if action == "guard" else model.p.signatureWindup > 0 if action == "signature" else false
		command.tile.reduced_motion = reduced_motion
		command.tile.lock_reason = "PREPARE-SE" if model.intro > 0 else "NOVA RODADA" if model.get("intermission") != null and model.intermission > 0 else "FORA DA RODADA" if model.p.hp <= 0 or model.p.hull <= 0 else ""
		command.tile.enough_energy = model.p.energy >= command.cost
		command.tile.queue_redraw()
		command.node.modulate = Tokens.UNTINTED
		command.label.theme_type_variation = "RecorteMutedText" if cooldown > 0 or model.p.energy < command.cost else "Label"
	resume_button.visible = model.outcome.is_empty() or blocked
	resume_button.text = "Tentar salvar novamente" if blocked else "Retomar" if paused else "Pausar"
	actions.visible = model.outcome.is_empty() and paused
	var signature := preload("res://scripts/campaign/evolution.gd").signature(model.model_id)
	controls.text = ("Analógico · Mover" if Controls.gamepad else "Mover: %s %s %s %s / setas" % [Controls.prompt("up"), Controls.prompt("left"), Controls.prompt("down"), Controls.prompt("right")]) + (" · %s: %s" % [Controls.prompt("signature"), signature] if not signature.is_empty() else "")
	if paused: controls.text = "Jogo pausado. " + _action_description(selected_action) if not blocked else "Não foi possível salvar. Tente novamente antes de continuar."
	elif model.intro > 0: controls.text = str(model.q.get("name","Lacertubo")) + " — Leia o vento. Espere a abertura." if model.q.boss else ("%s · duelo de preparação" % reward_encounter.get("trainerName","Pipeiro") if reward_encounter.get("kind","")=="trainer" else "Um Soulmon selvagem cruzou seu caminho!")
	if model.intro>0 and model.enemy_model_id=="mormaco-possuido":controls.text="Mormaço · os gêiseres estão represados. Espere o sinal e procure a abertura."
	elif model.q.signatureWindup > 0: controls.text = ("Jato represado!" if model.enemy_model_id=="mormaco-possuido" else "Ruptura dos Canos!")+" Saia do círculo ou proteja-se no impacto."
	elif model.q.recovery > 0: controls.text = "O guardião está vulnerável!"
	elif model.q.telegraph > .6: controls.text = "Ele vai puxar!"
	elif model.intro <= 0 and model.q.signatureWindup <= 0 and model.q.recovery <= 0 and model.q.telegraph <= .6:
		controls.text = _action_description(selected_action)
	if not model.outcome.is_empty():
		controls.text = ("Vitória · Confira sua experiência e os itens recebidos.") if model.outcome == "won" else "Seu parceiro continua com você. Descanse em um banco do parque ou procure o professor."
	if model.q.get("mormacoForm","")=="ambush":controls.text="Mormaço voltou para o poço."
	elif model.outcome=="won" and model.enemy_model_id=="mormaco-possuido":controls.text="Os nós cederam. Volte ao lago para libertar o primeiro Vento."
	if blocked: controls.text = "Não foi possível salvar. Tente novamente antes de continuar."
	if is_practice(): practice_hint.text = _practice_hint()
	_layout_actions()
	queue_redraw()

func _action_description(action: String) -> String:
	if impacts.pilot:
		match action:
			"line": return "Rebicar dá um tranco na linha para mudar de trajetória."
			"skill": return "Giro de Vento · Rabbito vira mais rápido por dois segundos e fortalece o próximo corte."
			"signature": return "Pulo do Elo · Acerte a Armação dentro do círculo. Contorne o anel na linha rival para preparar o Laço de Vento."
	return ACTION_COPY[action]

func _practice_hint() -> String:
	if model.intro > 0: return "Mova Rabbito e cruze sua linha com a de Nozinho."
	if impacts.pilot:
		if model.cut_rejection_until > model.time and model.time < 40.0:
			return model.cut_rejection
		if model.attack_notice(model.q).active:
			return "Nozinho vai cortar sua linha. Defenda com %s ou saia do trecho vermelho." % Controls.prompt("guard")
		if model.p.get("heal_until",0.0) > 0:
			return "Recuperando a linha · evite cortes."
		if model.pilot_lasso_ready():
			return "Laço de Vento pronto · %s" % Controls.prompt("signature")
		if model.p.get("knot_return_until",0.0) > model.time:
			return "Nó de Impulso · volte pela faixa azul com %s." % Controls.prompt("dodge")
		if model.p.get("knot_until",0.0) > model.time:
			return "Nó armado · acerte Nozinho antes que ele escape."
		if absf(model.p.get("lasso_progress",0.0)) > .25:
			return "Complete a volta para preparar o Laço de Vento."
		if model.p.hp < model.p.stats.line*.75 and model.p.get("heal_uses",2) > 0 and model.p.get("heal_ready",0.0) <= model.time:
			return "%s · Recuperar linha (%d)" % [Controls.prompt("interact"),model.p.get("heal_uses",2)]
		if live_age < 9.0:
			return "Segure %s e cruze sua linha com a do Nozinho. O corte sai na abertura." % Controls.prompt("cut")
		if live_age < 17.0 and model.q.hp >= model.q.stats.line:
			return "Ao ver CORTAR, segure %s. Aproxime as linhas para criar a abertura." % Controls.prompt("cut")
		if live_age >= 12.0 and live_age < 24.0 and model.p.signatureCooldown <= 0:
			return "Contorne o anel na linha do Nozinho para preparar o Laço de Vento."
		if live_age >= 25.0 and live_age < 34.0:
			return "Atravesse a linha com %s e volte pelo mesmo trecho para armar um nó." % Controls.prompt("dodge")
		return ""
	if model.attack_notice(model.q).active:
		return "Nozinho vai atacar. Use %s para se proteger." % Controls.prompt("guard")
	if model.p.energy < 30: return "Solte o ataque por um instante para recuperar energia."
	if live_age < 15 or (live_age < 30 and model.q.hp >= model.q.stats.line and model.q.hull >= model.q.stats.line):
		return "Mire no cruzamento dos fios. Use %s para cortar." % Controls.prompt("cut")
	if model.has_method("uses_soulflight_pilot") and model.uses_soulflight_pilot() and live_age < 35:
		return "Use %s para rebicar e mudar de trajetória." % Controls.prompt("line")
	return ""

func _step_flee(delta:float) -> void:
	var held:bool=Controls.held("interact") or flee_pointer
	if is_practice() or paused or blocked or model.intro>0 or not model.outcome.is_empty() or model.get("actors")!=null:
		flee_hold=0;flee_pointer=false;flee_release=true
		return
	if not held:flee_release=false
	if flee_release:return
	flee_hold=minf(1,flee_hold+delta) if held else 0.0
	if flee_hold>=1:
		flee_hold=0;flee_pointer=false;flee_release=true
		model.outcome="fled"
		save_requested.emit(model.snapshot())

func _update_result(delta: float) -> void:
	if model.outcome.is_empty(): return
	if not is_instance_valid(result_header):
		result_header=load("res://scripts/campaign/hud_result_header.gd").new()
		add_child(result_header)
		if is_practice(): Hud.focus_later(finish_button)
	if is_practice():
		result_header.outcome = model.outcome
		result_header.context = "TREINO COM SR. ASSIS"
		result_header.left = bottom_panel.position.x + 12
		result_header.queue_redraw()
		finish_button.text = "Voltar ao ateliê" if model.outcome == "won" else "Tentar novamente"
		return
	result_header.outcome=model.outcome
	result_header.context="RECOMPENSAS DO DESAFIO · "+str(preload("res://scripts/campaign/district_rules.gd").definition(reward_encounter.get("districtContext",{}).get("district","")).get("name","Bairro")).to_upper() if reward_encounter.get("kind","")=="district" else "RECOMPENSAS DO DESAFIO · MORRO DO SOL" if reward_encounter.get("kind","")=="morro" else "RECOMPENSAS DO ENCONTRO"
	result_header.left=bottom_panel.position.x+12
	result_header.queue_redraw()
	if not result_wipe_started:
		result_wipe_started = true
		if model.outcome != "fled":
			var winner: Dictionary = model.p if model.outcome == "won" else model.q
			if model.get("actors") != null and model.outcome != "won":
				for actor: Dictionary in model.actors:
					if actor.get("rounds",0)>winner.get("rounds",0): winner=actor
			var wipe = load("res://scripts/campaign/recorte_ink_wipe.gd").new()
			add_child(wipe)
			wipe.z_index=50
			wipe.finished.connect(wipe.queue_free,CONNECT_ONE_SHOT)
			wipe.play([Tokens.CEU,Tokens.SOL,Tokens.FOLHA,Tokens.RABIOLA][int(winner.color)%4],reduced_motion,false)
	result_age += delta
	if not is_instance_valid(reward_card):
		reward_card = load("res://scripts/campaign/hud_reward_card.gd").new()
		result_summary = RewardPreview.preview(reward_player, reward_encounter, model)
		result_summary.outcome = model.outcome
		reward_card.portrait_texture = AtlasTexture.new()
		reward_card.portrait_texture.atlas = textures[0]
		reward_card.summary = result_summary
		reward_card.reduced_motion = reduced_motion
		var column := finish_button.get_parent()
		column.add_child(reward_card)
		column.move_child(reward_card, finish_button.get_index())
		reward_card.visible = true
	controls.get_parent().get_parent().visible = blocked
	reward_card.advance(delta)
	var poses: Array = content.combat[art_ids[0]].animations["victory" if model.outcome == "won" else "defeat"]
	var pose: Dictionary = poses[0 if reduced_motion else int(clock * 12) % poses.size()]
	reward_card.portrait_texture.region = Rect2(pose.x, pose.y, pose.w, pose.h)

func _draw_feedback() -> void:
	draw_set_transform(Vector2.ZERO)
	if model.outcome.is_empty() and model.intro<=0 and model.p.hp>0 and model.p.hull>0 and (model.get("intermission")==null or model.intermission<=0):
		SkySignals.draw_on(self,model,_project_field,live_age,reduced_motion)
	impacts.protected_points.clear()
	var actors: Array = model.actors if model.get("actors")!=null else [model.p,model.q]
	# Duel bot (tools/duel_balance.gd): Mata verde rivals shield exactly when Kael
	# threatens them, and a player who pulls into the shield loses. The leaf ring shows
	# the shield; the note says what to do.
	for rival: Dictionary in actors.slice(1):
		if int(rival.get("color",-1))!=2 or float(rival.get("skillTime",0))<=0 or rival.get("hp",0)<=0:continue
		var at: Vector2=_project_field(Vector2(rival.x,rival.y))
		var radius: float=64.0*_field_scale().x
		draw_arc(at,radius,0,TAU,40,Tokens.NANQUIM,7,true)
		draw_arc(at,radius,0,TAU,40,Tokens.FOLHA,4,true)
		var note:="Defesa da folha · espere baixar"
		var width: float=Hud.font().get_string_size(note,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
		var spot:=Vector2(clampf(at.x-width*.5,12,size.x-width-12),at.y-radius-12)
		draw_string_outline(Hud.font(),spot,note,HORIZONTAL_ALIGNMENT_LEFT,-1,18,6,Tokens.NANQUIM)
		draw_string(Hud.font(),spot,note,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Tokens.FOLHA)
	for actor: Dictionary in actors: impacts.protected_points.append(_project_field(Vector2(actor.x,actor.y)))
	impacts.visible_rect=Rect2(10,_field_top()-20,size.x-20,maxf(80,bottom_panel.position.y-_field_top()+10))
	impacts.suppress_secondary=actors.slice(1).any(func(actor:Dictionary):return actor.get("signatureWindup",0)>0 or model.attack_notice(actor).active)
	impacts.draw_on(self, _project_field)
	draw_set_transform(_field_origin(), 0, _field_scale())

func _draw_result() -> void:
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(Vector2.ZERO,size),Tokens.alpha(Tokens.NANQUIM,.42))
func _arena_factor() -> float:
	return Field.scale_for(size).y

func _field_scale() -> Vector2:
	return Field.scale_for(size)

func _field_top() -> float:
	return Field.origin(size).y

func _field_origin() -> Vector2:
	return Field.origin(size)

func _project_field(point: Vector2) -> Vector2:
	return _field_origin() + point * _field_scale()

func _pilot_flight_ceiling() -> float:
	var boxes := CornerHud.regions(size)
	var obstruction := maxf(boxes.rivals.end.y,boxes.weather.end.y+37.0)
	# Pilot sprites have a 180-unit extent, plus a little extra clearance for tilt.
	return clampf((obstruction+8.0-_field_top())/_field_scale().y+100.0,70.0,290.0)

func _draw_foreground() -> void:
	if is_practice() or GuardianWeather.REGION.has(model.enemy_model_id): return
	if background != null and (background.resource_path in DISTRICT_ARENAS.values() or background.resource_path.get_file() in [
		"galpao-arena-wide-v2.png", "serra-arena-wide-v1.png", "estadio-arena-wide-v1.png",
	]):
		return
	var source: Texture2D = foreground
	var cap := source.get_width() / 4.0
	var height := size.y * .15
	var base_y := size.y * .96
	var base := PackedVector2Array([Vector2(0, base_y - 4), Vector2(size.x * .15, base_y + 5), Vector2(size.x * .33, base_y - 7), Vector2(size.x * .5, base_y + 3), Vector2(size.x * .74, base_y - 5), Vector2(size.x, base_y), Vector2(size.x, size.y), Vector2(0, size.y)])
	draw_colored_polygon(base, Tokens.TINTA)
	var factor := height / source.get_height()
	var width := cap * factor
	var center_width := cap * 2 * factor
	var x := width
	while x < size.x - width:
		draw_texture_rect_region(source, Rect2(x, base_y - height, center_width, height), Rect2(cap, 0, cap * 2, source.get_height()))
		x += center_width
	draw_texture_rect_region(source, Rect2(0, base_y - height, width, height), Rect2(0, 0, cap, source.get_height()))
	draw_texture_rect_region(source, Rect2(size.x - width, base_y - height, width, height), Rect2(cap * 3, 0, cap, source.get_height()))

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		suspend_actions()
		if is_instance_valid(resume_button): resume_button.text = "Retomar"

func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not model.outcome.is_empty(): return
	if is_instance_valid(get_parent().get("pause_overlay")): return
	if Controls.cancel(event):
		resume_button.pressed.emit()
		_layout_actions()
		get_viewport().set_input_as_handled()

func suspend_actions() -> void:
	paused=true
	require_action_release=true
	pointer_held.clear()
	pointer_tapped.clear()

func _draw() -> void:
	if model == null: return
	_draw_field_background()
	var factor := _arena_factor()
	draw_set_transform(_field_origin(), 0, _field_scale())
	preload("res://scripts/campaign/guardian_hazards.gd").draw(self, model, reduced_motion, Hud.font(true))
	if impacts.pilot and not reduced_motion and model.outcome.is_empty(): _draw_pilot_wind()
	if impacts.pilot and model.outcome.is_empty() and model.p.y < model.pilot_ceiling+52:
		var rim: float = model.pilot_ceiling-94.0
		for i in 5:
			var x: float = model.p.x-60+i*30.0
			var opacity := .24*(1.0-clampf((model.p.y-model.pilot_ceiling)/52.0,0,1))
			draw_line(Vector2(x-9,rim),Vector2(x+9,rim),Color(BattleSkin.CYAN,opacity),2,true)

	for index in 2:
		if model.q.get("boss",false) and model.intro>0:continue
		var actor: Dictionary = model.p if index == 0 else model.q
		var points: PackedVector2Array = model.line_points(actor)
		draw_polyline(points, Hud.BLACK, 6, true)
		var tension: float = model.line_tension(actor)
		var line_color: Color = Hud.CYAN if index == 0 else Hud.CORAL
		draw_polyline(points, line_color, 3, true)
		if impacts.pilot and index == 0:
			_draw_pilot_tension(points,tension)
		_draw_anchor(actor.anchor, Hud.CYAN if index == 0 else Hud.CORAL)
	var player_at := _project_field(Vector2(model.p.x,model.p.y))
	var rival_at := _project_field(Vector2(model.q.x,model.q.y))
	var overlap: bool = impacts.pilot and model.outcome.is_empty() and player_at.distance_to(rival_at) < 132.0*_field_scale().y
	for slot in 2:
		var index := 1-slot if overlap else slot
		if model.q.get("boss",false) and model.intro>0:continue
		var actor: Dictionary = model.p if index == 0 else model.q
		var action := "idle"
		if not model.outcome.is_empty(): action = "victory" if (model.outcome == "won") == (index == 0) else "defeat"
		elif actor.attackCooldown > .5 or actor.signatureWindup > 0: action = "attack"
		var frame: Dictionary = _sprite_frame(index,actor,action)
		var width := 230 if index == 1 and model.q.boss else 180
		if index==1 and model.enemy_model_id in ["pipa-dragao-desatada","mormaco-possuido","eremor"]:width=290
		var opponent:Dictionary=model.q if index==0 else model.p
		var facing: float = actor.get("flight_facing",0.0)
		var facing_x: float = actor.x + facing * 100.0 if impacts.pilot and facing != 0.0 else opponent.x
		var flip:bool=Ink.facing_flip(art_ids[index],actor.x,facing_x)
		if impacts.pilot and actor.guardTime > 0:
			var at := Vector2(actor.x,actor.y)
			draw_arc(at,52,0,TAU,48,Hud.BLACK,6,true)
			draw_arc(at,52,0,TAU,48,Hud.CYAN,3,true)
		var center := Vector2(actor.x,actor.y)
		var tint := Tokens.UNTINTED
		if index==1 and art_ids[index]=="azulfazo-possuido" and model.outcome=="won":
			tint.a=0.0 if reduced_motion else 1.0-smoothstep(.1,1.4,result_age)
		var pitch: float = actor.get("flight_pitch",0.0) * (-1.0 if facing_x < actor.x else 1.0)
		var outline := overlap and index == 0
		if impacts.pilot and not reduced_motion and not is_zero_approx(pitch) and model.outcome.is_empty():
			draw_set_transform(_project_field(center),pitch,_field_scale())
			Ink.live_sprite(self,textures[index],art_ids[index],frame,Vector2.ZERO,width,tint,_field_scale(),flip,outline)
			draw_set_transform(_field_origin(),0,_field_scale())
		else:
			Ink.live_sprite(self,textures[index],art_ids[index],frame,center,width,tint,_field_scale(),flip,outline)

	if rai_ally!=null:
		var ally_position:=Vector2(clampf(model.p.x+145,75,900),clampf(model.p.y-120,90,455))
		draw_line(Vector2(235,585),ally_position,Hud.GOLD,2,true)
		var ally_frame:Dictionary=content.combat.rai.animations.idle[0]
		Ink.live_sprite(self,rai_ally,"rai",ally_frame,ally_position,115,Tokens.UNTINTED,_field_scale(),ally_position.x>model.q.x)
		draw_string(Hud.font(),ally_position+Vector2(-45,-55),"Tyler · Rai",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Tokens.PAPEL)

	if model.soulflight and model.intro <= 0 and model.outcome.is_empty():
		if impacts.pilot: _draw_pilot_maneuvers()
	_draw_feedback()
	if model.soulflight and model.intro <= 0 and model.outcome.is_empty():
		_draw_soulflight_crossing()

	if not model.outcome.is_empty() and model.q.get("mormacoForm","")!="ambush":
		_draw_result()
	draw_set_transform(Vector2.ZERO)
	_draw_foreground()
	_draw_status()

func _panel(role: String = "dark") -> StyleBox:
	return Hud.panel(role)

func _action_held(action: String) -> bool:
	if paused or blocked or require_action_release:return false
	return Controls.held(action) or bool(pointer_held.get(action, false)) or bool(pointer_tapped.get(action, false))

func _draw_field_background() -> void:
	if reward_encounter.get("kind")=="warehouse-story":
		preload("res://scripts/campaign/warehouse_battle_field.gd").draw_on(self,size);return
	var height := size.y
	var bounds := Rect2(0, 0, size.x, height)
	var scale := maxf(bounds.size.x / background.get_width(), bounds.size.y / background.get_height())
	var source := Rect2((background.get_size() - bounds.size / scale) / 2, bounds.size / scale)
	draw_texture_rect_region(background, bounds, source)

func _draw_status() -> void:
	if not model.outcome.is_empty():return
	var actors:Array=model.actors if model.get("actors")!=null else [model.p,model.q]
	var faces:Array=[]
	var names:Array=[]
	for index in actors.size():
		faces.append(Ink.portrait(textures[index],art_ids[index]))
		var title:String={"rabbito":"Rabbito","nozinho":"Nozinho","basic-carcara":"Carcará","basic-mata-verde":"Mata verde","basic-azulao":"Azulão","basic-raio-de-sol":"Raio de sol","doberman-c":"Dóber de papel","lacertubo":"Lacertubo","retalho-original":"Retalho","rai":"Rai","eremor":"Eremor","tufanocorte":"Tufanocorte","mormaco-normal":"Mormaço","mormaco-possuido":"Mormaço · Possuído"}.get(art_ids[index],"")
		if title.is_empty() and index>0:title=str(actors[index].get("name",""))
		if title.is_empty():title=species_name(art_ids[index])
		var level:int=model.enemy_level if index>0 else 1
		if index==0 and model.model_id=="rai":
			level=int(actors[index].level)
		elif index==0:
			for partner in reward_player.get("partners",[]):
				if partner.id==reward_player.get("equippedPartnerId",""):
					title=partner.get("personalName",title)
					level=Model.level_for_xp(partner.get("xp",0))
		if index>0 and model.enemy_model_id.begins_with("rascunho-"):title="Bicho-pau de Vareta" if model.enemy_model_id=="rascunho-bicho-pau" else "Joaninha-pião"
		if index>0 and art_ids[index]=="mormaco-possuido":title="Mormaço · Possuído"
		if index>0 and art_ids[index]=="azulfazo-possuido":title="Azulfazo Sombrio"
		if index>0 and model.enemy_model_id=="veskoro":title="Veskoro"
		if index>0 and model.enemy_model_id=="pipa-dragao-desatada":title="Pipa-Dragão desatada"
		names.append("%s · Nv. %d"%[title,level])
	var cost:int=0
	for command in move_cards:
		if _action_held(command.tile.action_id):cost=command.cost
	_draw_phase()
	var tension: float = model.line_tension(model.p) if impacts.pilot else -1.0
	CornerHud.draw_on(self,actors,faces,names,reward_player,model.duration,model.round_number if model.get("round_number")!=null else 1,model.rounds_to_win if model.get("rounds_to_win")!=null else 1,model.wind_strength(),cost,-1,-1,tension)
	if impacts.pilot and model.duration < 15.0:
		var lead: float = model.pilot_score(model.p)-model.pilot_score(model.q)
		var standing := "Empate · Nozinho tem a vantagem" if is_zero_approx(lead) else "Linha + Armação · %s à frente" % ("Você" if lead > 0.0 else "Nozinho")
		SkySignals.text(self,Vector2(size.x*.5,CornerHud.regions(size).weather.end.y+36),standing,Tokens.PAPEL,16)
	if flee_hold>0:
		draw_arc(flee_button.position+Vector2(flee_button.size.x-22,flee_button.size.y/2),12,-PI/2,-PI/2+TAU*flee_hold,32,Tokens.SOL,3,true)

func _draw_phase() -> void:
	if model.q.get("boss",false) and model.intro>0:return
	var message:=""
	if model.get("intermission")!=null and model.intermission>0:
		message="EMPATE" if "empatada" in model.round_message else "CORTOU!" if model.round_message.begins_with(model.p.name+" venceu") else "RODADA PERDIDA"
	elif model.intro>0:
		message="TREINO COM SR. ASSIS" if is_practice() else str(reward_encounter.get("trainerName","DUELO")) if reward_encounter.get("kind","")=="trainer" else str(model.q.get("name","Lacertubo")).to_upper() if model.q.boss else "RODADA %d · %d"%[model.round_number if model.get("round_number")!=null else 1,mini(3,ceili(model.intro))]
	elif launch_age<.4:message="JÁ!"
	if message.is_empty():return
	var rect:=_phase_rect()
	if not rect.has_area():return
	BattleSkin.panel(self,rect,BattleSkin.CYAN,14,true)
	CornerHud.centered(self,Vector2(size.x*.5,rect.position.y+32),message,26,BattleSkin.WHITE)
	if model.get("intermission")!=null and model.intermission>0:
		for index in model.actors.size():
			var actor_name:String=Ink.ellipsis(model.actors[index].name,Hud.font(true),14,70)
			draw_string(Hud.font(true),Vector2(rect.position.x+16+index*180,rect.end.y-11),actor_name,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Tokens.PAPEL)
			CornerHud.diamonds(self,Vector2(rect.position.x+90+index*180,rect.end.y-15),model.actors[index].rounds,model.rounds_to_win,Tokens.CEU if index==0 else Tokens.RABIOLA)

func _phase_rect() -> Rect2:
	var actors:Array=model.actors if model.get("actors")!=null else [model.p,model.q]
	var extent:=Vector2(560,72) if model.get("intermission")!=null and model.intermission>0 else Vector2(360,48)
	for y in [174.0,size.y*.67]:
		var candidate:=Rect2(Vector2(size.x/2-extent.x/2,y),extent)
		var blocked:=false
		for actor:Dictionary in actors:
			var point:=_project_field(Vector2(actor.x,actor.y))
			if candidate.grow(10).intersects(Rect2(point-Vector2(100,85),Vector2(200,170))):blocked=true
		for rival:Dictionary in actors.slice(1):
			var crossing:Dictionary=model.contact_hint(model.p,rival)
			if not crossing.is_empty() and candidate.grow(36).has_point(_project_field(crossing.point)):blocked=true
		if not blocked:return candidate
	return Rect2()


func _draw_anchor(x: float, color: Color) -> void:
	var point := _project_field(Vector2(x, 585))
	draw_set_transform(Vector2.ZERO)
	draw_ellipse_stub(point)
	draw_colored_polygon(PackedVector2Array([point + Vector2(-12, 1), point + Vector2(3, -7), point + Vector2(14, 1), point + Vector2(-2, 5)]), color)
	draw_arc(point, 6, 0, TAU, 12, Ink.BLACK, 3, true)
	draw_line(point + Vector2(-13, 5), point + Vector2(13, 2), Ink.BLACK, 2, true)
	draw_set_transform(_field_origin(), 0, _field_scale())

func draw_ellipse_stub(point: Vector2) -> void:
	draw_set_transform(point, 0, Vector2(1, .25))
	draw_circle(Vector2.ZERO, 18, Tokens.alpha(Tokens.NANQUIM, .25))
	draw_set_transform(Vector2.ZERO)

## Soulgen clips use their own start, pause clock and one-shot recovery. Legacy atlases retain their sampler.
func _combat_art(index: int) -> Dictionary:
	return content.practice.nozinho if is_practice() and index == 1 else content.combat[art_ids[index]]

func _sprite_frame(index:int,actor:Dictionary,legacy_action:String) -> Dictionary:
	var art := _combat_art(index)
	if not art.has("animations"):
		var practice_frames: Array = art.frames
		return practice_frames[0 if reduced_motion else int(sprite_clock * 12) % practice_frames.size()]
	if not art.has("playback"):
		var old_frames:Array=art.animations[legacy_action]
		return old_frames[int(clock*12)%old_frames.size()]
	var action:=legacy_action
	if actor.get("hp",1)<=0 or actor.get("hull",1)<=0:action="defeat"
	elif model.outcome.is_empty():
		if sprite_clock<float(sprite_hurt_until.get(index,-1)):action="hurt"
		elif actor.get("attackCooldown",0)>.5 or actor.get("signatureWindup",0)>0 or (not impacts.pilot and actor.get("skillTime",0)>0):action="attack"
		elif model.intro<=0 and Vector2(actor.get("vx",0),actor.get("vy",0)).length()>12:action="flight"
		else:action="idle"
	if not sprite_states.has(index) or sprite_states[index].action!=action:sprite_states[index]={"action":action,"start":sprite_clock}
	var frames:Array=art.animations[action]
	var playback:Dictionary=art.playback[action]
	var frame_index:=maxi(0,floori((sprite_clock-float(sprite_states[index].start))*float(playback.fps)))
	frame_index=frame_index%frames.size() if playback.loop else mini(frame_index,frames.size()-1)
	return frames[frame_index]

## Nome de espécie para as formas sem nome fixo acima: criaturas das regiões novas e formas
## de evolução (assets/campaign/evolutions.json).
const SPECIES_NAMES := {"cristim":"Cristim","papisco":"Papisco","javali-child":"Javali","galhim":"Galhim","vertim":"Vertim","ossito":"Ossito","viuva-child":"Viúva","estratonte":"Estratonte","trincaguarda":"Trincaguarda","gevardente":"Gevardente","trinca-brasas":"Trinca-brasas","tricordio":"Tricórdio","urso-polar-young":"Urso-polar","nimbordo":"Nimbordo","lupunhal":"Lupunhal","lupregente":"Lupregente","vortespira":"Vortespira","hipomoranga":"Hipomoranga","reciforte":"Reciforte","alvorvela":"Alvorvela","borealvo":"Borealvo","coromar":"Coromar","capivara-boia":"Capiboia","rascunho-bicho-pau":"Bicho-pau","rascunho-joaninha":"Joaninha-pião"}
static func species_name(id: String) -> String:
	if GuardianWeather.REGION.has(id):return id.capitalize()
	if SPECIES_NAMES.has(id):return SPECIES_NAMES[id]
	if ResourceLoader.exists("res://assets/campaign/evolutions.json") or FileAccess.file_exists("res://assets/campaign/evolutions.json"):
		var table:Variant=JSON.parse_string(FileAccess.get_file_as_string("res://assets/campaign/evolutions.json"))
		if table is Dictionary and table.get("forms",{}).has(id):return str(table.forms[id].get("name","Parceiro"))
	return "Parceiro"

func _draw_soulflight_crossing() -> void:
	if impacts.pilot:
		_draw_attack_cues()
		return
	var contact: Dictionary = model.contact_hint(model.p, model.q)
	if contact.is_empty(): return
	var point: Vector2 = contact.point
	var ready: bool = model.pilot_cut_ready() if impacts.pilot else contact.valid and model.p.attackCooldown <= 0 and model.p.energy >= 12 and model.p.evade <= 0 and model.p.guardTime <= 0 and model.p.lineMove.is_empty() and model.p.signatureWindup <= 0
	var radius := 10.0 if ready else 7.0
	var diamond := PackedVector2Array([point + Vector2.UP * radius, point + Vector2.RIGHT * radius, point + Vector2.DOWN * radius, point + Vector2.LEFT * radius])
	if ready: draw_colored_polygon(diamond,Hud.GOLD)
	diamond.append(diamond[0])
	draw_polyline(diamond,Hud.BLACK,5,true)
	draw_polyline(diamond,Hud.GOLD if ready else Tokens.PAPEL,2,true)

func _draw_attack_cues() -> void:
	draw_set_transform(Vector2.ZERO)
	var own := _project_field(Vector2(model.p.x,model.p.y))
	var rival := _project_field(Vector2(model.q.x,model.q.y))
	var obstacles: Array[Vector2] = [own,rival]
	var notice: Dictionary = model.attack_notice(model.q)
	if notice.active:
		var danger := _project_field(SkySignals.Rope.sample(model.line_points(model.p),notice.segment))
		var defended: bool = model.p.guardTime > 0.0
		var message := "PROTEGIDO" if defended else "ESQUIVE" if model.p.guardCooldown > 0.0 and model.p.dodgeCooldown <= 0.0 else "SAIA DA LINHA" if model.p.guardCooldown > 0.0 else "DEFENDA"
		var action := "dodge" if model.p.guardCooldown > 0.0 else "guard"
		if defended or message == "SAIA DA LINHA": action = ""
		AttackCues.badge(self,danger+Vector2(0,30),message,action,"cue-defend",BattleSkin.CYAN if defended else BattleSkin.CORAL,obstacles,true)
	else:
		var contact: Dictionary = model.contact_hint(model.p,model.q)
		var ready: bool = model.pilot_cut_ready()
		if ready:
			var point := _project_field(contact.point)
			draw_circle(point,6,BattleSkin.INK)
			draw_circle(point,3,BattleSkin.GOLD)
			AttackCues.badge(self,point+Vector2(0,21),"CORTAR","cut","cue-cut",BattleSkin.GOLD,obstacles,true)
		elif not model.cut_rejection.is_empty() and model.cut_rejection_until > model.time:
			AttackCues.badge(self,own+Vector2(0,80),model.cut_rejection,"cut","cue-cut",BattleSkin.MUTED,obstacles)
		elif model.cut_held and model.p.attackCooldown <= 0.0:
			AttackCues.badge(self,own+Vector2(0,80),"BUSQUE O CRUZAMENTO","cut","cue-cut",BattleSkin.CYAN,obstacles)
	draw_set_transform(_field_origin(),0,_field_scale())

func _draw_pilot_tension(points: PackedVector2Array,tension: float) -> void:
	var tug: float = model.player_rope.tug
	var near_ideal := absf(tension-model.PILOT_TENSION_IDEAL) <= .10
	if not near_ideal and tug <= 0.0: return
	var travel := .51 if reduced_motion else lerpf(.18,.82,fposmod(model.time*1.55,1.0))
	if tug > 0.0: travel = .5 if reduced_motion else lerpf(.24,.72,1.0-tug)
	var gleam := PackedVector2Array()
	for i in 7:
		gleam.append(SkySignals.Rope.sample(points,travel-.06+.12*i/6.0))
	var tint := Color(Tokens.PAPEL,maxf(.3,tug)) if tug > 0.0 else Color("d9fbff")
	draw_polyline(gleam,tint,4 if tug > 0.0 else 3,true)

func _draw_pilot_maneuvers() -> void:
	var actor: Dictionary = model.p
	var rival: Dictionary = model.q
	var at := Vector2(actor.x, actor.y)
	var lasso_center: Vector2 = model.pilot_lasso_center()
	var ready: bool = model.pilot_lasso_ready()
	var threat: bool = model.attack_notice(rival).active
	if ready or (not threat and at.distance_to(lasso_center) < 155.0 and actor.signatureCooldown <= 0.0):
		var radius: float = model.PILOT_LASSO_RADIUS
		draw_arc(lasso_center,radius,0,TAU,48,Hud.GOLD if ready else Color(Tokens.PAPEL,.36),2,true)
		var progress: float = actor.get("lasso_progress",0.0)
		if absf(progress) > .05:
			var angle := (at-lasso_center).angle()
			draw_arc(lasso_center,radius,angle-progress,angle,36,Hud.CYAN,4,true)
	var knotted: bool = actor.get("knot_until",0.0) > model.time
	if knotted or actor.get("knot_return_until",0.0) > model.time:
		var rope: PackedVector2Array = model.line_points(rival)
		var fraction: float = actor.knot_segment
		for i in 8:
			var a := SkySignals.Rope.sample(rope,fraction-.15+.3*i/8.0)
			var b := SkySignals.Rope.sample(rope,fraction-.15+.3*(i+1)/8.0)
			draw_line(a,b,Hud.BLACK,8,true)
			draw_line(a,b,Hud.GOLD if knotted else Hud.CYAN,4,true)
		if knotted:
			var center := SkySignals.Rope.sample(rope,fraction)
			draw_circle(center,9,Hud.BLACK)
			draw_circle(center,7,Hud.GOLD,false,3,true)
			if model.time >= rival.knot_escape_at-.32:
				var direction: Vector2 = rival.knot_escape
				var tip := Vector2(rival.x,rival.y)+direction*70.0
				draw_line(tip-direction*24,tip,Hud.GOLD,4,true)
				var normal := direction.orthogonal()*7.0
				draw_colored_polygon(PackedVector2Array([tip,tip-direction*12+normal,tip-direction*12-normal]),Hud.GOLD)
	var heal_until: float = actor.get("heal_until",0.0)
	if heal_until > model.time:
		var progress: float = 1.0-(heal_until-model.time)/.65
		draw_arc(at,58,-PI/2,-PI/2+TAU*progress,32,Tokens.FOLHA,4,true)
	if actor.signatureWindup > 0:
		var radius: float = model.signature_profile(actor).radius
		draw_arc(actor.signatureAim,radius,0,TAU,48,Color(Hud.CYAN,.65),3,true)

func _draw_pilot_wind() -> void:
	var wind: float = model.wind_strength()
	for i in 6:
		var y := 85.0 + fmod(i*71.0,260.0)
		var x := 50.0 + fposmod(i*199.0 + model.time * 18.0,900.0)
		if wind < 0.0: x = 1000.0-x
		var at := Vector2(x,y)
		var trail := Vector2(wind*1.4,0)
		draw_line(at,at+trail,Color(Tokens.PAPEL,minf(.23,absf(wind)*.009)),2,true)
