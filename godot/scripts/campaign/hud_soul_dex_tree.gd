extends Control
const Dex = preload("res://scripts/campaign/soul_dex.gd")
const Tile = preload("res://scripts/campaign/hud_dex_tile.gd")
signal inspected(id: String)
var player: Dictionary = {}
var reduced_motion := false
var selected := ""
var nodes: Dictionary = {}
var edges: Array = []
var positions: Dictionary = {}

func configure(id: String, saved_player: Dictionary) -> void:
	player = saved_player
	selected = Dex.canonical(id)
	var family := Dex.component(selected)
	edges = family.edges
	var indegree := {}
	var ranks := {}
	var queue: Array = []
	for row in family.entries: indegree[row.id]=0;ranks[row.id]=0
	for edge in edges: indegree[edge.to]+=1
	for row in family.entries:
		if indegree[row.id]==0: queue.append(row.id)
	while not queue.is_empty():
		var source: String = str(queue.pop_front())
		for edge in edges:
			if edge.from!=source: continue
			ranks[edge.to]=maxi(ranks[edge.to],ranks[source]+1)
			indegree[edge.to]-=1
			if indegree[edge.to]==0: queue.append(edge.to)
	var columns := {}
	for row in family.entries:
		var column: int = ranks[row.id]
		if not columns.has(column): columns[column]=[]
		columns[column].append(row)
	var tallest := 1
	var furthest := 0
	for column in columns:
		tallest=maxi(tallest,columns[column].size())
		furthest=maxi(furthest,int(column))
	custom_minimum_size=Vector2(maxi(800,(furthest+1)*186+32),maxi(370,tallest*84+32))
	size=custom_minimum_size
	var observed := Dex.known(player)
	for column in columns:
		var rows: Array = columns[column]
		for i in rows.size():
			var row: Dictionary = rows[i]
			var tile := Tile.new()
			tile.entry=row
			tile.reduced_motion=reduced_motion
			tile.known=observed.has(row.id)
			tile.compact_node=true
			tile.tooltip_text=(row.name if tile.known else "Forma não registrada")
			var requirements: Array[String] = []
			for edge in edges:
				if edge.to==row.id: requirements.append(Dex.requirement(edge))
			if not requirements.is_empty(): tile.tooltip_text+="\n"+"\n".join(requirements)
			add_child(tile)
			tile.position=Vector2(16+int(column)*186,16+(custom_minimum_size.y-32-rows.size()*84)*.5+i*84)
			tile.size=Vector2(164,74)
			nodes[row.id]=tile
			positions[row.id]=tile.position
			var node_id: String = row.id
			tile.pressed.connect(func(): select_node(node_id);inspected.emit(node_id))
			tile.focus_entered.connect(func(): select_node(node_id);inspected.emit(node_id))
	select_node(selected)
	queue_redraw()

func select_node(id: String) -> void:
	selected=id
	for key in nodes:
		nodes[key].selected=key==id
		nodes[key].queue_redraw()

func _draw() -> void:
	for edge in edges:
		if not positions.has(edge.from) or not positions.has(edge.to): continue
		var a: Vector2=positions[edge.from]+Vector2(164,37)
		var b: Vector2=positions[edge.to]+Vector2(0,37)
		var middle := (a.x+b.x)*.5
		var route := PackedVector2Array([a,Vector2(middle,a.y),Vector2(middle,b.y),b])
		var color := Color("43dafa") if edge.implemented else Color("5383b3")
		if edge.implemented: draw_polyline(route,color,3,true)
		else:
			for i in 3: draw_dashed_line(route[i],route[i+1],color,2,6)
		draw_colored_polygon(PackedVector2Array([b-Vector2(9,5),b,b-Vector2(9,-5)]),color)
