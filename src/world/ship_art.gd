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
	draw_rect(Rect2(-400.0, -300.0, float(layout.size.x * 32 + 800), float(layout.size.y * 32 + 600)), Color("0b1020"))
	for i: int in 500:
		var star: Vector2 = Vector2(rng.randi_range(-400, layout.size.x * 32 + 400), rng.randi_range(-300, layout.size.y * 32 + 300))
		draw_rect(Rect2(star, Vector2.ONE), Color(0.8, 0.88, 1.0, rng.randf_range(0.25, 0.9)))
	for y: int in layout.size.y:
		for x: int in layout.size.x:
			var p: Vector2 = Vector2(x * 32, y * 32)
			if layout.floor_at(Vector2i(x, y)) == ".":
				continue
			if layout.wall_at(Vector2i(x, y)) != "#":
				continue
			if _is_floor(x, y + 1):
				continue
			draw_rect(Rect2(p, Vector2(32.0, 32.0)), Color("26324c"))
			if _is_floor(x - 1, y):
				draw_rect(Rect2(p, Vector2(3.0, 32.0)), Color("8b99b5"))
			if _is_floor(x + 1, y):
				draw_rect(Rect2(p + Vector2(29.0, 0.0), Vector2(3.0, 32.0)), Color("8b99b5"))
			if _is_floor(x, y - 1):
				draw_rect(Rect2(p, Vector2(32.0, 4.0)), Color("8b99b5"))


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
