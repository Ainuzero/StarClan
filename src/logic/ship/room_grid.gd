class_name RoomGrid
extends RefCounted
# S3: A* grid dari ShipLayout. Diagonal dilarang.
# is_walkable(cell), find_path(a, b) -> Array[Vector2i], nearest_walkable(cell).

var layout: ShipLayout = null
var grid: AStarGrid2D = null
var blocked: Dictionary = {}  # String "x,y" -> true (prop solid)


static func build(ship_layout: ShipLayout) -> RoomGrid:
	var g: RoomGrid = RoomGrid.new()
	g.layout = ship_layout
	g.grid = AStarGrid2D.new()
	g.grid.region = Rect2i(0, 0, ship_layout.size.x, ship_layout.size.y)
	g.grid.cell_size = Vector2(1.0, 1.0)
	g.grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	g.grid.update()
	g.blocked = {}
	# prop solid -> titik tidak bisa dilalui
	for reg: Dictionary in ship_layout.regions:
		var origin: Array = reg.get("origin", [0, 0]) as Array
		var ox: int = int(origin[0])
		var oy: int = int(origin[1])
		for p: Dictionary in reg.get("props", []) as Array:
			if not bool(p.get("solid", false)):
				continue
			var cell: Array = p.get("cell", [0, 0]) as Array
			var fp: Array = p.get("footprint", [1, 1]) as Array
			for dy: int in range(int(fp[1])):
				for dx: int in range(int(fp[0])):
					g.blocked["%d,%d" % [int(cell[0]) + ox + dx, int(cell[1]) + oy + dy]] = true
	# dinding & void -> solid
	for y: int in range(ship_layout.size.y):
		for x: int in range(ship_layout.size.x):
			var c: Vector2i = Vector2i(x, y)
			if not ship_layout.is_walkable(c):
				g.grid.set_point_solid(c, true)
			elif g.blocked.has("%d,%d" % [x, y]):
				g.grid.set_point_solid(c, true)
	return g


func is_walkable(cell: Vector2i) -> bool:
	if layout == null or not layout.is_walkable(cell):
		return false
	return not blocked.has("%d,%d" % [cell.x, cell.y])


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
	if layout == null:
		return best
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
	if layout == null:
		return Vector2.ZERO
	return layout.cell_to_world(cell)


func world_to_cell(p: Vector2) -> Vector2i:
	if layout == null:
		return Vector2i.ZERO
	return layout.world_to_cell(p)
