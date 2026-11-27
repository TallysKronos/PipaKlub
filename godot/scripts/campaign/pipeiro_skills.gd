extends RefCounted

const Identity = preload("res://scripts/campaign/pipeiro_identity.gd")
const BRANCHES := ["Exploração", "Batalha", "Criação"]
const ROWS := [
	["rabiolas", "trilha", "rastros"],
	["manobra", "folego", "esquiva"],
	["encaixe", "nos", "acabamento"],
]
const SKILLS := {
	"rabiolas": ["Olho para Rabiolas", "buscar", "Aumenta a chance de obter rabiolas ao vencer encontros selvagens.", 3, "", 3, "+%d pontos percentuais na chance de drop"],
	"trilha": ["Leitura de Trilha", "map", "Encontre Soulmonsters selvagens com menos passos nas áreas com encontros.", 3, "rabiolas", 5, "−%d%% na distância para um encontro"],
	"rastros": ["Rastros Frescos", "tail", "Reduz o número de vitórias selvagens sem drop necessário para garantir uma rabiola.", 2, "rabiolas", 1, "−%d vitórias sem drop para a garantia"],
	"manobra": ["Linha Ágil", "dodge", "Aumenta a velocidade de condução do parceiro em batalha.", 3, "", 2, "+%d%% de velocidade em batalha"],
	"folego": ["Pulso Constante", "energy", "Acelera a recuperação de energia do parceiro entre ataques.", 3, "manobra", 5, "+%d%% de recuperação de energia"],
	"esquiva": ["Retomada Rápida", "dash", "Reduz a espera entre esquivas em batalha.", 2, "manobra", 8, "−%d%% de recarga da esquiva"],
	"encaixe": ["Mão de Artesão", "workshop", "Amplia a tolerância ao encaixar varetas e recortes na bancada.", 3, "", 5, "+%d%% de tolerância no encaixe"],
	"nos": ["Nó Firme", "line", "Amplia a faixa de acerto ao amarrar a linha da pipa.", 3, "encaixe", 12, "+%d%% de largura na faixa do nó"],
	"acabamento": ["Acabamento Almático", "emblems", "Melhora o bônus permanente dos Soulmonsters criados na oficina, até o teto de 12%.", 2, "encaixe", 1, "+%d p.p. no bônus de criação"],
}

static func rank(player: Dictionary, id: String) -> int:
	return int(player.get("pipeiroSkills", {}).get(id, 0))

static func available(player: Dictionary) -> int:
	var earned := Identity.tamer_level(int(player.get("tamerXp", 0))) - 1
	for value in player.get("pipeiroSkills", {}).values():
		earned -= int(value)
	return maxi(0, earned)

static func valid(player: Dictionary) -> bool:
	var ranks: Variant = player.get("pipeiroSkills", {})
	if not ranks is Dictionary: return false
	var spent := 0
	for id in ranks:
		if not SKILLS.has(id): return false
		var value: Variant = ranks[id]
		if not (value is int or value is float) or value != floorf(value) or value < 1 or value > SKILLS[id][3]: return false
		var prerequisite: String = SKILLS[id][4]
		if not prerequisite.is_empty() and float(ranks.get(prerequisite, 0)) < 2: return false
		spent += int(value)
	return spent <= Identity.tamer_level(int(player.get("tamerXp", 0))) - 1

static func block_reason(player: Dictionary, id: String) -> String:
	if not Identity.issued(player): return "Conclua o treino com o Sr. Assis."
	var skill: Array = SKILLS[id]
	if rank(player, id) >= int(skill[3]): return "Nível máximo alcançado."
	var prerequisite: String = skill[4]
	if not prerequisite.is_empty() and rank(player, prerequisite) < 2:
		return "Requer %s no nível 2." % SKILLS[prerequisite][0]
	if available(player) == 0: return "Você precisa de 1 ponto de habilidade."
	return ""

static func enhance(player: Dictionary, id: String) -> bool:
	if not SKILLS.has(id) or not block_reason(player, id).is_empty(): return false
	var ranks: Dictionary = player.get("pipeiroSkills", {}).duplicate()
	ranks[id] = rank(player, id) + 1
	player.pipeiroSkills = ranks
	return true

static func effect(id: String, level: int) -> String:
	return SKILLS[id][6] % (int(SKILLS[id][5]) * level)

static func apply_battle(player: Dictionary, state: Dictionary) -> void:
	var speed := rank(player, "manobra")
	var recovery := rank(player, "folego")
	var dodge := rank(player, "esquiva")
	if speed + recovery + dodge == 0: return
	if not state.get("p") is Dictionary or not state.p.get("stats") is Dictionary: return
	var fighter: Dictionary = state.p
	for key in ["speed", "regen"]:
		if not fighter.stats.get(key) is float and not fighter.stats.get(key) is int: return
	fighter.stats.speed *= 1.0 + speed * .02
	fighter.stats.regen *= 1.0 + recovery * .05
	fighter.pipeiroDodgeScale = 1.0 - dodge * .08
	if state.get("actors") is Array and not state.actors.is_empty():
		state.actors[0] = fighter.duplicate(true)

static func encounter_distance(player: Dictionary) -> float:
	return 1.0 - .05 * rank(player, "trilha")

static func wild_drop(player: Dictionary, record: Dictionary, roll: float) -> bool:
	return not record.intro or record.misses >= 7 - rank(player, "rastros") or roll < .25 + .03 * rank(player, "rabiolas")
