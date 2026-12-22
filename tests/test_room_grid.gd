extends TestCase
# S3: RoomGrid: jalur kokpit spawn -> sel pintu ada; sel solid tidak walkable;
# jalur tak terjangkau -> kosong; jalur terpendek konsisten pada peta fixture.

func setup() -> void:
	DataDB.load_all()


func _fixture_layout() -> RoomLayout:
	return RoomLayout.from_dict({
		"size": [7, 5],
		"floor": ["       ", " ... . ", " ... . ", " ... . ", "       "],
		"walls": ["       ", "       ", "       ", "       ", "       "],
	}, &"fixture")


func test_kokpit_path_to_door() -> void:
	var lay: RoomLayout = RoomLayout.load_room(&"kokpit")
	var grid: RoomGrid = RoomGrid.new()
	grid.setup(lay)
	var a: Vector2i = lay.spawn_cell(&"default")
	var b: Vector2i = Vector2i(9, 11)
	assert_true(grid.is_walkable(a), "spawn walkable")
	assert_true(grid.is_walkable(b), "sel pintu walkable")
	var path: Array[Vector2i] = grid.find_path(a, b)
	assert_true(path.size() > 0, "jalur ke pintu ada")
	if path.size() > 0:
		assert_eq(path[0], a, "jalur mulai di spawn")
		assert_eq(path[path.size() - 1], b, "jalur berakhir di pintu")


func test_solid_console_not_walkable() -> void:
	var lay: RoomLayout = RoomLayout.load_room(&"kokpit")
	var grid: RoomGrid = RoomGrid.new()
	grid.setup(lay)
	assert_false(grid.is_walkable(Vector2i(9, 2)), "konsol navigasi solid")
	assert_false(grid.is_walkable(Vector2i(10, 2)), "konsol navigasi 2 tile")
	assert_true(grid.is_walkable(Vector2i(9, 3)), "sel depan konsol walkable")


func test_unreachable_returns_empty() -> void:
	var grid: RoomGrid = RoomGrid.new()
	grid.setup(_fixture_layout())
	var path: Array[Vector2i] = grid.find_path(Vector2i(1, 1), Vector2i(5, 1))
	assert_eq(path.size(), 0, "sel terpisah -> jalur kosong")


func test_shortest_path_on_fixture() -> void:
	var grid: RoomGrid = RoomGrid.new()
	grid.setup(_fixture_layout())
	var path: Array[Vector2i] = grid.find_path(Vector2i(1, 1), Vector2i(3, 3))
	assert_eq(path.size(), 5, "jalur terpendek 4 langkah = 5 sel")
	assert_eq(path[0], Vector2i(1, 1), "mulai di a")
	assert_eq(path[path.size() - 1], Vector2i(3, 3), "selesai di b")


func test_all_rooms_connected() -> void:
	var room_ids: Array[StringName] = DataDB.ids(&"rooms")
	assert_eq(room_ids.size(), 10, "10 ruangan di tabel rooms")
	for rid: StringName in room_ids:
		var lay: RoomLayout = RoomLayout.load_room(rid)
		assert_true(lay != null, "layout ada " + str(rid))
		if lay == null:
			continue
		var grid: RoomGrid = RoomGrid.new()
		grid.setup(lay)
		var start: Vector2i = lay.spawn_cell(&"default")
		assert_true(grid.is_walkable(start), "spawn default walkable " + str(rid))
		for door: Dictionary in lay.doors:
			for c: Vector2i in RoomLayout.door_cells(door):
				var path: Array[Vector2i] = grid.find_path(start, c)
				assert_true(path.size() > 0, "pintu %s terjangkau di %s" % [str(door.get("door", "")), str(rid)])
		for key: Variant in lay.spawns.keys():
			var sc: Vector2i = RoomLayout.cell_of(lay.spawns[key])
			var p2: Array[Vector2i] = grid.find_path(start, sc)
			assert_true(p2.size() > 0, "spawn '%s' terjangkau di %s" % [str(key), str(rid)])


func test_nearest_walkable_and_coords() -> void:
	var grid: RoomGrid = RoomGrid.new()
	grid.setup(_fixture_layout())
	var near: Vector2i = grid.nearest_walkable(Vector2i(4, 1))
	assert_true(grid.is_walkable(near), "nearest_walkable mengembalikan sel walkable")
	assert_eq(near, Vector2i(3, 1), "sel terdekat dari void")
	assert_eq(grid.cell_to_world(Vector2i(2, 3)), Vector2(40.0, 56.0), "tengah sel 16 px")
	assert_eq(grid.world_to_cell(Vector2(40.0, 56.0)), Vector2i(2, 3), "kebalikan cell_to_world")
