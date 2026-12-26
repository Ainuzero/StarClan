class_name RoomLayout
extends RefCounted
# S2: memuat dan memvalidasi data/rooms/<room_id>.json.
# Format: {"size":[w,h], "tileset":"tileset.ship", "floor":[rows], "walls":[rows], "props":[...], "doors":[...], "spawns":{}, "slots":[], "lights":[], "ambient":"hex"}
# Legenda floor: '.'=floor_a ','=floor_b ' '=void (tidak bisa dilalui).
# walls: '#'=dinding. Otomatis: jika sel di bawahnya bukan dinding -> wall_front, selain itu wall_top; sudut -> wall_corner.

const TILE_SIZE: int = 16

var room_id: StringName = ""
var tileset: StringName = ""
var size: Vector2i = Vector2i(0, 0)
var floor: Array = []  # Array[String] per baris (nested typed collection tidak didukung)
var walls: Array = []  # Array[String] per baris
var props: Array[Dictionary] = []
var doors: Array[Dictionary] = []
var spawns: Dictionary = {}
var slots: Array[Dictionary] = []
var lights: Array[Dictionary] = []
var ambient: String = "#2a1a40"


static func from_file(room_id: StringName, path: String) -> RoomLayout:
	var layout: RoomLayout = RoomLayout.new()
	layout.room_id = room_id
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("RoomLayout: tidak bisa buka " + path)
		return layout
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if parsed == null or not (parsed is Dictionary):
		push_error("RoomLayout: JSON invalid: " + path)
		return layout
	var data: Dictionary = parsed as Dictionary
	layout.tileset = StringName(str(data.get("tileset", "tileset.ship")))
	var size_arr: Array = data.get("size", []) as Array
	if size_arr.size() == 2:
		layout.size = Vector2i(int(size_arr[0]), int(size_arr[1]))
	layout.floor = data.get("floor", []) as Array
	layout.walls = data.get("walls", []) as Array
	layout.props = []
	for prop: Dictionary in data.get("props", []) as Array:
		layout.props.append(prop)
	layout.doors = []
	for door: Dictionary in data.get("doors", []) as Array:
		layout.doors.append(door)
	layout.spawns = data.get("spawns", {}) as Dictionary
	layout.slots = []
	for slot: Dictionary in data.get("slots", []) as Array:
		layout.slots.append(slot)
	layout.lights = []
	for light: Dictionary in data.get("lights", []) as Array:
		layout.lights.append(light)
	layout.ambient = str(data.get("ambient", "#2a1a40"))
	return layout


func validate() -> Array[String]:
	var errors: Array[String] = []
	# cek ukuran baris konsisten
	for row: Variant in floor:
		var row_str: String = str(row)
		if row_str.length() != size.x:
			errors.append("baris floor panjang %d != %d" % [row_str.length(), size.x])
			break
	for row: Variant in walls:
		var row_str: String = str(row)
		if row_str.length() != size.x:
			errors.append("baris walls panjang %d != %d" % [row_str.length(), size.x])
			break
	if floor.size() != size.y:
		errors.append("jumlah baris floor %d != %d" % [floor.size(), size.y])
	if walls.size() != size.y:
		errors.append("jumlah baris walls %d != %d" % [walls.size(), size.y])
	# cek spawn & slot di sel walkable
	for key: Variant in spawns.keys():
		var pos: Array = spawns[key] as Array
		if pos.size() < 2:
			errors.append("spawn '%s' format harus [x, y]" % str(key))
			continue
		var cx: int = int(pos[0])
		var cy: int = int(pos[1])
		if cx < 0 or cx >= size.x or cy < 0 or cy >= size.y:
			errors.append("spawn '%s' [%d,%d] di luar batas" % [str(key), cx, cy])
			continue
		if str(floor[cy])[cx] == " ":
			errors.append("spawn '%s' di sel void" % str(key))
	for slot: Dictionary in slots:
		var pos: Array = slot.get("cell", [0, 0]) as Array
		if pos.size() < 2:
			continue
		var cx: int = int(pos[0])
		var cy: int = int(pos[1])
		if cx < 0 or cx >= size.x or cy < 0 or cy >= size.y:
			errors.append("slot '%s' di luar batas" % str(slot.get("id", "")))
			continue
		if str(floor[cy])[cx] == " ":
			errors.append("slot '%s' di sel void" % str(slot.get("id", "")))
	# cek prop dalam batas & tidak bertumpuk jika solid
	var solid_cells: Array[Vector2i] = []
	for prop: Dictionary in props:
		var pos: Array = prop.get("cell", [0, 0]) as Array
		var fp: Array = prop.get("footprint", [1, 1]) as Array
		if pos.size() < 2 or fp.size() < 2:
			continue
		var fw: int = int(fp[0])
		var fh: int = int(fp[1])
		var cx: int = int(pos[0])
		var cy: int = int(pos[1])
		if cx < 0 or cx + fw > size.x or cy < 0 or cy + fh > size.y:
			errors.append("prop '%s' di luar batas" % str(prop.get("id", "")))
			continue
		if bool(prop.get("solid", false)):
			for y: int in range(fh):
				for x: int in range(fw):
					solid_cells.append(Vector2i(cx + x, cy + y))
	# cek prop solid bertumpuk
	for i: int in range(solid_cells.size()):
		for j: int in range(i + 1, solid_cells.size()):
			if solid_cells[i] == solid_cells[j]:
				errors.append("prop solid bertumpuk di [%d,%d]" % [solid_cells[i].x, solid_cells[i].y])
	# cek pintu: sel walkable & bertetangga dinding (dinding di sekitar, bukan hanya 4 arah)
	for door: Dictionary in doors:
		var pos: Array = door.get("cell", [0, 0]) as Array
		if pos.size() < 2:
			continue
		var cx: int = int(pos[0])
		var cy: int = int(pos[1])
		var dw: int = int(door.get("width", 2))
		if cx < 0 or cx >= size.x or cy < 0 or cy >= size.y:
			errors.append("pintu '%s' di luar batas" % str(door.get("door", "")))
			continue
		for i: int in range(dw):
			var px: int = cx + i
			if px >= size.x:
				break
			if str(floor[cy])[px] == " ":
				errors.append("pintu '%s' di sel void" % str(door.get("door", "")))
		if not _door_touches_wall(cx, cy, dw):
			errors.append("pintu '%s' tidak bertetangga dinding" % str(door.get("door", "")))
	return errors


func _door_touches_wall(cx: int, cy: int, dw: int) -> bool:
	# dinding di sekitar sel pintu (3x3), selain sel pintu itu sendiri
	for y: int in range(cy - 1, cy + 2):
		if y < 0 or y >= walls.size():
			continue
		var row: String = str(walls[y])
		for x: int in range(cx - 1, cx + dw + 1):
			if x < 0 or x >= row.length():
				continue
			if y == cy and x >= cx and x < cx + dw:
				continue  # sel pintu itu sendiri
			if row[x] == "#":
				return true
	return false


func get_spawn(spawn_id: StringName) -> Array[int]:
	var out: Array[int] = []
	var raw: Array = []
	if spawns.has(spawn_id):
		raw = spawns[spawn_id] as Array
	elif spawns.has("default"):
		raw = spawns["default"] as Array
	if raw.size() >= 2:
		out.append(int(raw[0]))
		out.append(int(raw[1]))
	return out


func is_cell_walkable(cell: Vector2i) -> bool:
	if cell.x < 0 or cell.x >= size.x or cell.y < 0 or cell.y >= size.y:
		return false
	if str(floor[cell.y])[cell.x] == " ":
		return false
	for prop: Dictionary in props:
		if not bool(prop.get("solid", false)):
			continue
		var pos: Array = prop.get("cell", [0, 0]) as Array
		var fp: Array = prop.get("footprint", [1, 1]) as Array
		if pos.size() < 2 or fp.size() < 2:
			continue
		var fw: int = int(fp[0])
		var fh: int = int(fp[1])
		var cx: int = int(pos[0])
		var cy: int = int(pos[1])
		if cell.x >= cx and cell.x < cx + fw and cell.y >= cy and cell.y < cy + fh:
			return false
	return true


func cell_to_world(cell: Vector2i) -> Vector2:
	return Vector2(float(cell.x) * float(TILE_SIZE) + float(TILE_SIZE) * 0.5, float(cell.y) * float(TILE_SIZE) + float(TILE_SIZE) * 0.5)


func world_to_cell(p: Vector2) -> Vector2i:
	return Vector2i(int(p.x / float(TILE_SIZE)), int(p.y / float(TILE_SIZE)))
