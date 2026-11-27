extends "res://scripts/campaign/hud_carretel_kit.gd"
signal chosen(action: String)
var player: Dictionary = {}
var battle_paused := false
var partner_portrait: Texture2D
var focus_action := "team"
var buttons: Dictionary = {}
var description: Label
const OPTIONS=[
	["Pipamons","team","team","Gerencie seus Pipamons e cuide dos seus parceiros."],
	["Itens","bag","bag","Consulte materiais, itens e lembranças da jornada."],
	["Missões","missions","missoes","Veja seus objetivos e os próximos passos da aventura."],
	["Emblemas","emblems","tail","Reveja as conquistas contra os chefes de bairro."],
	["Tamer (Perfil)","identity","info","Sua identidade, experiência e história como pipeiro."],
	["Oficina","workshop","line","Confira suas rabiolas e construa novos elos no ateliê."],
	["Salvar","save","save","Guarde a jornada sem sair do lugar."],
	["Config.","settings","settings","Ajuste vídeo, áudio, controles e acessibilidade."]]

func _ready() -> void:
	super()
	texture(menu_icon("team",true),Rect2(35,22,101,103))
	label("LOBBY DO PIPEIRO",Rect2(157,27,690,65),48,WHITE,true)
	label("Batalha em pausa" if battle_paused else "Um respiro entre um elo e outro.",Rect2(160,96,670,30),20,MUTED)
	panel(Rect2(918,28,330,84))
	texture(load("res://assets/ui/key-items/carteira-pipeiro.png"),Rect2(937,43,65,54))
	label(str(player.get("name","Kael")),Rect2(1015,41,210,29),25,WHITE,true).text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label("%d moedas" % int(player.get("coins",0)),Rect2(1015,76,210,25),19,CYAN)
	var subtitles := ["Veja e gerencie\nseus parceiros.","Seus itens e\nconsumíveis.","Acompanhe\nsuas missões.","Conquiste e exiba\nseus emblemas.","Seus dados, conquistas\ne estatísticas.","Rabiolas e construção\nde novos elos.","Guarde sua jornada\ncom segurança.","Ajuste o jogo\ndo seu jeito."]
	for i in OPTIONS.size():
		var option: Array = OPTIONS[i]
		var art := menu_icon(option[2],true)
		if option[1] == "team": art = menu_icon("team",true)
		if option[1] == "identity": art = menu_icon("identity",true)
		if option[1] == "emblems": art = menu_icon("emblems",true)
		if option[1] == "workshop": art = menu_icon("workshop",true)
		var button := card(option[0],Rect2(38+(i%4)*303,145+(i/4)*201,294,192),art)
		button.subtitle = subtitles[i]
		button.managed_selection = true
		button.tooltip_text = option[3]
		if option[1] in ["identity","emblems"]: button.disabled = not preload("res://scripts/campaign/pipeiro_identity.gd").issued(player)
		if option[1] == "workshop": button.disabled = battle_paused or int(player.get("journey",{}).get("lesson",0)) < 5
		buttons[option[1]] = button
		var action: String = option[1]
		button.pressed.connect(func(): chosen.emit(action))
		button.focus_entered.connect(func(): describe(action,option[3]))
		button.mouse_entered.connect(func(): describe(action,option[3]))
		button.mouse_exited.connect(_restore_description)
	panel(Rect2(181,561,918,48))
	description = label("Gerencie seus Pipamons e cuide dos seus parceiros.",Rect2(215,569,850,32),20,CYAN)
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for i in 3:
		var option: Array = [["Retomar","resume","back"],["Mapa","map","map"],["Sair ao título","menu","back"]][i]
		var button := card(option[0],Rect2(114+i*359,635,336,54),menu_icon(option[2],true),true)
		buttons[option[1]] = button
		var action: String = option[1]
		button.pressed.connect(func(): chosen.emit(action))
	for i in OPTIONS.size():
		var button: Button = buttons[OPTIONS[i][1]]
		button.focus_neighbor_left = buttons[OPTIONS[(i/4)*4+posmod(i-1,4)][1]].get_path()
		button.focus_neighbor_right = buttons[OPTIONS[(i/4)*4+posmod(i+1,4)][1]].get_path()
		button.focus_neighbor_bottom = buttons[OPTIONS[i+4][1]].get_path() if i < 4 else buttons.resume.get_path()
		button.focus_neighbor_top = buttons[OPTIONS[i-4][1]].get_path() if i >= 4 else buttons.resume.get_path()
	buttons.resume.focus_neighbor_top = buttons.identity.get_path()
	buttons.map.focus_neighbor_top = buttons.save.get_path()
	buttons.menu.focus_neighbor_top = buttons.settings.get_path()
	var first: Button = buttons.get(focus_action,buttons.team)
	Hud.focus_later(buttons.team if first.disabled else first)

func describe(action: String, value: String) -> void:
	description.text = value
	for key in buttons:
		buttons[key].selected = key == action
		buttons[key].queue_redraw()

func _restore_description() -> void:
	var owner := get_viewport().gui_get_focus_owner()
	for option in OPTIONS:
		if buttons[option[1]] == owner: describe(option[1],option[3]); return
