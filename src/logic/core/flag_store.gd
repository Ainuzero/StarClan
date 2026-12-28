class_name FlagStore
extends RefCounted
## Saveable flag and counter store (save key "flags").

var _flags: Dictionary = {}
var _counters: Dictionary = {}


func set_flag(id: StringName) -> void:
	_flags[String(id)] = true


func clear_flag(id: StringName) -> void:
	_flags.erase(String(id))


func has_flag(id: StringName) -> bool:
	return bool(_flags.get(String(id), false))


func add_counter(id: StringName, delta: int) -> int:
	var k: String = String(id)
	var next_val: int = int(_counters.get(k, 0)) + delta
	_counters[k] = next_val
	return next_val


func get_counter(id: StringName) -> int:
	return int(_counters.get(String(id), 0))


func to_dict() -> Dictionary:
	return {
		"flags": _flags.duplicate(true),
		"counters": _counters.duplicate(true),
	}


func from_dict(d: Dictionary) -> void:
	_flags = (d.get("flags", {}) as Dictionary).duplicate(true)
	_counters = (d.get("counters", {}) as Dictionary).duplicate(true)
