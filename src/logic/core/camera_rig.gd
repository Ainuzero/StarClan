class_name CameraRig
extends RefCounted
# Batas kamera 2D (limit dalam piksel dunia). Bila ruangan lebih kecil dari viewport
# pada suatu sumbu -> kamera dikunci di tengah ruangan.


static func compute(room_px: Vector2i, view: Vector2i, margin: int) -> Rect2i:
	var xs: Vector2i = _axis(room_px.x, view.x, margin)
	var ys: Vector2i = _axis(room_px.y, view.y, margin)
	return Rect2i(xs.x, ys.x, xs.y - xs.x, ys.y - ys.x)


static func _axis(room: int, view: int, margin: int) -> Vector2i:
	if room <= view:
		var pad: int = (view - room) / 2
		return Vector2i(-pad, room + pad)
	return Vector2i(-margin, room + margin)


static func apply_to_camera(cam: Camera2D, bounds: Rect2i) -> void:
	cam.limit_left = bounds.position.x
	cam.limit_top = bounds.position.y
	cam.limit_right = bounds.position.x + bounds.size.x
	cam.limit_bottom = bounds.position.y + bounds.size.y
