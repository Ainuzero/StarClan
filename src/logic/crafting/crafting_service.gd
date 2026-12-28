class_name CraftingService
extends RefCounted
## Pure atomic crafting & search service supporting bulk crafting, skill gates, unlock flags, and meal quality bonus.

var _recipes: Dictionary = {}
var _item_defs: Dictionary = {}
var _xp_per_craft: int = 10
var _meal_bonus_per_level: float = 0.10
var _meal_bonus_max: float = 0.50
var _max_batch: int = 99


func _init(
	p_recipes: Dictionary = {},
	p_item_defs: Dictionary = {},
	p_crafting_cfg: Dictionary = {}
) -> void:
	setup(p_recipes, p_item_defs, p_crafting_cfg)


func setup(p_recipes: Dictionary, p_item_defs: Dictionary, p_crafting_cfg: Dictionary = {}) -> void:
	_recipes = RecipeDef.load_catalog(p_recipes)
	_item_defs = ItemDef.load_catalog(p_item_defs)
	if not p_crafting_cfg.is_empty():
		_xp_per_craft = maxi(0, int(p_crafting_cfg.get("xp_per_craft", 10)))
		_meal_bonus_per_level = maxf(0.0, float(p_crafting_cfg.get("meal_bonus_per_level", 0.10)))
		_meal_bonus_max = maxf(0.0, float(p_crafting_cfg.get("meal_bonus_max", 0.50)))
		_max_batch = maxi(1, int(p_crafting_cfg.get("max_batch", 99)))


func get_recipe(recipe_id: StringName) -> RecipeDef:
	if _recipes.has(recipe_id):
		return _recipes[recipe_id] as RecipeDef
	return null


func recipe_ids() -> Array[StringName]:
	var ids_arr: Array[StringName] = []
	for k: Variant in _recipes.keys():
		ids_arr.append(k as StringName)
	return ids_arr


func compute_meal_quality(recipe: RecipeDef, stats: PlayerStats) -> float:
	if recipe == null or stats == null:
		return 1.0
	if recipe.category != &"meal":
		return 1.0
	var diff: int = maxi(0, stats.skill_level(recipe.skill_name) - recipe.skill_level)
	var bonus: float = minf(_meal_bonus_max, float(diff) * _meal_bonus_per_level)
	return 1.0 + bonus


func can_craft(
	recipe_id: StringName,
	cargo: CargoGrid,
	stats: PlayerStats,
	flags: FlagStore,
	station: StringName = &"",
	qty: int = 1,
	check_station: bool = true
) -> Dictionary:
	var recipe: RecipeDef = get_recipe(recipe_id)
	if recipe == null or cargo == null:
		return {"ok": false, "reason": &"missing_items"}

	var count_n: int = clampi(qty, 1, _max_batch)

	if check_station and not station.is_empty() and recipe.station != station:
		return {"ok": false, "reason": &"wrong_station"}

	if not recipe.unlock_flag.is_empty():
		if flags == null or not flags.has_flag(recipe.unlock_flag):
			return {"ok": false, "reason": &"locked"}

	if stats == null or stats.skill_level(recipe.skill_name) < recipe.skill_level:
		return {"ok": false, "reason": &"skill_low"}

	for inp: Dictionary in recipe.inputs:
		var req_item: StringName = inp["item"] as StringName
		var req_qty: int = int(inp["qty"]) * count_n
		if not cargo.has(req_item, req_qty):
			return {"ok": false, "reason": &"missing_items"}

	# Simulate atomic consumption + output placement on clone
	var sim: CargoGrid = cargo.clone_grid()
	if not _item_defs.is_empty():
		sim.setup_defs(_item_defs)
	for inp: Dictionary in recipe.inputs:
		var ok_rem: bool = sim.remove_item(inp["item"] as StringName, int(inp["qty"]) * count_n)
		if not ok_rem:
			return {"ok": false, "reason": &"missing_items"}

	var q_mult: float = compute_meal_quality(recipe, stats)
	for out_e: Dictionary in recipe.outputs:
		var out_item: StringName = out_e["item"] as StringName
		var out_qty: int = int(out_e["qty"]) * count_n
		var leftover: int = sim.add_item(out_item, out_qty, q_mult)
		if leftover > 0:
			return {"ok": false, "reason": &"cargo_full"}

	return {"ok": true, "reason": &"ok"}


func craft(
	recipe_id: StringName,
	cargo: CargoGrid,
	stats: PlayerStats,
	flags: FlagStore,
	station: StringName = &"",
	qty: int = 1,
	check_station: bool = true
) -> Dictionary:
	var count_n: int = clampi(qty, 1, _max_batch)
	var check: Dictionary = can_craft(recipe_id, cargo, stats, flags, station, count_n, check_station)
	if not bool(check.get("ok", false)):
		return {
			"ok": false,
			"reason": check.get("reason", &"missing_items"),
			"minutes": 0,
			"outputs": [],
			"xp_gained": 0,
		}

	var recipe: RecipeDef = get_recipe(recipe_id)
	for inp: Dictionary in recipe.inputs:
		cargo.remove_item(inp["item"] as StringName, int(inp["qty"]) * count_n)

	var q_mult: float = compute_meal_quality(recipe, stats)
	var produced: Array[Dictionary] = []
	for out_e: Dictionary in recipe.outputs:
		var out_item: StringName = out_e["item"] as StringName
		var out_qty: int = int(out_e["qty"]) * count_n
		cargo.add_item(out_item, out_qty, q_mult)
		produced.append({"item": out_item, "qty": out_qty, "quality_mult": q_mult})

	var total_xp: int = _xp_per_craft * count_n
	if stats != null and total_xp > 0:
		stats.add_skill_xp(recipe.skill_name, total_xp)

	return {
		"ok": true,
		"reason": &"ok",
		"minutes": recipe.minutes * count_n,
		"outputs": produced,
		"xp_gained": total_xp,
		"quality_mult": q_mult,
	}


func list_for_station(station: StringName = &"") -> Array[StringName]:
	var out: Array[StringName] = []
	for k: Variant in _recipes.keys():
		var rid: StringName = k as StringName
		var r: RecipeDef = _recipes[rid] as RecipeDef
		if station.is_empty() or r.station == station:
			out.append(rid)
	out.sort_custom(func(a: StringName, b: StringName) -> bool:
		return String(a) < String(b)
	)
	return out


func search(
	query: String,
	station: StringName = &"",
	loc_names: Dictionary = {},
	max_results: int = 40
) -> Array[StringName]:
	var candidates: Array[StringName] = list_for_station(station)
	if candidates.is_empty():
		return []

	var targets: PackedStringArray = PackedStringArray()
	for rid: StringName in candidates:
		var r: RecipeDef = _recipes[rid] as RecipeDef
		var loc_title: String = str(loc_names.get(r.name_key, String(rid)))
		var tag_parts: Array[String] = [loc_title, String(rid), String(r.category)]
		for out_e: Dictionary in r.outputs:
			var out_id: StringName = out_e["item"] as StringName
			tag_parts.append(String(out_id))
			if _item_defs.has(out_id):
				var idef: ItemDef = _item_defs[out_id] as ItemDef
				tag_parts.append(str(loc_names.get(idef.name_key, "")))
				for tg: StringName in idef.tags:
					tag_parts.append(String(tg))
		targets.append(" ".join(tag_parts))

	var indices: Array[int] = FuzzyFinder.search(query, targets, max_results)
	var out: Array[StringName] = []
	for idx: int in indices:
		if idx >= 0 and idx < candidates.size():
			out.append(candidates[idx])
	return out
