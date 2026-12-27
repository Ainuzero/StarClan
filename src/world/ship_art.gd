class_name ShipArt
extends Node2D
# Latar bintang + dinding 3/4: sisi depan tinggi, puncak dinding gelap, bayangan lantai.

var layout: ShipLayout = null
var _face: Texture2D = load("res://assets/art/tiles/ship/wall_face.png")
var _low: Texture2D = load("res://assets/art/tiles/ship/wall_low.png")
var _window: Texture2D = load("res://assets/art/props/ship/window_small.png")
var _lamp: Texture2D = load("res://assets/art/props/ship/wall_lamp.png")


func _draw() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 7
	var w: float = float(layout.size.x * 32)
	var h: float = float(layout.size.y * 32)
	draw_rect(Rect2(-400.0, -300.0, w + 800.0, h + 600.0), Color.BLACK)
	for i: int in 500:
		var star: Vector2 = Vector2(rng.randi_range(-400, int(w) + 400), rng.randi_range(-300, int(h) + 300))
		draw_rect(Rect2(star, Vector2.ONE), Color(0.8, 0.88, 1.0, rng.randf_range(0.25, 0.9)))
	_draw_thrusters()
	_draw_prow()
	# lambung: pelat baja mengikuti bentuk ruangan
	for pass_data: Array in [[14.0, Color("1f2d42")], [11.0, Color("9fb0c2")], [6.0, Color("c7d3df")]]:
		for cell: Vector2i in _cells():
			draw_rect(Rect2(Vector2(cell * 32), Vector2(32.0, 32.0)).grow(pass_data[0]), pass_data[1])
	for cell: Vector2i in _cells():
		var p: Vector2 = Vector2(cell * 32)
		if _is_floor(cell.x, cell.y):
			_draw_floor(cell, p)
		else:
			draw_rect(Rect2(p, Vector2(32.0, 32.0)), Color("1f2d42"))
			draw_rect(Rect2(p + Vector2(3.0, 3.0), Vector2(26.0, 26.0)), Color("9fb0c2"))


func _cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y: int in layout.size.y:
		for x: int in layout.size.x:
			# abaikan bingkai tepi peta
			if x == 0 or y == 0 or x == layout.size.x - 1 or y == layout.size.y - 1:
				continue
			if _is_floor(x, y) or layout.wall_at(Vector2i(x, y)) == "#":
				out.append(Vector2i(x, y))
	return out


func _draw_floor(cell: Vector2i, p: Vector2) -> void:
	draw_rect(Rect2(p, Vector2(32.0, 32.0)), Color("e9eef2"))
	draw_rect(Rect2(p, Vector2(32.0, 1.0)), Color("c7d3df"))
	draw_rect(Rect2(p, Vector2(1.0, 32.0)), Color("c7d3df"))
	var n: int = (cell.x * 7 + cell.y * 13) % 11
	if n == 0:
		for i: int in 4:
			draw_rect(Rect2(p + Vector2(8.0, 9.0 + i * 4.0), Vector2(16.0, 2.0)), Color("9fb0c2"))
	elif n == 1:
		for c: Vector2 in [Vector2(4, 4), Vector2(26, 4), Vector2(4, 26), Vector2(26, 26)]:
			draw_rect(Rect2(p + c, Vector2(2.0, 2.0)), Color("9fb0c2"))
	if not _is_floor(cell.x, cell.y - 1):
		draw_rect(Rect2(p, Vector2(32.0, 7.0)), Color(0.12, 0.18, 0.26, 0.18))


func _draw_thrusters() -> void:
	# tiga nozzle di buritan, menempel ke ruang mesin (x = 3)
	for y: float in [226.0, 288.0, 350.0]:
		draw_rect(Rect2(62.0, y - 8.0, 34.0, 16.0), Color("9fb0c2"))
		var bell: PackedVector2Array = PackedVector2Array([Vector2(66, y - 14), Vector2(66, y + 14), Vector2(18, y + 28), Vector2(18, y - 28)])
		draw_colored_polygon(bell, Color("46566e"))
		draw_polyline(bell, Color("1f2d42"), 3.0)
		draw_rect(Rect2(12.0, y - 24.0, 8.0, 48.0), Color("e2b33c"))


func _draw_prow() -> void:
	# moncong bersegi di kanan kokpit (kokpit: x 47..56, y 6..11)
	var x: float = 57.0 * 32.0
	var hull: PackedVector2Array = PackedVector2Array([Vector2(x, 180), Vector2(x + 56, 216), Vector2(x + 84, 264), Vector2(x + 84, 312), Vector2(x + 56, 360), Vector2(x, 396)])
	draw_colored_polygon(hull, Color("c7d3df"))
	draw_polyline(hull, Color("1f2d42"), 5.0)
	var glass: Array[PackedVector2Array] = [
		PackedVector2Array([Vector2(x + 16, 204), Vector2(x + 48, 225), Vector2(x + 62, 256), Vector2(x + 16, 256)]),
		PackedVector2Array([Vector2(x + 16, 262), Vector2(x + 72, 264), Vector2(x + 72, 312), Vector2(x + 16, 314)]),
		PackedVector2Array([Vector2(x + 16, 320), Vector2(x + 62, 320), Vector2(x + 48, 351), Vector2(x + 16, 372)])]
	for pane: PackedVector2Array in glass:
		draw_colored_polygon(pane, Color("0b1020"))
		draw_polyline(pane + PackedVector2Array([pane[0]]), Color("e9eef2"), 7.0)


func draw_faces(target: CanvasItem) -> void:
	for y: int in layout.size.y:
		for x: int in layout.size.x:
			if layout.wall_at(Vector2i(x, y)) != "#" or _is_floor(x, y) or not _is_floor(x, y + 1):
				continue
			var tall: bool = not _is_floor(x, y - 1)
			var tex: Texture2D = _face if tall else _low
			var top: float = float((y + 1) * 32 - tex.get_height())
			target.draw_texture(tex, Vector2(x * 32, top))
			target.draw_rect(Rect2(x * 32, (y + 1) * 32, 32, 5), Color(0.05, 0.08, 0.16, 0.2))
			for stripe: Array in [[0, "243b6b"], [4, "e2b33c"], [7, "c8433b"]]:
				target.draw_rect(Rect2(x * 32, top + 20.0 + stripe[0], 32, 3), Color(stripe[1]))
			# ujung dinding diberi bingkai supaya sambungan ke pintu/sisi rapi
			for side: int in [-1, 1]:
				if _is_floor(x + side, y):
					var edge: float = float(x * 32) if side < 0 else float(x * 32 + 29)
					target.draw_rect(Rect2(edge, top, 3.0, tex.get_height()), Color("26304a"))
			var inside: bool = not _is_floor(x - 1, y) and not _is_floor(x + 1, y)
			if tall and inside and x % 7 == 3:
				target.draw_texture_rect(_window, Rect2(x * 32 + 4, top + 12.0, 24, 24), false)
			elif tall and inside and x % 7 == 0:
				target.draw_texture(_lamp, Vector2(x * 32 + 9, top + 9.0))


func _is_floor(x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= layout.size.x or y >= layout.size.y:
		return false
	return layout.floor_at(Vector2i(x, y)) == "."
