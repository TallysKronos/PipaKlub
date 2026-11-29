extends RefCounted
## One playback clock per visible Dex card or preview. Textures are shared by Godot.
const Follow = preload("res://scripts/campaign/companion_follow.gd")
const Hud = preload("res://scripts/campaign/hud.gd")
var frames: Array[Texture2D] = []
var durations: Array = []
var index := 0
var clock := 0.0
var breath := false

func region(sheet: Texture2D, rect: Rect2) -> AtlasTexture:
	var frame := AtlasTexture.new()
	frame.atlas = sheet
	frame.region = rect
	frame.filter_clip = true
	return frame

func _init(id: String, action := "idle") -> void:
	var key: String = Follow.OVERWORLD_ALIASES.get(id,id)
	if Follow.animation_manifest.has(key):
		var meta: Dictionary = Follow.animation_manifest[key]
		var sheet: Texture2D = load(meta[action])
		var count := sheet.get_width() / 112
		for i in count:
			frames.append(region(sheet,Rect2(i*112,0,112,112)))
		durations = meta.get(action+"_durations",[])
	elif key == "retalho-original":
		var cell := Vector2(Follow.RETALHO_CELL)
		var front := Rect2(Vector2(cell.x,0),cell)
		frames.append(region(Follow.RETALHO_IDLE,front))
		if action == "walk":
			frames.append(region(Follow.RETALHO_WALK,front))
			frames.append(frames[0])
			frames.append(region(Follow.RETALHO_WALK,Rect2(Vector2(cell.x,2*cell.y),cell)))
	elif key == "eremor":
		const DIR := "res://assets/overworld/kits/camara-do-elo-v1/"
		if action == "idle":
			frames.append(load(DIR+"eremor-overworld-idle.png"))
		else:
			var species: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIR+"eremor-walk.json")).species.eremor
			var sheet: Texture2D = load(DIR+"eremor-walk.png")
			for i in species.animations.move[0]:
				var f: Dictionary = species.frames[i]
				var pose := region(sheet,Rect2(f.x,f.y,f.w,f.h))
				pose.margin = Rect2(Vector2(192,399)-Vector2(f.footAnchor.x,f.footAnchor.y),Vector2.ZERO)
				frames.append(pose)
				durations.append(float(species.frameMs)/1000.0)
	if action == "idle" and frames.size() == 1:
		breath = true
		frames.append(frames[0])
		durations = [.55,.30]
	if durations.size() != frames.size():
		durations = []
		for i in frames.size(): durations.append(.24 if action=="idle" else .125)

func advance(delta: float) -> bool:
	var before := index
	clock += delta
	while not frames.is_empty() and clock >= float(durations[index]):
		clock -= float(durations[index])
		index = (index+1) % frames.size()
	return index != before

func draw(target: CanvasItem, area: Rect2, observed: bool) -> void:
	if frames.is_empty(): return
	var pose := frames[index]
	var rect := Hud.fit_texture(pose,area)
	if breath and index == 1:
		var shift := maxf(1,roundf(rect.size.y*.025))
		rect.position.y += shift
		rect.size.y -= shift
	target.draw_texture_rect(pose,rect,false,Color.WHITE if observed else Color(.07,.13,.23,1))
