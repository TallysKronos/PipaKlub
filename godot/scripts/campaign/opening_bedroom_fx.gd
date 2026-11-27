extends Node2D
## The approved cocoon is composited in the room instead of opening a separate ritual screen.
const Hatch = preload("res://scripts/campaign/evolution_pixel_stage.gd")
var craft := -1
var egg := -1.0

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 200

func _draw() -> void:
	if egg >= 0:
		draw_cocoon()
	elif craft >= 0:
		draw_kite()

func draw_kite() -> void:
	# The same cutting mat covers the in-game desk's decorative paper during assembly.
	draw_colored_polygon(PackedVector2Array([Vector2(-24,4),Vector2(0,-10),Vector2(22,-1),Vector2(-2,13)]),Color("356759"))
	var points := PackedVector2Array([Vector2(-13,1),Vector2(1,-12),Vector2(15,-3),Vector2(2,9)])
	if craft >= 1:
		draw_colored_polygon(PackedVector2Array([points[0],points[1],points[3]]),Color("eee0a5"))
		draw_colored_polygon(PackedVector2Array([points[1],points[2],points[3]]),Color("51aab7"))
		for i in points.size():
			draw_line(points[i],points[(i+1)%points.size()],Color("33465b"),1)
	draw_line(points[0],points[2],Color("d2a266"),1)
	draw_line(points[1],points[3],Color("d2a266"),1)
	if craft >= 2:
		draw_polyline(PackedVector2Array([points[3],Vector2(8,12),Vector2(15,8),Vector2(22,11)]),Color("df9b65"),2)

func draw_cocoon() -> void:
	var opacity := smoothstep(.10,.65,egg) * (1.0-smoothstep(2.56,3.0,egg))
	var pulse := (.77 + sin(egg*8.0)*.15) * opacity
	if egg >= 2.02:
		pulse += .22 * (1.0-smoothstep(2.10,2.48,egg))
	# Broad polygon bands light the desk without a screen flash.
	for i in range(3,0,-1):
		var radius := float(i)*22.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(-radius,9),Vector2(-radius*.52,-23),Vector2(radius*.37,-28),
			Vector2(radius,0),Vector2(radius*.54,34),Vector2(-radius*.35,34)
		]),Color(.36,.72,1.0,pulse*.12))
	if opacity <= .01:
		return
	var frame := 4+posmod(int(egg*7),4)
	if egg < .7:
		frame = clampi(int(egg/.7*4),0,3)
	elif egg >= 1.6:
		frame = 8+clampi(int((egg-1.6)*7),0,7)
	var source := Rect2(frame*192,0,192,192)
	var dest := Rect2(-54,-55,108,108)
	for art: Texture2D in [Hatch.FX_RIBBON_BACK,Hatch.FX_EGG_BACK,Hatch.FX_EGG,Hatch.FX_RIBBON_FRONT]:
		draw_texture_rect_region(art,dest,source,Color(1,1,1,opacity),false,true)
