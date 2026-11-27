extends RefCounted

const INK := Color("041125")
const PANEL := Color("0a2140")
const FACET := Color("123761")
const EDGE := Color("296291")
const CYAN := Color("54deff")
const WHITE := Color("f1f9ff")
const MUTED := Color("a4c9e7")
const GOLD := Color("ffce68")
const CORAL := Color("ff867b")
const MINT := Color("70ebba")

static func corners(rect: Rect2, cut: float = 12.0) -> PackedVector2Array:
	var a := rect.position
	var b := rect.end
	cut = minf(cut, rect.size.y * .4)
	return PackedVector2Array([a+Vector2(cut,0),Vector2(b.x,a.y),b-Vector2(0,cut),b-Vector2(cut,0),Vector2(a.x,b.y),a+Vector2(0,cut)])

static func panel(canvas: CanvasItem, rect: Rect2, accent: Color = CYAN, cut: float = 12.0, emphasized: bool = false) -> void:
	cut = minf(cut,rect.size.y*.4)
	var border := corners(rect,cut)
	var shadow := corners(Rect2(rect.position+Vector2(0,3),rect.size),cut)
	canvas.draw_colored_polygon(shadow,Color(INK,.72))
	canvas.draw_colored_polygon(border,PANEL)
	var a := rect.position
	var b := rect.end
	var facet_top := a.x + rect.size.x*.82
	var facet_bottom := maxf(a.x+2.0,facet_top-minf(rect.size.y*.65,rect.size.x*.36))
	canvas.draw_colored_polygon(PackedVector2Array([a+Vector2(cut,0),Vector2(facet_top,a.y),Vector2(facet_bottom,b.y),Vector2(a.x,b.y),a+Vector2(0,cut)]),Color(FACET,.42))
	border.append(border[0])
	canvas.draw_polyline(border,accent if emphasized else EDGE,2,true)
	var head := a+Vector2(minf(cut,rect.size.y*.4),1)
	canvas.draw_line(head,head+Vector2(rect.size.x*.42,0),accent,2,true)
	canvas.draw_line(b-Vector2(0,minf(cut,rect.size.y*.4)),b-Vector2(minf(cut,rect.size.y*.4),0),Color(accent,.8),2,true)

static func meter(canvas: CanvasItem, rect: Rect2, fraction: float, color: Color, marks: int = 0) -> void:
	canvas.draw_rect(rect.grow(1),INK)
	canvas.draw_rect(rect,Color("19395e"))
	var span := rect.size.x*clampf(fraction,0.0,1.0)
	if span > 0:
		var fill := Rect2(rect.position,Vector2(span,rect.size.y))
		canvas.draw_rect(fill,color.darkened(.25))
		fill.size.y *= .45
		canvas.draw_rect(fill,color)
	for i in range(1,marks):
		var x := rect.position.x+rect.size.x*float(i)/marks
		canvas.draw_line(Vector2(x,rect.position.y),Vector2(x,rect.end.y),Color(INK,.8),1)

static func style(accent: Color = EDGE, fill: Color = PANEL) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = accent
	box.set_border_width_all(1)
	box.border_width_top = 2
	box.corner_radius_top_left = 8
	box.corner_radius_bottom_right = 8
	box.content_margin_left = 13
	box.content_margin_right = 13
	box.content_margin_top = 7
	box.content_margin_bottom = 7
	return box
