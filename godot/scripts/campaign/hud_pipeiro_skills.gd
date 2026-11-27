extends "res://scripts/campaign/hud_carretel_kit.gd"

signal closed
signal upgrade_requested(id: String)

const Skills = preload("res://scripts/campaign/pipeiro_skills.gd")
const Profile = preload("res://scripts/campaign/hud_pipeiro_identity.gd")
const ART_DIR := "res://assets/ui/pipeiro-skills/"
const ACCENTS := [Color("7bf0bd"), Color("64ddff"), Color("ffd179")]
const FIRST_CENTER := 349
const BRANCH_GAP := 238
const NODE_SIZE := Vector2(106, 144)
const ROOT_Y := 222
const CHILD_Y := 430

var player: Dictionary = {}
var selected := "rabiolas"
var nodes: Dictionary = {}
var points: Label
var branch_text: Label
var title_text: Label
var rank_text: Label
var explanation: Label
var effect_text: Label
var requirement: Label
var icon: TextureRect
var upgrade: Button
var diagram: Control
var detail_art: Control

class SkillNode extends Button:
	var artwork: Texture2D
	var caption := ""
	var accent: Color
	var selected := false
	var locked := false
	var rank := 0
	var max_rank := 0

	func _ready() -> void:
		set_meta("recorte_decorated", true)
		for state in ["normal", "hover", "pressed", "focus"]:
			add_theme_stylebox_override(state, StyleBoxEmpty.new())
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
			add_theme_color_override(state, Color.TRANSPARENT)
		mouse_default_cursor_shape = CURSOR_POINTING_HAND
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)

	func _draw() -> void:
		var r := Rect2(Vector2(2, 2), size - Vector2(4, 4))
		var wire := Color("36516a") if locked else accent.darkened(.35)
		if selected:
			draw_polyline(chamfer(r.grow(2), 12), Color(accent, .28), 7, true)
			wire = accent.lightened(.3)
		elif is_hovered():
			wire = wire.lightened(.35)
		var fill := Color("101f35") if locked else Color("0c2948")
		if selected:
			fill = fill.lerp(accent, .16)
		draw_colored_polygon(chamfer(r, 11), fill)
		draw_polyline(chamfer(r, 11), wire, 2.5 if selected else 1.5, true)
		draw_line(Vector2(19, 3), Vector2(45, 3), wire, 2, true)
		CarretelMenuKit.image(self, artwork, Rect2(17, 12, 72, 64), Color(.60, .69, .79) if locked else Color.WHITE)
		draw_line(Vector2(13, 84), Vector2(size.x - 13, 84), Color(wire, .48))
		var caption_lines := PackedStringArray([caption])
		var label_font := CarretelMenuKit.Hud.font(true)
		if label_font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x > 91:
			var split := caption.rfind(" ")
			if split > 0:
				caption_lines = PackedStringArray([caption.substr(0, split), caption.substr(split + 1)])
		var color := Color("adbed0") if locked else CarretelMenuKit.WHITE
		var baseline := 104 if caption_lines.size() == 2 else 112
		for line in caption_lines:
			var width := label_font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
			draw_string(label_font, Vector2((size.x - width) * .5, baseline), line, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, color)
			baseline += 16
		for mark in max_rank:
			var x := size.x * .5 + (mark - (max_rank - 1) * .5) * 14
			var gem := PackedVector2Array([Vector2(x, 126), Vector2(x + 5, 131), Vector2(x, 136), Vector2(x - 5, 131), Vector2(x, 126)])
			if mark < rank:
				draw_colored_polygon(gem, accent)
			draw_polyline(gem, wire, 1.25, true)
		if locked:
			CarretelMenuKit.image(self, CarretelMenuKit.Hud.icon("cadeado", true), Rect2(size.x - 24, 8, 16, 16))
		elif rank == max_rank:
			CarretelMenuKit.write(self, "✓", Vector2(size.x - 22, 22), 17, accent)
		if selected:
			var marker := PackedVector2Array([Vector2(5, 18), Vector2(5, 31), Vector2(11, 25)])
			draw_colored_polygon(marker, wire)

	static func chamfer(rect: Rect2, corner: float) -> PackedVector2Array:
		var a := rect.position
		var b := rect.end
		return PackedVector2Array([
			a+Vector2(corner, 0), Vector2(b.x-corner, a.y), Vector2(b.x, a.y+corner),
			Vector2(b.x, b.y-corner), b-Vector2(corner, 0), Vector2(a.x+corner, b.y),
			Vector2(a.x, b.y-corner), Vector2(a.x, a.y+corner), a+Vector2(corner, 0),
		])

class PipeiroPanel extends Control:
	func _draw() -> void:
		var frame := SkillNode.chamfer(Rect2(Vector2.ONE, size - Vector2(2, 2)), 15)
		var art: Texture2D = preload("res://assets/ui/pipeiro-skills/kael-painel.png")
		var uv := PackedVector2Array()
		for point in frame:
			uv.append(point / size)
		draw_polygon(frame, PackedColorArray([Color.WHITE]), uv, art)
		draw_polyline(frame, Color("29688d"), 2, true)
		draw_polyline(PackedVector2Array([Vector2(2, 61), Vector2(2, 17), Vector2(17, 2), Vector2(66, 2)]), Color("64ddff"), 2, true)
		draw_line(Vector2(19, 382), Vector2(size.x - 19, 382), Color("29688d"), 1, true)
		draw_line(Vector2(19, 382), Vector2(55, 382), Color("64ddff"), 2, true)
		var point_slot := SkillNode.chamfer(Rect2(16, 397, size.x - 32, 100), 10)
		draw_colored_polygon(point_slot, Color("071b33"))
		draw_polyline(point_slot, Color("29688d"), 1.5, true)
		var center := Vector2(size.x - 39, 425)
		var pip := PackedVector2Array([center + Vector2(0, -10), center + Vector2(8, 0), center + Vector2(0, 12), center + Vector2(-8, 0), center + Vector2(0, -10)])
		draw_colored_polygon(pip, Color("0d3355"))
		draw_polyline(pip, Color("64ddff"), 1.5, true)

func _ready() -> void:
	super()
	header("ÁRVORE DE HABILIDADES", "", menu_icon("evolve"))
	var pipeiro_panel := PipeiroPanel.new()
	pipeiro_panel.mouse_filter = MOUSE_FILTER_IGNORE
	canvas.add_child(pipeiro_panel)
	place(pipeiro_panel, Rect2(32, 116, 185, 516))
	var player_name := label(player.name, Rect2(51, 432, 147, 35), 26, WHITE, true)
	player_name.tooltip_text = player.name
	label("Pipeiro · Nível %d" % Profile.progress(player).level, Rect2(52, 467, 146, 25), 17, MUTED, true)
	points = label("", Rect2(60, 525, 103, 47), 36, CYAN, true)
	label("Pontos disponíveis", Rect2(60, 575, 133, 24), 16, WHITE, true)
	diagram = Control.new()
	canvas.add_child(diagram)
	diagram.size = SIZE
	diagram.mouse_filter = MOUSE_FILTER_IGNORE
	diagram.draw.connect(draw_tree)
	for column in Skills.ROWS.size():
		build_branch(column)
	panel(Rect2(955, 116, 293, 516))
	detail_art = Control.new()
	canvas.add_child(detail_art)
	detail_art.size = SIZE
	detail_art.mouse_filter = MOUSE_FILTER_IGNORE
	detail_art.draw.connect(draw_detail)
	branch_text = label("", Rect2(980, 131, 245, 29), 18, CYAN, true)
	icon = texture(null, Rect2(1037, 172, 130, 110))
	title_text = label("", Rect2(978, 292, 248, 35), 23, WHITE, true)
	rank_text = label("", Rect2(978, 330, 248, 27), 17, CYAN, true)
	explanation = label("", Rect2(978, 351, 246, 90), 16, WHITE)
	explanation.max_lines_visible = -1
	explanation.add_theme_constant_override("line_spacing", 1)
	effect_text = label("", Rect2(978, 450, 244, 66), 16, CYAN, true)
	effect_text.max_lines_visible = -1
	effect_text.add_theme_constant_override("line_spacing", 1)
	requirement = label("", Rect2(978, 522, 244, 49), 16, MUTED)
	requirement.max_lines_visible = -1
	requirement.add_theme_constant_override("line_spacing", 1)
	upgrade = card("Aprimorar", Rect2(971, 575, 260, 45), menu_icon("evolve"), true)
	upgrade.pressed.connect(func(): upgrade_requested.emit(selected))
	var back := card("Voltar ao perfil", Rect2(32, 654, 252, 46), menu_icon("back"), true)
	back.pressed.connect(func(): closed.emit())
	label("Ganhe 1 ponto por nível de pipeiro.", Rect2(313, 664, 510, 28), 18, MUTED)
	refresh(player)
	Hud.focus_later(nodes[selected])

func build_branch(column: int) -> void:
	var center := FIRST_CENTER + column * BRANCH_GAP
	var title := label(Skills.BRANCHES[column].to_upper(), Rect2(center - 100, 142, 200, 32), 22, ACCENTS[column], true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var branch: Array = Skills.ROWS[column]
	for i in branch.size():
		var id: String = branch[i]
		var data: Array = Skills.SKILLS[id]
		var node := SkillNode.new()
		node.caption = data[0]
		node.accessibility_name = data[0]
		node.accent = ACCENTS[column]
		node.artwork = load(ART_DIR.path_join(id + ".png"))
		node.max_rank = data[3]
		canvas.add_child(node)
		var x := center if i == 0 else center + (-57 if i == 1 else 57)
		place(node, Rect2(Vector2(x - NODE_SIZE.x * .5, ROOT_Y if i == 0 else CHILD_Y), NODE_SIZE))
		nodes[id] = node
		node.pressed.connect(func(): select_skill(id))
		node.focus_entered.connect(func(): select_skill(id))

func draw_tree() -> void:
	for column in Skills.ROWS.size():
		var x := FIRST_CENTER + column * BRANCH_GAP
		var accent: Color = ACCENTS[column]
		var branch: Array = Skills.ROWS[column]
		var unlocked := Skills.rank(player, branch[0]) >= 2
		var contour := SkillNode.chamfer(Rect2(x-115, 116, 230, 516), 15)
		diagram.draw_colored_polygon(contour, Color("071c36"))
		diagram.draw_polyline(contour, Color(accent, .34), 1.5, true)
		diagram.draw_line(Vector2(x - 73, 184), Vector2(x + 73, 184), Color(accent, .50), 1, true)
		# Varetas e amarrações formam o diagrama de cada especialização.
		var watermark := PackedVector2Array([Vector2(x, 195), Vector2(x+97, 352), Vector2(x, 609), Vector2(x-97, 352), Vector2(x, 195)])
		diagram.draw_polyline(watermark, Color(accent, .12), 2, true)
		diagram.draw_line(Vector2(x, 195), Vector2(x, 609), Color(accent, .10), 2)
		diagram.draw_line(Vector2(x-97, 352), Vector2(x+97, 352), Color(accent, .10), 2)
		var knot := Vector2(x, 400)
		var wire := accent if unlocked else Color("4a6277")
		draw_thread(PackedVector2Array([Vector2(x, ROOT_Y + NODE_SIZE.y), knot]), wire, unlocked)
		for side in [-1, 1]:
			draw_thread(PackedVector2Array([knot, Vector2(x + 43*side, 400), Vector2(x + 57*side, 414), Vector2(x + 57*side, CHILD_Y)]), wire, unlocked)
		diagram.draw_colored_polygon(PackedVector2Array([knot+Vector2(0,-7), knot+Vector2(7,0), knot+Vector2(0,7), knot+Vector2(-7,0)]), wire)
		var label_text := "Ramo aberto" if unlocked else "Abra o ramo no nível 2"
		diagram.draw_string(Hud.font(true), Vector2(x - 103, 606), label_text, HORIZONTAL_ALIGNMENT_CENTER, 206, 16, accent if unlocked else MUTED)

func draw_thread(path: PackedVector2Array, color: Color, unlocked: bool) -> void:
	if unlocked:
		diagram.draw_polyline(path, Color(color, .22), 8, true)
		diagram.draw_polyline(path, color, 2, true)
	else:
		for index in range(1, path.size()):
			diagram.draw_dashed_line(path[index-1], path[index], color, 2, 5, true, true)

func draw_detail() -> void:
	var accent: Color = nodes[selected].accent
	var center := Vector2(1102, 226)
	for radius in [59, 68]:
		var kite := PackedVector2Array([center+Vector2(0,-radius), center+Vector2(radius,0), center+Vector2(0,radius), center+Vector2(-radius,0), center+Vector2(0,-radius)])
		detail_art.draw_colored_polygon(kite, Color(accent, .04))
		detail_art.draw_polyline(kite, Color(accent, .21), 1.5, true)
	for y in [159, 440, 516]:
		detail_art.draw_line(Vector2(978,y), Vector2(1226,y), Color(accent, .33), 1, true)
	detail_art.draw_line(Vector2(979,440), Vector2(1025,440), accent, 2, true)

func refresh(value: Dictionary) -> void:
	player = value
	points.text = "%d" % Skills.available(player)
	for id in nodes:
		var node: SkillNode = nodes[id]
		var parent: String = Skills.SKILLS[id][4]
		node.rank = Skills.rank(player, id)
		node.locked = not parent.is_empty() and Skills.rank(player, parent) < 2
	diagram.queue_redraw()
	select_skill(selected)

func select_skill(id: String) -> void:
	selected = id
	for key in nodes:
		nodes[key].selected = key == id
		nodes[key].queue_redraw()
	var node: SkillNode = nodes[id]
	var data: Array = Skills.SKILLS[id]
	var reason := Skills.block_reason(player, id)
	var branch_index := 0
	for column in Skills.ROWS.size():
		if id in Skills.ROWS[column]:
			branch_index = column
			break
	branch_text.text = Skills.BRANCHES[branch_index].to_upper()
	branch_text.add_theme_color_override("font_color", node.accent)
	icon.texture = node.artwork
	title_text.text = data[0]
	title_text.tooltip_text = data[0]
	rank_text.text = "Nível %d/%d" % [node.rank, node.max_rank]
	var state := "Bloqueada" if node.locked else ("Nível máximo" if node.rank == node.max_rank else ("Aprendida" if node.rank > 0 else "Disponível"))
	rank_text.text += "  ·  " + state
	explanation.text = data[2]
	var level := mini(node.rank + 1, node.max_rank)
	var effect_label := "Efeito atual" if node.rank == node.max_rank else "No nível %d" % level
	effect_text.text = effect_label + "\n" + Skills.effect(id, level)
	effect_text.add_theme_color_override("font_color", node.accent)
	requirement.text = "Custo · 1 ponto de habilidade" if reason.is_empty() else reason
	upgrade.disabled = not reason.is_empty()
	upgrade.queue_redraw()
	detail_art.queue_redraw()
