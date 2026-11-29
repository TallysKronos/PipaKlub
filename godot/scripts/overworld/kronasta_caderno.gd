extends Control
## Caderno de campo de Kronasta. O progresso acompanha a viagem entre setores.

var missions: Dictionary
var visited: Dictionary
var progress := {}
var entries := ItemList.new()
var detail := Label.new()
var tally := Label.new()
var countries: Dictionary
var visible_ids: Array[String] = []

func build(data: Dictionary,country: Dictionary,seen: Dictionary) -> void:
	missions=data
	countries=country
	visited=seen
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg:=ColorRect.new()
	bg.color=Color("#0d1a29")
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var margin:=MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_KEEP_SIZE,32)
	var stack:=VBoxContainer.new()
	stack.add_theme_constant_override("separation",16)
	margin.add_child(stack)
	var header:=HBoxContainer.new()
	stack.add_child(header)
	var title:=Label.new()
	title.text="Caderno de campo"
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size",38)
	header.add_child(title)
	var close:=Button.new()
	close.text="J  ·  Voltar"
	close.pressed.connect(hide)
	header.add_child(close)
	tally.add_theme_color_override("font_color",Color("#a6ded6"))
	stack.add_child(tally)

	var body:=HBoxContainer.new()
	body.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",24)
	stack.add_child(body)
	entries.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	entries.add_theme_font_size_override("font_size",18)
	var selected_style:=StyleBoxFlat.new()
	selected_style.bg_color=Color("#204460")
	selected_style.border_color=Color("#70c1cc")
	selected_style.border_width_left=3
	entries.add_theme_stylebox_override("selected",selected_style)
	entries.add_theme_stylebox_override("selected_focus",selected_style)
	entries.add_theme_color_override("font_selected_color",Color("#effaff"))
	entries.item_selected.connect(select_entry)
	body.add_child(entries)
	var card:=PanelContainer.new()
	card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	card.size_flags_stretch_ratio=1.35
	body.add_child(card)
	var inner:=MarginContainer.new()
	for side in ["left","right","top","bottom"]:
		inner.add_theme_constant_override("margin_"+side,24)
	card.add_child(inner)
	var scroll:=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	inner.add_child(scroll)
	detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	detail.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	detail.add_theme_constant_override("line_spacing",5)
	detail.add_theme_font_size_override("font_size",21)
	scroll.add_child(detail)
	hide()

func stage(key: String) -> int:
	return progress.get(key,-1)

func accept(key: String) -> bool:
	if stage(key)!=-1:return false
	progress[key]=0
	return true

func record(key: String,index: int) -> bool:
	if index!=stage(key) or index<0 or index>=missions[key].steps.size():return false
	progress[key]=index+1
	return true

func deliver(key: String) -> bool:
	if stage(key)!=missions[key].steps.size():return false
	progress[key]=stage(key)+1
	return true

func complete(key: String) -> bool:
	return stage(key)>missions[key].steps.size()

func region(id: String) -> String:
	return countries[id].name

func giver(key: String) -> String:
	return missions[key].giver if not missions[key].giver.is_empty() else missions[key].get("resident","")

func destination(key: String) -> String:
	var i:=stage(key)
	if i<0 or complete(key): return ""
	var steps: Array=missions[key].steps
	return steps[i][0] if i<steps.size() else key

func objectives(key: String) -> String:
	var steps: Array=missions[key].steps
	var i:=stage(key)
	if i<0:return ""
	if i>=steps.size():return "Volte a "+giver(key)+" em "+region(key)+"."
	return "%s  ·  %s" % [steps[i][2],region(steps[i][0])]

func refresh(selected: String) -> void:
	var done:=0
	var pending:=0
	visible_ids.clear()
	entries.clear()
	for key: String in missions:
		if complete(key):
			done+=1
		elif stage(key)>=0:
			pending+=1
	for group in [0,1,2]:
		for key: String in missions:
			var status:=2 if complete(key) else 0 if stage(key)>=0 else 1
			if status!=group or not visited.has(key):continue
			visible_ids.append(key)
			var index:=entries.add_item(missions[key].title)
			entries.set_item_custom_fg_color(index,[Color("#ffe19c"),Color("#e9f2fb"),Color("#a6ded6")][group])
	tally.text="%d em andamento   ·   %d / %d registros de campo" % [pending,done,missions.size()]
	if visible_ids.is_empty():
		detail.text=""
		return
	var index:=maxi(0,visible_ids.find(selected))
	entries.select(index)
	entries.ensure_current_is_visible()
	entries.grab_focus()
	select_entry(index)

func select_entry(index: int) -> void:
	var key:=visible_ids[index]
	var mission: Dictionary=missions[key]
	var head:=str(mission.title)+"\n"+region(key)+"  ·  "+giver(key)
	if stage(key)<0:
		detail.text=head+"\n\nFale com "+giver(key)+" para aceitar o pedido.\n\n"+str(mission.brief)
	elif complete(key):
		detail.text=head+"\n\nREGISTRO DE CAMPO\n"+str(mission.reward)
	else:
		var lines:=PackedStringArray([head,"",mission.brief,""])
		for i in mission.steps.size():
			var stop: Array=mission.steps[i]
			var prefix: String=["○ ","› ","✓ "][2 if i<stage(key) else 1 if i==stage(key) else 0]
			lines.append(prefix+str(stop[2])+"  ·  "+region(stop[0]))
		if stage(key)==mission.steps.size():lines.append("\n"+objectives(key))
		detail.text="\n".join(lines)
