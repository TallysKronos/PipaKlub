extends SceneTree
## Paint the night view inside the existing glass apertures, preserving the frames and alpha.
const KIT := "res://assets/campaign/kael-interior-painted/"
const SKY := "res://../art/casa-kael-v2/interior/prologo/fontes/vista-noturna.png"
const WINDOW_PANES := [Vector2i(26,48),Vector2i(53,112),Vector2i(118,134)]
const BALCONY_PANES := [Vector2i(9,36),Vector2i(47,72)]

func _initialize() -> void:
	var sky := Image.load_from_file(SKY)
	if sky == null or sky.is_empty():
		push_error("Night panorama is missing")
		quit(1)
		return
	sky.resize(111,54,Image.INTERPOLATE_LANCZOS)
	var window_ok := finish_glass(sky,"janela",WINDOW_PANES,-.5,83.2,51.0)
	var door_ok := finish_glass(sky,"varanda",BALCONY_PANES,.5,8.9,60.5)
	quit(0 if window_ok and door_ok else 1)

func finish_glass(sky: Image, id: String, panes: Array, slope: float, start_height: float, depth: float) -> bool:
	var sprite := Image.load_from_file(KIT+id+".png")
	if sprite == null or sprite.is_empty():
		return false
	sprite.convert(Image.FORMAT_RGBA8)
	for y in sprite.get_height():
		for x in sprite.get_width():
			var c := sprite.get_pixel(x,y)
			var relative_y := y - start_height - slope*x
			var glass := inside_pane(x,panes)
			if glass and relative_y >= 0 and relative_y < depth:
				var sx := x-25 if id=="janela" else 55+floori(x*.72)
				var sy := floori(relative_y/depth*sky.get_height())
				c = sky.get_pixel(clampi(sx,0,sky.get_width()-1),sy).lerp(Color("34466c"),.28)
				# Subtle glints follow the glass rather than flying over the frame.
				if posmod(x*2+y,59) < 2:
					c = c.lerp(Color("738fba"),.16)
				sprite.set_pixel(x,y,c)
			elif c.a > 0:
				var tint := Color(.63,.69,.83,1)
				if id=="varanda" and glass and relative_y>=depth and c.r>c.b*1.25:
					# The small square holes in the blue rail face the same night sky.
					c = c.lerp(Color("343e64"),.78)
				elif glass and (relative_y>-2 and relative_y<depth+2) and c.r>.43:
					c = c.lerp(Color("26395e"),.72)
				sprite.set_pixel(x,y,c*tint)
	return sprite.save_png(KIT+id+"-noite.png")==OK

func inside_pane(x: int, panes: Array) -> bool:
	for pane: Vector2i in panes:
		if x>=pane.x and x<=pane.y:
			return true
	return false
