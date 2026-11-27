extends Node2D
## Native TV face: all channel pixels are clipped to the painted bezel.
const SHEET=preload("res://assets/campaign/tv-canais-v1/canais.png")
var quad:=PackedVector2Array([Vector2(18,8),Vector2(62,26),Vector2(62,56),Vector2(18,38)])
var frame:=0
var powered:=true
func _ready()->void:
 texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
func _draw()->void:
 if not powered:
  draw_colored_polygon(quad,Color("101d35"))
  draw_rect(Rect2(36,34,4,2),Color("42d8dc"))
  return
 var x:=float(frame*96)/SHEET.get_width()
 var right:=float((frame+1)*96)/SHEET.get_width()
 draw_polygon(quad,PackedColorArray([Color.WHITE]),PackedVector2Array([Vector2(x,0),Vector2(right,0),Vector2(right,1),Vector2(x,1)]),SHEET)
