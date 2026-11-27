extends Node2D
## Native 384x216 stage, with depth-sorted paper cocoon and live silhouettes.
const FX_PLATFORM = preload("res://assets/campaign/evolution-elo-v2/plataforma.png")
const FX_COLUMN = preload("res://assets/campaign/evolution-elo-v2/coluna.png")
const FX_RINGS = preload("res://assets/campaign/evolution-elo-v2/elos.png")
const FX_EGG = preload("res://assets/campaign/ovo-pipa-v1/casulo-frente.png")
const FX_EGG_BACK = preload("res://assets/campaign/ovo-pipa-v1/casulo-fundo.png")
const FX_RIBBON_BACK = preload("res://assets/campaign/ovo-pipa-v1/fita-tras.png")
const FX_RIBBON_FRONT = preload("res://assets/campaign/ovo-pipa-v1/fita-frente.png")
const Art = preload("res://scripts/campaign/evolution_pixel_sprite.gd")
const REVEAL := 3.35
const END := 6.2
const EMERGE := 4.65
const SKY := Color("101e32")
const INK := Color("22374e")
const TEAL := Color("48c9c4")
const LIGHT := Color("deeff4")
const GOLD := Color("f1ba56")
var from_id := ""
var to_id := ""
var elapsed := 0.0
var reduced_motion := false
var birth_mode := false
var current_id := ""
var creature: Control
var ghost: Control
var ghost_origin := Vector2(136,38)
var threads: Node2D

class Threads extends Node2D:
	var host: Node2D
	func _draw() -> void: host.draw_threads(self)

func _ready() -> void:
	texture_filter = TEXTURE_FILTER_NEAREST
	creature = Art.new()
	creature.model_id = from_id
	creature.size = Vector2(112, 112)
	creature.position = Vector2(136, 69)
	add_child(creature)
	current_id = from_id
	ghost = Art.new()
	ghost.model_id = from_id
	ghost.size = Vector2(112,112)
	ghost.frozen = true
	ghost.ink = 1.0
	ghost.egg_window = true
	add_child(ghost)
	center_ghost()
	threads = Threads.new()
	threads.host = self
	add_child(threads)
	update_stage()

func update_stage() -> void:
	if creature == null: return
	var next := to_id if elapsed >= REVEAL else from_id
	if current_id != next:
		current_id = next
		creature.configure(next)
		creature.elapsed = 0.0
	if ghost.model_id != next:
		ghost.configure(next)
		center_ghost()
	creature.frozen = reduced_motion or (elapsed >= 1.8 and elapsed < 4.2)
	creature.visible = elapsed < 2.55 or elapsed >= EMERGE
	if birth_mode and elapsed < EMERGE: creature.visible = false
	creature.ink = 0.0 if elapsed < REVEAL else 1.0-smoothstep(4.85,5.15,elapsed)
	creature.transmute = smoothstep(.55,2.0,elapsed) if elapsed < REVEAL else -1.0
	var lift := smoothstep(1.7,2.5,elapsed)
	creature.position = Vector2(136,69).lerp(ghost_origin,lift).floor() if elapsed < REVEAL else ghost_origin.lerp(Vector2(136,69),smoothstep(EMERGE,5.15,elapsed)).floor()
	creature.modulate.a = 1.0 if elapsed < REVEAL else smoothstep(EMERGE,4.9,elapsed)
	ghost.visible = elapsed >= REVEAL and elapsed < EMERGE
	ghost.modulate.a = 1.0-smoothstep(4.4,EMERGE,elapsed)
	ghost.egg_opening = opening_width()
	ghost.stage_origin = position
	if reduced_motion:
		creature.ink = 0.0
		creature.transmute = -1.0
		creature.position = Vector2(136,69)
		creature.modulate.a = 1.0
		ghost.visible = false
		creature.visible = true
	creature.update_pose()
	ghost.update_pose()
	queue_redraw()
	threads.queue_redraw()

func center_ghost() -> void:
	# Center the actual opaque body, not the transparent margins of the 112px cell.
	var bounds: Rect2i = ghost.atlas.get_image().get_region(Rect2i(0,0,112,112)).get_used_rect()
	ghost_origin = (Vector2(192,110)-Vector2(bounds.get_center())).floor()
	ghost.position = ghost_origin

func egg_frame() -> int:
	if elapsed < 2.5: return clampi(int((elapsed-1.9)/.6*4),0,3)
	if elapsed < 3.0: return 4+int((elapsed-2.5)*8)%4
	if elapsed < REVEAL: return 8+clampi(int((elapsed-3.0)/(REVEAL-3.0)*4),0,3)
	return 12+clampi(int((elapsed-REVEAL)/.8*4),0,3)

func opening_width() -> float:
	var frame := egg_frame()
	if frame < 8: return 0.0
	return [.04,.09,.15,.22,.38,.58,.8,1.0][frame-8]

func egg_opacity() -> float:
	return 1.0-smoothstep(4.15,4.65,elapsed)

static func pixel_line(canvas: CanvasItem, a: Vector2i, b: Vector2i, color: Color) -> void:
	var p := a
	var dx := absi(b.x - a.x)
	var sx := 1 if a.x < b.x else -1
	var dy := -absi(b.y - a.y)
	var sy := 1 if a.y < b.y else -1
	var error := dx + dy
	while true:
		canvas.draw_rect(Rect2(Vector2(p), Vector2.ONE), color)
		if p == b: break
		var twice := 2 * error
		if twice >= dy:
			error += dy
			p.x += sx
		if twice <= dx:
			error += dx
			p.y += sy

static func diamond(canvas: CanvasItem, center: Vector2i, radius: Vector2i, color: Color) -> void:
	var tips := [center + Vector2i(0, -radius.y), center + Vector2i(radius.x, 0), center + Vector2i(0, radius.y), center - Vector2i(radius.x, 0)]
	for i in 4: pixel_line(canvas, tips[i], tips[(i + 1) % 4], color)

func _draw() -> void:
	var canvas := Rect2(-position,Vector2(get_viewport_rect().size))
	draw_rect(canvas, SKY)
	for i in range(int(floorf(canvas.position.x/58))-1,int(ceilf(canvas.end.x/58))+1):
		var x := 18 + i * 58
		pixel_line(self, Vector2i(x, int(canvas.position.y)), Vector2i(x + 24, int(canvas.end.y)), INK)
		diamond(self, Vector2i(x + 13, 35 + (i % 3) * 37), Vector2i(8, 12), INK)
	var platform_frame := int(elapsed*7.0)%8 if not reduced_motion else 0
	draw_fx(self,FX_PLATFORM,platform_frame)
	if reduced_motion: return
	if birth_mode and elapsed < 2.55:
		var alpha := 1.0-smoothstep(1.85,2.55,elapsed)
		var tips := PackedVector2Array([Vector2(192,56),Vector2(229,109),Vector2(192,162),Vector2(155,109)])
		for i in 4:
			draw_colored_polygon(PackedVector2Array([Vector2(192,109),tips[i],tips[(i+1)%4]]),Color(Color("fff2d3") if i%2 == 0 else TEAL,alpha))
			pixel_line(self,Vector2i(tips[i]),Vector2i(tips[(i+1)%4]),Color(GOLD,alpha))
			pixel_line(self,Vector2i(192,109),Vector2i(tips[i]),Color(GOLD,alpha))
	var charge := smoothstep(.1,.7,elapsed)*(1.0-smoothstep(2.1,2.65,elapsed))
	var rebirth := smoothstep(REVEAL,REVEAL+.2,elapsed)*(1.0-smoothstep(4.95,5.45,elapsed))
	var beam := maxf(charge*.62,rebirth*.82)
	if beam > 0: draw_fx(self,FX_COLUMN,int(elapsed*10.0)%8,beam)
	if elapsed >= .2 and elapsed < 2.55:
		draw_fx(self,FX_RINGS,int(elapsed*8.0)%8,charge*.55)
	if elapsed >= 1.9 and elapsed < 4.65:
		draw_fx(self,FX_RIBBON_BACK,egg_frame(),egg_opacity())
		draw_fx(self,FX_EGG_BACK,egg_frame(),egg_opacity())

static func draw_fx(canvas: CanvasItem, atlas: Texture2D, frame: int, opacity: float = 1.0) -> void:
	canvas.draw_texture_rect_region(atlas,Rect2(96,5,192,192),Rect2(frame*192,0,192,192),Color(1,1,1,opacity),false,true)

func draw_threads(canvas: CanvasItem) -> void:
	if reduced_motion: return
	var charge := smoothstep(.25,.8,elapsed)*(1.0-smoothstep(2.1,2.65,elapsed))
	if elapsed >= .25 and elapsed < 2.55:
		draw_fx(canvas,FX_RINGS,int(elapsed*8.0)%8,charge*.8)
	if elapsed >= 1.9 and elapsed < 4.65:
		# Opaque petals occlude the creature; only their physical opening reveals it.
		draw_fx(canvas,FX_EGG,egg_frame(),egg_opacity())
		draw_fx(canvas,FX_RIBBON_FRONT,egg_frame(),egg_opacity())
	if elapsed >= REVEAL and elapsed < 5.2:
		var burst := clampf((elapsed-REVEAL)/1.3,0,1)
		var opacity := 1.0-smoothstep(4.35,5.2,elapsed)
		for i in 12:
			var p := Vector2i(192,109)+Vector2i(Vector2.from_angle(i*TAU/12)*(40+burst*69))
			var color := Color(GOLD if i%3 == 0 else LIGHT,opacity)
			pixel_line(canvas,p-Vector2i(2,0),p+Vector2i(2,0),color)
			pixel_line(canvas,p-Vector2i(0,2),p+Vector2i(0,2),color)
