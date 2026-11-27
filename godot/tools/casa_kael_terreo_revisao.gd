extends "res://tools/casa_kael_v2_blockout.gd"
## Review fixture for the ground floor. Uses the campaign room's collision rules.
const RoomView = preload("res://scripts/campaign/room_view.gd")
const FLOOR := Rect2(0, 0, 15, 11)
const STAIRS := [12.95, 4.35, 14.60, 9.10]
const ENTRANCE := Vector2(6.05, 10.66)
const STAIR_FOOT := Vector2(13.77, 9.55)
const HUB := Vector2(6.05, 7.75)
const SEATS := Vector2(5.35, 5.7)
const KITCHEN := Vector2(12.2, 2.08)
const ROUTE_COLOR := Color("43677c")
var probe: Node2D
var show_plan := false

func draw() -> void:
	canvas.draw_texture(render_texture, Vector2.ZERO)
	for label in labels:
		canvas.draw_string(ThemeDB.fallback_font, label[0], label[1], HORIZONTAL_ALIGNMENT_LEFT, -1, label[2], INK)
	if show_plan:
		draw_revised_plan()
	else:
		draw_blockout()

func draw_blockout() -> void:
	origin = Vector2(399, 226)
	box([0, 0, 15, 11], -12, 0)
	for u in range(2, 15, 2):
		canvas.draw_line(point(u, 0), point(u, 11), Color("aeb7bf"), 1)
	for v in range(2, 11, 2):
		canvas.draw_line(point(0, v), point(15, v), Color("aeb7bf"), 1)
	box([-.17, -.17, 0, 11], 0, 136)
	box([0, -.17, 15, 0], 0, 136)
	polygon(PackedVector2Array([
		point(.02, 1.5, 62), point(.02, 5.55, 62),
		point(.02, 5.55, 118), point(.02, 1.5, 118)
	]), Color("8796a2"))
	for v in [2.85, 4.2]:
		line(Vector3(.03, v, 62), Vector3(.03, v, 118), 1)
	# The rug is a flush floor marking, with the free approach facing the entry.
	flat([2.48, 1.95, 5.2, 5.2], .1, Color("b4bdc5"))
	var ordered := home.duplicate(true)
	ordered.sort_custom(func(a: Array, b: Array) -> bool: return a[1][2] + a[1][3] < b[1][2] + b[1][3])
	for item in ordered:
		box(item[1], 0, item[2])
		match item[0]:
			"Sofá":
				box([.45, 1.35, .79, 5.35], 38, 62)
				box([.79, 1.35, 2.2, 1.63], 38, 49)
				box([.79, 5.05, 2.2, 5.35], 38, 49)
			"Cozinha":
				box([7.4, .27, 13.45, .82], 96, 122)
				flat([8.15, .51, 9.30, 1.33], 65.1, Color("88939d"))
				flat([10.25, .51, 11.34, 1.33], 65.1, Color("566571"))
			"Jantar":
				var b: Array = item[1]
				flat([b[0] - .12, b[1] - .12, b[2] + .12, b[3] + .12], 43, Color("e0e3e6"))
			_:
				if item[0].begins_with("Cadeira"):
					var b: Array = item[1]
					var back: float = b[1] if b[1] < 3.0 else b[3] - .15
					box([b[0], back, b[2], back + .15], item[2], 47)
	box([STAIRS[0], 3.45, STAIRS[2], STAIRS[1]], 0, STOREY)
	stair_geometry(STAIRS, true)
	var outside_rail: float = STAIRS[2] - .06
	for i in [0, 4, 8, 12, 16]:
		var v: float = lerpf(STAIRS[3], STAIRS[1], float(i) / 17)
		var height := (float(i) + 1.0) * 8.0
		line(Vector3(outside_rail, v, height), Vector3(outside_rail, v, height + 44), 2)
	line(Vector3(outside_rail, STAIRS[3], 52), Vector3(outside_rail, STAIRS[1], STOREY + 44), 3)
	line(Vector3(outside_rail, STAIRS[1], STOREY + 44), Vector3(outside_rail, 3.45, STOREY + 44), 3)
	line(Vector3(outside_rail, 3.45, STOREY), Vector3(outside_rail, 3.45, STOREY + 44), 2)
	# A low cutaway on the front keeps both the entry and Kael visible.
	box([0, 10.86, 4.95, 11], 0, 16)
	box([7.15, 10.86, 12.1, 11], 0, 16)
	flat([4.95, 10.77, 7.15, 11.24], -.1, Color("8d9ca7"))
	box([4.81, 10.83, 4.95, 11.04], 0, 36)
	box([7.15, 10.83, 7.29, 11.04], 0, 36)
	person_at(HUB.x, HUB.y)

func draw_revised_plan() -> void:
	const TOP_LEFT := Vector2(42, 110)
	const UNIT := 40.0
	canvas.draw_rect(Rect2(TOP_LEFT, FLOOR.size * UNIT), Color("dce1e5"))
	for u in 16:
		canvas.draw_line(TOP_LEFT + Vector2(u, 0) * UNIT, TOP_LEFT + Vector2(u, 11) * UNIT, Color("bbc4ca"), 1)
	for v in 12:
		canvas.draw_line(TOP_LEFT + Vector2(0, v) * UNIT, TOP_LEFT + Vector2(15, v) * UNIT, Color("bbc4ca"), 1)
	for item in home:
		var bounds: Array = item[1]
		var footprint := Rect2(TOP_LEFT + Vector2(bounds[0], bounds[1]) * UNIT, Vector2(bounds[2] - bounds[0], bounds[3] - bounds[1]) * UNIT)
		canvas.draw_rect(footprint, Color("9caab4"))
		canvas.draw_rect(footprint, INK, false)
	var stair := Rect2(TOP_LEFT + Vector2(STAIRS[0], 3.45) * UNIT, Vector2(STAIRS[2] - STAIRS[0], STAIRS[3] - 3.45) * UNIT)
	canvas.draw_rect(stair, Color("8797a3"))
	for i in 17:
		var y: float = TOP_LEFT.y + lerpf(STAIRS[1], STAIRS[3], float(i) / 17) * UNIT
		canvas.draw_line(Vector2(stair.position.x, y), Vector2(stair.end.x, y), INK, 1)
	canvas.draw_rect(Rect2(TOP_LEFT, FLOOR.size * UNIT), INK, false, 2)
	canvas.draw_line(TOP_LEFT + Vector2(4.95, 11) * UNIT, TOP_LEFT + Vector2(7.15, 11) * UNIT, Color("ffffff"), 5)
	for route in routes():
		var points := PackedVector2Array()
		for point_in_route: Vector2 in route:
			points.append(TOP_LEFT + point_in_route * UNIT)
		canvas.draw_polyline(points, ROUTE_COLOR, 3)
		canvas.draw_circle(points[-1], 5, ROUTE_COLOR)
	for marker in [
		[Vector2(2, 8.45), "SALA"], [Vector2(7.4, 2.12), "COZINHA"],
		[Vector2(7.65, 4.3), "JANTAR"], [Vector2(4.9, 11.65), "ENTRADA"],
		[Vector2(12.83, 10.45), "ESCADA"]
	]:
		canvas.draw_string(ThemeDB.fallback_font, TOP_LEFT + marker[0] * UNIT, marker[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, INK)

func routes() -> Array:
	return [
		[ENTRANCE, HUB, SEATS],
		[HUB, Vector2(12.2, 7.75), KITCHEN],
		[HUB, Vector2(11.95, 8.8), Vector2(11.95, STAIR_FOOT.y), STAIR_FOOT],
		[HUB, Vector2(6.55, 7.75), Vector2(6.55, 4.4)]
	]

func verify_paths() -> bool:
	var blocked: Array = []
	for item in home:
		var b: Array = item[1]
		blocked.append([b[0] * 96, b[1] * 96, (b[2] - b[0]) * 96, (b[3] - b[1]) * 96])
	blocked.append([STAIRS[0] * 96, 3.45 * 96, (STAIRS[2] - STAIRS[0]) * 96, (STAIRS[3] - 3.45) * 96])
	probe.data = {"walkable": [[0, 0, 1440, 1056]], "blocked": blocked}
	if probe._safe(Vector2(9, 4) * 96) or probe._safe(Vector2(13.7, 8) * 96):
		return false
	for route in routes():
		for i in range(1, route.size()):
			var start: Vector2 = route[i - 1] * 96
			var end: Vector2 = route[i] * 96
			var samples := ceili(start.distance_to(end) / 3)
			for sample in range(samples + 1):
				var p := start.lerp(end, float(sample) / samples)
				if not probe._safe(p):
					push_error("Caminho bloqueado em " + str(p / 96))
					return false
	return true

func run() -> void:
	home = [
		["Estante", [.3, 6.7, 1.4, 8.4], 93],
		["Sofá", [.45, 1.35, 2.2, 5.35], 38],
		["Mesa de centro", [3.24, 2.47, 4.56, 4.66], 27],
		["Cozinha", [7.4, .27, 13.45, 1.55], 65],
		["Geladeira", [13.58, .27, 14.74, 1.8], 113],
		["Jantar", [7.52, 3.42, 9.79, 4.8], 40],
		["Cadeira 1", [7.44, 2.64, 8.21, 3.32], 27],
		["Cadeira 2", [9.07, 2.64, 9.84, 3.32], 27],
		["Cadeira 3", [7.44, 4.94, 8.21, 5.64], 27],
		["Cadeira 4", [9.07, 4.94, 9.84, 5.64], 27]
	]
	probe = RoomView.new()
	if not verify_paths():
		probe.free()
		quit(1)
		return
	probe.free()
	print("Térreo: 4 rotas contínuas e 2 pontos de bloqueio conferidos com RoomView._safe.")
	root.content_scale_size = Vector2i.ZERO
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	canvas = Node2D.new()
	canvas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(canvas)
	canvas.draw.connect(draw)
	var frame := img("res://assets/kael-video/iso-v2/idle.png").get_region(Rect2i(0, 672, 64, 96))
	person = ImageTexture.create_from_image(frame.get_region(frame.get_used_rect()))
	OUT = ROOT_DIR + "interior/"
	content = board(995, 704)
	labels = [[Vector2(26, 42), "CASA DO KAEL  /  TÉRREO", 26],
		[Vector2(26, 70), "Blockout em escala de jogo · 15 × 11 células · Kael com %d px" % person.get_height(), 18],
		[Vector2(26, 674), "Entrada aberta para a sala · escada com 17 degraus e patamar de chegada", 18]]
	await capture("terreo-v2-blockout.png")
	show_plan = true
	content = board(700, 625)
	labels = [[Vector2(26, 40), "TÉRREO  /  PLANTA DE CIRCULAÇÃO", 24],
		[Vector2(26, 70), "Rotas do blockout conferidas com a regra de colisão do jogo", 18]]
	await capture("terreo-v2-planta.png")
	quit()
