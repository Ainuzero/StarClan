extends Node
## Global save-system registry and runtime state container (Autoload without class_name).

var seed: int = 1
var systems: Dictionary = {}
var current_room_id: StringName = &"storage"


func register_system(key: StringName, obj: RefCounted) -> void:
	systems[key] = obj


func get_system(key: StringName) -> RefCounted:
	if systems.has(key):
		return systems[key] as RefCounted
	return null


func has_system(key: StringName) -> bool:
	return systems.has(key)


func new_game(game_seed: int = 1) -> void:
	seed = game_seed
	systems.clear()
	SystemBootstrap.build(self, game_seed)
	if EventBus != null:
		EventBus.game_started.emit(game_seed)


func to_dict() -> Dictionary:
	var out_sys: Dictionary = {}
	for k: Variant in systems.keys():
		var obj: RefCounted = systems[k] as RefCounted
		if obj != null and obj.has_method("to_dict"):
			out_sys[str(k)] = obj.call("to_dict")
	return {
		"seed": seed,
		"current_room": String(current_room_id),
		"systems": out_sys,
	}


func from_dict(d: Dictionary) -> void:
	var loaded_seed: int = int(d.get("seed", 1))
	seed = loaded_seed
	current_room_id = StringName(str(d.get("current_room", "storage")))
	systems.clear()
	SystemBootstrap.build(self, loaded_seed)
	var saved_systems: Dictionary = d.get("systems", {}) as Dictionary
	for k: Variant in saved_systems.keys():
		var sys_key: StringName = StringName(str(k))
		if systems.has(sys_key):
			var obj: RefCounted = systems[sys_key] as RefCounted
			if obj != null and obj.has_method("from_dict"):
				obj.call("from_dict", saved_systems[k] as Dictionary)
		else:
			push_warning("GameState: unknown system key %s ignored" % str(k))
