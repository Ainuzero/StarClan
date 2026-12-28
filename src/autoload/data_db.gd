extends Node
## Data-driven JSON table and balance repository (Autoload without class_name).

const MANIFEST_PATH: String = "res://data/manifest.json"

var _tables: Dictionary = {}
var _balance: Dictionary = {}
var _loaded: bool = false


func _ready() -> void:
	load_all()


func load_all() -> void:
	var manifest: Dictionary = _read_json_dict(MANIFEST_PATH)
	if manifest.is_empty():
		_loaded = false
		return
	load_from_dict(manifest)


func load_from_dict(manifest_override: Dictionary) -> void:
	_tables.clear()
	_balance.clear()
	var bal_entry: Variant = manifest_override.get("balance", "")
	if bal_entry is Dictionary:
		_balance = (bal_entry as Dictionary).duplicate(true)
	elif bal_entry is String and not String(bal_entry).is_empty():
		_balance = _read_json_dict(String(bal_entry))

	var tables_cfg: Dictionary = manifest_override.get("tables", {}) as Dictionary
	for table_key_v: Variant in tables_cfg.keys():
		var t_name: StringName = StringName(str(table_key_v))
		var src_v: Variant = tables_cfg[table_key_v]
		if src_v is Dictionary:
			_tables[t_name] = _index_rows(src_v as Dictionary)
		elif src_v is String and not String(src_v).is_empty():
			var raw: Dictionary = _read_json_dict(String(src_v))
			if not raw.is_empty():
				_tables[t_name] = _index_rows(raw)
	_loaded = true


func has_table(t: StringName) -> bool:
	return _tables.has(t)


func table(t: StringName) -> Dictionary:
	if not _tables.has(t):
		return {}
	return _tables[t] as Dictionary


func row(t: StringName, id: StringName) -> Dictionary:
	var tbl: Dictionary = table(t)
	var id_str: String = String(id)
	if tbl.has(id_str):
		return tbl[id_str] as Dictionary
	if tbl.has(id):
		return tbl[id] as Dictionary
	push_error("DataDB: row not found table=%s id=%s" % [String(t), id_str])
	return {}


func ids(t: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	var tbl: Dictionary = table(t)
	for k: Variant in tbl.keys():
		out.append(StringName(str(k)))
	return out


func balance(key: StringName, default: Variant = null) -> Variant:
	var key_str: String = String(key)
	if _balance.has(key_str):
		return _balance[key_str]
	return default


func _index_rows(raw: Dictionary) -> Dictionary:
	var indexed: Dictionary = {}
	var rows_v: Variant = raw.get("rows", [])
	if rows_v is Array:
		for item_v: Variant in (rows_v as Array):
			if item_v is Dictionary:
				var entry: Dictionary = item_v as Dictionary
				var row_id: String = str(entry.get("id", ""))
				if not row_id.is_empty():
					indexed[row_id] = entry
	return indexed


func _read_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_error("DataDB: JSON file missing: %s" % path)
		return {}
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("DataDB: failed to open %s" % path)
		return {}
	var text: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		return parsed as Dictionary
	push_error("DataDB: invalid JSON dictionary in %s" % path)
	return {}
