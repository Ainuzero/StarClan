class_name TravelService
extends RefCounted
## Hyperspace jump planning and execution service.


static func get_jump_config() -> Dictionary:
	if DataDB != null:
		var jump_config: Variant = DataDB.balance(&"jump", {})
		if jump_config is Dictionary:
			return jump_config as Dictionary
	if FileAccess.file_exists("res://data/balance.json"):
		var f: FileAccess = FileAccess.open("res://data/balance.json", FileAccess.READ)
		if f != null:
			var txt: String = f.get_as_text()
			f.close()
			var parsed: Variant = JSON.parse_string(txt)
			if parsed is Dictionary and (parsed as Dictionary).has("jump"):
				return (parsed as Dictionary)["jump"] as Dictionary
	return {
		"base_fuel_per_ly": 0.25,
		"crew_fuel_factor": 0.5,
		"base_oxygen_per_jump": 2.0,
		"crew_oxygen_factor": 0.5,
		"minutes_per_unit": 1.2
	}


static func plan(
	galaxy: GalaxyData,
	nav: NavState,
	to_id: StringName,
	vitals: ShipVitals,
	crew_count: int = 1,
	jump_cfg: Dictionary = {}
) -> Dictionary:
	if galaxy == null or nav == null:
		return {
			"ok": false,
			"reason": &"invalid_state",
			"fuel": 0.0,
			"oxygen": 0.0,
			"minutes": 0,
			"distance": 0.0
		}

	var neighbors: Array[StringName] = galaxy.neighbors(nav.current_system)
	if not neighbors.has(to_id):
		return {
			"ok": false,
			"reason": &"not_neighbor",
			"fuel": 0.0,
			"oxygen": 0.0,
			"minutes": 0,
			"distance": 0.0
		}

	var cfg: Dictionary = jump_cfg if not jump_cfg.is_empty() else get_jump_config()
	var dist: float = galaxy.lane_length(nav.current_system, to_id)
	var base_fuel: float = float(cfg.get("base_fuel_per_ly", 0.25))
	var crew_fuel: float = float(cfg.get("crew_fuel_factor", 0.5))
	var fuel_cost: float = dist * base_fuel + float(crew_count) * crew_fuel

	var base_o2: float = float(cfg.get("base_oxygen_per_jump", 2.0))
	var crew_o2: float = float(cfg.get("crew_oxygen_factor", 0.5))
	var o2_cost: float = base_o2 + float(crew_count) * crew_o2

	var min_per_u: float = float(cfg.get("minutes_per_unit", 1.2))
	var minutes: int = int(round(dist * min_per_u))

	if vitals != null and vitals.fuel < fuel_cost:
		return {
			"ok": false,
			"reason": &"insufficient_fuel",
			"fuel": fuel_cost,
			"oxygen": o2_cost,
			"minutes": minutes,
			"distance": dist
		}

	if vitals != null and vitals.oxygen < o2_cost:
		return {
			"ok": false,
			"reason": &"insufficient_oxygen",
			"fuel": fuel_cost,
			"oxygen": o2_cost,
			"minutes": minutes,
			"distance": dist
		}

	return {
		"ok": true,
		"reason": &"",
		"fuel": fuel_cost,
		"oxygen": o2_cost,
		"minutes": minutes,
		"distance": dist
	}


static func jump(
	galaxy: GalaxyData,
	nav: NavState,
	vitals: ShipVitals,
	to_id: StringName,
	crew_count: int = 1,
	jump_cfg: Dictionary = {}
) -> Dictionary:
	var plan_res: Dictionary = plan(galaxy, nav, to_id, vitals, crew_count, jump_cfg)
	if not bool(plan_res.get("ok", false)):
		var r_reason: StringName = plan_res.get("reason", &"") as StringName
		var pity_avail: bool = (r_reason == &"insufficient_fuel")
		plan_res["pity_available"] = pity_avail
		return plan_res

	# Success: deduct vitals
	var fuel_consumed: float = float(plan_res.get("fuel", 0.0))
	var o2_consumed: float = float(plan_res.get("oxygen", 0.0))
	if vitals != null:
		vitals.add(&"fuel", -fuel_consumed)
		vitals.add(&"oxygen", -o2_consumed)

	var from_id: StringName = nav.current_system
	var first_visit: bool = not nav.is_visited(to_id)
	nav.current_system = to_id
	nav.mark_visited(to_id)
	nav.orbit_planet = &""

	var travel_min: int = int(plan_res.get("minutes", 0))
	if TimeSystem != null:
		TimeSystem.advance_minutes(travel_min)

	if EventBus != null:
		EventBus.system_arrived.emit(to_id, first_visit)
		EventBus.jump_completed.emit(from_id, to_id)

	plan_res["from"] = from_id
	plan_res["to"] = to_id
	plan_res["first_visit"] = first_visit
	return plan_res
