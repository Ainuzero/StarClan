class_name ShipInterior
extends Node2D
# Interior kapal sebagai SATU area: SATU container y-sort agar dinding, prop, pintu
# dan karakter bisa saling benar urutannya (efek 3/4 ala Stardew).
#
#   Floor  (TileMapLayer)  -> di luar container y-sort (lantai selalu di belakang)
#   World  (Node2D, y_sort) -> Walls (TileMapLayer) + WallFaces (Node2D) + Objects (Node2D)
#   Lights (Node2D)        -> di luar (cahaya tidak sorting)
#   Overlay(Node2D)
#
# Dinding memakai TileMapLayer dengan physics layer -> collision tembok otomatis
# dari tile ber-flag solid.

const TILE_SIZE: int = 32

var layout: ShipLayout = null
var grid: RoomGrid = null
var objects: Node2D = null
var lights: Node2D = null
var world: Node2D = null


func _ready() -> void:
	add_to_group("ship_interior")


func build(ship_layout: ShipLayout) -> void:
	layout = ship_layout
	var floor_layer: TileMapLayer = _ensure_node("Floor", TileMapLayer.new()) as TileMapLayer
	world = _ensure_node("World", Node2D.new()) as Node2D
	var wall_layer: TileMapLayer = _ensure_child(world, "Walls", TileMapLayer.new()) as TileMapLayer
	_ensure_child(world, "WallFaces", Node2D.new())
	objects = _ensure_child(world, "Objects", Node2D.new()) as Node2D
	lights = _ensure_node("Lights", Node2D.new()) as Node2D
	_ensure_node("Overlay", Node2D.new())
	# SATU container y-sort
	world.y_sort_enabled = true
	wall_layer.y_sort_enabled = true
	objects.y_sort_enabled = true
	floor_layer.tile_set = TileSetFactory.build(layout.tileset)
	wall_layer.tile_set = TileSetFactory.build(layout.tileset)
	_fill_tiles(floor_layer, wall_layer)
	# tabrakan tetap dari TileMapLayer, gambarnya diganti ShipArt
	wall_layer.self_modulate.a = 0.0
	var art: ShipArt = ShipArt.new()
	art.layout = layout
	add_child(art)
	move_child(art, 0)
	art.z_index = -3
	floor_layer.z_index = -4
	var rooms: ShipRooms = ShipRooms.new()
	rooms.layout = layout
	add_child(rooms)
	floor_layer.visible = false
	var faces: Node2D = world.get_node("WallFaces") as Node2D
	faces.draw.connect(art.draw_faces.bind(faces))
	faces.y_sort_enabled = false
	faces.z_index = -1
	_build_props()
	_build_doors()
	_build_lights()
	grid = RoomGrid.build(layout)


func _ensure_node(node_name: String, fallback: Node) -> Node:
	var existing: Node = get_node_or_null(NodePath(node_name))
	if existing != null:
		return existing
	fallback.name = node_name
	add_child(fallback)
	return fallback


func _ensure_child(parent: Node, node_name: String, fallback: Node) -> Node:
	var existing: Node = parent.get_node_or_null(NodePath(node_name))
	if existing != null:
		return existing
	fallback.name = node_name
	parent.add_child(fallback)
	return fallback


func _fill_tiles(floor_layer: TileMapLayer, wall_layer: TileMapLayer) -> void:
	var ts: StringName = layout.tileset
	for y: int in range(layout.size.y):
		for x: int in range(layout.size.x):
			var cell: Vector2i = Vector2i(x, y)
			var f: String = layout.floor_at(cell)
			if f == ".":
				var floor_tile: Vector2i = TileSetFactory.coords(ts, &"floor_a")
				# variasi tile lantai supaya pola tidak terlalu mencolok (80% tenang / 20% detail)
				var h: int = (x * 7 + y * 13) % 23
				if h == 0:
					floor_tile = TileSetFactory.coords(ts, &"floor_b")
				elif h == 1:
					floor_tile = TileSetFactory.coords(ts, &"floor_vent")
				elif h == 2:
					floor_tile = TileSetFactory.coords(ts, &"floor_grid")
				floor_layer.set_cell(cell, 0, floor_tile)
			var w: String = layout.wall_at(cell)
			if w == "#":
				wall_layer.set_cell(cell, 0, _wall_tile(ts, x, y))


func _wall_tile(ts: StringName, x: int, y: int) -> Vector2i:
	# dinding depan (bawah) bila sel di bawahnya bukan dinding
	var below: String = layout.wall_at(Vector2i(x, y + 1))
	var is_front: bool = below != "#"
	# sudut: keempat arah sekitar semua dinding
	var is_corner: bool = false
	if x > 0 and y > 0 and x + 1 < layout.size.x and y + 1 < layout.size.y:
		is_corner = (
			layout.wall_at(Vector2i(x - 1, y - 1)) == "#"
			and layout.wall_at(Vector2i(x + 1, y - 1)) == "#"
			and layout.wall_at(Vector2i(x - 1, y + 1)) == "#"
			and layout.wall_at(Vector2i(x + 1, y + 1)) == "#"
		)
	if is_corner:
		return TileSetFactory.coords(ts, &"wall_corner")
	if is_front:
		return TileSetFactory.coords(ts, &"wall_front")
	return TileSetFactory.coords(ts, &"wall_top")


func _build_props() -> void:
	for reg: Dictionary in layout.regions:
		var room_id: StringName = StringName(str(reg.get("room_id", "")))
		var origin: Vector2i = layout.region_origin(room_id)
		for p: Dictionary in reg.get("props", []) as Array:
			var prop_id: String = str(p.get("id", ""))
			if prop_id.begins_with("blok."):
				_add_block(p, room_id, origin)
				continue
			var apollo: bool = prop_id.begins_with("apollo.")
			if not apollo and not AssetLib.has(StringName(prop_id)):
				continue
			var local: Array = p.get("cell", [0, 0]) as Array
			if local.size() < 2:
				continue
			var cell: Vector2i = origin + Vector2i(int(local[0]), int(local[1]))
			var sprite: Sprite2D = Sprite2D.new()
			sprite.name = prop_id
			var fp: Array = p.get("footprint", [1, 1])
			var view: StringName = PropFacing.view_for(layout, cell, Vector2i(int(fp[0]), int(fp[1])))
			sprite.texture = load(_apollo_path(prop_id.get_slice(".", 1), view)) if apollo else AssetLib.texture(StringName(prop_id))
			sprite.centered = false
			# anchor: kaki objek di bawah sprite -> y-sort benar (objek menutupi kaki karakter)
			var tex_h: float = float(sprite.texture.get_height())
			sprite.offset = Vector2(-float(sprite.texture.get_width()) * 0.5, -tex_h + float(TILE_SIZE) * 0.5)
			sprite.position = layout.cell_to_world(cell) + Vector2(float(int(fp[0]) - 1), float(int(fp[1]) - 1)) * float(TILE_SIZE) * 0.5
			# tampak samping dirapatkan ke dinding
			var slack: float = (float(int(fp[0]) * TILE_SIZE) - float(sprite.texture.get_width())) * 0.5
			if view == &"right":
				sprite.position.x -= maxf(0.0, slack)
			elif view == &"left":
				sprite.position.x += maxf(0.0, slack)
			if prop_id == "apollo.rug":
				sprite.z_index = -1
			objects.add_child(sprite)
			var solid: bool = bool(p.get("solid", false))
			if solid:
				_add_prop_body(sprite, tex_h)
			var interact_id: String = str(p.get("interact", ""))
			if interact_id.is_empty():
				continue
			var interactable: Interactable = Interactable.new()
			interactable.id = StringName(interact_id)
			interactable.room = room_id
			interactable.position = layout.cell_to_world(cell)
			objects.add_child(interactable)
			_load_interactable_data(interactable)


# nama di data lama -> (nama dasar, arah bawaan bila tidak menempel dinding)
const APOLLO_ALIAS: Dictionary = {
	"console_front": ["console", &"front"],
	"console_left": ["console", &"left"],
	"seat_right": ["seat", &"right"],
}


func _apollo_path(art_name: String, view: StringName) -> String:
	var base: String = art_name
	var fallback: StringName = &"front"
	if APOLLO_ALIAS.has(art_name):
		base = str((APOLLO_ALIAS[art_name] as Array)[0])
		fallback = (APOLLO_ALIAS[art_name] as Array)[1] as StringName
	var chosen: StringName = fallback if view == PropFacing.NONE else view
	var path: String = "res://assets/art/ships/apollo/%s_%s.png" % [base, chosen]
	if ResourceLoader.exists(path):
		return path
	return "res://assets/art/ships/apollo/%s.png" % art_name


# penghalang tak terlihat untuk furnitur yang sudah tergambar di potongan ruangan
func _add_block(p: Dictionary, room_id: StringName, origin: Vector2i) -> void:
	var local: Array = p["cell"]
	var fp: Array = p["footprint"]
	var size: Vector2 = Vector2(int(fp[0]), int(fp[1])) * float(TILE_SIZE)
	var at: Vector2 = Vector2(origin + Vector2i(int(local[0]), int(local[1]))) * float(TILE_SIZE)
	var body: StaticBody2D = StaticBody2D.new()
	body.position = at + size * 0.5
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = size - Vector2(4.0, 4.0)
	var col: CollisionShape2D = CollisionShape2D.new()
	col.shape = shape
	body.add_child(col)
	objects.add_child(body)
	var interact_id: Variant = p.get("interact")
	if interact_id == null:
		return
	var interactable: Interactable = Interactable.new()
	interactable.id = StringName(str(interact_id))
	interactable.room = room_id
	interactable.position = body.position + Vector2(0.0, size.y * 0.5)
	objects.add_child(interactable)
	_load_interactable_data(interactable)


func _add_prop_body(sprite: Sprite2D, tex_h: float) -> void:
	# collision furnitur mengikuti ukuran sprite (lebih akurat daripada footprint tile)
	var tex: Texture2D = sprite.texture
	var w: float = float(tex.get_width())
	var body: StaticBody2D = StaticBody2D.new()
	body.name = "Body"
	body.collision_layer = 1   # layer 1: dunia solid
	body.collision_mask = 0
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(maxf(8.0, w - 4.0), clampf(tex_h * 0.45, 12.0, 40.0))
	var col: CollisionShape2D = CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(0.0, float(TILE_SIZE) * 0.5 - shape.size.y * 0.5)
	body.add_child(col)
	sprite.add_child(body)


func _build_doors() -> void:
	for door: Dictionary in layout.doors:
		var door_id: StringName = StringName(str(door.get("id", "")))
		var cells: Array = door.get("cells", []) as Array
		if cells.is_empty():
			continue
		var node: DoorNode = DoorNode.new()
		node.name = str(door_id)
		node.door_id = door_id
		node.cells = cells
		node.locked_flag = StringName(str(door.get("locked_flag", "")))
		objects.add_child(node)


func _build_lights() -> void:
	var profile: Dictionary = QualityProfile.for_tier(StringName(str(Settings.get_value(&"quality", "sedang"))))
	var max_lights: int = int(profile.get("max_lights", 2))
	var count: int = 0
	for reg: Dictionary in layout.regions:
		var room_id: StringName = StringName(str(reg.get("room_id", "")))
		var origin: Vector2i = layout.region_origin(room_id)
		for light_def: Dictionary in reg.get("lights", []) as Array:
			if count >= max_lights:
				return
			var local: Array = light_def.get("cell", [0, 0]) as Array
			if local.size() < 2:
				continue
			var light: PointLight2D = PointLight2D.new()
			light.position = layout.cell_to_world(origin + Vector2i(int(local[0]), int(local[1])))
			light.color = Color(str(light_def.get("color", "#ffffff")))
			light.energy = float(light_def.get("energy", 1.0))
			light.texture_scale = float(light_def.get("radius", 3)) * 0.5
			lights.add_child(light)
			count += 1


func _load_interactable_data(interactable: Interactable) -> void:
	if not DataDB.has_table(&"interactables"):
		return
	var row: Dictionary = DataDB.row(&"interactables", interactable.id)
	if row.is_empty():
		return
	interactable.action = StringName(str(row.get("action", "")))
	interactable.prompt_key = str(row.get("prompt_key", ""))
	interactable.examine_key = str(row.get("examine_key", ""))


func get_grid() -> RoomGrid:
	return grid
