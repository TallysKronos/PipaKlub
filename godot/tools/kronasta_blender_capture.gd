extends SceneTree
## Registra os cenários pelo mesmo construtor usado no overworld da campanha.
const View = preload("res://scripts/overworld/view.gd")
const OUT := "res://../art/overworld/kronasta-blender/provas/"
const SHOTS := {
	"planicie-a":"colina", "planicie-b":"gruta", "planicie-c":"circulo", "planicie-d":"mercado",
	"caverna-a":"cogumelos", "caverna-b":"cristais", "caverna-c":"ilha",
	"vulcao-a":"boca", "serra-gelada-a":"nascente", "serra-gelada-b":"acampamento",
	"serra-gelada-c":"arena", "abismo-a":"jardim", "abismo-b":"eco", "abismo-c":"praca", "abismo-d":"arena"
}

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var out := ProjectSettings.globalize_path(OUT)
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(960,540)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var view := View.new()
	view.area_id = SHOTS.keys()[0]
	view.art_preview = true
	root.add_child(view)
	view.set_physics_process(false)
	for id in SHOTS:
		if view.area_id != id:
			view.load_area(id)
		view.interface.hide()
		view.hide_characters()
		var shots: Array = view.model.data.forest.shots
		var shot: Dictionary = shots[0]
		for s in shots:
			if s.name == SHOTS[id]:
				shot = s
		view.camera.position_smoothing_enabled = false
		view.camera.zoom = Vector2.ONE
		view.camera.position = view.model.project(Vector2(shot.u+.5,shot.v+.5))
		for i in 3:
			await process_frame
			await RenderingServer.frame_post_draw
		if view.terrain.get_meta("regional_views").is_empty():
			printerr("Sem modelos em ",id)
			quit(2)
			return
		if root.get_texture().get_image().save_png(out.path_join(id+".png")) != OK:
			quit(1)
			return
		if id=="abismo-d":
			var film := ProjectSettings.globalize_path("res://../.local/kronasta-travel")
			DirAccess.make_dir_recursive_absolute(film)
			var center: Vector2 = view.camera.position
			for n in 32:
				var f := (1.-cos(TAU * n / 32.))*.5
				view.camera.position = center + Vector2(-240,-48)*f
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(film.path_join("%03d.png"%n))
		print(id, " ", shot.name, " ", view.terrain.get_meta("regional_views").size(), " modelos")
	view.free()
	var campaign: Control = load("res://scenes/campaign.tscn").instantiate()
	root.add_child(campaign)
	var snapshot: Dictionary = preload("res://scripts/campaign/state.gd").fresh("slot-3")
	var cp = preload("res://scripts/campaign/park_checkpoint.gd")
	snapshot.checkpoint = cp.make("abismo-d",Vector2(33.5,10.5),cp.SPACE)
	snapshot.player.partners = [{"id":"visual-rabbito","modelId":"rabbito","personalName":"Rabbito","xp":0,"craftBonus":0,"condition":{"line":100,"structure":100},"origin":"visual-only","certification":"unverified"}]
	snapshot.player.equippedPartnerId = "visual-rabbito"
	campaign.session._snapshot = snapshot
	campaign._show_saved()
	for n in 20:
		await process_frame
	await RenderingServer.frame_post_draw
	if not is_instance_valid(campaign.park) or not is_instance_valid(campaign.park.dive) or campaign.park.area_id!="abismo-d":
		printerr("Falha ao abrir o Trono pela campanha")
		quit(1)
		return
	if root.get_texture().get_image().save_png(out.path_join("campanha-trono.png"))!=OK:
		quit(1)
		return
	campaign.session.close_session()
	quit()
