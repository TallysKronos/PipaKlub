extends Control
## Small material illustrations, not baked into the backdrop or a hand cursor.
var stage := 0
var index := 0

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE

func _draw() -> void:
	var zoom := minf(size.x/110,size.y/56)
	draw_set_transform(Vector2.ZERO,0,Vector2.ONE*zoom)
	if stage == 0:
		draw_line(Vector2(26,43),Vector2(85,12),Color("9f622e"),10,true)
		draw_line(Vector2(26,41),Vector2(85,10),Color("e3a747"),7,true)
		draw_line(Vector2(26,39),Vector2(85,8),Color("ffe2a0"),2,true)
		for p in [Vector2(26,41),Vector2(85,10)]: draw_circle(p,5,Color("f6cf7c"))
	elif stage == 2:
		var color := Color("fff2d3") if index%2 == 0 else Color("42b9bd")
		var points := PackedVector2Array([Vector2(27,47),Vector2(77,8),Vector2(86,47)])
		draw_colored_polygon(points,color)
		draw_colored_polygon(PackedVector2Array([Vector2(27,47),Vector2(77,8),Vector2(66,47)]),color.darkened(.15))
		draw_polyline(PackedVector2Array([points[0],points[1],points[2],points[0]]),Color("102740"),2,true)
	else:
		draw_line(Vector2(24,43),Vector2(86,12),Color("d7a652"),7,true)
		for i in 4: draw_line(Vector2(48+i*5,23),Vector2(59+i*5,37),Color("fff2d3"),3,true)
		draw_arc(Vector2(60,30),14,-PI*.7,PI*.8,22,Color("52e6eb"),2,true)
