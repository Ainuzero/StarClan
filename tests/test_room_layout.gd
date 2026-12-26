extends TestCase
# test_room_layout.gd: kedua layout valid, ukuran baris konsisten, setiap pintu ada di ship_doors.

func test_kokpit_layout_valid() -> void:
	var layout := RoomLayout.from_file(&"kokpit", "res://data/rooms/kokpit.json")
	var errors: Array[String] = layout.validate()
	assert_true(errors.is_empty(), "kokpit layout harus valid: " + errors.join(", "))
	assert_eq(layout.size.x, 20, "kokpit width harus 20")
	assert_eq(layout.size.y, 12, "kokpit height harus 12")


func test_ruang_tengah_layout_valid() -> void:
	var layout := RoomLayout.from_file(&"ruang_tengah", "res://data/rooms/ruang_tengah.json")
	var errors: Array[String] = layout.validate()
	assert_true(errors.is_empty(), "ruang_tengah layout harus valid: " + errors.join(", "))
	assert_eq(layout.size.x, 24, "ruang_tengah width harus 24")
	assert_eq(layout.size.y, 14, "ruang_tengah height harus 14")


func test_room_id_set() -> void:
	var layout := RoomLayout.from_file(&"kokpit", "res://data/rooms/kokpit.json")
	assert_eq(layout.room_id, "kokpit", "room_id harus kokpit")


func test_spawn_default() -> void:
	var layout := RoomLayout.from_file(&"kokpit", "res://data/rooms/kokpit.json")
	var spawn: Array[int] = layout.get_spawn(&"default")
	assert_true(spawn.size() == 2, "default spawn harus 2 elemen")
	assert_eq(spawn[0], 3, "default spawn x harus 3")
	assert_eq(spawn[1], 6, "default spawn y harus 6")


func test_is_cell_walkable() -> void:
	var layout := RoomLayout.from_file(&"kokpit", "res://data/rooms/kokpit.json")
	assert_true(layout.is_cell_walkable(Vector2i(3, 6)), "sel [3,6] harus walkable")
	assert_false(layout.is_cell_walkable(Vector2i(0, 0)), "sel [0,0] dinding tidak walkable")


func test_cell_to_world() -> void:
	var layout := RoomLayout.from_file(&"kokpit", "res://data/rooms/kokpit.json")
	var world: Vector2 = layout.cell_to_world(Vector2i(3, 6))
	assert_near(world.x, 56.0, 0.001, "cell_to_world x harus 56")
	assert_near(world.y, 104.0, 0.001, "cell_to_world y harus 104")
