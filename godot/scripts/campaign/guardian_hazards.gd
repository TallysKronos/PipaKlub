extends RefCounted

const WARN := 1.8
const ACTIVE := 2.0
const PERIOD := 10.0
const HINTS := {
	"freyalince": "Redemoinho · Saia do funil",
	"juramentauro": "Abalo sísmico · Ganhe altitude",
	"trovabode": "Descarga vulcânica · Saia da coluna",
	"runalce": "Nevasca · Mude de altitude",
	"marenove": "Corrente de retorno · Escape da corrente",
}

static func advance(model, dt: float) -> void:
	var species: String = model.enemy_model_id
	if not model.q.boss or not HINTS.has(species): return
	var p: Dictionary = model.p
	var cycle := float(model.q.get("hazardClock", -3.0)) + dt
	if cycle >= PERIOD: cycle -= PERIOD
	model.q.hazardClock = cycle
	# Lock the tell where it appeared, even when the player moves or reloads.
	if cycle >= 0 and cycle < WARN and not model.q.has("hazardCenter"):
		model.q.hazardCenter = Vector2(p.x,p.y)
	if cycle >= WARN + ACTIVE:
		model.q.erase("hazardCenter")
		return
	if cycle < WARN: return
	var center: Vector2 = model.q.get("hazardCenter", Vector2(p.x,p.y))
	var at := Vector2(p.x,p.y)
	if p.evade > 0 or p.guardTime > 0: return
	var age := cycle - WARN
	match species:
		"freyalince":
			if at.distance_to(center) < 102:
				var inward := at.direction_to(center)
				if inward == Vector2.ZERO: inward = Vector2.UP
				var gust := (inward * .35 + inward.orthogonal()) * 96 * dt
				p.x = clampf(at.x + gust.x,55,945)
				p.y = clampf(at.y + gust.y,70,480)
		"juramentauro":
			if at.y >= 323 and age < .55:
				p.energy = maxf(0,p.energy - 32 * dt)
		"trovabode":
			if absf(at.x - center.x) <= 55 and age < .36:
				p.hull = maxf(0,p.hull - p.stats.line * .19 * dt)
		"runalce":
			if absf(at.y - center.y) <= 42:
				p.x = clampf(at.x + 93 * dt,55,945)
		"marenove":
			if absf(at.y - center.y) <= 57:
				p.x = move_toward(at.x, center.x, 112 * dt)
				p.energy = maxf(0,p.energy - 7 * dt)

static func draw(view: Control, model, reduced: bool, font: Font) -> void:
	var species: String = model.enemy_model_id
	if not model.q.has("hazardCenter") or not HINTS.has(species) or model.intro > 0 or not model.outcome.is_empty(): return
	var center: Vector2 = model.q.hazardCenter
	var t: float = model.q.hazardClock
	var active := t >= WARN
	var age := t - WARN
	if (species == "juramentauro" and age >= .55) or (species == "trovabode" and age >= .36): return
	var edge := Color("#ffca63") if not active else Color("#ff805f")
	var fill := Color(edge, .10 if not active else .19)
	var rect := Rect2()
	match species:
		"freyalince":
			view.draw_circle(center,102,fill)
			view.draw_arc(center,102,0,TAU,64,edge,2,true)
			var a := 0.0 if reduced else t * 3
			for i in 3:
				view.draw_arc(center,70,a+i*TAU/3,a+i*TAU/3+1.2,15,edge,2,true)
		"juramentauro": rect = Rect2(55,323,890,157)
		"trovabode": rect = Rect2(center.x-55,70,110,410)
		"runalce": rect = Rect2(55,center.y-42,890,84)
		"marenove": rect = Rect2(55,center.y-57,890,114)
	if rect.has_area():
		rect = rect.intersection(Rect2(55,70,890,410))
		view.draw_rect(rect, fill)
		view.draw_rect(rect, edge, false, 2)
	var text: String = HINTS[species]
	var origin := Vector2(500 - font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x / 2, 42)
	view.draw_string_outline(font,origin,text,HORIZONTAL_ALIGNMENT_LEFT,-1,21,5,Color("#102030"))
	view.draw_string(font,origin,text,HORIZONTAL_ALIGNMENT_LEFT,-1,21,edge)
