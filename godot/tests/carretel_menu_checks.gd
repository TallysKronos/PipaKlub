extends SceneTree
const Pause = preload("res://scripts/campaign/hud_pause.gd")
const Team = preload("res://scripts/campaign/hud_team_carretel.gd")
const Bag = preload("res://scripts/campaign/hud_bag_carretel.gd")
const State = preload("res://scripts/campaign/state.gd")
var failures := 0
var checks := 0
var action := ""
var output := "res://../documentation/qa/menus-carretel-v1"

func check(value: bool, message: String) -> void:
	checks += 1
	if not value: failures+=1;printerr("FAIL ",message)

func _initialize() -> void: run.call_deferred()

func settle() -> void:
	for i in 5: await process_frame

func input_action(value: String) -> void:
	var event := InputEventAction.new()
	event.action = value
	event.pressed = true
	root.push_input(event)
	await process_frame
	event = InputEventAction.new()
	event.action = value
	event.pressed = false
	root.push_input(event)
	await process_frame

func capture(name_value: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(output.path_join(name_value+".png"))

func bounds(screen: Control) -> void:
	for button in screen.find_children("*","Button",true,false):
		check(screen.get_global_rect().encloses(button.get_global_rect()),"button inside viewport: "+button.text)
	for label in screen.find_children("*","Label",true,false):
		check(screen.get_global_rect().encloses(label.get_global_rect()),"label inside viewport: "+label.text.left(20)+" "+str(label.get_global_rect()))

func run() -> void:
	preload("res://scripts/campaign/controls.gd").install()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	var player: Dictionary = {"name":"Kael","coins":3560,"partners":[],"equippedPartnerId":"p0","journey":{"lesson":5},"inventory":{"carteira-pipeiro":1,"porta-emblemas":1}}
	preload("res://scripts/campaign/pipeiro_identity.gd").issue_into(player)
	var ids := ["rabbito","azulao","basica","mata","raio","doberman-c","lacertubo","platyx-draft"]
	for i in ids.size(): player.partners.append({"id":"p"+str(i),"modelId":ids[i],"xp":0,"condition":{"line":100,"structure":100}})
	var content: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/campaign/content.json"))
	for resolution in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)]:
		root.size = resolution
		if DisplayServer.get_name()!="headless": DisplayServer.window_set_size(resolution)
		var pause := Pause.new()
		pause.player = player.duplicate(true)
		root.add_child(pause)
		await settle()
		bounds(pause)
		check(pause.buttons.size()==11,"all lobby routes preserved")
		check(root.gui_get_focus_owner()==pause.buttons.team,"initial lobby focus")
		pause.chosen.connect(func(value): action=value)
		pause.buttons.bag.pressed.emit()
		check(action=="bag","lobby button route")
		await capture("lobby-"+str(resolution.x))
		await input_action("ui_right")
		check(root.gui_get_focus_owner()==pause.buttons.bag,"directional navigation reaches next lobby card")
		pause.queue_free()
		await process_frame
		var team := Team.new()
		team.player = player.duplicate(true)
		team.content = content
		team.care_available = true
		root.add_child(team)
		await settle()
		bounds(team)
		check(team.cards.size()==8,"eight visible companions")
		team.select_partner("p1")
		check(team.selected_id=="p1" and team.title_label.text.begins_with("Azulão"),"selection updates actual details")
		check(not team.equip_button.disabled,"unequipped selection can equip")
		team.select_partner("p0")
		check(team.equip_button.disabled,"equipped selected state")
		await capture("equipe-"+str(resolution.x))
		await input_action("ui_right")
		check(team.selected_id=="p1","directional navigation updates companion details")
		team.queue_free()
		await process_frame
		var bag := Bag.new()
		bag.inventory = player.inventory.duplicate(true)
		root.add_child(bag)
		await settle()
		bounds(bag)
		check(bag.items.size()==10,"ten grid slots")
		bag.select_item("carteira-pipeiro")
		check("Sr. Assis" in bag.description.text,"correct item description")
		await capture("mochila-"+str(resolution.x))
		bag.populate("Rabiolas")
		check(bag.selected_item.is_empty() and bag.empty_label.visible,"empty filter state")
		bag.set_load_state("error")
		check(bag.retry_button.visible,"retry state")
		bag.set_load_state("ready")
		bag.inventory={"kit-remendo":1,"apito-de-elo":1}
		bag.populate("Tudo")
		bag.select_item("apito-de-elo")
		check(bag.use_button.visible and bag.use_button.disabled,"mount unavailable indoors")
		bag.queue_free()
		await process_frame
	# Actual campaign routes and checkpoint-backed equip action.
	var many := player.duplicate(true)
	for i in range(8,30):
		var partner: Dictionary = many.partners[i%8].duplicate(true)
		partner.id = "p"+str(i)
		many.partners.append(partner)
	var paged := Team.new()
	paged.player = many
	paged.content = content
	root.add_child(paged)
	paged.page_index = 3
	paged.populate()
	check(paged.pager.text == "4 / 4" and paged.following.disabled,"30 partners remain accessible")
	paged.select_partner("p29")
	check(paged.selected_id == "p29","last companion reachable")
	paged.queue_free()
	await process_frame
	var lots := Bag.new()
	for i in 14: lots.inventory["material-"+str(i)]=1
	root.add_child(lots)
	lots.page_index=1
	lots.populate("Tudo")
	check(lots.pager.text=="2/2 · 14 itens" and lots.following.disabled,"inventory second page reachable")
	lots.show_description()
	check(lots.find_children("*","AcceptDialog",true,false).size()==1,"long description opens readable dialog")
	lots.queue_free()
	await process_frame
	var app: Control = load("res://tests/fixtures/park_frontend_fixture.gd").new()
	app.session._store = preload("res://scripts/campaign/save_store.gd").new(ProjectSettings.globalize_path("res://").get_base_dir().path_join("tmp/carretel-"+State.new_id()))
	root.add_child(app)
	check(app.session.start("slot-1").status=="ok","isolated session")
	var snapshot: Dictionary = app.session.snapshot()
	for key in player: snapshot.player[key]=player[key]
	snapshot.player.journey.phase="complete"
	check(app.session.checkpoint({"kind":"world","scene":"professor-home","position":[1440,672]},snapshot.player).status=="ok","fixture save")
	app._show_collection()
	await settle()
	var live_team: Control = app.page.get_child(0)
	check(live_team is Team,"campaign team uses new screen")
	live_team.select_partner("p1")
	live_team.equip_button.pressed.emit()
	await settle()
	check(app.session.snapshot().player.equippedPartnerId=="p1","equip persists in save")
	app._show_bag()
	await settle()
	check(app.page.get_child(0) is Bag,"campaign bag uses new screen")
	app.queue_free()
	await process_frame
	print("CARRETEL MENUS ",checks," checks; ",failures," failures")
	quit(1 if failures else 0)
