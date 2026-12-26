class_name CameraRig
extends RefCounted
# S7: Batas kamera ala Stardew (top-down 3/4). Kamera zoom 1, tanpa smoothing.
# compute(room_px, view, margin) -> Rect2i berisi BATAS POSISI KAMERA (pusat view):
#   position = (min_x, min_y), size = (max_x - min_x, max_y - min_y).
#   - ruangan lebih besar dari viewport -> kamera bebas antara
#     [margin + view/2, room - view/2 - margin] (ada ruang gerak).
#   - ruangan lebih kecil atau sama -> kamera dikunci di tengah ruangan,
#     min == max == center ruangan.
# Catatan: posisi kamera dihitung eksplisit di ShipWorld (bukan mengandalkan
# limit_* Camera2D) supaya perilaku pasti di semua versi Godot.


static func compute(room_px: Vector2i, view: Vector2i, margin: int) -> Rect2i:
	var min_x: int = 0
	var max_x: int = 0
	var min_y: int = 0
	var max_y: int = 0
	var half_w: int = view.x / 2
	var half_h: int = view.y / 2
	# Sumbu X
	if room_px.x > view.x + 2 * margin:
		min_x = margin + half_w
		max_x = room_px.x - half_w - margin
	else:
		var center_x: int = room_px.x / 2
		min_x = center_x
		max_x = center_x
	# Sumbu Y
	if room_px.y > view.y + 2 * margin:
		min_y = margin + half_h
		max_y = room_px.y - half_h - margin
	else:
		var center_y: int = room_px.y / 2
		min_y = center_y
		max_y = center_y
	return Rect2i(Vector2i(min_x, min_y), Vector2i(max_x - min_x, max_y - min_y))


static func clamp_center(room_px: Vector2i, view: Vector2i, margin: int, target: Vector2) -> Vector2:
	"""Posisi kamera final: target (posisi pemain) dijepit ke batas compute()."""
	var bounds: Rect2i = compute(room_px, view, margin)
	var min_x: float = float(bounds.position.x)
	var max_x: float = float(bounds.position.x + bounds.size.x)
	var min_y: float = float(bounds.position.y)
	var max_y: float = float(bounds.position.y + bounds.size.y)
	return Vector2(clampf(target.x, min_x, max_x), clampf(target.y, min_y, max_y))
