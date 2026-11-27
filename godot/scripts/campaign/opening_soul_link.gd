extends Node2D
## Two strands meet, braid, and settle at the two soul anchors.
var from := Vector2.ZERO
var to := Vector2.ZERO
var elapsed := 0.0
var question := false

func _draw() -> void:
	if question:
		var at := to + Vector2(0,-55)
		draw_rect(Rect2(at-Vector2(7,13),Vector2(15,22)),Color("20304e"))
		draw_rect(Rect2(at-Vector2(5,11),Vector2(11,18)),Color("fff0ba"))
		var font := ThemeDB.fallback_font
		draw_string(font,at+Vector2(-4,3),"?",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("20304e"))
		return
	var travel := smoothstep(0.0,.8,elapsed)
	var opacity := 1.0-smoothstep(1.8,2.6,elapsed)
	for strand in 2:
		var points := PackedVector2Array()
		for i in 47:
			var t := float(i)/46
			if absf(t-.5) > travel*.5:
				continue
			var base := from.lerp(to,t)
			var wave := sin(t*TAU*2.0-elapsed*7.0+strand*PI)*3.0*sin(t*PI)
			points.append((base+Vector2(0,wave-18*sin(t*PI))).round())
		if points.size()>1:
			draw_polyline(points,Color(Color("7be7ed") if strand==0 else Color("f5d599"),opacity),2,false)
	for anchor in [from,to]:
		var pulse := sin(elapsed*6)*2+5
		var a := Vector2(pulse,0)
		var b := Vector2(0,pulse)
		draw_polyline(PackedVector2Array([anchor-b,anchor+a,anchor+b,anchor-a,anchor-b]),Color(.9,1,1,opacity),1,false)
