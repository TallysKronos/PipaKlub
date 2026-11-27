extends RefCounted
## Shared battle and lesson HUD. Rival stamina and cooldowns are private.
const Hud = preload("res://scripts/campaign/hud.gd")
const Ink = preload("res://scripts/campaign/battle_ink.gd")
const T = preload("res://scripts/campaign/ui_tokens.gd")
const BattleSkin = preload("res://scripts/campaign/battle_hud_skin.gd")
const PILOT = preload("res://assets/campaign/portrait-kael.png")
const Layout = preload("res://scripts/campaign/hud_layout.gd")
const Boss = preload("res://scripts/campaign/boss_presentation.gd")

static func regions(size: Vector2, rivals: int = 1) -> Dictionary:
	var safe := Layout.safe_rect(size)
	var middle := safe.get_center().x
	return {
		"pilot": Rect2(safe.position,Vector2(264,64)),
		"partner": Rect2(safe.position.x,safe.end.y-112,362,112),
		"clock": Rect2(middle-76,safe.position.y,152,66),
		"weather": Rect2(middle-108,safe.position.y+73,216,28),
		"rivals": Rect2(safe.end.x-304,safe.position.y,304,96 if rivals==1 else 66*rivals),
	}

static func text(c: CanvasItem, p: Vector2, value: String, font_size: int = 16, color: Color = BattleSkin.WHITE) -> void:
	c.draw_string(T.label(),p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,color)

static func centered(c: CanvasItem, at: Vector2, value: String, font_size: int, color: Color = BattleSkin.WHITE) -> void:
	var width := T.label().get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
	text(c,at-Vector2(width*.5,0),value,font_size,color)

static func line_color(fraction: float) -> Color:
	return BattleSkin.CORAL if fraction < .25 else BattleSkin.GOLD if fraction < .5 else BattleSkin.MINT

static func rival_summary(actor: Dictionary) -> Dictionary:
	return {"name":actor.get("name","Selvagem"),"hp":actor.hp,"hull":actor.hull,"stats":{"line":actor.stats.line},"rounds":actor.get("rounds",0)}

static func diamonds(c: CanvasItem, start: Vector2, won: int, total: int, color: Color) -> void:
	for index in mini(total,5):
		var p := start+Vector2(index*18,0)
		var shape := PackedVector2Array([p+Vector2(0,-5),p+Vector2(5,0),p+Vector2(0,5),p+Vector2(-5,0)])
		c.draw_colored_polygon(shape,color if index < won else BattleSkin.EDGE)

static func _portrait(c: CanvasItem, face: Texture2D, box: Rect2, accent: Color) -> void:
	BattleSkin.panel(c,box,accent,9)
	if face != null:
		c.draw_texture_rect(face,Hud.fit_texture(face,box.grow(-4)),false)

static func _stat(c: CanvasItem, at: Vector2, label: String, fraction: float, width: float, color: Color, marks: int = 0, reserved: float = 0.0) -> void:
	text(c,at+Vector2(0,12),label,14,BattleSkin.MUTED)
	var track := Rect2(at+Vector2(59,3),Vector2(width,8))
	BattleSkin.meter(c,track,fraction,color,marks)
	if reserved > 0.0:
		c.draw_rect(Rect2(track.position,Vector2(track.size.x*minf(reserved,1.0),track.size.y)),BattleSkin.GOLD,false,1)
	var value := "%d%%" % roundi(fraction*100)
	var digits := T.label().get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
	text(c,at+Vector2(59+width+37-digits,12),value,14)

static func _pilot(c: CanvasItem, rect: Rect2, actor: Dictionary, player: Dictionary, rounds: int) -> void:
	BattleSkin.panel(c,rect)
	var portrait := Rect2(rect.position+Vector2(8,5),Vector2(53,54))
	BattleSkin.panel(c,portrait,BattleSkin.CYAN,8)
	c.draw_texture_rect_region(PILOT,portrait.grow(-3),Rect2(160,10,460,500))
	var name_color := BattleSkin.WHITE
	var level := preload("res://scripts/campaign/pipeiro_identity.gd").tamer_level(int(player.get("tamerXp",0)))
	var name := Ink.ellipsis(str(player.get("name","Kael")),T.label(),26,170)
	text(c,rect.position+Vector2(73,29),name,26,name_color)
	text(c,rect.position+Vector2(74,47),"PIPEIRO   /   NV. %d" % level,13,BattleSkin.CYAN)
	if rounds > 1:
		diamonds(c,rect.position+Vector2(250-18*mini(rounds-1,4),45),actor.get("rounds",0),rounds,BattleSkin.CYAN)

static func _partner(c: CanvasItem, rect: Rect2, actor: Dictionary, face: Texture2D, name: String, cost: int) -> void:
	var p := rect.position
	BattleSkin.panel(c,rect)
	_portrait(c,face,Rect2(p+Vector2(10,10),Vector2(79,92)),BattleSkin.CYAN)
	text(c,p+Vector2(102,29),Ink.ellipsis(name,T.label(),23,245),23)
	var integrity: float = actor.hp/actor.stats.line
	_stat(c,p+Vector2(103,41),"Linha",integrity,151,line_color(integrity))
	_stat(c,p+Vector2(103,62),"Armação",actor.hull/actor.stats.line,151,BattleSkin.GOLD)
	_stat(c,p+Vector2(103,83),"Energia",actor.energy/actor.stats.energy,151,BattleSkin.CYAN,10,cost/float(actor.stats.energy))

static func _rival(c: CanvasItem, rect: Rect2, actor: Dictionary, face: Texture2D, name: String, compact: bool, rounds: int) -> void:
	var p := rect.position
	BattleSkin.panel(c,rect,BattleSkin.CORAL)
	_portrait(c,face,Rect2(rect.end-Vector2(65,rect.size.y-8),Vector2(55,rect.size.y-16)),BattleSkin.CORAL)
	var trainer := str(actor.name)
	var title := name if trainer.is_empty() else trainer+"  /  "+name
	var integrity: float = actor.hp/actor.stats.line
	text(c,p+Vector2(14,25 if compact else 29),Ink.ellipsis(title,T.label(),20,216),20)
	_stat(c,p+Vector2(14,34 if compact else 43),"Linha",integrity,116,line_color(integrity))
	if compact:
		if rounds > 1: diamonds(c,p+Vector2(19,53),actor.rounds,rounds,BattleSkin.CORAL)
		return
	_stat(c,p+Vector2(14,65),"Armação",actor.hull/actor.stats.line,116,BattleSkin.GOLD)
	if rounds > 1:
		diamonds(c,p+Vector2(17,87),actor.rounds,rounds,BattleSkin.CORAL)

static func _center(c: CanvasItem, boxes: Dictionary, seconds: float, round_no: int, lesson: int, wind: float, tension: float, show_clock: bool) -> void:
	if show_clock:
		var clock: Rect2 = boxes.clock
		var urgent := seconds <= 10.0 and lesson < 0
		var accent := BattleSkin.CORAL if urgent else BattleSkin.CYAN
		BattleSkin.panel(c,clock,accent,16,true)
		var whole := maxi(0,ceili(seconds))
		var value := "%02d:%02d" % [floori(whole/60.0),whole % 60] if lesson < 0 else "%d/5" % (lesson+1)
		var round_label := "RODADA %02d" % round_no if lesson < 0 else "TREINO"
		centered(c,Vector2(clock.get_center().x,clock.position.y+39),value,38,BattleSkin.CORAL if urgent else BattleSkin.WHITE)
		centered(c,Vector2(clock.get_center().x,clock.position.y+56),round_label,13,accent)
	var weather: Rect2 = boxes.weather
	BattleSkin.panel(c,weather,BattleSkin.EDGE,8)
	var direction := "•" if absf(wind) < 2.0 else "→" if wind > 0 else "←"
	var intensity := "FORTE" if absf(wind) >= 18.0 else "LEVE"
	if tension < 0.0:
		centered(c,weather.get_center()+Vector2(0,5),"AR PARADO" if direction=="•" else "VENTO %s   %s" % [intensity,direction],14,BattleSkin.MUTED)
	else:
		var p := weather.position
		text(c,p+Vector2(11,19),"VENTO "+direction,14,BattleSkin.MUTED)
		text(c,p+Vector2(80,19),"TENSÃO",14,BattleSkin.MUTED)
		var gauge := p+Vector2(131,10)
		BattleSkin.meter(c,Rect2(gauge,Vector2(73,8)),tension,BattleSkin.CYAN)
		c.draw_line(gauge+Vector2(47,-2),gauge+Vector2(47,10),BattleSkin.GOLD,2)

static func draw_on(c: Control, actors: Array, faces: Array, names: Array, player: Dictionary, seconds: float, round_no: int, rounds: int, wind: float, cost: int = 0, lesson: int = -1, footer_top: float = -1, tension: float = -1) -> void:
	var boxes := regions(c.size,actors.size()-1)
	var boss: bool = actors.size()==2 and actors[1].get("boss",false)
	if footer_top >= 0:
		boxes.partner.position.y = footer_top-boxes.partner.size.y-4
	_pilot(c,boxes.pilot,actors[0],player,rounds)
	_partner(c,boxes.partner,actors[0],faces[0],names[0],cost)
	if boss:
		Boss.draw_meter(c,actors[1],faces[1],seconds,int(actors[1].get("level",1)))
		boxes.weather.position.y = Boss.meter_rect(c.size).end.y+8
	else:
		for index in range(1,actors.size()):
			var compact := actors.size()>2
			var rect := Rect2(boxes.rivals.position+Vector2(0,(index-1)*66),Vector2(boxes.rivals.size.x,60 if compact else 96))
			_rival(c,rect,rival_summary(actors[index]),faces[index],names[index],compact,rounds)
	_center(c,boxes,seconds,round_no,lesson,wind,tension,not boss)
