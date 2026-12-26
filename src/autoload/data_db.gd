extends Node
# DataDB: memuat data/manifest.json {"tables":{"items":"res://data/items.json",...},"balance":"res://data/balance.json"}.
# Format tabel: {"rows":[{"id":"...",...},...]}. API:
#   load_all(), has_table(t), table(t) (id->row), row(t,id), ids(t), balance(key, default)
#   load_from_dict(manifest_override) untuk tes.
# Tabel tak ada di manifest = dilewati tanpa error. Error JSON -> push_error + kosong.

const MANIFEST_PATH: String = "res://data/manifest.json"

var _tables: Dictionary = {}          # StringName -> Dictionary (id -> row)
var _balance: Dictionary = {}

var _loaded: bool = false


func load_all() -> void:
	_tables.clear()
	_balance.clear()
	_loaded = false
	var manifest := _read_json(MANIFEST_PATH)
	if manifest.is_empty():
		push_error("DataDB: manifest tidak valid atau tak ada: " + MANIFEST_PATH)
		return
	var tables: Dictionary = manifest.get("tables", {})
	for tname: Variant in tables.keys():
		var path: String = str(tables[tname])
		if not FileAccess.file_exists(path):
			continue
		var data: Dictionary = _read_json(path)
		if data.is_empty():
			continue
		var rows: Array = data.get("rows", [])
		var index: Dictionary = {}
		for row_item: Variant in rows:
			if row_item is Dictionary and (row_item as Dictionary).has("id"):
				index[StringName(str((row_item as Dictionary)["id"]))] = row_item
		_tables[StringName(str(tname))] = index
	_balance = _load_balance(manifest.get("balance", {}))
	_loaded = true


func load_from_dict(manifest_override: Dictionary) -> void:
	_tables.clear()
	_balance.clear()
	if not manifest_override.has("tables"):
		_loaded = true
		return
	for tname: Variant in manifest_override["tables"].keys():
		var path: String = str(manifest_override["tables"][tname])
		if not FileAccess.file_exists(path):
			continue
		var data: Dictionary = _read_json(path)
		if data.is_empty():
			continue
		var rows: Array = data.get("rows", [])
		var index: Dictionary = {}
		for row_item: Variant in rows:
			if row_item is Dictionary and (row_item as Dictionary).has("id"):
				index[StringName(str((row_item as Dictionary)["id"]))] = row_item
		_tables[StringName(str(tname))] = index
	if manifest_override.has("balance"):
		_balance = _load_balance(manifest_override["balance"])
	_loaded = true


func _load_balance(entry: Variant) -> Dictionary:
	if entry is Dictionary:
		return entry as Dictionary
	if entry is String and not (entry as String).is_empty():
		return _read_json(entry as String)
	return {}


func has_table(t: StringName) -> bool:
	return _tables.has(t)


func table(t: StringName) -> Dictionary:
	if not _tables.has(t):
		push_error("DataDB: tabel tak ada: " + str(t))
		return {}
	return _tables[t]


func row(t: StringName, id: StringName) -> Dictionary:
	var idx: Dictionary = _tables.get(t, {})
	if not idx.has(id):
		push_warning("DataDB: baris '%s' tidak ada di tabel '%s'" % [str(id), str(t)])
		return {}
	return idx[id]


func ids(t: StringName) -> Array[StringName]:
	var idx: Dictionary = _tables.get(t, {})
	var str_keys: Array[String] = []
	for key: Variant in idx.keys():
		str_keys.append(str(key))
	str_keys.sort()
	var out: Array[StringName] = []
	for sk: String in str_keys:
		out.append(StringName(sk))
	return out


func balance(key: StringName, default: Variant = null) -> Variant:
	if _balance.has(key):
		return _balance[key]
	if default != null:
		return default
	push_error("DataDB: balance key tak ada: " + str(key))
	return null


func _read_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("DataDB: tidak bisa buka file: " + path)
		return {}
	var text := file.get_as_text()
<<<<<<< HEAD
	file.close()
=======
>>>>>>> origin2/main
	var parsed: Variant = JSON.parse_string(text)
	if parsed == null or not (parsed is Dictionary):
		push_error("DataDB: JSON invalid: " + path)
		return {}
	return parsed
