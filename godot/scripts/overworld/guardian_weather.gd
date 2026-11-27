extends Node2D
## Efeitos locais no plano do guardião. O ciclo começa com sinais pequenos,
## atinge o pico e abre espaço para a leitura do sprite.
const REGION := {
	"freyalince": ["Tornado no círculo de pedras", "O capim se deita em espiral. No olho do redemoinho, Freyalince abre o manto.", Vector2(.55,.40)],
	"juramentauro": ["Abalo na Gruta do Moinho", "Pedrinhas saltam na ponte. Juramentauro finca os cascos na ilha e o lago responde em ondas.", Vector2(.64,.47)],
	"trovabode": ["Tempestade vulcânica", "A cratera expele cinza. Um raio azul corre do casco de Trovabode até a primeira fissura.", Vector2(.69,.50)],
	"runalce": ["Nevasca na Coroa Glacial", "As pegadas de Kael desaparecem na neve. As pipas-corvo de Runalce se viram contra a rajada.", Vector2(.34,.48)],
	"marenove": ["Corrente de retorno", "As bolhas mudam de rumo. Capiboia firma as nadadeiras quando a trompa de Marenove faz a água voltar pelo trono.", Vector2(.55,.48)],
}
var impact_left := 0.0
var species := ""

func answer_cry() -> void:
	impact_left = 0.72
	queue_redraw()
var clock := 0.0
var strength := 0.0

func _process(delta: float) -> void:
	if strength > 0 and is_visible_in_tree():
		clock += delta
		impact_left = maxf(0, impact_left - delta)
		queue_redraw()

func _draw() -> void:
	if strength <= 0:
		return
	if impact_left > 0:
		_draw_impact(1.0 - impact_left / 0.72)
	var rise := smoothstep(0.0, .35, fmod(clock, 4.0) / 4.0)
	var wave := strength * (.25 + .75 * rise)
	for i in 18:
		var t := fposmod(clock * .54 + i * .38197, 1.0)
		var lane := sin(i * 13.9)
		var opacity := sin(PI * t) * wave
		match species:
			"freyalince":
				var a := clock * 4 + i * 2.4
				var r := 19 + 60 * t
				var p := Vector2(cos(a) * r, -83 * t + sin(a) * r * .23)
				draw_line(p, p + Vector2(-sin(a) * 12, cos(a) * 3), Color(.87,.85,.47,opacity), 2)
			"juramentauro":
				var p := Vector2(lane * 81, cos(i * 6.7) * 16)
				draw_rect(Rect2(p - Vector2(0, absf(sin(t * PI)) * 13 * wave), Vector2(4,3)), Color(.87,.74,.60,opacity))
				if i % 6 == 0:
					_ring(t, 90, Color(.55,.89,.93,opacity * .7))
			"trovabode":
				var p := Vector2(lane * 67 + t * 17, -t * 85)
				draw_line(p, p + Vector2(-2,5), Color(1,.49,.17,opacity), 2)
				if i == 0 and fmod(clock, 2.5) < .28:
					draw_polyline(PackedVector2Array([Vector2(-12,-5),Vector2(-22,2),Vector2(-31,-2),Vector2(-45,7),Vector2(-41,7),Vector2(-62,12)]), Color(.46,.88,1,wave), 2)
			"runalce":
				var p := Vector2(115 - t * 230, -33 + lane * 49 + t * 22)
				draw_line(p, p + Vector2(10,-2), Color(.83,.96,1,opacity), 2)
			"marenove":
				if i % 6 == 0:
					_ring(t, 100, Color(.66,.85,1,opacity))
				var angle := t * TAU + i
				var p := Vector2(cos(angle) * (82-58*t), sin(angle) * (24-16*t) - t*26)
				draw_arc(p, 2, 0, TAU, 8, Color(.70,1,1,opacity), 1)

func _ring(t: float, radius: float, tint: Color) -> void:
	var points := PackedVector2Array()
	for j in 37:
		var a := j * TAU / 36
		points.append(Vector2(cos(a),sin(a)*.24) * (12 + t * radius))
	draw_polyline(points, tint, 1.5)

func _draw_impact(t: float) -> void:
	var fade := (1.0 - t) * strength
	match species:
		"juramentauro":
			_ring(t, 104, Color(.90,.78,.59,fade))
			_ring(t * t, 74, Color(.98,.88,.72,fade))
		"marenove":
			for i in 2:
				var radius := 12.0 + maxf(0, t - i * .20) * 67.0
				draw_arc(Vector2(0,-37), radius, PI * 1.13, PI * 1.88, 23, Color(.64,.95,1,fade), 2)
		"trovabode":
			var stretch := .5 + .5 * minf(1, t * 6)
			for side in [-1, 1]:
				var points := PackedVector2Array()
				for p in [Vector2(7,0),Vector2(22,4),Vector2(26,0),Vector2(45,8),Vector2(51,6),Vector2(68,10)]:
					points.append(Vector2(p.x * side * stretch, p.y))
				draw_polyline(points,Color(.62,.91,1,fade),2)
		"freyalince", "runalce":
			for i in 8:
				var a := i * TAU / 8.0 + t * 1.6
				var p := Vector2(cos(a)*(26+48*t),sin(a)*11-16-30*t)
				if species == "runalce":
					p.y -= 32
					draw_line(p-Vector2(2,0),p+Vector2(2,0),Color(.85,.98,1,fade),1)
					draw_line(p-Vector2(0,3),p+Vector2(0,3),Color(.85,.98,1,fade),1)
				else:
					draw_line(p,p+Vector2(-sin(a)*9,cos(a)*4),Color(.95,.86,.39,fade),2)
