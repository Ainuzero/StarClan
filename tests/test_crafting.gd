extends TestCase
## Verifies all >=35 recipes in data/recipes.json, atomic cargo_full safety, skill/unlock gates, and FuzzyFinder search.

var _items: Dictionary = {}
var _recipes: Dictionary = {}
var _cfg: Dictionary = {}


func setup() -> void:
	_items = ItemDef.load_catalog(load_json_dict("res://data/items.json"))
	_recipes = RecipeDef.load_catalog(load_json_dict("res://data/recipes.json"))
	var bal: Dictionary = load_json_dict("res://data/balance.json")
	_cfg = bal.get("crafting", {}) as Dictionary


func test_every_recipe_craftable_at_correct_station() -> void:
	assert_true(_recipes.size() >= 35, "Expected >= 35 recipes, got %d" % _recipes.size())
	var service: CraftingService = CraftingService.new(_recipes, _items, _cfg)

	for rid: StringName in service.recipe_ids():
		var r: RecipeDef = service.get_recipe(rid)
		var cargo: CargoGrid = CargoGrid.new(10, 8, _items)
		var stats: PlayerStats = PlayerStats.new()
		stats.set_skill_level(r.skill_name, maxi(r.skill_level, 3))
		var flags: FlagStore = FlagStore.new()
		if not r.unlock_flag.is_empty():
			flags.set_flag(r.unlock_flag)

		for inp: Dictionary in r.inputs:
			var left: int = cargo.add_item(inp["item"] as StringName, int(inp["qty"]))
			assert_eq(left, 0, "Inputs fit for recipe %s" % String(rid))

		var res: Dictionary = service.craft(rid, cargo, stats, flags, r.station, 1, true)
		assert_true(bool(res.get("ok", false)), "Recipe %s craft failed: %s" % [String(rid), str(res.get("reason"))])
		for out_e: Dictionary in r.outputs:
			assert_true(cargo.has(out_e["item"] as StringName, int(out_e["qty"])), "Output missing for %s" % String(rid))


func test_atomic_cargo_full_skill_low_locked_and_station_search() -> void:
	var service: CraftingService = CraftingService.new(_recipes, _items, _cfg)
	var flags: FlagStore = FlagStore.new()
	var stats: PlayerStats = PlayerStats.new()
	var cargo: CargoGrid = CargoGrid.new(8, 6, _items)

	# Locked check (cincin_bintang)
	cargo.add_item(&"titanium", 1)
	cargo.add_item(&"mineral_langka", 1)
	cargo.add_item(&"kristal_energi", 1)
	stats.set_skill_level(&"engineering", 2)
	var lock_chk: Dictionary = service.can_craft(&"craft_cincin_bintang", cargo, stats, flags, &"bangku_upgrade")
	assert_eq(lock_chk["reason"], &"locked", "cincin_bintang locked initially")

	# Skill low check (perisai_dasar requires engineering Lv 3)
	stats.set_skill_level(&"engineering", 1)
	cargo.add_item(&"pelat_lambung", 2)
	cargo.add_item(&"sirkuit", 1)
	var low_chk: Dictionary = service.can_craft(&"craft_perisai_dasar", cargo, stats, flags, &"bangku_upgrade")
	assert_eq(low_chk["reason"], &"skill_low", "perisai_dasar rejects Lv 1 engineering")

	# Atomic cargo_full: craft_komponen_mesin needs 2x besi (1x1), 1x titanium (1x1), 1x kabel (1x1) -> output 2x1
	var tight: CargoGrid = CargoGrid.new(2, 2, _items)
	tight.place(&"besi", 2, 0, 0)
	tight.place(&"titanium", 1, 1, 0)
	tight.place(&"kabel", 1, 0, 1)
	# Occupy remaining cell (1,1) with scrap so output 2x1 cannot fit even after inputs freed? Wait:
	# Removing besi(0,0), titanium(1,0), kabel(0,1) frees row0! Instead keep stack of besi=4 so besi(0,0) stays occupied,
	# titanium=2 stays at (1,0), kabel=2 stays at (0,1), scrap at (1,1) -> ALL 4 cells remain occupied!
	tight.add_item(&"besi", 2)
	tight.add_item(&"titanium", 1)
	tight.add_item(&"kabel", 1)
	tight.place(&"scrap", 1, 1, 1)
	stats.set_skill_level(&"engineering", 2)
	var xp_before: int = stats.get_skill_xp(&"engineering")
	var full_res: Dictionary = service.craft(&"craft_komponen_mesin", tight, stats, flags, &"bangku_mesin")
	assert_false(bool(full_res["ok"]), "Craft fails when cargo_full")
	assert_eq(full_res["reason"], &"cargo_full", "Reason is cargo_full")
	assert_eq(tight.count(&"besi"), 4, "Inputs NOT consumed on cargo_full")
	assert_eq(stats.get_skill_xp(&"engineering"), xp_before, "No XP awarded on failed craft")

	# Station search
	var kompor_hits: Array[StringName] = service.search("nasi gorng", &"kompor")
	assert_true(kompor_hits.has(&"masak_nasi_goreng_antariksa"), "Fuzzy station search finds nasi_goreng_antariksa")
