extends SceneTree
## Exercises the campaign interaction, realm autosave, replay protection and return.
const Front := preload("res://scripts/campaign/front_end.gd")
const Realm := preload("res://scripts/campaign/soul_realm.gd")
const Store := preload("res://scripts/campaign/save_store.gd")
const Lab := preload("res://scripts/campaign/professor_interior_v2.gd")
const Identity := preload("res://scripts/campaign/pipeiro_identity.gd")
var front: Front
var errors := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, text: String) -> bool:
	print(("OK " if ok else "FALHA ")+text)
	if not ok:errors+=1
	return ok

func run() -> void:
	front=Front.new()
	root.add_child(front)
	await process_frame
	front.session._store=Store.new("user://soul-realm-checks-"+str(Time.get_ticks_usec()))
	front.session.separate_autosave=true
	check(front.session.start("slot-1").status=="ok","Jornada isolada")
	var saved: Dictionary=front.session.snapshot()
	var original_checkpoint:={"kind":"world","scene":"professor-home","position":[Realm.GATE.x,Realm.GATE.y]}
	saved.player.partners=[{"id":"qa-parceiro","modelId":"azulao","personalName":"Azul","xp":0,"craftBonus":0}]
	saved.player.equippedPartnerId="qa-parceiro"
	saved.player.journey={"lesson":0,"phase":"practice"}
	check(front.session.checkpoint(original_checkpoint,saved.player).status=="ok","Save anterior à abertura")
	front._show_saved()
	if not check(is_instance_valid(front.room),"Laboratório abre no menu normal da campanha"):
		finish()
		return
	check(not front.room.data.hotspots.any(func(spot: Dictionary):return spot.id=="soul-gate"),"Passagem fechada antes da montagem")
	check(Realm.start(front.session,Realm.GATE).status=="wrong_step","Acesso antecipado recusado")
	saved=front.session.snapshot()
	saved.player.journey={"lesson":5,"phase":"complete"}
	Identity.issue_into(saved.player)
	saved.player.flags.pipeiroDocumentsSeen=true
	check(front.session.checkpoint(original_checkpoint,saved.player).status=="ok","Save depois da montagem")
	front._show_saved()
	check(Lab.walkable(Realm.GATE) and front.room.actor.distance_to(Realm.GATE)<2.,"Ressonador em piso acessível")
	var at_gate:=InputEventKey.new()
	at_gate.keycode=KEY_E
	at_gate.pressed=true
	await physics_frame
	await physics_frame
	front.room._unhandled_input(at_gate)
	var dialog: Node
	for child in front.get_children():
		if child.has_signal("confirmed"):dialog=child
	if not check(is_instance_valid(dialog),"Interação normal abre a travessia no ressonador"):
		finish()
		return
	await shot("laboratorio")
	dialog.confirmed.emit()
	await process_frame
	await process_frame
	if not check(is_instance_valid(front.soul_realm),"Travessia abre a Bacia dentro da campanha"):
		finish()
		return
	var map=front.soul_realm
	check(map.current.cam.zoom.is_equal_approx(Vector2.ONE*2.6) and map.current.cam.position.y<map.current.project(map.current.actor).y,"Câmera aproximada de exploração ativa na campanha")
	check(map.paper.texture!=null and map.current.atlas!=null,"Texturas do atlas do outro mundo e da Bacia carregadas")
	check(map.color_layer.layer<map.current.field_label.get_parent().layer and map.color_layer.layer<map.hud.layer,"Cor do cenário é aplicada antes das duas camadas da HUD")
	front.preferences.world_style="original"
	front.preferences.crt=true
	front._apply_preferences()
	check(map.color_material.get_shader_parameter("style")==0 and map.color_material.get_shader_parameter("scanlines"),"Cor e CRT podem ser ligados separadamente")
	check(not front.crt_layer.visible,"CRT da campanha não se sobrepõe ao tratamento do outro mundo")
	for i in range(1,front.preferences.WORLD_STYLES.size()):
		front.preferences.world_style=front.preferences.WORLD_STYLES[i]
		front._apply_preferences()
		check(map.color_material.get_shader_parameter("style")==i,"Tratamento na campanha: "+front.preferences.world_style)
	front.preferences.world_style="pixel"
	front._apply_preferences()
	check(map.current.equipped_art and map.current.partner.get_meta("animation_model","")=="azulao","Parceiro equipado atravessa com Kael")
	check(map.current.actor.is_equal_approx(Realm.ARRIVAL) and not map.near_gate(),"Chegada deixa Kael fora da projeção do portal")
	await shot("travessia")
	map.current.actor=map.habitat.station
	root.push_input(at_gate)
	await process_frame
	check(front.session.snapshot().player.soulRealm.progress.get("bacia")==0,"Aceite gravado no autosave")
	var active: Dictionary=map.nearby_target()
	check(active.is_empty(),"Objetivo não é acionado à distância")
	var original_save: Callable=map.persist
	map.persist=func(_data: Dictionary):return false
	map.current.actor=map.habitat.markers[0].uv
	map.current.interact()
	check(map.journal.stage("bacia")==0,"Falha de gravação reverte o objetivo visual")
	map.persist=original_save
	map.current.interact()
	check(front.session.snapshot().player.soulRealm.progress.get("bacia")==1,"Primeiro objetivo efetivamente gravado")
	var gate: Dictionary=map.current.exits[0]
	var source: Vector2=Vector2(gate.x,gate.y)
	var outward: Vector2=-map.INWARD[gate.side]
	map.current.actor=source
	map.current.step_to(source+outward*.65)
	await process_frame
	await process_frame
	var destination: String=gate.to
	check(map.current.sector_id==destination and front.session.snapshot().player.soulRealm.sector==destination,"Troca de setor registrada pelo portal da fronteira")
	front.session.close_session()
	check(front.session.resume_slot("slot-0").status=="ok","Reabre o autosave")
	front._show_saved()
	await process_frame
	map=front.soul_realm
	check(map.current.sector_id==destination and map.journal.stage("bacia")==1,"Retoma setor e objetivo na mesma jornada")
	check(not map.current.resident_species.is_empty(),"Os moradores do outro mundo são Soulmonsters")
	var back: Dictionary={}
	for crossing: Dictionary in map.current.exits:
		if crossing.to=="bacia":back=crossing
	source=Vector2(back.x,back.y)
	outward=-map.INWARD[back.side]
	map.current.actor=source
	map.current.step_to(source+outward*.65)
	await process_frame
	await process_frame
	var finish_marker: Dictionary=map.habitat.markers[1]
	map.current.actor=finish_marker.uv
	map.current.interact()
	map.current.actor=map.habitat.station
	map.current.interact()
	check(map.journal.complete("bacia"),"Registro entregue após recarregar a campanha")
	map.current.interact()
	check(map.journal.stage("bacia")==3,"Entrega permanece única")
	map.current.actor=map.RETURN_GATE
	map.current.interact()
	await process_frame
	await process_frame
	saved=front.session.snapshot()
	check(not Realm.active(saved) and saved.checkpoint==original_checkpoint and is_instance_valid(front.room),"Retorno ao mesmo ponto do laboratório")
	check(saved.player.equippedPartnerId=="qa-parceiro" and saved.player.journey.phase=="complete","Parceiro e progresso principal preservados")
	check(saved.player.soulRealm.progress.get("bacia")==3,"Caderno preservado no mundo real")
	check(Realm.start(front.session,Realm.GATE).status=="ok","Passagem permite revisitar a Bacia")
	front._show_saved()
	check(front.soul_realm.journal.complete("bacia"),"Registro continua concluído na segunda visita")
	var escape:=InputEventKey.new()
	escape.physical_keycode=KEY_ESCAPE
	escape.keycode=KEY_ESCAPE
	escape.pressed=true
	root.push_input(escape)
	await process_frame
	await process_frame
	check(front.soul_realm.paused and not front.soul_realm.current.is_physics_processing(),"Pausa da campanha suspende a exploração")
	front._resume_game()
	check(not front.soul_realm.paused and front.soul_realm.current.is_physics_processing(),"Retomar devolve os controles")
	finish()

func shot(id: String) -> void:
	if DisplayServer.get_name()=="headless" or "--capture-soul-realm" not in OS.get_cmdline_user_args():return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../tmp/soul-realm/"+id+".png"))

func finish() -> void:
	front.queue_free()
	await process_frame
	await process_frame
	print("PASSAGEM ENTRE MUNDOS · ",errors," erros")
	quit(1 if errors else 0)
