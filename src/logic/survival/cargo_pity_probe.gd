class_name CargoPityProbe
extends PityProbe
## Populates anti-deadlock source flags from real CargoGrid contents and station-agnostic CraftingService checks.


static func inspect(
	cargo: CargoGrid,
	crafting: CraftingService,
	stats: PlayerStats = null,
	flags: FlagStore = null
) -> CargoPityProbe:
	var probe: CargoPityProbe = CargoPityProbe.new()
	probe.can_buy_fuel_here = false
	probe.cheapest_jump_cost = {"fuel": 0}
	if cargo == null:
		return probe

	probe.has_fuel_source = _has_supply_for_category(&"fuel", cargo, crafting, stats, flags)
	probe.has_oxygen_source = _has_supply_for_category(&"oxygen", cargo, crafting, stats, flags)
	probe.has_hull_source = _has_supply_for_category(&"repair", cargo, crafting, stats, flags)
	return probe


static func _has_supply_for_category(
	target_cat: StringName,
	cargo: CargoGrid,
	crafting: CraftingService,
	stats: PlayerStats,
	flags: FlagStore
) -> bool:
	for p: Dictionary in cargo.placements():
		var item_id: StringName = p["item_id"] as StringName
		var def: ItemDef = cargo.get_item_def(item_id)
		if def != null and def.category == target_cat and int(p["qty"]) > 0:
			return true

	if crafting == null:
		return false

	for rid: StringName in crafting.recipe_ids():
		var r: RecipeDef = crafting.get_recipe(rid)
		if r == null:
			continue
		var produces_cat: bool = false
		for out_e: Dictionary in r.outputs:
			var out_def: ItemDef = cargo.get_item_def(out_e["item"] as StringName)
			if out_def != null and out_def.category == target_cat:
				produces_cat = true
				break
		if not produces_cat:
			continue
		var check: Dictionary = crafting.can_craft(rid, cargo, stats, flags, &"", 1, false)
		if bool(check.get("ok", false)):
			return true
	return false
