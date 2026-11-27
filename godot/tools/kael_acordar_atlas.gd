extends SceneTree
const SOURCE := "res://../art/casa-kael-v2/interior/prologo/fontes/poses-kael.png"
const TARGET := "res://assets/campaign/kael-acordar/poses.png"
const CELL := 72
const POSE_SIZES := [Vector2i(55,43),Vector2i(52,59),Vector2i(33,60),Vector2i(38,59)]

func _initialize() -> void:
	var source := Image.load_from_file(SOURCE)
	if source == null or source.is_empty():
		quit(1)
		return
	source.convert(Image.FORMAT_RGBA8)
	var cell := source.get_size()/2
	var sheet := Image.create_empty(CELL*4,CELL,false,Image.FORMAT_RGBA8)
	for i in 4:
		var frame := source.get_region(Rect2i(Vector2i(i%2,i/2)*cell,cell))
		for y in frame.get_height():
			for x in frame.get_width():
				var c := frame.get_pixel(x,y)
				if c.g>.6 and c.g-c.r>.20 and c.g-c.b>.20:
					frame.set_pixel(x,y,Color.TRANSPARENT)
		var b := frame.get_used_rect()
		if not b.has_area() or b.position.x<3 or b.position.y<3 or b.end.x>cell.x-3 or b.end.y>cell.y-3:
			push_error("Incomplete pose %d" % i)
			quit(1)
			return
		frame = frame.get_region(b)
		var size: Vector2i = POSE_SIZES[i]
		frame.resize(size.x,size.y,Image.INTERPOLATE_LANCZOS)
		for y in size.y:
			for x in size.x:
				var c := frame.get_pixel(x,y)
				if c.a<.68:
					frame.set_pixel(x,y,Color.TRANSPARENT)
				elif c.a<1.0:
					c.a=1
					frame.set_pixel(x,y,c)
		sheet.blit_rect(frame,Rect2i(Vector2i.ZERO,size),Vector2i(i*CELL,0))
	quit(0 if sheet.save_png(TARGET)==OK else 1)
