extends RefCounted
const Follow = preload("res://scripts/campaign/companion_follow.gd")
const Ink = preload("res://scripts/campaign/battle_ink.gd")
static var catalog: Dictionary = {}
static var indexed: Dictionary = {}
static var portraits: Dictionary = {}
static var combat: Dictionary = {}

static func data() -> Dictionary:
	if catalog.is_empty():
		catalog = JSON.parse_string(FileAccess.get_file_as_string("res://assets/campaign/soul-dex.json"))
		for row in catalog.entries: indexed[row.id]=row
	return catalog

static func canonical(id: String) -> String:
	return str(data().aliases.get(id,id))

static func entry(id: String) -> Dictionary:
	data()
	return indexed.get(canonical(id),{})

static func known(player: Dictionary) -> Dictionary:
	var result := {}
	for field in ["sightings","acquiredModels"]:
		for id in player.get(field,[]): result[canonical(str(id))]=true
	for partner in player.get("partners",[]): result[canonical(str(partner.get("modelId","")))]=true
	return result

static func art(id: String) -> Texture2D:
	id = canonical(id)
	if portraits.has(id): return portraits[id]
	if combat.is_empty(): combat = JSON.parse_string(FileAccess.get_file_as_string("res://assets/campaign/content.json")).combat
	var key := Follow.combat_art_id(id)
	var result: Texture2D
	if combat.has(key): result = Ink.portrait(load("res://assets/campaign/"+combat[key].image),key)
	else: result = Follow.overworld_portrait(id)
	portraits[id]=result
	return result

static func filtered(player: Dictionary, query: String, stage: String, scope: String, alphabetical: bool = false) -> Array:
	var observed := known(player)
	var out: Array = []
	var needle := query.strip_edges().to_lower().trim_prefix("#")
	for row in data().entries:
		if stage!="Todos" and row.stage!=stage: continue
		if scope=="Registrados" and not observed.has(row.id): continue
		if scope=="Favoritos" and row.id not in player.get("dexFavorites",[]): continue
		var number := "%03d" % int(row.number)
		if not needle.is_empty() and needle not in number and not (observed.has(row.id) and needle in str(row.name).to_lower()): continue
		out.append(row)
	if alphabetical:
		out.sort_custom(func(a,b): return (str(a.name) if observed.has(a.id) else "~%03d" % int(a.number)).nocasecmp_to(str(b.name) if observed.has(b.id) else "~%03d" % int(b.number))<0)
	return out

static func component(id: String) -> Dictionary:
	id = canonical(id)
	var members := {id:true}
	var changed := true
	while changed:
		changed=false
		for edge in data().edges:
			if members.has(edge.from) or members.has(edge.to):
				for key in [edge.from,edge.to]:
					if not members.has(key): members[key]=true;changed=true
	var edges: Array = []
	for edge in data().edges:
		if members.has(edge.from) and members.has(edge.to): edges.append(edge)
	var rows: Array = []
	for row in data().entries:
		if members.has(row.id): rows.append(row)
	return {"entries":rows,"edges":edges}

static func requirement(edge: Dictionary) -> String:
	if not edge.get("implemented",false): return "Chart documentado · condições ainda não definidas na campanha."
	var text := "Nv. %d" % int(edge.get("level",1))
	for item in edge.get("items",[]): text += " · "+str(item.get("label",item.id))
	if not edge.get("flags",[]).is_empty(): text += " · requer progresso na história"
	return text
