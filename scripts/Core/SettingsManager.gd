extends Node
## Persists local preferences. Never stores credentials or tokens.
signal settings_updated(values: Dictionary)

const SETTINGS_PATH := "user://settings.cfg"
const DEFAULTS := {
	"master_volume": 1.0,
	"music_volume": 0.8,
	"sfx_volume": 1.0,
	"quality_profile": "MEDIUM",
	"mouse_sensitivity": 0.0025,
	"invert_y": false,
	"fullscreen": false
}
var values: Dictionary = DEFAULTS.duplicate(true)

func _ready() -> void:
	load_settings()

func get_value(key: String, fallback: Variant = null) -> Variant:
	return values.get(key, fallback)

func set_value(key: String, value: Variant) -> Error:
	if not DEFAULTS.has(key):
		return ERR_INVALID_PARAMETER
	values[key] = _sanitize(key, value)
	var error := save_settings()
	if error == OK:
		settings_updated.emit(values.duplicate(true))
		if has_node("/root/EventBus"):
			EventBus.settings_changed.emit(values.duplicate(true))
	return error

func load_settings() -> Error:
	var config := ConfigFile.new()
	var error := config.load(SETTINGS_PATH)
	if error == ERR_FILE_NOT_FOUND:
		values = DEFAULTS.duplicate(true)
		return save_settings()
	if error != OK:
		return error
	values = DEFAULTS.duplicate(true)
	for key in DEFAULTS:
		if config.has_section_key("settings", key):
			values[key] = _sanitize(key, config.get_value("settings", key))
	return OK

func save_settings() -> Error:
	var config := ConfigFile.new()
	for key in values:
		config.set_value("settings", key, values[key])
	return config.save(SETTINGS_PATH)

func reset() -> Error:
	values = DEFAULTS.duplicate(true)
	return save_settings()

func _sanitize(key: String, value: Variant) -> Variant:
	match key:
		"master_volume", "music_volume", "sfx_volume":
			return clampf(float(value), 0.0, 1.0)
		"mouse_sensitivity":
			return clampf(float(value), 0.0001, 0.02)
		"quality_profile":
			return value if str(value) in ["LOW", "MEDIUM", "HIGH"] else DEFAULTS[key]
		"fullscreen", "invert_y":
			return bool(value)
	return value
