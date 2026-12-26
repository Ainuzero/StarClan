class_name RoomLayout
extends RefCounted
# S2: memuat dan memvalidasi data/rooms/<room_id>.json.
# Format: {"size":[w,h], "tileset":"tileset.ship", "floor":[rows], "walls":[rows], "props":[...], "doors":[...], "spawns":{}, "slots":[], "lights":[], "ambient":"hex"}
# Legenda floor: '.'=floor_a ','=floor_b ' '=void (tidak bisa dilalui).
# walls: '#'=dinding. Otomatis: jika sel di bawahnya bukan dinding -> wall_front, selain itu wall_top; sudut -> wall_corner.

var room_id: StringName = ""
var tileset: StringName = ""
var size: Vector2i = Vector2i(0, 0)
var floor: Array[Array[String]] = []
var walls: Array[Array[String]] = []
var props: Array[Dictionary] = []
var doors: Array[Dictionary] = []
var spawns: Dictionary = {}
var slots: Array[Dictionary] = []
var lights: Array[Dictionary] = []
var ambient: String = "#2a1a40"


static func load(room_id: StringName, path: String) -> RoomLayout:
	var layout := RoomLayout.new()
	layout.room_id = room_id
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("RoomLayout: tidak bisa buka " + path)
		return layout
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if parsed == null or not (parsed is Dictionary):
		push_error("RoomLayout: JSON invalid: " + path)
		return layout
	var data: Dictionary = parsed as Dictionary
	layout.tileset = StringName(str(data.get("tileset", "tileset.ship")))
	layout.size = Vector2i(int(data.get("size", [0, 0])[0]), int(data.get("size", [0, 0])[1]))
	layout.floor = data.get("floor", []) as Array
	layout.walls = data.get("walls", []) as Array
	layout.props = data.get("props", []) as Array
	layout.doors = data.get("doors", []) as Array
	layout.spawns = data.get("spawns", {}) as Dictionary
	layout.slots = data.get("slots", []) as Array
	layout.lights = data.get("lights", []) as Array
	layout.ambient = str(data.get("ambient", "#2a1a40"))
	return layout


func validate() -> Array[String]:
	var errors: Array[String] = []
	# cek ukuran baris konsisten
	for row: Array in floor:
		if row.size() != size.x:
			errors.append("baris floor panjang %d != %d" % [row.size(), size.x])
			break
	for row: Array in walls:
		if row.size() != size.x:
			errors.append("baris walls panjang %d != %d" % [row.size(), size.x])
			break
	if floor.size() != size.y:
		errors.append("jumlah baris floor %d != %d" % [floor.size(), size.y])
	if walls.size() != size.y:
		errors.append("jumlah baris walls %d != %d" % [walls.size(), size.y])
	# cek spawn & slot di sel walkable
	for key: Variant in spawns.keys():
		var pos: Array = spawns[key] as Array
		var cx: int = int(pos[0])
		var cy: int = int(pos[1])
		if cx < 0 or cx >= size.x or cy < 0 or cy >= size.y:
			errors.append("spawn '%s' [%d,%d] di luar batas" % [str(key), cx, cy])
			continue
		if floor[cy][cx] == " ":
			errors.append("spawn '%s' di sel void" % str(key))
	for slot: Dictionary in slots:
		var pos: Array = slot.get("cell", [0, 0]) as Array
		var cx: int = int(pos[0])
		var cy: int = int(pos[1])
		if cx < 0 or cx >= size.x or cy < 0 or cy >= size.y:
			errors.append("slot '%s' di luar batas" % str(slot.get("id", "")))
			continue
		if floor[cy][cx] == " ":
			errors.append("slot '%s' di sel void" % str(slot.get("id", "")))
	# cek prop dalam batas & tidak bertumpuk jika solid
	var solid_cells: Array[Vector2i] = []
	for prop: Dictionary in props:
		var pos: Array = prop.get("cell", [0, 0]) as Array
		var fw: int = int(prop.get("footprint", [1, 1])[0])
		var fh: int = int(prop.get("footprint", [1, 1])[1])
		var cx: int = int(pos[0])
		var cy: int = int(pos[1])
		if cx < 0 or cx + fw > size.x or cy < 0 or cy + fh > size.y:
			errors.append("prop '%s' di luar batas" % str(prop.get("id", "")))
			continue
		if bool(prop.get("solid", false)):
			for y: int in range(fh):
				for x: int in range(fw):
					solid_cells.append(Vector2i(cx + x, cy + y))
	# cek prop bertumpuk (hanya solid)
	for i: int in range(solid_cells.size()):
		for j: int in range(i + 1, solid_cells.size()):
			if solid_cells[i] == solid_cells[j]:
				errors.append("prop solid bertumpuk di [%d,%d]" % [solid_cells[i].x, solid_cells[i].y])
	# cek pintu di sel walkable bertetangga dinding, id pintu ada di ship_doors (dicek di ShipWorld)
	for door: Dictionary in doors:
		var pos: Array = door.get("cell", [0, 0]) as Array
		var cx: int = int(pos[0])
		var cy: int = int(pos[1])
		if cx < 0 or cx >= size.x or cy < 0 or cy >= size.y:
			errors.append("pintu '%s' di luar batas" % str(door.get("door", "")))
			continue
		if floor[cy][cx] == " ":
			errors.append("pintu '%s' di sel void" % str(door.get("door", "")))
	return errors


func get_spawn(spawn_id: StringName) -> Array[int]:
	if spawns.has(spawn_id):
		return spawns[spawn_id] as Array
	# fallback ke default
	if spawns.has("default"):
		return spawns["default"] as Array
	return [0, 0]


func is_cell_walkable(cell: Vector2i) -> bool:
	if cell.x < 0 or cell.x >= size.x or cell.y < 0 or cell.y >= size.y:
		return false
	if floor[cell.y][cell.x] == " ":
		return false
	# cek prop solid di cell
	for prop: Dictionary in props:
		if not bool(prop.get("solid", false)):
			continue
		var pos: Array = prop.get("cell", [0, 0]) as Array
		var fw: int = int(prop.get("footprint", [1, 1])[0])
		var fh: int = int(prop.get("footprint", [1, 1])[1])
		var cx: int = int(pos[0])
		var cy: int = int(pos[1])
		if cell.x >= cx and cell.x < cx + fw and cell.y >= cy and cell.y < cy + fh:
			return false
	return true


func cell_to_world(cell: Vector2i) -> Vector2:
	return Vector2(float(cell.x) * 16.0 + 8.0, float(cell.y) * 16.0 + 8.0)


func world_to_cell(p: Vector2) -> Vector2i:
	return Vector2i(int(p.x / 16.0), int(p.y / 16.0))
