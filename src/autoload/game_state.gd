extends Node
# GameState: var seed: int; var systems: Dictionary[StringName, RefCounted].
#   register_system(key, obj); get_system(key); has_system(key); new_game(seed)
#   (hapus sistem lama, SystemBootstrap.build(self, seed), emit EventBus.game_started)
#   to_dict() -> {"seed":..,"systems":{key:obj.to_dict()}}; from_dict(d) bangun ulang via SystemBootstrap.
# Syarat objek sistem: to_dict() -> Dictionary dan from_dict(d: Dictionary) -> void.

var seed: int = 0
var systems: Dictionary = {}  # StringName -> RefCounted


func register_system(key: StringName, obj: RefCounted) -> void:
	systems[key] = obj


func get_system(key: StringName) -> RefCounted:
	if not systems.has(key):
		push_error("GameState: sistem tak terdaftar: " + str(key))
		return null
	return systems[key]


func has_system(key: StringName) -> bool:
	return systems.has(key)


func new_game(new_seed: int) -> void:
	seed = new_seed
	systems.clear()
	SystemBootstrap.build(self, new_seed)
	if EventBus != null:
		EventBus.game_started.emit(new_seed)


func to_dict() -> Dictionary:
	var systems_out: Dictionary = {}
	for key: Variant in systems.keys():
		var obj: RefCounted = systems[key]
		if obj != null and obj.has_method("to_dict"):
			systems_out[StringName(str(key))] = obj.to_dict()
		else:
			push_warning("GameState: sistem '%s' tanpa to_dict()" % str(key))
	return {"seed": seed, "systems": systems_out}


func from_dict(d: Dictionary) -> void:
	seed = int(d.get("seed", 0))
	systems.clear()
	SystemBootstrap.build(self, seed)
	var systems_data: Dictionary = d.get("systems", {})
	for key: Variant in systems_data.keys():
		var obj: RefCounted = systems.get(StringName(str(key)))
		if obj == null:
			push_warning("GameState: sistem tak dikenal diabaikan: %s" % str(key))
			continue
		if obj.has_method("from_dict"):
			obj.from_dict(systems_data[key])
		else:
			push_warning("GameState: sistem '%s' tanpa from_dict()" % str(key))
