extends "res://scripts/campaign/workshop_model.gd"
## Three visible steps; numeric states remain compatible with campaign saves.
## 0 rods -> 2 paper -> 1 knots -> 4 soul -> 5 committed result.
const ANCHOR := Vector2(640,310)
const PROTOCOL := "holo-v1"

func apply_skills(player: Dictionary) -> void:
	var skills = preload("res://scripts/campaign/pipeiro_skills.gd")
	run.craftSkills = {}
	for id in ["encaixe", "nos", "acabamento"]:
		var rank: int = skills.rank(player, id)
		if rank > 0: run.craftSkills[id] = rank

func _window() -> Array:
	var window := super()
	var extra := float(run.get("craftSkills", {}).get("nos", 0)) * .12
	window[1] = minf(.96, window[1] + (window[1] - window[0]) * extra)
	return window

func _settle(fill: float) -> void:
	super(fill)
	if run.outcome.type != "born": return
	var bonus: Dictionary = run.outcome.craftBonus
	var increase: float = run.get("craftSkills", {}).get("acabamento", 0)
	if increase <= 0: return
	var total := minf(12.0, bonus.totalPercent + increase)
	bonus.talentPercent = total - bonus.totalPercent
	bonus.totalPercent = total
	bonus.multiplier = 1.0 + total / 100.0

func _init(kind: String = "comum", seed_value: int = 7) -> void:
	super(kind,seed_value)
	run.protocol = PROTOCOL
	_start_stage()

func geometry() -> Dictionary:
	var points: Array[Vector2] = []
	var polygons: Array[PackedVector2Array] = []
	var centers: Array[Vector2] = []
	var count: int = CLASSES[run.kind].rods
	for i in count:
		var angle := -PI/2+i*TAU/count
		points.append(ANCHOR+Vector2.from_angle(angle)*174)
	for i in count:
		var tri := PackedVector2Array([ANCHOR,points[i],points[(i+1)%count]])
		polygons.append(tri)
		centers.append((tri[0]+tri[1]+tri[2])/3)
	return {"points":points,"rods":points,"paper":polygons,"paper_centers":centers,"path":points,"samples":centers}

func _start_stage() -> void:
	if run.get("protocol","") != PROTOCOL:
		super()
		return
	if run.stage == 2:
		run.step = {"covered":[],"scores":[],"samples":CLASSES[run.kind].rods,"tear":0.0,"sumD":0.0,"nD":0,"time":0.0}
	else:
		super()
		if run.stage == 1 and run.has("cached_knots"):
			run.step = run.cached_knots.duplicate(true)
			run.step.holding = -1
			run.step.fill = 0.0
			run.erase("cached_knots")

func restore(state: Dictionary) -> void:
	if state.is_empty(): return
	if state.get("protocol","") == PROTOCOL:
		run = state.duplicate(true)
	else:
		var old := state.duplicate(true)
		run = old.duplicate(true)
		run.protocol = PROTOCOL
		if old.stage == 0 or old.stage == 5:
			pass
		elif old.stage <= 2:
			run.stage = 2
			run.grades = [float(old.grades[0])] if not old.grades.is_empty() else []
			if old.stage == 1:
				run.cached_knots = old.step.duplicate(true)
			else:
				var tied: Array = []
				var scores: Array = []
				var windows: Array = []
				for i in int(CLASSES[run.kind].rods):
					tied.append(i); scores.append(float(old.grades[1])); windows.append(_window())
				run.cached_knots = {"tied":tied,"scores":scores,"windows":windows,"holding":-1,"fill":0.0}
			_start_stage()
		else:
			run.stage = 4
			run.grades = [old.grades[0],old.grades[2],old.grades[1]]
			_start_stage()
	if run.stage == 1:
		run.step.holding = -1
		run.step.fill = 0.0
	if run.stage == 4:
		run.step.holding = false
		run.step.fill = 0.0

func _finish(grade: float) -> void:
	run.grades.append(clampf(grade+(.06 if run.artesao else 0),0,1))
	run.stage = {0:2,2:1,1:4}.get(int(run.stage),5)
	if run.stage < 5: _start_stage()
	# Old saves may have all their knots already tied. Preserve their work.
	if run.stage == 1 and run.step.tied.size() == CLASSES[run.kind].rods:
		_finish(_average(run.step.scores))

func place_paper(index: int, point: Vector2) -> Dictionary:
	if run.stage != 2 or not run.blocked.is_empty(): return {"ok":false}
	var centers: Array = geometry().paper_centers
	if index < 0 or index >= centers.size() or index in run.step.covered: return {"ok":false}
	run.active[2] = true
	var distance := point.distance_to(centers[index])
	var tolerance: float = CLASSES[run.kind].snap * (1.0 + .05 * float(run.get("craftSkills", {}).get("encaixe", 0)))
	if distance > tolerance:
		run.errors[2] += 1
		run.step.tear += .15
		if run.step.tear >= 1:
			_start_stage()
			return _lose("folha","O recorte amassou. Reponha o papel e tente novamente.")
		return {"ok":false,"message":"Alinhe o recorte ao espaço marcado no molde."}
	run.step.covered.append(index)
	run.step.scores.append(clampf(1-distance/tolerance*.35,0,1))
	if run.step.covered.size() == centers.size(): _finish(_average(run.step.scores))
	return {"ok":true}

func place_rod(point: Vector2) -> Dictionary:
	# Projected supports are stable: no invisible legacy angle/wobble penalty.
	if run.stage != 0 or not run.blocked.is_empty(): return {"ok":false}
	run.active[0] = true
	var supports: Array = geometry().rods
	var chosen := -1
	var distance := INF
	for i in supports.size():
		if i not in run.step.placed and point.distance_to(supports[i]) < distance:
			chosen = i
			distance = point.distance_to(supports[i])
	var tolerance: float = CLASSES[run.kind].snap * (1.0 + .05 * float(run.get("craftSkills", {}).get("encaixe", 0)))
	if chosen < 0 or distance > tolerance:
		run.errors[0] += 1
		return {"ok":false,"message":"Aproxime a vareta de um apoio livre do molde."}
	run.step.placed.append(chosen)
	run.step.scores.append(clampf(1-distance/tolerance*.35,0,1))
	if run.step.placed.size() == supports.size(): _finish(_average(run.step.scores))
	return {"ok":true}

func tick(delta: float, control: float = 0) -> Dictionary:
	if run.stage == 2 and run.active[2]: run.step.time += clampf(delta,0,.05)
	return super(delta,control)

func release_knot() -> Dictionary:
	var result := super()
	if result.has("message"): result.message = str(result.message).replace("faixa verde","faixa ciano")
	return result

func quality() -> Dictionary:
	var precision := _average(run.grades)
	var seconds := 0.0
	var errors := 0
	var speeds: Array = []
	var count: float = CLASSES[run.kind].rods
	for stage in [0,2,1]:
		seconds += run.elapsed[stage]
		errors += run.errors[stage]
		var target := count*(2.2 if stage == 1 else 3.0)
		speeds.append(clampf(target/maxf(target,run.elapsed[stage]),0,1))
	var speed := _average(speeds)
	return {"precision":precision,"speed":speed,"quality":clampf(precision*.75+speed*.25-minf(.4,errors*.025),0,1),"errors":errors,"seconds":seconds}

func visible_stage() -> int:
	return {0:0,2:1,1:2,4:2,5:2}.get(int(run.stage),0)
