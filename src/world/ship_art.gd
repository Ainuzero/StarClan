class_name ShipArt
extends Node2D
# Latar bintang + dinding 3/4: sisi depan tinggi, puncak dinding gelap, bayangan lantai.

const ART: String = "res://assets/art/ships/apollo/"

var layout: ShipLayout = null
var _floors: Dictionary = {}
var _hull: Texture2D = load(ART + "hull.png")
var _faces: Array[Texture2D] = [load(ART + "face_a.png"), load(ART + "face_b.png"), load(ART + "face_c.png")]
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
	# lambung: pelat baja mengikuti bentuk ruangan
	for pass_data: Array in [[14.0, Color("1f2d42")], [11.0, Color("9fb0c2")], [6.0, Color("c7d3df")]]:
		for cell: Vector2i in _cells():
			draw_rect(Rect2(Vector2(cell * 32), Vector2(32.0, 32.0)).grow(pass_data[0]), pass_data[1])
	for cell: Vector2i in _cells():
		var p: Vector2 = Vector2(cell * 32)
		if _is_floor(cell.x, cell.y):
			_draw_floor(cell, p)
		else:
			draw_texture(_hull, p, Color(0.72, 0.77, 0.85))
			# garis tepi hanya di sisi yang berbatasan dengan lantai
			if _is_floor(cell.x - 1, cell.y):
				draw_rect(Rect2(p, Vector2(3.0, 32.0)), Color("1f2d42"))
			if _is_floor(cell.x + 1, cell.y):
				draw_rect(Rect2(p + Vector2(29.0, 0.0), Vector2(3.0, 32.0)), Color("1f2d42"))
			if _is_floor(cell.x, cell.y - 1):
				draw_rect(Rect2(p, Vector2(32.0, 3.0)), Color("1f2d42"))


func _cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y: int in layout.size.y:
		for x: int in layout.size.x:
			# abaikan bingkai tepi peta
			if _in_cockpit(x, y):
				continue
			if x == 0 or y == 0 or x == layout.size.x - 1 or y == layout.size.y - 1:
				continue
			if _is_floor(x, y) or layout.wall_at(Vector2i(x, y)) == "#":
				out.append(Vector2i(x, y))
	return out


# kokpit digambar penuh oleh ShipRooms
func _in_cockpit(x: int, y: int) -> bool:
	var origin: Vector2i = layout.region_origin(&"kokpit")
	return x >= origin.x and y >= origin.y - 2


func _draw_floor(cell: Vector2i, p: Vector2) -> void:
	var n: int = (cell.x * 7 + cell.y * 13) % 29
	var tile: String = "floor_a"
	if n == 0:
		tile = "floor_vent"
	elif n == 1:
		tile = "floor_grid"
	elif n < 5:
		tile = "floor_b"
	if not _floors.has(tile):
		_floors[tile] = load(ART + tile + ".png")
	draw_texture(_floors[tile] as Texture2D, p)
	if not _is_floor(cell.x, cell.y - 1):
		draw_rect(Rect2(p, Vector2(32.0, 7.0)), Color(0.12, 0.18, 0.26, 0.18))


func draw_faces(target: CanvasItem) -> void:
	for y: int in layout.size.y:
		for x: int in layout.size.x:
			if _in_cockpit(x, y) or layout.region_at(Vector2i(x, y)) == &"kamar_ryu" or layout.wall_at(Vector2i(x, y)) != "#" or _is_floor(x, y) or not _is_floor(x, y + 1):
				continue
			var tall: bool = not _is_floor(x, y - 1)
			var tex: Texture2D = _faces[1 if x % 9 == 4 else (2 if x % 11 == 6 else 0)]
			var top: float = float((y + 1) * 32 - tex.get_height())
			target.draw_texture(tex, Vector2(x * 32, top))
			target.draw_rect(Rect2(x * 32, (y + 1) * 32, 32, 5), Color(0.05, 0.08, 0.16, 0.2))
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
