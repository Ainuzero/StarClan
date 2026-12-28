extends TestCase
## Verifies CargoPityProbe detects direct fuel/o2/repair OR craftable materials and integrates with DayRunner.


func test_cargo_pity_probe_and_day_runner() -> void:
	var items: Dictionary = ItemDef.load_catalog(load_json_dict("res://data/items.json"))
	var recipes: Dictionary = RecipeDef.load_catalog(load_json_dict("res://data/recipes.json"))
	var cargo: CargoGrid = CargoGrid.new(8, 6, items)
	var stats: PlayerStats = PlayerStats.new()
	var flags: FlagStore = FlagStore.new()
	var crafting: CraftingService = CraftingService.new(recipes, items)

	var empty_probe: CargoPityProbe = CargoPityProbe.inspect(cargo, crafting, stats, flags)
	assert_false(empty_probe.has_fuel_source, "Empty cargo has no fuel source")
	assert_false(empty_probe.has_oxygen_source, "Empty cargo has no oxygen source")
	assert_false(empty_probe.has_hull_source, "Empty cargo has no hull source")

	# Add raw ingredients for sel_fuel_kecil (2x hidrogen_mentah + 1x katalis) -> craftable!
	cargo.add_item(&"hidrogen_mentah", 2)
	cargo.add_item(&"katalis", 1)
	var craft_probe: CargoPityProbe = CargoPityProbe.inspect(cargo, crafting, stats, flags)
	assert_true(craft_probe.has_fuel_source, "Craftable fuel ingredients mark has_fuel_source=true")
	assert_false(craft_probe.has_oxygen_source, "Still no oxygen source")

	# Integrate with DayRunner
	var vitals: ShipVitals = ShipVitals.new()
	vitals.fuel = 0.0
	vitals.oxygen = 0.0
	vitals.hull = 0.0
	var state_bundle: Dictionary = {
		"cargo": cargo,
		"player_stats": stats,
		"flags": flags,
		"crafting": crafting,
	}
	var day_res: Dictionary = DayRunner.run(state_bundle, vitals, stats, 1)
	var rescues: Array[StringName] = day_res["rescues"] as Array[StringName]
	assert_false(rescues.has(&"fuel_tow"), "No fuel tow when fuel can be crafted from cargo")
	assert_true(rescues.has(&"oxygen_cache"), "Oxygen rescue applied when no oxygen source in cargo")
	assert_true(rescues.has(&"hull_patch"), "Hull rescue applied when no repair source in cargo")
	assert_true(vitals.oxygen > 0.0 and vitals.hull > 0.0, "Vitals restored by Pity via DayRunner")
