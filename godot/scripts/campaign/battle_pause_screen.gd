extends Control

const Palette = preload("res://scripts/campaign/battle_hud_skin.gd")
const Tokens = preload("res://scripts/campaign/ui_tokens.gd")
const Controls = preload("res://scripts/campaign/controls.gd")
const Hud = preload("res://scripts/campaign/hud.gd")
var button_slot: VBoxContainer
var notice: Label
var context: Label
var line_help: Label
var key_icons: Dictionary = {}
var pilot := false

func label(text: String, extent: int, color: Color = Palette.WHITE) -> Label:
	var result := Label.new()
	result.text = text
	result.add_theme_font_override("font",Tokens.label())
	result.add_theme_font_size_override("font_size",extent)
	result.add_theme_color_override("font_color",color)
	return result

func _ready() -> void:
	set_meta("recorte_decorated",true)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	z_index = 65
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["left","right"]: margin.add_theme_constant_override("margin_"+side,56)
	for side in ["top","bottom"]: margin.add_theme_constant_override("margin_"+side,38)
	add_child(margin)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation",28)
	margin.add_child(content)
	var heading := HBoxContainer.new()
	content.add_child(heading)
	var title := label("PAUSA",60)
	title.size_flags_horizontal = SIZE_EXPAND_FILL
	heading.add_child(title)
	context = label("",21,Palette.CYAN)
	context.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	heading.add_child(context)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation",40)
	columns.size_flags_vertical = SIZE_EXPAND_FILL
	content.add_child(columns)
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 360
	left.add_theme_constant_override("separation",16)
	columns.add_child(left)
	var image := TextureRect.new()
	image.texture = load("res://assets/ui/battle-blue-v1/team.png")
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.custom_minimum_size = Vector2(120,110)
	image.size_flags_horizontal = SIZE_SHRINK_BEGIN
	left.add_child(image)
	left.add_child(label("PRONTO PARA VOLTAR?",27))
	notice = label("O duelo continua de onde você parou.",18,Palette.MUTED)
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice.custom_minimum_size.x = 360
	left.add_child(notice)
	var space := Control.new()
	space.size_flags_vertical = SIZE_EXPAND_FILL
	left.add_child(space)
	button_slot = VBoxContainer.new()
	button_slot.add_theme_constant_override("separation",12)
	left.add_child(button_slot)
	var right := PanelContainer.new()
	right.set_meta("recorte_decorated",true)
	right.size_flags_horizontal = SIZE_EXPAND_FILL
	right.add_theme_stylebox_override("panel",Palette.style())
	columns.add_child(right)
	var guide := VBoxContainer.new()
	guide.add_theme_constant_override("separation",17)
	right.add_child(guide)
	guide.add_child(label("CONTROLES DO DUELO",24,Palette.CYAN))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",18)
	grid.add_theme_constant_override("v_separation",14)
	guide.add_child(grid)
	for entry in [["cut","attack","Cortar","Segure e cruze as linhas." if pilot else "Acerte o cruzamento das linhas."],["guard","line","Guarda","Proteja a linha no impacto."],["dodge","dodge","Impulso" if pilot else "Esquiva","Escape na direção escolhida."],["line","puxao","Rebicar" if pilot else "Puxão","Puxe a linha para mudar a curva."],["skill","energy","Habilidade","Use a técnica do seu parceiro."],["signature","team","Especial","Aproveite uma abertura do rival."]]:
		var row := HBoxContainer.new()
		row.size_flags_horizontal = SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation",8)
		grid.add_child(row)
		var icon := TextureRect.new()
		icon.texture = load("res://assets/ui/battle-blue-v1/"+entry[1]+".png")
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(39,44)
		row.add_child(icon)
		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = SIZE_EXPAND_FILL
		row.add_child(copy)
		var header := HBoxContainer.new()
		copy.add_child(header)
		var name := label(entry[2],22)
		name.size_flags_horizontal = SIZE_EXPAND_FILL
		header.add_child(name)
		var key := TextureRect.new()
		key.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		key.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		key.custom_minimum_size = Vector2(35,27)
		header.add_child(key)
		key_icons[entry[0]] = key
		var help := label(entry[3],16,Palette.MUTED)
		help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		help.custom_minimum_size.x = 200
		copy.add_child(help)
	if pilot:
		line_help = label("",18,Palette.MUTED)
		line_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		guide.add_child(line_help)
	var footer := label("ESC / Menu   ·   Retomar a batalha",17,Palette.MUTED)
	content.add_child(footer)
	resized.connect(queue_redraw)
	Controls.events.changed.connect(update_keys)
	update_keys()

func update_keys() -> void:
	for action in key_icons: key_icons[action].texture = Controls.glyph(action)
	if is_instance_valid(line_help):
		line_help.text = ("LINHA   ·   Gatilho direito recolhe / esquerdo solta" if Controls.gamepad else "LINHA   ·   Z recolhe / C solta")+"\nDourado abre o corte. Vermelho indica perigo."

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Palette.INK)
	draw_colored_polygon(PackedVector2Array([Vector2(size.x*.69,0),Vector2(size.x,0),size,Vector2(size.x*.39,size.y)]),Color(Palette.FACET,.24))
	draw_line(Vector2(56,124),Vector2(size.x-56,124),Palette.EDGE,1)
	draw_line(Vector2(56,124),Vector2(235,124),Palette.CYAN,3)
