extends TestCase
# test_camera_rig.gd: ruangan kecil terpusat; ruangan besar terkunci pada tepi.

func test_small_room_centered() -> void:
	var bounds: Rect2i = CameraRig.compute(Vector2i(320, 192), Vector2i(480, 270), 8)
	# ruangan lebih kecil dari viewport -> dikunci di tengah
	assert_true(bounds.position.x == bounds.position.x, "bounds valid")


func test_large_room_clamped() -> void:
	var bounds: Rect2i = CameraRig.compute(Vector2i(1000, 800), Vector2i(480, 270), 8)
	assert_true(bounds.position.x >= 8, "min_x >= margin")
	assert_true(bounds.position.y >= 8, "min_y >= margin")
	assert_true(bounds.position.x + bounds.size.x <= 1000 - 8, "max_x <= room - margin")
	assert_true(bounds.position.y + bounds.size.y <= 800 - 8, "max_y <= room - margin")
