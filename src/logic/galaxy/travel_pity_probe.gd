class_name TravelPityProbe
extends PityProbe
## Evaluates jump fuel deadlock in current star system.
## Note: can_buy_fuel_here remains false until Fase 13 (Space Markets).


func update_cheapest_jump(galaxy: GalaxyData, nav: NavState, crew_count: int = 1, jump_cfg: Dictionary = {}) -> float:
	can_buy_fuel_here = false # Fase 13 will activate this when market stations exist
	if galaxy == null or nav == null:
		cheapest_jump_cost = {"fuel": 0.0}
		return 0.0

	var neighbors: Array[StringName] = galaxy.neighbors(nav.current_system)
	if neighbors.is_empty():
		cheapest_jump_cost = {"fuel": 0.0}
		return 0.0

	var base_fuel: float = float(jump_cfg.get("base_fuel_per_ly", 0.25))
	var crew_factor: float = float(jump_cfg.get("crew_fuel_factor", 0.5))

	var min_cost: float = INF
	for n_id: StringName in neighbors:
		var dist: float = galaxy.lane_length(nav.current_system, n_id)
		var cost: float = dist * base_fuel + float(crew_count) * crew_factor
		if cost < min_cost:
			min_cost = cost

	if min_cost == INF:
		min_cost = 0.0
	cheapest_jump_cost = {"fuel": min_cost}
	return min_cost


func evaluate_travel_deadlock(vitals: ShipVitals, min_jump_fuel: float) -> bool:
	if vitals == null:
		return false
	if vitals.fuel < min_jump_fuel and not has_fuel_source and not can_buy_fuel_here:
		return true
	return false
