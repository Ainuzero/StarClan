class_name FlagStore
extends RefCounted
# S9: set_flag(id), clear_flag(id), has_flag(id) -> bool, add_counter(id, delta) -> int,
#   get_counter(id) -> int; to_dict/from_dict.
# Kunci di Dictionary[StringName, Variant] (bool untuk flag, int untuk counter).

var _data: Dictionary = {}  # StringName -> Variant


func set_flag(id: StringName) -> void:
	_data[id] = true


func clear_flag(id: StringName) -> void:
	_data.erase(id)


func has_flag(id: StringName) -> bool:
	return _data.get(id, false) == true


func add_counter(id: StringName, delta: int) -> int:
	var cur: int = int(_data.get(id, 0))
	var new_val: int = cur + delta
	_data[id] = new_val
	return new_val


func get_counter(id: StringName) -> int:
	return int(_data.get(id, 0))


func to_dict() -> Dictionary:
	var out: Dictionary = {}
	for key: Variant in _data.keys():
		out[StringName(str(key))] = _data[key]
	return {"flags": out}


func from_dict(d: Dictionary) -> void:
	_data.clear()
	var flags: Dictionary = d.get("flags", {})
	for key: Variant in flags.keys():
		_data[StringName(str(key))] = flags[key]
