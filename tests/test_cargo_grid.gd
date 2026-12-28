extends TestCase
## Unit + 2,000-op seeded Monte Carlo property tests for CargoGrid invariants.

var _defs: Dictionary = {}


func setup() -> void:
	_defs = ItemDef.load_catalog(load_json_dict("res://data/items.json"))


func test_placement_rotation_and_collisions() -> void:
	var grid: CargoGrid = CargoGrid.new(8, 6, _defs)
	# pelat_lambung is 2x1
	assert_true(grid.can_place(&"pelat_lambung", 0, 0, false), "2x1 fits at 0,0")
	assert_false(grid.can_place(&"pelat_lambung", 7, 0, false), "2x1 out of bounds at x=7")
	assert_true(grid.can_place(&"pelat_lambung", 7, 0, true), "rotated 1x2 fits at x=7")

	var id1: int = grid.place(&"pelat_lambung", 2, 0, 0, false)
	assert_true(id1 > 0, "Placed pelat_lambung")
	assert_false(grid.can_place(&"scrap", 1, 0, false), "Overlap at (1,0) rejected")
	assert_true(grid.move(id1, 7, 0, true), "Moved & rotated to (7,0)")
	assert_true(grid.can_place(&"scrap", 0, 0, false), "Old spot freed")


func test_add_merge_leftover_atomic_remove_compact_expand_roundtrip() -> void:
	var grid: CargoGrid = CargoGrid.new(2, 2, _defs)
	# 4 cells total, kit_perbaikan is 2x2 stack_max=4
	var rem1: int = grid.add_item(&"kit_perbaikan", 6)
	assert_eq(rem1, 2, "6 kit_perbaikan in 2x2 grid leaves 2")
	assert_eq(grid.count(&"kit_perbaikan"), 4, "Exactly 4 placed")

	assert_false(grid.remove_item(&"kit_perbaikan", 5), "Atomic remove fails if insufficient")
	assert_eq(grid.count(&"kit_perbaikan"), 4, "Atomic remove left qty untouched")
	assert_true(grid.remove_item(&"kit_perbaikan", 3), "Atomic remove 3 succeeds")
	assert_eq(grid.count(&"kit_perbaikan"), 1, "Remaining qty 1")

	grid.expand(4, 3)
	assert_eq(grid.width, 4)
	assert_eq(grid.height, 3)
	grid.expand(2, 2)
	assert_eq(grid.width, 4, "expand never shrinks width")

	var before_totals: Dictionary = grid.all_totals()
	grid.compact()
	assert_eq(grid.all_totals(), before_totals, "compact preserves total qty")

	var saved: Dictionary = grid.to_dict()
	var restored: CargoGrid = CargoGrid.new(8, 6, _defs)
	restored.from_dict(saved)
	assert_eq(restored.to_dict(), saved, "Round-trip serialization identical")


func test_monte_carlo_2000_ops_invariants() -> void:
	var grid: CargoGrid = CargoGrid.new(8, 6, _defs)
	var rng: SeededRng = SeededRng.new(60606)
	var item_ids: Array[StringName] = []
	for k: Variant in _defs.keys():
		item_ids.append(k as StringName)
	item_ids.sort_custom(func(a: StringName, b: StringName) -> bool: return String(a) < String(b))

	for step: int in range(2000):
		var op: int = rng.randi_range(0, 7)
		var iid: StringName = item_ids[rng.randi_range(0, item_ids.size() - 1)]
		match op:
			0, 1:
				var q: int = rng.randi_range(1, 5)
				grid.add_item(iid, q)
			2:
				var list: Array[Dictionary] = grid.placements()
				if not list.is_empty():
					var p: Dictionary = list[rng.randi_range(0, list.size() - 1)]
					var pid: int = int(p["id"])
					var before_move: Dictionary = grid.all_totals()
					grid.move(pid, rng.randi_range(0, grid.width - 1), rng.randi_range(0, grid.height - 1), rng.chance(0.5))
					assert_eq(grid.all_totals(), before_move, "Move preserves totals at step %d" % step)
			3:
				var list_s: Array[Dictionary] = grid.placements()
				if not list_s.is_empty():
					var ps: Dictionary = list_s[rng.randi_range(0, list_s.size() - 1)]
					if int(ps["qty"]) > 1:
						var before_split: Dictionary = grid.all_totals()
						grid.split_stack(int(ps["id"]), rng.randi_range(1, int(ps["qty"]) - 1))
						assert_eq(grid.all_totals(), before_split, "Split preserves totals")
			4:
				var list_m: Array[Dictionary] = grid.placements()
				if list_m.size() >= 2:
					var pa: Dictionary = list_m[rng.randi_range(0, list_m.size() - 1)]
					var pb: Dictionary = list_m[rng.randi_range(0, list_m.size() - 1)]
					var before_merge: Dictionary = grid.all_totals()
					grid.merge_stacks(int(pa["id"]), int(pb["id"]))
					assert_eq(grid.all_totals(), before_merge, "Merge preserves totals")
			5:
				var before_compact: Dictionary = grid.all_totals()
				grid.compact()
				assert_eq(grid.all_totals(), before_compact, "Compact preserves totals at step %d" % step)
			6:
				grid.remove_item(iid, rng.randi_range(1, 3))
			7:
				if step == 1000:
					grid.expand(10, 8)
				var list_d: Array[Dictionary] = grid.placements()
				if not list_d.is_empty():
					var pd: Dictionary = list_d[rng.randi_range(0, list_d.size() - 1)]
					grid.discard(int(pd["id"]), 1)

		var errs: Array[String] = grid.check_invariants()
		if not errs.is_empty():
			fail("Invariant violated at step %d: %s" % [step, errs[0]])
			break
