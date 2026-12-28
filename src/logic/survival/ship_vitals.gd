class_name ShipVitals
extends RefCounted
## Pure Saber S-STR01 vitals manager (save key "vitals").

var fuel: float = 80.0
var fuel_max: float = 100.0
var oxygen: float = 90.0
var oxygen_max: float = 100.0
var hull: float = 100.0
var hull_max: float = 100.0


func add(key: StringName, delta: float) -> float:
	match key:
		&"fuel":
			fuel = clampf(fuel + delta, 0.0, fuel_max)
			return fuel
		&"oxygen":
			oxygen = clampf(oxygen + delta, 0.0, oxygen_max)
			return oxygen
		&"hull":
			hull = clampf(hull + delta, 0.0, hull_max)
			return hull
	return 0.0


func get_vital(key: StringName) -> float:
	match key:
		&"fuel":
			return fuel
		&"oxygen":
			return oxygen
		&"hull":
			return hull
	return 0.0


func get_max(key: StringName) -> float:
	match key:
		&"fuel":
			return fuel_max
		&"oxygen":
			return oxygen_max
		&"hull":
			return hull_max
	return 0.0


func to_dict() -> Dictionary:
	return {
		"fuel": fuel,
		"fuel_max": fuel_max,
		"oxygen": oxygen,
		"oxygen_max": oxygen_max,
		"hull": hull,
		"hull_max": hull_max,
	}


func from_dict(d: Dictionary) -> void:
	fuel_max = maxf(1.0, float(d.get("fuel_max", 100.0)))
	oxygen_max = maxf(1.0, float(d.get("oxygen_max", 100.0)))
	hull_max = maxf(1.0, float(d.get("hull_max", 100.0)))
	fuel = clampf(float(d.get("fuel", 80.0)), 0.0, fuel_max)
	oxygen = clampf(float(d.get("oxygen", 90.0)), 0.0, oxygen_max)
	hull = clampf(float(d.get("hull", 100.0)), 0.0, hull_max)
