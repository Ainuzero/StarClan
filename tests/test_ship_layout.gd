extends TestCase
# test_ship_layout.gd: peta kapal sebagai SATU grid global - semua ruangan terhubung.

func _layout() -> ShipLayout:
	return ShipLayout.load_file()


func test_ten_regions() -> void:
	var layout: ShipLayout = _layout()
	assert_eq(layout.regions.size(), 10, "10 region di satu peta")


func test_regions_do_not_overlap() -> void:
	var layout: ShipLayout = _layout()
	var rects: Array = []
	for reg: Dictionary in layout.regions:
		rects.append(reg.get("rect", [0, 0, 0, 0]))
	for i: int in range(rects.size()):
		for j: int in range(i + 1, rects.size()):
			var a: Array = rects[i]
			var b: Array = rects[j]
			var overlap_x: bool = int(a[0]) < int(b[0]) + int(b[2]) and int(b[0]) < int(a[0]) + int(a[2])
			var overlap_y: bool = int(a[1]) < int(b[1]) + int(b[3]) and int(b[1]) < int(a[1]) + int(a[3])
			assert_false(overlap_x and overlap_y, "region %d & %d tidak tumpang tindih" % [i, j])


func test_corridors_present() -> void:
	var layout: ShipLayout = _layout()
	# lorong A: baris 6-7 harus lantai panjang
	var row6: String = str(layout.floor[6])
	assert_true(row6.count(".") > 20, "Lorong A (baris 6) lantai panjang")
	var row14: String = str(layout.floor[14])
	assert_true(row14.count(".") > 20, "Lorong B (baris 14) lantai panjang")


func test_door_cells_are_floor() -> void:
	var layout: ShipLayout = _layout()
	for door: Dictionary in layout.doors:
		for c: Array in door.get("cells", []) as Array:
			assert_eq(layout.floor_at(Vector2i(int(c[0]), int(c[1]))), ".", "sel pintu %s adalah lantai" % str(door.get("id", "")))


func test_walls_surround_floor() -> void:
	var layout: ShipLayout = _layout()
	# setiap sel lantai non-batas punya dinding di sekitarnya (tidak ada lobong tak bermuka)
	var leak: int = 0
	for y: int in range(layout.size.y):
		for x: int in range(layout.size.x):
			if layout.floor_at(Vector2i(x, y)) != ".":
				continue
			if x == 0 or y == 0 or x == layout.size.x - 1 or y == layout.size.y - 1:
				continue
			for dy: int in [-1, 0, 1]:
				for dx: int in [-1, 0, 1]:
					if dx == 0 and dy == 0:
						continue
					var n: Vector2i = Vector2i(x + dx, y + dy)
					if layout.floor_at(n) == ".":
						continue
					if layout.wall_at(n) != "#":
						leak += 1
	assert_eq(leak, 0, "tidak ada celah dinding tanpa pintu")


func test_rooms_have_props_and_lights() -> void:
	var layout: ShipLayout = _layout()
	for reg: Dictionary in layout.regions:
		var room_id: String = str(reg.get("room_id", ""))
		assert_true((reg.get("props", []) as Array).size() >= 4, "%s punya minimal 4 prop" % room_id)
		assert_true((reg.get("lights", []) as Array).size() >= 2, "%s punya minimal 2 lampu" % room_id)
