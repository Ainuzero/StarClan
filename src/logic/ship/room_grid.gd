class_name RoomGrid
extends RefCounted
# S3: dibangun dari RoomLayout. AStarGrid2D (Godot 4.8: `region` = Rect2i, `get_id_path` = cell ID).
# Diagonal dilarang. is_walkable(cell), find_path(a,b) -> Array[Vector2i],
# nearest_walkable(cell), cell_to_world(cell), world_to_cell(p).

var layout: RoomLayout = null
var grid: AStarGrid2D = null
var walkable: Dictionary = {}  # String "x,y" -> bool


static func build(room_layout: RoomLayout) -> RoomGrid:
	var g: RoomGrid = RoomGrid.new()
	g.layout = room_layout
	g.grid = AStarGrid2D.new()
	g.grid.region = Rect2i(0, 0, room_layout.size.x, room_layout.size.y)
	g.grid.cell_size = Vector2(1.0, 1.0)
	g.grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	g.grid.update()
	g.walkable = {}
	for y: int in range(room_layout.size.y):
		for x: int in range(room_layout.size.x):
			var cell: Vector2i = Vector2i(x, y)
			var walk: bool = room_layout.is_cell_walkable(cell)
			g.walkable["%d,%d" % [x, y]] = walk
			if not walk:
				g.grid.set_point_solid(cell, true)
	return g


func is_walkable(cell: Vector2i) -> bool:
	return bool(walkable.get("%d,%d" % [cell.x, cell.y], false))


func find_path(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not is_walkable(a) or not is_walkable(b):
		return out
	for point: Vector2i in grid.get_id_path(a, b):
		out.append(point)
	return out


func nearest_walkable(cell: Vector2i) -> Vector2i:
	var best: Vector2i = cell
	var best_dist: float = 1.0e9
	for y: int in range(layout.size.y):
		for x: int in range(layout.size.x):
			var c: Vector2i = Vector2i(x, y)
			if not is_walkable(c):
				continue
			var d: float = float(cell.distance_to(c))
			if d < best_dist:
				best_dist = d
				best = c
	return best


func cell_to_world(cell: Vector2i) -> Vector2:
	return layout.cell_to_world(cell)


func world_to_cell(p: Vector2) -> Vector2i:
	return layout.world_to_cell(p)
