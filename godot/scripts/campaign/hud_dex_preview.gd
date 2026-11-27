extends Control
const Dex = preload("res://scripts/campaign/soul_dex.gd")
const Follow = preload("res://scripts/campaign/companion_follow.gd")
var id := ""
var observed := false
var mode := "Arte"
var reduced_motion := false
var elapsed := 0.0
var art: Texture2D
var sheet: Texture2D
var metadata: Dictionary = {}
var frame := -1

func configure(model: String, discovered: bool) -> void:
	id = Dex.canonical(model)
	observed = discovered
	art = Dex.art(id)
	metadata = Follow.animation_manifest.get(Follow.OVERWORLD_ALIASES.get(id,id),{})
	elapsed=0
	set_animation("Arte")

func set_animation(value: String) -> void:
	mode=value
	elapsed=0
	frame=-1
	sheet = load(metadata.get("idle" if mode=="Idle" else "walk","")) if mode!="Arte" and not metadata.is_empty() else null
	queue_redraw()

func _process(delta: float) -> void:
	if mode=="Arte" or sheet==null or reduced_motion or not is_visible_in_tree(): return
	elapsed += delta
	var count: int = metadata.get("frame_counts",{}).get("idle" if mode=="Idle" else "walk",8)
	var next := int(elapsed*(4 if mode=="Idle" else 8))%maxi(1,count)
	var durations: Array=metadata.get("idle_durations" if mode=="Idle" else "walk_durations",[])
	if durations.size()==count:
		var total := 0.0
		for duration in durations: total+=float(duration)
		var clock := fmod(elapsed,maxf(.01,total))
		for i in durations.size():
			clock-=float(durations[i])
			if clock<0: next=i;break
	if next!=frame: frame=next;queue_redraw()

func _draw() -> void:
	var center := Vector2(size.x*.5,size.y-24)
	for r in 3:
		var points := PackedVector2Array()
		for i in 49: points.append(center+Vector2(cos(i*TAU/48)*(size.x*.40-r*13),sin(i*TAU/48)*(22-r*4)))
		draw_polyline(points,Color(.22,.78,1,.65-r*.18),3-r,true)
	var tint := Color.WHITE if observed else Color(.07,.13,.23,1)
	if sheet==null:
		if art!=null: draw_texture_rect(art,preload("res://scripts/campaign/hud.gd").fit_texture(art,Rect2(22,10,size.x-44,size.y-44)),false,tint)
	else:
		var cell := Follow.cell_size(id)
		var zoom := maxf(1,floorf(minf((size.x-20)/cell.x,(size.y-36)/cell.y)))
		var target := Rect2(Vector2((size.x-cell.x*zoom)*.5,size.y-30-cell.y*zoom),cell*zoom)
		draw_texture_rect_region(sheet,target,Rect2(maxi(0,frame)*cell.x,0,cell.x,cell.y),tint,false,true)
