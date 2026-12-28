class_name ShipUpgrades
extends RefCounted
## Tracks purchased ship upgrade levels (save key "ship_upgrades").

var levels: Dictionary = {}


func get_level(upgrade_id: StringName) -> int:
	return int(levels.get(String(upgrade_id), 0))


func set_level(upgrade_id: StringName, level: int) -> void:
	levels[String(upgrade_id)] = maxi(0, level)


func installed_upgrades() -> Array[StringName]:
	var installed: Array[StringName] = []
	for upgrade_id: String in levels:
		if int(levels[upgrade_id]) > 0:
			installed.append(StringName(upgrade_id))
	installed.sort()
	return installed


func housing_bonus() -> int:
	var total: int = 0
	for uid: String in levels.keys():
		var lv: int = int(levels[uid])
		if lv > 0 and uid.begins_with("kabin_tambahan"):
			total += lv * 2
	return total


func radar_bonus() -> int:
	var total: int = 0
	for uid: String in levels.keys():
		var lv: int = int(levels[uid])
		if lv > 0 and uid.begins_with("pemindai_kapal"):
			total += lv
	return total


func oxygen_drain_multiplier() -> float:
	var mult: float = 1.0
	if get_level(&"life_support_2") > 0:
		return 0.70
	if get_level(&"life_support_1") > 0:
		return 0.85
	return mult


func jump_fuel_multiplier() -> float:
	if get_level(&"engine_2") > 0:
		return 0.70
	if get_level(&"engine_1") > 0:
		return 0.85
	return 1.0


func total_fuel_max_bonus() -> float:
	var bonus: float = 0.0
	if get_level(&"reactor_1") > 0:
		bonus += 20.0
	if get_level(&"reactor_2") > 0:
		bonus += 40.0
	return bonus


func total_hull_max_bonus() -> float:
	var bonus: float = 0.0
	if get_level(&"hull_plating_1") > 0:
		bonus += 20.0
	if get_level(&"hull_plating_2") > 0:
		bonus += 40.0
	return bonus


func to_dict() -> Dictionary:
	return {"levels": levels.duplicate(true)}


func from_dict(d: Dictionary) -> void:
	levels = (d.get("levels", {}) as Dictionary).duplicate(true)
