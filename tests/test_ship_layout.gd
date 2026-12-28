extends TestCase
## Verifies the complete ship layout and its traversable room graph.


func test_ship_layout_contract() -> void:
	var map_config: Dictionary = DataDB.balance(&"ship_map", {}) as Dictionary
	var layout: ShipLayout = ShipLayout.new()
	layout.load_data({
		"width": int(map_config.get("width", 0)),
		"height": int(map_config.get("height", 0)),
		"rows": _table_rows(DataDB.table(&"ship_layout")),
	}, {
		"rows": _table_rows(DataDB.table(&"ship_doors")),
	}, {
		"rows": _table_rows(DataDB.table(&"interactables")),
	})
	assert_eq(layout.validate().size(), 0, "All rooms, doors, and props must be valid")
	assert_eq(layout.room_ids().size(), 10, "Saber has ten rooms")
	assert_eq(layout.doors.size(), 9, "Saber keeps the documented nine-door graph")
	assert_eq(layout.path(&"ruang_mesin", &"kokpit").size(), 4, "Engine connects to the cockpit")
	assert_eq(layout.room_at(Vector2i(59, 9)), &"kokpit", "Default spawn is in the cockpit")


func _table_rows(table_data: Dictionary) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for value: Variant in table_data.values():
		if value is Dictionary:
			rows.append(value as Dictionary)
	return rows
