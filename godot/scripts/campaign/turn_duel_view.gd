extends "res://scripts/campaign/hud_carretel_kit.gd"

signal closed
const Duel = preload("res://scripts/campaign/turn_duel.gd")
const DuelSound = preload("res://scripts/campaign/sound_director.gd")
const Follow = preload("res://scripts/campaign/companion_follow.gd")
const Ink = preload("res://scripts/campaign/battle_ink.gd")
const RIVALS := ["nozinho","lacertubo","trinca-brasas"]
var kits := [[],[],[]]
var squad := ["rabbito","azulao","mata"]
var pack := ["potion","antidote","revive"]
var model := Duel.new()
var content: Dictionary
var arena_id := "forest"
var selected_move := -1
var mode := "setup"
var presenting := false
var bodies: Array[TextureRect] = []
var show_attack_fx := true
var health_labels: Array[Label] = []
var health_fills: Array[ColorRect] = []
var health_shown: Array[int] = []
var pa_label: Label
var technique_hint: Label
var target_item := ""
var buttons: Array[Button] = []
var passive_lanes: Array[VBoxContainer] = []

func _ready() -> void:
	super()
	for team in 2:
		var lane := VBoxContainer.new()
		canvas.add_child(lane)
		lane.position=Vector2(371 if team==0 else 648,130)
		lane.size.x=260
		lane.mouse_filter=MOUSE_FILTER_IGNORE
		lane.z_index=3
		passive_lanes.append(lane)
	model.passive_triggered.connect(show_passive)
	content = JSON.parse_string(FileAccess.get_file_as_string("res://assets/campaign/content.json"))
	render()

func option_button(values: Array, initial: String, rect: Rect2, items: bool, changed: Callable) -> void:
	var picker := OptionButton.new()
	canvas.add_child(picker)
	place(picker,rect)
	picker.fit_to_longest_item = false
	for id in values:
		var title: String = Duel.ITEMS[id][0] if items else Duel.names[id]
		picker.add_item(title)
	picker.select(values.find(initial))
	picker.item_selected.connect(func(i): changed.call(values[i]))
	buttons.append(picker)

func action(title: String, rect: Rect2, callback: Callable, available := true) -> Button:
	var btn := card(title,rect,null,true)
	btn.compact_font_size = 20
	btn.disabled = not available
	btn.pressed.connect(callback)
	buttons.append(btn)
	return btn

func render() -> void:
	buttons.clear()
	var idle_phases := {}
	for team in bodies.size():
		var body = bodies[team]
		idle_phases[[team,body.species]] = body.idle_time
	bodies.clear()
	for child in canvas.get_children():
		if child is VBoxContainer and child in passive_lanes:
			if mode=="setup":
				for notice in child.get_children(): notice.queue_free()
			continue
		canvas.remove_child(child)
		child.queue_free()
	if mode=="setup":
		header("DUELO POR TURNOS","Monte sua equipe para enfrentar o Sr. Assis.",menu_icon("team",true))
		panel(Rect2(32,115,1216,474),"PREPARAÇÃO")
		var ids: Array = []
		Duel.creature("rabbito")
		for entry in Duel.dex.entries: ids.append(entry.id)
		for slot in 3:
			var x := 60+slot*400
			label("Parceiro %d"%[slot+1],Rect2(x,180,355,35),22)
			option_button(ids,squad[slot],Rect2(x,217,355,45),false,change_partner.bind(slot))
			var pool := Duel.learnset(squad[slot])
			if kits[slot].is_empty():
				for i in 3: kits[slot].append(pool[i].id)
			for i in 3:
				var picker := OptionButton.new()
				canvas.add_child(picker)
				picker.fit_to_longest_item=false
				place(picker,Rect2(x,272+i*48,355,41))
				for technique in pool:
					picker.add_item("%s · %d PA" % [technique.name,technique.cost])
					var index := picker.item_count-1
					picker.set_item_disabled(index,technique.id in kits[slot] and technique.id!=kits[slot][i])
					if technique.id==kits[slot][i]: picker.select(index)
				picker.item_selected.connect(change_technique.bind(slot,i,pool))
				buttons.append(picker)
			var partner := Duel.creature(squad[slot])
			label("Assinatura fixa · "+partner.moves.back().name,Rect2(x,420,355,34),17,CYAN,true)
			var passive := label("Passiva · "+str(Duel.PASSIVES[partner.lineage]).get_slice(" · ",0),Rect2(x,451,355,26),16)
			passive.mouse_filter=Control.MOUSE_FILTER_PASS
			passive.tooltip_text=Duel.PASSIVES[partner.lineage]
			label("Item %d"%[slot+1],Rect2(x,481,355,35),22)
			option_button(Duel.ITEMS.keys(),pack[slot],Rect2(x,521,355,48),true,func(id): pack[slot]=id)
		var arena_picker := OptionButton.new()
		canvas.add_child(arena_picker)
		place(arena_picker,Rect2(402,605,370,66))
		arena_picker.add_item("Arena · Clareira")
		arena_picker.add_item("Arena · Gruta gelada")
		arena_picker.select(1 if arena_id=="ice" else 0)
		arena_picker.item_selected.connect(func(i): arena_id="ice" if i==1 else "forest")
		buttons.append(arena_picker)
		action("Iniciar duelo",Rect2(890,605,358,66),begin)
		action("Voltar ao título",Rect2(32,605,285,66),func():closed.emit())
	else:
		battle_screen(idle_phases)
	for btn in buttons:
		if not btn.disabled:
			Hud.focus_later(btn)
			break

func show_passive(team: int, actor_name: String, title: String, outcome: String) -> void:
	var lane := passive_lanes[team]
	var card := PanelContainer.new()
	card.mouse_filter=MOUSE_FILTER_IGNORE
	var skin := StyleBoxFlat.new()
	skin.bg_color=Color("09233af5")
	skin.border_color=CYAN if team==0 else Color("ffca78")
	skin.border_width_left=3
	skin.content_margin_left=10
	skin.content_margin_top=3
	skin.content_margin_bottom=3
	card.add_theme_stylebox_override("panel",skin)
	var caption := Label.new()
	caption.mouse_filter=MOUSE_FILTER_IGNORE
	caption.add_theme_font_override("font",Hud.font(true))
	caption.add_theme_font_size_override("font_size",16)
	caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	caption.text="%s · %s\n%s" % [actor_name,title,outcome]
	card.add_child(caption)
	lane.add_child(card)
	var fade := card.create_tween()
	fade.tween_interval(1.6)
	fade.tween_property(card,"modulate:a",0.0,.22)
	fade.tween_callback(card.queue_free)

func change_partner(id: String, slot: int) -> void:
	squad[slot]=id
	kits[slot].clear()
	render()

func change_technique(index: int, slot: int, position_in_kit: int, pool: Array) -> void:
	kits[slot][position_in_kit]=pool[index].id
	render()

func begin() -> void:
	if model.start(squad,RIVALS,pack,arena_id):
		for slot in 3: model.equip(slot,kits[slot])
		mode = "commands"
		render()

func portrait(id: String) -> Texture2D:
	var key := Follow.combat_art_id(id)
	if content.combat.has(key):
		return Ink.portrait(load("res://assets/campaign/"+content.combat[key].image),key)
	return Follow.overworld_portrait(id)

const ART := "res://assets/ui/turn-duel/"
var face_index: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ART+"faces.json"))

func duel_plate(key: String, rect: Rect2, mirror := false) -> TextureRect:
	var view := texture(load(ART+key+".svg"),rect)
	view.stretch_mode = TextureRect.STRETCH_SCALE
	view.flip_h = mirror
	return view

func face(id: String, rect: Rect2, mirror: bool) -> TextureRect:
	var idx := int(face_index[id])
	var crop := AtlasTexture.new()
	crop.atlas = preload("res://assets/ui/turn-duel/faces.png")
	crop.region = Rect2((idx%16)*128,floori(idx/16.0)*128,128,128)
	crop.filter_clip = true
	var view := texture(crop,rect)
	view.flip_h = mirror
	return view

func meter(rect: Rect2, ratio: float, color: Color) -> ColorRect:
	var result: ColorRect
	for fill in [false,true]:
		var bar := ColorRect.new()
		canvas.add_child(bar)
		bar.mouse_filter = MOUSE_FILTER_IGNORE
		bar.color = color if fill else DEEP
		bar.position = rect.position
		bar.size = Vector2(rect.size.x*(clampf(ratio,0,1) if fill else 1.0),rect.size.y)
		result=bar
	return result

func centered(title: String, rect: Rect2, px: int, tint := WHITE) -> Label:
	var node := label(title,rect,px,tint,true)
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return node

func fighter_panel(team: int) -> void:
	var who := model.fighter(team)
	var rival := team==1
	var x := 886 if rival else 0
	duel_plate("status",Rect2(x,16,394,110),rival)
	var fx := 1142 if rival else 4
	duel_plate("face",Rect2(fx,5,134,118),rival)
	face(who.id,Rect2(fx+6,8,118,110),rival)
	var tx := 953 if rival else 146
	var name_tag := label(who.name,Rect2(tx,18,142,29),22,WHITE,true)
	name_tag.tooltip_text = who.lineage
	label(who.type,Rect2(tx+133,24,61,22),13,CYAN,true)
	label("PV",Rect2(tx,57,29,21),15,CYAN,true)
	health_labels.append(label("%d / %d"%[who.hp,who.max_hp],Rect2(tx+30,57,136,21),16,WHITE,true))
	health_shown.append(who.hp)
	health_fills.append(meter(Rect2(tx+2,84,184,9),float(who.hp)/who.max_hp,Color("57ef9b")))
	var count := 0
	for slot in model.teams[team].size():
		if slot==model.active[team]: continue
		var member: Dictionary = model.teams[team][slot]
		var rx := 1165-count*59 if rival else 28+count*59
		duel_plate("move",Rect2(rx,131,59,39),rival)
		var mini := face(member.id,Rect2(rx+9,132,41,36),rival)
		if member.hp<=0: mini.modulate = Color.GRAY
		count+=1
	var states := active_states(who)
	if not states.is_empty():
		var status_text := " · ".join(states.values())
		duel_plate("chip",Rect2(x+41,171,312,39))
		var status := centered(status_text,Rect2(x+49,175,296,31),15)
		status.mouse_filter = MOUSE_FILTER_STOP
		status.tooltip_text = status_text

func active_states(who: Dictionary) -> Dictionary:
	var states := {}
	if who.shield: states.shield="Proteção"
	if who.mark: states.mark="Marcado"
	if who.lift: states.lift="Vantagem aérea"
	if who.burn>0: states.burn="Queimadura %dT"%who.burn
	if who.regen>0: states.regen="Regeneração %dT"%who.regen
	if who.weaken: states.weaken="Fraqueza"
	if who.interfered: states.interfered="Interferência"
	if who.soaked: states.soaked="Encharcado"
	if who.poison > 0: states.poison = "Veneno · %d" % who.poison
	if who.counter: states.counter="Contra-ataque"
	return states

func ground_shadow(center: Vector2, radius: float) -> TextureRect:
	var fade := Gradient.new()
	fade.colors=PackedColorArray([Color(.04,.08,.18,.48),Color(.04,.08,.18,0)])
	var ellipse := GradientTexture2D.new()
	ellipse.gradient=fade
	ellipse.fill=GradientTexture2D.FILL_RADIAL
	ellipse.fill_from=Vector2(.5,.5)
	ellipse.fill_to=Vector2(1,.5)
	var decal := texture(ellipse,Rect2(center-Vector2(radius,17),Vector2(radius*2,34)))
	decal.stretch_mode=TextureRect.STRETCH_SCALE
	return decal

func dock_button(title: String, detail: String, rect: Rect2, icon: String, callback: Callable, available := true, cost := 0, selected := false, secondary := false) -> Button:
	var normal_skin := "ink-focus" if selected else ("ink-quiet" if secondary else "ink-command")
	var base := duel_plate(normal_skin,rect)
	var icon_size := 31 if cost>0 else 29
	texture(load(ART+icon+".svg"),Rect2(rect.position+Vector2(14,rect.size.y*.5-icon_size*.5),Vector2.ONE*icon_size))
	var left := maxi(44,roundi(rect.size.x*.23))
	var width := rect.size.x-left-12
	var ty: float = rect.position.y + (4 if detail!="" else (rect.size.y-27)*.5)
	label(title,Rect2(rect.position.x+left,ty,width-(48 if cost else 0),27),16 if cost else 18,WHITE,true)
	if detail!="":
		label(detail,Rect2(rect.position.x+left,rect.end.y-27,width-(48 if cost else 0),24),13,MUTED)
	if cost:
		label("%d PA"%cost,Rect2(rect.end.x-57,rect.end.y-24,48,20),15,Color("ffcf75") if cost==2 else CYAN,true)
	var btn := Button.new()
	btn.set_meta("recorte_decorated",true)
	for state in ["normal","hover","pressed","focus","disabled"]:
		btn.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	canvas.add_child(btn)
	place(btn,rect)
	btn.flat = true
	btn.disabled = not available
	btn.accessibility_name = title+" "+detail
	btn.tooltip_text = title
	btn.pressed.connect(callback)
	if not available: base.modulate = Color("73849b")
	var refresh_skin := func():
		var highlighted := not btn.disabled and (btn.has_focus() or btn.is_hovered())
		base.texture = load(ART+("ink-focus" if highlighted else normal_skin)+".svg")
	btn.focus_entered.connect(refresh_skin)
	btn.focus_exited.connect(refresh_skin)
	btn.mouse_entered.connect(refresh_skin)
	btn.mouse_exited.connect(refresh_skin)
	buttons.append(btn)
	return btn

const REMNANTS := {
	"burn_flower":preload("res://assets/ui/turn-duel/calice-queimado.png"),
	"spores":preload("res://assets/ui/turn-duel/calice-aberto.png"),
	"melt":preload("res://assets/ui/turn-duel/encaixe-gelo.png"),
	"fall":preload("res://assets/ui/turn-duel/encaixe-gelo.png")
}

func mark_target(field: bool) -> void:
	if presenting or mode!="aim": return
	var marker := canvas.get_node_or_null("TargetMarker") as Node2D
	if marker==null: return
	var actor := bodies[1].get_rect()
	var prop := canvas.get_node("FieldObject") as TextureRect
	marker.position=prop.get_rect().get_center() if field else actor.get_center()
	marker.set("on_field",field)
	marker.queue_redraw()

func battle_screen(idle_phases: Dictionary = {}) -> void:
	health_labels.clear()
	health_fills.clear()
	health_shown.clear()
	var arena := texture(preload("res://assets/ui/turn-duel/gruta-gelada.png") if arena_id=="ice" else preload("res://assets/ui/turn-duel/clareira.png"),Rect2(0,0,1280,720))
	arena.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if not model.field_object.is_empty() or not model.field_trace.is_empty():
		var ice := arena_id=="ice"
		var prop := texture(preload("res://assets/ui/turn-duel/estalactite.svg") if ice else preload("res://assets/ui/turn-duel/flor-esporos.png"),Rect2(752,151,40,68) if ice else Rect2(764,338,54,54))
		prop.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		prop.name="FieldObject"
		if model.field_object.is_empty(): prop.texture=REMNANTS[model.field_trace]
		prop.mouse_filter=MOUSE_FILTER_IGNORE

	for team in 2:
		var who := model.fighter(team)
		var body_rect := Rect2(0,225,450,450) if team==0 else Rect2(844,150,232,232)
		if team==1 and arena_id=="ice": body_rect.position+=Vector2(-28,8)
		if who.id=="trinca-brasas":
			body_rect=Rect2(body_rect.position+Vector2(28,43),body_rect.size-Vector2(56,43))
		var extent := minf(body_rect.size.x,body_rect.size.y)
		var contact := body_rect.get_center() + Vector2.DOWN * extent * (181.0 / 192.0 - 0.5)
		var floor_mark := ground_shadow(contact,extent * .28)
		if team == 1: canvas.move_child(floor_mark, bodies[0].get_index())
		var body := preload("res://scripts/campaign/turn_battler.gd").new()
		canvas.add_child(body)
		place(body,body_rect)
		body.shadow = floor_mark
		body.configure(load("res://assets/campaign/turn-battlers/%s.png" % who.id),team==0,who.id,idle_phases.get([team,who.id],0.0))
		bodies.append(body)
		if who.hp==0: body.modulate=Color(1,1,1,.25)
		body.set_process(who.hp>0)
		body.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for team in 2: fighter_panel(team)
	duel_plate("round",Rect2(545,9,190,87))
	centered("RODADA %02d"%model.round_no,Rect2(549,11,182,33),23)
	centered("Sua vez" if model.side==0 else "Vez do rival",Rect2(553,44,174,23),17)
	pa_label=centered("%s · %d PA"%["●".repeat(model.pa)+"○".repeat(2-model.pa),model.pa],Rect2(554,67,172,24),18,CYAN)
	var expanded := mode!="commands" and model.side==0
	var dock_top := 470 if expanded else 590
	panel(Rect2(462,dock_top,818,720-dock_top))
	var prompts := {"moves":"Escolha um ataque","guard":"Defender reduz o próximo golpe pela metade e zera a tensão.","bag":"Escolha um item","target":"Quem vai receber o item?","swap":"Escolha quem entra em campo"}
	technique_hint=centered(prompts.get(mode,"Escolha uma ação") if model.side==0 else "Vez do rival",Rect2(478,dock_top+4,785,36),18)
	if model.winner>=0:
		panel(Rect2(382,253,516,153))
		centered("Vitória de Kael!" if model.winner==0 else "Vitória do Sr. Assis",Rect2(395,265,490,50),30)
		action("Jogar novamente",Rect2(395,335,238,48),func(): mode="setup";render())
		action("Voltar ao título",Rect2(645,335,238,48),func():closed.emit())
		return
	var player_turn := model.side==0
	if not player_turn:
		command_bar(false)
		return
	if mode=="moves":
		var who := model.fighter(0)
		var width := 396
		for i in who.moves.size():
			var m: Dictionary = who.moves[i]
			var btn := dock_button(m.name,m.type,Rect2(472+(i%2)*401,513+floori(i/2.0)*62,width,59),{"signature":"signature","species":"species","lineage":"lineage"}.get(m.id.get_slice("/",0),"line"),choose_move.bind(i),player_turn and model.pa>=m.cost,m.cost)
			var effect: String = Duel.Techniques.DESCRIPTIONS.get(m.effect,"")
			btn.tooltip_text = "%s · %d PA" % [m.name,m.cost]
			if m.power>0:
				var target := model.fighter(1)
				var preview := Duel.predicted_damage(m,who,target)
				btn.tooltip_text += " · ∼%d PV · Afinidade ×%s" % [preview,Duel.affinity(m.type,target)]
			else:
				btn.tooltip_text += " · "+("Apoio" if m.effect in ["restore","regen","cleanse","shield","ally_shield","counter","lift"] else "Alvo rival")
			var hint := btn.tooltip_text if effect.is_empty() else btn.tooltip_text+" · "+effect
			btn.focus_entered.connect(show_hint.bind(hint,m.cost))
			btn.mouse_entered.connect(show_hint.bind(hint,m.cost))
			if not effect.is_empty(): btn.tooltip_text += "\n"+effect
	elif mode=="aim":
		var m: Dictionary=model.fighter(0).moves[selected_move]
		var reaction := model.field_reaction(m)
		technique_hint.text="%s · Escolha o alvo · %d PA" % [m.name,m.cost]
		var direct := dock_button(model.fighter(1).name,"Golpe direto",Rect2(472,533,396,78),"attack",func():act(model.attack.bind(selected_move)))
		var object := dock_button(Duel.OBJECT_NAMES[model.field_object],Duel.REACTIONS[reaction],Rect2(873,533,396,78),"line",func():act(model.attack.bind(selected_move,true)))
		var marker := preload("res://scripts/campaign/turn_target_marker.gd").new()
		canvas.add_child(marker)
		marker.name="TargetMarker"
		for button: Button in [direct,object]:
			button.focus_entered.connect(mark_target.bind(button==object))
			button.mouse_entered.connect(mark_target.bind(button==object))
		mark_target(false)

	elif mode=="guard":
		dock_button("Armar defesa","1 PA",Rect2(668,533,396,78),"guard",func():act(model.guard))
	elif mode=="bag":
		var i := 0
		for id in model.bag:
			var item: Array = Duel.ITEMS[id]
			var valid := false
			for slot in 3: valid = valid or model.can_item(id,slot)
			var btn := dock_button(item[0],"×%d · %d PA"%[model.bag[id],item[1]],Rect2(472+i*267,533,262,78),"bag",func():target_item=id;mode="target";render(),valid)
			btn.tooltip_text=item[2]
			i+=1
	elif mode in ["swap","target"]:
		for i in 3:
			var member: Dictionary = model.teams[0][i]
			var valid: bool = model.can_item(target_item,i) if mode=="target" else member.hp>0 and model.active[0]!=i
			dock_button(member.name,"%d PV"%member.hp,Rect2(472+i*267,533,262,78),"team",select_slot.bind(i),valid)

	command_bar(not presenting)

func command_bar(enabled: bool) -> void:
	var remaining := 0
	for amount in model.bag.values(): remaining+=int(amount)
	var entries := [
		["Atacar","moves","attack",true],["Itens","bag","bag",remaining>0],
		["Equipe","swap","team",model.pa==2],["Defender","guard","guard",true]]
	for i in entries.size():
		var entry: Array = entries[i]
		var tab: String = entry[1]
		var rect := Rect2(472+i*200,650,196,59)
		var selected := mode==tab or (mode=="target" and tab=="bag") or (mode=="aim" and tab=="moves")
		var button := dock_button(entry[0],"",rect,entry[2],select_command.bind(tab),enabled and entry[3],0,selected,false)
		if tab=="swap": button.tooltip_text="Trocar parceiro · 2 PA"
		if tab=="bag": button.tooltip_text="%d itens disponíveis"%remaining

func select_command(tab: String) -> void:
	if presenting or model.side!=0: return
	mode=tab
	render()

func show_hint(detail: String, cost: int) -> void:
	if presenting: return
	technique_hint.text=detail
	pa_label.text="%s%s%s · %d PA" % ["◐".repeat(cost),"●".repeat(maxi(0,model.pa-cost)),"○".repeat(2-model.pa),model.pa]

func select_slot(slot: int) -> void:
	if mode=="swap": act(model.swap.bind(slot))
	else: act(model.use_item.bind(target_item,slot))

func choose_move(index: int) -> void:
	if presenting or model.side!=0: return
	if model.field_reaction(model.fighter(0).moves[index]).is_empty():
		act(model.attack.bind(index))
	else:
		selected_move=index
		mode="aim"
		render()

func act(command: Callable) -> void:
	if presenting or model.side!=0: return
	model.presentation.clear()
	if command.call(): resolve()

func play_effect() -> void:
	if model.presentation.is_empty(): return
	var data: Dictionary = model.presentation
	technique_hint.text=data.name
	var source = bodies[int(data.source)]
	var fx := preload("res://scripts/campaign/turn_duel_fx.gd").new()
	var target = bodies[int(data.team)]
	var target_center: Vector2 = target.get_rect().get_center()
	var rasante: bool = data.signature and source.species == "azulao" and not data.get("field_hit",false) and data.source != data.team
	if data.get("field_hit",false):
		source.call("play_pose",1)
		var bloom := canvas.get_node_or_null("FieldObject") as TextureRect
		var marker := canvas.get_node_or_null("TargetMarker") as Node2D
		if marker: marker.hide()
		if bloom:
			var origin := bloom.get_rect().get_center()
			fx.spore_origin=origin-target_center
			var motion := bloom.create_tween()
			match str(data.effect):
				"fall":
					DuelSound.cue(self,"battle.field_fissure")
					bloom.texture=preload("res://assets/ui/turn-duel/gelo-rachado.png")
					var stump := texture(REMNANTS.fall,bloom.get_rect())
					stump.mouse_filter=MOUSE_FILTER_IGNORE
					bloom.z_index=1
					motion.tween_property(bloom,"position:x",bloom.position.x+3,.07)
					motion.tween_property(bloom,"position:x",bloom.position.x-3,.09)
					motion.tween_property(bloom,"position",target_center-bloom.size*.5,.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				"melt":
					DuelSound.cue(self,"battle.field_melt")
					target_center=origin
					motion.tween_property(bloom,"modulate",Color("b8ffff"),.12)
					motion.tween_property(bloom,"scale:y",.16,.32)
				"spores":
					bloom.pivot_offset=bloom.size*.5
					motion.tween_property(bloom,"scale",Vector2(.9,1.16),.13)
					motion.tween_property(bloom,"scale",Vector2(1.22,.82),.12)
				"burn_flower":
					DuelSound.cue(self,"battle.field_burn_flower")
					target_center=origin
					motion.tween_property(bloom,"modulate",Color("ff9945"),.16)
					motion.tween_property(bloom,"modulate",Color("695448"),.12)
			await motion.finished
			if not is_inside_tree(): return
			if data.effect in ["fall","spores"]:
				DuelSound.cue(self,"battle.field_"+str(data.effect))
			if data.effect=="fall": bloom.hide()
			else:
				bloom.scale=Vector2.ONE
				bloom.modulate=Color.WHITE
				bloom.texture=REMNANTS[data.effect]

	else:
		var start: Vector2 = source.position
		var facing := 1.0 if data.source==0 else -1.0
		if data.signature and show_attack_fx:
			var emblem := preload("res://scripts/campaign/turn_duel_signature.gd").new()
			emblem.combatant=data.actors[int(data.source)].id
			emblem.direction=facing
			emblem.position=start+source.size*.5
			canvas.add_child(emblem)
		if rasante:
			source.start_dive(target.get_rect(), target.shadow)
			await source.made_contact
			DuelSound.cue(self,"battle.hull_hit")
		else:
			source.play_pose(1)
			var anticipation := create_tween()
			anticipation.tween_property(source,"position",start+Vector2(-15*facing,-5),.26 if data.signature else .16)
			anticipation.tween_property(source,"position",start,.16 if data.signature else .10)
			await anticipation.finished
		if not is_inside_tree(): return
	fx.element=data.element
	fx.effect=data.effect
	fx.signature=data.signature
	fx.visible=show_attack_fx
	canvas.add_child(fx)
	fx.position=target_center
	if not rasante:
		await get_tree().create_timer(.46 if data.effect=="spores" else .25).timeout
	if not is_inside_tree(): return
	var remaining_pa: int = model.pa if model.side==data.source else 0
	pa_label.text="%s · %d PA" % ["●".repeat(remaining_pa)+"○".repeat(2-remaining_pa),remaining_pa]
	for team in 2:
		var actor: Dictionary = data.actors[team]
		var change := int(actor.hp)-health_shown[team]
		var previous_states := active_states(data.before[team])
		var new_states := active_states(actor)
		var feedback := PackedStringArray()
		for state in new_states:
			if new_states[state]!=previous_states.get(state,""):
				feedback.append(new_states[state])
		if change!=0:
			feedback.insert(0,"%+d PV"%change)
		if change<0 and team!=data.source and not data.get("field_hit",false) and data.before[team].hp>actor.hp and model.poison_notice.is_empty():
			var affinity := Duel.affinity(data.element,data.before[team])
			if affinity>1.0: feedback.append("Supereficaz")
			elif affinity<1.0: feedback.append("Resistido")
		if not feedback.is_empty():
			var feedback_body := bodies[team]
			var floating := centered(" · ".join(feedback),Rect2(feedback_body.position+Vector2(10,28),Vector2(320,45)),22,Color("ffad9b") if change<0 else Color("8bffdd"))
			floating.add_theme_color_override("font_outline_color",Color("0b192a"))
			floating.add_theme_constant_override("outline_size",8)
			var drift := create_tween().set_parallel()
			drift.tween_property(floating,"position:y",floating.position.y-28,.5)
			drift.tween_property(floating,"modulate:a",0.0,.16).set_delay(.39)
		if change==0: continue
		health_shown[team]=actor.hp
		health_labels[team].text="%d / %d"%[actor.hp,actor.max_hp]
		var body := bodies[team]
		var reaction := create_tween().set_parallel()
		reaction.tween_property(health_fills[team],"size:x",184.0*actor.hp/actor.max_hp,.27)
		if change<0 and not (rasante and team==data.source):
			body.call("play_pose",2)
			var home := body.position
			body.position.x+=-16 if team==0 else 16
			reaction.tween_property(body,"position",home,.28)
			if actor.hp==0: reaction.tween_property(body,"modulate:a",.2,.32)
	await get_tree().create_timer(.56).timeout

func show_poison_tick() -> void:
	if model.poison_notice.is_empty(): return
	technique_hint.text = model.poison_notice
	model.poison_notice = ""
	await get_tree().create_timer(.78).timeout

func resolve() -> void:
	presenting=true
	for button in buttons: button.disabled=true
	await play_effect()
	if is_inside_tree(): await show_poison_tick()
	if not is_inside_tree(): return
	mode="commands"
	render()
	while model.side==1 and model.winner<0:
		await get_tree().create_timer(.65).timeout
		if not is_inside_tree(): return
		model.presentation.clear()
		model.rival_play()
		await play_effect()
		if is_inside_tree(): await show_poison_tick()
		if not is_inside_tree(): return
		render()
	presenting=false
	if model.side==0 and model.winner<0: render()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if presenting: return
		if mode in ["moves","guard","aim","bag","target","swap"]:
			mode="bag" if mode=="target" else ("moves" if mode=="aim" else "commands")
			render()
		else: closed.emit()
