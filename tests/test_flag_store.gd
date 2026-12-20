extends TestCase
# S9: FlagStore: set_flag/has_flag/clear_flag/add_counter/get_counter; to_dict/from_dict round-trip.

func _new_store() -> FlagStore:
	return FlagStore.new()


func test_flag_lifecycle() -> void:
	var f := _new_store()
	assert_false(f.has_flag(&"x"), "flag awal false")
	f.set_flag(&"x")
	assert_true(f.has_flag(&"x"), "flag setelah set true")
	f.clear_flag(&"x")
	assert_false(f.has_flag(&"x"), "flag setelah clear false")


func test_counter() -> void:
	var f := _new_store()
	assert_eq(f.get_counter(&"c"), 0, "counter awal 0")
	assert_eq(f.add_counter(&"c", 5), 5, "add_counter 5 => 5")
	assert_eq(f.add_counter(&"c", -2), 3, "add_counter -2 => 3")
	assert_eq(f.get_counter(&"c"), 3, "get_counter 3")


func test_roundtrip() -> void:
	var f := _new_store()
	f.set_flag(&"seen_intro")
	f.add_counter(&"moves", 17)
	var d := f.to_dict()
	var g := FlagStore.new()
	g.from_dict(d)
	assert_true(g.has_flag(&"seen_intro"), "flag survived round-trip")
	assert_eq(g.get_counter(&"moves"), 17, "counter survived round-trip")


func test_clear_removes() -> void:
	var f := _new_store()
	f.add_counter(&"k", 10)
	f.clear_flag(&"k")
	assert_eq(f.get_counter(&"k"), 0, "counter setelah clear 0")
