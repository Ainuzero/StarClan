class_name ShipUpgradeService
extends RefCounted
## Validates and atomically applies ship upgrades using cargo items, credits, and expanding CargoGrid.


static func get_catalog() -> Dictionary:
	if DataDB != null and DataDB.has_table(&"ship_upgrades"):
		return DataDB.table(&"ship_upgrades")
	if FileAccess.file_exists("res://data/ship_upgrades.json"):
		var f: FileAccess = FileAccess.open("res://data/ship_upgrades.json", FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if parsed is Dictionary:
				return DataDB._index_rows(parsed as Dictionary)
	return {}


static func can_upgrade(
	upgrade_id: StringName,
	upgrades: ShipUpgrades,
	cargo: CargoGrid,
	credits: int
) -> Dictionary:
	var catalog: Dictionary = get_catalog()
	var uid_str: String = String(upgrade_id)
	if not catalog.has(uid_str):
		return {"ok": false, "reason": &"unknown_upgrade"}
	var def: Dictionary = catalog[uid_str] as Dictionary
	var max_lv: int = int(def.get("max_level", 1))
	var cur_lv: int = upgrades.get_level(upgrade_id)
	if cur_lv >= max_lv:
		return {"ok": false, "reason": &"max_level"}

	# Check prerequisites
	var reqs: Array = def.get("requires", []) as Array
	for req_v: Variant in reqs:
		if not (req_v is Dictionary):
			continue
		var req_d: Dictionary = req_v as Dictionary
		var r_id: StringName = StringName(str(req_d.get("upgrade", "")))
		var r_lv: int = int(req_d.get("level", 1))
		if upgrades.get_level(r_id) < r_lv:
			return {"ok": false, "reason": &"missing_prerequisite"}

	var levels_arr: Array = def.get("levels", []) as Array
	if cur_lv >= levels_arr.size():
		return {"ok": false, "reason": &"max_level"}
	var tier_d: Dictionary = levels_arr[cur_lv] as Dictionary
	var cost_d: Dictionary = tier_d.get("cost", {}) as Dictionary
	var req_credits: int = int(cost_d.get("credits", 0))
	if credits < req_credits:
		return {"ok": false, "reason": &"missing_credits"}

	var items_req: Array = cost_d.get("items", []) as Array
	for item_req_v: Variant in items_req:
		if not (item_req_v is Dictionary):
			continue
		var ireq: Dictionary = item_req_v as Dictionary
		var iid: StringName = StringName(str(ireq.get("item", "")))
		var iqty: int = int(ireq.get("qty", 1))
		if not cargo.has(iid, iqty):
			return {"ok": false, "reason": &"missing_items"}

	return {"ok": true, "reason": &"ok", "cost": tier_d.get("cost", {}), "effect": tier_d.get("effect", {})}


static func apply_upgrade(
	upgrade_id: StringName,
	upgrades: ShipUpgrades,
	cargo: CargoGrid,
	credits: int,
	vitals: ShipVitals = null,
	flags: FlagStore = null
) -> Dictionary:
	var check: Dictionary = can_upgrade(upgrade_id, upgrades, cargo, credits)
	if not bool(check.get("ok", false)):
		return check

	var cost_d: Dictionary = check.get("cost", {}) as Dictionary
	var items_req: Array = cost_d.get("items", []) as Array
	for item_req_v: Variant in items_req:
		var ireq: Dictionary = item_req_v as Dictionary
		cargo.remove_item(StringName(str(ireq.get("item", ""))), int(ireq.get("qty", 1)))
	if flags != null:
		flags.add_counter(&"credits", -int(cost_d.get("credits", 0)))

	var cur_lv: int = upgrades.get_level(upgrade_id)
	var next_lv: int = cur_lv + 1
	upgrades.set_level(upgrade_id, next_lv)

	var effect_d: Dictionary = check.get("effect", {}) as Dictionary
	if effect_d.has("cargo_expand"):
		var exp_arr: Array = effect_d["cargo_expand"] as Array
		if exp_arr.size() >= 2:
			cargo.expand(cargo.width + int(exp_arr[0]), cargo.height + int(exp_arr[1]))

	if vitals != null:
		vitals.fuel_max = 100.0 + upgrades.total_fuel_max_bonus()
		vitals.hull_max = 100.0 + upgrades.total_hull_max_bonus()

	if EventBus != null:
		EventBus.upgrade_applied.emit(upgrade_id, next_lv)

	return {
		"ok": true,
		"reason": &"ok",
		"level": next_lv,
		"cost": cost_d,
		"effect": effect_d,
	}
