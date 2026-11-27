extends "res://scripts/campaign/hud_carretel_kit.gd"

const Duel = preload("res://scripts/campaign/professor_line_duel.gd")
const Battler = preload("res://scripts/campaign/turn_battler.gd")
signal finish_requested
signal leave_requested
var model := Duel.new()
var partner_name := "Rabbito"
var reduced_motion := false
var paused := false:
	set(value):
		paused = value
		if animation and animation.is_valid():
			if paused: animation.pause()
			else: animation.play()
		for actor in actors: actor.set_process(not paused)
		if not paused and not resolving and not buttons.is_empty(): buttons[0].grab_focus()
var resolving := false
var buttons: Array[Button] = []
var lines: Array[Line2D] = []
var actors: Array[TextureRect] = []
var status: Label
var intent: Label
var report: Label
var animation: Tween

func is_practice() -> bool:
	return true

func suspend_actions() -> void:
	paused = true

func _ready() -> void:
	super()
	var sky := texture(preload("res://assets/campaign/rooftop-arena-wide-v2.png"),Rect2(Vector2.ZERO,SIZE))
	sky.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	for i in 2:
		var line := Line2D.new()
		line.width = 4
		line.default_color = CYAN if i == 0 else Color("fc854d")
		canvas.add_child(line)
		lines.append(line)
	for i in 2:
		var actor := Battler.new()
		var id := "rabbito" if i == 0 else "nozinho"
		actor.configure(load("res://assets/campaign/turn-battlers/"+id+".png"), i == 0, id)
		canvas.add_child(actor)
		place(actor,Rect2(actor_position(i),Vector2(192,192)))
		actors.append(actor)
	panel(Rect2(24,18,515,71))
	label(partner_name+"  ×  Nozinho",Rect2(48,31,468,46),30,WHITE,true)
	panel(Rect2(688,18,568,71))
	status = label("",Rect2(716,39,524,37),23,CYAN,true)
	panel(Rect2(24,493,1232,205))
	intent = label("",Rect2(52,507,1176,37),24,WHITE,true)
	report = label("",Rect2(52,550,1176,40),20,MUTED)
	for i in 3:
		var button := card("",Rect2(46+i*399,605,385,62),null,true)
		button.pressed.connect(choose.bind(i))
		buttons.append(button)
	refresh()
	buttons[0].grab_focus()
	update_lines()

func actor_position(i: int) -> Vector2:
	var left := model.crossed if i == 1 else not model.crossed
	var height := 196 if i == 0 else 151
	if i == 0 and model.high: height -= 62
	if i == 1 and model.exposed: height += 100
	return Vector2(340 if left else 745,height)

func update_lines() -> void:
	for i in 2:
		var start := Vector2(165 if i == 0 else 1120,490)
		var end := actors[i].position+Vector2(96,112)
		var points := PackedVector2Array()
		var slack := 32.0 if i == 0 and model.exposed else 10.0
		for segment in 13:
			var t := segment / 12.0
			points.append(start.lerp(end,t) + Vector2.DOWN * (4*t*(1-t)*slack))
		lines[i].points = points
		actors[i].flip_h = actors[0].position.x > actors[1].position.x

func refresh() -> void:
	status.text = "Turno %d    Vento %s    ·    %s" % [model.round_no, "→" if model.wind_right() else "←", "Linhas cruzadas" if model.crossed else "Voo livre"]
	intent.text = model.intent() if model.outcome.is_empty() else ("Vitória" if model.outcome == "won" else "Linha cortada")
	report.text = model.report
	var choices := model.actions()
	for i in buttons.size():
		var b := buttons[i]
		b.visible = i < choices.size() or (i == 0 and not model.outcome.is_empty())
		b.disabled = resolving
		if i < choices.size():
			b.text = Duel.TITLES[choices[i]]
			b.tooltip_text = Duel.HINTS[choices[i]]
		elif b.visible:
			b.text = "Voltar ao ateliê" if model.outcome == "won" else "Tentar novamente"
			b.tooltip_text = b.text

func choose(index: int) -> void:
	if paused or resolving: return
	if not model.outcome.is_empty():
		if index == 0: finish_requested.emit()
		return
	var choices := model.actions()
	if index < 0 or index >= choices.size(): return
	var action: String = choices[index]
	model.resolve(action)
	resolving = true
	refresh()
	actors[0].play_pose(1)
	actors[1].play_pose(2 if model.exposed or model.outcome == "won" else 1)
	animation = create_tween().set_parallel(true)
	for i in 2:
		var dest := actor_position(i)
		var lost := model.outcome == ("lost" if i == 0 else "won")
		if lost:
			dest.y += 100
			lines[i].hide()
		var duration := .12 if reduced_motion else .5
		if i == 0 and action == "jump" and not reduced_motion:
			var apex := actors[i].position.lerp(dest,.5) - Vector2(0,82)
			animation.tween_property(actors[i],"position",apex,duration*.5).set_trans(Tween.TRANS_SINE)
			animation.tween_property(actors[i],"position",dest,duration*.5).from(apex).set_delay(duration*.5).set_trans(Tween.TRANS_SINE)
		else:
			animation.tween_property(actors[i],"position",dest,duration).set_trans(Tween.TRANS_SINE)
	animation.chain().tween_callback(finish_motion)

func finish_motion() -> void:
	resolving = false
	refresh()
	if not paused: buttons[0].grab_focus()

func _process(_delta: float) -> void:
	if lines.size() == 2 and actors.size() == 2: update_lines()
