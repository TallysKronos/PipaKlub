extends SceneTree

const Battle = preload("res://scripts/campaign/encounter_model.gd")
var failures := 0
var checks := 0

func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: ", description)

func _initialize() -> void:
	var duel = Battle.professor_duel()
	check(duel.soulflight and duel.uses_soulflight_pilot(), "professor uses the simulated rope")
	check(not Battle.new().uses_soulflight_pilot(), "ordinary encounters keep their combat rules")
	duel._resolve_pilot_cuts(.05, {"cut":true})
	check(duel.cut_buffer > 0 and duel.p.energy == 100, "pressing before a crossing reserves the attack without spending energy")
	duel.player_rope.points = PackedVector2Array([Vector2(90,585),Vector2(800,100)])
	duel.enemy_rope.points = PackedVector2Array([Vector2(910,585),Vector2(200,100)])
	duel._resolve_pilot_cuts(.05, {"cut":false})
	check(duel.p.strike and duel.p.energy == 88 and duel.cut_buffer == 0, "crossing consumes the queued attack once")
	check(duel.attack_notice(duel.q).active and not duel.q.strike, "rival telegraphs before attacking")
	duel.enemy_rope.points = PackedVector2Array([Vector2(910,585),Vector2(910,100)])
	for i in 12: duel._resolve_pilot_cuts(.05, {})
	check(not duel.q.strike and duel.q.energy == 100, "leaving the crossing cancels the rival strike")
	for i in 6: duel._resolve_pilot_cuts(.05, {"cut":true})
	check(duel.cut_buffer > 0 and duel.p.energy == 88, "holding a cut stays armed without spending energy outside a crossing")
	duel._move_fighter(duel.p, {"guard":true}, .016, 0.0)
	check(duel.p.guardTime > 0 and duel.p.dodgeCooldown >= 2.2, "guard also locks impulse")
	var old_energy: float = duel.p.energy
	duel._move_fighter(duel.p, {"dodge":true}, .016, 0.0)
	check(duel.p.evade == 0 and duel.p.energy >= old_energy, "shared cooldown rejects impulse after guard")
	var guarded = Battle.professor_duel()
	guarded.player_rope.points = PackedVector2Array([Vector2(90,585),Vector2(800,100)])
	guarded.enemy_rope.points = PackedVector2Array([Vector2(910,585),Vector2(200,100)])
	guarded.p.strike = true
	var open_hits: Array = []
	guarded._strike(guarded.p, guarded.q, open_hits)
	guarded.q.guardTime = .4
	var blocked_hits: Array = []
	guarded._strike(guarded.p, guarded.q, blocked_hits)
	check(blocked_hits.size() == 1 and is_equal_approx(blocked_hits[0].damage, open_hits[0].damage*.35), "guard reduces line damage by 65 percent")
	check(guarded.q.guardTime == 0 and guarded.q.blocks == 1, "first impact consumes guard")
	var fresh = Battle.professor_duel()
	fresh.player_rope.reset(Vector2(fresh.p.anchor,585), Vector2(fresh.p.x,fresh.p.y))
	var length: float = fresh.player_rope.length
	var start_y: float = fresh.p.y
	fresh._move_fighter(fresh.p, {"line":true}, .016, 0.0)
	check(fresh.player_rope.length < length-21 and fresh.p.y > start_y and fresh.p.energy < 90, "Rebicar shortens the rope and moves the pilot toward the anchor")
	var after_rebicar: float = fresh.player_rope.length
	fresh._move_fighter(fresh.p, {"line":true}, .016, 0.0)
	check(fresh.player_rope.length == after_rebicar, "holding Rebicar cannot repeat the maneuver")
	var restored := Battle.new()
	restored.restore(fresh.snapshot())
	check(restored.soulflight and restored.uses_soulflight_pilot(), "practice model retains its combat rules through the view snapshot")
	var flight = Battle.professor_duel()
	flight._move_fighter(flight.p,{"x":-1.0},.016,0.0)
	flight._move_fighter(flight.p,{"dodge":true},.016,0.0)
	check(flight.p.dodgeDir == Vector2.LEFT and flight.p.vx < -300.0,"neutral impulse keeps the last heading and starts immediately")
	for i in 16: flight._move_fighter(flight.p,{"x":1.0},.016,0.0)
	check(flight.p.vx > 0.0 and flight.p.flight_heading == Vector2.RIGHT,"pilot can steer out of impulse into the opposite direction")
	var tricks = Battle.professor_duel()
	var line := PackedVector2Array([Vector2(400,585),Vector2(400,100)])
	tricks.p.evade = .2
	tricks.p.dodgeDir = Vector2.RIGHT
	tricks.p.x = 420.0
	tricks.p.y = 290.0
	tricks._pilot_maneuvers(Vector2(380,290),Vector2(tricks.q.x,tricks.q.y),line,{})
	check(tricks.p.knot_return_until > tricks.time,"first impulse crossing marks the rival line")
	tricks.p.x = 380.0
	tricks.p.dodgeDir = Vector2.LEFT
	tricks.p.dash_crossed = false
	tricks._pilot_maneuvers(Vector2(420,290),Vector2(tricks.q.x,tricks.q.y),line,{})
	check(tricks.p.knot_until > tricks.time and tricks._consume_pilot_knot() == 1.65 and tricks._consume_pilot_knot() == 1.0,"return crossing grants exactly one amplified hit")
	var lasso = Battle.professor_duel()
	lasso.p.signatureCooldown = 0.0
	var lasso_center: Vector2 = lasso.pilot_lasso_center()
	var lasso_line: PackedVector2Array = lasso.line_points(lasso.q)
	var last := lasso_center+Vector2.RIGHT*105.0
	for i in range(1,65):
		var next := lasso_center+Vector2.from_angle(float(i)*TAU/60.0)*105.0
		lasso.p.x = next.x
		lasso.p.y = next.y
		lasso._pilot_maneuvers(last,Vector2(lasso.q.x,lasso.q.y),lasso_line,{})
		last = next
	check(lasso.pilot_lasso_ready(),"a full orbit arms Laço de Vento")
	lasso.intro = 0.0
	var old_line: float = lasso.q.hp
	lasso.tick(.016,{"signature":true})
	check(lasso.q.hp < old_line and not lasso.pilot_lasso_ready() and lasso.p.signatureWindup == 0.0,"confirmation spends Laço and leaves the regular special idle")
	var recovery = Battle.professor_duel()
	recovery.p.hp = 50.0
	recovery._pilot_maneuvers(Vector2(recovery.p.x,recovery.p.y),Vector2(recovery.q.x,recovery.q.y),recovery.line_points(recovery.q),{"heal":true})
	recovery._apply_hit({"target":recovery.p,"body":false,"damage":4.0})
	check(recovery.p.heal_until == 0 and recovery.p.get("heal_uses",2) == 2,"a cut interrupts recovery and preserves the dose")
	recovery.p.heal_until = .65
	recovery.time = .66
	recovery._finish_pilot_heal()
	check(recovery.p.hp == 71.0 and recovery.p.heal_uses == 1,"completed recovery heals the line and spends one dose")
	recovery.p.hull = 20.0
	check(is_equal_approx(recovery.pilot_score(recovery.p),.455),"timeout score counts both line and structure")
	var adaptation = Battle.professor_duel()
	adaptation.p.x = 540.0
	adaptation.p.y = 285.0
	adaptation.q.x = 565.0
	adaptation.q.y = 350.0
	var normal_steer: Dictionary = adaptation._trainer_input(.016)
	adaptation._record_pilot_escape(Vector2(0,-40))
	check(adaptation._trainer_input(.016) == normal_steer,"one escape does not alter the rival route")
	adaptation.time += 3.0
	var comparison: Dictionary = adaptation._trainer_input(.016)
	adaptation._record_pilot_escape(Vector2(8,-42))
	check(adaptation._trainer_input(.016).y < comparison.y-.2,"repeated upward escape makes Nozinho cover the higher lane")
	adaptation.pilot_ceiling = 190.0
	adaptation.p.y = 192.0
	for i in 25: adaptation._move_fighter(adaptation.p,{"y":-1},.016,0.0)
	check(adaptation.p.y >= 190.0 and adaptation.p.y <= 192.0,"pilot eases into the view's safe ceiling")
	var pacing = Battle.professor_duel()
	pacing._apply_hit({"target":pacing.q,"body":false,"damage":20.0})
	check(pacing.q.hp > 65.0 and pacing._rival_reposition_until > pacing.time,"Nozinho survives opening pressure and starts repositioning after a hit")
	var separation = Battle.professor_duel()
	separation.p.x = 500.0
	separation.q.x = 520.0
	separation.p.y = 300.0
	separation.q.y = 300.0
	separation._move_fighter(separation.p,{},.016,0.0)
	check(separation.p.x < 500.0,"close bodies gradually separate while flying")
	var rejected = Battle.professor_duel()
	rejected.p.energy = 0.0
	rejected._resolve_pilot_cuts(.05,{"cut":true})
	for i in 4: rejected._resolve_pilot_cuts(.05,{})
	check(rejected.cut_rejection == "Sem energia" and rejected.p.energy == 0.0,"expired buffered cut explains its cause without spending energy")
	var held_cut = Battle.professor_duel()
	held_cut.player_rope.points = PackedVector2Array([Vector2(90,585),Vector2(800,100)])
	held_cut.enemy_rope.points = PackedVector2Array([Vector2(910,585),Vector2(200,100)])
	held_cut._resolve_pilot_cuts(.016,{"cut":true})
	held_cut.p.attackCooldown = .3
	held_cut.p.strike = false
	held_cut._resolve_pilot_cuts(.016,{"cut":true})
	check(not held_cut.p.strike and held_cut.p.energy == 88,"held attack respects the full cooldown")
	held_cut.p.attackCooldown = 0
	held_cut._resolve_pilot_cuts(.016,{"cut":true})
	check(held_cut.p.strike and held_cut.p.energy == 76,"held attack cuts the next valid opening without a second press")
	print("SOULFLIGHT PILOT: ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
