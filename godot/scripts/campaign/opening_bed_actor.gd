extends Node2D
## Character-only cels registered against the existing painted bed.
const SHEET := preload("res://assets/campaign/kael-acordar/poses.png")
const CELL := 72
const SIZES := [Vector2(55,43),Vector2(52,59),Vector2(33,60),Vector2(38,59)]
enum Pose { ASLEEP, BRACED, SEATED, RISING }
var bed_texture: Texture2D
var floor_point := Vector2.ZERO
var pose := Pose.ASLEEP
var cue: Node2D

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 200

func show_cue() -> void:
	cue = Node2D.new()
	cue.name = "WakeExclamation"
	cue.position = position + Vector2(40,7)
	cue.z_index = z_index + 1
	get_parent().add_child(cue)
	cue.draw.connect(func():
		cue.draw_rect(Rect2(-6,-13,12,21),Color("22334f"))
		cue.draw_rect(Rect2(-4,-12,8,18),Color("fff0bf"))
		cue.draw_rect(Rect2(-1,-10,3,9),Color("25354c"))
		cue.draw_rect(Rect2(-1,1,3,3),Color("25354c")))

func hide_cue() -> void:
	if is_instance_valid(cue):
		cue.hide()
		cue.queue_free()

func set_pose(value: Pose) -> void:
	pose = value
	queue_redraw()

func _draw() -> void:
	var size: Vector2 = SIZES[pose]
	var origin: Vector2
	match pose:
		Pose.ASLEEP: origin = Vector2(25,21)
		Pose.BRACED: origin = Vector2(31,9)
		Pose.SEATED: origin = floor_point-Vector2(20,size.y+11)
		_: origin = floor_point-Vector2(19,size.y-2)
	draw_texture_rect_region(SHEET,Rect2(origin.round(),size),Rect2(Vector2(pose*CELL,0),size))
	if pose == Pose.ASLEEP and bed_texture != null:
		draw_cover()

func draw_cover() -> void:
	# Redraw only the original blanket pixels on the lower side of its fold.
	var size := bed_texture.get_size()
	var cloth := PackedVector2Array([Vector2(0,91),Vector2(size.x,13),size,Vector2(0,size.y)])
	var uv := PackedVector2Array()
	for vertex in cloth:
		uv.append(vertex/size)
	draw_polygon(cloth,PackedColorArray([Color.WHITE]),uv,bed_texture)
