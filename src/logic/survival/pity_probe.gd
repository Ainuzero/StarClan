class_name PityProbe
extends RefCounted
## Base anti-deadlock probe extended by CargoPityProbe in Fase 06.

var has_fuel_source: bool = false
var has_oxygen_source: bool = false
var has_hull_source: bool = false
var can_buy_fuel_here: bool = false
var cheapest_jump_cost: Dictionary = {"fuel": 0}


func evaluate(vitals: ShipVitals) -> Array[StringName]:
	var rescues: Array[StringName] = []
	if vitals == null:
		return rescues
	if vitals.fuel <= 0.0 and not has_fuel_source and not can_buy_fuel_here:
		rescues.append(&"fuel_tow")
	if vitals.oxygen <= 0.0 and not has_oxygen_source:
		rescues.append(&"oxygen_cache")
	if vitals.hull <= 0.0 and not has_hull_source:
		rescues.append(&"hull_patch")
	return rescues
