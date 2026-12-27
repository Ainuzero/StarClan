extends TestCase
# test_all_rooms.gd: seluruh ruangan punya isi, spawn & slot walkable, dan semua
# prop interaktif punya baris di tabel interactables.


func _layout() -> ShipLayout:
	return ShipLayout.load_file()


func test_every_region_has_spawns() -> void:
	var layout: ShipLayout = _layout()
	for reg: Dictionary in layout.regions:
		var room_id: String = str(reg.get("room_id", ""))
		var spawns: Dictionary = reg.get("spawns", {}) as Dictionary
		assert_true(spawns.has("default"), "%s punya spawn default" % room_id)


func test_all_spawns_walkable() -> void:
	var layout: ShipLayout = _layout()
	var grid: RoomGrid = RoomGrid.build(layout)
	for reg: Dictionary in layout.regions:
		var room_id: String = str(reg.get("room_id", ""))
		var origin: Array = reg.get("origin", [0, 0]) as Array
		for sname: String in (reg.get("spawns", {}) as Dictionary).keys():
			var s: Array = (reg.get("spawns", {}) as Dictionary)[sname] as Array
			if s.size() < 2:
				continue
			var pos: Vector2i = Vector2i(int(s[0]) + int(origin[0]), int(s[1]) + int(origin[1]))
			assert_true(grid.is_walkable(pos), "spawn '%s' (%s) walkable" % [sname, room_id])


func test_interactable_props_have_table_row() -> void:
	DataDB.load_all()
	var layout: ShipLayout = _layout()
	for reg: Dictionary in layout.regions:
		var room_id: String = str(reg.get("room_id", ""))
		for p: Dictionary in reg.get("props", []) as Array:
			var raw: Variant = p.get("interact", "")
			if raw == null:
				continue
			var interact_id: String = str(raw)
			if interact_id.is_empty():
				continue
			assert_true(DataDB.has_table(&"interactables"), "tabel interactables ada")
			var row: Dictionary = DataDB.row(&"interactables", StringName(interact_id))
			assert_false(row.is_empty(), "interactable '%s' ada di tabel" % interact_id)
			if not row.is_empty():
				assert_eq(str(row.get("room", "")), room_id, "interactable '%s' milik %s" % [interact_id, room_id])


func test_all_rooms_reachable_from_cockpit() -> void:
	var layout: ShipLayout = _layout()
	var grid: RoomGrid = RoomGrid.build(layout)
	var start: Vector2i = layout.spawn_cell(&"kokpit", &"default")
	for reg: Dictionary in layout.regions:
		var room_id: String = str(reg.get("room_id", ""))
		var origin: Array = reg.get("origin", [0, 0]) as Array
		for sname: String in (reg.get("spawns", {}) as Dictionary).keys():
			var s: Array = (reg.get("spawns", {}) as Dictionary)[sname] as Array
			if s.size() < 2:
				continue
			var pos: Vector2i = Vector2i(int(s[0]) + int(origin[0]), int(s[1]) + int(origin[1]))
			var path: Array[Vector2i] = grid.find_path(start, pos)
			assert_true(path.size() > 0, "spawn '%s' (%s) terjangkau" % [sname, room_id])


func test_room_ids_unique() -> void:
	var layout: ShipLayout = _layout()
	var seen: Dictionary = {}
	for reg: Dictionary in layout.regions:
		var room_id: String = str(reg.get("room_id", ""))
		assert_false(seen.has(room_id), "room id '%s' unik" % room_id)
		seen[room_id] = true
