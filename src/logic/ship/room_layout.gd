class_name RoomLayout
extends RefCounted
# S2: memuat & memvalidasi data/rooms/<room_id>.json.
# Legenda floor: '.'=floor_a, ','=floor_b, ' '=void. Walls: '#'=dinding, ' '=bukan dinding.

const ROOM_DIR: String = "res://data/rooms"
const FLOOR_CHARS: String = "., "
const WALL_CHARS: String = "# "
const DEFAULT_DOOR_WIDTH: int = 2

var room_id: StringName = &""
var size: Vector2i = Vector2i.ZERO
var tileset: StringName = &"tileset.ship"
var floor_rows: Array[String] = []
var wall_rows: Array[String] = []
var props: Array[Dictionary] = []
var doors: Array[Dictionary] = []
var spawns: Dictionary = {}
var slots: Array[Dictionary] = []
var lights: Array[Dictionary] = []
var ambient: String = "ffffff"


static func path_for(id: StringName) -> String:
	return "%s/%s.json" % [ROOM_DIR, str(id)]


static func exists(id: StringName) -> bool:
	return FileAccess.file_exists(path_for(id))


static func load_room(id: StringName) -> RoomLayout:
	var path: String = path_for(id)
	if not FileAccess.file_exists(path):
		push_error("RoomLayout: file ruangan tak ada: " + path)
		return null
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (parsed is Dictionary):
		push_error("RoomLayout: JSON invalid: " + path)
		return null
	return from_dict(parsed as Dictionary, id)


static func from_dict(d: Dictionary, id: StringName = &"") -> RoomLayout:
	var lay: RoomLayout = RoomLayout.new()
	lay.room_id = id
	var sz: Variant = d.get("size", [0, 0])
	if sz is Array and (sz as Array).size() >= 2:
		var arr: Array = sz as Array
		lay.size = Vector2i(int(arr[0]), int(arr[1]))
	lay.tileset = StringName(str(d.get("tileset", "tileset.ship")))
	lay.floor_rows = _to_str_array(d.get("floor", []))
	lay.wall_rows = _to_str_array(d.get("walls", []))
	lay.props = _to_dict_array(d.get("props", []))
	lay.doors = _to_dict_array(d.get("doors", []))
	var sp: Variant = d.get("spawns", {})
	if sp is Dictionary:
		lay.spawns = sp as Dictionary
	lay.slots = _to_dict_array(d.get("slots", []))
	lay.lights = _to_dict_array(d.get("lights", []))
	lay.ambient = str(d.get("ambient", "ffffff"))
	return lay


static func _to_str_array(v: Variant) -> Array[String]:
	var out: Array[String] = []
	if v is Array:
		for item: Variant in v as Array:
			out.append(str(item))
	return out


static func _to_dict_array(v: Variant) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if v is Array:
		for item: Variant in v as Array:
			if item is Dictionary:
				out.append(item as Dictionary)
	return out


static func door_width(door: Dictionary) -> int:
	return int(door.get("width", DEFAULT_DOOR_WIDTH))


static func door_cells(door: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var c: Array = door.get("cell", [0, 0]) as Array
	var origin: Vector2i = Vector2i(int(c[0]), int(c[1]))
	var w: int = door_width(door)
	for i: int in range(w):
		out.append(origin + Vector2i(i, 0))
	return out


static func cell_of(v: Variant) -> Vector2i:
	if v is Array and (v as Array).size() >= 2:
		var arr: Array = v as Array
		return Vector2i(int(arr[0]), int(arr[1]))
	return Vector2i(-1, -1)


func floor_char(cell: Vector2i) -> String:
	if cell.x < 0 or cell.y < 0 or cell.x >= size.x or cell.y >= size.y:
		return " "
	if cell.y >= floor_rows.size():
		return " "
	var row: String = floor_rows[cell.y]
	if cell.x >= row.length():
		return " "
	return row.substr(cell.x, 1)


func wall_char(cell: Vector2i) -> String:
	if cell.x < 0 or cell.y < 0 or cell.x >= size.x or cell.y >= size.y:
		return " "
	if cell.y >= wall_rows.size():
		return " "
	var row: String = wall_rows[cell.y]
	if cell.x >= row.length():
		return " "
	return row.substr(cell.x, 1)


func is_wall(cell: Vector2i) -> bool:
	return wall_char(cell) == "#"


func is_floor_walkable(cell: Vector2i) -> bool:
	var ch: String = floor_char(cell)
	return ch == "." or ch == ","


func spawn_cell(spawn_id: StringName) -> Vector2i:
	if spawns.has(str(spawn_id)):
		return cell_of(spawns[str(spawn_id)])
	if spawns.has("default"):
		return cell_of(spawns["default"])
	return Vector2i(-1, -1)


func validate() -> Array[String]:
	var errors: Array[String] = []
	if size.x <= 0 or size.y <= 0:
		errors.append("ukuran ruangan tidak valid")
		return errors
	_validate_rows(errors)
	_validate_props(errors)
	_validate_doors(errors)
	_validate_points(errors)
	return errors


func _validate_rows(errors: Array[String]) -> void:
	if floor_rows.size() != size.y:
		errors.append("floor: jumlah baris %d != %d" % [floor_rows.size(), size.y])
	if wall_rows.size() != size.y:
		errors.append("walls: jumlah baris %d != %d" % [wall_rows.size(), size.y])
	for y: int in range(floor_rows.size()):
		if floor_rows[y].length() != size.x:
			errors.append("floor baris %d: panjang %d != %d" % [y, floor_rows[y].length(), size.x])
		for x: int in range(floor_rows[y].length()):
			if FLOOR_CHARS.find(floor_rows[y].substr(x, 1)) < 0:
				errors.append("floor[%d,%d]: legenda tak sah '%s'" % [x, y, floor_rows[y].substr(x, 1)])
	for y: int in range(wall_rows.size()):
		if wall_rows[y].length() != size.x:
			errors.append("walls baris %d: panjang %d != %d" % [y, wall_rows[y].length(), size.x])
		for x: int in range(wall_rows[y].length()):
			if WALL_CHARS.find(wall_rows[y].substr(x, 1)) < 0:
				errors.append("walls[%d,%d]: legenda tak sah" % [x, y])


func _validate_props(errors: Array[String]) -> void:
	var solid_cells: Dictionary = {}
	for prop: Dictionary in props:
		var pid: String = str(prop.get("id", ""))
		var origin: Vector2i = cell_of(prop.get("cell", null))
		var fp: Array = prop.get("footprint", [1, 1]) as Array
		var fw: int = int(fp[0])
		var fh: int = int(fp[1])
		if fw <= 0 or fh <= 0:
			errors.append("prop '%s': footprint tidak valid" % pid)
			continue
		if origin.x < 0 or origin.y < 0 or origin.x + fw > size.x or origin.y + fh > size.y:
			errors.append("prop '%s': di luar batas ruangan" % pid)
			continue
		if bool(prop.get("solid", false)):
			_add_solid_cells(errors, solid_cells, pid, origin, fw, fh)
		var inter: Variant = prop.get("interact", null)
		if inter != null and str(inter) != "":
			_check_interact(errors, str(inter))


func _add_solid_cells(
	errors: Array[String], used: Dictionary, pid: String, origin: Vector2i, fw: int, fh: int
) -> void:
	for dy: int in range(fh):
		for dx: int in range(fw):
			var c: Vector2i = origin + Vector2i(dx, dy)
			if not is_floor_walkable(c):
				errors.append("prop solid '%s': sel [%d,%d] bukan lantai walkable" % [pid, c.x, c.y])
			if used.has(c):
				errors.append("prop solid '%s': bertumpuk di [%d,%d]" % [pid, c.x, c.y])
			used[c] = true


func _check_interact(errors: Array[String], interact_id: String) -> void:
	if not DataDB.has_table(&"interactables"):
		errors.append("interactable '%s': tabel interactables tak ada" % interact_id)
		return
	var row: Dictionary = DataDB.row(&"interactables", StringName(interact_id))
	if row.is_empty():
		errors.append("interactable '%s' tak terdaftar" % interact_id)
	elif str(row.get("room", "")) != str(room_id):
		errors.append("interactable '%s' bukan milik ruangan '%s'" % [interact_id, str(room_id)])


func _validate_doors(errors: Array[String]) -> void:
	if not DataDB.has_table(&"doors"):
		if not doors.is_empty():
			errors.append("tabel doors tak ada")
		return
	var seen: Dictionary = {}
	for door: Dictionary in doors:
		var did: String = str(door.get("door", ""))
		if seen.has(did):
			errors.append("pintu ganda dalam satu ruangan: " + did)
		seen[did] = true
		if not DataDB.table(&"doors").has(StringName(did)):
			errors.append("pintu '%s' tak ada di ship_doors" % did)
			continue
		_validate_door_cells(errors, door, did)
		_validate_door_spawn(errors, door, did)
		_validate_door_opposite(errors, door, did)


func _validate_door_cells(errors: Array[String], door: Dictionary, did: String) -> void:
	var cells: Array[Vector2i] = door_cells(door)
	var touches_wall: bool = false
	for c: Vector2i in cells:
		if c.x < 0 or c.y < 0 or c.x >= size.x or c.y >= size.y:
			errors.append("pintu '%s': sel di luar batas" % did)
			return
		if not is_floor_walkable(c):
			errors.append("pintu '%s': sel [%d,%d] tidak walkable" % [did, c.x, c.y])
		for n: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if is_wall(c + n):
				touches_wall = true
	if not touches_wall:
		errors.append("pintu '%s': tidak bertetangga dinding" % did)


func _validate_door_spawn(errors: Array[String], door: Dictionary, did: String) -> void:
	var sp: String = str(door.get("spawn", ""))
	if sp.is_empty() or not spawns.has(sp):
		errors.append("pintu '%s': spawn '%s' tak ada" % [did, sp])
		return
	if not is_floor_walkable(cell_of(spawns[sp])):
		errors.append("pintu '%s': spawn '%s' tidak walkable" % [did, sp])


func _validate_door_opposite(errors: Array[String], door: Dictionary, did: String) -> void:
	var row: Dictionary = DataDB.row(&"doors", StringName(did))
	var other: StringName = _other_room(row)
	if other == &"" or not RoomLayout.exists(other):
		return
	var other_lay: RoomLayout = RoomLayout.load_room(other)
	if other_lay == null:
		return
	var found: bool = false
	for od: Dictionary in other_lay.doors:
		if str(od.get("door", "")) == did:
			found = true
			break
	if not found:
		errors.append("pintu '%s': sisi '%s' tidak punya pintu yang cocok" % [did, str(other)])


func _other_room(door_row: Dictionary) -> StringName:
	var a: StringName = StringName(str(door_row.get("room_a", "")))
	var b: StringName = StringName(str(door_row.get("room_b", "")))
	if a == room_id:
		return b
	if b == room_id:
		return a
	return &""


func _validate_points(errors: Array[String]) -> void:
	for key: Variant in spawns.keys():
		if not is_floor_walkable(cell_of(spawns[key])):
			errors.append("spawn '%s' tidak walkable" % str(key))
	for slot: Dictionary in slots:
		var c: Vector2i = cell_of(slot.get("cell", null))
		if not is_floor_walkable(c):
			errors.append("slot '%s' tidak walkable" % str(slot.get("id", "")))
	for light: Dictionary in lights:
		var lc: Vector2i = cell_of(light.get("cell", null))
		if lc.x < 0 or lc.y < 0 or lc.x >= size.x or lc.y >= size.y:
			errors.append("lampu di luar batas: [%d,%d]" % [lc.x, lc.y])
