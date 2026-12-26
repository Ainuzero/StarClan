class_name RoomGrid
extends RefCounted
# S3: dibangun dari RoomLayout. AStarGrid2D, diagonal dilarang.
# is_walkable(cell), find_path(a,b) -> Array[Vector2i] (kosong bila tak terjangkau),
# nearest_walkable(cell), cell_to_world(cell), world_to_cell(p).

var layout: RoomLayout = null
var grid: AStarGrid2D = null
var walkable: Dictionary = {}  # String(cell) -> bool


static func build(layout: RoomLayout) -> RoomGrid:
	var g := RoomGrid.new()
	g.layout = layout
	g.grid = AStarGrid2D.new()
	g.grid.cell_size = Vector2i(1, 1)
	g.grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NONE
	g.grid._compute_regions()
	var w: int = layout.size.x
	var h: int = layout.size.y
	# set semua cell awalnya walkable (kecuali void)
	for y: int in range(h):
		for x: int in range(w):
			var key: String = "%d,%d" % [x, y]
			var walk: bool = layout.is_cell_walkable(Vector2i(x, y))
			walkable[key] = walk
			if walk:
				g.grid.set_point_connected(x + y * w, true)
			else:
				g.grid.set_point_connected(x + y * w, false)
	return g


func is_walkable(cell: Vector2i) -> bool:
	var key: String = "%d,%d" % [cell.x, cell.y]
	return walkable.get(key, false)


func find_path(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	if not is_walkable(a) or not is_walkable(b):
		return []
	var w: int = layout.size.x
	var start: int = a.x + a.y * w
	var goal: int = b.x + b.y * w
	var path: Array[Vector2i] = grid.get_point_path(start, goal)
	var out: Array[Vector2i] = []
	for p: Vector2i in path:
		out.append(Vector2i(p % w, p / w))
	return out


func nearest_walkable(cell: Vector2i) -> Vector2i:
	var best: Vector2i = cell
	var best_dist: float = 1e9
	var w: int = layout.size.x
	var h: int = layout.size.y
	for y: int in range(h):
		for x: int in range(w):
			var c: Vector2i = Vector2i(x, y)
			if not is_walkable(c):
				continue
			var d: float = cell.distance_to(c)
			if d < best_dist:
				best_dist = d
				best = c
	return best


func cell_to_world(cell: Vector2i) -> Vector2:
	return layout.cell_to_world(cell)


func world_to_cell(p: Vector2) -> Vector2i:
	return layout.world_to_cell(p)
