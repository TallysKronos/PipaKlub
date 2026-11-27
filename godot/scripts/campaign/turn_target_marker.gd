extends Node2D

var on_field := false

func _draw() -> void:
	var accent := Color("ffdc74") if on_field else Color("83f6ff")
	var radius := Vector2(33,41) if on_field else Vector2(72,79)
	for x in [-1,1]:
		for y in [-1,1]:
			var corner := Vector2(x,y)*radius
			var points := PackedVector2Array([corner-Vector2(x*12,0),corner,corner-Vector2(0,y*12)])
			draw_polyline(points,Color("122439"),6)
			draw_polyline(points,accent,3)
	var top := Vector2(0,-radius.y-4)
	var points := PackedVector2Array([top,top+Vector2(-7,-8),top+Vector2(7,-8)])
	if on_field:
		points=PackedVector2Array([top,top+Vector2(-7,-8),top+Vector2(0,-16),top+Vector2(7,-8)])
	draw_colored_polygon(points,accent)
