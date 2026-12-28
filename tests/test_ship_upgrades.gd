extends TestCase
## Verifies ship upgrades loading and upgrading service.


func test_ship_upgrades_service() -> void:
	var upgrades: ShipUpgrades = ShipUpgrades.new()
	assert_eq(upgrades.get_level(&"cargo_1"), 0, "Cargo upgrade starts unpurchased")
	var catalog: Dictionary = ShipUpgradeService.get_catalog()
	assert_eq(int((catalog["cargo_1"] as Dictionary).get("max_level", 0)), 1, "Cargo upgrade has one tier")

	var items: Dictionary = ItemDef.load_catalog(load_json_dict("res://data/items.json"))
	var cargo: CargoGrid = CargoGrid.new(8, 6, items)
	cargo.add_item(&"pelat_lambung", 2)
	cargo.add_item(&"sirkuit", 1)
	var flags: FlagStore = FlagStore.new()
	flags.add_counter(&"credits", 200)

	var res: Dictionary = ShipUpgradeService.apply_upgrade(
		&"cargo_1", upgrades, cargo, flags.get_counter(&"credits"), null, flags
	)
	assert_true(bool(res.get("ok", false)), "Cargo upgrade succeeds with materials")
	assert_eq(upgrades.get_level(&"cargo_1"), 1, "Cargo upgrade is recorded")
	assert_eq(flags.get_counter(&"credits"), 0, "Upgrade credits are deducted")
	assert_eq(cargo.count(&"pelat_lambung"), 0, "Upgrade materials are consumed")
