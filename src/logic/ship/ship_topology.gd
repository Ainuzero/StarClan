class_name ShipTopology
extends RefCounted
# S2: graf topologi kapal, dibangun dari tabel rooms (data/ship_layout.json)
# dan doors (data/ship_doors.json).
#   neighbors(room_id) -> Array[StringName]
#   path(a, b) -> Array[StringName]  (BFS, termasuk a & b; kosong bila tak terhubung)
#   door_between(a, b) -> StringName   ("" bila tak ada pintu langsung)
#   rooms() -> Array[StringName]
#   is_dead_end(room_id) -> bool


var _rooms: Array[StringName] = []
var _neighbors: Dictionary = {}  # StringName -> Array[StringName]
var _doors: Dictionary = {}  # String "a|b" -> StringName (door id)


static func from_files(rooms_path: String, doors_path: String) -> ShipTopology:
	var t: ShipTopology = ShipTopology.new()
	t._load_rooms(rooms_path)
	t._load_doors(doors_path)
	return t


static func from_data(rooms: Array, doors: Array) -> ShipTopology:
	var t: ShipTopology = ShipTopology.new()
	for room_def: Dictionary in rooms:
		t._add_room(StringName(str(room_def.get("room_id", ""))))
	for door_def: Dictionary in doors:
		t._add_door(
			StringName(str(door_def.get("door", ""))),
			StringName(str(door_def.get("from", ""))),
			StringName(str(door_def.get("to", "")))
		)
	return t


func _load_rooms(path: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("ShipTopology: tidak bisa buka %s" % path)
		return
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		push_warning("ShipTopology: JSON invalid %s" % path)
		return
	for room_def: Dictionary in (parsed as Dictionary).get("rooms", []) as Array:
		_add_room(StringName(str(room_def.get("room_id", ""))))


func _load_doors(path: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("ShipTopology: tidak bisa buka %s" % path)
		return
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		push_warning("ShipTopology: JSON invalid %s" % path)
		return
	for door_def: Dictionary in (parsed as Dictionary).get("doors", []) as Array:
		_add_door(
			StringName(str(door_def.get("door", ""))),
			StringName(str(door_def.get("from", ""))),
			StringName(str(door_def.get("to", "")))
		)


func _add_room(room_id: StringName) -> void:
	if room_id == StringName("") or room_id in _rooms:
		return
	_rooms.append(room_id)
	_neighbors[room_id] = [] as Array[StringName]


func _add_door(door_id: StringName, a: StringName, b: StringName) -> void:
	if door_id == StringName("") or a == StringName("") or b == StringName(""):
		return
	if not _neighbors.has(a):
		_add_room(a)
	if not _neighbors.has(b):
		_add_room(b)
	var na: Array[StringName] = _neighbors[a]
	var nb: Array[StringName] = _neighbors[b]
	if not na.has(b):
		na.append(b)
	if not nb.has(a):
		nb.append(a)
	_neighbors[a] = na
	_neighbors[b] = nb
	_doors["%s|%s" % [str(a), str(b)]] = door_id
	_doors["%s|%s" % [str(b), str(a)]] = door_id


func rooms() -> Array[StringName]:
	var out: Array[StringName] = _rooms.duplicate()
	out.sort()
	return out


func neighbors(room_id: StringName) -> Array[StringName]:
	var out: Array[StringName] = _neighbors.get(room_id, [] as Array[StringName]) as Array[StringName]
	out.sort()
	return out


func door_between(a: StringName, b: StringName) -> StringName:
	return StringName(str(_doors.get("%s|%s" % [str(a), str(b)], "")))


func path(a: StringName, b: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	if not _neighbors.has(a) or not _neighbors.has(b):
		return out
	if a == b:
		out.append(a)
		return out
	var visited: Dictionary = {a: true}
	var queue: Array[StringName] = [a]
	var came: Dictionary = {}
	while queue.size() > 0:
		var cur: StringName = queue.pop_front()
		for nb: StringName in neighbors(cur):
			if visited.has(nb):
				continue
			visited[nb] = true
			came[nb] = cur
			if nb == b:
				var node: StringName = b
				while true:
					out.push_front(node)
					if node == a:
						break
					node = StringName(str(came[node]))
				return out
			queue.append(nb)
	return out


func is_dead_end(room_id: StringName) -> bool:
	return neighbors(room_id).size() <= 1


func door_count() -> int:
	var seen: Dictionary = {}
	for key: String in _doors.keys():
		var parts: PackedStringArray = key.split("|")
		if parts.size() == 2 and parts[0] < parts[1]:
			seen[key] = true
	return seen.size()
