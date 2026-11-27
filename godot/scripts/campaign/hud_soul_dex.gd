extends "res://scripts/campaign/hud_carretel_kit.gd"
const Dex = preload("res://scripts/campaign/soul_dex.gd")
const Classification = preload("res://scripts/campaign/turn_duel.gd")
const Tile = preload("res://scripts/campaign/hud_dex_tile.gd")
const ChartTree = preload("res://scripts/campaign/hud_soul_dex_tree.gd")
const Preview = preload("res://scripts/campaign/hud_dex_preview.gd")
signal closed
signal favorite_requested(id: String)
var player: Dictionary = {}
var selected_id := "rabbito"
var page_index := 0
var tree_mode := false
var reduced_motion := false
var tiles: Array[Button] = []
var rows: Array = []
var search := LineEdit.new()
var scope := OptionButton.new()
var stages := OptionButton.new()
var origins := OptionButton.new()
var types := OptionButton.new()
var families := OptionButton.new()
var sorting := OptionButton.new()
var animations := OptionButton.new()
var count_label: Label
var number_label: Label
var name_label: Label
var stage_label: Label
var family_label: Label
var subtitle_label: Label
var description: Label
var description_scroll: ScrollContainer
var metadata: Label
var pager: Label
var empty: Label
var preview: Control
var previous: Button
var following: Button
var tree_button: Button
var favorite: Button
var habitat_button: Button
var tree_scroll := ScrollContainer.new()
var tree_graph: Control
var tree_heading: Label
var tree_legend: Label
var illustration_panel: Control
var chart_panel: Control

func _ready() -> void:
	super()
	texture(menu_icon("emblems"),Rect2(32,20,72,72))
	label("SOULMONSTER DEX",Rect2(116,20,710,53),43,WHITE,true)
	label("Registros e caminhos dos seus Soulmonsters.",Rect2(118,76,730,28),19,MUTED)
	count_label=label("",Rect2(875,24,164,38),29,CYAN,true)
	label("registrados",Rect2(883,65,175,28),18,MUTED)
	configure_option(sorting,["Numeração","Nome","Tipo","Espécie"],Rect2(1048,26,200,51))
	sorting.item_selected.connect(func(_index): page_index=0;populate())
	search.placeholder_text="Buscar por nome ou número…"
	search.add_theme_font_override("font",Hud.font())
	search.add_theme_font_size_override("font_size",19)
	search.set_meta("recorte_decorated",true)
	search.clear_button_enabled=true
	for state in ["normal","focus","read_only"]: search.add_theme_stylebox_override(state,field_style(state=="focus"))
	search.add_theme_color_override("font_color",WHITE)
	search.add_theme_color_override("font_placeholder_color",MUTED)
	canvas.add_child(search)
	place(search,Rect2(32,114,420,44))
	search.text_changed.connect(func(_value): page_index=0;populate())
	configure_option(scope,["Todos","Registrados","Favoritos"],Rect2(32,173,132,39))
	configure_option(stages,["Estágios","Bebê","Criança","Jovem","Adulto"],Rect2(172,173,132,39))
	configure_option(origins,["Origem","Inicial","Evento","História","Companheiro"],Rect2(312,173,140,39))
	stages.tooltip_text="Filtrar por estágio"
	var type_names := Classification.TYPE.keys()
	type_names.sort()
	var family_names: Array = []
	for row in Dex.data().entries:
		var family := species_group(row)
		if not family in family_names:
			family_names.append(family)
	family_names.sort_custom(func(a, b): return str(a).nocasecmp_to(str(b)) < 0)
	configure_option(types,["Tipo"]+type_names,Rect2(32,218,150,36))
	configure_option(families,["Espécie"]+family_names,Rect2(190,218,262,36))
	types.tooltip_text="Filtrar por tipo elemental"
	families.tooltip_text="Filtrar pela família de espécie do catálogo"
	for option in [scope,stages,origins,types,families]: option.item_selected.connect(func(_index): page_index=0;populate())
	illustration_panel=panel(Rect2(468,112,378,518))
	chart_panel=panel(Rect2(32,112,814,518))
	chart_panel.hide()
	preview=Preview.new()
	preview.reduced_motion=reduced_motion
	canvas.add_child(preview)
	place(preview,Rect2(484,146,346,391))
	configure_option(animations,["Ilustração","Idle","Caminhada"],Rect2(493,558,328,43))
	animations.item_selected.connect(func(index): preview.set_animation(["Arte","Idle","Walk"][index]))
	panel(Rect2(862,112,386,518))
	number_label=label("",Rect2(882,128,342,25),20,CYAN,true)
	name_label=label("",Rect2(882,165,342,43),30,WHITE,true)
	stage_label=label("",Rect2(882,219,342,27),19,CYAN,true)
	family_label=label("",Rect2(882,260,342,49),20,MUTED)
	subtitle_label=label("",Rect2(882,321,342,42),20,WHITE,true)
	var text_scroll := ScrollContainer.new()
	description_scroll=text_scroll
	style_scroll(text_scroll)
	text_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	canvas.add_child(text_scroll)
	place(text_scroll,Rect2(882,378,342,143))
	description=Label.new()
	description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	description.size_flags_horizontal=SIZE_EXPAND_FILL
	description.add_theme_font_override("font",Hud.font())
	description.add_theme_font_size_override("font_size",18)
	description.add_theme_color_override("font_color",WHITE)
	text_scroll.add_child(description)
	metadata=label("",Rect2(882,545,342,64),17,MUTED)
	previous=card("‹",Rect2(32,614,57,31),null,true)
	following=card("›",Rect2(395,614,57,31),null,true)
	pager=label("",Rect2(100,616,286,28),16,MUTED)
	pager.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	previous.pressed.connect(func(): page_index-=1;populate();focus_first())
	following.pressed.connect(func(): page_index+=1;populate();focus_first())
	empty=label("Nenhum registro neste filtro.",Rect2(54,305,375,70),23,MUTED)
	var back := card("Voltar",Rect2(32,660,187,42),menu_icon("back"),true)
	back.pressed.connect(go_back)
	tree_button=card("Árvore de evolução",Rect2(230,660,325,42),menu_icon("evolve"),true)
	tree_button.pressed.connect(func(): show_tree(not tree_mode))
	var habitat := card("Habitat",Rect2(568,660,224,42),menu_icon("map"),true)
	habitat_button=habitat
	habitat.pressed.connect(show_habitat)
	favorite=card("Favorito",Rect2(805,660,443,42),menu_icon("heart"),true)
	favorite.pressed.connect(func(): favorite_requested.emit(selected_id))
	tree_heading=label("Árvore de evolução",Rect2(50,128,760,42),29,WHITE,true)
	tree_legend=label("Linha ciano: campanha · Tracejado: chart documentado\nNavegue pelo quadro para ver os ramos mais extensos.",Rect2(50,581,770,45),16,MUTED)
	place(tree_legend,Rect2(50,575,770,52))
	tree_legend.max_lines_visible=2
	tree_scroll.follow_focus=true
	style_scroll(tree_scroll)
	canvas.add_child(tree_scroll)
	place(tree_scroll,Rect2(36,180,804,391))
	canvas.move_child(preview,canvas.get_child_count()-1)
	populate()
	select_entry(selected_id)
	show_tree(false)
	focus_first()

func configure_option(option: OptionButton, values: Array, rect: Rect2) -> void:
	for value in values: option.add_item(value)
	option.add_theme_font_override("font",Hud.font(true))
	option.add_theme_font_size_override("font_size",17)
	option.set_meta("recorte_decorated",true)
	option.fit_to_longest_item=false
	option.clip_text=true
	option.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	for state in ["normal","hover","pressed","focus","disabled"]: option.add_theme_stylebox_override(state,field_style(state in ["focus","hover"]))
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]: option.add_theme_color_override(state,WHITE)
	option.get_popup().add_theme_stylebox_override("panel",field_style(false))
	option.get_popup().add_theme_stylebox_override("hover",field_style(true))
	option.get_popup().add_theme_color_override("font_color",WHITE)
	option.get_popup().add_theme_color_override("font_hover_color",WHITE)
	canvas.add_child(option)
	place(option,rect)

func field_style(focused: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color=Color("103d69") if focused else BLUE
	style.border_color=CYAN if focused else EDGE
	style.set_border_width_all(2)
	style.content_margin_left=13
	style.content_margin_right=13
	style.content_margin_top=5
	style.content_margin_bottom=5
	return style

func style_scroll(container: ScrollContainer) -> void:
	for bar in [container.get_h_scroll_bar(),container.get_v_scroll_bar()]:
		for role in ["scroll","grabber","grabber_highlight","grabber_pressed"]:
			var box := StyleBoxFlat.new()
			box.bg_color=DEEP if role=="scroll" else CYAN if role in ["grabber_highlight","grabber_pressed"] else EDGE
			bar.add_theme_stylebox_override(role,box)
	container.get_v_scroll_bar().custom_minimum_size.x=8
	container.get_h_scroll_bar().custom_minimum_size.y=8

func species_group(row: Dictionary) -> String:
	return row.name if str(row.family).is_empty() else row.family

func elemental_type(id: String) -> String:
	return Classification.species.get(id,{}).get("typing","")

func populate() -> void:
	for tile in tiles:
		canvas.remove_child(tile)
		tile.queue_free()
	tiles.clear()
	rows=Dex.filtered(player,search.text,"Todos" if stages.selected==0 else stages.get_item_text(stages.selected),scope.get_item_text(scope.selected),sorting.selected==1)
	if origins.selected>0:
		rows=rows.filter(func(row): return row.origin==origins.get_item_text(origins.selected))
	if types.selected>0:
		rows=rows.filter(func(row): return elemental_type(row.id)==types.get_item_text(types.selected))
	if families.selected>0:
		rows=rows.filter(func(row): return species_group(row)==families.get_item_text(families.selected))
	if sorting.selected>=2:
		rows.sort_custom(func(a,b):
			var group_a: String = elemental_type(a.id) if sorting.selected==2 else species_group(a)
			var group_b: String = elemental_type(b.id) if sorting.selected==2 else species_group(b)
			var order := group_a.nocasecmp_to(group_b)
			return a.number<b.number if order==0 else order<0)
	var pages := maxi(1,ceili(rows.size()/12.0))
	page_index=clampi(page_index,0,pages-1)
	previous.disabled=page_index==0
	following.disabled=page_index>=pages-1
	pager.text="%d / %d · %d registros" % [page_index+1,pages,rows.size()]
	var observed := Dex.known(player)
	var total := 0
	for row in Dex.data().entries:
		if observed.has(row.id): total+=1
	count_label.text="%d / %d" % [total,Dex.data().entries.size()]
	for i in mini(12,rows.size()-page_index*12):
		var row: Dictionary=rows[page_index*12+i]
		var tile := Tile.new()
		tile.entry=row
		tile.art=Dex.art(row.id)
		tile.known=observed.has(row.id)
		tile.favorite=row.id in player.get("dexFavorites",[])
		tile.tooltip_text=row.name if tile.known else "#%03d · Não registrado" % int(row.number)
		canvas.add_child(tile)
		place(tile,Rect2(32+(i%4)*107,263+(i/4)*116,99,110))
		var id: String=row.id
		tile.pressed.connect(func(): select_entry(id);show_tree(true))
		tile.focus_entered.connect(func(): select_entry(id))
		tile.mouse_entered.connect(func(): select_entry(id))
		tiles.append(tile)
	empty.visible=rows.is_empty() and not tree_mode
	if not tree_mode and not rows.is_empty() and not rows.any(func(row): return row.id==selected_id): selected_id=rows[0].id
	if Dex.entry(selected_id).is_empty(): selected_id=rows[0].id if not rows.is_empty() else Dex.data().entries[0].id
	select_entry(selected_id)
	for tile in tiles: tile.visible=not tree_mode
	if rows.is_empty() and not tree_mode:
		preview.hide();animations.hide()
		number_label.text="Sem resultados"
		name_label.text=""
		stage_label.text=""
		family_label.text=""
		subtitle_label.text=""
		description.text="Ajuste a busca ou os filtros para consultar outro registro."
		metadata.text=""
		favorite.disabled=true
	tree_button.disabled=rows.is_empty() and not tree_mode

func select_entry(id: String) -> void:
	var row := Dex.entry(id)
	if row.is_empty(): return
	selected_id=row.id
	var observed := Dex.known(player).has(selected_id)
	for tile in tiles:
		tile.selected=tile.entry.id==selected_id
		tile.queue_redraw()
	if is_instance_valid(tree_graph): tree_graph.select_node(selected_id)
	number_label.text="#%03d · %s" % [row.number,"Registrado" if observed else "Não registrado"]
	name_label.text=row.name if observed else "???"
	name_label.tooltip_text=name_label.text
	stage_label.text=row.stage if observed and not str(row.stage).is_empty() else "Estágio a catalogar"
	family_label.text=species_group(row) if observed else "Família a catalogar"
	subtitle_label.text=str(row.title) if observed else "Uma nova descoberta espera por você."
	description.text=(row.story if not str(row.story).is_empty() else "Este registro ainda não possui uma descrição de campo.") if observed else "Encontre este Soulmonster durante sua jornada para registrar sua identidade."
	var classification: Dictionary = Classification.species.get(row.id,{})
	metadata.text="Tipo • %s\nDescendência • %s" % [classification.typing,classification.lineage] if observed and not classification.is_empty() else ""
	if tree_mode:
		var hints: Array[String] = []
		for edge in Dex.data().edges:
			if edge.to==selected_id and edge.implemented: hints.append(Dex.requirement(edge))
		metadata.text="\n".join(hints) if not hints.is_empty() else "Consulte as conexões do chart."
	favorite.disabled=not observed
	favorite.text="Remover favorito" if selected_id in player.get("dexFavorites",[]) else "Marcar como favorito"
	preview.configure(selected_id,observed)
	animations.select(0)
	animations.set_item_disabled(1,preview.metadata.is_empty())
	animations.set_item_disabled(2,preview.metadata.is_empty())

func show_tree(value: bool) -> void:
	tree_mode=value
	illustration_panel.visible=not value
	chart_panel.visible=value
	for control in [search,scope,stages,origins,types,families,previous,following,pager,empty,preview,animations]: control.visible=not value
	for tile in tiles: tile.visible=not value
	tree_heading.visible=value
	tree_legend.visible=value
	tree_scroll.visible=value
	tree_button.text="Voltar à Dex" if value else "Árvore de evolução"
	habitat_button.text="Condições" if value else "Habitat"
	if is_instance_valid(tree_graph):
		tree_scroll.remove_child(tree_graph)
		tree_graph.queue_free()
		tree_graph=null
	if value:
		tree_graph=ChartTree.new()
		tree_scroll.add_child(tree_graph)
		tree_graph.configure(selected_id,player)
		tree_graph.inspected.connect(select_entry)
		tree_scroll.scroll_horizontal=0
		tree_scroll.scroll_vertical=0
		if tree_graph.nodes.has(selected_id): Hud.focus_later(tree_graph.nodes[selected_id])
		place(preview,Rect2(884,289,340,210))
		preview.visible=true
		subtitle_label.hide()
		place(family_label,Rect2(882,254,342,31))
		place(description_scroll,Rect2(882,515,342,80))
		place(metadata,Rect2(882,598,342,27))
		place(tree_scroll,Rect2(36,180,804,391))
	else:
		place(preview,Rect2(484,146,346,391))
		subtitle_label.show()
		place(family_label,Rect2(882,260,342,49))
		place(description_scroll,Rect2(882,378,342,143))
		place(metadata,Rect2(882,545,342,64))
		empty.visible=rows.is_empty()
		var index: int=rows.find(Dex.entry(selected_id))
		if index<0 or int(index/12)!=page_index:
			page_index=maxi(0,int(index/12))
			populate()
		focus_first()
	if value or not rows.is_empty(): select_entry(selected_id)

func focus_first() -> void:
	for tile in tiles:
		if tile.entry.id==selected_id: Hud.focus_later(tile);return
	if not tiles.is_empty(): Hud.focus_later(tiles[0])
	else: Hud.focus_later(search)

func go_back() -> void:
	if tree_mode: show_tree(false)
	else: closed.emit()

func show_habitat() -> void:
	var row := Dex.entry(selected_id)
	var dialog := AcceptDialog.new()
	dialog.title="Habitat"
	dialog.dialog_text=str(row.habitat) if Dex.known(player).has(selected_id) and not str(row.habitat).is_empty() else "Habitat ainda não catalogado."
	if tree_mode:
		dialog.title="Condições de evolução"
		var details: Array[String] = []
		for edge in Dex.data().edges:
			if edge.to==selected_id:
				var source: Dictionary=Dex.entry(edge.from)
				var name_value: String=source.name if Dex.known(player).has(edge.from) else "Forma não registrada"
				details.append(name_value+" → "+(str(row.name) if Dex.known(player).has(selected_id) else "???")+"\n"+Dex.requirement(edge))
		dialog.dialog_text="\n\n".join(details) if not details.is_empty() else "Não há uma condição de evolução cadastrada para esta forma."
	dialog.dialog_autowrap=true
	add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(620,330))

func refresh_player(value: Dictionary) -> void:
	player=value
	populate()
	if tree_mode and is_instance_valid(tree_graph):
		for id in tree_graph.nodes:
			tree_graph.nodes[id].favorite=id in player.get("dexFavorites",[])
			tree_graph.nodes[id].queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		go_back()
