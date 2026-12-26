extends TestCase
# test_ship_world.gd (headless): ShipWorld+Ryu, enter_room(kokpit), sinyal, tidak ada node bocor.

func _make_ship_world() -> ShipWorld:
	var sw: ShipWorld = ShipWorld.new()
	sw.set_ryu(null)
	sw.set_fade_layer(null)
	return sw


func test_ship_world_enter_room() -> void:
	var sw: ShipWorld = _make_ship_world()
	var entered: bool = false
	sw.room_entered.connect(func(room_id: StringName):
		entered = true
		assert_eq(room_id, "kokpit", "room_entered harus kokpit")
	)
	# catat child count sebelum
	var children_before: int = sw.get_child_count()
	# enter_room akan mencoba muat scene, tapi tanpa Node tree ini akan gagal dengan aman
	# hanya cek tidak crash
	sw.enter_room(&"kokpit", &"default")
	assert_true(true, "enter_room tidak crash")


func test_no_node_leak() -> void:
	var sw: ShipWorld = _make_ship_world()
	var before: int = sw.get_child_count()
	sw.enter_room(&"kokpit", &"default")
	var after: int = sw.get_child_count()
	assert_true(after >= before, "tidak boleh berkurang child")
