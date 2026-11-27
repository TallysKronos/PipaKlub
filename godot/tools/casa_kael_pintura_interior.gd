extends SceneTree
## Generates the room's native-density, binary-alpha sprites from its painting sheets.
const SOURCE := "res://../art/casa-kael-v2/interior/fontes-pintura/"
const TARGET := "res://assets/campaign/kael-interior-painted/"
const BEDROOM := [
	["cama",192,130],["bancada",194,145],["cadeira-estudo",50,51],
	["armario",103,148],["tv",109,85],["estante",97,114]]
const LIVING := [
	["sofa",184,117],["mesa-centro",112,65],["mesa-jantar",118,86],
	["cadeira",47,54],["geladeira",85,151],["vaso",31,42]]
const WALL := [
	["cozinha",235,181,.5],["quadro",26,49,.5],
	["janela",157,136,-.5],["varanda",80,145,.5]]
## Support point in the uncut atlas and the two rigid base slopes measured
## from it. One affine correction per piece keeps edges straight across the sprite.
const SUPPORTS := {
	"sofa": [Vector2(195,450),.46,-.51],
	"mesa-centro": [Vector2(727,419),.49,-.51],
	"mesa-jantar": [Vector2(1307,449),.49,-.52],
	"geladeira": [Vector2(773,959),.45,-.57],
	"cama": [Vector2(334,467),.57,-.52],
	"bancada": [Vector2(653,491),.51,-.49],
	"armario": [Vector2(299,999),.45,-.51],
	"tv": [Vector2(834,997),.48,-.53],
	"estante": [Vector2(1214,991),.52,-.54]
}

func _initialize() -> void:
	for board in [["quarto",3,BEDROOM,false],["terreo",3,LIVING,true],["arquitetura",2,WALL,true]]:
		if not export_board(board[0],board[1],board[2],board[3]):
			quit(1)
			return
	quit()

func export_board(file: String, columns: int, specs: Array, key_green: bool) -> bool:
	var source := Image.load_from_file(ProjectSettings.globalize_path(SOURCE + file + ".png"))
	if source == null or source.is_empty():
		return false
	source.convert(Image.FORMAT_RGBA8)
	var cell := Vector2i(source.get_width() / columns, source.get_height() / 2)
	for i in specs.size():
		var id: String = specs[i][0]
		var crop := Rect2i(Vector2i(i % columns, i / columns) * cell,cell)
		if file == "quarto" and i == 1:
			crop.size.x += 32  # The desk's right rear leg crosses the nominal cell boundary.
		if file == "quarto" and i == 2:
			crop.position.x += 32
			crop.size.x -= 32
		if file == "terreo" and i < 3:
			var edges := [0,560,1000,1536]
			crop.position.x = edges[i]
			crop.size.x = edges[i+1]-edges[i]
		var art := source.get_region(crop)
		clean_alpha(art,key_green)
		var bounds := art.get_used_rect()
		if not bounds.has_area() or bounds.position.x < 2 or bounds.position.y < 2 or bounds.end.x > art.get_width()-2 or bounds.end.y > art.get_height()-2:
			push_error("Recorte inválido ou encostando na célula: " + str(specs[i][0]) + " " + str(bounds))
			return false
		art = art.get_region(bounds)
		var contact := Vector2i(-1,-1)
		if SUPPORTS.has(id):
			var calibration: Array = SUPPORTS[id]
			var base: Vector2 = calibration[0] - Vector2(crop.position + bounds.position)
			contact = align_furniture(art,Vector2i(specs[i][1],specs[i][2]),base,calibration[1],calibration[2])
		elif specs[i].size() == 4:
			align_wall(art,specs[i][1],specs[i][2],specs[i][3])
		else:
			art.resize(specs[i][1],specs[i][2],Image.INTERPOLATE_LANCZOS)
		clean_alpha(art,false)
		var trimmed := art.get_used_rect()
		art = art.get_region(trimmed)
		if art.save_png(ProjectSettings.globalize_path(TARGET + id + ".png")) != OK:
			return false
		print(id, " ", art.get_size(), " apoio ", contact - trimmed.position if contact.x >= 0 else "padrão")
	return true

func clean_alpha(art: Image, key_green: bool) -> void:
	for y in art.get_height():
		for x in art.get_width():
			var pixel := art.get_pixel(x,y)
			if pixel.a < .64 or (key_green and pixel.g > .62 and pixel.g-pixel.r > .25 and pixel.g-pixel.b > .24):
				art.set_pixel(x,y,Color.TRANSPARENT)
			else:
				pixel.a = 1
				art.set_pixel(x,y,pixel)

func align_furniture(art: Image, size: Vector2i, base: Vector2, left_slope: float, right_slope: float) -> Vector2i:
	# The difference of the new slopes must be 1 (+.5 and -.5).
	var slope_span := left_slope-right_slope
	var shear := .5-left_slope/slope_span
	var source_span := float(art.get_height())/slope_span+absf(shear)*art.get_width()
	# Retain the readable proportions of the object when the calibrated version grows taller.
	var width := mini(size.x,floori(float(art.get_width())*(size.y+14)/source_span))
	var scale_x := float(width)/art.get_width()
	var height := roundi(art.get_height()*scale_x/slope_span)
	var scale := Vector2(width,height)/Vector2(art.get_size())
	var anchor := Vector2i((base * scale).round())
	var offsets := PackedInt32Array()
	var low := 0
	var high := 0
	for x in width:
		var dy := roundi((x-anchor.x)*shear)
		low = mini(low,dy)
		high = maxi(high,dy)
		offsets.append(dy)
	art.resize(width,height,Image.INTERPOLATE_LANCZOS)
	var corrected := Image.create_empty(width,height+high-low,false,Image.FORMAT_RGBA8)
	for x in width:
		corrected.blit_rect(art,Rect2i(x,0,1,height),Vector2i(x,offsets[x]-low))
	art.copy_from(corrected)
	return anchor-Vector2i(0,low)

func align_wall(art: Image, width: int, height: int, target_slope: float) -> void:
	# Fit the source's top edge away from its corner bevels and reproject it to 2:1.
	var source_width := art.get_width()
	var source_y: Array[int] = []
	for fraction in [.25,.75]:
		var x := roundi(source_width*float(fraction))
		for y in art.get_height():
			if art.get_pixel(x,y).a >= .64:
				source_y.append(y)
				break
	if source_y.size() != 2:
		art.resize(width,height,Image.INTERPOLATE_LANCZOS)
		return
	var scaled_slope := (source_y[1]-source_y[0])*float(height)/float(art.get_height())/(width*.5)
	var shear := target_slope - scaled_slope
	art.resize(width,height,Image.INTERPOLATE_LANCZOS)
	var extended := Image.create_empty(width,height+ceili(absf(shear)*width)+2,false,Image.FORMAT_RGBA8)
	for x in width:
		var y := roundi(shear*x-minf(0,shear*(width-1)))
		extended.blit_rect(art,Rect2i(x,0,1,height),Vector2i(x,y))
	art.copy_from(extended)
