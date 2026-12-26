extends TestCase
# test_ship_world.gd (headless): ShipWorld+Ryu, enter_room(kokpit), sinyal room_entered, tanpa node bocor.

var _sw: ShipWorld = null
var _ryu: Ryu = null
var _entered: StringName = ""


func setup() -> void:
	DataDB.load_all()
	_sw = ShipWorld.new()
	_ryu = Ryu.new()
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(_sw)
	_sw.set_ryu(_ryu)
	_sw.room_entered.connect(_on_room_entered)


func teardown() -> void:
	if _sw != null and is_instance_valid(_sw):
		_sw.queue_free()
	_sw = null
	_ryu = null


func _on_room_entered(room_id: StringName) -> void:
	_entered = room_id


func test_enter_room_kokpit_emits_signal() -> void:
	_entered = ""
	_sw.enter_room(&"kokpit", &"default")
	assert_eq(_entered, "kokpit", "room_entered harus kokpit")
	assert_true(_sw.get_current_room() != null, "ruangan harus dibangun")
	assert_true(_sw.get_grid() != null, "grid harus dibuat")


func test_ryu_on_walkable_spawn() -> void:
	_sw.enter_room(&"kokpit", &"default")
	var grid: RoomGrid = _sw.get_grid()
	var cell: Vector2i = grid.world_to_cell(_ryu.position)
	assert_true(grid.is_walkable(cell), "Ryu harus di sel walkable")


func test_room_exited_emitted_on_switch() -> void:
	_entered = ""
	_sw.enter_room(&"kokpit", &"default")
	var first: RoomBase = _sw.get_current_room()
	_sw.enter_room(&"ruang_tengah", &"default")
	assert_eq(_entered, "ruang_tengah", "room_entered harus ruang_tengah")
	assert_true(first != _sw.get_current_room(), "ruangan lama harus dilepas")


func test_unknown_room_does_not_crash() -> void:
	_entered = ""
	_sw.enter_room(&"tidak_ada", &"default")
	assert_eq(_entered, "", "room tak dikenal tidak boleh emit room_entered")
