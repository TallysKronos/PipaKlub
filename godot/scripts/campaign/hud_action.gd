extends Control
const Layout=preload("res://scripts/campaign/hud_layout.gd")
## Shared PIP-68 action. Reference volume 112×128 at 1080p; fixed art proportions.
const Tokens = preload("res://scripts/campaign/ui_tokens.gd")
const Ink = preload("res://scripts/campaign/battle_ink.gd")
const Hud = preload("res://scripts/campaign/hud.gd")
const Controls = preload("res://scripts/campaign/controls.gd")
const BattleSkin = preload("res://scripts/campaign/battle_hud_skin.gd")
const ICON_PATH := "res://assets/ui/battle-blue-v1/"
const TILE := Rect2(2,12,108,112)
const TRACK := Rect2(11,116,90,2)
var action_texture: Texture2D
signal held_changed(held: bool)
var title := "Cortar"
var lock_reason := ""
var selected := false
var active := false
var charge := 0.0
var reduced_motion := false
var icon_id := "attack"
var key_text := ""
var action_id := "cut"
var cooldown := 0.0
var cooldown_peak := 0.0
var was_cooling := false
var ready_flash := 0.0
var cost := 0
var enough_energy := true
func _ready() -> void:
	var path := ICON_PATH+icon_id+".png"
	action_texture = load(path) if ResourceLoader.exists(path) else load(Ink.ROOT+"actions-painted-v1/"+icon_id+".png")
	custom_minimum_size = Vector2(112,128) * get_viewport_rect().size.y / 1080.0
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
func _process(dt: float) -> void:
	if cooldown > 0: cooldown_peak = maxf(cooldown_peak,cooldown)
	elif was_cooling: ready_flash = .12; cooldown_peak = 0
	was_cooling = cooldown > 0
	ready_flash = maxf(0,ready_flash-dt)
	if ready_flash > 0 or cooldown > 0: queue_redraw()
func regions() -> Dictionary:
	var f := size.y / 128.0
	return {"caption":Rect2(5,84,102,20),"state":Rect2(8,20,29,26),"button":TILE,"factor":f}
func button_polygon() -> PackedVector2Array:
	return BattleSkin.corners(TILE,11)

func fill_polygons(progress: float) -> Array[PackedVector2Array]:
	if progress <= 0.0: return []
	var a := TRACK.position
	var b := Vector2(a.x+TRACK.size.x*clampf(progress,0.0,1.0),TRACK.end.y)
	return [PackedVector2Array([a,Vector2(b.x,a.y),b,Vector2(a.x,b.y)])]

func _draw() -> void:
	var factor := size.y / 128.0
	var readable:=ceili(Layout.type("micro")/maxf(.01,factor))
	draw_set_transform(Vector2((size.x-112*factor)/2,0),0,Vector2.ONE*factor)
	var emphasized := active or selected or has_focus() or (ready_flash>0 and not reduced_motion)
	var accent := BattleSkin.GOLD if action_id=="signature" else BattleSkin.CYAN
	var ready := enough_energy and lock_reason.is_empty() and cooldown<=0
	BattleSkin.panel(self,TILE,accent if ready else BattleSkin.EDGE,11,emphasized)
	var tint := Color.WHITE if ready else Color(.71,.79,.89,.65)
	if action_texture != null:
		draw_texture_rect(action_texture,Hud.fit_texture(action_texture,Rect2(21,25,70,59)),false,tint)
	if cooldown > 0.0:
		BattleSkin.panel(self,Rect2(8,20,29,26),BattleSkin.EDGE,5)
		draw_string(Tokens.label(),Vector2(15,39),str(ceili(cooldown)),HORIZONTAL_ALIGNMENT_LEFT,-1,20,BattleSkin.WHITE)
	var progress := charge if charge>0 else 1-cooldown/maxf(.01,cooldown_peak) if cooldown>0 else 1.0 if ready else 0.0
	draw_rect(TRACK,BattleSkin.EDGE)
	for fill in fill_polygons(progress):
		draw_colored_polygon(fill,accent)
	var caption := title.to_upper()
	var font_size := maxi(18,readable)
	var w := Tokens.label().get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	while w>99 and font_size>14:
		font_size-=1
		w=Tokens.label().get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	draw_string(Tokens.label(),Vector2((112-w)/2,101),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,BattleSkin.WHITE if ready else BattleSkin.MUTED)
	if cost>0:
		var cost_text := "⚡ %d" % cost
		var width := Tokens.label().get_string_size(cost_text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
		draw_string(Tokens.label(),Vector2((112-width)/2,113),cost_text,HORIZONTAL_ALIGNMENT_LEFT,-1,14,BattleSkin.GOLD if enough_energy else BattleSkin.CORAL)
	var glyph := Controls.glyph(action_id)
	if glyph != null:
		draw_texture_rect(glyph,Hud.fit_texture(glyph,Rect2(76,2,31,28)),false)
	else:
		draw_string(Tokens.label(),Vector2(78,24),key_text,HORIZONTAL_ALIGNMENT_LEFT,-1,maxi(17,readable),BattleSkin.WHITE)
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		held_changed.emit(event.pressed)
		accept_event()
	elif event.is_action_pressed("ui_accept") and (event is InputEventJoypadButton or (event is InputEventKey and event.physical_keycode == KEY_ENTER)):
		held_changed.emit(true)
		accept_event()
	elif event.is_action_released("ui_accept") and (event is InputEventJoypadButton or (event is InputEventKey and event.physical_keycode == KEY_ENTER)):
		held_changed.emit(false)
		accept_event()
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == NOTIFICATION_VISIBILITY_CHANGED or what == NOTIFICATION_MOUSE_EXIT:
		held_changed.emit(false)
