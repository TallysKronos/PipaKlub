extends Control
## Live lettering and approved creature portrait; no baked names or combat state.
const T=preload("res://scripts/campaign/ui_tokens.gd")
const Hud=preload("res://scripts/campaign/hud.gd")
const Ink=preload("res://scripts/campaign/battle_ink.gd")
const BattleSkin=preload("res://scripts/campaign/battle_hud_skin.gd")

const INTRO_SECONDS:=3.2
var remaining:=INTRO_SECONDS
var title:="Lacertubo"
var subtitle:="Guardião dos Canos"
var face:Texture2D
var reduced_motion:=false
var encounter_art: Texture2D
var guardian := ""
var weather: Node2D

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter=MOUSE_FILTER_IGNORE
	z_index=20
	if encounter_art != null and not reduced_motion:
		weather = preload("res://scripts/overworld/guardian_weather.gd").new()
		weather.species = guardian
		add_child(weather)

static func meter_rect(viewport:Vector2) -> Rect2:
	return Rect2(344,18,maxf(400,viewport.x-368),102)

static func text(c:Control,at:Vector2,value:String,font_size:int=16,color:Color=T.PAPEL) -> void:
	c.draw_string(Hud.font(true),at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,color)

static func bar(c:Control,rect:Rect2,fraction:float,color:Color) -> void:
	BattleSkin.meter(c,rect,fraction,color)

static func draw_meter(c:Control,actor:Dictionary,portrait:Texture2D,seconds:float,level:int) -> void:
	var box:=meter_rect(c.size)
	BattleSkin.panel(c,box,BattleSkin.CORAL,16,true)
	BattleSkin.panel(c,Rect2(box.position+Vector2(8,6),Vector2(85,90)),BattleSkin.CORAL,10)
	if portrait!=null:c.draw_texture_rect(portrait,Hud.fit_texture(portrait,Rect2(box.position+Vector2(4,0),Vector2(90,98))),false)
	var x:=box.position.x+104
	var width:=box.size.x-126
	text(c,Vector2(x,box.position.y+23),("DUELO" if actor.get("name","") in ["Platyx · Grampo","Rato"] else "CHEFE  /  "+("FASE 2" if actor.get("phase",1)==2 else "FASE 1")),15,BattleSkin.CORAL)
	var name:=str(actor.get("name",actor.get("bossTitle","Lacertubo")))
	text(c,Vector2(x,box.position.y+48),Ink.ellipsis(name.to_upper(),Hud.lettering(),26,width-120),26)
	text(c,Vector2(box.end.x-126,box.position.y+25),"Nv. %d  ·  %ds"%[level,ceili(seconds)],16,T.PAPEL_2)
	var track:=Rect2(x,box.position.y+57,width-56,18)
	BattleSkin.meter(c,track,actor.hp/actor.stats.line,BattleSkin.CORAL,10)
	text(c,Vector2(track.end.x+8,track.end.y),"%d%%"%roundi(actor.hp/actor.stats.line*100),16)
	text(c,Vector2(x,box.position.y+94),"ARMAÇÃO",12,T.PAPEL_2)
	bar(c,Rect2(x+74,box.position.y+85,width-130,6),actor.hull/actor.stats.line,BattleSkin.GOLD)
	text(c,Vector2(box.end.x-48,box.position.y+96),"%d%%"%roundi(actor.hull/actor.stats.line*100),12,T.PAPEL_2)

func _draw() -> void:
	if remaining<=0:return
	var elapsed:=INTRO_SECONDS-minf(remaining,INTRO_SECONDS)
	if encounter_art != null:
		var progress := clampf(elapsed / INTRO_SECONDS, 0, 1)
		var zoom := 1.0 if reduced_motion else lerpf(1.0, 1.065, smoothstep(0, 1, progress))
		var scale_factor := maxf(size.x / encounter_art.get_width(), size.y / encounter_art.get_height()) * zoom
		var extent := encounter_art.get_size() * scale_factor
		var box := Rect2((size - extent) * .5, extent)
		var fade := smoothstep(0, .3, remaining)
		draw_texture_rect(encounter_art, box, false, Color(1, 1, 1, fade))
		if weather:
			weather.position = box.position + box.size * preload("res://scripts/overworld/guardian_weather.gd").REGION[guardian][2]
			weather.scale = Vector2.ONE * size.y / 410.0
			weather.strength = fade * smoothstep(0, .45, progress)
		var caption := Vector2(size.x * .045, size.y * .85)
		var font_size := maxi(22, roundi(size.y * .051))
		var subtitle_size := maxi(14, roundi(size.y * .028))
		draw_string_outline(Hud.display(), caption, title, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 6, Color(0.04,.08,.13,fade))
		draw_string(Hud.display(), caption, title, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(1,1,1,fade))
		caption.y += subtitle_size * 1.4
		draw_string_outline(Hud.font(true), caption, subtitle, HORIZONTAL_ALIGNMENT_LEFT, -1, subtitle_size, 5, Color(.04,.08,.13,fade))
		draw_string(Hud.font(true), caption, subtitle, HORIZONTAL_ALIGNMENT_LEFT, -1, subtitle_size, Color(.86,.96,1,fade))
		return
	var opacity:=minf(1,remaining/.35) if reduced_motion else 1.0
	draw_rect(Rect2(Vector2.ZERO,size),T.alpha(T.NANQUIM,.7*opacity))
	var scale_factor:=minf(size.x/1280.0,size.y/720.0)
	var origin:=size/2
	var slide:=0.0 if reduced_motion else -1400*pow(maxf(0,1-elapsed/.32),3)+1400*pow(maxf(0,1-remaining/.3),3)
	draw_set_transform(origin+Vector2(slide,0),0,Vector2.ONE*scale_factor)
	var edge := T.alpha(BattleSkin.CORAL,opacity)
	BattleSkin.panel(self,Rect2(-505,-116,1010,232),edge,36,true)
	var portrait_box := Rect2(-476,-97,232,195)
	BattleSkin.panel(self,portrait_box,edge,24)
	if face != null:
		draw_texture_rect(face,Hud.fit_texture(face,portrait_box.grow(-8)),false,T.alpha(T.UNTINTED,opacity))
	draw_string(T.label(),Vector2(-210,-48),"DESAFIO DE CHEFE",HORIZONTAL_ALIGNMENT_LEFT,-1,24,edge)
	var name := Ink.ellipsis(title,Hud.display(),61,665)
	draw_string(Hud.display(),Vector2(-212,28),name,HORIZONTAL_ALIGNMENT_LEFT,-1,61,T.alpha(BattleSkin.WHITE,opacity))
	draw_string(Hud.font(true),Vector2(-209,68),subtitle,HORIZONTAL_ALIGNMENT_LEFT,650,25,T.alpha(BattleSkin.MUTED,opacity))
	draw_set_transform(Vector2.ZERO)

