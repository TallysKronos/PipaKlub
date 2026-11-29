extends "res://scripts/campaign/hud_carretel_kit.gd"
const Follow = preload("res://scripts/campaign/companion_follow.gd")
const Levels = preload("res://scripts/campaign/partner_levels.gd")
const Evo = preload("res://scripts/campaign/evolution.gd")
const Mount = preload("res://scripts/campaign/mount_quest.gd")
signal chosen(action: String, id: String)
var player: Dictionary = {}
var content: Dictionary = {}
var care_available := false
var selected_id := ""
var page_index := 0
var load_state := "ready"
var cards: Array[Button] = []
var title_label: Label
var detail_art: TextureRect
var line_label: Label
var structure_label: Label
var xp_label: Label
var equipped_label: Label
var line_bar: ProgressBar
var structure_bar: ProgressBar
var xp_bar: ProgressBar
var evolve_button: Button
var care_button: Button
var equip_button: Button
var pager: Label
var previous: Button
var following: Button
var pending_button: Button

func _ready() -> void:
	super()
	header("EQUIPE","Organize seus parceiros e escolha quem acompanha Kael.",menu_icon("team",true))
	panel(Rect2(32,112,842,252),"COMPANHEIROS")
	panel(Rect2(32,378,842,252),"OUTROS PARCEIROS")
	panel(Rect2(894,112,354,518))
	title_label = label("",Rect2(916,129,310,37),25,WHITE,true)
	detail_art = texture(null,Rect2(914,176,132,145))
	line_label = label("",Rect2(1056,183,166,25),17)
	structure_label = label("",Rect2(1056,247,166,25),17)
	line_bar = progress(Rect2(1056,215,166,11),Color("53dca5"))
	structure_bar = progress(Rect2(1056,279,166,11),Color("ffcf60"))
	xp_label = label("",Rect2(916,334,310,26),16,MUTED)
	xp_bar = progress(Rect2(916,365,310,9),CYAN)
	evolve_button = card("Evoluir",Rect2(910,391,322,49),menu_icon("evolve",true),true)
	evolve_button.name = "Evolve"
	care_button = card("Cuidar",Rect2(910,446,322,49),menu_icon("heart",true),true)
	equip_button = card("Escolher parceiro",Rect2(910,501,322,49),menu_icon("team",true),true)
	equipped_label = label("",Rect2(916,566,308,47),17,CYAN,true)
	for pair in [[evolve_button,"evolve"],[care_button,"care"],[equip_button,"equip"]]:
		var action: String = pair[1]
		pair[0].pressed.connect(func(): chosen.emit(action,selected_id))
	var back := card("Voltar",Rect2(32,654,188,46),menu_icon("back",true),true)
	back.pressed.connect(func(): chosen.emit("back",""))
	var bank := card("Banco e depósito",Rect2(230,654,275,46),menu_icon("bag",true),true)
	bank.pressed.connect(func(): chosen.emit("bank",""))
	pending_button = card("Recompensas",Rect2(515,654,230,46),null,true)
	pending_button.visible = not player.get("pendingPartners",[]).is_empty()
	pending_button.pressed.connect(func(): chosen.emit("rewards",""))
	var dex := card("Soulmonster Dex",Rect2(755,654,248,46),menu_icon("emblems"),true)
	dex.pressed.connect(func(): chosen.emit("dex",selected_id))
	previous = card("‹",Rect2(1018,654,64,46),null,true)
	following = card("›",Rect2(1184,654,64,46),null,true)
	pager = label("",Rect2(1090,664,86,30),17,MUTED)
	previous.pressed.connect(func(): page_index -= 1; populate())
	following.pressed.connect(func(): page_index += 1; populate())
	populate()

func progress(rect: Rect2, color: Color) -> ProgressBar:
	var node := ProgressBar.new()
	node.show_percentage = false
	var background := StyleBoxFlat.new()
	background.bg_color = Color("031124")
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	node.add_theme_stylebox_override("background",background)
	node.add_theme_stylebox_override("fill",fill)
	canvas.add_child(node)
	place(node,rect)
	return node

func art(id: String) -> Texture2D:
	var key := Follow.combat_art_id(id)
	if content.get("combat",{}).has(key):
		return preload("res://scripts/campaign/battle_ink.gd").portrait(load("res://assets/campaign/"+content.combat[key].image),key)
	return Follow.overworld_portrait(id)

func partner_name(partner: Dictionary) -> String:
	if not str(partner.get("personalName","")).is_empty(): return str(partner.personalName)
	return Evo.display_name(partner.modelId,str(partner.modelId).trim_suffix("-draft").replace("-"," ").capitalize())

func populate() -> void:
	for button in cards:
		canvas.remove_child(button)
		button.queue_free()
	cards.clear()
	var partners: Array = player.get("partners",[])
	if load_state != "ready":
		label("Carregando equipe…" if load_state=="loading" else "Não foi possível exibir a equipe.",Rect2(70,220,740,70),24,MUTED)
		var retry := card("Tentar novamente",Rect2(220,300,430,48),null,true)
		retry.name = "RetryTeam"
		retry.visible = load_state=="error"
		retry.pressed.connect(func(): chosen.emit("retry",""))
		for button in [evolve_button,care_button,equip_button]: button.disabled = true
		Hud.focus_later(retry if retry.visible else previous)
		return
	var pages := maxi(1,ceili(partners.size()/8.0))
	page_index = clampi(page_index,0,pages-1)
	previous.disabled = page_index == 0
	following.disabled = page_index >= pages-1
	pager.text = "%d / %d" % [page_index+1,pages]
	for slot in 8:
		var index := page_index*8+slot
		var rect := Rect2(43+(slot%5)*164,151 if slot < 5 else 417,154,205)
		if slot >= 5: rect.position.x = 43+(slot-5)*164
		if index >= partners.size():
			var empty := card("",rect)
			empty.disabled = true
			cards.append(empty)
			continue
		var partner: Dictionary = partners[index]
		var button := card(partner_name(partner),rect,art(partner.modelId))
		button.creature = true
		button.managed_selection = true
		button.number = str(index+1)
		button.subtitle = "Nv. %d" % Levels.level_for_xp(partner.get("xp",0))
		button.line = float(partner.get("condition",{}).get("line",100))
		button.structure = float(partner.get("condition",{}).get("structure",100))
		button.equipped = partner.id == player.get("equippedPartnerId","")
		button.mount = Mount.capable(partner)
		button.set_meta("partner_id",partner.id)
		var id: String = partner.id
		button.pressed.connect(func(): select_partner(id))
		button.focus_entered.connect(func(): select_partner(id))
		button.mouse_entered.connect(func(): select_partner(id))
		cards.append(button)
	if partners.is_empty():
		label("Seu primeiro elo começa com o professor.",Rect2(62,240,760,70),23,MUTED)
		for button in [evolve_button,care_button,equip_button]: button.disabled = true
		return
	var first: String = partners[page_index*8].id
	if selected_id.is_empty() or not _on_page(selected_id): selected_id = first
	select_partner(selected_id)
	for button in cards:
		if button.get_meta("partner_id","") == selected_id: Hud.focus_later(button); break

func _on_page(id: String) -> bool:
	for button in cards:
		if button.get_meta("partner_id","") == id: return true
	return false

func select_partner(id: String) -> void:
	selected_id = id
	var selected: Dictionary = {}
	var equipped: Dictionary = {}
	for partner in player.get("partners",[]):
		if partner.id == id: selected = partner
		if partner.id == player.get("equippedPartnerId",""): equipped = partner
	if selected.is_empty(): return
	for button in cards:
		button.selected = button.get_meta("partner_id","") == id
		button.queue_redraw()
	var level := Levels.level_for_xp(selected.get("xp",0))
	title_label.text = "%s · Nv. %d" % [partner_name(selected),level]
	title_label.tooltip_text = title_label.text
	title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	detail_art.texture = art(selected.modelId)
	line_bar.value = selected.get("condition",{}).get("line",100)
	structure_bar.value = selected.get("condition",{}).get("structure",100)
	line_label.text = "Linha · %d%%" % line_bar.value
	structure_label.text = "Armação · %d%%" % structure_bar.value
	var previous_xp := Levels.xp_for_level(level)
	var next_xp := Levels.xp_for_level(level+1) if level < Levels.MAX_LEVEL else previous_xp+1
	xp_bar.max_value = next_xp-previous_xp
	xp_bar.value = selected.get("xp",0)-previous_xp if level < Levels.MAX_LEVEL else xp_bar.max_value
	xp_label.text = "%d / %d XP para o próximo nível" % [xp_bar.value,xp_bar.max_value] if level < Levels.MAX_LEVEL else "Nível máximo"
	evolve_button.disabled = Evo.next_forms(selected.modelId).is_empty()
	care_button.disabled = not care_available
	equip_button.disabled = id == player.get("equippedPartnerId","")
	equip_button.text = "Parceiro equipado" if equip_button.disabled else "Escolher parceiro"
	equipped_label.text = "PARCEIRO EQUIPADO\n"+(partner_name(equipped) if not equipped.is_empty() else "Nenhum")
