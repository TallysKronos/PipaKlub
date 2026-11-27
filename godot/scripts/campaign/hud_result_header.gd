extends Control
const Hud=preload("res://scripts/campaign/hud.gd")
const BattleSkin=preload("res://scripts/campaign/battle_hud_skin.gd")
var outcome:="won"
var left:=60.0
var context:="RECOMPENSAS DO ENCONTRO"
func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	z_index=5
func _draw() -> void:
	var title:="VITÓRIA!" if outcome=="won" else "DERROTA" if outcome=="lost" else "VOCÊ RECUOU"
	var accent := BattleSkin.CYAN if outcome=="won" else BattleSkin.CORAL if outcome=="lost" else BattleSkin.MUTED
	var width := clampf(get_viewport_rect().size.x-left-24,360.0,580.0)
	BattleSkin.panel(self,Rect2(left,23,width,98),accent,20,true)
	draw_string(Hud.display(),Vector2(left+21,77),title,HORIZONTAL_ALIGNMENT_LEFT,-1,49,BattleSkin.WHITE)
	var subtitle:=context if outcome=="won" else "Seu parceiro está com você. Vamos de novo!" if outcome=="lost" else "Você escolheu voltar em segurança."
	draw_string(Hud.font(),Vector2(left+22,103),subtitle,HORIZONTAL_ALIGNMENT_LEFT,width-42,16,accent)
