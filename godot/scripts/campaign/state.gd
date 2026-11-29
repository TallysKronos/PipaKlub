extends RefCounted
## Plain campaign data. Scene nodes and online credentials never enter a slot.
const SCHEMA_VERSION := 1
const CONTENT_VERSION := "demo-1"
const RULES_VERSION := "progression-2"
const Levels = preload("res://scripts/campaign/partner_levels.gd")

static func migrate_progression(value: Dictionary) -> Dictionary:
	var migrated:=value.duplicate(true)
	if migrated.get("rulesVersion")=="demo-1":
		for partner in migrated.player.partners: partner.xp=Levels.from_legacy(int(partner.get("xp",0)))
		migrated.rulesVersion=RULES_VERSION
	var inventory:Dictionary=migrated.get("player",{}).get("inventory",{})
	if inventory.has("carta-heleana-assis"):
		if not migrated.player.get("flags",{}).get("heleanaLetterDelivered",false) and int(inventory["carta-heleana-assis"])>0:
			inventory["modulo-registro-almatico"]=maxi(1,int(inventory.get("modulo-registro-almatico",0)))
		inventory.erase("carta-heleana-assis")
	return migrated

static func fresh(slot_id: String) -> Dictionary:
	return {
		"schemaVersion": SCHEMA_VERSION, "contentVersion": CONTENT_VERSION,
		"rulesVersion": RULES_VERSION, "slotId": slot_id, "revision": 0,"playSeconds":0.0,
		"campaignId": new_id(),
		"checkpoint": {"kind": "opening", "step": 0},
		"player": {"name": "Kael", "avatar": {}, "coins": 0,
			"inventory": {}, "partners": [], "flags": {}, "openedChests": [],
			"completedOperations": []}
	}

static func valid_slot(slot_id: String) -> bool:
	return slot_id in ["slot-0", "slot-1", "slot-2", "slot-3"]

static func campaign_key(snapshot: Dictionary) -> String:
	if snapshot.get("campaignId") is String and not snapshot.campaignId.is_empty(): return snapshot.campaignId
	# Legacy copies cannot safely be grouped by name, partner or slot number.
	return "legacy-" + JSON.stringify(snapshot, "", true).sha256_text()

static func new_id() -> String:
	var bytes := Crypto.new().generate_random_bytes(16)
	bytes[6] = (bytes[6] & 15) | 64
	bytes[8] = (bytes[8] & 63) | 128
	var raw := bytes.hex_encode()
	return "%s-%s-%s-%s-%s" % [raw.substr(0, 8), raw.substr(8, 4), raw.substr(12, 4), raw.substr(16, 4), raw.substr(20)]

static func whole(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) == floor(float(value)) and value >= 0 and value <= 9007199254740991

static func inspect(value: Variant, slot_id: String) -> String:
	if not value is Dictionary:
		return "invalid"
	if not whole(value.get("schemaVersion")):
		return "invalid"
	if value.schemaVersion > SCHEMA_VERSION:
		return "future"
	# No legacy campaign schema has shipped. Prototype saves are not campaign saves.
	if value.schemaVersion != SCHEMA_VERSION:
		return "unsupported"
	if value.get("contentVersion") != CONTENT_VERSION or value.get("rulesVersion") not in ["demo-1",RULES_VERSION]:
		return "unsupported"
	if value.get("slotId") != slot_id or not valid_slot(slot_id) or not whole(value.get("revision")):
		return "invalid"
	if value.has("campaignId") and (not value.campaignId is String or value.campaignId.is_empty() or value.campaignId.length() > 128): return "invalid"
	if not value.get("checkpoint") is Dictionary or not value.get("player") is Dictionary:
		return "invalid"
	for key in ["playSeconds","savedAt"]:
		if value.has(key) and (not (value[key] is int or value[key] is float) or not is_finite(float(value[key])) or float(value[key])<0):return "invalid"
	var checkpoint: Dictionary = value.checkpoint
	var kind: String = str(checkpoint.get("kind", ""))
	if kind not in ["opening", "world", "practice", "starter", "workshop", "encounter"]:
		return "invalid"
	if kind == "opening" and (not whole(checkpoint.get("step")) or checkpoint.step > 14):
		return "invalid"
	if kind == "practice" and (not whole(checkpoint.get("lesson")) or checkpoint.lesson > 4):
		return "invalid"
	if kind == "world":
		if checkpoint.get("scene") not in ["kronasta-aracati-a","kronasta-aracati-b","kronasta-aracati-c","kronasta-estadio-a","kronasta-mirante-a","kronasta-mirante-b","kronasta-mirante-c","kronasta-coracao-a","kronasta-coracao-b","kronasta-coracao-c","kronasta-coracao-d","kronasta-porto-a","kronasta-porto-b","kronasta-porto-c","kronasta-centro-a","kronasta-centro-b","kronasta-centro-c","kronasta-lajes-a","kronasta-lajes-b","kronasta-lajes-c","parque-patio-liga","kael-home","kael-bedroom","kronasta-palafitas-a","kronasta-palafitas-b","kronasta-palafitas-c","kronasta-industrial-d","kronasta-bosque-d","kronasta-cais-a","kronasta-cais-b","kronasta-cais-c","caverna-mural-a","caverna-mural-b","caverna-mural-c","kronasta-feira-a","kronasta-feira-b","kronasta-feira-c","kronasta-beira-canal-a","kronasta-beira-canal-b","kronasta-beira-canal-c","kronasta-bambuzal-a","kronasta-bambuzal-b","kronasta-bambuzal-c","quintal", "professor-home", "kite-shop", "vulcao-a", "planicie-a", "planicie-b", "planicie-c", "planicie-d", "caverna-a", "caverna-b", "caverna-c", "abismo-a", "abismo-b", "abismo-c", "abismo-d", "serra-gelada-a", "serra-gelada-b", "serra-gelada-c", "park-trail", "park-clearing", "park-veredas", "morro", "morro-area-2", "morro-area-3", "morro-area-4", "morro-area-5","kronasta-bosque-a","kronasta-bosque-b","kronasta-bosque-c","kronasta-pantano-a","kronasta-pantano-b","kronasta-pantano-c","kronasta-montanha-a","kronasta-montanha-b","kronasta-montanha-c","kronasta-industrial-a","kronasta-industrial-b","kronasta-industrial-c","mina-ferro-a","mina-ferro-b","mina-ferro-c","mina-ferro-d","gelo-a","gelo-b","gelo-c","gelo-d","submerso-a","submerso-b","submerso-c"] or not checkpoint.get("position") is Array or checkpoint.position.size() != 2:
			return "invalid"
		for coordinate in checkpoint.position:
			if not (coordinate is float or coordinate is int) or not is_finite(float(coordinate)) or absf(coordinate) > 4096:
				return "invalid"
		# Furniture can move between map revisions; RoomView recovers a nearby free spot.
		if checkpoint.scene=="kite-shop" and not preload("res://scripts/campaign/shop_data.gd").inside_floor(Vector2(checkpoint.position[0],checkpoint.position[1])):return "invalid"
	if checkpoint.has("space"):
		if kind!="world":return "invalid"
		var point := Vector2(float(checkpoint.position[0]),float(checkpoint.position[1]))
		if checkpoint.space=="bairro-inicial-v2":
			if checkpoint.get("scene")!="quintal" or not preload("res://scripts/campaign/neighborhood_checkpoint.gd").is_cell(point):return "invalid"
		elif checkpoint.space=="parque-overworld-v1":
			if not preload("res://scripts/campaign/park_checkpoint.gd").loadable_position(checkpoint.get("scene",""),point):return "invalid"
		else:return "invalid"
	var player: Dictionary = value.player
	if not player.get("name") is String or player.name.length() > 64 or not whole(player.get("coins")):
		return "invalid"
	for key in ["avatar", "inventory", "flags"]:
		if not player.get(key) is Dictionary:
			return "invalid"
	for key in ["partners", "openedChests", "completedOperations"]:
		if not player.get(key) is Array:
			return "invalid"
	for key in player.inventory:
		if not (key is String or key is StringName) or not whole(player.inventory[key]):
			return "invalid"
	for key in player.flags:
		if not (key is String or key is StringName) or not player.flags[key] is bool:
			return "invalid"
	if player.has("soulRealm"):
		if not preload("res://scripts/campaign/soul_realm.gd").valid(player.soulRealm):return "invalid"
		if player.soulRealm.inside and (kind!="world" or checkpoint.scene!="professor-home"):return "invalid"
	if player.has("blueExam") and not load("res://scripts/campaign/blue_exam.gd").valid(player.blueExam):return "invalid"
	if player.has("cityPosition"):
		var city: Variant=player.cityPosition
		if not city is Array or city.size()!=2:return "invalid"
		for coordinate in city:
			if not (coordinate is int or coordinate is float) or not is_finite(float(coordinate)):return "invalid"
		if not preload("res://scripts/campaign/neighborhood_checkpoint.gd").is_cell(Vector2(city[0],city[1])):return "invalid"
	for key in ["openedChests", "completedOperations"]:
		var seen := {}
		for entry in player[key]:
			if not entry is String or entry.is_empty() or seen.has(entry):
				return "invalid"
			seen[entry] = true
	# Structural validation protects offline readers; it is not certification.
	var partner_ids := {}
	for partner in player.partners:
		if not partner is Dictionary or not partner.get("id") is String or partner.id.is_empty() or partner_ids.has(partner.id) or not partner.get("modelId") is String:
			return "invalid"
		partner_ids[partner.id] = true
		if not whole(partner.get("xp", 0)) or not number(partner.get("craftBonus", 0)) or partner.get("craftBonus", 0) < 0 or partner.get("craftBonus", 0) > 12: return "invalid"
		if partner.has("condition"):
			if not partner.condition is Dictionary: return "invalid"
			for field in ["line", "structure"]:
				if not number(partner.condition.get(field)) or partner.condition[field] < 0 or partner.condition[field] > 100: return "invalid"
	if player.has("equippedPartnerId") and not partner_ids.has(player.equippedPartnerId): return "invalid"
	if player.has("pendingPartners"):
		if not player.pendingPartners is Array:return "invalid"
		var reserved: Dictionary=partner_ids.duplicate()
		for reward in player.pendingPartners:
			if not reward is Dictionary or not reward.get("id") is String or reserved.has(reward.id) or not reward.get("partner") is Dictionary or reward.partner.get("id")!=reward.id:return "invalid"
			if not reward.get("source") is String or reward.source.is_empty() or reward.source.length()>128 or not reward.get("mandatory") is bool or not reward.get("equip") is bool:return "invalid"
			var probe:=fresh("slot-1");probe.player.partners=[reward.partner]
			if inspect(probe,"slot-1")!="ok":return "invalid"
			reserved[reward.id]=true
	if not whole(player.get("tamerXp", 0)) or player.get("tamerXp", 0) > 31383: return "invalid"
	if not preload("res://scripts/campaign/pipeiro_skills.gd").valid(player): return "invalid"
	if player.has("profileMessage") and (not player.profileMessage is String or player.profileMessage.length() > 100): return "invalid"
	if player.has("profilePortrait") and player.profilePortrait not in ["kael", "aventura"]: return "invalid"
	for field in ["sightings", "acquiredModels", "dexFavorites"]:
		if player.has(field):
			if not player[field] is Array: return "invalid"
			for entry in player[field]:
				if not entry is String: return "invalid"
	if player.has("marisolRowTrip") and not load("res://scripts/campaign/marisol_row_trip.gd").valid_record(player.marisolRowTrip):return "invalid"
	if player.has("ninaGlideFlight") and not preload("res://scripts/campaign/nina_glide.gd").valid_flight(player.ninaGlideFlight):return "invalid"
	if player.has("tylerClareiraStep") and (not whole(player.tylerClareiraStep) or player.tylerClareiraStep>11):return "invalid"
	if player.has("morro") and not valid_morro(player.morro): return "invalid"
	if player.has("championship"):
		if player.championship is Dictionary and whole(player.championship.get("version")) and player.championship.version>1:return "future"
		if not preload("res://scripts/campaign/district_rules.gd").valid(player.championship):return "invalid"
	if player.has("pipeiroIdentity") and not preload("res://scripts/campaign/pipeiro_identity.gd").valid_identity(player.pipeiroIdentity): return "invalid"
	if player.has("districtEmblems") and not preload("res://scripts/campaign/pipeiro_identity.gd").valid_emblems(player.districtEmblems): return "invalid"
	if player.has("wildDrop"):
		if not player.wildDrop is Dictionary or not player.wildDrop.get("intro") is bool or not whole(player.wildDrop.get("misses")): return "invalid"
	if player.has("encounterGraceUntil"):
		if not (player.encounterGraceUntil is int or player.encounterGraceUntil is float) or not is_finite(player.encounterGraceUntil) or player.encounterGraceUntil < 0: return "invalid"
	if kind == "encounter" and not valid_encounter(player.get("encounter")):
		return "invalid"
	if kind=="encounter" and player.encounter.has("districtContext"):
		var context:Dictionary=player.encounter.districtContext
		var ready:Dictionary=preload("res://scripts/campaign/district_rules.gd").prepare(player,context.district,context.duel,context.defenseId)
		if ready.status!="ok" or not preload("res://scripts/campaign/district_rules.gd").same_context(ready.context,context):return "invalid"
	if kind in ["practice", "starter", "workshop"]:
		if not player.get("journey") is Dictionary or not whole(player.journey.get("lesson")) or player.journey.lesson > 5:
			return "invalid"
	if kind == "workshop":
		if not player.get("workshop") is Dictionary:
			return "invalid"
		var job: Dictionary = player.workshop
		if not job.get("id") is String or job.get("modelId") not in ["basica", "mata", "azulao", "raio", "lacertubo"] or not job.get("state") is Dictionary:
			return "invalid"
		var state: Dictionary = job.state
		if not whole(job.get("seed")) or job.seed != state.get("seed") or not job.get("variant") is bool or job.get("status") != "building": return "invalid"
		if not whole(state.get("stage")) or state.stage > 5 or state.get("kind") not in ["comum", "incomum", "raro"]:
			return "invalid"
		for field in ["step", "materials", "outcome"]:
			if not state.get(field) is Dictionary:
				return "invalid"
		for field in ["grades", "errors", "elapsed", "active", "log"]:
			if not state.get(field) is Array:
				return "invalid"
		if state.errors.size() != 5 or state.elapsed.size() != 5 or state.active.size() != 5:
			return "invalid"
		if not valid_workshop(state): return "invalid"
	return "ok"

static func valid_workshop(state: Dictionary) -> bool:
	var craft_skills: Variant = state.get("craftSkills", {})
	if not craft_skills is Dictionary: return false
	for id in craft_skills:
		if id not in ["encaixe", "nos", "acabamento"] or not whole(craft_skills[id]) or craft_skills[id] > (2 if id == "acabamento" else 3): return false
	if not whole(state.get("seed")) or state.seed > 4294967295 or not number(state.get("clock")) or state.clock < 0 or not state.get("artesao") is bool or not state.get("blocked") is String: return false
	for key in ["linha", "folha"]:
		if not whole(state.materials.get(key)): return false
	for value in state.grades:
		if not number(value) or value < 0 or value > 1: return false
	for i in 5:
		if not whole(state.errors[i]) or not number(state.elapsed[i]) or state.elapsed[i] < 0 or not state.active[i] is bool: return false
	var step: Dictionary = state.step
	var rods: int = {"comum": 4, "incomum": 5, "raro": 6}[state.kind]
	match int(state.stage):
		0, 1:
			var field := "placed" if state.stage == 0 else "tied"
			if not step.get(field) is Array or not step.get("scores") is Array or step[field].size() != step.scores.size(): return false
			for value in step[field]:
				if not whole(value) or value >= rods: return false
			for value in step.scores:
				if not number(value) or value < 0 or value > 1: return false
			if state.stage == 1:
				if not number(step.get("holding")) or step.holding < -1 or step.holding >= rods or floor(step.holding) != step.holding or not number(step.get("fill")) or not step.get("windows") is Array or step.windows.size() != rods: return false
				for window in step.windows:
					if not window is Array or window.size() != 2 or not number(window[0]) or not number(window[1]) or window[0] < 0 or window[0] >= window[1] or window[1] > 1: return false
		2:
			if not step.get("covered") is Array or not whole(step.get("samples")) or step.samples == 0: return false
			for value in step.covered:
				if not whole(value) or value >= step.samples: return false
			for key in ["tear", "sumD", "nD", "time"]:
				if not number(step.get(key)) or step[key] < 0: return false
		3:
			for key in ["t", "theta", "omega", "inZone"]:
				if not number(step.get(key)): return false
			if not step.get("gusts") is Array: return false
			for gust in step.gusts:
				if not gust is Dictionary or not number(gust.get("t")) or not number(gust.get("dir")) or absf(gust.dir) != 1 or not number(gust.get("power")): return false
		4, 5:
			if not number(step.get("fill")) or not step.get("holding") is bool: return false
	if state.stage == 5:
		if state.outcome.get("type") not in ["born", "broken"]: return false
		if state.outcome.type == "born":
			if not state.outcome.get("craftBonus") is Dictionary: return false
			var bonus: Dictionary = state.outcome.craftBonus
			if not number(bonus.get("totalPercent")) or bonus.totalPercent < 0 or bonus.totalPercent > 12: return false
	return true

static func valid_encounter(value: Variant) -> bool:
	if value is Dictionary and value.has("rewardXp") and (not whole(value.rewardXp) or value.rewardXp>100000): return false
	if not value is Dictionary or not value.get("id") is String or value.get("kind") not in ["endgame-step", "lacertubo", "wild", "morro", "trainer", "district","canal-gate","feira-story","retalho-story","warehouse-story","retalho-rescue","mormaco-story","tufanocorte-story","tyler-lab","ruinas-elo","geleira-boss","abismo-boss","gruta-boss","vulcao-boss","planicie-boss"] or not value.get("state") is Dictionary: return false
	if not value.get("returnPoint") is Array or value.returnPoint.size() != 2: return false
	for point in value.returnPoint:
		if not number(point) or point < 0 or point > 1536: return false
	if value.has("space"):
		if value.space!="parque-overworld-v1" or not preload("res://scripts/campaign/park_checkpoint.gd").loadable_position(value.get("scene","park-veredas"),Vector2(value.returnPoint[0],value.returnPoint[1])): return false
	var state: Dictionary = value.state
	if value.kind=="ruinas-elo":
		var stage: Array = load("res://scripts/campaign/ruinas_elo.gd").battle_stage(value)
		var legacy_eremor: bool = value.get("scene")=="kronasta-coracao-d" and state.get("enemyModelId")=="pipa-dragao-desatada"
		if stage.is_empty() or value.get("space")!="parque-overworld-v1" or (state.get("enemyModelId")!=stage[1] and not legacy_eremor) or state.get("enemyLevel")!=stage[2] or value.get("rewardXp")!=0:return false
	if value.kind=="endgame-step" and not load("res://scripts/campaign/endgame_story.gd").valid(value):return false
	if value.kind=="tyler-lab" and (value.get("scene")!="professor-home" or value.has("space") or state.get("enemyModelId")!="lacertubo" or state.get("enemyLevel")!=33 or value.get("rewardXp")!=0):return false
	if value.kind=="tufanocorte-story" and (value.get("scene")!="kronasta-montanha-c" or value.get("space")!="parque-overworld-v1" or state.get("enemyModelId")!="tufanocorte" or state.get("enemyLevel")!=29 or value.get("rewardXp")!=0):return false
	if value.kind=="mormaco-story" and (value.get("scene")!="kronasta-pantano-c" or value.get("space")!="parque-overworld-v1" or state.get("enemyModelId")!="mormaco-possuido" or state.get("enemyLevel")!=27 or value.get("rewardXp")!=0):return false
	if value.kind=="retalho-rescue" and (value.get("scene")!="kronasta-palafitas-c" or value.get("space")!="parque-overworld-v1" or state.get("enemyModelId")!="mata" or state.get("enemyLevel")!=24 or value.get("rewardXp")!=0):return false
	if value.kind=="warehouse-story":
		var opponent:String=value.get("warehouseOpponent","")
		if opponent not in ["gollia","dragon"] or value.get("rewardXp")!=0 or value.get("space")!="parque-overworld-v1":return false
		if value.get("scene")!=("kronasta-industrial-b" if opponent=="gollia" else "kronasta-industrial-d") or state.get("enemyModelId")!=("azulao" if opponent=="gollia" else "pipa-dragao-desatada") or state.get("enemyLevel")!=(23 if opponent=="gollia" else 25):return false
	if value.kind=="retalho-story" and (value.get("scene")!="kronasta-bosque-d" or value.get("space")!="parque-overworld-v1" or state.get("enemyModelId")!="retalho-original" or state.get("enemyLevel")!=22 or value.get("rewardXp")!=0):return false
	if value.kind=="feira-story":
		var who:String=value.get("feiraOpponent","")
		if who not in ["lalau","grampo"] or value.get("space")!="parque-overworld-v1":return false
		if value.get("scene")!=("kronasta-feira-a" if who=="lalau" else "kronasta-feira-b") or state.get("enemyModelId")!=("mata" if who=="lalau" else "platyx-draft") or state.get("enemyLevel")!=(16 if who=="lalau" else 17):return false
	# Guardiões das regiões laterais: cena, espécie e nível fixos (encounters.gd, GUARDIANS).
	var guardians: Dictionary = load("res://scripts/campaign/encounters.gd").GUARDIANS
	if guardians.has(value.kind):
		var g: Array = guardians[value.kind]
		if value.get("scene")!=g[0] or value.get("space")!="parque-overworld-v1" or state.get("enemyModelId") not in [g[2], {"gruta-boss":"estratonte","vulcao-boss":"tricordio","abismo-boss":"coromar","geleira-boss":"borealvo"}.get(value.kind, g[2])] or state.get("enemyLevel")!=g[3]:return false
	if value.kind=="canal-gate" and (value.get("scene")!="park-veredas" or value.get("space")!="parque-overworld-v1" or state.get("enemyModelId")!="platyx-draft" or state.get("enemyLevel")!=14):return false
	if value.kind in ["wild","trainer"]:
		if not number(value.get("dropRoll")) or value.dropRoll < 0 or value.dropRoll >= 1 or not whole(state.get("enemyLevel")):return false
		# Kronasta wild encounters follow the region's table and level band (WildTables).
		# Before this, Cais and every later region (Nv.17+) failed here and never started.
		if value.kind=="wild" and (str(value.get("scene","")).begins_with("kronasta-") or preload("res://scripts/campaign/side_regions.gd").is_region(str(value.get("scene","")))):
			if not preload("res://scripts/campaign/wild_tables.gd").allows(str(value.scene),str(state.get("enemyModelId","")),int(state.enemyLevel)):return false
		elif value.kind=="wild" and str(value.get("scene","")).begins_with("kronasta-beira-canal-"):
			if state.get("enemyModelId")!="lacertubo" or state.enemyLevel<12 or state.enemyLevel>14:return false
		elif value.kind=="wild" and str(value.get("scene","")).begins_with("kronasta-feira-"):
			if state.get("enemyModelId") not in ["rascunho-bicho-pau","rascunho-joaninha"] or state.enemyLevel<15 or state.enemyLevel>17:return false
		elif value.get("scene")=="kronasta-bosque-d":
			if state.get("enemyModelId") not in ["basica","mata","raio"] or state.enemyLevel<20 or state.enemyLevel>22:return false
		elif state.get("enemyModelId") not in ["basica", "mata", "raio","rascunho-bicho-pau","rascunho-joaninha"] or state.enemyLevel<1 or state.enemyLevel>9:return false
	if value.kind=="trainer":
		var duel: Dictionary=preload("res://scripts/campaign/park_training.gd").duel(str(value.get("trainerId","")))
		if duel.is_empty():return false
		var old_xp:int=preload("res://scripts/campaign/park_training.gd").LEGACY_XP.get(value.get("trainerId",""),-1)
		if value.get("scene","")!=duel.scene or value.get("space","")!="parque-overworld-v1" or value.get("rewardXp",-1) not in [duel.xp,old_xp] or state.get("enemyModelId","")!=duel.species or int(state.get("enemyLevel",0))!=duel.level: return false
	if state.get("outcome") not in ["", "won", "lost", "fled"] or not state.get("partnerId") is String or not state.get("modelId") is String: return false
	for field in ["time", "intro", "duration"]:
		if not number(state.get(field)) or state[field] < 0: return false
	if value.kind == "morro":
		if not valid_morro_state(state):return false
		var scenes:Dictionary={"morro-1":"morro","morro-2":"morro-area-2","morro-3":"morro-area-3","morro-4":"morro-area-4","morro-5":"morro-area-5"}
		if value.has("districtContext"):
			var context:Variant=value.districtContext
			if not preload("res://scripts/campaign/district_rules.gd").valid_context(context) or context.district!="morro" or context.duel!=state.trailStage:return false
			if context.mode=="defense":
				var d:Dictionary=preload("res://scripts/campaign/district_rules.gd").definition("morro")
				if not d.stages.slice(0,4).any(func(s):return s.scene==value.get("scene") and s.npcId==context.opponent):return false
			elif value.get("scene")!=scenes.get(state.trailStage):return false
		elif value.get("scene")!=scenes.get(state.trailStage):return false
	if value.kind=="district":
		var context:Variant=value.get("districtContext")
		var rules=preload("res://scripts/campaign/district_rules.gd")
		if not rules.valid_context(context) or context.district not in ["bambuzal","beira-canal","feira","cais","industrial","palafitas","alto-da-serra","centro","lajes","porto","mirante"] or context.duel!=state.get("trailStage") or not valid_morro_state(state):return false
		var d:Dictionary=rules.definition(context.district)
		var stage:Dictionary=d.stages.filter(func(s):return s.id==context.duel)[0]
		if context.mode=="defense":
			if not d.stages.slice(0,4).any(func(s):return s.scene==value.get("scene") and s.npcId==context.opponent):return false
		elif value.get("scene")!=stage.scene:return false
		if value.get("space","")!="parque-overworld-v1":return false
		if state.get("enemyModelId")=="veskoro" and (context.district!="palafitas" or context.opponent!="caio-garca"):return false
	var actors: Array = state.actors if value.kind in ["morro","district"] else [state.get("p"), state.get("q")]
	for actor_value in actors:
		if not actor_value is Dictionary: return false
		var actor: Dictionary = actor_value
		for key in ["x", "y", "anchor", "hp", "hull", "energy", "vx", "vy", "attackCooldown", "skillCooldown", "skillTime", "evade", "dodgeCooldown", "guardTime", "guardCooldown", "counter", "hits", "score", "skillCount", "dodges", "lineCount", "blocks", "lineCooldown", "signatureCooldown", "signatureWindup", "phase", "recovery", "charge", "telegraph", "botFocus", "color"]:
			if not number(actor.get(key)): return false
		for key in ["guardHeld", "lineHeld", "signatureHeld", "boss", "strike", "maneuver"]:
			if not actor.get(key) is bool: return false
		if actor.color < 0 or actor.color > 3 or floor(actor.color) != actor.color: return false
		if not actor.get("stats") is Dictionary or not actor.get("lineMove") is Dictionary: return false
		for key in ["line", "energy", "attack", "defense", "speed", "regen"]:
			if not number(actor.stats.get(key)) or actor.stats[key] <= 0: return false
		if actor.has("pipeiroDodgeScale") and (not number(actor.pipeiroDodgeScale) or actor.pipeiroDodgeScale < .84 - .000001 or actor.pipeiroDodgeScale > 1.0): return false
		if not vector_data(actor.get("signatureAim")): return false
		if actor.has("dodgeDir") and not vector_data(actor.dodgeDir): return false
		if actor.evade > 0 and not actor.has("dodgeDir"): return false
		if not actor.lineMove.is_empty():
			if not number(actor.lineMove.get("elapsed")) or not vector_data(actor.lineMove.get("origin")) or not actor.lineMove.get("hit") is bool: return false
	return true

static func number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and absf(value) < 1e9

static func vector_data(value: Variant) -> bool:
	return value is Dictionary and value.size() == 1 and value.get("vector") is Array and value.vector.size() == 2 and number(value.vector[0]) and number(value.vector[1])

static func valid_morro(value: Variant) -> bool:
	if not value is Dictionary: return false
	for key in ["coins", "mastery", "wins", "losses"]:
		if not whole(value.get(key)): return false
	if value.mastery > 8: return false
	for key in ["stars", "fails"]:
		if not value.get(key) is Dictionary: return false
		for id in value[key]:
			if id not in ["morro-1", "morro-2", "morro-3", "morro-4", "morro-5"] or not whole(value[key][id]) or value[key][id] < 1 or value[key][id] > (3 if key == "stars" else 100): return false
	if not value.get("items") is Array or value.items.size() > 1: return false
	return value.items.is_empty() or value.items == ["rabiola-raio-de-sol"]

static func valid_morro_state(state: Dictionary) -> bool:
	if state.get("enemyModelId")=="veskoro":
		if not preload("res://scripts/campaign/veskoro_moves.gd").valid(state.get("veskoro")):return false
	elif state.has("veskoro"):return false
	var id: String = str(state.get("trailStage", ""))
	var definition:Dictionary=preload("res://scripts/campaign/morro_model.gd").stage_definition(id)
	if definition.is_empty(): return false
	if not state.get("actors") is Array or state.actors.size() != (3 if id == "morro-3" else 2): return false
	for key in ["roundNumber", "roundsToWin", "aiLevel"]:
		if not whole(state.get(key)) or state[key] < 1: return false
	if state.roundsToWin != int(definition.rounds) or state.aiLevel > 10: return false
	if not number(state.get("intermission")) or state.intermission < 0 or state.intermission > 3.2 or not state.get("roundMessage") is String: return false
	for index in state.actors.size():
		var actor: Variant = state.actors[index]
		if not actor is Dictionary or not actor.get("name") is String or not whole(actor.get("rounds")) or not actor.get("out") is bool or actor.get("slot") != index or not actor.get("style") is String or not number(actor.get("target")) or not number(actor.get("threatTime")): return false
	return state.get("p") == state.actors[0] and state.get("q") == state.actors[1]
