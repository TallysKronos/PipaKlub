extends RefCounted
## Device preferences are separate from campaign slots and are never uploaded.
var crt := true
var world_style := "pixel"
const WORLD_STYLES := ["original","pixel","manga","cel"]
var autosave := true
var fullscreen := false
var reduced_motion := false
var text_scale:=1.0
var pad_family := "auto"
var audio_levels := {"master": .85, "sfx": .8, "ui": .65, "ambience": .45, "music": .65}
var dialogue_blips := false
var storage_path := "user://settings.cfg"
const Controls = preload("res://scripts/campaign/controls.gd")
var bindings: Dictionary = Controls.DEFAULTS.duplicate()

func load_settings(path: String = "") -> void:
	if path.is_empty(): path = storage_path
	var config := ConfigFile.new()
	if config.load(path) != OK: return
	var automatic: Variant = config.get_value("save", "autosave", true)
	autosave = automatic if automatic is bool else true
	for key: String in audio_levels:
		var level: Variant = config.get_value("audio", key, audio_levels[key])
		if (level is float or level is int) and is_finite(float(level)): audio_levels[key] = clampf(float(level), 0, 1)
	var blips: Variant = config.get_value("audio", "dialogue_blips", false)
	dialogue_blips = blips if blips is bool else false
	var value: Variant = config.get_value("video", "crt", true)
	crt = value if value is bool else true
	var legacy: Variant=config.get_value("video","world_colors",true)
	value=config.get_value("video","world_style","original" if legacy is bool and not legacy else "pixel")
	world_style=value if value is String and value in WORLD_STYLES else "pixel"
	value = config.get_value("video", "fullscreen", false)
	fullscreen = value if value is bool else false
	value = config.get_value("video", "reduced_motion", false)
	reduced_motion = value if value is bool else false
	value=config.get_value("accessibility","text_scale",1.0)
	text_scale=float(value) if (value is float or value is int) and float(value) in [1.0,1.15,1.3] else 1.0
	value = config.get_value("controls", "keys", Controls.DEFAULTS)
	bindings = value.duplicate() if Controls.validate(value) else Controls.DEFAULTS.duplicate()
	value = config.get_value("controls","glyph_family","auto")
	pad_family = value if value in ["auto","xbox","ps","switch"] else "auto"

func save_settings(path: String = "") -> Error:
	if path.is_empty(): path = storage_path
	var config := ConfigFile.new()
	config.set_value("save", "autosave", autosave)
	for key: String in audio_levels: config.set_value("audio", key, audio_levels[key])
	config.set_value("audio", "dialogue_blips", dialogue_blips)
	config.set_value("video", "crt", crt)
	config.set_value("video", "world_style", world_style)
	config.set_value("video", "fullscreen", fullscreen)
	config.set_value("video", "reduced_motion", reduced_motion)
	config.set_value("accessibility","text_scale",text_scale)
	config.set_value("controls", "keys", bindings)
	config.set_value("controls","glyph_family",pad_family)
	return config.save(path)
