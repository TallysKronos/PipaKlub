extends RefCounted
## Posiciona vida e atividades pela geometria da planta ativa, inclusive após edição.

const DIR := "res://assets/overworld/kronasta-pais/vida/"
const AXES := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
const FIELD_RADIUS := 1.12
const GIVER_RADIUS := 1.9

var map: Node2D
var points: Array[Vector2] = []
var occupied: Array[Vector2] = []
var blockers: Array[Rect2] = []
var animals: Array[Dictionary] = []
var markers: Array[Dictionary] = []
var plants: Array[Vector2] = []
var station := Vector2.ZERO
var station_sprite: Sprite2D
var species: Array
var bank_cells: Array[Vector2] = []
var last_time := 0.0

func build(sector: Node2D, wildlife: Array, missions: Dictionary) -> void:
	map=sector
	species=wildlife
	var home: Dictionary=map.plan.landmarks[0]
	var entry:=Vector2(7.5,10.5) if map.sector_id=="bacia" else Vector2(home.u,home.v)+Vector2(.5,.5)
	for prop in map.props:
		if prop is Sprite2D:
			var rect: Rect2=map.prop_bounds(prop)
			if rect.size.y>=24:
				blockers.append(rect.grow(3))
	for c: Dictionary in map.plan.cells:
		if c.wet and not c.bridge:
			bank_cells.append(Vector2(c.x+.5,c.y+.5))
	collect_reachable(Vector2i(entry))
	reserve_routes()
	for animal: Array in map.plan.fauna:
		occupied.append(Vector2(animal[0],animal[1]))
	if map.sector_id=="bacia":
		station=spot(Vector2(6.5,14.5))
		station_sprite=item("sinal",station)
	else:
		station=map.resident_uv
	occupied.append(station)
	for key: String in missions:
		var stops: Array=missions[key].steps
		for index in stops.size():
			var stop: Array=stops[index]
			if stop[0]==map.sector_id:
				add_marker(key,index,stop)
	var sites: Array=map.plan.landmarks
	var province: String=map.sector_id.get_slice("-",0)
	var bank := 1.0 if province in ["costa","veredas"] else 0.0
	var anchors := [Vector2(sites[1].u,sites[1].v)+Vector2(-2.5,2.5),
		Vector2(sites[2].u,sites[2].v)+Vector2(2.5,-2.5),Vector2(sites[2].u,sites[2].v)*.5+entry*.5]
	for i in anchors.size():
		var home_uv:=spot(anchors[i],bank)
		add_animal(species[1+i],home_uv)
		occupied.append(home_uv)
	seed_flora(entry,anchors,bank)

func collect_reachable(start: Vector2i) -> void:
	var seen := {start:true}
	var queue: Array[Vector2i] = [start]
	var i := 0
	while i<queue.size():
		var tile:=queue[i]
		i+=1
		var uv:=Vector2(tile)+Vector2(.5,.5)
		var c: Dictionary=map.cell(uv)
		if c.is_empty() or not map.can_stand(uv): continue
		if not c.bridge and absf(c.left-c.right)<.01 and tile.x>=2 and tile.y>=2 and tile.x<map.plan.w-2 and tile.y<map.plan.h-2:
			if exposed(uv):
				points.append(uv)
		for offset: Vector2i in AXES:
			var dest:=tile+offset
			if not seen.has(dest) and walk_segment(uv,uv+Vector2(offset)):
				seen[dest]=true
				queue.append(dest)

func walk_segment(a: Vector2,b: Vector2) -> bool:
	var previous: float=map.altitude(a)
	for i in range(1,5):
		var p:=a.lerp(b,i*.25)
		var height: float=map.altitude(p)
		if absf(height-previous)>2. or not map.can_stand(p):return false
		previous=height
	return true

func exposed(uv: Vector2) -> bool:
	var pos: Vector2=map.project(uv)
	for rect in blockers:
		if rect.has_point(pos-Vector2(0,8)) and rect.end.y>pos.y+2:return false
	return true

func reserve_routes() -> void:
	for gate: Dictionary in map.exits:
		occupied.append(Vector2(gate.x,gate.y))
	# A circulação no entorno de marcos e as cabeceiras nunca recebem enfeites.
	for mark: Dictionary in map.plan.landmarks:
		occupied.append(Vector2(mark.u,mark.v))

func far_enough(uv: Vector2,gap: float) -> bool:
	for p in occupied:
		if p.distance_squared_to(uv)<gap*gap:return false
	return true

func spot(anchor: Vector2,bank := 0.0) -> Vector2:
	var best := Vector2.ZERO
	var best_score := INF
	for uv in points:
		if not far_enough(uv,2.15):continue
		var score:=uv.distance_squared_to(anchor)
		if score>=best_score:continue
		if bank>0.:
			var water_distance:=16.0
			for wet in bank_cells:
				water_distance=minf(water_distance,uv.distance_squared_to(wet))
			score+=absf(sqrt(water_distance)-1.6)*bank*3.
		if score<best_score:
			best=uv
			best_score=score
	assert(best!=Vector2.ZERO,"Kronasta precisa de chão acessível para instalar um ponto de campo.")
	return best

func seed_flora(entry: Vector2,anchors: Array,bank: float) -> void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=hash(map.sector_id)
	var groves: Array = anchors.duplicate()
	groves.append(entry+Vector2(4,3))
	for anchor: Vector2 in groves:
		var core:=spot(anchor,bank)
		var planted:=0
		for i in 24:
			var uv:=core+Vector2(rng.randf_range(-1.4,1.4),rng.randf_range(-1.4,1.4))
			var ground: Dictionary=map.cell(uv)
			if ground.is_empty() or ground.bridge or not map.can_stand(uv) or not exposed(uv):continue
			if absf(map.altitude(uv)-map.altitude(core))>.6 or not far_enough(uv,1.75):continue
			var near_existing:=false
			for prior in plants:
				if uv.distance_squared_to(prior)<.24:near_existing=true
			if near_existing:continue
			item(species[0],uv).flip_h=rng.randf()<.5
			plants.append(uv)
			planted+=1
			if planted>=5:break
		occupied.append(core)

func item(id: String,uv: Vector2) -> Sprite2D:
	if not map.textures.has(id): map.textures[id]=map.tex(DIR+id+".png")
	return map.decoration(id,uv)

func add_marker(key: String,index: int,stop: Array) -> void:
	var kind: String=stop[1]
	var anchor:=Vector2(stop[3],stop[4])
	var uv:=spot(anchor,1.3 if kind=="flora" and species[0] in ["junco-florido","salsa-praia"] else 0.0)
	occupied.append(uv)
	var subject: Sprite2D
	match kind:
		"flora":
			subject=item(species[0],uv)
			plants.append(uv)
		"fauna":
			subject=add_animal(str(stop[2]).to_lower(),uv)
		_:
			subject=item("sinal",uv)
	var marker:=Polygon2D.new()
	marker.polygon=PackedVector2Array([Vector2(0,-5),Vector2(4,0),Vector2(0,5),Vector2(-4,0)])
	marker.color=Color("#ffdd86")
	marker.position=Vector2(0,-subject.get_rect().size.y-4)
	if kind=="fauna":
		var bounds: Rect2=map.prop_bounds(subject)
		marker.position.y=(bounds.position.y-subject.position.y-7.0)/subject.scale.y
		marker.scale=Vector2.ONE/subject.scale
	marker.z_index=3
	subject.add_child(marker)
	marker.hide()
	markers.append({"mission":key,"index":index,"uv":uv,"name":stop[2],"kind":kind,"icon":marker,"subject":subject})

func add_animal(id: String,home: Vector2) -> Sprite2D:
	var sprite: Sprite2D=map.add_soulmon(id,home)
	var end:=home
	for offset: Vector2i in AXES:
		var next:=home+Vector2(offset)*.73
		if not exposed(next) or not walk_segment(home,next) or not far_enough(next,1.15):continue
		if absf(map.altitude(home)-map.altitude(next))>.5:continue
		end=next
		break
	# Até os indivíduos que observamos têm um trecho curto de deslocamento.
	animals.append({"home":home,"end":end,"sprite":sprite,"uv":home})
	return sprite

func tick(clock: float) -> void:
	var elapsed := clock-last_time
	if elapsed<=0.0:return
	last_time=clock
	var tick:=floori(clock*8)
	for i in animals.size():
		var a:=animals[i]
		var phase:=fposmod(clock*.28+i*.37,2.)
		var progress:=smoothstep(.24,.85,phase) if phase<1. else 1.-smoothstep(1.24,1.85,phase)
		var uv: Vector2=a.home.lerp(a.end,progress)
		var direction: Vector2=uv-a.uv
		a.uv=uv
		map.place(a.sprite,uv)
		map.animate_soulmon(a.sprite,elapsed,direction,tick+i*3)

func target_position(mark: Dictionary) -> Vector2:
	if mark.kind=="fauna":
		for animal in animals:
			if animal.sprite==mark.subject:return animal.uv
	return mark.uv
