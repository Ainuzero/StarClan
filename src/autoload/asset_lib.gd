extends Node
## Asset library loading textures and props from data/asset_catalog.json (Autoload without class_name).

var _catalog: Dictionary = {}
var _texture_cache: Dictionary = {}


func _ready() -> void:
	if DataDB != null and DataDB.has_table(&"asset_catalog"):
		_catalog = DataDB.table(&"asset_catalog")
	elif FileAccess.file_exists("res://data/asset_catalog.json"):
		var f: FileAccess = FileAccess.open("res://data/asset_catalog.json", FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if parsed is Dictionary:
				_catalog = DataDB._index_rows(parsed as Dictionary)


func get_texture(asset_id: StringName) -> Texture2D:
	var key: String = String(asset_id)
	if _texture_cache.has(key):
		return _texture_cache[key] as Texture2D

	var entry: Dictionary = _catalog.get(key, {}) as Dictionary
	var path: String = str(entry.get("src", ""))
	if path.is_empty():
		path = "res://assets/art/props/ship/%s.png" % key

	if ResourceLoader.exists(path):
		var tex: Texture2D = load(path) as Texture2D
		if tex != null:
			_texture_cache[key] = tex
			return tex
	return null
