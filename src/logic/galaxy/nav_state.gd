class_name NavState
extends RefCounted
## Navigation state tracker (save key "nav").

var current_system: StringName = &"sys_0001"
var orbit_planet: StringName = &""
var visited: Dictionary = {} # StringName -> bool
var scanned: Dictionary = {} # StringName -> bool
var arrival_day: int = 1


func _init() -> void:
	visited[&"sys_0001"] = true


func is_visited(system_id: StringName) -> bool:
	return bool(visited.get(system_id, false))


func is_scanned(system_id: StringName) -> bool:
	return bool(scanned.get(system_id, false))


func mark_visited(system_id: StringName) -> void:
	visited[system_id] = true


func mark_scanned(system_id: StringName) -> void:
	scanned[system_id] = true


func is_visible(system_id: StringName, galaxy: GalaxyData) -> bool:
	if is_visited(system_id) or is_scanned(system_id):
		return true
	if galaxy == null:
		return false
	var neighbors: Array[StringName] = galaxy.neighbors(system_id)
	for n_id: StringName in neighbors:
		if is_visited(n_id):
			return true
	return false


func to_dict() -> Dictionary:
	var vis_arr: Array[String] = []
	for k: Variant in visited.keys():
		if bool(visited[k]):
			vis_arr.append(String(k))
	var scn_arr: Array[String] = []
	for k: Variant in scanned.keys():
		if bool(scanned[k]):
			scn_arr.append(String(k))

	return {
		"current_system": String(current_system),
		"orbit_planet": String(orbit_planet),
		"visited": vis_arr,
		"scanned": scn_arr,
		"arrival_day": arrival_day
	}


func from_dict(d: Dictionary) -> void:
	current_system = StringName(str(d.get("current_system", "sys_0001")))
	orbit_planet = StringName(str(d.get("orbit_planet", "")))
	arrival_day = int(d.get("arrival_day", 1))

	visited.clear()
	var vis_raw: Variant = d.get("visited", [])
	if vis_raw is Array:
		for item: Variant in (vis_raw as Array):
			visited[StringName(str(item))] = true
	elif vis_raw is Dictionary:
		for k: Variant in (vis_raw as Dictionary).keys():
			visited[StringName(str(k))] = true

	scanned.clear()
	var scn_raw: Variant = d.get("scanned", [])
	if scn_raw is Array:
		for item: Variant in (scn_raw as Array):
			scanned[StringName(str(item))] = true
	elif scn_raw is Dictionary:
		for k: Variant in (scn_raw as Dictionary).keys():
			scanned[StringName(str(k))] = true
