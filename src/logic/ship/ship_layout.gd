class_name ShipLayout
extends RefCounted
# Memuat data/ship_world.json: SATU peta global kapal (44x24 tile, tile 32 px).
# - floor[] / walls[] : grid global (ASCII)
# - regions[]        : ruangan (rect + origin interior + props/spawns/slots/lights)
# - doors[]          : bukaan di dinding (pemain berjalan menembusnya, tanpa teleport)

const TILE_SIZE: int = 32
const PATH: String = "res://data/ship_world.json"

var size: Vector2i = Vector2i(0, 0)
var tileset: StringName = "tileset.ship"
var floor: Array = []   # Array[String] per baris
var walls: Array = []   # Array[String] per baris
var regions: Array[Dictionary] = []
var doors: Array[Dictionary] = []
var _region_index: Dictionary = {}  # room_id -> Dictionary


static func load_file(path: String = PATH) -> ShipLayout:
	var layout: ShipLayout = ShipLayout.new()
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("ShipLayout: tidak bisa buka " + path)
		return layout
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if parsed == null or not (parsed is Dictionary):
		push_error("ShipLayout: JSON invalid " + path)
		return layout
	var data: Dictionary = parsed as Dictionary
	var size_arr: Array = data.get("size", [0, 0]) as Array
	if size_arr.size() == 2:
		layout.size = Vector2i(int(size_arr[0]), int(size_arr[1]))
	layout.tileset = StringName(str(data.get("tileset", "tileset.ship")))
	layout.floor = data.get("floor", []) as Array
	layout.walls = data.get("walls", []) as Array
	for reg: Dictionary in data.get("regions", []) as Array:
		layout.regions.append(reg)
		layout._region_index[StringName(str(reg.get("room_id", "")))] = reg
	for door: Dictionary in data.get("doors", []) as Array:
		layout.doors.append(door)
	return layout


func region(room_id: StringName) -> Dictionary:
	return _region_index.get(room_id, {}) as Dictionary


func region_at(cell: Vector2i) -> StringName:
	for reg: Dictionary in regions:
		var rect: Array = reg.get("rect", [0, 0, 0, 0]) as Array
		var ox: int = int(rect[0])
		var oy: int = int(rect[1])
		var ow: int = int(rect[2])
		var oh: int = int(rect[3])
		if ox <= cell.x and cell.x < ox + ow and oy <= cell.y and cell.y < oy + oh:
			return StringName(str(reg.get("room_id", "")))
	return &"lorong"


func is_inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < size.x and cell.y < size.y


func floor_at(cell: Vector2i) -> String:
	if not is_inside(cell):
		return " "
	if cell.y >= floor.size():
		return " "
	var row: String = str(floor[cell.y])
	if cell.x >= row.length():
		return " "
	return row[cell.x]


func wall_at(cell: Vector2i) -> String:
	if not is_inside(cell):
		return "#"
	if cell.y >= walls.size():
		return "#"
	var row: String = str(walls[cell.y])
	if cell.x >= row.length():
		return "#"
	return row[cell.x]


func is_walkable(cell: Vector2i) -> bool:
	return floor_at(cell) == "."


func cell_to_world(cell: Vector2i) -> Vector2:
	return Vector2(
		float(cell.x) * float(TILE_SIZE) + float(TILE_SIZE) * 0.5,
		float(cell.y) * float(TILE_SIZE) + float(TILE_SIZE) * 0.5
	)


func world_to_cell(p: Vector2) -> Vector2i:
	return Vector2i(
		int(floor(p.x / float(TILE_SIZE))),
		int(floor(p.y / float(TILE_SIZE)))
	)


func region_origin(room_id: StringName) -> Vector2i:
	var reg: Dictionary = region(room_id)
	var origin: Array = reg.get("origin", [0, 0]) as Array
	return Vector2i(int(origin[0]), int(origin[1]))


func global_prop_cell(room_id: StringName, local_cell: Vector2i) -> Vector2i:
	return region_origin(room_id) + local_cell


func spawn_cell(room_id: StringName, spawn_id: StringName) -> Vector2i:
	var reg: Dictionary = region(room_id)
	var spawns: Dictionary = reg.get("spawns", {}) as Dictionary
	if not spawns.has(spawn_id):
		return Vector2i.ZERO
	var pos: Array = spawns[spawn_id] as Array
	return region_origin(room_id) + Vector2i(int(pos[0]), int(pos[1]))
