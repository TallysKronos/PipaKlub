extends RefCounted
## The two rooms share the same grid and stair footprint.
const LOWER := "kael-home"
const UPPER := "kael-bedroom"
const ORIGIN := Vector2(384, 288)
const ENTRY := Vector2(6.05, 10.55)
const STAIR_START := Vector2(13.77, 9.6)
const STAIR_END := Vector2(13.77, 3.85)
const STAIR := Rect2(12.95, 4.35, 1.65, 4.75)
const STOREY := 136.0
const INK := Color("303b58")
const BLUE := Color("445b86")
const WOOD := Color("c59a70")
const CREAM := Color("f0dcc0")
const Render = preload("res://scripts/campaign/kael_house_interior_art.gd")

static func point(cell: Vector2) -> Vector2:
	return ORIGIN + cell * 96.0

static func is_house(scene: String) -> bool:
	return scene == LOWER or scene == UPPER

static func _spot(id: String, title: String, cell: Vector2) -> Dictionary:
	var at := point(cell)
	return {"id": id, "name": title, "x": at.x, "y": at.y}

static func _prop(id: String, u: float, v: float, w: float, d: float, height: float) -> Dictionary:
	return {"id": id, "kind": "floor", "footprint": {"u0":u,"v0":v,"u1":u+w,"v1":v+d}, "bounds": Rect2(u,v,w,d), "height": height}

static func room_data(upstairs: bool) -> Dictionary:
	var pieces := [] if upstairs else [
		_prop("estante", .30,6.7,1.10,1.7,93), _prop("sofa", .45,1.35,1.75,4,38),
		_prop("mesa-centro",3.24,2.47,1.32,2.19,27),
		_prop("cozinha",7.4,.27,6.05,1.28,65), _prop("geladeira",13.58,.27,1.16,1.53,113),
		_prop("mesa-jantar",7.52,3.42,2.27,1.38,40),
		_prop("cadeira",7.44,2.64,.77,.68,27), _prop("cadeira",9.07,2.64,.77,.68,27),
		_prop("cadeira",7.44,4.94,.77,.70,27), _prop("cadeira",9.07,4.94,.77,.70,27)]
	if upstairs:
		pieces = [
			_prop("estante",.3,7.5,1.13,2.1,70), _prop("cama",1.7,6.4,3.8,2.2,30),
			_prop("bancada",.37,1.3,1.42,4.65,43), _prop("cadeira-estudo",2.39,3.7,.92,.85,27),
			_prop("armario",5.8,.3,2.05,1.18,112), _prop("tv",9.1,.3,2.36,1.08,29),
			_prop("vaso",8.34,.44,.58,.61,34)]
	else:
		pieces.append(_prop("vaso",.55,9.05,.57,.60,29))
		pieces.append(_prop("vaso",5.65,.38,.61,.59,29))
		pieces.append(_prop("batente",4.83,10.90,2.43,.10,92))
	var blocked: Array = []
	for prop in pieces:
		if prop.id == "batente":
			continue
		var r: Rect2 = prop.bounds
		var at := point(r.position)
		blocked.append([at.x, at.y, r.size.x * 96, r.size.y * 96])
	var stair_block := Rect2(STAIR.position, STAIR.size) if upstairs else Rect2(12.95,3.45,1.65,5.65)
	var stair_at := point(stair_block.position)
	blocked.append([stair_at.x, stair_at.y, stair_block.size.x * 96, stair_block.size.y * 96])
	# The stair is rendered as one piece so its handrail and landing sort together.
	var stairs_prop := _prop("escada",stair_block.position.x,stair_block.position.y,stair_block.size.x,stair_block.size.y,STOREY)
	if upstairs:
		stairs_prop.kind = "flat"
	pieces.append(stairs_prop)
	var hotspots := [_spot("downstairs","Descer para a sala",STAIR_END)] if upstairs else [
		_spot("exit","Sair para a rua",ENTRY),
		_spot("seat","Sentar no sofá",Vector2(2.9,5.5)),
		_spot("mother","Conversar com a mãe",Vector2(6.83,6.6)),
		_spot("upstairs","Subir para o quarto",STAIR_START)]
	return {
		"kaelHouseV2": true, "upperFloor": upstairs,
		"camera": {"x":-395,"y":-47,"scale":1.0,"isometric":true},
		"layout":{"floor":{"x":384,"y":288,"w":1440,"h":1056},"blocking":{"mother":[960,864]}},
		"floor":[384,288,1440,1056],"walkable":[[384,288,1440,1056]],
		"blocked":blocked, "hotspots":hotspots, "props":pieces, "stair":STAIR
	}
