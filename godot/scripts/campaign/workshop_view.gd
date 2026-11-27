extends Control
## Holographic kite assembly: rods -> paper -> knots and soul. No hands/arms.
const Hud = preload("res://scripts/campaign/hud.gd")
const Controls = preload("res://scripts/campaign/controls.gd")
const Workshop = preload("res://scripts/campaign/holo_workshop_model.gd")
const Ink = preload("res://scripts/campaign/battle_ink.gd")
const CANVAS := Vector2(1280,720)
const NAVY := Color("102740")
const CYAN := Color("52e6eb")
const PAPER := Color("fff2d3")
const GOLD := Color("f3c262")
signal progress_changed(state: Dictionary)
signal finished(outcome: Dictionary)
signal leave_requested
signal pause_requested
var model: RefCounted
var paused := false
var storage_blocked := false
var sent_outcome := false
var staging_time := .55
var last_stage := -1
var selected := 0
var dragging := false
var drag_start := Vector2.ZERO
var cursor := Vector2.ZERO
var held_stage := -1
var feedback_age := 4.0
var feedback_success := false
var background: Texture2D
var rod_art: Texture2D
var help := Label.new()
var guide := Label.new()
var instruction := Label.new()
var action := Button.new()
var resume_button := Button.new()
var restock_button := Button.new()
var pause_button := Button.new()
var parts: Array[Button] = []
var ready_view := false

func configure(kind: String, seed_value: int, state: Dictionary = {}) -> void:
	model = Workshop.new(kind,seed_value)
	model.restore(state)
	last_stage = model.run.stage

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_default_cursor_shape = CURSOR_ARROW
	Controls.install()
	background = preload("res://assets/campaign/oficina-holografica-v1/bancada.png")
	rod_art = preload("res://assets/campaign/workshop-manga-v1/vareta.png")
	for label in [help,guide,instruction]:
		label.mouse_filter = MOUSE_FILTER_IGNORE
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_override("font",Hud.font())
		label.add_theme_color_override("font_color",PAPER)
		add_child(label)
	instruction.add_theme_color_override("font_color",NAVY)
	action.pressed.connect(_activate_piece)
	action.button_down.connect(_begin_action)
	action.button_up.connect(_release_action)
	resume_button.text = "Retomar montagem"
	resume_button.pressed.connect(_resume)
	restock_button.text = "Repor materiais"
	restock_button.pressed.connect(_restock)
	pause_button.text = "Pausar"
	pause_button.pressed.connect(func(): pause_requested.emit())
	for button in [action,resume_button,restock_button,pause_button]:
		_style_button(button)
		add_child(button)
	ready_view = true
	resized.connect(_layout)
	_rebuild()
	_layout()
	_focus_action.call_deferred()

func _style_button(button: Button) -> void:
	button.mouse_default_cursor_shape = CURSOR_ARROW
	button.add_theme_font_override("font",Hud.font(true))
	button.add_theme_color_override("font_color",PAPER)
	button.add_theme_color_override("font_focus_color",Color.WHITE)
	for state in ["normal","hover","pressed","focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("173d59") if state != "pressed" else Color("20647a")
		style.border_color = GOLD if state == "focus" else CYAN
		style.set_border_width_all(3 if state == "focus" else 2)
		style.set_corner_radius_all(9)
		style.content_margin_left = 10
		style.content_margin_right = 10
		button.add_theme_stylebox_override(state,style)

func _scale() -> float: return minf(size.x/CANVAS.x,size.y/CANVAS.y)
func _offset() -> Vector2: return (size-CANVAS*_scale())*.5
func _at(rect: Rect2) -> Rect2: return Rect2(_offset()+rect.position*_scale(),rect.size*_scale())

func _place(control: Control, rect: Rect2) -> void:
	var dest := _at(rect)
	control.position = dest.position
	control.size = dest.size

func _layout() -> void:
	if not ready_view: return
	_place(instruction,Rect2(390,40,776,50))
	_place(guide,Rect2(44,218,212,170))
	_place(help,Rect2(320,618,580,62))
	_place(action,Rect2(950,610,300,62))
	_place(restock_button,Rect2(950,610,300,62))
	_place(pause_button,Rect2(1200,24,56,64))
	_place(resume_button,Rect2(450,367,380,62))
	for i in parts.size():
		_place(parts[i],Rect2(952+(i%2)*150,210+(i/2)*122,138,102))
	for button in parts:
		var scale_value := _scale()
		button.get_node("Material").position = Vector2(14,7)*scale_value
		button.get_node("Material").size = Vector2(110,56)*scale_value
		button.get_node("Caption").position = Vector2(0,70)*scale_value
		button.get_node("Caption").size = Vector2(138,26)*scale_value
		button.get_node("Caption").add_theme_font_size_override("font_size",maxi(13,int(18*scale_value)))
	for label in [help,guide,instruction]: label.add_theme_font_size_override("font_size",maxi(14,int(20*_scale())))
	guide.add_theme_font_size_override("font_size",maxi(13,int(18*_scale())))
	for button in parts+[action,resume_button,restock_button,pause_button]: button.add_theme_font_size_override("font_size",maxi(13,int((17 if button in parts else 19)*_scale())))
	pause_button.add_theme_font_size_override("font_size",maxi(11,int(13*_scale())))

func _remaining() -> Array:
	var out: Array = []
	var stage: int = model.run.stage
	var completed: Array = model.run.step.get({0:"placed",2:"covered",1:"tied"}.get(stage,""),[])
	if stage in [0,2,1]:
		for i in int(Workshop.CLASSES[model.run.kind].rods):
			if i not in completed: out.append(i)
	return out

func _rebuild() -> void:
	if not ready_view: return
	for button in parts:
		remove_child(button)
		button.queue_free()
	parts.clear()
	var stage: int = model.run.stage
	var left := _remaining()
	selected = int(left[0]) if not left.is_empty() else 0
	if stage in [0,2,1]:
		for i in int(Workshop.CLASSES[model.run.kind].rods):
			var button := Button.new()
			_style_button(button)
			button.alignment = HORIZONTAL_ALIGNMENT_CENTER
			button.tooltip_text = "%d · %s" % [i+1,"Vareta" if stage == 0 else "Papel" if stage == 2 else "Nó"]
			var icon := preload("res://scripts/campaign/holo_workshop_piece.gd").new()
			icon.stage = stage
			icon.index = i
			icon.name = "Material"
			button.add_child(icon)
			var caption := Label.new()
			caption.name = "Caption"
			caption.text = button.tooltip_text
			caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			caption.mouse_filter = MOUSE_FILTER_IGNORE
			caption.add_theme_color_override("font_color",PAPER)
			button.add_child(caption)
			button.disabled = i not in left
			button.pressed.connect(func(): _select(i))
			button.gui_input.connect(func(event: InputEvent): _part_input(event,i))
			add_child(button)
			parts.append(button)
	instruction.text = {0:"Encaixe as varetas nos apoios do molde.",2:"Aplique cada recorte no espaço correspondente.",1:"Amarre a linha: solte cada nó na faixa ciano.",4:"Conecte a alma: segure e solte na faixa ciano.",5:"Elo estabelecido."}[stage]
	guide.text = {0:"Arraste uma vareta ao apoio iluminado.\n\nTeclado/controle: escolha a peça e use Encaixar.",2:"Escolha um recorte e encaixe na área marcada do molde.",1:"Escolha um apoio. Segure Amarrar e solte quando o marcador alcançar a faixa ciano.",4:"O Carretel conecta a rabiola ao núcleo. Segure Conectar e solte na faixa ciano.\nDourado: Elo perfeito.",5:"Seu parceiro está pronto para despertar."}[stage]
	action.text = {0:"Encaixar no apoio marcado",2:"Encaixar o recorte marcado",1:"Segure para amarrar",4:"Segure para conectar a alma",5:"Elo conectado"}[stage]
	_layout()

func _focus_action() -> void:
	if is_inside_tree(): action.grab_focus()

func _select(index: int) -> void:
	if not _can_act() or index not in _remaining(): return
	selected = index
	queue_redraw()

func _can_act() -> bool:
	return model != null and not paused and not storage_blocked and staging_time <= 0 and model.run.outcome.is_empty() and str(model.run.blocked).is_empty()

func _part_input(event: InputEvent, index: int) -> void:
	if not _can_act(): return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		selected = index
		dragging = true
		drag_start = get_viewport().get_mouse_position()
		cursor = (drag_start-_offset())/_scale()

func _input(event: InputEvent) -> void:
	if held_stage in [1,4] and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_release_action()
		return
	if not dragging: return
	if event is InputEventMouseMotion: cursor = (event.position-_offset())/_scale()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		var dropped: Vector2 = (event.position-_offset())/_scale()
		var moved: bool = event.position.distance_to(drag_start)>8
		dragging = false
		if moved and _can_act() and model.run.stage in [0,2]:
			_attempt_at(dropped)
			get_viewport().set_input_as_handled()

func _gui_input(event: InputEvent) -> void:
	if not _can_act(): return
	if event is InputEventMouseMotion: cursor = (event.position-_offset())/_scale()
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		cursor = (event.position-_offset())/_scale()
		if model.run.stage in [0,2] and not event.pressed: _attempt_at(cursor)
		elif model.run.stage == 1:
			if event.pressed:
				var points: Array = model.geometry().points
				for i in _remaining():
					if cursor.distance_to(points[i]) <= 30:
						selected = i
						_begin_action()
			else: _release_action()
		elif model.run.stage == 4 and cursor.distance_to(Workshop.ANCHOR) < 76:
			if event.pressed: _begin_action()
			else: _release_action()

func _activate_piece() -> void:
	if not _can_act() or model.run.stage not in [0,2]: return
	var g: Dictionary = model.geometry()
	_attempt_at(g.points[selected] if model.run.stage == 0 else g.paper_centers[selected])

func _attempt_at(point: Vector2) -> void:
	if not _can_act(): return
	if point.x < 390 or point.x > 875 or point.y < 125 or point.y > 520: return
	var result: Dictionary
	if model.run.stage == 0: result = model.place_rod(point)
	elif model.run.stage == 2: result = model.place_paper(selected,point)
	else: return
	_after_action(result)

func _begin_action() -> void:
	if not _can_act(): return
	held_stage = model.run.stage
	if held_stage == 1: model.hold_knot(selected)
	elif held_stage == 4: model.hold_soul()

func _release_action() -> void:
	if not _can_act() or model.run.stage != held_stage: held_stage = -1; return
	if held_stage == 1: _after_action(model.release_knot())
	elif held_stage == 4: _after_action(model.release_soul())
	held_stage = -1

func _after_action(result: Dictionary) -> void:
	feedback_age = 0
	feedback_success = result.get("ok",false)
	help.text = str(result.get("message","Encaixe confirmado." if feedback_success else ""))
	_checkpoint_if_needed(true)
	if model.run.stage == last_stage:
		var remaining := _remaining()
		if not remaining.is_empty(): selected = int(remaining[0])
	_sync_controls()

func _checkpoint_if_needed(force: bool = false) -> void:
	var changed: bool = last_stage != model.run.stage
	if changed:
		last_stage = model.run.stage
		staging_time = .5
		dragging = false
		held_stage = -1
		_rebuild()
		_focus_action.call_deferred()
	if force or changed: progress_changed.emit(model.run.duplicate(true))
	if not model.run.outcome.is_empty() and not sent_outcome and not storage_blocked:
		sent_outcome = true
		finished.emit(model.run.outcome.duplicate(true))

func _process(delta: float) -> void:
	if model == null: return
	feedback_age += delta
	if not paused and not storage_blocked:
		if staging_time > 0: staging_time = maxf(0,staging_time-delta)
		else:
			var result: Dictionary = model.tick(delta)
			if not result.is_empty(): _after_action(result)
			_checkpoint_if_needed()
	_sync_controls()
	queue_redraw()

func _sync_controls() -> void:
	if not ready_view: return
	var left := _remaining()
	for i in parts.size(): parts[i].disabled = not _can_act() or i not in left
	action.disabled = not _can_act()
	action.visible = not paused and not storage_blocked and str(model.run.blocked).is_empty()
	restock_button.visible = not paused and not storage_blocked and not str(model.run.blocked).is_empty()
	pause_button.visible = not paused and not storage_blocked
	resume_button.visible = paused or storage_blocked
	help.visible = feedback_age < 3 and not help.text.is_empty()

func _pause() -> void:
	paused = true
	dragging = false
	held_stage = -1
	if model.run.stage == 1: model.run.step.holding = -1
	if model.run.stage == 4: model.run.step.holding = false
	if ready_view: resume_button.show()

func _resume() -> void:
	if storage_blocked: progress_changed.emit(model.run.duplicate(true))
	if storage_blocked: return
	paused = false
	resume_button.hide()
	_focus_action()
	_checkpoint_if_needed()

func _restock() -> void:
	if str(model.run.blocked).is_empty(): return
	model.run.materials.linha = maxi(model.run.materials.linha,2)
	model.run.materials.folha = maxi(model.run.materials.folha,1)
	model.run.blocked = ""
	model._start_stage()
	_rebuild()
	_checkpoint_if_needed(true)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT and ready_view and not model.run.outcome.is_empty(): return
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT and ready_view: _pause()

func _rod(from: Vector2, to: Vector2, width: float = 9) -> void:
	var normal := (to-from).orthogonal().normalized()*width*.5
	draw_polygon(PackedVector2Array([from-normal,from+normal,to+normal,to-normal]),PackedColorArray([Color.WHITE]),PackedVector2Array([Vector2.ZERO,Vector2(1,0),Vector2.ONE,Vector2(0,1)]),rod_art)

func _ellipse(rect: Rect2, color: Color, width: float) -> void:
	var points := PackedVector2Array()
	for i in 49: points.append(rect.get_center()+Vector2(cos(i*TAU/48)*rect.size.x*.5,sin(i*TAU/48)*rect.size.y*.5))
	draw_polyline(points,color,width,true)

func _diamond(center: Vector2, radius: Vector2, color: Color, width: float = 2) -> void:
	var corners := PackedVector2Array([center-Vector2(0,radius.y),center+Vector2(radius.x,0),center+Vector2(0,radius.y),center-Vector2(radius.x,0),center-Vector2(0,radius.y)])
	draw_polyline(corners,color,width,true)

func _draw() -> void:
	if model == null or background == null: return
	draw_rect(Rect2(Vector2.ZERO,size),NAVY)
	draw_set_transform(_offset(),0,Vector2.ONE*_scale())
	draw_texture_rect(background,Rect2(Vector2.ZERO,CANVAS),false)
	var stage: int = model.run.stage
	var g: Dictionary = model.geometry()
	var points := PackedVector2Array(g.points)
	var center: Vector2 = Workshop.ANCHOR
	var pulse := .65+.35*sin(model.run.clock*3)
	# The projector and Carretel are drawn without a human operator.
	draw_colored_polygon(PackedVector2Array([Vector2(640,529),points[0],points[1]]),Color(CYAN,.07))
	_diamond(Vector2(640,525),Vector2(205,45),Color(CYAN,.65),2)
	_diamond(Vector2(640,525),Vector2(188,38),Color(CYAN,.3),1)
	draw_line(Vector2(194,524),Vector2(640,526),Color(CYAN,.6),1.5,true)
	for i in 5:
		_ellipse(Rect2(174,486+i*6,40,12),Color(CYAN,.6),1.5)
	_ellipse(Rect2(170,482,48,14),CYAN,2)
	for i in points.size():
		draw_line(points[i],points[(i+1)%points.size()],Color(CYAN,.65),2,true)
		var completed: bool = stage in [1,4,5] or (stage == 2 and i in model.run.step.covered)
		var poly: PackedVector2Array = g.paper[i]
		if completed:
			draw_colored_polygon(poly,PAPER if i%2 == 0 else Color("42b9bd"))
			draw_colored_polygon(PackedVector2Array([poly[0].lerp(poly[1],.2),poly[1],poly[2]]),Color("d6cbb9") if i%2 == 0 else Color("2c8f9d"))
		elif stage == 2:
			draw_colored_polygon(poly,Color(CYAN,.1 if i != selected else .22))
			if i == selected: draw_polyline(PackedVector2Array([poly[0],poly[1],poly[2],poly[0]]),Color(CYAN,pulse),3,true)
		var rod_installed: bool = stage != 0 or i in model.run.step.placed
		if rod_installed: _rod(center,points[i])
		else: draw_dashed_line(center,points[i],Color(CYAN,.75),2,8,true)
		var selected_here: bool = i == selected and stage in [0,1]
		draw_circle(points[i],12,NAVY)
		draw_circle(points[i],8,GOLD if rod_installed else CYAN)
		if selected_here: draw_arc(points[i],21,-PI*.7,PI*.7,24,Color(CYAN,pulse),3,true)
		if stage == 4 or (stage == 1 and i in model.run.step.tied):
			for wrap in 3: draw_line(points[i]+Vector2(-7,-5+wrap*4),points[i]+Vector2(7,-3+wrap*4),PAPER,2,true)
		if stage in [0,2,1]: draw_string(Hud.font(true),points[i]+Vector2(17,-13),str(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,16,PAPER)
	_diamond(center,Vector2(16,21),CYAN if stage == 4 else GOLD,2)
	if stage == 4:
		draw_line(Vector2(194,493),center,CYAN,3,true)
		for r in 3: _diamond(center,Vector2(23+r*10,29+r*12),Color(CYAN,.6-float(r)*.15),2)
		_diamond(center,Vector2(10,14),PAPER,3)
	if dragging:
		if stage == 0: _rod(cursor-Vector2(0,50),cursor+Vector2(0,50),11)
		elif stage == 2:
			var tri: PackedVector2Array = g.paper[selected]
			var shifted := PackedVector2Array()
			for point in tri: shifted.append((point-g.paper_centers[selected])*.55+cursor)
			draw_colored_polygon(shifted,PAPER if selected%2 == 0 else CYAN)
	_draw_interface()
	if paused or storage_blocked:
		draw_rect(Rect2(Vector2.ZERO,CANVAS),Color(NAVY,.8))
		Ink.plate(self,Rect2(414,244,452,214),NAVY,CYAN,18)
		draw_string(Hud.display(),Vector2(450,292),"Montagem pausada",HORIZONTAL_ALIGNMENT_LEFT,-1,29,PAPER)
		draw_string(Hud.font(),Vector2(450,332),"Tentar salvar novamente" if storage_blocked else "Seu progresso foi preservado.",HORIZONTAL_ALIGNMENT_LEFT,-1,20,PAPER)
	draw_set_transform(Vector2.ZERO)

func _draw_interface() -> void:
	var stage: int = model.run.stage
	var phase: int = model.visible_stage()
	Ink.plate(self,Rect2(24,24,322,72),NAVY,CYAN,15)
	draw_string(Hud.display(),Vector2(46,57),"%d/3 · %s" % [phase+1,["VARETAS","PAPÉIS","LINHA E ALMA"][phase]],HORIZONTAL_ALIGNMENT_LEFT,-1,25,PAPER)
	draw_string(Hud.font(),Vector2(46,82),"Linha %d · Papel %d" % [model.run.materials.linha,model.run.materials.folha],HORIZONTAL_ALIGNMENT_LEFT,-1,17,CYAN)
	Ink.plate(self,Rect2(370,24,810,72),PAPER,CYAN,15)
	for i in 3: _diamond(Vector2(42+i*34,119),Vector2(8,8),CYAN if i <= phase else Color("3f5a70"),2)
	Ink.plate(self,Rect2(24,166,250,260),NAVY,CYAN,14)
	draw_string(Hud.display(),Vector2(44,202),"OFICINA ALMÁTICA",HORIZONTAL_ALIGNMENT_LEFT,-1,22,PAPER)
	draw_string(Hud.font(),Vector2(45,411),"OAKCRAFT TECH",HORIZONTAL_ALIGNMENT_LEFT,-1,15,CYAN)
	Ink.plate(self,Rect2(930,162,326,424),NAVY,CYAN,16)
	draw_string(Hud.display(),Vector2(950,198),{0:"VARETAS",2:"RECORTES",1:"APOIOS DA LINHA",4:"CONEXÃO DA ALMA",5:"ELO FORMADO"}[stage],HORIZONTAL_ALIGNMENT_LEFT,-1,24,PAPER)
	if stage == 4:
		_diamond(Vector2(1090,350),Vector2(67,91),CYAN,3)
		_diamond(Vector2(1090,350),Vector2(43,60),Color(CYAN,.4),2)
		draw_string(Hud.font(true),Vector2(977,492),"Segure. Sinta o pulso.",HORIZONTAL_ALIGNMENT_LEFT,-1,20,PAPER)
	if stage in [1,4]:
		var fill: float = model.run.step.fill
		var band: Array = model.run.step.windows[selected] if stage == 1 else [.4,.92]
		Ink.plate(self,Rect2(362,583,526,42),NAVY,CYAN,10)
		draw_rect(Rect2(374+502*float(band[0]),592,502*float(band[1]-band[0]),22),Color("288e9a"))
		if stage == 4: draw_rect(Rect2(374+502*.86,592,502*.06,22),GOLD)
		draw_line(Vector2(374+502*fill,585),Vector2(374+502*fill,622),PAPER,4,true)
		draw_string(Hud.font(),Vector2(375,573),"Tensão do nó" if stage == 1 else "Pulso do Elo",HORIZONTAL_ALIGNMENT_LEFT,-1,18,PAPER)
	if feedback_age < .7 and feedback_success:
		draw_string(Hud.display(),Vector2(770,533),"ENCAIXOU!",HORIZONTAL_ALIGNMENT_LEFT,-1,24,GOLD)
	if staging_time > 0:
		Ink.plate(self,Rect2(440,508,400,54),NAVY,CYAN,13)
		draw_string(Hud.font(true),Vector2(461,542),{0:"Projetando a armação",2:"Preparando os recortes",1:"Preparando a linha",4:"Conectando o Carretel",5:"Elo formado"}[stage],HORIZONTAL_ALIGNMENT_LEFT,-1,21,PAPER)
