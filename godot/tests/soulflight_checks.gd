extends SceneTree

const Encounter = preload("res://scripts/campaign/encounter_model.gd")
const Rope = preload("res://scripts/campaign/soulflight_rope.gd")
var failures := 0

func check(condition: bool, label: String) -> void:
	if condition: return
	failures += 1
	push_error(label)

func _initialize() -> void:
	var rope := Rope.new()
	var anchor := Vector2(100, 585)
	var tip := Vector2(200, 300)
	rope.reset(anchor, tip)
	var step := 1.0 / 60
	for i in 120: rope.solve(anchor, tip, 12, step)
	check(rope.points.size() == 25 and rope.points[0] == anchor and rope.points[24] == tip, "fixed endpoints")
	var relaxed := rope.points[12].distance_to(anchor.lerp(tip,.5))
	check(relaxed > 42, "neutral line starts with a visibly bowed shape")
	var tugs := 0
	for i in 90:
		rope.advance(anchor, tip, -1, 0, step)
		rope.solve(anchor, tip, 12, step)
		if rope.tug == 1.0: tugs += 1
	check(rope.tension > .85, "reel generates tension")
	check(tugs == 1 and rope.tug == 0.0, "over-tension tugs once then settles while held")
	check(rope.points[12].distance_to(anchor.lerp(tip,.5)) < 10, "reel visibly pulls the bow taut")
	for i in 120:
		rope.advance(anchor, tip, 1, 0, step)
		rope.solve(anchor, tip, 12, step)
	check(rope.tension < .05, "release removes tension")
	check(rope.points[12].distance_to(anchor.lerp(tip,.5)) > relaxed+10, "released line gains visible slack")
	var settled := rope.points[12]
	for i in 45: rope.solve(anchor,tip,-20,step)
	check(rope.points[12].distance_to(settled) > 20.0, "wind changes the shape with fixed endpoints")
	var last := rope.points[12]
	for i in 60:
		var moving_tip := tip + Vector2(125.0*sin(float(i)*.08),-65.0*sin(float(i)*.08))
		rope.solve(anchor,moving_tip,14,step)
		check(rope.points[0] == anchor and rope.points[24] == moving_tip, "line remains pinned during a turn")
		check(rope.points[12].distance_to(last) < 25.0, "middle of line moves continuously during a turn")
		last = rope.points[12]
	var a := PackedVector2Array([Vector2.ZERO, Vector2(5, 10), Vector2(10, 10)])
	var b := PackedVector2Array([Vector2(0, 6), Vector2(5, 6), Vector2(8, 12)])
	check(Rope.crossing(a, b).valid, "simulated segment contact")
	var battle := Encounter.new({}, {"modelId": "mata", "level": 1})
	battle.soulflight = true
	battle.intro = 0
	for i in 12: battle.tick(step, {"x": 1})
	var x: float = battle.p.x
	battle.tick(step, {})
	check(battle.p.x > x and battle.p.vx > 0, "coasts after input")
	var enemy_start: float = battle.q.x
	for i in 120: battle.tick(step, {"x": -1 if i < 35 else 1, "reel": -.5})
	check(is_finite(battle.p.vx) and absf(battle.p.vx) < 600 and battle.q.x != enemy_start, "bounded reversal and enemy flight")
	check(battle.line_points(battle.p).size() == 25, "render uses simulated line")
	battle.player_rope.points = a
	battle.enemy_rope.points = b
	battle.p.strike = false
	var hits: Array = []
	battle._strike(battle.p, battle.q, hits)
	check(hits.is_empty(), "contact alone causes no damage")
	battle.p.strike = true
	battle.q.evade = .1
	battle._strike(battle.p, battle.q, hits)
	check(hits.is_empty(), "dodge prevents crossed-line damage")
	battle.q.evade = 0
	battle._strike(battle.p, battle.q, hits)
	check(hits.size() == 1 and not hits[0].body, "cut registers once on simulated crossing")
	battle.soulflight = false
	check(battle.line_points(battle.p).size() == 2, "legacy uses straight line")
	print("soulflight_checks: ", "OK" if failures == 0 else "FAIL")
	quit(int(failures > 0))
