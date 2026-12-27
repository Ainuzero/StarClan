extends TestCase

const VIEW: Vector2 = Vector2(480.0, 270.0)
const WORLD: Vector2 = Vector2(2080.0, 576.0)


func test_pinch_in_reaches_whole_ship() -> void:
	var pinch: PinchZoom = PinchZoom.new()
	pinch.set_bounds(VIEW, WORLD)
	pinch.press(0, Vector2(140.0, 135.0), VIEW)
	pinch.press(1, Vector2(340.0, 135.0), VIEW)
	pinch.drag(1, Vector2(150.0, 135.0))
	assert_near(pinch.zoom, pinch.min_zoom, 0.001, "zoom out mentok di batas")
	assert_true(WORLD.x * pinch.zoom <= VIEW.x, "seluruh lebar kapal terlihat")


func test_joystick_area_ignored() -> void:
	var pinch: PinchZoom = PinchZoom.new()
	pinch.press(0, Vector2(50.0, 220.0), VIEW)
	pinch.press(1, Vector2(300.0, 135.0), VIEW)
	assert_false(pinch.is_active(), "jari di joystick tidak ikut mencubit")
