class_name ItemStack
extends RefCounted
## Stack of identical items inside CargoGrid.

var item_id: StringName = &""
var qty: int = 0
var quality_mult: float = 1.0


func _init(p_item_id: StringName = &"", p_qty: int = 0, p_quality_mult: float = 1.0) -> void:
	item_id = p_item_id
	qty = maxi(0, p_qty)
	quality_mult = maxf(0.1, p_quality_mult)


func clone_stack() -> ItemStack:
	return ItemStack.new(item_id, qty, quality_mult)


func to_dict() -> Dictionary:
	return {
		"item_id": String(item_id),
		"qty": qty,
		"quality_mult": quality_mult,
	}


func from_dict(d: Dictionary) -> void:
	item_id = StringName(str(d.get("item_id", "")))
	qty = maxi(0, int(d.get("qty", 0)))
	quality_mult = maxf(0.1, float(d.get("quality_mult", 1.0)))
