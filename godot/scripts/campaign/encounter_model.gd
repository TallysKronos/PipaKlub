extends "res://scripts/campaign/first_flight_model.gd"
const Pacing = preload("res://scripts/campaign/park_pacing.gd")
const Rope = preload("res://scripts/campaign/soulflight_rope.gd")
var soulflight := OS.get_environment("PIPAKLUB_SOULFLIGHT") == "1"
const CUT_BUFFER := .18
const RIVAL_CUT_WINDUP := .72
const REBICAR_COST := 12.0
const PILOT_LASSO_COST := 32
const PILOT_LASSO_RADIUS := 105.0
const PILOT_TENSION_IDEAL := .65
var cut_buffer := 0.0
var cut_held := false
var rival_cut_windup := 0.0
var rival_cut_recovery := 0.0
var rival_cut_segment := .6
var pilot_ceiling := 70.0
var _warned_from := Vector2.ZERO
var _last_escape := Vector2.ZERO
var _escape_repetitions := 0
var _last_escape_at := -10.0
var _intercept_until := 0.0
var _rival_reposition_until := 0.0
var _rival_lane := 1.0
var cut_rejection := ""
var cut_rejection_until := 0.0
var player_rope := Rope.new()
var enemy_rope := Rope.new(-1.0)

func line_points(actor: Dictionary) -> PackedVector2Array:
	var anchor := Vector2(actor.anchor,585)
	var tip := Vector2(actor.x,actor.y)
	if not soulflight: return PackedVector2Array([anchor,tip])
	var rope := player_rope if is_same(actor, p) else enemy_rope
	if rope.points.is_empty(): rope.reset(anchor,tip)
	return rope.points

func line_tension(actor: Dictionary) -> float:
	if not soulflight: return 0.0
	return player_rope.tension if is_same(actor, p) else enemy_rope.tension

func _fly(actor: Dictionary, direction: Vector2, raw: Dictionary, dt: float, wind: float) -> void:
	var player := is_same(actor, p)
	var rope := player_rope if player else enemy_rope
	var position := Vector2(actor.x, actor.y)
	var anchor := Vector2(actor.anchor, 585)
	var pilot := uses_soulflight_pilot()
	if rope.points.is_empty(): rope.reset(anchor,position)
	var reel := float(raw.get("reel", 0.0))
	if not player:
		if pilot:
			var reserve := rope.length - anchor.distance_to(position)
			var desired := -24.0 if rival_cut_windup > 0 else 56.0
			reel = clampf((desired-reserve)/60.0,-.55,.95)
		else:
			reel = .65 if rope.tension > .36 or contact(p,actor).get("valid",false) else -.35 if contact(actor,p).get("valid",false) else 0.0
	var gust := wind if pilot else wind + sin(time * 2.1) * 14.0
	var rebicar_velocity := Vector2.ZERO
	if player and pilot and raw.get("rebicar", false):
		rope.length = maxf(155.0, rope.length - 22.0)
		rebicar_velocity = position.direction_to(anchor) * lerpf(95.0, 255.0, rope.tension)
	var pull := rope.advance(anchor, position, reel, gust, dt)
	var target := direction.limit_length() * float(actor.stats.speed)
	if pilot:
		if target.y < 0.0:
			target.y *= smoothstep(0.0,52.0,position.y-pilot_ceiling)
		var other: Dictionary = q if player else p
		var gap := position-Vector2(other.x,other.y)
		if gap.length() < 94.0 and actor.evade <= 0.0 and other.evade <= 0.0:
			var away := gap.normalized() if gap.length() > .1 else Vector2(-1 if player else 1,0)
			target += away * (94.0-gap.length()) * 2.2
	if actor.evade > 0 and not pilot:
		target = actor.dodgeDir * 528.0
	var response := 9.5 if (model_id if player else enemy_model_id) == "rabbito" else 6.8
	if pilot and actor.skillTime > 0 and actor.color == 0:
		response *= 1.65
	if pilot and actor.evade > 0:
		response *= .45
	var velocity := Vector2(actor.vx, actor.vy).lerp(target + Vector2(gust, -4), 1 - exp(-response * dt))
	velocity += pull * dt + rebicar_velocity + raw.get("flight_impulse", Vector2.ZERO)
	if pilot and rope.tug == 1.0:
		velocity += position.direction_to(anchor)*25.0
	actor.x = clampf(position.x + velocity.x * dt, 55, 945)
	actor.y = clampf(position.y + velocity.y * dt, pilot_ceiling if pilot else 70.0, 480)

const Levels = preload("res://scripts/campaign/partner_levels.gd")
## Single-round local Lacertubo encounter. Contact/costs/armor follow src/engine.js.
## Does not implement online rooms, specialization classes or the six line loadouts.
var outcome := ""
var intro := 3.2
var duration := 120.0
var partner_id := ""
var model_id := "rabbito"
var enemy_model_id := "lacertubo"
var enemy_level := Pacing.BOSS_LEVEL
## Consecutive losses to this story duel (Progression.story_assist, up to 2): each one
## lowers the boss's reading a step and its damage by 10%.
var assist := 0
signal damage_applied(event: Dictionary)
signal combat_feedback(event: Dictionary)
signal signature_started(id:String,enemy:bool)

func _apply_hit(hit: Dictionary) -> void:
	var target: Dictionary = hit.target
	var field: String = "hull" if hit.body else "hp"
	var previous: float = target[field]
	var multiplier:=boss_damage(enemy_level)*(1.0-.1*assist) if is_same(target,p) and q.get("bossScaled",false) else 1.0
	if p.has("level") and q.has("level"):
		var lower: Dictionary=p if p.level<q.level else q
		var penalty:=Pacing.level_penalty(absi(int(p.level)-int(q.level)))
		multiplier*=1.0+penalty if is_same(target,lower) else 1.0-penalty
	target[field] = maxf(0, previous - hit.damage*multiplier)
	if is_same(target,q) and q.get("mormacoForm","")=="normal":
		if field=="hp":
			target.hp=maxf(target.hp,target.stats.line*.7)
		else:
			target.hull=maxf(target.hull,1.0)
			target.hp=maxf(target.stats.line*.7,target.hp-(previous-target.hull))
	var amount: float = previous - target[field]
	if amount > 0:
		if uses_soulflight_pilot() and is_same(target,q):
			q.practiceHits = int(q.get("practiceHits",0))+1
			_rival_lane = -_rival_lane
			_rival_reposition_until = time+2.0
			q.practiceDefendAt = time+2.4
			rival_cut_windup = 0.0
			rival_cut_recovery = maxf(rival_cut_recovery,1.1)
		if not hit.body and target.get("heal_until",0.0) > 0:
			target.heal_until = 0.0
			target.heal_ready = time + 3.0
			combat_feedback.emit({"kind":"heal_interrupted","point":Vector2(target.x,target.y)})
		var event := {"amount":amount,"body":hit.body,"point":hit.get("point",Vector2(target.x,target.y)),"player":is_same(target,p),"critical":hit.get("critical",false),"color":hit.get("color",0),"kind":"cut" if not hit.body else "hit","cut_line":target.hp<=0}
		event.broke_hull = bool(hit.body) and target.hull <= 0
		if hit.has("direction"): event.direction = hit.direction
		damage_applied.emit(event)

static func level_for_xp(xp: float) -> int:
	return Levels.level_for_xp(xp)

static func xp_for_level(level: int) -> int:
	return Levels.xp_for_level(level)

static func stats(level: int, bonus: float = 0) -> Dictionary:
	var f := (clampi(level, 1, 50) - 1) / 49.0
	var result := {"line": roundf(100 + 20 * f), "energy": roundf(100 + 15 * f), "attack": 1 + .12 * f, "defense": 1 + .1 * f, "speed": 165 * (1 + .08 * f), "regen": 18 * (1 + .1 * f)}
	# Bônus de criação (até 12%) + bônus do estágio de evolução (jovem 6%, adulto 12%).
	for key in result: result[key] = snappedf(result[key] * (1 + clampf(bonus, 0, 24) / 100), .000001)
	return result

func _init(partner: Dictionary = {}, enemy: Dictionary = {}) -> void:
	super(0)
	partner_id = partner.get("id", "")
	model_id = partner.get("modelId", "rabbito")
	p = _fighter(172, 90, stats(level_for_xp(partner.get("xp", 0)), partner.get("craftBonus", 0) + preload("res://scripts/campaign/evolution.gd").bonus(model_id)))
	p.level=level_for_xp(partner.get("xp",0))
	q = _fighter(828, 910, {"line": 210.0, "energy": 125.0, "attack": 1.12, "defense": 1.05, "speed": 157.0, "regen": 19.0})
	p.color = {"rabbito": 0, "basica": 0, "mata": 2, "azulao": 3, "raio": 1, "lacertubo": 2}.get(preload("res://scripts/campaign/evolution.gd").root(model_id), 0)
	q.color = 2
	q.boss = true
	if not enemy.is_empty():
		enemy_model_id = enemy.modelId
		enemy_level = enemy.level
		q = _fighter(828, 910, stats(enemy_level))
		q.color = {"basica": 0, "mata": 2, "raio": 1}.get(enemy_model_id, 0)
		intro = 3.0
		duration = 60.0
	q.level=enemy_level
	p.hp *= partner.get("condition", {}).get("line", 100) / 100.0
	p.hull *= partner.get("condition", {}).get("structure", 100) / 100.0

static func professor_duel():
	var match_model = load("res://scripts/campaign/encounter_model.gd").new(
		{"modelId": "rabbito"}, {"modelId": "nozinho", "level": 1})
	match_model.intro = 1.0
	match_model.duration = 75.0
	match_model.q.name = "Sr. Assis"
	match_model.q.trainingRank = 1
	match_model.q.professorPractice = true
	match_model.q.soulflightPilot = true
	match_model.soulflight = true
	match_model.q.x = 570.0
	match_model.q.y = 220.0
	match_model.q.stats.line = 105.0
	match_model.q.stats.attack = .55
	match_model.q.stats.speed = 125.0
	match_model.q.hp = 105.0
	match_model.q.hull = 105.0
	return match_model

func uses_soulflight_pilot() -> bool:
	return q.get("soulflightPilot", false)

func _fighter(x: float, anchor: float, attributes: Dictionary) -> Dictionary:
	var actor := _player(x, 290, anchor)
	actor.merge({"stats": attributes, "hp": attributes.line, "hull": attributes.line, "energy": attributes.energy, "boss": false,
		"phase": 1, "recovery": 0.0, "charge": 0.0, "telegraph": 0.0, "botFocus": -.4,
		"signatureCooldown": 6.0, "strike": false, "maneuver": false, "lineHeld": false, "signatureHeld": false}, true)
	return actor

func contact_hint(a: Dictionary, b: Dictionary) -> Dictionary:
	return contact(a, b) if soulflight else super.contact_hint(a, b)

func contact(a: Dictionary, b: Dictionary) -> Dictionary:
	var crossing := Rope.crossing(line_points(a), line_points(b)) if soulflight else super.contact(a, b)
	if not crossing.is_empty() and a.color == 3 and a.skillTime > 0:
		crossing.valid = crossing.own >= .35 and crossing.own <= .95 and crossing.enemy >= .15 and crossing.enemy <= .92
	return crossing

## Story bosses (q.boss with a campaign level) were plain Lv.N stats, so every duel from
## Navalha (Nv.30) to Jamile (Nv.50) lasted ~14 s and was won with 65% line left
## (tools/story_balance.gd). They get boss line and a reading that climbs with level.
## Bosses below Nv.26 (the park's Lacertubo and its original trace) keep their authored fight.
## Measured from the Mormaço (Nv.27) up; earlier bosses keep their authored fight.
const SCALED_FROM := 26

static func boss_line_scale(level: int) -> float:
	return clampf(1.9 + .04 * (level - 30), 1.9, 2.7)

## Longer duels without faster deaths: a scaled boss hits for less, and a little
## harder toward the final (×0.65 at Nv.30, ×0.73 at Nv.50).
static func boss_damage(level: int) -> float:
	return lerpf(.65, .73, clampf((level - 30) / 20.0, 0, 1))

static func boss_skill(level: int, phase: int) -> int:
	if level < SCALED_FROM: return 7 if phase == 2 else 6
	return clampi(4 + (level - 30) / 6 + (1 if phase == 2 else 0), 3, 10)

static func recovery_scale(skill: int) -> float:
	return clampf(1.0 - .06 * (skill - 6), .7, 1.15)

func _scale_boss() -> void:
	if not q.boss or q.get("bossScaled", false) or enemy_level < SCALED_FROM: return
	q.bossScaled = true
	var scale := boss_line_scale(enemy_level)
	var hp_ratio: float = q.hp / q.stats.line
	var hull_ratio: float = q.hull / q.stats.line
	q.stats.line = roundf(q.stats.line * scale)
	q.hp = q.stats.line * hp_ratio
	q.hull = q.stats.line * hull_ratio

func tick(delta: float, input: Dictionary) -> void:
	if not outcome.is_empty(): return
	_scale_boss()
	var dt := clampf(delta, 0, .05)
	time += dt
	if intro > 0:
		intro = maxf(0, intro - dt)
		return
	duration = maxf(0, duration - dt)
	var wind := wind_strength()
	var player_before := Vector2(p.x,p.y)
	var rival_before := Vector2(q.x,q.y)
	var rival_line_before := line_points(q) if uses_soulflight_pilot() else PackedVector2Array()
	_move_fighter(p, input, dt, wind)
	_move_fighter(q, _boss_input(dt) if q.boss else _trainer_input(dt) if q.has("trainingRank") else _wild_input(dt), dt, wind)
	preload("res://scripts/campaign/guardian_hazards.gd").advance(self, dt)
	if soulflight:
		player_rope.solve(Vector2(p.anchor, 585), Vector2(p.x, p.y), wind, dt)
		enemy_rope.solve(Vector2(q.anchor, 585), Vector2(q.x, q.y), wind, dt)
	var hits: Array = []
	if q.boss: _signature_hit(q, p, dt, q.get("mormacoForm","")!="normal", hits)
	var wants_signature: bool = input.get("signature", false) and not preload("res://scripts/campaign/evolution.gd").signature(model_id).is_empty()
	if uses_soulflight_pilot():
		_pilot_maneuvers(player_before,rival_before,rival_line_before,input)
		if wants_signature and pilot_lasso_ready() and p.signatureWindup <= 0:
			if not p.signatureHeld and p.signatureCooldown <= 0 and p.energy >= PILOT_LASSO_COST and p.guardTime <= 0 and p.evade <= 0:
				p.energy -= PILOT_LASSO_COST
				p.signatureCooldown = 10.0
				p.lasso_until = 0.0
				q.lasso_slow_until = time + 1.6
				hits.append({"target":q,"body":false,"damage":28.0*_consume_pilot_knot(),"point":pilot_lasso_center(),"color":0})
			p.signatureHeld = true
			wants_signature = false
	_signature_hit(p, q, dt, wants_signature, hits, input.get("signature",false) if uses_soulflight_pilot() else false)
	if uses_soulflight_pilot():
		_resolve_pilot_cuts(dt, input)
	_strike(p, q, hits)
	_strike(q, p, hits)
	_tyler_assist(dt,hits)
	for hit in hits:
		_apply_hit(hit)
	if uses_soulflight_pilot(): _finish_pilot_heal()
	if p.hp <= 0 or p.hull <= 0: outcome = "lost"
	elif q.get("platyxRefusal","")=="pending" and q.hp<=q.stats.line*.5:
		q.platyxRefusal="stopped"
		q.hp=maxf(q.hp,q.stats.line*.5)
		outcome="won"
	elif q.get("mormacoForm","")=="normal" and q.hp<=q.stats.line*.7:
		q.mormacoForm="ambush"
		outcome="won"
	elif q.get("platyxRefusal","")=="pending" and (q.hull<=0 or duration<=0): outcome = "lost"
	elif q.hp <= 0 or q.hull <= 0: outcome = "won"
	elif duration <= 0:
		if not q.boss and not q.get("professorPractice", false) and q.hp == p.hp:
			# The original starts another round on a tied timeout, preserving hull wear.
			duration = 60.0
			intro = 3.0
			for actor in [p, q]:
				actor.hp = actor.stats.line
				actor.energy = actor.stats.energy
				actor.x = 172.0 if actor == p else 828.0
				actor.y = 290.0
				actor.lineMove = {}
				actor.signatureWindup = 0.0
				actor.skillTime = 0.0
				actor.skillCooldown = 0.0
				actor.attackCooldown = 0.0
				actor.lineCooldown = 0.0
		elif q.get("professorPractice", false):
			outcome = "won" if pilot_score(p) > pilot_score(q) else "lost"
		else: outcome = "lost" if q.boss or q.hp > p.hp else "won"
	complete = not outcome.is_empty()

static func pilot_score(actor: Dictionary) -> float:
	return .5 * (actor.hp + actor.hull) / float(actor.stats.line)

func pilot_lasso_center() -> Vector2:
	return Rope.sample(line_points(q),.61)

func pilot_lasso_ready() -> bool:
	return p.get("lasso_until",0.0) > time

func _pilot_maneuvers(before: Vector2, rival_before: Vector2, rival_line_before: PackedVector2Array, input: Dictionary) -> void:
	var now := Vector2(p.x,p.y)
	if p.get("knot_until",0.0) > time:
		var escape: Vector2 = q.get("knot_escape",Vector2.ZERO)
		q.knot_distance = maxf(0.0,float(q.get("knot_distance",0.0)) + (Vector2(q.x,q.y)-rival_before).dot(escape))
		if q.knot_distance >= 30.0: p.knot_until = 0.0
	elif p.evade > 0 and not p.get("dash_crossed",false):
		var fraction := Rope.crossed_fraction(rival_line_before,before,now)
		if fraction >= .22 and fraction <= .87:
			p.dash_crossed = true
			if p.get("knot_return_until",0.0) <= time:
				p.knot_return_until = time + 3.2
				p.knot_segment = fraction
				p.knot_out = p.dodgeDir
				p.dodgeCooldown = minf(p.dodgeCooldown,.55)
				p.guardCooldown = minf(p.guardCooldown,.55)
			elif absf(fraction - float(p.knot_segment)) <= .15 and p.dodgeDir.dot(p.knot_out) < -.5:
				p.knot_return_until = 0.0
				p.knot_until = time + 4.0
				p.knot_segment = fraction
				q.knot_escape = -p.dodgeDir
				q.knot_escape_at = time + .7
				q.knot_distance = 0.0
	if not pilot_lasso_ready() and p.signatureCooldown <= 0.0:
		var center := pilot_lasso_center()
		var previous := before - Rope.sample(rival_line_before,.61)
		var offset := now - center
		if absf(offset.length() - PILOT_LASSO_RADIUS) <= 40.0 and absf(previous.length() - PILOT_LASSO_RADIUS) <= 40.0 and now.distance_squared_to(before) > .1:
			var turn := previous.angle_to(offset)
			if absf(turn) < .4: p.lasso_progress = float(p.get("lasso_progress",0.0)) + turn
			p.lasso_resume = time + .4
			if absf(p.get("lasso_progress",0.0)) >= TAU:
				p.lasso_until = time + 3.0
				p.lasso_progress = 0.0
		elif p.get("lasso_resume",0.0) <= time:
			p.lasso_progress = 0.0
	var heal: bool = input.get("heal",false)
	if heal and not p.get("heal_held",false) and p.get("heal_until",0.0) <= 0 and time >= p.get("heal_ready",0.0) and p.get("heal_uses",2) > 0 and p.hp < p.stats.line:
		p.heal_until = time + .65
	p.heal_held = heal

func _finish_pilot_heal() -> void:
	var deadline: float = p.get("heal_until",0.0)
	if deadline <= 0.0 or time < deadline: return
	p.hp = minf(p.stats.line,p.hp+25.0)
	p.heal_until = 0.0
	p.heal_ready = time + 30.0
	p.heal_uses = int(p.get("heal_uses",2))-1
	combat_feedback.emit({"kind":"heal","point":Vector2(p.x,p.y)})

func _consume_pilot_knot() -> float:
	if p.get("knot_until",0.0) <= time: return 1.0
	p.knot_until = 0.0
	return 1.65

func _resolve_pilot_cuts(dt: float, input: Dictionary) -> void:
	var pressed: bool = input.get("cut", false)
	if pressed:
		cut_buffer = CUT_BUFFER
		if not cut_held: cut_rejection = ""
	cut_held = pressed
	if cut_buffer > 0.0:
		if pilot_cut_ready():
			_commit_pilot_cut(p)
			cut_buffer = 0.0
		else:
			cut_buffer = maxf(0.0, cut_buffer - dt)
			if cut_buffer <= 0.0:
				cut_rejection = "Sem energia" if p.energy < 12.0 else "Corte recarregando" if p.attackCooldown > 0 else "Conclua a manobra" if not _pilot_can_cut(p) else "Ajuste o ângulo" if not contact(p,q).is_empty() else "Cruze as linhas"
				cut_rejection_until = time+.8
	rival_cut_recovery = maxf(0.0, rival_cut_recovery - dt)
	var crossing := contact(q, p)
	var valid_crossing: bool = crossing.get("valid", false)
	if rival_cut_windup > 0.0:
		rival_cut_windup = maxf(0.0, rival_cut_windup - dt)
		if rival_cut_windup == 0.0:
			rival_cut_recovery = 1.25
			if valid_crossing and absf(float(crossing.enemy) - rival_cut_segment) <= .12 and _pilot_can_cut(q):
				_commit_pilot_cut(q)
			elif not valid_crossing or absf(float(crossing.enemy) - rival_cut_segment) > .12:
				_record_pilot_escape(Vector2(p.x,p.y)-_warned_from)
	elif rival_cut_recovery == 0.0 and valid_crossing and _pilot_can_cut(q):
		rival_cut_windup = RIVAL_CUT_WINDUP
		rival_cut_segment = crossing.enemy
		_warned_from = Vector2(p.x,p.y)

func _record_pilot_escape(travel: Vector2) -> void:
	if travel.length() < 24.0: return
	var lane := Vector2(signf(travel.x),0) if absf(travel.x) > absf(travel.y) else Vector2(0,signf(travel.y))
	_escape_repetitions = _escape_repetitions+1 if lane == _last_escape and time-_last_escape_at <= 12.0 else 1
	_last_escape = lane
	_last_escape_at = time
	_intercept_until = time+4.5 if _escape_repetitions >= 2 else 0.0

func pilot_cut_ready() -> bool:
	return _pilot_can_cut(p) and contact(p, q).get("valid", false)

func _pilot_can_cut(actor: Dictionary) -> bool:
	return (actor.energy >= 12.0 and actor.attackCooldown <= 0.0
		and actor.guardTime <= 0.0 and actor.evade <= 0.0
		and actor.signatureWindup <= 0.0 and actor.lineMove.is_empty())

func _commit_pilot_cut(actor: Dictionary) -> void:
	actor.energy -= 12.0
	actor.attackCooldown = .68
	actor.strike = true

func mormaco_ambush()->bool:
	return q.get("mormacoForm","")=="ambush"

func _tyler_assist(dt:float,hits:Array)->void:
	if not q.get("tylerAlly",false):return
	q.tylerCooldown=maxf(0.0,float(q.get("tylerCooldown",0.0))-dt)
	if q.tylerCooldown>0.0:return
	q.tylerCooldown=5.0
	hits.append({"target":q,"body":false,"damage":8.0,"point":Vector2(q.x,q.y),"color":3})
	combat_feedback.emit({"kind":"cut","amount":0,"point":Vector2(q.x,q.y),"player":false})

func _move_fighter(actor: Dictionary, raw: Dictionary, dt: float, wind: float) -> void:
	actor.strike = false
	actor.maneuver = false
	for key in ["attackCooldown", "skillCooldown", "skillTime", "guardTime", "guardCooldown", "evade", "dodgeCooldown", "counter", "lineCooldown"]:
		actor[key] = maxf(0, actor[key] - dt)
	var direction := Vector2(raw.get("x", 0), raw.get("y", 0))
	var cut: bool = raw.get("cut", false)
	var guard: bool = raw.get("guard", false)
	var pilot := uses_soulflight_pilot()
	var muted: bool = actor.signatureWindup > 0 and not pilot
	var flight_impulse := Vector2.ZERO
	if pilot and direction.length() > .1:
		actor.flight_heading = direction.normalized()
		if absf(direction.x) > .1: actor.flight_facing = signf(direction.x)
	if pilot:
		actor.flight_pitch = lerpf(float(actor.get("flight_pitch",0.0)),clampf(direction.y,-1,1)*.14,1-exp(-dt*13.0))
	if muted:
		direction *= .2
		cut = false
		guard = false
	if guard and not actor.guardHeld and actor.lineMove.is_empty() and actor.evade <= 0 and actor.guardCooldown <= 0:
		actor.guardTime = .42 if pilot else .5
		actor.guardCooldown = 2.2 if pilot else 20.0
		if pilot: actor.dodgeCooldown = maxf(actor.dodgeCooldown, actor.guardCooldown)
	actor.guardHeld = guard
	var dodge: bool = raw.get("dodge", false)
	if dodge and (not pilot or not actor.get("dodge_held", false)) and not muted and actor.guardTime <= 0 and actor.lineMove.is_empty() and actor.dodgeCooldown <= 0 and actor.energy >= 18:
		actor.energy -= 18
		actor.evade = .20 if pilot else .28
		actor.dodgeCooldown = (1.8 if pilot else 2.2) * actor.get("pipeiroDodgeScale", 1.0)
		if pilot: actor.guardCooldown = maxf(actor.guardCooldown, actor.dodgeCooldown)
		actor.dodgeDir = direction.normalized() if direction.length() > .1 else Vector2.UP
		if pilot:
			actor.dash_crossed = false
			actor.dodgeDir = actor.get("flight_heading", Vector2.RIGHT if is_same(actor,p) else Vector2.LEFT)
			flight_impulse = actor.dodgeDir * 470.0 - Vector2(actor.vx, actor.vy) * .65
	actor.dodge_held = dodge
	var skill: bool = raw.get("skill", false)
	if skill and (not pilot or not actor.get("skill_held", false)) and not muted and actor.guardTime <= 0 and actor.lineMove.is_empty() and actor.skillCooldown <= 0 and actor.energy >= 25:
		actor.energy -= 25
		actor.skillCooldown = 7.0
		actor.skillTime = [2.0, .22, 1.5, 2.5][actor.color]
		if actor.color == 1: actor.x = clampf(actor.x + (-96 if direction.x < 0 else 96), 55, 945)
	actor.skill_held = skill
	var norm := maxf(1, direction.length())
	if actor.guardTime > 0:
		direction *= .4
		cut = false
	if pilot and actor.get("lasso_slow_until",0.0) > time:
		direction *= .63
	var before := Vector2(actor.x, actor.y)
	var line: bool = raw.get("line", false)
	if flight_impulse != Vector2.ZERO:
		raw = raw.duplicate()
		raw.flight_impulse = flight_impulse
	if pilot and is_same(actor, p) and line and not actor.lineHeld and not muted and actor.guardTime <= 0 and actor.evade <= 0 and actor.lineCooldown <= 0 and actor.energy >= REBICAR_COST:
		actor.energy -= REBICAR_COST
		actor.lineCooldown = 1.3
		raw = raw.duplicate()
		raw.rebicar = true
		combat_feedback.emit({"kind":"rebicar","point":before})
	if soulflight and actor.lineMove.is_empty():
		_fly(actor, direction, raw, dt, wind)
	elif actor.evade > 0:
		actor.x = clampf(actor.x + (actor.dodgeDir.x * 165 * 3.2 + wind) * dt, 55, 945)
		actor.y = clampf(actor.y + actor.dodgeDir.y * 165 * 3.2 * dt, 70, 480)
	elif actor.lineMove.is_empty():
		actor.x = clampf(actor.x + (direction.x / norm * actor.stats.speed + wind) * dt, 55, 945)
		actor.y = clampf(actor.y + direction.y / norm * actor.stats.speed * dt, 70, 480)
	if not pilot and line and not actor.lineHeld and not muted and actor.guardTime <= 0 and actor.evade <= 0 and actor.lineMove.is_empty() and actor.lineCooldown <= 0 and actor.energy >= 28:
		actor.energy -= 28
		actor.lineCooldown = 4.0
		actor.lineMove = {"elapsed": 0.0, "origin": Vector2(actor.x, actor.y), "hit": false}
	actor.lineHeld = line
	if not actor.lineMove.is_empty():
		actor.lineMove.elapsed += dt
		var t: float = clampf(actor.lineMove.elapsed / 1.05, 0, 1)
		var offset := 110 * sin(t / .42 * PI / 2) if t < .42 else 110 * cos((t - .42) / .58 * PI / 2)
		actor.x = clampf(actor.lineMove.origin.x, 55, 945)
		actor.y = clampf(actor.lineMove.origin.y + offset, 70, 480)
		actor.maneuver = t >= .45 and t < .9 and not actor.lineMove.hit
		if t >= 1:
			actor.lineMove = {}
			actor.attackCooldown = maxf(actor.attackCooldown, .25)
	if dt > 0:
		actor.vx = (actor.x - before.x) / dt
		actor.vy = (actor.y - before.y) / dt
	if not pilot and cut and actor.energy >= 12 and actor.evade <= 0 and actor.lineMove.is_empty() and actor.attackCooldown <= 0:
		actor.energy -= 12
		actor.attackCooldown = .65
		actor.strike = true
	actor.energy = clampf(actor.energy + (6 if cut and not pilot else actor.stats.regen) * dt, 0, actor.stats.energy)

func _boss_input(dt: float) -> Dictionary:
	if enemy_model_id=="mormaco-possuido":return _mormaco_input(dt)
	# Phase 2 at 55% of the boss's own line (it was 55% of 250, so a Lv.30–50 boss
	# with ~120 line started the duel already in phase 2).
	var threshold: float = 250 * .55 if not q.get("bossScaled", false) else q.stats.line * .55
	var phase := 2 if minf(q.hp, q.hull) <= threshold else 1
	if phase != q.phase:
		q.phase = phase
		q.charge = 0.0
		q.recovery = 1.8
	if q.signatureWindup > 0: return {}
	var skill := maxi(1, boss_skill(enemy_level, phase) - (assist if q.get("bossScaled", false) else 0))
	var k := pow((skill - 1) / 9.0, .75)
	var speed := minf(1, .6 + .4 * k) * .95
	var fraction := .6 + .16 * (1 - k) * sin(time * 1000 / 650 + 1.7)
	var crossing := Vector2(p.anchor, 585).lerp(Vector2(p.x, p.y), fraction)
	var target := Vector2(clampf(q.anchor + (crossing.x - q.anchor) / .7, 55, 945), clampf(585 + (crossing.y - 585) / .7, 70, 480))
	var input := {"x": clampf((target.x - q.x) / 80, -speed, speed), "y": clampf((target.y - q.y) / 80, -speed, speed), "cut": false}
	var own_crossing := contact(q, p)
	var threat := contact(p, q)
	var dodge := clampf((skill - 2) / 8.0, 0, 1)
	if threat.get("valid", false) and not own_crossing.get("valid", false):
		var away: Vector2 = (Vector2(q.x, q.y) - threat.point).normalized()
		target = Vector2(q.x, q.y) + away * 120 * dodge + (target - Vector2(q.x, q.y)) * (1 - dodge)
		input.x = clampf((target.x - q.x) / 80, -speed, speed)
		input.y = clampf((target.y - q.y) / 80, -speed, speed)
	if phase == 2 and own_crossing.get("valid", false):
		var along := (Vector2(q.x, q.y) - Vector2(q.anchor, 585)).normalized() * .8 * (1 if sin(time * 1000 / 260 + 1) > 0 else -1)
		input.x = along.x
		input.y = along.y
	if q.recovery > 0:
		q.recovery = maxf(0, q.recovery - dt)
		q.telegraph = 0.0
		input.x *= .25
		input.y *= .25
		return input
	var duration_value := .8 if phase == 2 else 1.15
	if q.charge > 0 or contact(q, p).get("valid", false):
		q.charge += dt
		q.telegraph = minf(1, q.charge / duration_value)
		if q.telegraph > .6:
			input.x = 0.0
			input.y = 0.0
		if q.charge >= duration_value:
			input.cut = true
			q.charge = 0.0
			q.telegraph = 0.0
			# A sharper scaled boss leaves a shorter opening after each cut.
			q.recovery = (1.15 if phase == 2 else 1.5) * (recovery_scale(skill) if q.get("bossScaled", false) else 1.0)
	else: q.telegraph = 0.0
	return input

func _trainer_input(dt: float) -> Dictionary:
	if uses_soulflight_pilot():
		if p.get("knot_until",0.0) > time and time >= q.get("knot_escape_at",0.0):
			var escape: Vector2 = q.knot_escape
			return {"x":escape.x,"y":escape.y,"dodge":true}
		var fraction := .62 + .11 * sin(time * .9)
		var crossing := Rope.sample(line_points(p), fraction)
		var anchor := Vector2(q.anchor, 585)
		var target := anchor + (crossing - anchor) / .67
		if time < _intercept_until and rival_cut_windup <= 0 and rival_cut_recovery <= 0:
			var anticipation := Vector2(p.x,p.y)+_last_escape*110.0
			target = target.lerp(anticipation,.72)
		target = target.clamp(Vector2(55,pilot_ceiling),Vector2(945,480))
		var steer := ((target - Vector2(q.x,q.y)) / 80.0).limit_length(.82)
		if rival_cut_windup > 0: steer *= .17
		elif rival_cut_recovery > 0: steer *= .36
		if time < _rival_reposition_until and rival_cut_windup <= 0.0:
			var reposition := Vector2(440.0+150.0*_rival_lane,clampf(p.y+_rival_lane*110.0,pilot_ceiling+25,440))
			steer = ((reposition-Vector2(q.x,q.y))/85.0).limit_length(.9)
		elif time >= 12.0 and time < 18.0 and p.get("lasso_until",0.0) <= time and rival_cut_windup <= 0 and rival_cut_recovery <= 0:
			steer *= .4
		elif q.get("practiceHits",0) >= 1 and int(time/13.0)%2 == 1 and rival_cut_windup <= 0 and rival_cut_recovery <= 0:
			steer = ((Vector2(460+170*_rival_lane,340)-Vector2(q.x,q.y))/100.0).limit_length(.65)
		var response := {"x":steer.x,"y":steer.y}
		if q.get("practiceHits",0) >= 1 and time >= q.get("practiceDefendAt",0.0) and q.guardCooldown <= 0 and rival_cut_windup <= 0 and contact(p,q).get("valid",false) and p.attackCooldown <= .12:
			response.guard = true
			q.practiceDefendAt = time+6.0
		return response
	var input:=_wild_input(dt)
	var rank:=clampi(int(q.trainingRank),1,6)
	var own:=contact(q,p)
	var threat:=contact(p,q)
	input.x*=1.0+(rank-1)*.035
	input.y*=1.0+(rank-1)*.035
	if rank>=2 and threat.get("valid",false) and p.attackCooldown>.48 and q.guardCooldown<=0 and sin(time*1.7)>.35:
		input.guard=true
	if rank>=3 and own.get("valid",false) and q.energy>=65 and q.lineCooldown<=0 and sin(time*1.3)>.5:
		input.line=true
	if rank>=4 and threat.get("valid",false) and not own.get("valid",false) and q.dodgeCooldown<=0 and sin(time*1.1)>.8:
		input.dodge=true
	return input

func _wild_input(dt: float) -> Dictionary:
	# Original wild opponents use ai.level=1, independently of their Pipamon level.
	var fraction := .6 + .16 * sin(time * 1000 / 650 + 1.7)
	var crossing := Vector2(p.anchor, 585).lerp(Vector2(p.x, p.y), fraction)
	var target := Vector2(clampf(q.anchor + (crossing.x - q.anchor) / .7, 55, 945), clampf(585 + (crossing.y - 585) / .7, 70, 480))
	var contact_now := contact(q, p)
	q.botFocus = q.botFocus + dt if contact_now.get("valid", false) else minf(0, q.botFocus) + dt
	var pull: bool = contact_now.get("valid", false) and q.botFocus >= .95 and q.energy >= 12
	if pull and q.attackCooldown <= 0: q.botFocus = -1.15
	return {"x": clampf((target.x - q.x) / 80, -.6, .6), "y": clampf((target.y - q.y) / 80, -.6, .6), "cut": pull, "skill": pull and q.energy >= 40}

func signature_profile(actor: Dictionary) -> Dictionary:
	if is_same(actor,q) and enemy_model_id=="mormaco-possuido":return {"radius":110.0,"windup":2.1}
	return {"radius":95.0 if actor.boss else 85.0,"windup":1.5 if actor.boss else 1.4}

func attack_notice(actor: Dictionary) -> Dictionary:
	if uses_soulflight_pilot() and is_same(actor,q):
		return {"active":rival_cut_windup>0.0,"progress":clampf(1.0-rival_cut_windup/RIVAL_CUT_WINDUP,0.0,1.0),"segment":rival_cut_segment}
	var notice := super.attack_notice(actor)
	if actor.boss or is_same(actor,p) or notice.active:return notice
	var aiming:bool=actor.attackCooldown<=0 and actor.energy>=12 and contact(actor,p).get("valid",false)
	return {"active":aiming and actor.botFocus/.95>.6,"progress":clampf(actor.botFocus/.95,0,1)}

func _signature_hit(actor: Dictionary, target: Dictionary, dt: float, wants: bool,hits: Array,pilot_held: bool = false) -> void:
	actor.signatureCooldown = maxf(0, actor.signatureCooldown - dt)
	var radius: float = signature_profile(actor).radius
	if actor.signatureWindup > 0:
		actor.signatureWindup = maxf(0, actor.signatureWindup - dt)
		if actor.signatureWindup > 0: return
		actor.attackCooldown = maxf(.65, actor.attackCooldown)
		if actor.boss: actor.recovery = 2.2
		if Vector2(target.x, target.y).distance_to(actor.signatureAim) > radius: return
		if target.guardTime > 0:
			target.blocks += 1
			combat_feedback.emit({"kind":"block","amount":0,"point":Vector2(target.x,target.y),"player":is_same(target,p)})
			return
		if target.evade > 0:
			target.counter = 2.0
			combat_feedback.emit({"kind":"evade","amount":0,"point":Vector2(target.x,target.y),"player":is_same(target,p)})
			return
		var damage: float = (44 if actor.boss else 38) * actor.stats.attack / target.stats.defense
		if uses_soulflight_pilot() and is_same(actor,p): damage *= _consume_pilot_knot()
		hits.append({"target": target, "body": true, "damage": damage,"color":actor.color})
		return
	var edge: bool = wants and (actor.boss or not actor.signatureHeld)
	actor.signatureHeld = wants or pilot_held
	var cost := 0 if actor.boss else 40
	if not edge or actor.signatureCooldown > 0 or actor.energy < cost or actor.guardTime > 0 or actor.evade > 0 or not actor.lineMove.is_empty(): return
	if Vector2(actor.x, actor.y).distance_to(Vector2(target.x, target.y)) > 440: return
	actor.energy -= cost
	actor.signatureCooldown = 20.0 if actor.boss else 24.0
	actor.signatureWindup = .6 if uses_soulflight_pilot() else signature_profile(actor).windup
	actor.signatureAim = Vector2(target.x, target.y)
	actor.strike = false
	actor.maneuver = false
	if not uses_soulflight_pilot(): signature_started.emit(model_id if is_same(actor,p) else enemy_model_id,not is_same(actor,p))
	if actor.boss:
		actor.charge = 0.0
		actor.telegraph = 0.0
		actor.recovery = 0.0

func _strike(actor: Dictionary, target: Dictionary, hits: Array) -> void:
	if not actor.strike and not actor.maneuver: return
	var body: bool = not uses_soulflight_pilot() and actor.strike and Vector2(actor.x, actor.y).distance_to(Vector2(target.x, target.y)) <= (42 if actor.boss else 24) + (42 if target.boss else 24)
	var crossing := contact(actor, target)
	if not body and not crossing.get("valid", false): return
	var maneuver: bool = not body and actor.maneuver
	if maneuver and not actor.lineMove.is_empty(): actor.lineMove.hit = true
	if body and target.guardTime > 0:
		target.blocks += 1
		combat_feedback.emit({"kind":"block","amount":0,"point":Vector2(target.x,target.y),"player":is_same(target,p)})
		return
	if target.evade > 0:
		target.energy = minf(target.stats.energy, target.energy + 18)
		target.counter = 2.0
		combat_feedback.emit({"kind":"evade","amount":0,"point":Vector2(target.x,target.y),"player":is_same(target,p)})
		return
	var quality := cut_quality(actor, {"angle":1.0,"perfect":false} if body else crossing)
	var damage := 32.0 if maneuver else _damage(actor, {"angle": 1.0, "perfect": false} if body else crossing)
	if maneuver: actor.counter = 0.0
	if uses_soulflight_pilot():
		var leverage := clampf(1.0-absf(line_tension(actor)-PILOT_TENSION_IDEAL)/PILOT_TENSION_IDEAL,0.0,1.0)
		damage *= .85 + .30 * leverage
	if not maneuver and actor.color == 0 and actor.skillTime > 0:
		damage += 8
		actor.skillTime = 0.0
	if uses_soulflight_pilot() and target.guardTime > 0.0:
		target.guardTime = 0.0
		target.blocks += 1
		damage *= .35
		combat_feedback.emit({"kind":"block","amount":0,"point":crossing.point,"player":is_same(target,p)})
	if target.color == 2 and target.skillTime > 0: damage *= .4
	var knot_critical := false
	if uses_soulflight_pilot() and is_same(actor,p) and p.get("knot_until",0.0) > time:
		damage *= _consume_pilot_knot()
		knot_critical = true
	damage *= actor.stats.attack / target.stats.defense
	if actor.boss and actor.phase == 2: damage *= 1.12
	if target.boss: damage *= 1.2 if target.recovery > 0 else .18
	var hit := {"target":target,"body":body,"damage":damage,"point":Vector2(target.x,target.y) if body else crossing.point,"critical":knot_critical or (quality.critical and not maneuver),"color":actor.color}
	if uses_soulflight_pilot():
		var rope := line_points(actor)
		hit.direction = Rope.sample(rope,crossing.own-.02).direction_to(Rope.sample(rope,crossing.own+.02))
	hits.append(hit)

func snapshot() -> Dictionary:
	return _encode({"p": p, "q": q, "time": time, "intro": intro, "duration": duration, "outcome": outcome, "partnerId": partner_id, "modelId": model_id, "enemyModelId": enemy_model_id, "enemyLevel": enemy_level, "assist": assist})

func restore(saved: Dictionary) -> void:
	player_rope = Rope.new()
	enemy_rope = Rope.new(-1.0)
	var decoded: Dictionary = _decode(saved)
	p = decoded.p
	q = decoded.q
	if uses_soulflight_pilot(): soulflight = true
	cut_buffer = 0.0
	cut_held = false
	rival_cut_windup = 0.0
	rival_cut_recovery = 0.0
	_last_escape = Vector2.ZERO
	_escape_repetitions = 0
	_last_escape_at = -10.0
	_intercept_until = 0.0
	_rival_reposition_until = 0.0
	_rival_lane = 1.0
	cut_rejection = ""
	cut_rejection_until = 0.0
	time = decoded.time
	intro = decoded.intro
	duration = decoded.duration
	outcome = decoded.outcome
	partner_id = decoded.partnerId
	model_id = decoded.modelId
	enemy_model_id = decoded.get("enemyModelId", "lacertubo")
	enemy_level = decoded.get("enemyLevel", 15)
	assist = int(decoded.get("assist", 0))

static func _encode(value: Variant) -> Variant:
	if value is Vector2: return {"vector": [value.x, value.y]}
	if value is Dictionary:
		var result := {}
		for key in value: result[key] = _encode(value[key])
		return result
	if value is Array: return value.map(_encode)
	return value

static func _decode(value: Variant) -> Variant:
	if value is Dictionary:
		if value.size() == 1 and value.has("vector"): return Vector2(value.vector[0], value.vector[1])
		var result := {}
		for key in value: result[key] = _decode(value[key])
		return result
	if value is Array: return value.map(_decode)
	return value

func wind_strength() -> float:
	if enemy_model_id=="mormaco-possuido":return 0.0
	if uses_soulflight_pilot(): return sin(time / 5.0) * 21.0 + sin(time / 1.9) * 6.0
	return sin(time/9)*12

func _mormaco_input(dt:float)->Dictionary:
	var phase:=2 if q.get("mormacoForm","")=="possessed" or minf(q.hp,q.hull)<=q.stats.line*.55 else 1
	if phase!=q.phase:q.phase=phase;q.recovery=2.0;q.charge=0;q.telegraph=0
	if q.signatureWindup>0:return {}
	var crossing:=Vector2(p.anchor,585).lerp(Vector2(p.x,p.y),.65)
	var target:=Vector2(clampf(q.anchor+(crossing.x-q.anchor)/.7,55,945),clampf(585+(crossing.y-585)/.7,70,480))
	var speed:=.5 if phase==2 else .35
	var input:={"x":clampf((target.x-q.x)/100,-speed,speed),"y":clampf((target.y-q.y)/100,-speed,speed),"cut":false}
	if q.recovery>0:q.recovery=maxf(0,q.recovery-dt);input.x*=.15;input.y*=.15;return input
	if q.charge>0 or contact(q,p).get("valid",false):
		q.charge+=dt;q.telegraph=minf(1,q.charge/1.2)
		if q.telegraph>.5:input.x=0.0;input.y=0.0
		if q.charge>=1.2:input.cut=true;q.charge=0;q.telegraph=0;q.recovery=1.8
	return input
