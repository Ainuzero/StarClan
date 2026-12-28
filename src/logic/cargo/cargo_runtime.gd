class_name CargoRuntime
extends RefCounted
## Runtime wrapper bridging pure CargoGrid / ItemEffects mutations with EventBus signals.


static func add_item(cargo: CargoGrid, item_id: StringName, qty: int, quality_mult: float = 1.0) -> int:
	if cargo == null:
		return qty
	var leftover: int = cargo.add_item(item_id, qty, quality_mult)
	var added: int = qty - leftover
	if added > 0 and EventBus != null:
		EventBus.cargo_changed.emit({"op": "add", "item_id": String(item_id), "qty": added})
	return leftover


static func use_placement(
	cargo: CargoGrid,
	placement_id: int,
	vitals: ShipVitals,
	stats: PlayerStats
) -> Dictionary:
	if cargo == null:
		return {"ok": false}
	var p: Dictionary = cargo.get_placement(placement_id)
	if p.is_empty():
		return {"ok": false}
	var item_id: StringName = p["item_id"] as StringName
	var def: ItemDef = cargo.get_item_def(item_id)
	if def == null or def.use.is_empty():
		return {"ok": false}

	var quality: float = float(p.get("quality_mult", 1.0))
	var result: Dictionary = ItemEffects.apply(def.use, vitals, stats, quality)
	var discarded: int = cargo.discard(placement_id, 1)
	if discarded <= 0:
		return {"ok": false}

	if EventBus != null:
		EventBus.item_used.emit(item_id, result)
		EventBus.cargo_changed.emit({"op": "use", "item_id": String(item_id), "qty": -1})
	return {"ok": true, "item_id": item_id, "effects": result}


static func notify_mutated(op: String, item_id: StringName = &"", qty: int = 0) -> void:
	if EventBus != null:
		EventBus.cargo_changed.emit({"op": op, "item_id": String(item_id), "qty": qty})
