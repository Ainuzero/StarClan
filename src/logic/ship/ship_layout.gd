class_name ShipLayout
extends RefCounted
## Validated data model for the walkable Saber interior.

const ROOM_IDS: Array[StringName] = [
	&"kokpit", &"ruang_tengah", &"ruang_meeting", &"kamar_ryu",
	&"kamar_mandi_ryu", &"kamar_kru", &"kamar_mandi_kru",
	&"pentri", &"storage", &"ruang_mesin",
]
const DOOR_IDS: Array[StringName] = [
	&"d_kokpit_tengah", &"d_tengah_meeting", &"d_tengah_pentri",
	&"d_tengah_kamar_ryu", &"d_tengah_kamar_kru",
	&"d_kamar_ryu_mandi", &"d_kamar_kru_mandi",
	&"d_tengah_storage", &"d_storage_mesin",
]
const SIDES: Array[String] = ["top", "bottom", "left", "right"]

var size: Vector2i = Vector2i.ZERO
var rooms: Dictionary = {}
var doors: Dictionary = {}
var interactables: Dictionary = {}


func load_data(layout_data: Dictionary, door_data: Dictionary, prop_data: Dictionary) -> void:
	size = Vector2i(int(layout_data.get("width", 0)), int(layout_data.get("height", 0)))
	rooms = _index_rows(layout_data.get("rows", []))
	doors = _index_rows(door_data.get("rows", []))
	interactables = _index_rows(prop_data.get("rows", []))


func validate() -> Array[String]:
	var errors: Array[String] = []
	if size.x <= 0 or size.y <= 0:
		errors.append("ship layout dimensions must be positive")
	_validate_rooms(errors)
	_validate_doors(errors)
	_validate_props(errors)
	if errors.is_empty() and not _all_rooms_connected():
		errors.append("ship room graph is disconnected")
	return errors


func room_ids() -> Array[StringName]:
	var result: Array[StringName] = []
	for room_id: String in rooms:
		result.append(StringName(room_id))
	result.sort()
	return result


func room(room_id: StringName) -> Dictionary:
	return rooms.get(String(room_id), {}) as Dictionary


func door(door_id: StringName) -> Dictionary:
	return doors.get(String(door_id), {}) as Dictionary


func prop(prop_id: StringName) -> Dictionary:
	return interactables.get(String(prop_id), {}) as Dictionary


func room_at(cell: Vector2i) -> StringName:
	for room_id: String in rooms:
		var room: Dictionary = rooms[room_id] as Dictionary
		var rect: Rect2i = _room_rect(room)
		if rect.has_point(cell):
			return StringName(room_id)
	return &""


func path(from_id: StringName, to_id: StringName) -> Array[StringName]:
	if not rooms.has(String(from_id)) or not rooms.has(String(to_id)):
		return []
	var queue: Array[StringName] = [from_id]
	var previous: Dictionary = {String(from_id): ""}
	while not queue.is_empty():
		var current: StringName = queue.pop_front()
		if current == to_id:
			return _rebuild_path(previous, to_id)
		for neighbor: StringName in _neighbors(current):
			if not previous.has(String(neighbor)):
				previous[String(neighbor)] = String(current)
				queue.append(neighbor)
	return []


func _index_rows(rows_value: Variant) -> Dictionary:
	var indexed: Dictionary = {}
	if not rows_value is Array:
		return indexed
	for row_value: Variant in rows_value as Array:
		if row_value is Dictionary:
			var row: Dictionary = row_value as Dictionary
			var row_id: String = str(row.get("id", ""))
			if not row_id.is_empty():
				indexed[row_id] = row
	return indexed


func _validate_rooms(errors: Array[String]) -> void:
	if rooms.size() != ROOM_IDS.size():
		errors.append("expected %d rooms, found %d" % [ROOM_IDS.size(), rooms.size()])
	for expected: StringName in ROOM_IDS:
		if not rooms.has(String(expected)):
			errors.append("missing room '%s'" % String(expected))
	for room_id: String in rooms:
		var rect: Rect2i = _room_rect(rooms[room_id] as Dictionary)
		if rect.size.x < 3 or rect.size.y < 3 or not Rect2i(Vector2i.ZERO, size).encloses(rect):
			errors.append("room '%s' has invalid bounds" % room_id)
	for first_id: String in rooms:
		for second_id: String in rooms:
			if first_id >= second_id:
				continue
			var first_rect: Rect2i = _room_rect(rooms[first_id] as Dictionary)
			var second_rect: Rect2i = _room_rect(rooms[second_id] as Dictionary)
			if first_rect.intersects(second_rect):
				errors.append("rooms '%s' and '%s' overlap" % [first_id, second_id])


func _validate_doors(errors: Array[String]) -> void:
	if doors.size() != DOOR_IDS.size():
		errors.append("expected %d doors, found %d" % [DOOR_IDS.size(), doors.size()])
	for expected: StringName in DOOR_IDS:
		if not doors.has(String(expected)):
			errors.append("missing door '%s'" % String(expected))
	for door_id: String in doors:
		var door: Dictionary = doors[door_id] as Dictionary
		var a: String = str(door.get("room_a", ""))
		var b: String = str(door.get("room_b", ""))
		var side_a: String = str(door.get("side_a", ""))
		var side_b: String = str(door.get("side_b", ""))
		if not rooms.has(a) or not rooms.has(b) or a == b:
			errors.append("door '%s' references invalid rooms" % door_id)
		if not SIDES.has(side_a) or not SIDES.has(side_b):
			errors.append("door '%s' has invalid wall side" % door_id)
		var cell: Variant = door.get("cell", [])
		if not cell is Array or (cell as Array).size() != 2:
			errors.append("door '%s' needs a 2D cell" % door_id)
		elif int(door.get("width", 0)) < 1:
			errors.append("door '%s' width must be positive" % door_id)
		elif rooms.has(a) and rooms.has(b) and not _door_geometry_valid(door):
			errors.append("door '%s' does not fit its connected room walls" % door_id)


func _validate_props(errors: Array[String]) -> void:
	for prop_id: String in interactables:
		var prop: Dictionary = interactables[prop_id] as Dictionary
		var room_id: String = str(prop.get("room_id", ""))
		var cell: Variant = prop.get("cell", [])
		if not rooms.has(room_id):
			errors.append("interactable '%s' references missing room" % prop_id)
			continue
		if str(prop.get("action", "")).is_empty() or str(prop.get("name_key", "")).is_empty():
			errors.append("interactable '%s' needs an action and name key" % prop_id)
		if not cell is Array or (cell as Array).size() != 2:
			errors.append("interactable '%s' needs a 2D cell" % prop_id)
			continue
		var cell_pos: Vector2i = Vector2i(int((cell as Array)[0]), int((cell as Array)[1]))
		if not _room_rect(rooms[room_id] as Dictionary).has_point(cell_pos):
			errors.append("interactable '%s' is outside room '%s'" % [prop_id, room_id])


func _all_rooms_connected() -> bool:
	if rooms.is_empty():
		return false
	var start_id: StringName = ROOM_IDS[0]
	var visited: Dictionary = {String(start_id): true}
	var queue: Array[StringName] = [start_id]
	while not queue.is_empty():
		for neighbor: StringName in _neighbors(queue.pop_front()):
			if not visited.has(String(neighbor)):
				visited[String(neighbor)] = true
				queue.append(neighbor)
	return visited.size() == rooms.size()


func _door_geometry_valid(door_data: Dictionary) -> bool:
	var room_a: Dictionary = room(StringName(str(door_data.get("room_a", ""))))
	var room_b: Dictionary = room(StringName(str(door_data.get("room_b", ""))))
	var rect_a: Rect2i = _room_rect(room_a)
	var rect_b: Rect2i = _room_rect(room_b)
	var sides_match: bool = (
		(door_data.get("side_a") == "right" and door_data.get("side_b") == "left")
		or (door_data.get("side_a") == "left" and door_data.get("side_b") == "right")
		or (door_data.get("side_a") == "bottom" and door_data.get("side_b") == "top")
		or (door_data.get("side_a") == "top" and door_data.get("side_b") == "bottom")
	)
	if not sides_match:
		return false
	var cell: Array = door_data.get("cell", []) as Array
	var x: int = int(cell[0])
	var y: int = int(cell[1])
	var width: int = int(door_data.get("width", 0))
	match str(door_data.get("side_a", "")):
		"right":
			return rect_a.end.x == rect_b.position.x and x == rect_a.end.x - 1 and y >= maxi(rect_a.position.y, rect_b.position.y) and y + width <= mini(rect_a.end.y, rect_b.end.y)
		"left":
			return rect_b.end.x == rect_a.position.x and x == rect_b.end.x - 1 and y >= maxi(rect_a.position.y, rect_b.position.y) and y + width <= mini(rect_a.end.y, rect_b.end.y)
		"bottom":
			return rect_a.end.y == rect_b.position.y and y == rect_a.end.y - 1 and x >= maxi(rect_a.position.x, rect_b.position.x) and x + width <= mini(rect_a.end.x, rect_b.end.x)
		"top":
			return rect_b.end.y == rect_a.position.y and y == rect_b.end.y - 1 and x >= maxi(rect_a.position.x, rect_b.position.x) and x + width <= mini(rect_a.end.x, rect_b.end.x)
	return false


func _neighbors(room_id: StringName) -> Array[StringName]:
	var result: Array[StringName] = []
	for door_id: String in doors:
		var door: Dictionary = doors[door_id] as Dictionary
		var a: StringName = StringName(str(door.get("room_a", "")))
		var b: StringName = StringName(str(door.get("room_b", "")))
		if a == room_id:
			result.append(b)
		elif b == room_id:
			result.append(a)
	return result


func _rebuild_path(previous: Dictionary, target: StringName) -> Array[StringName]:
	var reversed: Array[StringName] = [target]
	var current: String = str(previous.get(String(target), ""))
	while not current.is_empty():
		reversed.append(StringName(current))
		current = str(previous.get(current, ""))
	reversed.reverse()
	return reversed


func _room_rect(room: Dictionary) -> Rect2i:
	var raw: Variant = room.get("rect", [])
	if not raw is Array or (raw as Array).size() != 4:
		return Rect2i()
	var values: Array = raw as Array
	return Rect2i(
		Vector2i(int(values[0]), int(values[1])),
		Vector2i(int(values[2]), int(values[3]))
	)
