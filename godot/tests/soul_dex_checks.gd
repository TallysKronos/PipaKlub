extends SceneTree
const Dex = preload("res://scripts/campaign/soul_dex.gd")
const Screen = preload("res://scripts/campaign/hud_soul_dex.gd")
const State = preload("res://scripts/campaign/state.gd")
var checks := 0
var failures := 0
var output := "res://../documentation/qa/soulmonster-dex-v1"

func check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures+=1;printerr("FAIL ",message)

func _initialize() -> void: run.call_deferred()
func settle() -> void:
	for i in 5: await process_frame
func right() -> void:
	var event := InputEventAction.new()
	event.action="ui_right";event.pressed=true
	root.push_input(event)
	await process_frame
	event=InputEventAction.new()
	event.action="ui_right";event.pressed=false
	root.push_input(event)
	await process_frame
func capture(name_value: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(output.path_join(name_value+".png"))

func run() -> void:
	preload("res://scripts/campaign/controls.gd").install()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	var numbers := {}
	var ids := {}
	for row in Dex.data().entries:
		check(not ids.has(row.id),"unique species "+row.id)
		check(not numbers.has(row.number),"unique number "+str(row.number))
		ids[row.id]=true;numbers[row.number]=true
		var idle := Dex.SpriteClip.new(row.id)
		check(idle.frames.size() > 1 and idle.advance(idle.durations[0]),"animated idle "+row.id)
		var walk := Dex.SpriteClip.new(row.id,"walk")
		check(walk.frames.size() > 1,"available walk sprites "+row.id)
	for edge in Dex.data().edges:
		check(ids.has(edge.from) and ids.has(edge.to),"valid chart endpoints")
		if edge.implemented:
			check(edge.to in preload("res://scripts/campaign/evolution.gd").next_forms(edge.from),"solid line means real gameplay evolution")
	check(Dex.canonical("carcara")=="basica" and Dex.entry("mata-verde").id=="mata","legacy aliases deduplicated")
	var unknown := {"partners":[],"tamerXp":18}
	var hidden_preview := Screen.Preview.new()
	hidden_preview.configure("dobracula",false)
	root.add_child(hidden_preview)
	check(not hidden_preview.observed and hidden_preview.clip.frames[0].atlas.resource_path.ends_with("/dobracula/idle.png"),"undiscovered Dobrácula uses its idle sprite")
	hidden_preview._process(hidden_preview.clip.durations[0])
	check(hidden_preview.clip.index == 1,"undiscovered preview advances in silhouette")
	hidden_preview.queue_free()
	var frozen := JSON.stringify(unknown)
	check(Dex.filtered(unknown,"Rabbito","Todos","Todos").is_empty(),"search does not expose unseen names")
	check(Dex.filtered(unknown,"001","Todos","Todos").size()==1,"number search can find unknown slot")
	check(JSON.stringify(unknown)==frozen,"browsing never discovers or awards XP")
	var player: Dictionary={"partners":[],"sightings":ids.keys(),"dexFavorites":["rabbito"]}
	check(Dex.filtered(player,"rabbito","Todos","Todos").any(func(row): return row.id=="rabbito"),"search known name")
	check(Dex.filtered(player,"","Todos","Favoritos").size()==1,"favorites filter")
	check(Dex.component("rabbito").entries.size()>3,"complete connected family")
	var rabbito_family: Array = Dex.component("rabbito").entries
	var rai_family: Array = Dex.component("rai").entries
	check(not rabbito_family.any(func(row): return row.id in ["rai","entreflor"]),"Rai and Entreflor stay outside the Rabbito evolution tree")
	check(not rai_family.any(func(row): return row.id in ["rabbito","arauto-da-tempestade"]),"Rai has an independent evolution tree")
	check(Dex.entry("arauto-da-tempestade").family=="Rabbito","external fusion parent keeps its original family")
	check(Dex.data().edges.filter(func(edge): return edge.to=="entreflor" and edge.kind=="interweaving").size()==2,"Entreflor keeps both documentary parents")
	for resolution in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)]:
		root.size=resolution
		if DisplayServer.get_name()!="headless": DisplayServer.window_set_size(resolution)
		var view := Screen.new()
		view.player=player.duplicate(true)
		var initial: int = Dex.data().entries.find(Dex.entry("rabbito"))
		view.page_index=int(initial/12)
		root.add_child(view)
		await settle()
		view.select_entry("rabbito")
		for control in view.find_children("*","Button",true,false):
			check(view.get_global_rect().encloses(control.get_global_rect()),"visible command fits "+str(resolution)+" "+control.text+" "+str(control.get_global_rect()))
		check(view.count_label.text=="%d / %d" % [ids.size(), Dex.data().entries.size()],"counter from actual runtime catalog")
		await capture("dex-"+str(resolution.x))
		var tile := view.tiles[0]
		tile.pressed.emit()
		check(view.tree_mode,"click opens evolution tree")
		view.show_tree(false)
		view.select_entry("rabbito")
		view.show_tree(true)
		await settle()
		check(view.tree_graph.nodes.size()==Dex.component("rabbito").entries.size(),"all branches present")
		for edge in view.tree_graph.edges:
			check(view.tree_graph.positions[edge.to].x>view.tree_graph.positions[edge.from].x,"evolution arrows follow left-to-right order")
		await capture("arvore-"+str(resolution.x))
		await right()
		check(view.selected_id!="rabbito" and view.tree_graph.nodes.has(view.selected_id),"directional tree navigation updates inspected node")
		view.go_back()
		check(not view.tree_mode,"back returns to dex first")
		view.search.text="not-a-soulmonster"
		view.search.text_changed.emit(view.search.text)
		check(view.rows.is_empty() and view.empty.visible,"empty search is handled")
		check(view.favorite.disabled and view.tree_button.disabled,"no actions on an empty search")
		view.search.text="azulão"
		view.search.text_changed.emit(view.search.text)
		check(view.selected_id=="azulao","search updates the detail entry")
		view.queue_free()
		await process_frame
	# Real session: favorite is persisted independently of gameplay rewards.
	var app: Control=load("res://tests/fixtures/park_frontend_fixture.gd").new()
	app.session._store=preload("res://scripts/campaign/save_store.gd").new(ProjectSettings.globalize_path("res://").get_base_dir().path_join("tmp/dex-"+State.new_id()))
	root.add_child(app)
	check(app.session.start("slot-1").status=="ok","isolated session")
	var saved: Dictionary=app.session.snapshot()
	saved.player.partners=[{"id":"dex-partner","modelId":"rabbito","xp":0,"condition":{"line":100,"structure":100}}]
	saved.player.equippedPartnerId="dex-partner"
	saved.player.journey={"lesson":5,"phase":"complete"}
	check(app.session.checkpoint({"kind":"world","scene":"professor-home","position":[1440,672]},saved.player).status=="ok","valid fixture")
	var xp: int=app.session.snapshot().player.get("tamerXp",0)
	app._show_soul_dex()
	await settle()
	var dex: Control=app.page.get_child(0)
	check(dex is Screen,"campaign route uses new Dex")
	dex.favorite_requested.emit("rabbito")
	check("rabbito" in app.session.snapshot().player.dexFavorites,"favorite checkpoint saved")
	var reload := preload("res://scripts/campaign/session.gd").new()
	reload._store=app.session._store
	root.add_child(reload)
	check(reload.resume_slot("slot-1").status=="ok" and "rabbito" in reload.snapshot().player.dexFavorites,"favorite survives disk reload")
	reload.queue_free()
	check(app.session.snapshot().player.get("tamerXp",0)==xp,"favorite grants no XP")
	app._show_soul_dex()
	await settle()
	dex=app.page.get_child(0)
	check("rabbito" in dex.player.dexFavorites,"favorite survives reopening")
	await capture("nao-registrados")
	dex.favorite_requested.emit("rabbito")
	check(app.session.snapshot().player.dexFavorites.is_empty(),"remove favorite")
	app.queue_free()
	await process_frame
	print("SOUL DEX ",checks," checks; ",failures," failures")
	quit(1 if failures else 0)
