extends Sprite2D
## Os dois ciclos compartilham o ponto de contato com o terreno.

const SPECIES_BY_ACTION := {
	"planicieBoss": "freyalince",
	"grutaBoss": "juramentauro",
	"vulcaoBoss": "trovabode",
	"geleiraBoss": "runalce",
	"abismoBoss": "marenove",
}
const KIT := "res://assets/overworld/kits/guardioes-nordicos-v1/"
const ALERT_TIMES := [0.15, 0.14, 0.13, 0.12, 0.24, 0.15, 0.14, 0.18]

# Índice do quadro de impacto de cada animação de alerta.
const CRY_FRAME := {"freyalince": 3, "juramentauro": 4, "trovabode": 2, "runalce": 4, "marenove": 3}
const CRY_DIR := "res://assets/audio/guardioes-nordicos-v1/"
const REST_SECONDS := 10.0

var voice := AudioStreamPlayer2D.new()
var rest := 0.0
var species_id: String
var overworld: Node2D
var location: Vector2
var approaching := false
var displaying := false
var elapsed := 0.0
var facing_away := false
var weather := preload("res://scripts/overworld/guardian_weather.gd").new()

static func species_for(area: String, event: Dictionary) -> String:
	if area == "planicie-c" and int(event.id) == 25208:
		return "freyalince"
	return SPECIES_BY_ACTION.get(event.props.get("acao", ""), "")

func configure(species: String, view: Node2D, point: Vector2) -> void:
	species_id = species
	voice.stream = load(CRY_DIR + species + ".wav")
	voice.bus = &"SFX"
	voice.volume_db = -2
	voice.max_distance = 1400
	add_child(voice)
	visibility_changed.connect(_on_visibility_changed)
	overworld = view
	location = point
	weather.species = species
	weather.show_behind_parent = true
	add_child(weather)
	var path := KIT + species + ".png"
	if ResourceLoader.exists(path, "Texture2D"):
		texture = load(path)
	else:
		texture = ImageTexture.create_from_image(Image.load_from_file(path))
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hframes = 8
	vframes = 4
	offset = Vector2(0, -44)

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var paused := "paused" in overworld and bool(overworld.get("paused"))
	voice.stream_paused = paused
	if paused:
		return
	rest = maxf(0.0, rest - delta)
	var distance := location.distance_to(overworld.get("player"))
	var reduced := bool(overworld.get("reduced_motion")) if "reduced_motion" in overworld else false
	weather.strength = 0.0 if reduced else clampf((12.0 - distance) / 7.0, 0, 1)
	weather.visible = weather.strength > 0
	if distance <= 6.0 and not displaying:
		var toward: Vector2 = overworld.model.project(overworld.player, false) - overworld.model.project(location, false)
		if absf(toward.x) > 12.0:
			flip_h = toward.x > 0
		if absf(toward.y) > 12.0:
			facing_away = toward.y < 0
	var first_frame := 16 if facing_away else 0
	frame = first_frame + (8 if displaying else 0) + frame % 8
	if distance <= 4.0 and not approaching and rest <= 0.0:
		approaching = true
		displaying = true
		rest = REST_SECONDS
		elapsed = 0
		frame = first_frame + 8
	elif distance >= 6.0:
		approaching = false
	elapsed += delta
	while true:
		var duration: float = ALERT_TIMES[frame % 8] if displaying else 0.155
		if elapsed < duration:
			_pose(float(frame % 8) + elapsed / duration, reduced)
			return
		elapsed -= duration
		if displaying and frame % 8 == 7:
			displaying = false
		frame = first_frame + (frame + 1) % 8 + (8 if displaying else 0)
		if displaying and frame % 8 == CRY_FRAME[species_id]:
			voice.play()
			if not reduced:
				weather.answer_cry()

func _on_visibility_changed() -> void:
	if not is_visible_in_tree():
		voice.stop()
		displaying = false
		offset = Vector2(0, -44)

func _pose(phase: float, reduced: bool) -> void:
	offset = Vector2(0, -44)
	if not displaying or reduced:
		return
	var shift := Vector2.ZERO
	match species_id:
		"freyalince":
			# Encolhe as patas antes de saltar com a capa aberta.
			shift.y = 2.0 * _pulse(phase, 1.4, 1.4) - 11.0 * _pulse(phase, 4.3, 2.3)
		"juramentauro":
			shift.y = -3.0 * _pulse(phase, 2.6, 1.4) + 5.0 * _pulse(phase, 4.2, 1.2)
		"trovabode":
			shift.y = -6.0 * _pulse(phase, 1.2, 1.1) - 8.0 * _pulse(phase, 4.8, 1.3)
		"runalce":
			shift.y = 3.0 * _pulse(phase, 1.9, 1.7) - 4.0 * _pulse(phase, 4.9, 2.3)
		"marenove":
			shift.y = -8.0 * _pulse(phase, 3.9, 3.6)
			shift.x = 3.0 * sin(phase * TAU / 8.0)
	offset += shift.round()

func _pulse(phase: float, center: float, width: float) -> float:
	var weight := clampf(1.0 - absf(phase - center) / width, 0, 1)
	return smoothstep(0, 1, weight)
