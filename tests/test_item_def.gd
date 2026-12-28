extends TestCase
## Verifies data/items.json schema, categories, icons, loc parity, tags, gift_tags, and ItemEffects DSL.


func test_all_items_valid_and_effects_work() -> void:
	var items_raw: Dictionary = load_json_dict("res://data/items.json")
	var cat_raw: Dictionary = load_json_dict("res://data/asset_catalog.json")
	var loc_id: Dictionary = load_json_dict("res://data/loc/id.json")
	var loc_en: Dictionary = load_json_dict("res://data/loc/en.json")

	var defs: Dictionary = ItemDef.load_catalog(items_raw)
	assert_true(defs.size() >= 45, "Expected >= 45 items, got %d" % defs.size())

	var icon_ids: Dictionary = {}
	for cr_v: Variant in (cat_raw.get("rows", []) as Array):
		var cr: Dictionary = cr_v as Dictionary
		icon_ids[str(cr.get("id", ""))] = true

	var all_tags: Dictionary = {}
	for def_v: Variant in defs.values():
		var d: ItemDef = def_v as ItemDef
		for tg: StringName in d.tags:
			all_tags[String(tg)] = true

	for def_v: Variant in defs.values():
		var d: ItemDef = def_v as ItemDef
		assert_true(ItemDef.VALID_CATEGORIES.has(d.category), "Invalid category for %s" % String(d.id))
		assert_true(d.tags.size() >= 1, "Item %s missing tag" % String(d.id))
		assert_true(icon_ids.has(d.icon), "Missing icon in catalog: %s" % d.icon)
		assert_true(loc_id.has(d.name_key) and loc_en.has(d.name_key), "Missing loc name %s" % d.name_key)
		assert_true(loc_id.has(d.desc_key) and loc_en.has(d.desc_key), "Missing loc desc %s" % d.desc_key)
		for tok: String in d.use:
			assert_true(ItemEffects.is_valid_token(tok), "Invalid DSL token '%s' in %s" % [tok, String(d.id)])
		for bucket: String in ["loved", "liked", "disliked"]:
			for gt: String in (d.gift_tags.get(bucket, []) as Array):
				assert_true(all_tags.has(gt), "Unknown gift tag '%s' in %s" % [gt, String(d.id)])
		if d.category == &"gift":
			var loved_c: int = (d.gift_tags.get("loved", []) as Array).size()
			var liked_c: int = (d.gift_tags.get("liked", []) as Array).size()
			assert_true(loved_c + liked_c >= 1, "Gift %s needs >=1 loved/liked" % String(d.id))

	# Exercise ItemEffects.apply on ShipVitals & PlayerStats including multiplier
	var vitals: ShipVitals = ShipVitals.new()
	vitals.fuel = 50.0
	var stats: PlayerStats = PlayerStats.new()
	stats.change(&"stres", 20.0) # now 30
	var fried_rice: ItemDef = defs[&"nasi_goreng_antariksa"] as ItemDef
	var applied: Dictionary = ItemEffects.apply(fried_rice.use, vitals, stats, 1.5)
	assert_true(float(applied.get("kenyang", 0.0)) > 0.0, "Meal kenyang delta applied")
	var fuel_cell: ItemDef = defs[&"sel_fuel_kecil"] as ItemDef
	var fuel_res: Dictionary = ItemEffects.apply(fuel_cell.use, vitals, stats, 1.0)
	assert_near(float(fuel_res.get("fuel", 0.0)), 15.0, 0.01, "Fuel+=15 applied")
