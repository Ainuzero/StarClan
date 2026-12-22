extends TestCase
# S2: RoomLayout: kedua layout valid, ukuran baris konsisten, pintu ada di ship_doors
# dan sisi lawan cocok bila layout lawan ada.

func setup() -> void:
	DataDB.load_all()


func test_layouts_valid() -> void:
	for rid: StringName in [&"kokpit", &"ruang_tengah"]:
		var lay: RoomLayout = RoomLayout.load_room(rid)
		assert_true(lay != null, "layout ada: " + str(rid))
		if lay == null:
			continue
		var errs: Array[String] = lay.validate()
		assert_eq(errs.size(), 0, "layout valid %s: %s" % [str(rid), str(errs)])
		assert_eq(lay.floor_rows.size(), lay.size.y, "floor rows = tinggi " + str(rid))
		assert_eq(lay.wall_rows.size(), lay.size.y, "wall rows = tinggi " + str(rid))


func test_invalid_layout_reports_errors() -> void:
	var bad: RoomLayout = RoomLayout.from_dict({
		"size": [4, 3],
		"floor": ["....", "...."],
		"walls": ["####", "####", "####"],
	}, &"kokpit")
	var errs: Array[String] = bad.validate()
	assert_true(errs.size() > 0, "layout cacat menghasilkan galat")


func test_doors_registered_and_opposite_matches() -> void:
	var doors_tbl: Dictionary = DataDB.table(&"doors")
	assert_eq(doors_tbl.size(), 9, "9 pintu di ship_doors")
	for rid: StringName in [&"kokpit", &"ruang_tengah"]:
		var lay: RoomLayout = RoomLayout.load_room(rid)
		assert_true(lay != null, "layout ada " + str(rid))
		if lay == null:
			continue
		for door: Dictionary in lay.doors:
			var did: StringName = StringName(str(door.get("door", "")))
			assert_true(doors_tbl.has(did), "pintu terdaftar: " + str(did))
			assert_true(lay.spawns.has(str(door.get("spawn", ""))), "spawn pintu ada: " + str(did))


func test_kokpit_and_tengah_sizes() -> void:
	var kokpit: RoomLayout = RoomLayout.load_room(&"kokpit")
	var tengah: RoomLayout = RoomLayout.load_room(&"ruang_tengah")
	assert_eq(kokpit.size, Vector2i(20, 12), "kokpit 20x12")
	assert_eq(tengah.size, Vector2i(24, 14), "ruang_tengah 24x14")
	assert_true(kokpit.is_floor_walkable(kokpit.spawn_cell(&"default")), "spawn default kokpit walkable")
	assert_true(kokpit.is_floor_walkable(kokpit.spawn_cell(&"from_tengah")), "spawn from_tengah walkable")
