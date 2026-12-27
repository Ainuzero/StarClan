extends TestCase
# test_ship_world.gd (headless): ShipLayout memuat peta kapal, grid A* bisa dihitung,
# spawn & pintu terjangkau, dan fast travel debug bekerja.

func _layout() -> ShipLayout:
	return ShipLayout.load_file()


func test_layout_loads() -> void:
	var layout: ShipLayout = _layout()
	assert_eq(layout.size.x, 44, "lebar peta global 44 tile")
	assert_eq(layout.size.y, 24, "tinggi peta global 24 tile")
	assert_eq(layout.regions.size(), 10, "10 ruangan")
	assert_eq(layout.doors.size() > 0, true, "ada daftar pintu")


func test_all_regions_present() -> void:
	var layout: ShipLayout = _layout()
	for room_id: String in ["kokpit", "ruang_tengah", "ruang_meeting", "pentri", "kamar_ryu",
			"kamar_mandi_ryu", "kamar_kru", "kamar_mandi_kru", "storage", "ruang_mesin"]:
		assert_false(layout.region(StringName(room_id)).is_empty(), "ruangan %s ada" % room_id)


func test_grid_walkable_spawn() -> void:
	var layout: ShipLayout = _layout()
	var grid: RoomGrid = RoomGrid.build(layout)
	var cell: Vector2i = layout.spawn_cell(&"kokpit", &"default")
	assert_true(grid.is_walkable(cell), "spawn default kokpit walkable")


func test_path_spawn_to_door() -> void:
	var layout: ShipLayout = _layout()
	var grid: RoomGrid = RoomGrid.build(layout)
	var start: Vector2i = layout.spawn_cell(&"kokpit", &"default")
	var door_cell: Vector2i = Vector2i(18, 5)  # d_kokpit_tengah
	var path: Array[Vector2i] = grid.find_path(start, door_cell)
	assert_true(path.size() > 0, "jalur spawn -> pintu d_kokpit_tengah ada")


func test_path_across_ship() -> void:
	var layout: ShipLayout = _layout()
	var grid: RoomGrid = RoomGrid.build(layout)
	var start: Vector2i = layout.spawn_cell(&"kokpit", &"default")
	var target: Vector2i = layout.spawn_cell(&"ruang_mesin", &"default")
	var path: Array[Vector2i] = grid.find_path(start, target)
	assert_true(path.size() > 0, "jalur kokpit -> ruang_mesin ada (lewat lorong)")


func test_every_door_reachable() -> void:
	var layout: ShipLayout = _layout()
	var grid: RoomGrid = RoomGrid.build(layout)
	var start: Vector2i = layout.spawn_cell(&"kokpit", &"default")
	for door: Dictionary in layout.doors:
		for c: Array in door.get("cells", []) as Array:
			var path: Array[Vector2i] = grid.find_path(start, Vector2i(int(c[0]), int(c[1])))
			assert_true(path.size() > 0, "pintu %s terjangkau" % str(door.get("id", "")))


func test_region_at_cell() -> void:
	var layout: ShipLayout = _layout()
	assert_eq(layout.region_at(layout.spawn_cell(&"kokpit", &"default")), "kokpit", "sel spawn kokpit -> region kokpit")
	assert_eq(layout.region_at(Vector2i(2, 7)), "lorong", "sel lorong -> region lorong")


func test_cell_world_roundtrip() -> void:
	var layout: ShipLayout = _layout()
	var cell: Vector2i = Vector2i(18, 8)
	var world: Vector2 = layout.cell_to_world(cell)
	assert_eq(layout.world_to_cell(world), cell, "cell <-> world bolak-balik")


func test_tile_size_is_32() -> void:
	var layout: ShipLayout = _layout()
	assert_eq(ShipLayout.TILE_SIZE, 32, "tile 32 px")
	var world: Vector2 = layout.cell_to_world(Vector2i(1, 1))
	assert_near(world.x, 48.0, 0.001, "tengah sel (1,1) = 48 px")
