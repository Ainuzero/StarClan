class_name RoomBase
extends Node2D
# S1: Room tree (RoomBase extends Node2D, group "room").
# Floor (TileMapLayer) | Walls (TileMapLayer, y_sort_enabled) | Objects (Node2D, y_sort_enabled=true) | Lights (Node2D) | Overlay (Node2D).

var room_id: StringName = ""
var layout: RoomLayout = null
var grid: RoomGrid = null


func _ready() -> void:
	add_to_group("room")


func build(room_layout: RoomLayout) -> void:
	layout = room_layout
	room_id = room_layout.room_id
	var floor_layer: TileMapLayer = _ensure_node("Floor", TileMapLayer.new()) as TileMapLayer
	var wall_layer: TileMapLayer = _ensure_node("Walls", TileMapLayer.new()) as TileMapLayer
	var objects: Node2D = _ensure_node("Objects", Node2D.new()) as Node2D
	var lights: Node2D = _ensure_node("Lights", Node2D.new()) as Node2D
	_ensure_node("Overlay", Node2D.new())
	floor_layer.tile_set = TileSetFactory.build(layout.tileset)
	wall_layer.tile_set = TileSetFactory.build(layout.tileset)
	wall_layer.y_sort_enabled = true
	objects.y_sort_enabled = true
	_fill_tiles(floor_layer, wall_layer)
	_build_props(objects)
	_build_lights(lights)
	grid = RoomGrid.build(layout)


func _ensure_node(node_name: String, fallback: Node) -> Node:
	var existing: Node = get_node_or_null(NodePath(node_name))
	if existing != null:
		return existing
	add_child(fallback)
	return fallback


func _fill_tiles(floor_layer: TileMapLayer, wall_layer: TileMapLayer) -> void:
	var ts: StringName = layout.tileset
	for y: int in range(layout.size.y):
		var floor_row: String = str(layout.floor[y]) if y < layout.floor.size() else ""
		var wall_row: String = str(layout.walls[y]) if y < layout.walls.size() else ""
		for x: int in range(layout.size.x):
			var f: String = floor_row[x] if x < floor_row.length() else " "
			if f == ".":
				floor_layer.set_cell(Vector2i(x, y), 0, TileSetFactory.coords(ts, &"floor_a"))
			elif f == ",":
				floor_layer.set_cell(Vector2i(x, y), 0, TileSetFactory.coords(ts, &"floor_b"))
			var w: String = wall_row[x] if x < wall_row.length() else " "
			if w != "#":
				continue
			# dinding depan bila sel di bawahnya bukan dinding
			var is_front: bool = false
			if y + 1 < layout.size.y:
				var below_row: String = str(layout.walls[y + 1]) if y + 1 < layout.walls.size() else ""
				var below: String = below_row[x] if x < below_row.length() else " "
				if below != "#":
					is_front = true
			# sudut: empat arah sekitar semua dinding
			var is_corner: bool = _is_corner(x, y)
			if is_corner:
				wall_layer.set_cell(Vector2i(x, y), 0, TileSetFactory.coords(ts, &"wall_corner"))
			elif is_front:
				wall_layer.set_cell(Vector2i(x, y), 0, TileSetFactory.coords(ts, &"wall_front"))
			else:
				wall_layer.set_cell(Vector2i(x, y), 0, TileSetFactory.coords(ts, &"wall_top"))


func _is_corner(x: int, y: int) -> bool:
	if x <= 0 or y <= 0 or x + 1 >= layout.size.x or y + 1 >= layout.size.y:
		return false
	var tl: String = _wall_at(x - 1, y - 1)
	var tr: String = _wall_at(x + 1, y - 1)
	var bl: String = _wall_at(x - 1, y + 1)
	var br: String = _wall_at(x + 1, y + 1)
	return tl == "#" and tr == "#" and bl == "#" and br == "#"


func _wall_at(x: int, y: int) -> String:
	if y < 0 or y >= layout.walls.size():
		return " "
	var row: String = str(layout.walls[y])
	if x < 0 or x >= row.length():
		return " "
	return row[x]


func _build_props(objects: Node2D) -> void:
	for prop: Dictionary in layout.props:
		var prop_id: String = str(prop.get("id", ""))
		if not AssetLib.has(StringName(prop_id)):
			continue
		var sprite: Sprite2D = Sprite2D.new()
		sprite.name = prop_id
		sprite.texture = AssetLib.texture(StringName(prop_id))
		sprite.centered = false
		var pos: Array = prop.get("cell", [0, 0]) as Array
		if pos.size() < 2:
			continue
		sprite.position = Vector2(float(pos[0]) * 16.0, float(pos[1]) * 16.0)
		objects.add_child(sprite)
		var interact_id: String = str(prop.get("interact", ""))
		if interact_id.is_empty():
			continue
		var interactable: Interactable = Interactable.new()
		interactable.id = StringName(interact_id)
		interactable.room = layout.room_id
		interactable.position = sprite.position + Vector2(8.0, 8.0)
		objects.add_child(interactable)
		_load_interactable_data(interactable)


func _load_interactable_data(interactable: Interactable) -> void:
	if not DataDB.has_table(&"interactables"):
		return
	var row: Dictionary = DataDB.row(&"interactables", interactable.id)
	if row.is_empty():
		return
	interactable.action = StringName(str(row.get("action", "")))
	interactable.prompt_key = str(row.get("prompt_key", ""))
	interactable.examine_key = str(row.get("examine_key", ""))


func _build_lights(lights: Node2D) -> void:
	var profile: Dictionary = QualityProfile.for_tier(StringName(str(Settings.get_value(&"quality", "sedang"))))
	var max_lights: int = int(profile.get("max_lights", 2))
	var count: int = 0
	for light_def: Dictionary in layout.lights:
		if count >= max_lights:
			break
		var pos: Array = light_def.get("cell", [0, 0]) as Array
		if pos.size() < 2:
			continue
		var light: PointLight2D = PointLight2D.new()
		light.position = Vector2(float(pos[0]) * 16.0 + 8.0, float(pos[1]) * 16.0 + 8.0)
		light.color = Color(str(light_def.get("color", "#ffffff")))
		light.energy = float(light_def.get("energy", 1.0))
		light.texture_scale = float(light_def.get("radius", 3)) * 0.5
		lights.add_child(light)
		count += 1


func get_grid() -> RoomGrid:
	return grid


# ------------------------------------------------------------ pintu geser
func _build_doors(objects: Node2D) -> void:
	var door_table: Dictionary = _load_door_table()
	for door_def: Dictionary in layout.doors:
		var door_id: StringName = StringName(str(door_def.get("door", "")))
		var pos: Array = door_def.get("cell", [0, 0]) as Array
		if pos.size() < 2:
			continue
		var node: DoorNode = DoorNode.new()
		node.name = str(door_id)
		node.door_id = door_id
		node.cell = Vector2i(int(pos[0]), int(pos[1]))
		node.width = int(door_def.get("width", 2))
		node.locked_flag = StringName(str(door_def.get("locked_flag", "")))
		var entry: Dictionary = door_table.get(str(door_id), {}) as Dictionary
		if not entry.is_empty():
			var from_room: StringName = StringName(str(entry.get("from", "")))
			if from_room == layout.room_id:
				node.target_room = StringName(str(entry.get("to", "")))
				node.target_spawn = StringName(str(entry.get("to_spawn", "default")))
			else:
				node.target_room = from_room
				node.target_spawn = StringName(str(entry.get("from_spawn", "default")))
		objects.add_child(node)


func _load_door_table() -> Dictionary:
	var out: Dictionary = {}
	var file: FileAccess = FileAccess.open("res://data/ship_doors.json", FileAccess.READ)
	if file == null:
		return out
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		return out
	for door_def: Dictionary in (parsed as Dictionary).get("doors", []) as Array:
		out[str(door_def.get("door", ""))] = door_def
	return out
