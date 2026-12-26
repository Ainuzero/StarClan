extends Node
# Loc: data/loc/id.json & en.json (peta datar kunci->teks). API:
#   t(key, args) ({0},{1} diganti args); set_language(lang) (&"id"|&"en", emit EventBus.settings_changed)
#   fallback: bahasa lain, lalu "!kunci!".
# Kunci awal: ui.menu.title, ui.menu.new_game, ui.menu.language, ui.menu.touch_test,
#   ui.boot.loading, ui.game.phase_ok, ui.common.back (id & en).

const ID_PATH: String = "res://data/loc/id.json"
const EN_PATH: String = "res://data/loc/en.json"

var _lang: StringName = &"id"
var _maps: Dictionary = {}  # StringName -> Dictionary


func _ready() -> void:
	_maps[&"id"] = _read_json(ID_PATH)
	_maps[&"en"] = _read_json(EN_PATH)


func _read_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Loc: tidak bisa buka: " + path)
		return {}
<<<<<<< HEAD
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
=======
	var parsed: Variant = JSON.parse_string(file.get_as_text())
>>>>>>> origin2/main
	if parsed == null or not (parsed is Dictionary):
		push_error("Loc: JSON invalid: " + path)
		return {}
	return parsed


func t(key: String, args: Array = []) -> String:
	var text: String = _lookup(key)
	if args.is_empty():
		return text
	# ganti {0}, {1}, ... sesuai args
	for i: int in range(args.size()):
		text = text.replace("{" + str(i) + "}", str(args[i]))
	return text


func _lookup(key: String) -> String:
	var map: Dictionary = _maps.get(_lang, {})
	if map.has(key):
		return str(map[key])
	var fallback: Dictionary = _maps.get(&"id", {})
	if fallback.has(key):
		return str(fallback[key])
	return "!%s!" % key


func set_language(lang: StringName) -> void:
	if lang != &"id" and lang != &"en":
		push_warning("Loc: bahasa tak dikenal, pertahankan '%s'" % str(_lang))
		return
	_lang = lang
	if EventBus != null:
		EventBus.settings_changed.emit(&"language")


func language() -> StringName:
	return _lang
