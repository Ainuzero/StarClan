class_name RoomBuilder
extends RefCounted
# S1/S8: membangun isi RoomBase dari RoomLayout:
# floor & walls TileMapLayer, prop (y-sort), Interactable, DoorNode, PointLight2D.

const TILE: int = 16
const TILESET_ID: StringName = &"tileset.ship"
const MAX_LIGHT_RADIUS: int = 96


static func build(room: RoomBase, layout: RoomLayout) -> RoomGrid:
	room.ensure_structure()
	room.layout = layout
	var ts: TileSet = TileSetFactory.build(layout.tileset)
	room.floor_layer.tile_set = ts
	room.wall_layer.tile_set = ts
	_paint_floor(room, layout)
	_paint_walls(room, layout)
	_add_props(room, layout)
	_add_doors(room, layout)
	_add_lights(room, layout)
	var grid: RoomGrid = RoomGrid.new()
	grid.setup(layout)
	room.grid = grid
	return grid


static func _paint_floor(room: RoomBase, layout: RoomLayout) -> void:
	for y: int in range(layout.size.y):
		for x: int in range(layout.size.x):
			var cell: Vector2i = Vector2i(x, y)
			var ch: String = layout.floor_char(cell)
			var tile_name: StringName = &""
			if ch == ".":
				tile_name = &"floor_a"
			elif ch == ",":
				tile_name = &"floor_b"
			elif ch == " ":
				tile_name = &"void"
			if tile_name == &"":
				continue
			room.floor_layer.set_cell(cell, 0, TileSetFactory.coords(layout.tileset, tile_name))


static func _paint_walls(room: RoomBase, layout: RoomLayout) -> void:
	for y: int in range(layout.size.y):
		for x: int in range(layout.size.x):
			var cell: Vector2i = Vector2i(x, y)
			if not layout.is_wall(cell):
				continue
			room.wall_layer.set_cell(cell, 0, TileSetFactory.coords(layout.tileset, wall_tile(layout, cell)))


static func wall_tile(layout: RoomLayout, cell: Vector2i) -> StringName:
	if not layout.is_wall(cell + Vector2i(0, 1)):
		var left_open: bool = not layout.is_wall(cell + Vector2i(-1, 0))
		var right_open: bool = not layout.is_wall(cell + Vector2i(1, 0))
		if left_open or right_open or cell.x == 0 or cell.x == layout.size.x - 1:
			return &"wall_corner"
		return &"wall_front"
	return &"wall_top"


static func _add_props(room: RoomBase, layout: RoomLayout) -> void:
	for prop: Dictionary in layout.props:
		var pid: StringName = StringName(str(prop.get("id", "")))
		var origin: Vector2i = RoomLayout.cell_of(prop.get("cell", null))
		var fp: Array = prop.get("footprint", [1, 1]) as Array
		var fw: int = int(fp[0])
		var fh: int = int(fp[1])
		var bottom: Vector2 = Vector2((float(origin.x) + float(fw) * 0.5) * float(TILE), float(origin.y + fh) * float(TILE))
		var holder: Node2D = Node2D.new()
		holder.name = "Prop_" + str(pid)
		holder.position = bottom.round()
		var tex: Texture2D = AssetLib.texture(pid)
		var spr: Sprite2D = Sprite2D.new()
		spr.texture = tex
		spr.centered = false
		spr.position = Vector2(-float(tex.get_width()) * 0.5, -float(tex.get_height()))
		holder.add_child(spr)
		room.objects.add_child(holder)
		var inter: Variant = prop.get("interact", null)
		if inter != null and str(inter) != "":
			_add_interactable(room, str(inter), bottom, origin + Vector2i(fw / 2, fh - 1))


static func _add_interactable(room: RoomBase, interact_id: String, world_pos: Vector2, cell: Vector2i) -> void:
	var row: Dictionary = DataDB.row(&"interactables", StringName(interact_id))
	if row.is_empty():
		return
	var itg: Interactable = Interactable.new()
	itg.name = "Interact_" + interact_id
	room.objects.add_child(itg)
	itg.setup(row, world_pos.round(), cell)


static func _add_doors(room: RoomBase, layout: RoomLayout) -> void:
	if not DataDB.has_table(&"doors"):
		return
	for door: Dictionary in layout.doors:
		var did: StringName = StringName(str(door.get("door", "")))
		var row: Dictionary = DataDB.row(&"doors", did)
		if row.is_empty():
			continue
		var target: StringName = _other_room(row, layout.room_id)
		if target == &"" or not RoomLayout.exists(target):
			continue
		var cells: Array[Vector2i] = RoomLayout.door_cells(door)
		var width: int = cells.size()
		var first: Vector2i = cells[0]
		var horizontal: bool = _is_horizontal_door(layout, first)
		var center: Vector2 = Vector2(float(first.x) * float(TILE), float(first.y) * float(TILE))
		if horizontal:
			center += Vector2(float(width) * float(TILE) * 0.5, float(TILE) * 0.5)
		else:
			center += Vector2(float(TILE) * 0.5, float(width) * float(TILE) * 0.5)
		var node: DoorNode = DoorNode.new()
		node.name = "Door_" + str(did)
		room.objects.add_child(node)
		node.setup(did, target, StringName(str(door.get("spawn", "from_" + str(layout.room_id)))), center, width, horizontal)


static func _is_horizontal_door(layout: RoomLayout, first: Vector2i) -> bool:
	if layout.is_wall(first + Vector2i(0, -1)) or layout.is_wall(first + Vector2i(0, 1)):
		return true
	return layout.is_wall(first + Vector2i(-1, 0)) and layout.is_wall(first + Vector2i(1, 0))


static func _other_room(row: Dictionary, here: StringName) -> StringName:
	var a: StringName = StringName(str(row.get("room_a", "")))
	var b: StringName = StringName(str(row.get("room_b", "")))
	if a == here:
		return b
	if b == here:
		return a
	return &""


static func _add_lights(room: RoomBase, layout: RoomLayout) -> void:
	for light_def: Dictionary in layout.lights:
		var cell: Vector2i = RoomLayout.cell_of(light_def.get("cell", null))
		var light: PointLight2D = PointLight2D.new()
		light.position = Vector2((float(cell.x) + 0.5) * float(TILE), (float(cell.y) + 0.5) * float(TILE)).round()
		light.color = color_from_hex(str(light_def.get("color", "ffffff")))
		light.energy = float(light_def.get("energy", 0.8))
		var radius: int = clampi(int(light_def.get("radius", 40)), 8, MAX_LIGHT_RADIUS)
		light.texture = _radial_texture(radius * 2)
		room.lights_root.add_child(light)


static func color_from_hex(hex: String) -> Color:
	var h: String = hex.strip_edges()
	if h.begins_with("#"):
		h = h.substr(1)
	if h.length() != 6:
		return Color(1.0, 1.0, 1.0, 1.0)
	return Color.html("#" + h)


static func _radial_texture(size_px: int) -> GradientTexture2D:
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 1))
	grad.set_color(1, Color(1, 1, 1, 0))
	var gtex: GradientTexture2D = GradientTexture2D.new()
	gtex.gradient = grad
	gtex.fill = GradientTexture2D.FILL_RADIAL
	gtex.fill_from = Vector2(0.5, 0.5)
	gtex.fill_to = Vector2(0.5, 0.0)
	gtex.width = maxi(16, size_px)
	gtex.height = maxi(16, size_px)
	return gtex
