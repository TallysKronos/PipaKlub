extends "res://scripts/campaign/hud_carretel_kit.gd"
const Legacy = preload("res://scripts/campaign/hud_inventory.gd")
signal retry_requested
signal mount_requested
signal care_requested
signal module_requested
signal back_requested
var inventory: Dictionary = {}
var care_available := true
var mount_available := false
var reduced_motion := false
var selected_item := ""
var current_filter := "Tudo"
var current_folder := "Todos"
var page_index := 0
var page_size := 10
var load_state := "ready"
var tabs: Array[Button] = []
var folders: Array[Button] = []
var items: Array[Button] = []
var item_art: TextureRect
var item_name: Label
var description: Label
var quantity: Label
var metadata: Label
var pager: Label
var previous: Button
var following: Button
var use_button: Button
var retry_button: Button
var empty_label: Label

func _ready() -> void:
	super()
	header("MOCHILA","O que você leva na sua jornada.",menu_icon("bag",true))
	for i in 4:
		var value: String = ["Tudo","Rabiolas","Missão","Materiais"][i]
		var button := card(value,Rect2(38+i*168,110,169,45),null,true)
		tabs.append(button)
		button.pressed.connect(func(): page_index=0;current_folder="Todos";populate(value))
	for i in 5:
		var value: String = ["Todos","Documentos","Emblemas","Colecionáveis","Diversos"][i]
		var button := card(value,Rect2(38+i*169,174,164,63),menu_icon("folder",true),true)
		folders.append(button)
		button.compact_font_size = 15
		button.folder_style = true
		button.pressed.connect(func(): current_folder=value;page_index=0;populate(current_filter))
	panel(Rect2(32,249,842,381))
	panel(Rect2(894,174,354,456))
	item_art = texture(null,Rect2(957,196,228,139))
	item_name = label("",Rect2(916,344,310,65),25,WHITE,true)
	quantity = label("",Rect2(916,416,310,26),18,CYAN,true)
	description = label("",Rect2(916,456,310,112),17,WHITE)
	description.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	metadata = label("",Rect2(916,583,310,31),17,MUTED)
	use_button = card("Cuidar do parceiro",Rect2(910,574,322,48),menu_icon("heart",true),true)
	use_button.pressed.connect(func():
		if selected_item=="apito-de-elo": mount_requested.emit()
		elif selected_item=="kit-remendo": care_requested.emit()
		elif selected_item=="modulo-registro-almatico": module_requested.emit()
		else: show_description())
	empty_label = label("",Rect2(62,320,770,80),23,MUTED)
	retry_button = card("Tentar novamente",Rect2(265,431,360,49),null,true)
	retry_button.pressed.connect(func(): retry_requested.emit())
	var back := card("Voltar",Rect2(32,654,188,46),menu_icon("back",true),true)
	back.pressed.connect(func(): back_requested.emit())
	var care := card("Cuidar do parceiro",Rect2(230,654,287,46),menu_icon("heart",true),true)
	care.disabled = not care_available
	care.pressed.connect(func(): care_requested.emit())
	var hints := HBoxContainer.new()
	hints.add_theme_constant_override("separation",18)
	canvas.add_child(hints)
	place(hints,Rect2(537,656,420,42))
	Hud.input_hint(hints,"guard","Aba anterior")
	Hud.input_hint(hints,"line","Próxima aba")
	previous = card("‹",Rect2(988,654,58,46),null,true)
	following = card("›",Rect2(1190,654,58,46),null,true)
	pager = label("",Rect2(1055,663,129,29),15,MUTED)
	previous.pressed.connect(func(): page_index-=1;populate(current_filter);focus_item())
	following.pressed.connect(func(): page_index+=1;populate(current_filter);focus_item())
	populate("Tudo")
	focus_item()

func folder(id: String) -> String:
	if id in ["carteira-pipeiro","modulo-registro-almatico"] or id.begins_with("certificado-") or id.begins_with("pista-") or id.begins_with("emprestimo-"): return "Documentos"
	if id in ["porta-emblemas","insignia-morro-do-sol"]: return "Emblemas"
	if id.begins_with("quest-") or Legacy.category(id)=="Missão": return "Colecionáveis"
	return "Diversos"

func populate(filter_value: String) -> void:
	current_filter = filter_value
	for button in tabs:
		button.selected = button.text==current_filter
		button.queue_redraw()
	for button in folders:
		button.selected = button.text==current_folder
		var count := 0
		for id in inventory:
			if inventory[id]>0 and (current_filter=="Tudo" or Legacy.category(id)==current_filter) and (button.text=="Todos" or folder(id)==button.text): count+=1
		button.subtitle = "%d %s" % [count,"item" if count==1 else "itens"]
		button.queue_redraw()
	for button in items:
		canvas.remove_child(button)
		button.queue_free()
	items.clear()
	var keys: Array[String] = []
	for raw in inventory:
		var id := str(raw)
		if inventory[id]>0 and (current_filter=="Tudo" or Legacy.category(id)==current_filter) and (current_folder=="Todos" or folder(id)==current_folder): keys.append(id)
	keys.sort()
	var pages := maxi(1,ceili(keys.size()/float(page_size)))
	page_index = clampi(page_index,0,pages-1)
	previous.disabled = page_index==0 or load_state!="ready"
	following.disabled = page_index>=pages-1 or load_state!="ready"
	pager.text = "%d/%d · %d itens" % [page_index+1,pages,keys.size()]
	retry_button.visible = load_state=="error"
	empty_label.text = "Carregando itens…" if load_state=="loading" else "Não foi possível ler a mochila." if load_state=="error" else "Nenhum item nesta categoria."
	empty_label.visible = load_state!="ready" or keys.is_empty()
	var visible_ids: Array[String] = []
	for i in 10:
		var index := page_index*page_size+i
		var value := keys[index] if index<keys.size() and load_state=="ready" else ""
		var button := card("Módulo almático" if value=="modulo-registro-almatico" else str(Legacy.NAMES.get(value,value.replace("-"," ").capitalize())),Rect2(43+(i%5)*165,260+(i/5)*180,156,171),Hud.item_art(value) if not value.is_empty() else null)
		if value=="modulo-registro-almatico":button.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		button.disabled = value.is_empty()
		button.item = true
		button.managed_selection = true
		items.append(button)
		if value.is_empty(): continue
		visible_ids.append(value)
		button.detail = "×%d" % inventory[value]
		button.badge = "NOVO" if not Legacy.seen.has(value) else ""
		button.set_meta("item_id",value)
		button.pressed.connect(func(): select_item(value))
		button.focus_entered.connect(func(): select_item(value))
		button.mouse_entered.connect(func(): select_item(value))
	if selected_item not in visible_ids: selected_item = visible_ids[0] if not visible_ids.is_empty() else ""
	select_item(selected_item)

func select_item(id: String) -> void:
	selected_item = id
	for button in items:
		button.selected = not id.is_empty() and button.get_meta("item_id","")==id
		if button.selected: button.badge=""
		button.queue_redraw()
	if not id.is_empty(): Legacy.seen[id]=true
	item_art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if id=="modulo-registro-almatico" else CanvasItem.TEXTURE_FILTER_PARENT_NODE
	item_art.texture = Hud.item_art(id) if not id.is_empty() else null
	item_name.text = Legacy.NAMES.get(id,id.replace("-"," ").capitalize()) if not id.is_empty() else "Sua mochila"
	item_name.tooltip_text = item_name.text
	quantity.text = "%s · %d na mochila" % [Legacy.category(id).to_upper(),inventory.get(id,0)] if not id.is_empty() else ""
	description.text = Legacy.detail_copy(id) if not id.is_empty() else "Explore Kronasta para encontrar materiais, pistas e rabiolas."
	description.tooltip_text = description.text
	metadata.text = "Categoria · "+folder(id) if not id.is_empty() else ""
	use_button.visible = not id.is_empty()
	metadata.visible = not use_button.visible
	use_button.text = "Examinar registros" if id=="modulo-registro-almatico" else "Chamar montaria" if id=="apito-de-elo" else "Cuidar do parceiro" if id=="kit-remendo" else "Descrição completa"
	use_button.art = menu_icon("heart" if id=="kit-remendo" else "info",true)
	use_button.disabled = not mount_available if id=="apito-de-elo" else not care_available if id=="kit-remendo" else false

func show_description() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = item_name.text
	dialog.dialog_text = description.text
	dialog.dialog_autowrap = true
	dialog.ok_button_text = "Voltar"
	add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(620,330))

func focus_item() -> void:
	for button in items:
		if not button.disabled: Hud.focus_later(button);return
	Hud.focus_later(tabs[0])

func set_load_state(value: String) -> void:
	load_state = value if value in ["ready","loading","error"] else "error"
	populate(current_filter)
	if retry_button.visible: Hud.focus_later(retry_button)

func _unhandled_input(event: InputEvent) -> void:
	var direction := 0
	if event.is_action_pressed("campaign_guard"): direction=-1
	if event.is_action_pressed("campaign_line"): direction=1
	if event is InputEventJoypadButton and event.pressed:
		if event.button_index==JOY_BUTTON_LEFT_SHOULDER: direction=-1
		if event.button_index==JOY_BUTTON_RIGHT_SHOULDER: direction=1
	if direction != 0:
		var index := posmod(["Tudo","Rabiolas","Missão","Materiais"].find(current_filter)+direction,4)
		current_folder="Todos"
		page_index=0
		populate(tabs[index].text)
		tabs[index].grab_focus()
		get_viewport().set_input_as_handled()
