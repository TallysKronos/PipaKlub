extends RefCounted
## Port of player_opening's local narrative transitions (017_kael_opening.sql).
const BIRTH := "story-kael-birthday-v1"
const Progression = preload("res://scripts/campaign/progression.gd")
var session: Node

func _init(local_session: Node) -> void:
	session = local_session

static func partner_name(player: Dictionary) -> String:
	for partner: Dictionary in player.get("partners", []):
		if partner.get("origin", "") == BIRTH:
			return partner.get("personalName", "Rabbito")
	return "Rabbito"

static func objective(player: Dictionary, checkpoint: Dictionary) -> String:
	if checkpoint.get("kind") == "opening":
		var step := int(checkpoint.get("step", 0))
		if step <= 2: return "Acompanhe a final de Kronasta na TV do quarto."
		if step <= 4: return "Termine a armação da pipa na bancada do quarto."
		if step <= 6: return "Procure a rabiola de que Kael se lembra nas caixas da mãe."
		if step <= 8: return "Prenda a rabiola na pipa e veja se ela responde."
		if step <= 10: return "Descubra quem está correndo pelo quarto e escolha um nome."
		if step == 11: return "Escute %s e converse com sua mãe sobre o elo." % partner_name(player)
		if step == 12: return "Desça com %s para encontrar sua mãe." % partner_name(player)
		if step == 13 and not player.get("flags", {}).get("heleanaLetterReceived", false):
			return "Converse com sua mãe antes de sair de casa."
	if player.get("journey", {}).get("phase", "") == "choose" or checkpoint.get("kind") in ["starter", "workshop"]:
		return "Escolha a próxima pipa com o Sr. Assis e termine a montagem na oficina."
	if checkpoint.get("kind") == "practice" or player.get("flags", {}).get("heleanaLetterDelivered", false):
		return "Treine com o Sr. Assis no laboratório para aprender a conduzir a linha."
	return "Leve o módulo de sua mãe ao Sr. Assis, no laboratório."

func finish_broadcast(expected: int) -> Dictionary:
	var saved: Dictionary=session.snapshot()
	if saved.is_empty() or saved.checkpoint.get("kind")!="opening" or int(saved.checkpoint.step)!=expected or expected not in [0,1]:
		return {"status":"wrong_step"}
	# Both broadcast lines have no rewards; persist the film-to-room handoff once.
	return session.commit_operation("opening-broadcast-%d" % expected,{"kind":"opening","step":2},saved.player)

func advance(expected: int) -> Dictionary:
	var saved: Dictionary = session.snapshot()
	if saved.is_empty() or saved.checkpoint.get("kind") != "opening" or saved.checkpoint.step != expected or expected == 10 or expected >= 14:
		return {"status": "wrong_step"}
	var player: Dictionary = saved.player
	if expected == 6:
		player.flags.ancientTailReceived = true
	if expected == 8:
		player.flags.ancientTailAttached = true
	if expected == 11:
		player.flags.openingNightEnded = true
	if expected == 13 and not player.flags.get("heleanaLetterReceived",false):
		player.flags.heleanaLetterReceived = true
		player.inventory[preload("res://scripts/campaign/heleana_letter.gd").ID] = 1
	return session.commit_operation("opening-step-%d" % expected, {"kind": "opening", "step": expected + 1}, player)

func receive_letter() -> Dictionary:
	# Compatibility for existing callers; the reward is now the memory module.
	return receive_module()

func receive_module() -> Dictionary:
	var saved:Dictionary=session.snapshot()
	if saved.is_empty() or saved.checkpoint.get("kind")!="opening" or saved.checkpoint.get("step")!=13:
		return {"status":"wrong_step"}
	if saved.player.flags.get("heleanaLetterReceived",false):return {"status":"already_applied"}
	saved.player.flags.heleanaLetterReceived=true
	saved.player.inventory[preload("res://scripts/campaign/heleana_letter.gd").ID]=1
	return session.commit_operation("opening-letter-received-v1",saved.checkpoint,saved.player)

func name_partner(value: String) -> Dictionary:
	var saved: Dictionary = session.snapshot()
	if saved.is_empty() or saved.checkpoint.get("kind") != "opening" or saved.checkpoint.step != 10 or not saved.player.flags.get("ancientTailAttached", false):
		return {"status": "wrong_step"}
	var personal_name := value.strip_edges()
	if personal_name.is_empty():
		personal_name = "Rabbito"
	if personal_name.length() > 24:
		return {"status": "invalid_name"}
	for index in personal_name.length():
		if personal_name.unicode_at(index) < 32 or personal_name.unicode_at(index) == 127:
			return {"status": "invalid_name"}
	var player: Dictionary = saved.player
	# One birth UUID is generated only when committing the named partner.
	var bytes := Crypto.new().generate_random_bytes(16)
	bytes[6] = (bytes[6] & 15) | 64
	bytes[8] = (bytes[8] & 63) | 128
	var raw := bytes.hex_encode()
	var uuid := "%s-%s-%s-%s-%s" % [raw.substr(0, 8), raw.substr(8, 4), raw.substr(12, 4), raw.substr(16, 4), raw.substr(20)]
	player.partners.append({"id": uuid, "modelId": "rabbito", "personalName": personal_name,
		"xp": 0, "craftBonus": 0, "condition": {"line": 100, "structure": 100},
		"origin": BIRTH, "certification": "unverified"})
	player.equippedPartnerId = uuid
	Progression.acquire(player, "rabbito")
	return session.commit_operation(BIRTH, {"kind": "opening", "step": 11}, player)
