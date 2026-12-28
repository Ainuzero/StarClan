extends TestCase
## Tests TravelService planning, resource deduction, time advancing, and pity availability.


func test_travel_planning_and_jump() -> void:
	var params: Dictionary = load_json_dict("res://data/galaxy_params.json")
	var galaxy: GalaxyData = GalaxyGenerator.generate(12345, params)
	var nav: NavState = NavState.new()
	var vitals: ShipVitals = ShipVitals.new()
	vitals.fuel = 80.0
	vitals.oxygen = 90.0

	var neighbors: Array[StringName] = galaxy.neighbors(&"sys_0001")
	assert_true(neighbors.size() >= 3, "Kejora has >= 3 neighbors")
	var target_id: StringName = neighbors[0]

	# 1. Non-neighbor jump fails
	var non_neighbor_id: StringName = &"sys_0100"
	if not neighbors.has(non_neighbor_id):
		var reject_plan: Dictionary = TravelService.plan(galaxy, nav, non_neighbor_id, vitals, 1)
		assert_false(bool(reject_plan["ok"]), "Cannot plan jump to non-neighbor")
		assert_eq(reject_plan["reason"], &"not_neighbor", "Reason is not_neighbor")

	# 2. Plan valid neighbor
	var plan_res: Dictionary = TravelService.plan(galaxy, nav, target_id, vitals, 1)
	assert_true(bool(plan_res["ok"]), "Neighbor jump plan ok")
	assert_true(float(plan_res["fuel"]) > 0.0, "Fuel cost > 0")
	assert_true(float(plan_res["oxygen"]) > 0.0, "Oxygen cost > 0")
	assert_true(int(plan_res["minutes"]) > 0, "Travel minutes > 0")

	# 3. Successful jump
	var fuel_before: float = vitals.fuel
	var o2_before: float = vitals.oxygen
	var jump_res: Dictionary = TravelService.jump(galaxy, nav, vitals, target_id, 1)
	assert_true(bool(jump_res["ok"]), "Jump succeeds")
	assert_eq(nav.current_system, target_id, "Nav current system updated")
	assert_true(nav.is_visited(target_id), "Target system marked as visited")
	assert_true(vitals.fuel < fuel_before, "Fuel deducted")
	assert_true(vitals.oxygen < o2_before, "Oxygen deducted")

	# 4. Insufficient fuel check and pity availability
	vitals.fuel = 0.5
	var next_neighbors: Array[StringName] = galaxy.neighbors(nav.current_system)
	var next_target: StringName = next_neighbors[0]
	var fail_jump: Dictionary = TravelService.jump(galaxy, nav, vitals, next_target, 1)
	assert_false(bool(fail_jump["ok"]), "Jump fails on low fuel")
	assert_eq(fail_jump["reason"], &"insufficient_fuel", "Reason is insufficient_fuel")
	assert_true(bool(fail_jump.get("pity_available", false)), "Pity available on insufficient fuel")
