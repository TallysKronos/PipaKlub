extends SceneTree
const Front = preload("res://scripts/campaign/front_end.gd")
const Store = preload("res://scripts/campaign/save_store.gd")
const State = preload("res://scripts/campaign/state.gd")
const Duel = preload("res://scripts/campaign/professor_line_duel.gd")
var errors := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		printerr("FAIL ", message)
		errors += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var rules := Duel.new()
	check(not rules.resolve("pull") and rules.round_no == 1,"no cut without crossing")
	for action in ["climb","jump","cross","release","cross","pull"]:
		check(rules.resolve(action),"legal action "+action)
	check(rules.outcome == "lost","missed jump spent the altitude advantage")
	rules = Duel.new()
	for action in ["climb","cross","pull"]: rules.resolve(action)
	check(rules.outcome == "won" and not rules.resolve("give"),"height wins and result is final")
	var front := Front.new()
	var folder := ProjectSettings.globalize_path("res://../.local/qa/treino-"+State.new_id())
	front.session._store = Store.new(folder)
	front.preferences.storage_path = folder.path_join("prefs.cfg")
	root.add_child(front)
	var player: Dictionary = front.session.start("slot-1").data.player
	player.partners = [{"id":"first","modelId":"rabbito","personalName":"Brisa","xp":0,"craftBonus":0}]
	player.equippedPartnerId = "first"
	player.journey = {"lesson":0,"phase":"practice"}
	check(front.session.checkpoint({"kind":"practice","lesson":0},player).status=="ok","training checkpoint")
	front.preferences.reduced_motion = true
	front._show_saved()
	await process_frame
	check(front.battle.is_practice() and front.battle.model.uses_soulflight_pilot(),"campaign training resumes Soulflight")
	front.queue_free()
	await process_frame
	print("Treino do professor: ", errors, " falhas")
	quit(1 if errors else 0)
