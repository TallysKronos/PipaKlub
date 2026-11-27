extends RefCounted

const SEGMENTS := 24
const INITIAL_RESERVE := 84.0
const REEL_SPEED := 175.0
var points := PackedVector2Array()
var length := 0.0
var tension := 0.0
var tug := 0.0
var _high_tension := false
var _side: float
var _last_tip := Vector2.ZERO
var _tip_speed := Vector2.ZERO
var _bow := 0.0
var _sway := 0.0
var _ripples: Array[Dictionary] = []
var _ripple_cooldown := 0.0

func _init(side: float = 1.0) -> void:
	_side = side

func reset(anchor: Vector2, tip: Vector2) -> void:
	var distance := anchor.distance_to(tip)
	length = minf(distance + INITIAL_RESERVE, 900.0)
	tension = 0.0
	tug = 0.0
	_high_tension = false
	_last_tip = tip
	_tip_speed = Vector2.ZERO
	_bow = _side * _bow_limit(distance) * .78
	_sway = 0.0
	_ripples.clear()
	_ripple_cooldown = 0.0
	points.resize(SEGMENTS + 1)
	_build_path(anchor, tip)

static func sample(path: PackedVector2Array, fraction: float) -> Vector2:
	var at := clampf(fraction, 0.0, 1.0) * (path.size() - 1)
	var segment := mini(int(at), path.size() - 2)
	return path[segment].lerp(path[segment + 1], at - segment)

static func crossed_fraction(path: PackedVector2Array, start: Vector2, end: Vector2) -> float:
	if start.distance_squared_to(end) < .25: return -1.0
	for i in path.size() - 1:
		var hit: Variant = Geometry2D.segment_intersects_segment(start,end,path[i],path[i+1])
		if hit == null: continue
		var distance := path[i].distance_to(path[i+1])
		if distance < .01: continue
		return (i + path[i].distance_to(hit) / distance) / (path.size() - 1)
	return -1.0

func advance(anchor: Vector2, tip: Vector2, reel: float, _wind: float, dt: float) -> Vector2:
	if points.is_empty(): reset(anchor, tip)
	length = clampf(length + reel * REEL_SPEED * dt, 155.0, 900.0)
	var distance := anchor.distance_to(tip)
	tension = lerpf(tension, clampf((distance - length) / 48.0, 0, 1), 1 - exp(-dt * 12))
	if dt > 0.0:
		tug = move_toward(tug,0.0,dt/.18)
		if tension >= .88 and not _high_tension:
			_high_tension = true
			tug = 1.0
		elif tension <= .76:
			_high_tension = false
	var pull_direction := tip.direction_to(anchor)
	if points.size() == SEGMENTS + 1:
		pull_direction = pull_direction.slerp(tip.direction_to(points[SEGMENTS-1]), .25)
	return pull_direction * tension * 570.0

func solve(anchor: Vector2, tip: Vector2, wind: float, dt: float) -> void:
	if points.is_empty(): reset(anchor, tip)
	if dt <= 0: return
	var axis := tip - anchor
	var distance := axis.length()
	var direction := axis.normalized()
	var normal := Vector2(-direction.y,direction.x)
	var tip_speed := ((tip-_last_tip)/dt).limit_length(520.0)
	_ripple_cooldown = maxf(0.0,_ripple_cooldown-dt)
	var bend_change := (tip_speed-_tip_speed).dot(normal)
	if absf(bend_change)>85.0 and _ripple_cooldown <= 0.0:
		_ripples.append({"age":0.0,"strength":clampf(-bend_change*.055,-15.0,15.0)})
		if _ripples.size()>3: _ripples.pop_front()
		_ripple_cooldown = .3
	for ripple in _ripples: ripple.age += dt
	_ripples = _ripples.filter(func(ripple: Dictionary): return ripple.age<1.1)
	_tip_speed = _tip_speed.lerp(tip_speed, 1.0-exp(-dt*10.0))
	_last_tip = tip
	var limit := _bow_limit(distance)
	var gust := clampf(wind*.023,-.67,.67) * normal.x
	var lateral_speed := _tip_speed.dot(normal)
	var shape := .78*_side + gust + direction.x*.22 - lateral_speed*.0026
	var target := clampf(shape,-1.0,1.0)*limit
	var curl := clampf(-lateral_speed*.19,-limit*.48,limit*.48)
	var response := lerpf(4.7,15.0,tension)
	_bow = lerpf(_bow,target,1.0-exp(-dt*response))
	_sway = lerpf(_sway,curl,1.0-exp(-dt*6.5))
	_build_path(anchor,tip)

func _bow_limit(distance: float) -> float:
	var slack := maxf(0.0,length-distance)
	# The chord and free line length bound the bend. A short residual keeps taut line elastic.
	return minf(118.0,.60*sqrt(maxf(0.0,distance)*slack)) + lerpf(13.0,3.0,tension)

func _build_path(anchor: Vector2, tip: Vector2) -> void:
	var axis := tip - anchor
	var direction := axis.normalized()
	var normal := Vector2(-direction.y,direction.x)
	# Both ends are fixed. The two envelopes keep the bow smooth and let a turn
	# travel into the middle of the same polyline used for contact.
	for i in range(1,SEGMENTS):
		var t := float(i)/SEGMENTS
		var center := anchor.lerp(tip,t)
		var offset := normal*(4.0*t*(1.0-t))*(_bow+(t*2.0-1.0)*_sway)
		for ripple in _ripples:
			var phase: float = (1.0-t)-float(ripple.age)*1.5
			var wave: float = sin(phase*TAU*2.0)*exp(-phase*phase*26.0)
			offset += normal*wave*float(ripple.strength)*exp(-float(ripple.age)*3.0)*sin(t*PI)*(1.0-tension*.85)
		if anchor.y > tip.y:
			offset.y = minf(offset.y,(anchor.y-center.y)*.92)
		points[i] = center+offset
	points[0] = anchor
	points[SEGMENTS] = tip

static func crossing(a: PackedVector2Array, b: PackedVector2Array) -> Dictionary:
	var best := {}
	for i in a.size() - 1:
		var r := a[i + 1] - a[i]
		for j in b.size() - 1:
			var v := b[j + 1] - b[j]
			var point: Variant = Geometry2D.segment_intersects_segment(a[i], a[i + 1], b[j], b[j + 1])
			if point == null: continue
			var angle := absf(r.cross(v)) / maxf(.001, r.length() * v.length())
			var u := (i + a[i].distance_to(point) / maxf(.001, r.length())) / (a.size() - 1)
			var w := (j + b[j].distance_to(point) / maxf(.001, v.length())) / (b.size() - 1)
			if angle < .2 or u <= .05 or u >= .98 or w <= .05 or w >= .98: continue
			var valid := u >= .35 and u <= .95 and w >= .3 and w <= .85
			if best.is_empty() or (valid and not best.valid) or (valid == best.valid and angle > best.angle):
				best = {"point": point, "own": u, "enemy": w, "angle": angle, "valid": valid, "perfect": w >= .52 and w <= .68}
	return best
