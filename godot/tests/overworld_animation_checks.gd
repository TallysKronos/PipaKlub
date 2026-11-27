extends SceneTree
const Follow = preload("res://scripts/campaign/companion_follow.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",label)

## Uma grade detectada por engano pode virar blocos ampliados mesmo com altura e pivô corretos.
func retains_native_detail(pose: Image) -> bool:
	var bounds := pose.get_used_rect()
	if bounds.size.x < 2 or bounds.size.y < 2: return false
	var columns := {}
	var rows := {}
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			var pixel := pose.get_pixel(x, y)
			if pixel.a == 0: continue
			if x > bounds.position.x:
				var left := pose.get_pixel(x-1, y)
				if left.a > 0 and left != pixel: columns[x] = true
			if y > bounds.position.y:
				var above := pose.get_pixel(x, y-1)
				if above.a > 0 and above != pixel: rows[y] = true
	return columns.size()*2 >= bounds.size.x-1 and rows.size()*2 >= bounds.size.y-1

func _initialize() -> void:
	var sprite := Sprite2D.new()
	check(Follow.setup_overworld_art(sprite,"farpim",Follow.Avatar.OVERWORLD_SCALE),"equip timing fixture")
	var idle_durations: Array = Follow.animation_manifest.farpim.get("idle_durations",[.32,.14,.22,.32,.14,.22,.20,.24])
	var fixture_walk_count: int = Follow.animation_manifest.farpim.get("frame_counts",{}).get("walk",8)
	Follow.animate(sprite,float(idle_durations[0])+.001,0)
	check(sprite.get_meta("animation_state")=="idle","stationary breath")
	check(sprite.region_rect.position.x==112,"nonuniform idle timing")
	Follow.animate(sprite,.01,.5)
	check(sprite.get_meta("animation_state")=="walk","actual follower displacement selects walk")
	check(sprite.region_rect.position.x==int(fixture_walk_count*.25)*112,"quarter stride selects corresponding pose")
	var frame := sprite.region_rect.position.x
	Follow.animate(sprite,.5,2.0)
	check(sprite.region_rect.position.x==frame,"full distance cycle returns same pose independent of delta")
	for facing in ["sw","w","nw","n","ne","e","se","s"]:
		Follow.orient(sprite,facing)
		var rear: bool = facing in ["nw","n","ne"]
		check(sprite.region_rect.position.y==(112 if rear else 0),"direction row " + facing)
		check(sprite.offset==Vector2(0,-44) and is_equal_approx(sprite.scale.y,Follow.Avatar.OVERWORLD_SCALE),"anchor/scale " + facing)
		var cell := sprite.texture.get_image().get_region(Rect2i(sprite.region_rect))
		var bounds := Rect2(cell.get_used_rect())
		if sprite.flip_h: bounds.position.x=112-bounds.end.x
		bounds.position+=Vector2(-56,-100)
		bounds=Rect2(bounds.position*sprite.scale,bounds.size*sprite.scale)
		check(Follow.visible_bounds(sprite).is_equal_approx(bounds),"occlusion follows current animated pose " + facing)
	Follow.animate(sprite,.02,0)
	check(sprite.get_meta("animation_state")=="idle" and sprite.region_rect.position.x==0,"stop returns to rest without phase carry")
	Follow.setup_overworld_art(sprite,"papisco",Follow.Avatar.OVERWORLD_SCALE)
	check(sprite.get_meta("animation_state")=="" and not sprite.has_meta("animated_bounds"),"equipment clears old pose and phase")
	Follow.animate(sprite,1,.5)
	check(sprite.get_meta("animation_state")=="walk","new equipment starts own locomotion")
	check(sprite.texture.resource_path==Follow.animation_manifest.papisco.walk,"new model uses own animation")
	check(Follow.overworld_portrait("azulfazo").atlas.resource_path==Follow.PILOT_SHEET,"portrait stays static")
	check(Follow.animation_manifest.size()==Follow.reviewed_sheets.size(),"all reviewed models have idle/walk")
	for id: String in Follow.reviewed_sheets:
		Follow.setup_overworld_art(sprite,id,Follow.Avatar.OVERWORLD_SCALE)
		if Follow.reviewed_sheets[id].get("method", "") == "xprite-structure":
			var sheet := sprite.texture.get_image()
			for view in 2:
				var pose := sheet.get_region(Rect2i(view*112, 0, 112, 112))
				check(retains_native_detail(pose), "native color detail %s view %d" % [id, view])
		for state in ["idle","walk"]:
			Follow.animate(sprite,.01,0 if state=="idle" else .1)
			check(sprite.texture.resource_path==Follow.animation_manifest[id][state],"state texture " + id + state)
			var count: int = Follow.animation_manifest[id].get("frame_counts",{}).get(state,8)
			check(sprite.texture.get_size()==Vector2(count*112,224),"atlas contract " + id + state)
			for facing in ["sw","nw","ne","se"]:
				Follow.orient(sprite,facing)
				check(sprite.region_rect.position.y==(112 if facing in ["nw","ne"] else 0),"two view playback " + id + state + facing)
				check(sprite.offset==Vector2(0,-44) and is_equal_approx(sprite.scale.y,Follow.Avatar.OVERWORLD_SCALE),"native anchor " + id + state + facing)
		if Follow.animation_manifest[id].get("art_version", "").begins_with("hybrid-") or Follow.animation_manifest[id].get("art_version", "").begins_with("sheet-"):
			var durations: Array = Follow.animation_manifest[id].idle_durations
			var idle_count: int = Follow.animation_manifest[id].frame_counts.idle
			check(durations.size()==idle_count,"hybrid durations match poses " + id)
			Follow.setup_overworld_art(sprite,id,Follow.Avatar.OVERWORLD_SCALE)
			Follow.animate(sprite,0,0)
			for pose in idle_count:
				check(sprite.region_rect.position.x==pose*112,"hybrid idle timing " + id + str(pose))
				Follow.animate(sprite,float(durations[pose])+.000001,0)
			check(sprite.region_rect.position.x==0,"hybrid idle wraps " + id)
			var walk_count: int = Follow.animation_manifest[id].frame_counts.walk
			Follow.animate(sprite,.01,.0001)
			Follow.animate(sprite,.01,2.0-.0002)
			check(sprite.region_rect.position.x==(walk_count-1)*112,"hybrid complete walk cycle " + id)
			Follow.animate(sprite,.01,.0002)
			check(sprite.region_rect.position.x==0,"hybrid walk period " + id)
	Follow.setup_overworld_art(sprite,"viuva-young",Follow.Avatar.OVERWORLD_SCALE)
	Follow.animate(sprite,.399,0)
	check(sprite.region_rect.position.x==0,"hybrid idle holds400ms")
	Follow.animate(sprite,.002,0)
	check(sprite.region_rect.position.x==112,"hybrid idle next pose after400ms")
	Follow.animate(sprite,.15,0)
	check(sprite.region_rect.position.x==224,"hybrid idle uses short transition")
	Follow.animate(sprite,.001,1.99)
	check(sprite.region_rect.position.x==560,"hybrid last walk frame")
	Follow.animate(sprite,.001,.02)
	check(sprite.region_rect.position.x==0,"hybrid walk wraps without unused columns")
	Follow.orient(sprite,"nw")
	check(sprite.region_rect.position.y==112,"hybrid back keeps current phase")
	check(Follow.setup_overworld_art(sprite, "retalho-original", Follow.Avatar.OVERWORLD_SCALE), "Retalho uses overworld art when equipped")
	for facing in ["s", "sw", "w", "nw", "n", "ne", "e", "se"]:
		Follow.orient(sprite, facing)
		var rest_region := sprite.region_rect
		check(sprite.texture == Follow.RETALHO_IDLE and not sprite.flip_h, "Retalho idle " + facing)
		Follow.animate(sprite, .05, .5)
		check(sprite.texture == Follow.RETALHO_WALK and sprite.region_rect == rest_region, "Retalho first contact " + facing)
		Follow.animate(sprite, .05, 1.0)
		check(sprite.region_rect.position == rest_region.position + Vector2(0, 192), "Retalho opposite stride " + facing)
		check(Follow.visible_bounds(sprite).has_area(), "Retalho occlusion bounds " + facing)
		Follow.animate(sprite, .05, 0.0)
		check(sprite.texture == Follow.RETALHO_IDLE and sprite.region_rect == rest_region, "Retalho comes to rest " + facing)
	Follow.setup_overworld_art(sprite, "rabbito-conde-da-ultima-hora", Follow.Avatar.OVERWORLD_SCALE)
	for distance: float in [0.0, 0.2]:
		Follow.animate(sprite, .12, distance)
		for pose in [["sw",true],["nw",false],["s",true],["se",false],["ne",true],["s",false],["n",true]]:
			Follow.orient(sprite, pose[0])
			check(sprite.flip_h == pose[1], "Conde faces travel direction " + pose[0])
	sprite.free()
	print("OVERWORLD ANIMATION ",checks," checks; ",failures," failures")
	quit(0 if failures==0 else 1)
