extends TestCase
# test_all_rooms.gd: 10 layout valid; tiap spawn dari pintu mendarat di sel walkable
# di sisi benar; setiap sel pintu berpasangan dengan layout lain (nama spawn ada);
# semua prop interaktif punya baris di tabel interactables.

const ROOM_FILES: Array[String] = [
	"kokpit", "ruang_tengah", "ruang_meeting", "pentri", "kamar_ryu",
	"kamar_mandi_ryu", "kamar_kru", "kamar_mandi_kru", "storage", "ruang_mesin",
]


func _layout(room_id: String) -> RoomLayout:
	return RoomLayout.from_file(StringName(room_id), "res://data/rooms/%s.json" % room_id)


func _door_table() -> Dictionary:
	var out: Dictionary = {}
	var file: FileAccess = FileAccess.open("res://data/ship_doors.json", FileAccess.READ)
	if file == null:
		return out
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		for door_def: Dictionary in (parsed as Dictionary).get("doors", []) as Array:
			out[str(door_def.get("door", ""))] = door_def
	return out


func test_all_layouts_valid() -> void:
	for room_id: String in ROOM_FILES:
		var layout: RoomLayout = _layout(room_id)
		var errors: Array[String] = layout.validate()
		assert_true(errors.is_empty(), "layout %s valid: %s" % [room_id, str(errors)])


func test_every_room_has_default_spawn() -> void:
	for room_id: String in ROOM_FILES:
		var layout: RoomLayout = _layout(room_id)
		assert_true(layout.spawns.has("default"), "%s punya spawn default" % room_id)
		var spawn: Array = layout.get_spawn(&"default")
		if spawn.size() >= 2:
			var cell: Vector2i = Vector2i(int(spawn[0]), int(spawn[1]))
			assert_true(layout.is_cell_walkable(cell), "%s default spawn walkable" % room_id)


func test_door_spawns_exist_and_walkable() -> void:
	for room_id: String in ROOM_FILES:
		var layout: RoomLayout = _layout(room_id)
		for door: Dictionary in layout.doors:
			var spawn_name: String = str(door.get("spawn", ""))
			assert_true(layout.spawns.has(spawn_name), "%s punya spawn '%s' untuk pintu %s" % [room_id, spawn_name, str(door.get("door", ""))])
			if layout.spawns.has(spawn_name):
				var spawn: Array = layout.spawns[spawn_name] as Array
				if spawn.size() >= 2:
					var cell: Vector2i = Vector2i(int(spawn[0]), int(spawn[1]))
					assert_true(layout.is_cell_walkable(cell), "%s spawn '%s' walkable" % [room_id, spawn_name])


func test_doors_paired_between_rooms() -> void:
	var door_table: Dictionary = _door_table()
	for room_id: String in ROOM_FILES:
		var layout: RoomLayout = _layout(room_id)
		for door: Dictionary in layout.doors:
			var door_id: String = str(door.get("door", ""))
			assert_true(door_table.has(door_id), "pintu %s terdaftar di ship_doors" % door_id)
			if not door_table.has(door_id):
				continue
			var entry: Dictionary = door_table[door_id] as Dictionary
			var other: String = str(entry.get("to", "")) if str(entry.get("from", "")) == room_id else str(entry.get("from", ""))
			assert_true(ROOM_FILES.has(other), "pintu %s berpasangan dengan ruangan %s" % [door_id, other])
			# di ruangan lain, spawn dengan nama yang sesuai harus ada
			var other_layout: RoomLayout = _layout(other)
			var needed: String = str(entry.get("to_spawn", "")) if str(entry.get("from", "")) == room_id else str(entry.get("from_spawn", ""))
			assert_true(other_layout.spawns.has(needed), "%s punya spawn '%s' untuk pintu %s" % [other, needed, door_id])


func test_interactable_props_have_table_row() -> void:
	DataDB.load_all()
	for room_id: String in ROOM_FILES:
		var layout: RoomLayout = _layout(room_id)
		for prop: Dictionary in layout.props:
			var raw_interact: Variant = prop.get("interact", "")
			if raw_interact == null:
				continue
			var interact_id: String = str(raw_interact)
			if interact_id.is_empty():
				continue
			assert_true(DataDB.has_table(&"interactables"), "tabel interactables ada")
			var row: Dictionary = DataDB.row(&"interactables", StringName(interact_id))
			assert_false(row.is_empty(), "interactable '%s' ada di tabel" % interact_id)
			if not row.is_empty():
				assert_eq(str(row.get("room", "")), room_id, "interactable '%s' milik %s" % [interact_id, room_id])


func test_room_ids_match_layout_files() -> void:
	var file: FileAccess = FileAccess.open("res://data/ship_layout.json", FileAccess.READ)
	assert_true(file != null, "ship_layout.json terbaca")
	if file == null:
		return
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		fail("ship_layout.json bukan objek")
		return
	var rooms: Array = (parsed as Dictionary).get("rooms", []) as Array
	assert_eq(rooms.size(), 10, "ship_layout punya 10 ruangan")
	var seen: Dictionary = {}
	for room_def: Dictionary in rooms:
		var rid: String = str(room_def.get("room_id", ""))
		assert_false(seen.has(rid), "room id '%s' unik" % rid)
		seen[rid] = true
		var path: String = str(room_def.get("path", ""))
		assert_true(FileAccess.file_exists(path.replace("res://", "res://")), "berkas layout %s ada" % path)
