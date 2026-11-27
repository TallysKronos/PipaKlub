extends "res://scripts/campaign/hud_carretel_kit.gd"

signal closed
signal skills_requested
signal profile_changed(display_name: String, message: String, portrait_id: String)
signal emblems_requested
const Skills = preload("res://scripts/campaign/pipeiro_skills.gd")
const Identity = preload("res://scripts/campaign/pipeiro_identity.gd")
const Dex = preload("res://scripts/campaign/soul_dex.gd")

var saved: Dictionary = {}
var location_name := "Kronasta"
var back: Button
var tabs: Array[Button] = []
var pages: Array[Control] = []
var name_label: Label
var selected_tab := 0
var editor: ConfirmationDialog

static func portrait(id: String) -> Texture2D:
	if id == "aventura": return preload("res://assets/campaign/soul-reveal-v1/kael-alegria.png")
	var photo := AtlasTexture.new()
	photo.atlas = preload("res://assets/campaign/portrait-kael-manga-v4.png")
	photo.region = Rect2(215,0,420,620)
	photo.filter_clip = true
	return photo

static func progress(player: Dictionary) -> Dictionary:
	var xp := int(player.get("tamerXp",0))
	var level := Identity.tamer_level(xp)
	var base := 20 * (level-1) + 3 * (level-1) * (level-1)
	var goal := 20 * level + 3 * level * level
	return {"level":level, "xp":xp-base, "goal":goal-base, "points":Skills.available(player)}

func _ready() -> void:
	super()
	var player: Dictionary = saved.player
	var info := progress(player)
	texture(menu_icon("identity"),Rect2(32,20,72,72))
	label("PERFIL",Rect2(116,22,500,58),47,WHITE,true)
	label("Carteira de Pipeiro",Rect2(118,83,460,25),17,MUTED)
	panel(Rect2(760,23,271,83))
	label("Nível %d" % info.level,Rect2(778,31,225,30),25,WHITE,true)
	label("Nível máximo de tamer" if info.level == 100 else "%d / %d XP" % [info.xp,info.goal],Rect2(778,71,231,26),17,MUTED)
	var meter := Control.new()
	meter.mouse_filter = MOUSE_FILTER_IGNORE
	canvas.add_child(meter)
	place(meter,Rect2(778,64,231,6))
	meter.draw.connect(func(): CarretelMenuKit.bar(meter,Rect2(Vector2.ZERO,meter.size),100.0 if info.level==100 else 100.0*info.xp/info.goal,CYAN))
	panel(Rect2(1043,23,205,83))
	label("Pontos de habilidade",Rect2(1060,32,177,24),17,CYAN,true)
	label("★  %d" % info.points,Rect2(1060,56,172,46),29,WHITE,true)
	var main_canvas := canvas
	for i in 2:
		var page := Control.new()
		page.mouse_filter = MOUSE_FILTER_IGNORE
		main_canvas.add_child(page)
		pages.append(page)
		page.size = SIZE
	canvas = pages[0]
	build_profile(player)
	canvas = pages[1]
	build_history(player)
	canvas = main_canvas
	for i in 2:
		var tab := card(["Perfil","Histórico"][i],Rect2(33+i*148,117,140,43),null,true)
		tabs.append(tab)
		tab.pressed.connect(func(): select_tab(i))
	back = card("Voltar",Rect2(32,654,180,46),menu_icon("back"),true)
	back.pressed.connect(func(): closed.emit())
	var edit := card("Editar perfil",Rect2(600,654,253,46),menu_icon("identity"),true)
	edit.pressed.connect(edit_profile)
	var tree := card("Árvore de habilidades",Rect2(870,654,378,46),menu_icon("evolve"),true)
	tree.pressed.connect(func(): skills_requested.emit())
	select_tab(selected_tab)
	Hud.focus_later(back)

func build_profile(player: Dictionary) -> void:
	panel(Rect2(32,173,795,459),"Informações do jogador")
	panel(Rect2(56,222,208,237))
	texture(portrait(player.get("profilePortrait","kael")),Rect2(64,228,190,225))
	name_label=label(player.name,Rect2(287,222,505,49),37,WHITE,true)
	name_label.tooltip_text=player.name
	name_label.autowrap_mode=TextServer.AUTOWRAP_OFF
	label("Pipeiro iniciante" if player.get("districtEmblems",{}).is_empty() else "Pipeiro da Liga",Rect2(289,281,508,32),20,CYAN)
	var identity_id: String = player.pipeiroIdentity.id
	var date := Time.get_datetime_dict_from_unix_time(int(player.pipeiroIdentity.issuedAt))
	stat("ID  #"+identity_id,287,326,300)
	var copy_button := card("Copiar ID",Rect2(610,316,190,42),null,true)
	copy_button.pressed.connect(func():
		DisplayServer.clipboard_set(identity_id)
		copy_button.text="ID copiado"
		copy_button.queue_redraw())
	stat("Registrado em %02d/%02d/%04d" % [date.day,date.month,date.year],287,373,501)
	stat(location_name,287,419,501)
	panel(Rect2(55,469,749,78),"Mensagem de perfil")
	var message := str(player.get("profileMessage","")).strip_edges()
	var message_label := label(message if not message.is_empty() else "Adicione uma mensagem em Editar perfil.",Rect2(77,512,704,28),18,WHITE)
	message_label.tooltip_text=message
	var milestones := history(player)
	label("MARCOS DA JORNADA",Rect2(72,558,704,23),15,CYAN,true)
	var recent := milestones.slice(maxi(0,milestones.size()-2))
	for i in recent.size():
		var value := label("◆  "+recent[i],Rect2(72,587+i*20,707,23),15,WHITE,true)
		value.tooltip_text=recent[i]
	panel(Rect2(845,173,403,207),"Emblema mais recente")
	var latest: Dictionary = {}
	var emblems: Dictionary = player.get("districtEmblems",{})
	for entry in emblems.values():
		if latest.is_empty() or entry.earnedAt >= latest.earnedAt: latest=entry
	var badge_art: Texture2D = menu_icon("emblems")
	if latest.get("bossId","") == "mikka":
		badge_art = Hud.item_art("insignia-morro-do-sol")
	var badge := texture(badge_art,Rect2(865,222,104,116))
	if latest.is_empty(): badge.modulate = Color(.50,.66,.85)
	label(str(latest.get("name","Nenhum emblema conquistado")),Rect2(979,230,241,65),21,WHITE,true)
	var case_button := card("Porta-emblemas",Rect2(970,319,251,43),null,true)
	case_button.pressed.connect(func(): emblems_requested.emit())
	panel(Rect2(845,394,403,238),"Estatísticas da jornada")
	var hours := int(saved.get("playSeconds",0))
	var registered := 0
	var observed := Dex.known(player)
	for id in observed:
		if not Dex.entry(id).is_empty(): registered += 1
	var values := [
		["Tempo de jogo", "%dh %02dmin" % [hours/3600,(hours/60)%60]],
		["Moedas", str(player.get("coins",0))],
		["Soulmonsters registrados", str(registered)],
		["Parceiros na equipe", str(player.get("partners",[]).size())],
		["Emblemas", "%d / 12" % emblems.size()],
	]
	for i in values.size():
		stat(values[i][0],869,440+i*35,235)
		var value := label(values[i][1],Rect2(1090,440+i*35,133,26),18,WHITE,true)
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

func stat(value: String, x: int, y: int, width: int) -> void:
	label(value,Rect2(x,y,width,28),18,MUTED)

func history(player: Dictionary) -> Array[String]:
	var events: Array[String] = ["Carteira emitida pelo Sr. Assis."]
	var flags: Dictionary = player.get("flags",{})
	if int(player.get("journey",{}).get("lesson",0))>=5: events.append("Treinamento com o professor concluído.")
	if flags.get("ninaReturned",false): events.append("Nina voltou em segurança.")
	if flags.get("guardianDefeated",false): events.append("Lacertubo vencido nas Veredas.")
	if flags.get("leagueGreen",false): events.append("Exame da Liga concluído.")
	if flags.get("leagueBlue",false): events.append("Exame Azul concluído.")
	var medals: Array = player.get("districtEmblems",{}).values()
	medals.sort_custom(func(a,b): return a.earnedAt < b.earnedAt)
	for medal in medals: events.append("Emblema conquistado · "+str(medal.name))
	return events

func build_history(player: Dictionary) -> void:
	panel(Rect2(32,173,1216,459),"Marcos da jornada")
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	canvas.add_child(scroll)
	place(scroll,Rect2(57,226,1164,386))
	var list := VBoxContainer.new()
	list.size_flags_horizontal=SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation",12)
	scroll.add_child(list)
	var events := history(player)
	events.reverse()
	for event in events:
		var line_label := Label.new()
		line_label.text="◆   "+event
		line_label.add_theme_font_override("font",Hud.font())
		line_label.add_theme_font_size_override("font_size",21)
		line_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		list.add_child(line_label)

func select_tab(index: int) -> void:
	selected_tab = index
	for i in pages.size():
		pages[i].visible = i == index
		tabs[i].selected = i == index
		tabs[i].queue_redraw()

func edit_profile() -> void:
	if is_instance_valid(editor): return
	editor = ConfirmationDialog.new()
	editor.title="Editar perfil"
	editor.ok_button_text="Salvar"
	editor.cancel_button_text="Cancelar"
	var fields := VBoxContainer.new()
	fields.add_theme_constant_override("separation",10)
	editor.add_child(fields)
	var player: Dictionary = saved.player
	var display_name := LineEdit.new()
	display_name.name="ProfileName"
	display_name.max_length=64
	display_name.text=player.name
	var message := LineEdit.new()
	message.name="ProfileMessage"
	message.max_length=100
	message.text=player.get("profileMessage","")
	var appearance := OptionButton.new()
	appearance.add_item("Kael · retrato oficial")
	appearance.add_item("Kael · aventura")
	appearance.select(1 if player.get("profilePortrait","kael")=="aventura" else 0)
	for pair in [["Nome no perfil",display_name],["Mensagem de perfil",message],["Retrato",appearance]]:
		var heading := Label.new()
		heading.text=pair[0]
		fields.add_child(heading)
		fields.add_child(pair[1])
	add_child(editor)
	var previous_focus := get_viewport().gui_get_focus_owner()
	editor.confirmed.connect(func():
		var name_value := display_name.text.strip_edges()
		if not name_value.is_empty(): profile_changed.emit(name_value,message.text.strip_edges(),["kael","aventura"][appearance.selected])
		editor.queue_free())
	editor.canceled.connect(func():
		editor.queue_free()
		if is_instance_valid(previous_focus): Hud.focus_later(previous_focus))
	editor.popup_centered(Vector2i(540,305))
	display_name.grab_focus()
