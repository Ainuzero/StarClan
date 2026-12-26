extends TestCase
# test_room_grid.gd: jalur kokpit dari spawn ke pintu ada; solid tidak walkable; tak terjangkau -> kosong.

func _make_grid() -> RoomGrid:
	var layout := RoomLayout.from_file(&"kokpit", "res://data/rooms/kokpit.json")
	return RoomGrid.build(layout)


func test_grid_walkable_spawn() -> void:
	var grid: RoomGrid = _make_grid()
	assert_true(grid.is_walkable(Vector2i(3, 6)), "spawn [3,6] harus walkable")


func test_grid_solid_not_walkable() -> void:
	var grid: RoomGrid = _make_grid()
	assert_false(grid.is_walkable(Vector2i(0, 0)), "dinding [0,0] tidak walkable")


func test_find_path_exists() -> void:
	var grid: RoomGrid = _make_grid()
	var path: Array[Vector2i] = grid.find_path(Vector2i(3, 6), Vector2i(10, 9))
	assert_true(path.size() > 0, "jalur dari spawn ke pintu harus ada")


func test_find_path_unreachable_empty() -> void:
	var grid: RoomGrid = _make_grid()
	# [0,0] adalah dinding, jadi tidak bisa dicapai
	var path: Array[Vector2i] = grid.find_path(Vector2i(3, 6), Vector2i(0, 0))
	assert_true(path.is_empty(), "jalur ke dinding harus kosong")


func test_nearest_walkable() -> void:
	var grid: RoomGrid = _make_grid()
	var nearest: Vector2i = grid.nearest_walkable(Vector2i(0, 0))
	assert_true(grid.is_walkable(nearest), "terdekat harus walkable")


func test_cell_to_world() -> void:
	var layout := RoomLayout.from_file(&"kokpit", "res://data/rooms/kokpit.json")
	var grid: RoomGrid = RoomGrid.build(layout)
	var world: Vector2 = grid.cell_to_world(Vector2i(3, 6))
	assert_near(world.x, 56.0, 0.001, "grid cell_to_world x harus 56")
	assert_near(world.y, 104.0, 0.001, "grid cell_to_world y harus 104")
