extends TestCase
## Tests TravelPityProbe fuel deadlock calculation and cheapest jump identification.


func test_travel_pity_probe() -> void:
	var params: Dictionary = load_json_dict("res://data/galaxy_params.json")
	var galaxy: GalaxyData = GalaxyGenerator.generate(555, params)
	var nav: NavState = NavState.new()
	var vitals: ShipVitals = ShipVitals.new()
	var probe: TravelPityProbe = TravelPityProbe.new()

	var min_jump_fuel: float = probe.update_cheapest_jump(galaxy, nav, 1)
	assert_true(min_jump_fuel > 0.0, "Cheapest jump fuel > 0")
	assert_eq(probe.can_buy_fuel_here, false, "can_buy_fuel_here remains false until Fase 13")

	vitals.fuel = min_jump_fuel + 10.0
	assert_false(probe.evaluate_travel_deadlock(vitals, min_jump_fuel), "No deadlock when fuel >= min_jump")

	vitals.fuel = min_jump_fuel - 1.0
	assert_true(probe.evaluate_travel_deadlock(vitals, min_jump_fuel), "Deadlock triggered when fuel < min_jump")
