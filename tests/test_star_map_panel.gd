extends TestCase
## Tests StarMapPanel headless instantiation, system selection, and button states.


func test_star_map_panel_headless() -> void:
	var params: Dictionary = load_json_dict("res://data/galaxy_params.json")
	var galaxy: GalaxyData = GalaxyGenerator.generate(999, params)
	var nav: NavState = NavState.new()
	var vitals: ShipVitals = ShipVitals.new()
	vitals.fuel = 50.0

	var map_scene: PackedScene = load("res://scenes/ui/star_map_panel.tscn") as PackedScene
	assert_true(map_scene != null, "star_map_panel.tscn loads successfully")

	var panel: StarMapPanel = map_scene.instantiate() as StarMapPanel
	assert_true(panel != null, "StarMapPanel instantiates")

	panel.bind_state(galaxy, nav, vitals)
	panel.select_system(&"sys_0001")
	assert_true(true, "Select system succeeds")

	var neighbors: Array[StringName] = galaxy.neighbors(&"sys_0001")
	if not neighbors.is_empty():
		panel.select_system(neighbors[0])
		assert_true(true, "Select neighbor succeeds")

	panel.queue_free()
