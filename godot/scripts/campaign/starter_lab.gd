extends "res://scripts/campaign/hud_carretel_kit.gd"

signal chosen(id: String)

const Journey = preload("res://scripts/campaign/journey.gd")
const Ink = preload("res://scripts/campaign/battle_ink.gd")
const Kael = preload("res://scripts/kael_video_avatar.gd")
const LAB = preload("res://assets/campaign/starter-lab.png")
const ORDER := ["basica", "azulao", "mata", "raio"]
const ART := ["basic-carcara", "basic-azulao", "basic-mata-verde", "basic-raio-de-sol"]
const ACCENT := [Color("ffac57"), Color("52d4ff"), Color("adf778"), Color("ffe179")]
const EFFECT := [
	"Reforça o próximo corte.", "Abre o ângulo no cruzamento.",
	"Reduz o dano recebido por um instante.", "Dá uma rajada de velocidade.",
]

var content: Dictionary
var reduced_motion := false
var selected := 0
var backdrop := Control.new()
var actor: Node2D
var buttons: Array[Button] = []
var textures: Array[Texture2D] = []
var name_label: Label
var effect_label: Label
var age := 0.0

func _ready() -> void:
	super()
	backdrop.size = SIZE
	backdrop.mouse_filter = MOUSE_FILTER_IGNORE
	backdrop.draw.connect(draw_lab)
	canvas.add_child(backdrop)
	for id in ART:
		textures.append(load("res://assets/campaign/" + content.combat[id].image))
	actor = Kael.new()
	actor.facing = "n"
	actor.scale = Vector2.ONE * 1.55
	canvas.add_child(actor)
	actor.position = Vector2(640, 563)
	if reduced_motion: actor.set_process(false)

	for index in ORDER.size():
		var button := Button.new()
		button.text = Journey.STARTERS[ORDER[index]]
		button.set_meta("recorte_decorated", true)
		button.flat = true
		button.mouse_default_cursor_shape = CURSOR_POINTING_HAND
		for state in ["normal", "hover", "pressed", "focus"]:
			button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		for state in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
			button.add_theme_color_override(state, Color.TRANSPARENT)
		canvas.add_child(button)
		place(button, Rect2(spot(index).x - 96, 228, 192, 208))
		button.mouse_entered.connect(func():
			if not modal_open(): button.grab_focus())
		button.focus_entered.connect(select.bind(index))
		button.pressed.connect(func():
			if not modal_open():
				select(index)
				chosen.emit(ORDER[index]))
		buttons.append(button)
	for index in buttons.size():
		var path := buttons[index].get_path()
		buttons[index].focus_neighbor_top = path
		buttons[index].focus_neighbor_bottom = path
		buttons[index].focus_neighbor_left = buttons[posmod(index - 1, buttons.size())].get_path()
		buttons[index].focus_neighbor_right = buttons[(index + 1) % buttons.size()].get_path()

	panel(Rect2(38, 30, 415, 67))
	label("Escolha seu primeiro parceiro", Rect2(64, 43, 364, 43), 28, WHITE, true)
	panel(Rect2(352, 582, 576, 76))
	name_label = label("", Rect2(382, 588, 516, 33), 25, WHITE, true)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	effect_label = label("", Rect2(382, 623, 516, 25), 18, WHITE)
	effect_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel(Rect2(399, 663, 482, 40))
	var hints := HBoxContainer.new()
	hints.add_theme_constant_override("separation", 22)
	hints.mouse_filter = MOUSE_FILTER_IGNORE
	canvas.add_child(hints)
	place(hints, Rect2(410, 663, 460, 40))
	hints.alignment = BoxContainer.ALIGNMENT_CENTER
	var arrows := Label.new()
	arrows.text = "‹  ›   Escolher"
	arrows.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	arrows.add_theme_color_override("font_color", WHITE)
	hints.add_child(arrows)
	Hud.input_hint(hints, "accept", "Confirmar")
	Hud.input_hint(hints, "pause", "Pausa")
	select(0)
	Hud.focus_later(buttons[0])

func modal_open() -> bool:
	return not is_inside_tree() or not get_tree().get_nodes_in_group("manga_dialogue").is_empty() or is_instance_valid(get_parent().get("pause_overlay"))

func select(index: int) -> void:
	selected = index
	name_label.text = Journey.STARTERS[ORDER[index]]
	name_label.add_theme_color_override("font_color", ACCENT[index])
	effect_label.text = EFFECT[index]
	backdrop.queue_redraw()

func restore_focus() -> void:
	Hud.focus_later(buttons[selected])

func _input(event: InputEvent) -> void:
	if buttons.size() != ORDER.size() or modal_open() or get_viewport().gui_get_focus_owner() not in buttons: return
	if event.is_action_pressed("campaign_left") or event.is_action_pressed("campaign_right"):
		var step := -1 if event.is_action_pressed("campaign_left") else 1
		buttons[posmod(selected + step, buttons.size())].grab_focus()
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if reduced_motion or modal_open(): return
	age += delta
	backdrop.queue_redraw()

func spot(index: int) -> Vector2:
	return Vector2(328 + index * 208, 414)

func ellipse(center: Vector2, radius: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 49:
		points.append(center + Vector2.from_angle(TAU * i / 48) * radius)
	return points

func draw_lab() -> void:
	backdrop.draw_texture_rect(LAB, Rect2(Vector2.ZERO, SIZE), false)
	backdrop.draw_colored_polygon(ellipse(Vector2(642, 563), Vector2(31, 8)), Color(DEEP, .44))
	for index in ORDER.size():
		var at := spot(index)
		var color: Color = ACCENT[index]
		backdrop.draw_colored_polygon(ellipse(at + Vector2(1, 4), Vector2(81, 25)), Color(DEEP, .24))
		backdrop.draw_colored_polygon(ellipse(at, Vector2(79, 22)), Color("0b344b", .86))
		backdrop.draw_polyline(ellipse(at, Vector2(79, 22)), Color("2b708d"), 2, true)
		backdrop.draw_polyline(ellipse(at, Vector2(65, 15)), Color(color, .55), 2, true)
		if selected == index:
			var beam := PackedVector2Array([at + Vector2(-76, 0), at + Vector2(-64, -180), at + Vector2(64, -180), at + Vector2(76, 0)])
			backdrop.draw_polygon(beam, PackedColorArray([Color(color,.32), Color(color,.04), Color(color,.04), Color(color,.32)]))
			backdrop.draw_colored_polygon(ellipse(at, Vector2(79, 22)), Color(color, .40))
			backdrop.draw_polyline(ellipse(at, Vector2(79, 22)), Color(color, .95), 3, true)
			backdrop.draw_polyline(ellipse(at, Vector2(68, 17)), Color(WHITE, .65), 1, true)
		var emitter := PackedVector2Array([at + Vector2(0, -9), at + Vector2(24, 0), at + Vector2(0, 9), at + Vector2(-24, 0), at + Vector2(0, -9)])
		backdrop.draw_polyline(emitter, Color(color, .9), 2, true)
		for side in [-1, 1]:
			backdrop.draw_circle(at + Vector2(side * 69, 0), 2.0, color, true, -1, true)
		var frames: Array = content.combat[ART[index]].animations.idle
		var frame: Dictionary = frames[int(age * 8) % frames.size()]
		var lift := sin(age * 2.8 + index * 1.7) * 4.0 if not reduced_motion else 0.0
		Ink.live_sprite(backdrop, textures[index], ART[index], frame, at + Vector2(0, -100 + lift), 160)
		if index == selected:
			var marker := at + Vector2(0, -201 + lift)
			var arrow := PackedVector2Array([marker + Vector2(-12, -8), marker + Vector2(12, -8), marker + Vector2(0, 8), marker + Vector2(-12, -8)])
			backdrop.draw_colored_polygon(arrow, color)
			backdrop.draw_polyline(arrow, DEEP, 3, true)
