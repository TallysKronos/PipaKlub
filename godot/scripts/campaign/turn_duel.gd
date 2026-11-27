extends RefCounted

signal passive_triggered(team: int, actor_name: String, title: String, outcome: String)

const Techniques = preload("res://scripts/campaign/turn_techniques.gd")

const TYPE := {
	"Fogo":[["Natureza","Gelo"],["Água","Terra"]],
	"Água":[["Fogo","Terra"],["Elétrico","Natureza"]],
	"Vento":[["Natureza","Sombra"],["Elétrico","Gelo"]],
	"Elétrico":[["Água","Vento"],["Terra","Natureza"]],
	"Terra":[["Elétrico","Fogo"],["Água","Natureza"]],
	"Gelo":[["Vento","Natureza"],["Fogo","Terra"]],
	"Natureza":[["Água","Terra"],["Fogo","Gelo","Vento"]],
	"Sombra":[["Luz","Natureza"],["Fogo","Vento"]],
	"Luz":[["Sombra","Vento"],["Terra","Natureza"]]}
# Resistência e vulnerabilidade, nessa ordem.
const LINE := {"Humanoide":["",""],"Draconídea":["Fogo",""],"Desconhecida":["",""],"Bestial":["Terra","Gelo"],"Abissal":["Água","Elétrico"],"Ancestral":["Natureza","Gelo"],"Insectoide":["Natureza","Fogo"],"Celestial":["Vento","Elétrico"],"Espectral":["Sombra","Luz"]}
const LINE_MOVES := {"Humanoide":["Finta de Comando","Luz"],"Draconídea":["Sopro de Escamas","Fogo"],"Desconhecida":["Pulso Incógnito","Sombra"],"Bestial":["Investida de Garra","Terra"],"Abissal":["Pressão das Profundezas","Água"],"Ancestral":["Impacto Fóssil","Terra"],"Insectoide":["Trama de Quitina","Natureza"],"Celestial":["Asa Ascendente","Vento"],"Espectral":["Toque do Véu","Sombra"]}
const SPECIES_MOVES := {"rabbito":["Salto de Orelha","Vento"],"nozinho":["Laçada Dupla","Terra"],"lacertubo":["Jato de Dreno","Água"]}
const SUPPORT := {
	"Fogo":["Brasa Persistente","burn","Queima por 2 turnos, causando 6 PV por turno."],
	"Água":["Onda Restauradora","restore","Cura 26 PV do usuário."],
	"Vento":["Corrente Ascendente","lift","Fortalece o próximo golpe em 8 de poder."],
	"Elétrico":["Pulso de Interferência","drain","O alvo começa seu próximo turno com 1 PA a menos."],
	"Terra":["Muralha de Terra","shield","Reduz pela metade o próximo golpe recebido."],
	"Gelo":["Geada Paralisante","weaken","Reduz em 30% o próximo golpe do alvo."],
	"Natureza":["Seiva Vital","regen","Cura 10 PV por turno durante 2 turnos."],
	"Sombra":["Selo Sombrio","mark","O próximo golpe contra o alvo ganha 6 de poder."],
	"Luz":["Clarão Purificador","cleanse","Cura 14 PV e remove marca, queimadura e fraqueza."]
}
const PASSIVES := {
	"Celestial":"Corrente Favorável · fortalece o primeiro golpe ao estrear em campo e alivia a tensão no início do turno",
	"Bestial":"Instinto Feroz · +4 de poder com metade dos PV ou menos",
	"Ancestral":"Casca Antiga · recebe 10% menos dano",
	"Draconídea":"Sangue Dracônico · +3 de poder em golpes Fogo",
	"Insectoide":"Metamorfose · recupera 3 PV ao iniciar o turno",
	"Abissal":"Pressão Abissal · +3 de poder em golpes Água",
	"Espectral":"Véu Espectral · recebe 10% menos dano de Luz",
	"Humanoide":"Disciplina · Defender recupera até 4 PV",
	"Desconhecida":"Adaptação · +3 de poder em golpes gerais"
}
const ITEMS := {
	"potion":["Poção de Vida",1,"Recupera 30% da vida máxima."],
	"energy":["Essência de Foco",1,"Remove a interferência que reduz os PA do próximo turno."],
	"antidote":["Antídoto",1,"Remove veneno, marca, queimadura e fraqueza."],
	"revive":["Pena da Fênix",2,"Revive na reserva com 25% da vida."],
	"ward":["Amuleto Protetor",1,"Reduz pela metade o próximo golpe."],
	"wind":["Pena do Vendaval",1,"Alivia a tensão e fortalece o próximo golpe."]}
static var species: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/campaign/turn-species.json"))
static var dex: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/campaign/soul-dex.json"))
static var names := {}
var field_trace := ""
var field_object := "flower"
const OBJECT_NAMES := {"flower":"Flor de esporos","icicle":"Estalactite de gelo"}
const REACTIONS := {"burn_flower":"Queimar a flor","spores":"Liberar esporos","melt":"Derreter o gelo","fall":"Derrubar sobre o rival"}
var presentation := {}
var poison_notice := ""
var teams := []
var active := [0,0]
var side := 0
var pa := 2
var round_no := 1
var winner := -1
var bag := {}
var log_lines: Array[String] = []

static func move(id: String, title: String, element: String, cost: int, power: int, effect := "") -> Dictionary:
	return {"id":id,"name":title,"type":element,"cost":cost,"power":power,"effect":effect}

static func creature(id: String) -> Dictionary:
	if names.is_empty():
		for entry in dex.entries: names[entry.id] = entry.name
	id = dex.aliases.get(id,id)
	var row: Dictionary = species[id]
	var line: Array = LINE_MOVES[row.lineage]
	var moves := [move("line","Chicote de Linha","Vento",1,17),move("lineage/"+row.lineage,line[0],line[1],1,23)]
	if SPECIES_MOVES.has(id):
		var own: Array = SPECIES_MOVES[id]
		moves.append(move("species/"+id,own[0],own[1],1,26))
	var effect: String = {"Fogo":"mark","Água":"heal","Vento":"lift","Elétrico":"drain","Terra":"shield","Gelo":"mark","Natureza":"heal","Sombra":"drain","Luz":"shield"}[row.typing]
	if id == "rabbito": effect = "lift"
	if id == "nozinho": effect = "mark"
	moves.append(move("signature/"+id,row.signature,row.typing,2,42,effect))
	return {"id":id,"name":names[id],"type":row.typing,"lineage":row.lineage,"entered":false,"soaked":false,"counter":false,"poison":0,"burn":0,"regen":0,"weaken":false,"hp":100,"max_hp":100,"interfered":false,"shield":false,"mark":false,"lift":false,"tension":0,"moves":moves}

static func learnset(id: String) -> Array:
	var actor := creature(id)
	var entries: Array = actor.moves.slice(0,-1)
	entries.append(support_move(actor))
	var element: String = actor.type
	var titles: Array = Techniques.ELEMENTS[element]
	var effects := ["",Techniques.SETUP[element],"",Techniques.UTILITY[element],"",Techniques.FINISH[element]]
	var powers := [22,12,24,0,48,33]
	for i in titles.size():
		entries.append(move("element/%s/%d"%[element,i],titles[i],element,2 if i>=4 else 1,powers[i],effects[i]))
	if element=="Terra": entries.append(move("element/quake","Terremoto","Terra",2,48))
	var lineage: String = actor.lineage
	var lineage_type: String = LINE_MOVES[lineage][1]
	var lineage_titles: Array = Techniques.LINEAGE[lineage]
	entries.append(move("lineage/%s/quick"%lineage,lineage_titles[0],lineage_type,1,24))
	entries.append(move("lineage/%s/guard"%lineage,lineage_titles[1],lineage_type,1,0,"ally_shield"))
	entries.append(move("lineage/%s/reversal"%lineage,lineage_titles[2],lineage_type,2,33,"counter"))
	var row: Dictionary = dex.entries[dex.entries.find_custom(func(entry): return entry.id==actor.id)]
	var family: String = row.name if str(row.family).is_empty() else row.family
	entries.append(move("family/"+family,"Elo de "+family,element,2,35,Techniques.FINISH[element]))
	return entries

func equip(team_slot: int, ids: Array) -> bool:
	if ids.size()!=3 or team_slot<0 or team_slot>=teams[0].size(): return false
	var actor: Dictionary = teams[0][team_slot]
	var pool := learnset(actor.id)
	var equipped: Array = []
	for id in ids:
		var index := pool.find_custom(func(technique): return technique.id==id)
		if index<0 or equipped.has(pool[index]): return false
		equipped.append(pool[index])
	equipped.append(actor.moves.back())
	actor.moves=equipped
	return true

func start(allies: Array, rivals: Array, loadout: Array, arena := "forest") -> bool:
	if arena not in ["forest","ice"]: return false
	if allies.size()!=3 or rivals.size()!=3 or loadout.size()>3: return false
	for id in allies+rivals:
		if not species.has(dex.aliases.get(id,id)): return false
	for id in loadout:
		if not ITEMS.has(id): return false
	teams = [[],[]]
	for i in 2:
		for id in [allies,rivals][i]: teams[i].append(creature(id))
	active = [0,0]
	side = 0
	round_no = 1
	pa = 2
	winner = -1
	field_trace = ""
	field_object = "icicle" if arena=="ice" else "flower"
	poison_notice = ""
	bag.clear()
	for id in loadout: bag[id] = int(bag.get(id,0))+1
	presentation.clear()
	log_lines.assign(["O duelo começou. Kael tem 2 PA."])
	on_entry(0)
	on_entry(1)
	return true

func on_entry(team: int) -> void:
	var actor := fighter(team)
	if actor.entered: return
	actor.entered = true
	if actor.lineage=="Celestial":
		actor.lift=true
		notify_passive(team,"+8 no próximo golpe")
		log_lines.append("%s entrou com Corrente Favorável." % actor.name)

func notify_passive(team: int, outcome: String) -> void:
	var actor := fighter(team)
	var title := str(PASSIVES[actor.lineage]).get_slice(" · ",0)
	passive_triggered.emit(team,actor.name,title,outcome)

func fighter(team: int) -> Dictionary:
	return teams[team][active[team]]

static func affinity(element: String, target: Dictionary) -> float:
	var chart: Array = TYPE[element]
	var modifier := 0.0
	if target.type in chart[0]: modifier += 0.5
	if target.type in chart[1]: modifier -= 0.5
	var defense: Array = LINE[target.lineage]
	if defense[0]==element: modifier -= 0.5
	if defense[1]==element: modifier += 0.5
	return clampf(1.0+modifier,0.25,2.0)

static func support_move(actor: Dictionary) -> Dictionary:
	var data: Array = SUPPORT[actor.type]
	return move("support",data[0],actor.type,1,0,data[1])

func can_support() -> bool:
	if winner>=0 or pa<1: return false
	var actor := fighter(side)
	var target := fighter(1-side)
	var support := support_move(actor)
	match support.effect:
		"restore": return actor.hp<actor.max_hp
		"cleanse": return actor.hp<actor.max_hp or actor.mark or actor.burn>0 or actor.poison>0 or actor.weaken
		"regen": return actor.hp<actor.max_hp and actor.regen==0
		"lift": return not actor.lift
		"shield": return not actor.shield
		"burn": return target.burn==0
		"weaken": return not target.weaken
		"mark": return not target.mark
		"drain": return not target.interfered
	return false

func use_support() -> bool:
	if not can_support(): return false
	var actor := fighter(side)
	var target := fighter(1-side)
	var support := support_move(actor)
	apply_effect(support.effect,actor,target)
	log_lines.append("%s usou %s." % [actor.name,support.name])
	spend(support.cost)
	return true

func apply_effect(effect: String, actor: Dictionary, target: Dictionary) -> void:
	match effect:
		"heal": actor.hp = mini(actor.max_hp,actor.hp+12)
		"restore": actor.hp = mini(actor.max_hp,actor.hp+26)
		"cleanse":
			actor.hp = mini(actor.max_hp,actor.hp+14)
			actor.mark = false
			actor.poison = 0
			actor.burn = 0
			actor.weaken = false
			actor.soaked = false
		"regen": actor.regen = 2
		"burn": target.burn = 2
		"weaken": target.weaken = true
		"lift": actor.lift = true
		"shield": actor.shield = true
		"mark": target.mark = true
		"drain": target.interfered = true
		"soak": target.soaked = true
		"counter": actor.counter = true
		"ally_shield":
			var protected := actor
			for member in teams[side]:
				if member==actor or member.hp<=0: continue
				if protected==actor or member.hp<protected.hp: protected=member
			protected.shield=true
			log_lines.append("%s recebeu proteção." % protected.name)

func field_reaction(m: Dictionary) -> String:
	if m.power<=0 or field_object.is_empty(): return ""
	if m.type=="Fogo": return "melt" if field_object=="icicle" else "burn_flower"
	var quake: bool = m.id in ["element/quake","element/Terra/2","element/Terra/5"]
	if field_object=="icicle": return "fall" if quake else ""
	if m.type=="Natureza" or quake or m.id in ["element/Terra/0","element/Terra/4"]:
		return "spores"
	return ""

func spend(cost: int) -> void:
	pa -= cost
	if pa == 0 and winner < 0: end_turn()

func end_turn() -> void:
	if winner >= 0: return
	side = 1-side
	if side == 0: round_no += 1
	pa = 2
	var actor := fighter(side)
	if actor.lineage=="Celestial" and actor.tension>0:
		actor.tension-=1
		notify_passive(side,"−1 tensão")
	if actor.poison > 0:
		actor.poison -= 1
		var damage := mini(8, actor.hp)
		actor.hp -= damage
		poison_notice = "%s perdeu %d PV por veneno." % [actor.name,damage]
		log_lines.append(poison_notice)
		if actor.hp == 0:
			replace_defeated(side)
			return
	if actor.burn>0:
		actor.burn-=1
		actor.hp=maxi(0,actor.hp-6)
		log_lines.append("%s sofreu dano de queimadura." % actor.name)
		if actor.hp==0:
			replace_defeated(side)
			return
	var healing := 3 if actor.lineage=="Insectoide" else 0
	if healing>0 and actor.hp<actor.max_hp:
		notify_passive(side,"+%d PV" % mini(healing,actor.max_hp-actor.hp))
	if actor.regen>0:
		actor.regen-=1
		healing+=10
	actor.hp=mini(actor.max_hp,actor.hp+healing)
	if actor.interfered:
		pa -= 1
		actor.interfered = false
		log_lines.append("%s começou o turno com 1 PA a menos." % actor.name)

static func passive_power(m: Dictionary, actor: Dictionary) -> int:
	match actor.lineage:
		"Bestial": return 4 if actor.hp*2<=actor.max_hp else 0
		"Draconídea": return 3 if m.type=="Fogo" else 0
		"Abissal": return 3 if m.type=="Água" else 0
		"Desconhecida": return 3 if m.id=="line" else 0
	return 0

static func resists_hit(m: Dictionary, target: Dictionary) -> bool:
	return target.lineage=="Ancestral" or (target.lineage=="Espectral" and m.type=="Luz")

static func predicted_damage(m: Dictionary, actor: Dictionary, target: Dictionary) -> int:
	if m.power==0: return 0
	var multiplier := affinity(m.type,target)
	var power: int = m.power
	if target.soaked and m.type=="Gelo":
		power+=12
	power+=passive_power(m,actor)
	if actor.weaken: multiplier*=.7
	if resists_hit(m,target): multiplier*=.9
	return roundi((power+(8 if actor.lift else 0)+(6 if target.mark else 0))*multiplier*(0.5 if target.shield else 1.0))

func attack(index: int, aim_at_object := false) -> bool:
	if winner >= 0: return false
	var actor := fighter(side)
	if index<0 or index>=actor.moves.size(): return false
	var m: Dictionary = actor.moves[index]
	if pa<m.cost: return false
	var target := fighter(1-side)
	presentation={"name":m.name,"source":side,"actors":[fighter(0),fighter(1)],"before":[fighter(0).duplicate(),fighter(1).duplicate()],"element":m.type,"effect":m.effect,"signature":m.id.begins_with("signature/"),"team":side if m.power==0 and m.effect in ["restore","regen","heal","cleanse","shield","ally_shield","counter","lift"] else 1-side}
	if aim_at_object:
		var reaction := field_reaction(m)
		if reaction.is_empty() or side!=0:
			presentation.clear()
			return false
		presentation.effect=reaction
		presentation.name="%s · %s" % [m.name,REACTIONS[reaction]]
		presentation.field_hit=true
		field_object=""
		field_trace=reaction
		match reaction:
			"spores": target.poison=2
			"fall":
				target.hp=maxi(0,target.hp-32)
				if target.hp==0: replace_defeated(1-side)
		log_lines.append(presentation.name)
		spend(m.cost)
		return true
	if m.power==0:
		log_lines.append("%s usou %s." % [actor.name,m.name])
		apply_effect(m.effect,actor,target)
		spend(m.cost)
		return true
	var damage := predicted_damage(m,actor,target)
	var bonus := passive_power(m,actor)
	if bonus>0: notify_passive(side,"+%d de poder" % bonus)
	if resists_hit(m,target): notify_passive(1-side,"−10% de dano recebido")
	if target.soaked and m.type=="Gelo":
		target.soaked=false
		log_lines.append("O gelo cristalizou a água e ganhou 12 de poder!")
	actor.weaken=false
	actor.lift = false
	target.shield = false
	target.mark = false
	target.hp = maxi(0,target.hp-damage)
	actor.tension = mini(3,actor.tension+1)
	log_lines.append("%s usou %s. %s perdeu %d PV (×%s)." % [actor.name,m.name,target.name,damage,str(affinity(m.type,target))])
	apply_effect(m.effect,actor,target)
	if target.hp==0:
		replace_defeated(1-side)
	elif target.counter:
		target.counter=false
		actor.hp=maxi(0,actor.hp-10)
		log_lines.append("%s revidou e causou 10 de dano!" % target.name)
		if actor.hp==0: replace_defeated(side)
	spend(m.cost)
	return true

func replace_defeated(team: int) -> void:
	var defeated := fighter(team)
	var reserve: int = teams[team].find_custom(func(member): return member.hp>0)
	if reserve==-1:
		winner=1-team
	else:
		active[team]=reserve
		on_entry(team)
		log_lines.append("%s caiu. %s entrou em campo." % [defeated.name,fighter(team).name])

func guard() -> bool:
	if winner>=0 or pa<1: return false
	var actor := fighter(side)
	actor.shield = true
	if actor.lineage=="Humanoide" and actor.hp<actor.max_hp:
		var healed := mini(4,actor.max_hp-actor.hp)
		actor.hp+=healed
		notify_passive(side,"+%d PV" % healed)
	actor.tension = 0
	log_lines.append("%s recolheu a linha e armou a defesa." % actor.name)
	spend(1)
	return true

func swap(slot: int) -> bool:
	if winner>=0 or pa<2 or slot<0 or slot>=3 or slot==active[side] or teams[side][slot].hp==0: return false
	active[side] = slot
	on_entry(side)
	log_lines.append("%s entrou em campo." % fighter(side).name)
	spend(2)
	return true

func can_item(id: String, slot: int) -> bool:
	if winner>=0 or side!=0 or slot<0 or slot>=3 or not ITEMS.has(id) or bag.get(id,0)<1 or pa<ITEMS[id][1]: return false
	var target: Dictionary = teams[0][slot]
	if id=="revive": return target.hp==0 and slot!=active[0]
	if target.hp==0: return false
	match id:
		"potion": return target.hp<target.max_hp
		"energy": return target.interfered
		"antidote": return target.mark or target.burn>0 or target.poison>0 or target.weaken
		"ward": return not target.shield
		"wind": return target.tension>0 or not target.lift
	return false

func use_item(id: String, slot: int) -> bool:
	if not can_item(id,slot): return false
	var target: Dictionary = teams[0][slot]
	match id:
		"potion": target.hp = mini(target.max_hp,target.hp+roundi(target.max_hp*.30))
		"energy": target.interfered = false
		"antidote":
			target.mark = false
			target.poison = 0
			target.burn = 0
			target.weaken = false
		"revive": target.hp = roundi(target.max_hp*.25)
		"ward": target.shield = true
		"wind":
			target.tension = 0
			target.lift = true
	bag[id] -= 1
	log_lines.append("%s recebeu %s." % [target.name,ITEMS[id][0]])
	spend(ITEMS[id][1])
	return true

func rival_play() -> void:
	if side!=1 or winner>=0: return
	var actor := fighter(1)
	var best := 0
	var score := -1.0
	for i in actor.moves.size():
		var m: Dictionary = actor.moves[i]
		if m.cost>pa: continue
		var value: float = float(m.power)*affinity(m.type,fighter(0))/m.cost
		if m.effect!="": value += 4
		if value>score:
			best = i
			score = value
	if not attack(best): guard()
