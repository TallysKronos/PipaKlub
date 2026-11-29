extends RefCounted
## A posição no laboratório é o ponto de retorno. A viagem tem estado próprio.
const GATE := Vector2(1237,818)
const ARRIVAL := Vector2(8.55,9.40)
const DATA := "res://assets/overworld/kronasta-pais/"
static var sectors: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATA+"pais.json")).sectors
static var missions: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATA+"vida.json")).missions

static func unlocked(player: Dictionary) -> bool:
	return player.get("journey",{}).get("phase","")=="complete"

static func active(saved: Dictionary) -> bool:
	return saved.get("checkpoint",{}).get("scene","")=="professor-home" and saved.get("player",{}).get("soulRealm",{}).get("inside",false)

static func start(session: Node,origin: Vector2) -> Dictionary:
	var saved: Dictionary=session.snapshot()
	if saved.checkpoint.get("scene","")!="professor-home" or not unlocked(saved.player) or active(saved):
		return {"status":"wrong_step"}
	var state: Dictionary=saved.player.get("soulRealm",{"sector":"bacia","position":[ARRIVAL.x,ARRIVAL.y],"progress":{},"visited":["bacia"],"tracked":""})
	state.inside=true
	# Every new journey enters through the same physical rift.
	state.sector="bacia"
	state.position=[ARRIVAL.x,ARRIVAL.y]
	saved.player.soulRealm=state
	saved.checkpoint.position=[origin.x,origin.y]
	return session.checkpoint(saved.checkpoint,saved.player)

static func update(session: Node,state: Dictionary,leaving := false) -> Dictionary:
	var saved: Dictionary=session.snapshot()
	if not active(saved):return {"status":"wrong_step"}
	var next:=state.duplicate(true)
	next.inside=not leaving
	saved.player.soulRealm=next
	return session.checkpoint(saved.checkpoint,saved.player)

static func valid(value: Variant) -> bool:
	if not value is Dictionary or not value.get("inside") is bool:return false
	var id: Variant=value.get("sector")
	if not id is String or not sectors.has(id):return false
	var point: Variant=value.get("position")
	if not point is Array or point.size()!=2:return false
	var spec: Dictionary=sectors[id]
	for pair in [[point[0],spec.w],[point[1],spec.h]]:
		var num: Variant=pair[0]
		if not (num is float or num is int) or not is_finite(num) or num<0 or num>=pair[1]:return false
	var seen: Variant=value.get("visited")
	if not seen is Array or seen.size()>sectors.size() or not seen.has(id) or not seen.has("bacia"):return false
	var unique: Dictionary={}
	for key in seen:
		if not key is String or not sectors.has(key) or unique.has(key):return false
		unique[key]=true
	var tracked: Variant=value.get("tracked")
	if not tracked is String or (not tracked.is_empty() and not missions.has(tracked)):return false
	var progress: Variant=value.get("progress")
	if not progress is Dictionary or progress.size()>missions.size():return false
	for key in progress:
		if not unique.has(key):return false
		var stage: Variant=progress[key]
		if not (stage is int or stage is float) or not is_finite(stage) or stage!=floor(stage) or stage<0 or stage>missions[key].steps.size()+1:return false
	return true
