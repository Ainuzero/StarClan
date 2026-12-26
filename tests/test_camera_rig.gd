extends TestCase
# test_camera_rig.gd: ruangan kecil terpusat (batas = viewport yang dipusatkan);
# ruangan besar terkunci pada tepi (batas = margin..room-view-margin).

func test_small_room_centered() -> void:
	# kokpit 20x12 tile = 320x192 px, lebih kecil dari viewport 480x270
	var bounds: Rect2i = CameraRig.compute(Vector2i(320, 192), Vector2i(480, 270), 8)
	assert_eq(bounds.size.x, 480, "batas X sama dengan lebar viewport")
	assert_eq(bounds.size.y, 270, "batas Y sama dengan tinggi viewport")
	# posisi kamera = limit_left + view/2 harus = center ruangan (160, 96)
	var cam_x: int = bounds.position.x + 480 / 2
	var cam_y: int = bounds.position.y + 270 / 2
	assert_eq(cam_x, 160, "kamera X harus di tengah ruangan")
	assert_eq(cam_y, 96, "kamera Y harus di tengah ruangan")


func test_large_room_clamped() -> void:
	var bounds: Rect2i = CameraRig.compute(Vector2i(1000, 800), Vector2i(480, 270), 8)
	assert_eq(bounds.position.x, 8, "min_x = margin")
	assert_eq(bounds.position.y, 8, "min_y = margin")
	assert_eq(bounds.size.x, 1000 - 480 - 16, "lebar batas X = room - view - 2*margin")
	assert_eq(bounds.size.y, 800 - 270 - 16, "tinggi batas Y = room - view - 2*margin")
	assert_true(bounds.position.x + bounds.size.x <= 1000 - 8, "max_x <= room - margin")
	assert_true(bounds.position.y + bounds.size.y <= 800 - 8, "max_y <= room - margin")


func test_exact_size_room() -> void:
	# ruangan tepat sebesar viewport -> batasDegenerate, kamera terkunci
	var bounds: Rect2i = CameraRig.compute(Vector2i(480, 270), Vector2i(480, 270), 8)
	assert_eq(bounds.size.x, 480, "batas X = viewport")
	assert_eq(bounds.size.y, 270, "batas Y = viewport")
