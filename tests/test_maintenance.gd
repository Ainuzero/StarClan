extends TestCase
## Verifies maintenance service (repair hull, refill O2 & fuel using cargo items).


func test_maintenance_service() -> void:
	var items: Dictionary = ItemDef.load_catalog(load_json_dict("res://data/items.json"))
	var cargo: CargoGrid = CargoGrid.new(8, 6, items)
	var vitals: ShipVitals = ShipVitals.new()

	vitals.add(&"hull", -30.0)
	vitals.add(&"oxygen", -40.0)
	vitals.add(&"fuel", -50.0)

	cargo.add_item(&"patch_lambung", 2)
	cargo.add_item(&"tabung_oksigen", 2)
	cargo.add_item(&"sel_fuel_kecil", 2)

	var config: Dictionary = {"stamina_per_action": 0, "minutes_per_action": 0}
	var repair: Dictionary = MaintenanceService.apply(
		&"hull", &"patch_lambung", 1, vitals, cargo, null, config
	)
	assert_true(bool(repair.get("ok", false)), "Repair hull succeeds with patch_lambung")
	assert_eq(cargo.count(&"patch_lambung"), 1, "One patch consumed")

	var oxygen: Dictionary = MaintenanceService.apply(
		&"oxygen", &"tabung_oksigen", 1, vitals, cargo, null, config
	)
	assert_true(bool(oxygen.get("ok", false)), "Refill oxygen succeeds with tabung_oksigen")

	var fuel: Dictionary = MaintenanceService.apply(
		&"fuel", &"sel_fuel_kecil", 1, vitals, cargo, null, config
	)
	assert_true(bool(fuel.get("ok", false)), "Refill fuel succeeds with sel_fuel_kecil")
