extends Node2D
## Abertura almática, no mesmo plano de profundidade que o pé do personagem.
var age := 0.
var frame := -1

func _process(delta: float) -> void:
	age+=delta
	var next:=floori(age*10)
	if next!=frame:
		frame=next
		queue_redraw()

func _draw() -> void:
	var floor_ring:=PackedVector2Array([Vector2(-22,-1),Vector2(0,-9),Vector2(22,-1),Vector2(0,7),Vector2(-22,-1)])
	draw_colored_polygon(floor_ring,Color("#163049"))
	draw_polyline(floor_ring,Color("#458898"),2.)
	var diamond:=PackedVector2Array([Vector2(0,-57),Vector2(15,-32),Vector2(0,-7),Vector2(-15,-32),Vector2(0,-57)])
	draw_colored_polygon(diamond,Color("#15445eea"))
	draw_polyline(diamond,Color("#47bdbc"),4.)
	draw_polyline(diamond,Color("#c0ffe2"),1.)
	for i in 6:
		var k:=posmod(frame+i*6,30)
		var x:=float(posmod(i*17,25)-12)
		if absf(x)<13.-absf(k-15)*.68:
			draw_rect(Rect2(x,-45+k,2,2),Color("#81eccf") if i%2==0 else Color("#43aaba"))
	draw_line(Vector2(-5,-32),Vector2(5,-32),Color("#d7ffe5"),1.)
	draw_line(Vector2(0,-38),Vector2(0,-26),Color("#d7ffe5"),1.)
