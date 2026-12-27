extends TestCase
# test_ship_world.gd (headless): ShipWorld+Ryu, enter_room(kokpit), sinyal room_entered, tanpa node bocor.
# Node tidak dimasukkan ke SceneTree (root sedang setup saat tes jalan), jadi
# ShipWorld memuat tabel layout secara lazy dan semua node di-free() di teardown.

var _sw: ShipWorld = null
var _ryu: Ryu = null
var _entered: StringName = ""


func setup() -> void:
	DataDB.load_all()
	_sw = ShipWorld.new()
	_ryu = Ryu.new()
	_sw.set_ryu(_ryu)
	_sw.room_entered.connect(_on_room_entered)


func teardown() -> void:
	if _ryu != null and is_instance_valid(_ryu):
		_ryu.free()
	_ryu = null
	if _sw != null and is_instance_valid(_sw):
		_sw.free()
	_sw = null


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


func test_path_between_spawn_and_door() -> void:
	_sw.enter_room(&"kokpit", &"default")
	var grid: RoomGrid = _sw.get_grid()
	var path: Array[Vector2i] = grid.find_path(Vector2i(3, 6), Vector2i(10, 10))
	assert_true(path.size() > 0, "jalur spawn -> pintu harus ada")


func test_topology_built() -> void:
	assert_true(_sw.get_topology() != null, "ShipWorld punya topologi")
	assert_eq(_sw.get_topology().rooms().size(), 10, "topologi berisi 10 ruangan")


func test_fast_travel_kokpit_to_ruang_mesin() -> void:
	_sw.enter_room(&"kokpit", &"default")
	# lambda GDScript menangkap variabel lokal BY VALUE -> pakai Dictionary (reference)
	var result: Dictionary = {}
	EventBus.ship_fast_traveled.connect(func(from_room: StringName, target: StringName, door_count: int) -> void:
		result["to"] = target
		result["doors"] = door_count
	)
	assert_true(_sw.fast_travel(&"ruang_mesin"), "fast travel ke ruang_mesin berhasil")
	assert_eq(str(result.get("to", "")), "ruang_mesin", "tujuan ruang_mesin")
	assert_eq(int(result.get("doors", -1)), 3, "kokpit -> ruang_tengah -> storage -> ruang_mesin = 3 pintu")
	assert_eq(_sw.get_current_room().room_id, "ruang_mesin", "sekarang di ruang_mesin")


func test_fast_travel_same_room_rejected() -> void:
	_sw.enter_room(&"kokpit", &"default")
	assert_false(_sw.fast_travel(&"kokpit"), "fast travel ke ruangan yang sama ditolak")


func test_input_locked_blocks_fast_travel() -> void:
	_sw.enter_room(&"kokpit", &"default")
	_sw.input_locked = true
	assert_false(_sw.fast_travel(&"ruang_tengah"), "input_locked memblokir fast travel")
	_sw.input_locked = false
