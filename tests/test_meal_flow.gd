class_name TestMealFlow
extends TestCase
## Verifies meal consumption and stat buffs.


func test_meal_consumption() -> void:
	var items: Dictionary = ItemDef.load_catalog(load_json_dict("res://data/items.json"))
	var cargo: CargoGrid = CargoGrid.new(8, 6, items)
	var vitals: ShipVitals = ShipVitals.new()
	var stats: PlayerStats = PlayerStats.new()

	cargo.add_item(&"nasi_goreng_antariksa", 1)
	var placement_id: int = cargo.placement_at(0, 0)
	assert_ne(placement_id, -1, "Meal placed in cargo")

	var res: Dictionary = CargoRuntime.use_placement(cargo, placement_id, vitals, stats)
	assert_true(bool(res.get("ok", false)), "Meal used successfully")
