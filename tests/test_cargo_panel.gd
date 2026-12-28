extends TestCase
## Headless UI test instantiating CargoPanel, verifying tap-pick-tap-place move and FuzzyFinder search filter.


func test_cargo_panel_tap_move_and_search() -> void:
	var items: Dictionary = ItemDef.load_catalog(load_json_dict("res://data/items.json"))
	var cargo: CargoGrid = CargoGrid.new(8, 6, items)
	var pid_rice: int = cargo.place(&"nasi_goreng_antariksa", 1, 0, 0)
	cargo.place(&"pelat_lambung", 1, 2, 0)
	assert_true(pid_rice > 0)

	var scene: PackedScene = load("res://scenes/ui/cargo_panel.tscn") as PackedScene
	assert_true(scene != null, "cargo_panel.tscn loads")
	var panel: CargoPanel = scene.instantiate() as CargoPanel
	var tree_root: Window = (Engine.get_main_loop() as SceneTree).root
	tree_root.add_child(panel)
	panel.bind_state(cargo, ShipVitals.new(), PlayerStats.new())

	# Tap-pick at (0,0), enter move mode, tap destination (4,3)
	panel.tap_cell(0, 0)
	panel.tap_cell(0, 0)
	panel.tap_cell(4, 3)
	var moved_p: Dictionary = cargo.get_placement(pid_rice)
	assert_eq(int(moved_p["x"]), 4, "Item moved to x=4 via tap-pick-tap-place")
	assert_eq(int(moved_p["y"]), 3, "Item moved to y=3 via tap-pick-tap-place")

	# Search filter via FuzzyFinder
	panel.set_search_query("nasi gorng")
	var filtered: Array[int] = panel.get_filtered_placement_ids()
	assert_eq(filtered.size(), 1, "Search filters down to matching item")
	assert_eq(filtered[0], pid_rice, "Filtered item is nasi_goreng_antariksa")

	panel.queue_free()
