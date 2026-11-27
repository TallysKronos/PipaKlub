extends RefCounted

const Palette = preload("res://scripts/campaign/battle_hud_skin.gd")
const Tokens = preload("res://scripts/campaign/ui_tokens.gd")
const Hud = preload("res://scripts/campaign/hud.gd")
const Controls = preload("res://scripts/campaign/controls.gd")
static var _icons: Dictionary = {}

static func badge(canvas: Control, desired: Vector2, message: String, action: String, asset: String, color: Color, obstacles: Array[Vector2], active: bool = false) -> Rect2:
	var font := Tokens.label()
	var width := maxf(165.0,font.get_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+99.0)
	var bounds := Rect2(12,170,canvas.size.x-24,maxf(50,canvas.size.y*.76-170))
	var rect := Rect2(Vector2.ZERO,Vector2(width,44))
	var placed := false
	for offset in [Vector2.ZERO,Vector2(0,58),Vector2(0,-58),Vector2(135,0),Vector2(-135,0)]:
		rect.position = desired+offset-Vector2(width*.5,0)
		rect.position = rect.position.clamp(bounds.position,bounds.end-rect.size)
		var clear := true
		for obstacle in obstacles:
			if rect.grow(12).intersects(Rect2(obstacle-Vector2(56,68),Vector2(112,136))):
				clear = false
				break
		if clear:
			placed = true
			break
	if not placed: return Rect2()
	Palette.panel(canvas,rect,color,9,active)
	var path := "res://assets/ui/battle-blue-v1/"+asset+".png"
	if not _icons.has(path): _icons[path] = load(path)
	canvas.draw_texture_rect(_icons[path],Hud.fit_texture(_icons[path],Rect2(rect.position+Vector2(6,4),Vector2(36,36))),false)
	canvas.draw_string(font,rect.position+Vector2(47,28),message,HORIZONTAL_ALIGNMENT_LEFT,-1,20,color)
	var glyph: Texture2D = Controls.glyph(action) if not action.is_empty() else null
	if glyph != null:
		canvas.draw_texture_rect(glyph,Hud.fit_texture(glyph,Rect2(rect.end-Vector2(42,38),Vector2(34,32))),false)
	elif not action.is_empty():
		canvas.draw_string(font,rect.end-Vector2(35,16),Controls.prompt(action),HORIZONTAL_ALIGNMENT_LEFT,-1,17,Palette.WHITE)
	return rect
