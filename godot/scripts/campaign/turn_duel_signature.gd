extends Node2D

const STYLES := {
	"rabbito":["elo",Color("ffe190")],
	"azulao":["penas",Color("84d3ff")],
	"mata":["folhas",Color("afff7a")],
	"nozinho":["nó",Color("ffc05a")],
	"lacertubo":["onda",Color("64f4e9")],
	"trinca-brasas":["brasas",Color("ff8148")]
}

const DOBER_MOTIFS := {
	"dobrinco": "aba",
	"dobrim": "sanfona",
	"doberman-c": "vela",
	"dobracula": "lamina"
}

var combatant := ""
var direction := 1.0
var progress := 0.0

func _process(delta: float) -> void:
	progress+=delta/.42
	if progress>=1.0:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	if combatant in DOBER_MOTIFS:
		draw_dober_motif(DOBER_MOTIFS[combatant])
		return
	var style: Array = STYLES.get(combatant,["elo",Color("b4dfff")])
	var color: Color = style[1]
	var fade := sin(progress*PI)
	for i in 3:
		var angle := TAU*(progress+float(i)/3.0)
		var offset := Vector2(cos(angle)*82+progress*85*direction,sin(angle)*59)
		var ink := Color(color,fade)
		draw_circle(offset,23,Color(.03,.08,.19,fade*.72),true,-1,true)
		match style[0]:
			"elo":
				draw_arc(offset,13,angle,angle+PI*1.6,18,ink,4,true)
			"penas":
				draw_line(offset+Vector2(-20*direction,17),offset+Vector2(14*direction,-10),ink,5,true)
				draw_line(offset,offset+Vector2(-15*direction,-10),ink,3,true)
			"folhas":
				draw_colored_polygon(PackedVector2Array([offset+Vector2(-12,9),offset+Vector2(-7,-8),offset+Vector2(16,-12),offset+Vector2(6,6)]),ink)
			"nó":
				draw_arc(offset,16,0,TAU,22,ink,5,true)
				draw_arc(offset+Vector2(15*direction,7),13,0,TAU,20,ink,4,true)
			"onda":
				draw_arc(offset,21,angle,angle+PI,18,ink,5,true)
				draw_circle(offset+Vector2(8,-24),4,ink)
			"brasas":
				draw_colored_polygon(PackedVector2Array([offset+Vector2(-10,8),offset+Vector2(0,-22),offset+Vector2(9,8),offset+Vector2(0,15)]),ink)


# Draw in attack-facing coordinates so a rival sends the folds toward the player.
func draw_dober_motif(motif: String) -> void:
	var t := smoothstep(.12, .88, progress)
	var alpha := minf(progress * 9.0, (1.0-progress)*6.0)
	var paper := Color(Color("fff0c2"), alpha)
	var gold := Color(Color("ffad42"), alpha)
	var ink := Color(Color("24243d"), alpha)
	draw_set_transform(Vector2.ZERO, 0, Vector2(direction, 1))
	match motif:
		"aba":
			for i in 3:
				var center := Vector2(25+i*24+t*(30+i*9), -27-i*13-sin(t*PI)*16)
				var wing := 5.0+sin(t*PI)*9.0
				fold(center, Vector2(-19,-wing), Vector2(0,5), Vector2(17,-4), paper, ink)
				fold(center, Vector2(-13,9), Vector2(0,5), Vector2(17,-4), gold, ink)
		"sanfona":
			var width := lerpf(5, 20, t)
			var origin := Vector2(32, -6)
			for i in 5:
				var center := origin+Vector2(width*i, -3*i)
				fold(center, Vector2(-width,-16), Vector2(0,-23), Vector2(0,16), paper, ink)
				fold(center, Vector2(-width,-16), Vector2(0,16), Vector2(-width,22), gold, ink)
		"vela":
			for i in 3:
				var center := Vector2(25+22*i+t*48, -13*i)
				fold(center, Vector2(-40-t*12,15), Vector2(15,-27), Vector2(4,5), gold, ink)
				draw_line(center+Vector2(-49,19),center+Vector2(4,7),paper,2)
		"lamina":
			var point := Vector2(28+t*92, 34-t*99)
			var tail := Vector2(18+t*28, 40-t*32)
			var ribbon := Color(Color("bd3655"), alpha)
			var edge := (point-tail).orthogonal().normalized()*7
			fold(Vector2.ZERO, tail-edge, tail+edge, point, paper, ink)
			fold(Vector2.ZERO, tail+edge, tail+edge*2.5+Vector2(-16,10), point, ribbon, ink)
			var flash := sin(t*PI)*11
			draw_line(point-Vector2(0,flash),point+Vector2(0,flash),gold,2)

func fold(origin: Vector2, a: Vector2, b: Vector2, c: Vector2, fill: Color, outline: Color) -> void:
	var points := PackedVector2Array([origin+a,origin+b,origin+c])
	draw_colored_polygon(points, fill)
	points.append(points[0])
	draw_polyline(points, outline, 2)