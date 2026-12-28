class_name CargoGrid
extends RefCounted
## Pure 2D grid inventory supporting rotation, atomic removal, split/merge, compact, expand, and v1 serialization (save key "cargo").

const SCHEMA_VERSION: int = 1

var width: int = 8
var height: int = 6
var max_width: int = 16
var max_height: int = 12

var _item_defs: Dictionary = {}
var _placements: Array[Dictionary] = []
var _next_id: int = 1


func _init(
	p_width: int = 8,
	p_height: int = 6,
	p_item_defs: Dictionary = {},
	p_max_w: int = 16,
	p_max_h: int = 12
) -> void:
	max_width = maxi(1, p_max_w)
	max_height = maxi(1, p_max_h)
	width = clampi(p_width, 1, max_width)
	height = clampi(p_height, 1, max_height)
	setup_defs(p_item_defs)


func setup_defs(p_item_defs: Dictionary) -> void:
	if not p_item_defs.is_empty():
		_item_defs = ItemDef.load_catalog(p_item_defs)


func get_item_def(item_id: StringName) -> ItemDef:
	if _item_defs.has(item_id):
		return _item_defs[item_id] as ItemDef
	return null


func clone_grid() -> CargoGrid:
	var copy: CargoGrid = CargoGrid.new(width, height, _item_defs, max_width, max_height)
	copy.from_dict(to_dict())
	return copy


func can_place(
	item_id: StringName,
	x: int,
	y: int,
	rotated: bool = false,
	ignore_placement: int = -1
) -> bool:
	var def: ItemDef = get_item_def(item_id)
	if def == null:
		return false
	var dims: Vector2i = def.size_for_rotation(rotated and def.is_rotatable())
	if x < 0 or y < 0 or x + dims.x > width or y + dims.y > height:
		return false

	for p: Dictionary in _placements:
		var pid: int = int(p["id"])
		if pid == ignore_placement:
			continue
		var other_rect: Rect2i = _rect_for_entry(p)
		var target_rect: Rect2i = Rect2i(x, y, dims.x, dims.y)
		if target_rect.intersects(other_rect):
			return false
	return true


func place(
	item_id: StringName,
	qty: int,
	x: int,
	y: int,
	rotated: bool = false,
	quality_mult: float = 1.0
) -> int:
	var def: ItemDef = get_item_def(item_id)
	if def == null or qty <= 0 or qty > def.stack_max:
		return -1
	var eff_rot: bool = rotated and def.is_rotatable()
	if not can_place(item_id, x, y, eff_rot, -1):
		return -1

	var pid: int = _next_id
	_next_id += 1
	var stack: ItemStack = ItemStack.new(item_id, qty, quality_mult)
	_placements.append({
		"id": pid,
		"stack": stack,
		"x": x,
		"y": y,
		"rotated": eff_rot,
	})
	return pid


func add_item(item_id: StringName, qty: int, quality_mult: float = 1.0) -> int:
	var def: ItemDef = get_item_def(item_id)
	if def == null or qty <= 0:
		return maxi(0, qty)

	var remaining: int = qty
	for p: Dictionary in _placements:
		if remaining <= 0:
			break
		var stack: ItemStack = p["stack"] as ItemStack
		if stack.item_id != item_id:
			continue
		if not is_equal_approx(stack.quality_mult, quality_mult):
			continue
		var space: int = def.stack_max - stack.qty
		if space > 0:
			var add_amt: int = mini(space, remaining)
			stack.qty += add_amt
			remaining -= add_amt

	if remaining > 0:
		remaining = auto_place(item_id, remaining, quality_mult)
	return remaining


func auto_place(item_id: StringName, qty: int, quality_mult: float = 1.0) -> int:
	var def: ItemDef = get_item_def(item_id)
	if def == null or qty <= 0:
		return maxi(0, qty)

	var remaining: int = qty
	while remaining > 0:
		var chunk: int = mini(remaining, def.stack_max)
		var slot: Dictionary = _find_first_slot(item_id)
		if slot.is_empty():
			break
		var pid: int = place(
			item_id,
			chunk,
			int(slot["x"]),
			int(slot["y"]),
			bool(slot["rotated"]),
			quality_mult
		)
		if pid == -1:
			break
		remaining -= chunk
	return remaining


func remove_item(item_id: StringName, qty: int) -> bool:
	if qty < 0:
		return false
	if qty == 0:
		return true
	if not has(item_id, qty):
		return false

	var remaining: int = qty
	for i: int in range(_placements.size() - 1, -1, -1):
		if remaining <= 0:
			break
		var p: Dictionary = _placements[i]
		var stack: ItemStack = p["stack"] as ItemStack
		if stack.item_id != item_id:
			continue
		var take: int = mini(stack.qty, remaining)
		stack.qty -= take
		remaining -= take
		if stack.qty <= 0:
			_placements.remove_at(i)
	return remaining == 0


func count(item_id: StringName) -> int:
	var total: int = 0
	for p: Dictionary in _placements:
		var stack: ItemStack = p["stack"] as ItemStack
		if stack.item_id == item_id:
			total += stack.qty
	return total


func has(item_id: StringName, qty: int = 1) -> bool:
	return count(item_id) >= qty


func move(placement_id: int, x: int, y: int, rotated: bool) -> bool:
	var idx: int = _index_of(placement_id)
	if idx == -1:
		return false
	var p: Dictionary = _placements[idx]
	var stack: ItemStack = p["stack"] as ItemStack
	var def: ItemDef = get_item_def(stack.item_id)
	if def == null:
		return false
	var eff_rot: bool = rotated and def.is_rotatable()
	if not can_place(stack.item_id, x, y, eff_rot, placement_id):
		return false
	p["x"] = x
	p["y"] = y
	p["rotated"] = eff_rot
	return true


func split_stack(placement_id: int, split_qty: int) -> int:
	var idx: int = _index_of(placement_id)
	if idx == -1:
		return -1
	var p: Dictionary = _placements[idx]
	var stack: ItemStack = p["stack"] as ItemStack
	if split_qty <= 0 or split_qty >= stack.qty:
		return -1

	var slot: Dictionary = _find_first_slot(stack.item_id)
	if slot.is_empty():
		return -1

	var new_id: int = place(
		stack.item_id,
		split_qty,
		int(slot["x"]),
		int(slot["y"]),
		bool(slot["rotated"]),
		stack.quality_mult
	)
	if new_id == -1:
		return -1
	stack.qty -= split_qty
	return new_id


func merge_stacks(source_id: int, target_id: int) -> bool:
	if source_id == target_id:
		return false
	var src_idx: int = _index_of(source_id)
	var dst_idx: int = _index_of(target_id)
	if src_idx == -1 or dst_idx == -1:
		return false

	var src_stack: ItemStack = _placements[src_idx]["stack"] as ItemStack
	var dst_stack: ItemStack = _placements[dst_idx]["stack"] as ItemStack
	if src_stack.item_id != dst_stack.item_id:
		return false

	var def: ItemDef = get_item_def(dst_stack.item_id)
	if def == null:
		return false
	var space: int = def.stack_max - dst_stack.qty
	if space <= 0:
		return false

	var moved: int = mini(space, src_stack.qty)
	dst_stack.qty += moved
	src_stack.qty -= moved
	if src_stack.qty <= 0:
		_placements.remove_at(src_idx)
	return true


func discard(placement_id: int, qty: int) -> int:
	if qty <= 0:
		return 0
	var idx: int = _index_of(placement_id)
	if idx == -1:
		return 0
	var stack: ItemStack = _placements[idx]["stack"] as ItemStack
	var removed: int = mini(qty, stack.qty)
	stack.qty -= removed
	if stack.qty <= 0:
		_placements.remove_at(idx)
	return removed


func compact() -> void:
	if _placements.is_empty():
		return

	var sorted: Array[Dictionary] = _placements.duplicate()
	sorted.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var sa: ItemStack = a["stack"] as ItemStack
		var sb: ItemStack = b["stack"] as ItemStack
		var da: ItemDef = get_item_def(sa.item_id)
		var db: ItemDef = get_item_def(sb.item_id)
		var area_a: int = (da.size.x * da.size.y) if da != null else 1
		var area_b: int = (db.size.x * db.size.y) if db != null else 1
		if area_a != area_b:
			return area_a > area_b
		var id_a: String = String(sa.item_id)
		var id_b: String = String(sb.item_id)
		if id_a != id_b:
			return id_a < id_b
		if sa.qty != sb.qty:
			return sa.qty > sb.qty
		return int(a["id"]) < int(b["id"])
	)

	var sandbox: CargoGrid = CargoGrid.new(width, height, _item_defs, max_width, max_height)
	var new_placements: Array[Dictionary] = []
	for orig: Dictionary in sorted:
		var orig_stack: ItemStack = orig["stack"] as ItemStack
		var slot: Dictionary = sandbox._find_first_slot(orig_stack.item_id)
		if slot.is_empty():
			# Conservatively abort compaction if tight layout prevents 100% lossless repack
			return
		var sx: int = int(slot["x"])
		var sy: int = int(slot["y"])
		var srot: bool = bool(slot["rotated"])
		var placed_ok: int = sandbox.place(
			orig_stack.item_id,
			orig_stack.qty,
			sx,
			sy,
			srot,
			orig_stack.quality_mult
		)
		if placed_ok == -1:
			return
		new_placements.append({
			"id": int(orig["id"]),
			"stack": orig_stack.clone_stack(),
			"x": sx,
			"y": sy,
			"rotated": srot,
		})

	_placements = new_placements


func expand(new_w: int, new_h: int) -> void:
	width = clampi(maxi(width, new_w), 1, max_width)
	height = clampi(maxi(height, new_h), 1, max_height)


func total_cells() -> int:
	return width * height


func used_cells() -> int:
	var used: int = 0
	for p: Dictionary in _placements:
		var r: Rect2i = _rect_for_entry(p)
		used += r.size.x * r.size.y
	return used


func free_cells() -> int:
	return maxi(0, total_cells() - used_cells())


func placements() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for p: Dictionary in _placements:
		var stack: ItemStack = p["stack"] as ItemStack
		var r: Rect2i = _rect_for_entry(p)
		out.append({
			"id": int(p["id"]),
			"item_id": stack.item_id,
			"qty": stack.qty,
			"quality_mult": stack.quality_mult,
			"x": r.position.x,
			"y": r.position.y,
			"w": r.size.x,
			"h": r.size.y,
			"rotated": bool(p["rotated"]),
		})
	return out


func placement_at(x: int, y: int) -> int:
	for p: Dictionary in _placements:
		var r: Rect2i = _rect_for_entry(p)
		if r.has_point(Vector2i(x, y)):
			return int(p["id"])
	return -1


func get_placement(placement_id: int) -> Dictionary:
	for p: Dictionary in _placements:
		if int(p["id"]) == placement_id:
			var stack: ItemStack = p["stack"] as ItemStack
			var r: Rect2i = _rect_for_entry(p)
			return {
				"id": placement_id,
				"item_id": stack.item_id,
				"qty": stack.qty,
				"quality_mult": stack.quality_mult,
				"x": r.position.x,
				"y": r.position.y,
				"w": r.size.x,
				"h": r.size.y,
				"rotated": bool(p["rotated"]),
			}
	return {}


func all_totals() -> Dictionary:
	var totals: Dictionary = {}
	for p: Dictionary in _placements:
		var stack: ItemStack = p["stack"] as ItemStack
		totals[stack.item_id] = int(totals.get(stack.item_id, 0)) + stack.qty
	return totals


func check_invariants() -> Array[String]:
	var errors: Array[String] = []
	var seen_cells: Dictionary = {}
	var seen_ids: Dictionary = {}

	for p: Dictionary in _placements:
		var pid: int = int(p["id"])
		if seen_ids.has(pid):
			errors.append("Duplicate placement id %d" % pid)
		seen_ids[pid] = true

		var stack: ItemStack = p["stack"] as ItemStack
		var def: ItemDef = get_item_def(stack.item_id)
		if def == null:
			errors.append("Unknown item_id %s" % String(stack.item_id))
			continue
		if stack.qty <= 0 or stack.qty > def.stack_max:
			errors.append("Invalid qty %d for %s (max %d)" % [stack.qty, String(stack.item_id), def.stack_max])

		var r: Rect2i = _rect_for_entry(p)
		if r.position.x < 0 or r.position.y < 0 or r.end.x > width or r.end.y > height:
			errors.append("Placement %d out of bounds (%s in %dx%d)" % [pid, str(r), width, height])
			continue

		for cy: int in range(r.position.y, r.end.y):
			for cx: int in range(r.position.x, r.end.x):
				var cell_key: Vector2i = Vector2i(cx, cy)
				if seen_cells.has(cell_key):
					errors.append("Overlap at (%d,%d) between %d and %d" % [cx, cy, int(seen_cells[cell_key]), pid])
				seen_cells[cell_key] = pid
	return errors


func to_dict() -> Dictionary:
	var items_arr: Array[Dictionary] = []
	for p: Dictionary in _placements:
		var stack: ItemStack = p["stack"] as ItemStack
		items_arr.append({
			"id": int(p["id"]),
			"item_id": String(stack.item_id),
			"qty": stack.qty,
			"quality_mult": stack.quality_mult,
			"x": int(p["x"]),
			"y": int(p["y"]),
			"rotated": bool(p["rotated"]),
		})
	return {
		"version": SCHEMA_VERSION,
		"width": width,
		"height": height,
		"max_width": max_width,
		"max_height": max_height,
		"next_id": _next_id,
		"placements": items_arr,
	}


func from_dict(d: Dictionary) -> void:
	max_width = maxi(1, int(d.get("max_width", 16)))
	max_height = maxi(1, int(d.get("max_height", 12)))
	width = clampi(int(d.get("width", 8)), 1, max_width)
	height = clampi(int(d.get("height", 6)), 1, max_height)
	_placements.clear()
	var max_seen_id: int = 0

	var raw_arr: Variant = d.get("placements", [])
	if raw_arr is Array:
		for e_v: Variant in (raw_arr as Array):
			if not (e_v is Dictionary):
				continue
			var e: Dictionary = e_v as Dictionary
			var pid: int = int(e.get("id", max_seen_id + 1))
			max_seen_id = maxi(max_seen_id, pid)
			var stack: ItemStack = ItemStack.new(
				StringName(str(e.get("item_id", ""))),
				int(e.get("qty", 0)),
				float(e.get("quality_mult", 1.0))
			)
			if stack.qty <= 0 or stack.item_id.is_empty():
				continue
			_placements.append({
				"id": pid,
				"stack": stack,
				"x": int(e.get("x", 0)),
				"y": int(e.get("y", 0)),
				"rotated": bool(e.get("rotated", false)),
			})
	_next_id = maxi(int(d.get("next_id", max_seen_id + 1)), max_seen_id + 1)


func _index_of(placement_id: int) -> int:
	for i: int in range(_placements.size()):
		if int(_placements[i]["id"]) == placement_id:
			return i
	return -1


func _rect_for_entry(p: Dictionary) -> Rect2i:
	var stack: ItemStack = p["stack"] as ItemStack
	var def: ItemDef = get_item_def(stack.item_id)
	var dims: Vector2i = Vector2i(1, 1)
	if def != null:
		dims = def.size_for_rotation(bool(p["rotated"]) and def.is_rotatable())
	return Rect2i(int(p["x"]), int(p["y"]), dims.x, dims.y)


func _find_first_slot(item_id: StringName) -> Dictionary:
	var def: ItemDef = get_item_def(item_id)
	if def == null:
		return {}
	for y: int in range(height):
		for x: int in range(width):
			if can_place(item_id, x, y, false, -1):
				return {"x": x, "y": y, "rotated": false}
			if def.is_rotatable() and can_place(item_id, x, y, true, -1):
				return {"x": x, "y": y, "rotated": true}
	return {}
