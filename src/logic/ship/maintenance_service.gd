class_name MaintenanceService
extends RefCounted
## Atomic maintenance service processing fuel, oxygen, and hull repairs from cargo items.


static func apply(
	kind: StringName,
	item_id: StringName,
	qty: int,
	vitals: ShipVitals,
	cargo: CargoGrid,
	stats: PlayerStats,
	config: Dictionary = {}
) -> Dictionary:
	if cargo == null or vitals == null or qty <= 0:
		return {"ok": false, "reason": &"invalid_arguments"}
	if not cargo.has(item_id, qty):
		return {"ok": false, "reason": &"missing_items"}

	var stamina_cost: float = float(config.get("stamina_per_action", 3))
	if stats != null and stats.get_stat(&"stamina") < stamina_cost:
		return {"ok": false, "reason": &"low_stamina"}

	var def: ItemDef = cargo.get_item_def(item_id)
	if def == null:
		return {"ok": false, "reason": &"unknown_item"}

	var add_val: float = 0.0
	match kind:
		&"fuel":
			if def.category != &"fuel":
				return {"ok": false, "reason": &"wrong_item_category"}
			for tok: String in def.use:
				var parsed: Dictionary = ItemEffects.parse_token(tok)
				if bool(parsed.get("valid", false)) and parsed["stat"] == &"fuel":
					add_val += float(parsed["amount"]) * float(qty)
			if add_val <= 0.0:
				add_val = 15.0 * float(qty)
			vitals.add(&"fuel", add_val)
		&"oxygen":
			if item_id == &"es_air":
				add_val = 6.0 * float(qty)
				vitals.add(&"oxygen", add_val)
			else:
				if def.category != &"oxygen":
					return {"ok": false, "reason": &"wrong_item_category"}
				add_val = 25.0 * float(qty)
				vitals.add(&"oxygen", add_val)
		&"hull":
			if def.category != &"repair":
				return {"ok": false, "reason": &"wrong_item_category"}
			if item_id == &"kit_perbaikan":
				add_val = 40.0 * float(qty)
				vitals.add(&"hull", add_val)
				vitals.add(&"oxygen", 5.0 * float(qty))
			else:
				add_val = 15.0 * float(qty)
				vitals.add(&"hull", add_val)
		_:
			return {"ok": false, "reason": &"unknown_kind"}

	# Consume items atomically
	cargo.remove_item(item_id, qty)
	if stats != null and stamina_cost > 0.0:
		stats.spend_stamina(stamina_cost)

	var minutes: int = int(config.get("minutes_per_action", 15))
	if TimeSystem != null and minutes > 0:
		TimeSystem.advance_minutes(minutes)

	if EventBus != null:
		EventBus.maintenance_done.emit(kind, add_val)

	return {
		"ok": true,
		"reason": &"ok",
		"added": add_val,
		"minutes": minutes,
	}
