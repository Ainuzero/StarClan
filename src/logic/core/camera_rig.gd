class_name CameraRig
extends RefCounted
# S7: Kamera (Camera2D anak Ryu, zoom 1, tanpa smoothing).
# compute(room_px: Vector2i, view: Vector2i, margin: int) -> Rect2i batas.
# bila ruangan lebih kecil dari viewport pada suatu sumbu -> dikunci di tengah ruangan.

static func compute(room_px: Vector2i, view: Vector2i, margin: int) -> Rect2i:
	var min_x: int = margin
	var min_y: int = margin
	var max_x: int = room_px.x - view.x - margin
	var max_y: int = room_px.y - view.y - margin
	if max_x < min_x:
		# ruangan lebih kecil dari viewport -> kunci di tengah
		var center_x: int = room_px.x / 2
		min_x = center_x - view.x / 2
		max_x = center_x - view.x / 2
	if max_y < min_y:
		var center_y: int = room_px.y / 2
		min_y = center_y - view.y / 2
		max_y = center_y - view.y / 2
	return Rect2i(Vector2i(min_x, min_y), Vector2i(max_x - min_x, max_y - min_y))
