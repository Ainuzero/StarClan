extends Node
# Settings: user://settings.json. Kunci & default: language "id", music_volume 0.8, sfx_volume 0.9,
# quality "sedang", max_fps 60, text_speed 1.0, touch_scale 1.0, romance_harmony true.
# API: get_value(key, default); set_value(key,value) (simpan + emit settings_changed); apply() (Engine.max_fps, volume bus).
# Muat saat _ready; file rusak -> default.

const SETTINGS_PATH: String = "user://settings.json"

const DEFAULTS: Dictionary = {
	"language": "id",
	"music_volume": 0.8,
	"sfx_volume": 0.9,
	"quality": "sedang",
	"max_fps": 60,
	"text_speed": 1.0,
	"touch_scale": 1.0,
	"romance_harmony": true,
}

var _values: Dictionary = {}
var _dirty: bool = false


func _ready() -> void:
	_values = _load()
	apply()


func _load() -> Dictionary:
	var out: Dictionary = DEFAULTS.duplicate(true)
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if file == null:
		return out
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed == null or not (parsed is Dictionary):
		push_warning("Settings: settings.json rusak, pakai default")
		return out
	for key: Variant in DEFAULTS.keys():
		if parsed.has(key):
			out[key] = parsed[key]
	return out


func _save() -> void:
	var tmp := SETTINGS_PATH + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		push_error("Settings: tidak bisa tulis " + tmp)
		return
	file.store_string(JSON.stringify(_values, "\t"))
	file.close()
	DirAccess.rename_absolute(tmp, SETTINGS_PATH)
	_dirty = false


func get_value(key: StringName, default: Variant = null) -> Variant:
	if _values.has(key):
		return _values[key]
	if default != null:
		return default
	return DEFAULTS.get(key, default)


func set_value(key: StringName, value: Variant) -> void:
	_values[key] = value
	_dirty = true
	_save()
	if EventBus != null:
		EventBus.settings_changed.emit(key)


func apply() -> void:
	Engine.max_fps = int(get_value(&"max_fps", 60))
	if AudioManager != null:
		AudioManager.set_bus_volume(&"music", float(get_value(&"music_volume", 0.8)))
		AudioManager.set_bus_volume(&"sfx", float(get_value(&"sfx_volume", 0.9)))
		AudioManager.set_bus_volume(&"ui", 1.0)
		AudioManager.set_bus_volume(&"ambient", 1.0)
