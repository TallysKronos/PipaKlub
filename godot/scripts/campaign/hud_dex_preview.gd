extends Control
const Dex = preload("res://scripts/campaign/soul_dex.gd")
var id := ""
var observed := false
var reduced_motion := false
var clip: Dex.SpriteClip

func configure(model: String, discovered: bool) -> void:
	id = Dex.canonical(model)
	observed = discovered
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_animation("idle")

func set_animation(action: String) -> void:
	clip = Dex.SpriteClip.new(id,action)
	queue_redraw()

func _process(delta: float) -> void:
	if clip and not reduced_motion and is_visible_in_tree() and clip.advance(delta):
		queue_redraw()

func _draw() -> void:
	var center := Vector2(size.x*.5,size.y-24)
	for r in 3:
		var points := PackedVector2Array()
		for i in 49: points.append(center+Vector2(cos(i*TAU/48)*(size.x*.40-r*13),sin(i*TAU/48)*(22-r*4)))
		draw_polyline(points,Color(.22,.78,1,.65-r*.18),3-r,true)
	if clip: clip.draw(self,Rect2(16,8,size.x-32,size.y-36),observed)
