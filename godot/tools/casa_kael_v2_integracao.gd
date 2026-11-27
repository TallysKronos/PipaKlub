extends SceneTree
const State=preload("res://scripts/campaign/state.gd")
const CP=preload("res://scripts/campaign/neighborhood_checkpoint.gd")
const House=preload("res://scripts/overworld/kael_house_v2.gd")
const Interior=preload("res://scripts/campaign/kael_house_interior.gd")
const OUT="res://../art/casa-kael-v2/fachada/integracao/"
var app:Control
var checks:Array=[]
func check(ok:bool,label:String) -> void:
	checks.append({"ok":ok,"label":label})
	if not ok:printerr("FAIL ",label)

func interior_shot(file: String) -> void:
	await create_timer(.35).timeout
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../art/casa-kael-v2/interior/" + file + ".png")
	var overlay: Control = app.room.get_meta("exploration_hud")
	overlay.hide()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().get_region(Rect2i(205,24,890,607)).save_png("res://../art/casa-kael-v2/interior/" + file + "-sem-hud.png")
	overlay.show()

func room_walk(points: Array) -> bool:
	for cell: Vector2 in points:
		var destination := Interior.point(cell)
		var start: Vector2 = app.room.actor
		var samples := maxi(1, ceili(start.distance_to(destination) / 4))
		for i in range(1, samples + 1):
			var next := start.lerp(destination, float(i) / samples)
			if not app.room._safe(next):
				return false
			app.room.actor = next
	app.room._update_order()
	return true

func check_interior() -> void:
	check(app.room.data.get("kaelHouseV2", false), "ground floor uses approved footprint and new art")
	check(app.room.actor.distance_to(Interior.point(Interior.ENTRY)) < 1, "front door spawns at ground-floor threshold")
	check(room_walk([Vector2(6.05,7.75),Vector2(5.35,5.7),Vector2(6.05,7.75)]), "walk from door to living room")
	check(room_walk([Vector2(12.2,7.75),Vector2(12.2,2.08),Vector2(12.2,7.75)]), "walk to kitchen counter and back")
	check(not app.room._safe(Interior.point(Vector2(8.5,4))), "dining tabletop blocks movement")
	await interior_shot("terreo-no-jogo")
	check(room_walk([Vector2(11.95,8.8),Vector2(11.95,9.6),Interior.STAIR_START]), "walk from kitchen aisle to foot of stairs")
	await process_frame
	await process_frame
	check(app.room.near=="upstairs", "ground-floor stair prompt")
	app.room.interacted.emit("upstairs")
	for i in 100:
		await process_frame
		if is_instance_valid(app.room) and app.room.data.get("upperFloor", false):
			break
	check(app.session.snapshot().checkpoint.scene==Interior.UPPER and app.room.data.get("upperFloor", false), "stairs load the playable bedroom")
	if not app.room.data.get("upperFloor", false):
		return
	check(app.room._safe(app.room.actor), "upper landing provides a free spawn")
	check(not app.room._safe(Interior.point(Vector2(13.7,6.1))), "upper stairwell blocks traversal")
	check(room_walk([Vector2(12.0,3.85),Vector2(8,3.85),Vector2(6.3,5.5)]), "walk from upper landing to bedroom")
	await interior_shot("quarto-no-jogo")
	check(app._remember_world_position(), "bedroom checkpoint can be saved")
	app._show_saved()
	await process_frame
	check(app.room.data.get("upperFloor",false) and app.room.actor.distance_to(Interior.point(Vector2(6.3,5.5)))<1, "bedroom reload restores floor and position")
	check(room_walk([Vector2(8,3.85),Vector2(12,3.85),Interior.STAIR_END]), "walk back to upper landing")
	await process_frame
	await process_frame
	check(app.room.near=="downstairs", "bedroom stair prompt")
	app.room.interacted.emit("downstairs")
	for i in 100:
		await process_frame
		if is_instance_valid(app.room) and not app.room.data.get("upperFloor", true):
			break
	check(app.session.snapshot().checkpoint.scene==Interior.LOWER and app.room.actor.distance_to(Interior.point(Interior.STAIR_START))<1, "descending restores the lower landing")
	check(room_walk([Vector2(11.95,9.6),Vector2(6.05,9.6),Interior.ENTRY]), "walk from lower landing back to exit")
func _initialize() -> void:call_deferred("run")
func ready_city() -> void:
	for i in 300:
		if is_instance_valid(app.park) and not is_instance_valid(app.scene_loading):break
		await process_frame
	app.park.set_physics_process(false)
	app.park.paused=false
func travel(target:Vector2) -> void:
	var play=app.park
	for i in 1200:
		if play.cell.distance_to(target)<.015:break
		var before:Vector2=play.cell
		play.walk((target-play.cell).normalized()*minf(.025,play.cell.distance_to(target)))
		if play.cell.distance_to(before)<.000001:break
	check(play.cell.distance_to(target)<.03,"walk "+str(target))
	play._refresh_visuals();play._update_hint()
func shot(id:String,zoom:float=1.0) -> void:
	var play=app.park
	play._refresh_visuals();play._update_hint()
	play.camera.position_smoothing_enabled=false
	play.camera.zoom=Vector2.ONE*zoom
	play.camera.position=play.world.iso(Vector2(5.5,15))-Vector2(0,150) if zoom<=1 else play.player_root.position-Vector2(0,55)
	for i in 5:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT+id+".png")
func passage() -> void:
	var play=app.park
	travel(Vector2(4.4,19.2))
	var sheet:=Image.create_empty(1500,740,false,Image.FORMAT_RGBA8)
	play.camera.position_smoothing_enabled=false
	play.camera.zoom=Vector2.ONE*2
	play.camera.position=play.world.iso(House.GATE,8)-Vector2(0,50)
	for direction in [-1,1]:
		play.avatar.moving=true
		play.avatar.facing="ne" if direction<0 else "sw"
		for frame in 31:
			if frame>0:play.walk(Vector2(0,float(direction)*.08))
			play._refresh_visuals()
			await process_frame
			if frame%6==0:
				await RenderingServer.frame_post_draw
				var picture:=root.get_texture().get_image()
				picture.save_png(OUT+"passagem-"+str(direction)+"-"+str(frame)+".png")
				if direction<0:
					var index:=frame/6
					sheet.blit_rect(picture,Rect2i(365,260,500,370),Vector2i((index%3)*500,(index/3)*370))
		check(play.cell.distance_to(Vector2(4.4,16.8) if direction<0 else Vector2(4.4,19.2))<.03,"continuous gate crossing "+str(direction))
	play.avatar.moving=false
	sheet.save_png(OUT+"passagem-contato.png")
	travel(CP.HOME)
func gate_record(gate:Node2D) -> void:
	var folder:="res://../.local/qa/kael-gate-record/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var play=app.park
	play.camera.position_smoothing_enabled=false
	play.camera.zoom=Vector2.ONE*2
	play.camera.position=play.world.iso(House.GATE,8)-Vector2(0,50)
	gate.set_open(false,true)
	for frame in 56:
		if frame==8:gate.set_open(true)
		if frame==32:gate.set_open(false)
		await create_timer(.05).timeout
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().get_region(Rect2i(380,210,520,380)).save_png(folder+"%03d.png"%frame)
	check(is_zero_approx(gate.openness),"recorded full open-close cycle ends closed")
func run() -> void:
	root.size=Vector2i(1280,720)
	root.gui_disable_input=true
	app=load("res://scripts/campaign/front_end.gd").new()
	var folder:=ProjectSettings.globalize_path("res://../.local/qa/casa-kael-v2-"+State.new_id())
	app.session._store=load("res://scripts/campaign/save_store.gd").new(folder)
	app.preferences.storage_path=folder+"/preferences.cfg"
	root.add_child(app)
	app.preferences.reduced_motion=true
	check(app.session.start("slot-1").status=="ok","isolated QA slot")
	var player:Dictionary=app.session.snapshot().player
	player.journey={"lesson":5,"phase":"complete"}
	player.partners=[{"id":"qa-house-partner","modelId":"rabbito","personalName":"Rabbito","xp":0,"craftBonus":0,"condition":{"line":100,"structure":100},"origin":"visual-qa","certification":"unverified"}]
	player.equippedPartnerId="qa-house-partner"
	preload("res://scripts/campaign/pipeiro_identity.gd").issue_into(player)
	player.flags.pipeiroDocumentsSeen=true
	check(app.session.checkpoint(CP.make(CP.HOME,player),player).status=="ok","HOME checkpoint accepted")
	app._show_saved()
	await ready_city()
	var play=app.park
	check(play.cell==CP.HOME,"HOME unchanged on load")
	var gate=play.world.get_node_or_null("KaelGate")
	check(gate!=null,"independent animated gate component installed")
	if gate!=null:
		gate.automatic=false
		gate.set_open(false,true)
		check(play._obstructed(House.GATE,"4:18"),"closed gate blocks crossing")
		await shot("portao-fechado",2.0)
		gate.set_open(true)
		await create_timer(.30).timeout
		check(gate.openness>0 and gate.openness<1,"opening has intermediate hinged poses")
		await shot("portao-abrindo",2.0)
		await create_timer(.5).timeout
		check(is_equal_approx(gate.openness,1),"opening reaches full inward rotation")
		check(not play._obstructed(House.GATE,"4:18"),"open gate releases crossing")
		await shot("portao-aberto",2.0)
		gate.set_open(false)
		await create_timer(.30).timeout
		check(gate.openness>0 and gate.openness<1,"closing has intermediate hinged poses")
		gate.set_open(true)
		await create_timer(.8).timeout
		check(is_equal_approx(gate.openness,1),"direction reversal ends open without snapping")
		await gate_record(gate)
		# Automatic sensing includes the follower and uses hysteresis to avoid chattering.
		var home_cell:Vector2=play.cell
		var home_follower:Vector2=play.follower
		play.cell=Vector2(8.0,20.5);play.follower=Vector2(8.0,20.5)
		gate.automatic=true
		await create_timer(.8).timeout
		check(is_zero_approx(gate.openness),"gate stays closed when both actors are distant")
		play.cell=Vector2(4.4,19.4)
		await create_timer(.8).timeout
		check(is_equal_approx(gate.openness,1),"Kael approach automatically opens gate")
		play.cell=Vector2(8.0,20.5);play.follower=Vector2(4.4,18.5)
		await create_timer(.8).timeout
		check(is_equal_approx(gate.openness,1),"follower in passage keeps gate open")
		play.follower=Vector2(8.0,20.5)
		await create_timer(.8).timeout
		check(is_zero_approx(gate.openness),"gate automatically closes once both actors leave")
		play.cell=home_cell;play.follower=home_follower
		await create_timer(.8).timeout
	check(not play._obstructed(CP.HOME,"4:17"),"return point unblocked")
	check(not play._obstructed(House.GATE,"4:18"),"gate opening unblocked")
	check(play._obstructed(Vector2(2.0,18.2),"2:18"),"front wall blocks walking")
	var meshes:=0
	for item in play.world.parts:
		var texture:Texture2D=item.node.texture
		if texture!=null and texture.resource_path.begins_with(House.BASE):
			meshes+=1
			check(item.node.texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST,"nearest retained after visibility rebuild")
	check(meshes==6,"six house cutouts without baked bicycle")
	var bicycle=play.world.get_node_or_null("Bicycle")
	check(bicycle!=null,"independent bicycle scene installed")
	if bicycle!=null:
		check(is_instance_valid(bicycle.art()),"bicycle retains its rebuilt render mesh")
		check(bicycle.art().texture_filter==CanvasItem.TEXTURE_FILTER_NEAREST,"separate bicycle retains native nearest pixels")
		check(bicycle.art().texture.resource_path==bicycle.TEXTURE,"bicycle uses its own asset outside the house kit")
		check(is_equal_approx(play.world.support(bicycle.cell),8),"bicycle wheels remain on sidewalk support")
	var gate_faces:Array=play.world.parts.filter(func(item:Dictionary)->bool:return item.get("kael_gate_volume",false))
	check(gate_faces.size()>12 and gate_faces.all(func(item:Dictionary)->bool:return not item.get("transparent",false)),"opaque geometric gate faces participate in depth")
	check(play.world.blockers.filter(func(b:Dictionary)->bool:return b.id=="kael-gate-pillar").size()==2,"both approved pillar footprints installed")
	check(play._obstructed(Vector2(3.3,18.2),"3:18"),"left pillar blocks movement")
	check(play._obstructed(Vector2(5.45,18.2),"5:18"),"right pillar blocks movement")
	check(is_equal_approx(play.world.support(House.GATE),play.world.support(Vector2(4.4,19.15))),"passage and sidewalk share support height")
	check((House.origin(play.world)+House.GATE_PIXEL).distance_to(play.world.iso(House.GATE,8))<1,"gate pixel aligned within one pixel")
	await shot("01-geral")
	await passage()
	travel(Vector2(4.4,19.0))
	await shot("02-portao-fora",2.0)
	travel(CP.HOME)
	travel(Vector2(7.0,17.7))
	await shot("03-muro-dentro",2.0)
	travel(CP.HOME)
	travel(Vector2(4.4,19.0))
	travel(Vector2(7.0,18.7))
	await shot("04-muro-fora",2.0)
	travel(Vector2(4.4,19.0))
	travel(CP.HOME)
	travel(Vector2(4.4,16.7))
	travel(House.DOOR)
	check(play.near_house.get("id")=="casa-kael","visible doorway selects house")
	check(play.exploration_hud.prompt.text=="Entrar em casa","doorway shows enter-home prompt")
	await shot("05-soleira",2.0)
	play.interact()
	for i in 100:
		if is_instance_valid(app.room) and app.session.snapshot().checkpoint.scene=="kael-home":break
		await process_frame
	check(app.session.snapshot().checkpoint.scene=="kael-home" and is_instance_valid(app.room),"interaction opens real home interior")
	if is_instance_valid(app.room):
		await check_interior()
	app._world_interact("exit")
	await ready_city()
	check(app.session.snapshot().checkpoint.scene=="quintal","home exit returns to city")
	check(app.park.cell.distance_to(CP.HOME)<.01,"home exit preserves canonical HOME")
	await shot("06-retorno")
	var failed:=checks.filter(func(c:Dictionary)->bool:return not c.ok).size()
	FileAccess.open(OUT+"qa.json",FileAccess.WRITE).store_string(JSON.stringify({"checks":checks,"failed":failed,"qa_store":folder,"user_saves_touched":false},"\t"))
	print("CASA KAEL V2: ",checks.size()," checks; ",failed," failures")
	app.session._snapshot.clear()
	app.free()
	quit(1 if failed else 0)
