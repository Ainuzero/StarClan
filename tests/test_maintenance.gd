extends TestCase
## Verifies maintenance service (repair hull, refill O2 & fuel using cargo items).


func test_maintenance_service() -> void:
	var items: Dictionary = ItemDef.load_catalog(load_json_dict("res://data/items.json"))
	var cargo: CargoGrid = CargoGrid.new(8, 6, items)
	var vitals: ShipVitals = ShipVitals.new()

	vitals.damage("hull", 30.0)
	vitals.consume("oxygen", 40.0)
	vitals.consume("fuel", 50.0)

	cargo.add_item(&"patch_lambung", 2)
	cargo.add_item(&"tabung_oksigen", 2)
	cargo.add_item(&"sel_fuel_kecil", 2)

	var repair_ok: bool = MaintenanceService.repair_hull(vitals, cargo)
	assert_true(repair_ok, "Repair hull succeeds with patch_lambung")
	assert_eq(cargo.count(&"patch_lambung"), 1, "One patch consumed")

	var o2_ok: bool = MaintenanceService.refill_oxygen(vitals, cargo)
	assert_true(o2_ok, "Refill oxygen succeeds with tabung_oksigen")

	var fuel_ok: bool = MaintenanceService.refill_fuel(vitals, cargo)
	assert_true(fuel_ok, "Refill fuel succeeds with sel_fuel_kecil")
