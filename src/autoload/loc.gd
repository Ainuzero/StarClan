extends Node
## Localization table loader and formatter (Autoload without class_name).

var _lang: StringName = &"id"
var _tables: Dictionary = {}


func _ready() -> void:
	_load_language(&"id")
	_load_language(&"en")


func set_language(lang: StringName) -> void:
	if lang != &"id" and lang != &"en":
		return
	if _lang == lang:
		return
	_lang = lang
	if EventBus != null:
		EventBus.settings_changed.emit(&"language")


func get_language() -> StringName:
	return _lang


func t(key: String, args: Array = []) -> String:
	var primary: Dictionary = _tables.get(_lang, {}) as Dictionary
	var text: String = ""
	if primary.has(key):
		text = str(primary[key])
	else:
		var fallback_lang: StringName = &"en" if _lang == &"id" else &"id"
		var fallback: Dictionary = _tables.get(fallback_lang, {}) as Dictionary
		if fallback.has(key):
			text = str(fallback[key])
		else:
			return "!%s!" % key
	for i: int in range(args.size()):
		text = text.replace("{%d}" % i, str(args[i]))
	return text


func _load_language(lang: StringName) -> void:
	var path: String = "res://data/loc/%s.json" % String(lang)
	if not FileAccess.file_exists(path):
		return
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var raw: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(raw)
	if parsed is Dictionary:
		_tables[lang] = parsed as Dictionary
