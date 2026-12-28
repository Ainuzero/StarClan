extends TestCase
## Verifies ship upgrades loading and upgrading service.


func test_ship_upgrades_service() -> void:
	var raw: Dictionary = load_json_dict("res://data/ship_upgrades.json")
	var upgrades: ShipUpgrades = ShipUpgrades.new(raw)
	assert_eq(upgrades.get_level(&"cargo"), 1, "Initial cargo level is 1")
	assert_eq(upgrades.get_max_level(&"cargo"), 3, "Max cargo level is 3")

	var items: Dictionary = ItemDef.load_catalog(load_json_dict("res://data/items.json"))
	var cargo: CargoGrid = CargoGrid.new(8, 6, items)
	cargo.add_item(&"pelat_lambung", 5)
	cargo.add_item(&"komponen_mesin", 5)

	var res: Dictionary = ShipUpgradeService.apply_upgrade(&"cargo", upgrades, cargo)
	assert_true(bool(res.get("ok", false)), "Cargo upgrade succeeds with materials")
	assert_eq(upgrades.get_level(&"cargo"), 2, "Cargo upgraded to level 2")
