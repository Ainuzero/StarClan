extends TestCase
# S8: CameraRig: ruangan kecil dipusatkan; ruangan besar terkunci pada tepi + margin.

const VIEW: Vector2i = Vector2i(480, 270)


func test_small_room_centered() -> void:
	var r: Rect2i = CameraRig.compute(Vector2i(320, 180), VIEW, 8)
	assert_eq(r.size, Vector2i(480, 270), "lebar/tinggi batas = viewport (ruangan kecil)")
	assert_eq(r.position, Vector2i(-80, -45), "ruangan kecil dipusatkan")


func test_large_room_edges_with_margin() -> void:
	var r: Rect2i = CameraRig.compute(Vector2i(640, 360), VIEW, 8)
	assert_eq(r.position, Vector2i(-8, -8), "tepi kiri-atas = -margin")
	assert_eq(r.size, Vector2i(656, 376), "batas = ruangan + 2 margin")


func test_mixed_axes() -> void:
	var r: Rect2i = CameraRig.compute(Vector2i(320, 480), VIEW, 8)
	assert_eq(r.size.x, 480, "sumbu x kecil -> terkunci lebar viewport")
	assert_eq(r.position.x, -80, "sumbu x dipusatkan")
	assert_eq(r.position.y, -8, "sumbu y besar -> terkunci tepi")
