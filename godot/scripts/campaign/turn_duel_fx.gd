extends Control
const ELEMENTS := ["Fogo","Água","Vento","Elétrico","Terra","Gelo","Natureza","Sombra","Luz"]
var elapsed := 0.0
var element := "Vento"
var effect := ""
var signature := false
var sheet: Texture2D
var row := 0
var rows := 4
var spore_origin := Vector2.ZERO

func _ready() -> void:
	mouse_filter=MOUSE_FILTER_IGNORE
	if effect in ["spores","melt","fall","burn_flower"]: return
	var index := ELEMENTS.find(element)
	if index<0: index=2
	rows=4 if index<4 else 5
	row=index if index<4 else index-4
	sheet=load("res://assets/ui/turn-duel/fx/elements-%s.png" % ("a" if index<4 else "b"))

func _process(delta: float) -> void:
	elapsed+=delta
	queue_redraw()
	if elapsed>=.85: queue_free()

func _draw() -> void:
	if effect=="spores":
		draw_spores()
		return
	if effect in ["melt","fall","burn_flower"]:
		draw_field_particles()
		return
	if sheet==null: return
	var frame := mini(5,int(elapsed/.14))
	var cell := Vector2(sheet.get_width()/6.0,sheet.get_height()/float(rows))
	var size_px := 310.0 if signature else 225.0
	var alpha := clampf((.85-elapsed)/.2,0,1)
	draw_texture_rect_region(sheet,Rect2(Vector2.ONE*(-size_px*.5),Vector2.ONE*size_px),Rect2(Vector2(frame,row)*cell,cell),Color(1,1,1,alpha))
	var color := Color("69ffd1") if effect in ["restore","regen","heal","cleanse"] else Color("8de8ff")
	if effect in ["restore","regen","heal","cleanse"]:
		for i in 5:
			var center := Vector2((i-2)*28,-elapsed*100+20*sin(i))
			draw_line(center-Vector2(6,0),center+Vector2(6,0),Color(color,alpha),3)
			draw_line(center-Vector2(0,6),center+Vector2(0,6),Color(color,alpha),3)
	if effect in ["shield","ally_shield","counter"]:
		var points := PackedVector2Array([Vector2(-65,-75),Vector2(65,-75),Vector2(58,25),Vector2(0,80),Vector2(-58,25),Vector2(-65,-75)])
		draw_polyline(points,Color(color,alpha),4,true)


func draw_field_particles() -> void:
	for i in 16:
		var t := clampf((elapsed-(i%4)*.055)/.61,0,1)
		if t<=0 or t>=1: continue
		var reach := sin(i*2.4)
		var point: Vector2
		var color: Color
		var shape: Vector2
		match effect:
			"melt":
				point=Vector2(reach*13,64*t*t)
				shape=Vector2(3,4+6*t)
				color=Color("b8efff")
			"fall":
				point=Vector2(reach*68*t,-sin(PI*t)*(24+i%5*5)+20*t*t)
				shape=Vector2(4+i%4,5)
				color=Color("80ddff") if i%2 else Color.WHITE
			_:
				point=Vector2(reach*(7+18*t),-39*t-i%7)
				shape=Vector2.ONE*(3+i%4)
				color=Color("ffac51") if t<.4 else Color("897f88")
		color.a=minf(1,(1-t)*4)
		draw_rect(Rect2(point.round(),shape),color)

func draw_spores() -> void:
	for i in 28:
		var t := clampf((elapsed-float(i%5)*.026)/.66,0,1)
		if t<=0 or t>=1: continue
		var angle := i*2.4
		var spread := Vector2(cos(angle)*42,sin(angle)*37)
		var point := spore_origin.lerp(spread,t) + Vector2(0,-sin(t*PI)*(20+i%13))
		var radius := 2+i%4
		var color := Color("efabde") if i%3 else Color("c976b6")
		color.a = minf(1,(1-t)*5)
		draw_rect(Rect2(point.round(),Vector2.ONE*radius),color)
