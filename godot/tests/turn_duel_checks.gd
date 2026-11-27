extends SceneTree
const Duel = preload("res://scripts/campaign/turn_duel.gd")
const View = preload("res://scripts/campaign/turn_duel_view.gd")
var errors := 0
var checks := 0

func check(value: bool, note: String) -> void:
	checks += 1
	if not value:
		errors += 1
		printerr("FAIL ",note)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var ids := {}
	var names := {}
	for entry in Duel.dex.entries:
		var c := Duel.creature(entry.id)
		check(Duel.TYPE.has(c.type) and Duel.LINE.has(c.lineage),entry.id)
		var sigs: Array = c.moves.filter(func(m):return m.id.begins_with("signature/"))
		check(sigs.size()==1 and sigs[0].id=="signature/"+entry.id and not ids.has(sigs[0].id) and not names.has(sigs[0].name),entry.id+" signature")
		ids[sigs[0].id] = true
		names[sigs[0].name] = true
	for sample in [["Fogo","Gelo","Draconídea",1.0],["Fogo","Gelo","Bestial",1.5],["Fogo","Água","Draconídea",.25],["Elétrico","Água","Abissal",2.0]]:
		check(Duel.affinity(sample[0],{"type":sample[1],"lineage":sample[2]})==sample[3],"affinity")
	var view := View.new()
	root.add_child(view)
	view.begin()
	var d = view.model
	check(d.teams.size()==2 and d.pa==2,"team setup")
	for menu in ["commands","moves","bag","target","swap","guard"]:
		view.mode=menu
		view.target_item="potion"
		view.render()
		for button in view.buttons:
			check(not button.get_rect().intersects(view.bodies[0].get_rect()),menu+" keeps partner visible")
	d.teams[0][1].hp=0
	d.fighter(0).hp=20
	check(d.use_item("potion",0) and d.fighter(0).hp==50 and d.pa==1,"heal")
	check(not d.use_item("revive",1) and d.bag.revive==1,"no charge for invalid use")
	d.end_turn()
	d.end_turn()
	check(d.use_item("revive",1) and d.teams[0][1].hp==25 and d.active[0]==0,"revive reserve")
	d.end_turn()
	check(d.swap(1) and d.side==1,"paid swap")
	for i in 400:
		if d.winner>=0: break
		if d.side==1: d.rival_play()
		else: d.attack(0)
	check(d.winner>=0 and not d.guard() and not d.use_item("energy",0),"terminal")
	view.render()
	for sample in [["forest","Fogo","element/Fogo/0","burn_flower"],["forest","Terra","element/Terra/0","spores"],["forest","Natureza","element/Natureza/0","spores"],["ice","Fogo","element/Fogo/0","melt"],["ice","Terra","element/quake","fall"]]:
		d.start(view.squad,view.RIVALS,[],sample[0])
		var target: Dictionary=d.fighter(1)
		var who: Dictionary=d.fighter(0)
		check(not d.attack(0,true) and d.pa==2,"incompatible attack preserves object and PA")
		who.moves[0]=Duel.move(sample[2],"Teste",sample[1],1,23)
		view.mode="moves"
		view.choose_move(0)
		check(view.mode=="aim" and d.pa==2,"choose target before paying")
		view.mark_target(true)
		var marker = view.canvas.get_node("TargetMarker")
		check(marker.on_field and marker.position==view.canvas.get_node("FieldObject").get_rect().get_center(),"object focus tracks world prop")
		view.mark_target(false)
		check(not marker.on_field and marker.position==view.bodies[1].get_rect().get_center(),"direct focus tracks rival")
		check(d.attack(0,true) and d.presentation.effect==sample[3] and d.pa==1,"field reaction")
		check(d.field_trace==sample[3],"reaction keeps its own visible remnant")
		check(target.poison==(2 if sample[3]=="spores" else 0),"spore status")
		check(target.hp==(68 if sample[3]=="fall" else 100),"field damage")
		check(not d.attack(0,true) and d.pa==1,"spent field object")
	var events: Array = []
	d.passive_triggered.connect(func(team,actor_name,title,outcome): events.append([team,actor_name,title,outcome]))
	d.start(["basica","nozinho","chaspiral"],["rexal","casulim","mata"],[])
	check(events.size()==1 and events[0][2]=="Corrente Favorável","automatic entry passive")
	events.clear()
	Duel.predicted_damage(d.fighter(0).moves[0],d.fighter(0),d.fighter(1))
	check(events.is_empty(),"hover preview emits no passive")
	d.attack(0)
	check(events.size()==1 and events[0][0]==1 and events[0][2]=="Casca Antiga","hit triggers defensive passive")
	events.clear()
	d.start(["chaspiral","nozinho","basica"],["rexal","casulim","mata"],[])
	d.guard()
	check(events.is_empty(),"full health guard is silent")
	d.fighter(0).hp=98
	d.guard()
	check(events.size()==1 and events[0][3]=="+2 PV","guard reports actual healing")
	print("TURN DUEL ",checks," checks; ",errors," failures")
	quit(int(errors>0))
