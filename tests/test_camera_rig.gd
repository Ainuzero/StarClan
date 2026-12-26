extends TestCase
# test_camera_rig.gd: ruangan kecil -> kamera terkunci di tengah ruangan;
# ruangan besar -> kamera bebas antara margin+view/2 dan room-view/2-margin.

func test_small_room_camera_centered() -> void:
	# kokpit 20x12 tile = 320x192 px, lebih kecil dari viewport 480x270
	var bounds: Rect2i = CameraRig.compute(Vector2i(320, 192), Vector2i(480, 270), 8)
	assert_eq(bounds.position.x, 160, "kamera X terkunci di tengah ruangan (320/2)")
	assert_eq(bounds.position.y, 96, "kamera Y terkunci di tengah ruangan (192/2)")
	assert_eq(bounds.size.x, 0, "tidak ada ruang gerak X")
	assert_eq(bounds.size.y, 0, "tidak ada ruang gerak Y")


func test_large_room_camera_free_range() -> void:
	var bounds: Rect2i = CameraRig.compute(Vector2i(1000, 800), Vector2i(480, 270), 8)
	assert_eq(bounds.position.x, 8 + 240, "kamera X min = margin + view/2")
	assert_eq(bounds.position.y, 8 + 135, "kamera Y min = margin + view/2")
	assert_eq(bounds.position.x + bounds.size.x, 1000 - 240 - 8, "kamera X max = room - view/2 - margin")
	assert_eq(bounds.position.y + bounds.size.y, 800 - 135 - 8, "kamera Y max = room - view/2 - margin")


func test_exact_size_room() -> void:
	# ruangan tepat sebesar viewport -> kamera terkunci di tengah (tidak ada ruang gerak)
	var bounds: Rect2i = CameraRig.compute(Vector2i(480, 270), Vector2i(480, 270), 8)
	assert_eq(bounds.position.x, 240, "kamera X = center")
	assert_eq(bounds.position.y, 135, "kamera Y = center")
	assert_eq(bounds.size.x, 0, "tidak ada ruang gerak X")
	assert_eq(bounds.size.y, 0, "tidak ada ruang gerak Y")


func test_clamp_center_small_room() -> void:
	# pemain jauh dari tengah -> kamera tetap di tengah ruangan
	var pos: Vector2 = CameraRig.clamp_center(Vector2i(320, 192), Vector2i(480, 270), 8, Vector2(56.0, 104.0))
	assert_near(pos.x, 160.0, 0.001, "kamera X harus di tengah")
	assert_near(pos.y, 96.0, 0.001, "kamera Y harus di tengah")


func test_clamp_center_large_room() -> void:
	# pemain di tepi -> kamera dijepit ke batas ruang gerak
	var pos: Vector2 = CameraRig.clamp_center(Vector2i(1000, 800), Vector2i(480, 270), 8, Vector2(0.0, 0.0))
	assert_near(pos.x, 248.0, 0.001, "kamera X dijepit ke min")
	assert_near(pos.y, 143.0, 0.001, "kamera Y dijepit ke min")
