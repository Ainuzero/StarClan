class_name RoomBase
extends Node2D
# S1: Room tree (RoomBase extends Node2D, group "room").
# Floor (TileMapLayer) | Walls (TileMapLayer, y_sort_enabled) | Objects (Node2D, y_sort_enabled=true) | Lights (Node2D) | Overlay (Node2D).

var room_id: StringName = ""
var layout: RoomLayout = null
var grid: RoomGrid = null


func _ready() -> void:
	add_to_group("room")


func build(layout: RoomLayout) -> void:
	self.layout = layout
	self.room_id = layout.room_id
	# Floor TileMapLayer
	var floor_layer: TileMapLayer = TileMapLayer.new()
	floor_layer.name = "Floor"
	floor_layer.tile_set = TileSetFactory.build(layout.tileset)
	add_child(floor_layer)
	# Walls TileMapLayer (y_sort)
	var wall_layer: TileMapLayer = TileMapLayer.new()
	wall_layer.name = "Walls"
	wall_layer.tile_set = TileSetFactory.build(layout.tileset)
	wall_layer.y_sort_enabled = true
	add_child(wall_layer)
	# Objects Node2D (y_sort)
	var objects: Node2D = Node2D.new()
	objects.name = "Objects"
	objects.y_sort_enabled = true
	add_child(objects)
	# Lights Node2D
	var lights: Node2D = Node2D.new()
	lights.name = "Lights"
	add_child(lights)
	# Overlay Node2D
	var overlay: Node2D = Node2D.new()
	overlay.name = "Overlay"
	add_child(overlay)
	# isi tile dari layout
	_fill_tiles(floor_layer, wall_layer)
	# grid untuk pathfinding
	grid = RoomGrid.build(layout)


func _fill_tiles(floor_layer: TileMapLayer, wall_layer: TileMapLayer) -> void:
	var ts: StringName = layout.tileset
	for y: int in range(layout.size.y):
		for x: int in range(layout.size.y if false else layout.size.x):
			var f: String = layout.floor[y][x] if y < layout.floor.size() and x < layout.floor[y].size() else " "
			if f == ".":
				floor_layer.set_cell(Vector2i(x, y), TileSetFactory.coords(ts, "floor_a"), 0)
			elif f == ",":
				floor_layer.set_cell(Vector2i(x, y), TileSetFactory.coords(ts, "floor_b"), 0)
			# space = void (tidak ada tile)
			var w: String = layout.walls[y][x] if y < layout.walls.size() and x < layout.walls[y].size() else " "
			if w == "#":
				# tentukan wall_top atau wall_front
				var is_front: bool = false
				if y + 1 < layout.size.y:
					var below: String = layout.walls[y + 1][x] if y + 1 < layout.walls.size() and x < layout.walls[y + 1].size() else " "
					if below != "#":
						is_front = true
				# cek sudut
				var is_corner: bool = false
				if x > 0 and x + 1 < layout.size.x and y > 0 and y + 1 < layout.size.y:
					var tl: String = layout.walls[y - 1][x - 1] if y - 1 >= 0 and x - 1 >= 0 else " "
					var tr: String = layout.walls[y - 1][x + 1] if y - 1 >= 0 and x + 1 < layout.size.x else " "
					var bl: String = layout.walls[y + 1][x - 1] if y + 1 < layout.size.y and x - 1 >= 0 else " "
					var br: String = layout.walls[y + 1][x + 1] if y + 1 < layout.size.y and x + 1 < layout.size.x else " "
					if tl == "#" and tr == "#" and bl == "#" and br == "#":
						is_corner = True
				if is_corner:
					wall_layer.set_cell(Vector2i(x, y), TileSetFactory.coords(ts, "wall_corner"), 0)
				elif is_front:
					wall_layer.set_cell(Vector2i(x, y), TileSetFactory.coords(ts, "wall_front"), 0)
				else:
					wall_layer.set_cell(Vector2i(x, y), TileSetFactory.coords(ts, "wall_top"), 0)


func get_grid() -> RoomGrid:
	return grid
