class_name RoomGrid
extends RefCounted
# S3: grid navigasi ruangan dari RoomLayout. AStarGrid2D tanpa diagonal.

const TILE: int = 16

var size: Vector2i = Vector2i.ZERO
var _walkable: Dictionary = {}
var _astar: AStarGrid2D = null


func setup(layout: RoomLayout) -> void:
	if layout == null:
		return
	size = layout.size
	_astar = AStarGrid2D.new()
	_astar.region = Rect2i(Vector2i.ZERO, size)
	_astar.cell_size = Vector2(float(TILE), float(TILE))
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	_astar.update()
	_walkable.clear()
	for y: int in range(size.y):
		for x: int in range(size.x):
			var cell: Vector2i = Vector2i(x, y)
			var ok: bool = layout.is_floor_walkable(cell)
			_walkable[cell] = ok
			_astar.set_point_solid(cell, not ok)
	for prop: Dictionary in layout.props:
		if bool(prop.get("solid", false)):
			_block_prop(prop)


func _block_prop(prop: Dictionary) -> void:
	var origin: Vector2i = RoomLayout.cell_of(prop.get("cell", null))
	var fp: Array = prop.get("footprint", [1, 1]) as Array
	for dy: int in range(int(fp[1])):
		for dx: int in range(int(fp[0])):
			var c: Vector2i = origin + Vector2i(dx, dy)
			_walkable[c] = false
			if _in_bounds(c):
				_astar.set_point_solid(c, true)


func _in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < size.x and cell.y < size.y


func is_walkable(cell: Vector2i) -> bool:
	return bool(_walkable.get(cell, false))


func find_path(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var empty: Array[Vector2i] = []
	if _astar == null or not is_walkable(a) or not is_walkable(b):
		return empty
	if a == b:
		var single: Array[Vector2i] = [a]
		return single
	var raw: Array = _astar.get_id_path(a, b)
	var out: Array[Vector2i] = []
	for p: Variant in raw:
		out.append(p as Vector2i)
	if out.is_empty():
		return empty
	return out


func nearest_walkable(cell: Vector2i) -> Vector2i:
	if is_walkable(cell):
		return cell
	var max_r: int = max(size.x, size.y)
	for r: int in range(1, max_r + 1):
		var best: Vector2i = Vector2i(-1, -1)
		for dy: int in range(-r, r + 1):
			for dx: int in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var c: Vector2i = cell + Vector2i(dx, dy)
				if not is_walkable(c):
					continue
				if best.x < 0 or (dx * dx + dy * dy) < _dist_sq(cell, best):
					best = c
		if best.x >= 0:
			return best
	return cell


func _dist_sq(a: Vector2i, b: Vector2i) -> int:
	var d: Vector2i = a - b
	return d.x * d.x + d.y * d.y


func cell_to_world(cell: Vector2i) -> Vector2:
	return Vector2((float(cell.x) + 0.5) * float(TILE), (float(cell.y) + 0.5) * float(TILE))


func world_to_cell(p: Vector2) -> Vector2i:
	return Vector2i(int(floor(p.x / float(TILE))), int(floor(p.y / float(TILE))))
