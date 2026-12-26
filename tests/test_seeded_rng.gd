extends TestCase
# S8: SeededRng deterministik, urutan sama untuk seed sama, simpan pulihkan = lanjutan identik.

func _new_rng(seed: int) -> SeededRng:
	var r := SeededRng.new()
	r.setup(seed)
	return r


func test_same_seed_same_sequence() -> void:
	var a := _new_rng(123)
	var b := _new_rng(123)
	for i: int in range(10):
		assert_eq(a.randf(), b.randf(), "randf seed 123 urutan %d" % i)
		assert_eq(a.randi_range(0, 100), b.randi_range(0, 100), "randi_range seed 123 urutan %d" % i)


func test_different_seed_differs() -> void:
	var a := _new_rng(1)
	var b := _new_rng(2)
	var same: bool = true
	for i: int in range(20):
		if a.randf() != b.randf():
			same = false
	assert_false(same, "seed berbeda harus menghasilkan urutan berbeda")


func test_to_dict_from_dict_resume() -> void:
	var a := _new_rng(42)
	for i: int in range(50):
		a.randf()
	var saved := a.to_dict()
	var b := SeededRng.new()
	b.from_dict(saved)
	for i: int in range(20):
		assert_eq(a.randf(), b.randf(), "lanjutan identik setelah restore urutan %d" % i)


func test_chance_range() -> void:
	var r := _new_rng(7)
	var successes: int = 0
	for i: int in range(1000):
		if r.chance(0.5):
			successes += 1
	assert_true(successes > 400 and successes < 600, "chance(0.5) harus mendekati 500 (dapat %d)" % successes)


func test_pick_empty() -> void:
	var r := _new_rng(1)
	assert_eq(r.pick([]), null, "pick kosong = null")


func test_pick_in_range() -> void:
	var arr: Array = [10, 20, 30]
	var r := _new_rng(3)
	for i: int in range(100):
		var v: Variant = r.pick(arr)
		assert_true(arr.has(v), "pick harus dari array")
