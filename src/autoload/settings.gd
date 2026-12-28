extends Node
## Persistent user settings (Autoload without class_name).

const SETTINGS_PATH: String = "user://settings.json"

var _values: Dictionary = {
	"language": "id",
	"music_volume": 0.8,
	"sfx_volume": 0.9,
	"quality": "sedang",
	"max_fps": 60,
	"text_speed": 1.0,
	"touch_scale": 1.0,
	"romance_harmony": true,
	"time_speed": 1,
	"cargo_anywhere": true,
}


func _ready() -> void:
	load_settings()
	apply()


func get_value(key: StringName, default: Variant = null) -> Variant:
	var k: String = String(key)
	if _values.has(k):
		return _values[k]
	return default


func set_value(key: StringName, value: Variant) -> void:
	var k: String = String(key)
	_values[k] = value
	save_settings()
	if k == "language":
		Loc.set_language(StringName(str(value)))
	apply()
	if EventBus != null:
		EventBus.settings_changed.emit(key)


func apply() -> void:
	Engine.max_fps = int(_values.get("max_fps", 60))


func load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var f: FileAccess = FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if f == null:
		return
	var raw: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is Dictionary:
		for k: Variant in (parsed as Dictionary).keys():
			_values[str(k)] = (parsed as Dictionary)[k]


func save_settings() -> void:
	var f: FileAccess = FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(_values, "\t"))
	f.close()
