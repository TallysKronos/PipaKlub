extends Button
const Kit = preload("res://scripts/campaign/hud_carretel_kit.gd")
var entry: Dictionary = {}
const SpriteClip = preload("res://scripts/campaign/dex_sprite.gd")
var clip: SpriteClip
var reduced_motion := false
var known := false
var selected := false
var favorite := false
var compact_node := false

func _process(delta: float) -> void:
	if clip and not reduced_motion and is_visible_in_tree() and clip.advance(delta):
		queue_redraw()

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip = SpriteClip.new(entry.id)
	set_meta("recorte_decorated",true)
	for state in ["normal","hover","pressed","focus","disabled"]: add_theme_stylebox_override(state,StyleBoxEmpty.new())
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]: add_theme_color_override(state,Color(0,0,0,0))
	focus_entered.connect(queue_redraw);focus_exited.connect(queue_redraw)
	mouse_entered.connect(queue_redraw);mouse_exited.connect(queue_redraw)

func _draw() -> void:
	Kit.plate(self,Rect2(3,3,size.x-6,size.y-6),selected or has_focus())
	if compact_node:
		Kit.write(self,"%03d" % int(entry.get("number",0)),Vector2(12,21),13,Kit.CYAN,44,true)
		clip.draw(self,Rect2(10,24,48,43),known)
		draw_multiline_string(Kit.Hud.font(true),Vector2(65,33),str(entry.get("name","")) if known else "???",HORIZONTAL_ALIGNMENT_LEFT,size.x-75,15,2,Kit.WHITE)
		return
	Kit.write(self,"%03d" % int(entry.get("number",0)),Vector2(12,23),16,Kit.CYAN,size.x-24,true)
	clip.draw(self,Rect2(15,30,size.x-30,size.y-63),known)
	Kit.write(self,str(entry.get("name","")) if known else "???",Vector2(11,size.y-12),17,Kit.WHITE,size.x-22,true)
	if favorite: Kit.write(self,"★",Vector2(size.x-27,24),15,Color("ffcf60"))
