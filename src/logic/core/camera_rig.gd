class_name CameraRig
extends RefCounted
# S7: Batas kamera ala Stardew (top-down 3/4). Kamera anak Ryu: zoom 1, tanpa smoothing.
# compute(room_px, view, margin) -> Rect2i batas.
#   - ruangan lebih besar dari viewport pada suatu sumbu -> kamera boleh bergerak
#     di antara [margin, room - view - margin].
#   - ruangan lebih kecil -> dikunci di tengah ruangan; batas dikembalikan sebagai
#     rect sebesar viewport yang dipusatkan, sehingga posisi kamera = center.
# Catatan: Camera2DDdijkkan tanpa `offset` (offset menggeser view dan merusak
# pemusatan). Posisi kamera = limit_left + view_width/2.


static func compute(room_px: Vector2i, view: Vector2i, margin: int) -> Rect2i:
	var min_x: int = 0
	var max_x: int = 0
	var min_y: int = 0
	var max_y: int = 0
	# Sumbu X: kalau ruang gerak cukup -> kamera bebas dalam [margin, room-view-margin].
	# Selain itu (ruangan <= viewport + 2*margin) -> kunci di tengah ruangan.
	if room_px.x > view.x + 2 * margin:
		min_x = margin
		max_x = room_px.x - view.x - margin
	else:
		var center_x: int = room_px.x / 2
		min_x = center_x - view.x / 2
		max_x = center_x + view.x / 2
	if room_px.y > view.y + 2 * margin:
		min_y = margin
		max_y = room_px.y - view.y - margin
	else:
		var center_y: int = room_px.y / 2
		min_y = center_y - view.y / 2
		max_y = center_y + view.y / 2
	return Rect2i(Vector2i(min_x, min_y), Vector2i(max_x - min_x, max_y - min_y))
