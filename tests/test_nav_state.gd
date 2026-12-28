extends TestCase
## Tests NavState fog-of-war, visited/scanned tracking, and serialization.


func test_nav_state_fog_and_serde() -> void:
	var params: Dictionary = load_json_dict("res://data/galaxy_params.json")
	var galaxy: GalaxyData = GalaxyGenerator.generate(888, params)
	var nav: NavState = NavState.new()

	assert_eq(nav.current_system, &"sys_0001", "Start system is sys_0001")
	assert_true(nav.is_visited(&"sys_0001"), "sys_0001 initially visited")
	assert_true(nav.is_visible(&"sys_0001", galaxy), "Visited system is visible")

	var neighbors: Array[StringName] = galaxy.neighbors(&"sys_0001")
	assert_true(neighbors.size() > 0, "Neighbors exist")
	var n1: StringName = neighbors[0]
	assert_true(nav.is_visible(n1, galaxy), "Neighbor of visited system is visible through fog")

	# Pick system far away not connected to Kejora
	var far_sys_id: StringName = &""
	for s_node: StarSystemData in galaxy.all_systems():
		if s_node.id != &"sys_0001" and not neighbors.has(s_node.id):
			far_sys_id = s_node.id
			break

	if not far_sys_id.is_empty():
		assert_false(nav.is_visible(far_sys_id, galaxy), "Unexplored far system invisible in fog")
		nav.mark_scanned(far_sys_id)
		assert_true(nav.is_visible(far_sys_id, galaxy), "Scanned system becomes visible in fog")

	# Serialization test
	var d: Dictionary = nav.to_dict()
	var nav_restored: NavState = NavState.new()
	nav_restored.from_dict(d)
	assert_eq(nav_restored.current_system, nav.current_system, "current_system preserved")
	assert_true(nav_restored.is_visited(&"sys_0001"), "visited preserved")
	if not far_sys_id.is_empty():
		assert_true(nav_restored.is_scanned(far_sys_id), "scanned preserved")
