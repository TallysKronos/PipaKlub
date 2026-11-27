extends TextureRect

const CELL := 192
const AZULAO_GLIDE := [310, 190, 230, 175, 220]
const AZULAO_TRIM := [110, 95, 180]
const AZULAO_DIVE := [80, 90, 60, 35, 45, 65, 90, 115]
const AZULAO_RECOIL := [60, 55, 65, 70, 75, 75, 65, 65]
signal made_contact

var cut := AtlasTexture.new()
var rear := false
var species := ""
var pose := 0
var elapsed := 0.0
var idle_time := 0.0
var columns := 4
var diving := false
var contacted := false
var home_center := Vector2.ZERO
var strike_center := Vector2.ZERO
var strike_scale := 1.0
var shadow: TextureRect
var shadow_home := Vector2.ZERO
var shadow_target := Vector2.ZERO

func configure(sheet: Texture2D, ally: bool, id := "", phase := 0.0) -> void:
	rear = ally
	species = id
	idle_time = phase
	cut.atlas = sheet
	columns = maxi(1, sheet.get_width() / CELL)
	cut.filter_clip = true
	texture = cut
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	update_frame()

func play_pose(next: int) -> void:
	pose = next
	elapsed = 0
	update_frame()

func _process(delta: float) -> void:
	if pose == 0:
		idle_time += delta
		update_frame()
		return
	elapsed += delta
	var duration := .48
	if species == "azulao":
		duration = duration_ms(AZULAO_DIVE if pose == 1 else AZULAO_RECOIL) * .001
	if diving:
		update_dive()
	if elapsed >= duration:
		play_pose(0)
	else:
		update_frame()

static func duration_ms(exposures: Array, count := -1) -> int:
	var total := 0
	for i in range(exposures.size() if count < 0 else count):
		total += int(exposures[i])
	return total

static func exposure_at(ms: int, exposures: Array) -> int:
	for i in exposures.size():
		ms -= int(exposures[i])
		if ms < 0: return i
	return exposures.size() - 1

func update_frame() -> void:
	var cycle := .84 if pose == 0 else .48
	var time := idle_time if pose == 0 else elapsed
	var column := int(time * columns / cycle) % columns
	if species == "azulao":
		var ms := floori(time * 1000.0 + .00001)
		if pose == 0:
			var glide := duration_ms(AZULAO_GLIDE)
			var beat := ms % (glide * 3 + duration_ms(AZULAO_TRIM))
			column = exposure_at(beat % glide, AZULAO_GLIDE) if beat < glide * 3 else 5 + exposure_at(beat - glide * 3, AZULAO_TRIM)
		else:
			column = exposure_at(ms, AZULAO_DIVE if pose == 1 else AZULAO_RECOIL)
	cut.region = Rect2(column * CELL, ((3 if rear else 0) + pose) * CELL, CELL, CELL)

func start_dive(target: Rect2, target_shadow: TextureRect) -> void:
	pivot_offset = size * .5
	home_center = position + pivot_offset
	strike_scale = minf(target.size.x, target.size.y) / minf(size.x, size.y)
	var facing := 1.0 if rear else -1.0
	# Both fighters are at the target's depth on contact. Bring the leading
	# fold to the target's near flank and line up the beak with its chest.
	strike_center = target.get_center() + Vector2(-.26 * facing, .035) * target.size
	shadow_home = shadow.position + shadow.size * .5
	shadow_target = Vector2(strike_center.x, target_shadow.position.y + target_shadow.size.y * .5)
	shadow.pivot_offset = shadow.size * .5
	diving = true
	contacted = false
	play_pose(1)

func update_dive() -> void:
	var launch := duration_ms(AZULAO_DIVE, 2) * .001
	var contact := duration_ms(AZULAO_DIVE, 4) * .001
	var release := duration_ms(AZULAO_DIVE, 5) * .001
	var finish := duration_ms(AZULAO_DIVE) * .001
	var recoil := Vector2(-14 if rear else 14, -7)
	var flight := 0.0
	var offset := Vector2.ZERO
	if elapsed < launch:
		offset = recoil * smoothstep(0, launch, elapsed)
	elif elapsed < contact:
		flight = smoothstep(launch, contact, elapsed)
		offset = recoil * (1.0 - flight)
	elif elapsed <= release or not contacted:
		flight = 1.0
	else:
		var retreat := smoothstep(release, finish, elapsed)
		flight = 1.0 - retreat
		offset.y = -34 * sin(PI * retreat)
	var depth := lerpf(1.0, strike_scale, flight)
	scale = Vector2.ONE * depth
	position = (home_center.lerp(strike_center, flight) + offset - pivot_offset).round()
	shadow.position = (shadow_home.lerp(shadow_target, flight) - shadow.pivot_offset).round()
	shadow.scale = Vector2(depth, lerpf(1.0, depth, .5))
	if elapsed >= contact and not contacted:
		contacted = true
		update_frame()
		made_contact.emit()
	if elapsed >= finish:
		position = home_center - pivot_offset
		scale = Vector2.ONE
		shadow.position = shadow_home - shadow.pivot_offset
		shadow.scale = Vector2.ONE
		diving = false
