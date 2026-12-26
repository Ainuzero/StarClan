extends TestCase
# test_touch_gesture.gd: tap/drag/long_press; multitouch independen.

func _classifier() -> TouchGestureClassifier:
	return TouchGestureClassifier.new()


func test_tap_short_duration() -> void:
	var c: TouchGestureClassifier = _classifier()
	c.feed(&"pressed", 0, Vector2(100, 100), 1000)
	var result: StringName = c.feed(&"released", 0, Vector2(100, 102), 1100)
	assert_eq(result, "tap", "durasi 100ms + gerak 2px = tap")


func test_drag_movement() -> void:
	var c: TouchGestureClassifier = _classifier()
	c.feed(&"pressed", 0, Vector2(100, 100), 1000)
	var result: StringName = c.feed(&"dragged", 0, Vector2(120, 100), 1100)
	assert_eq(result, "drag", "gerak 20px = drag")


func test_long_press() -> void:
	var c: TouchGestureClassifier = _classifier()
	c.feed(&"pressed", 0, Vector2(100, 100), 1000)
	var result: StringName = c.feed(&"released", 0, Vector2(100, 100), 1600)
	assert_eq(result, "long_press", "durasi 600ms = long_press")


func test_multitouch_independent() -> void:
	var c: TouchGestureClassifier = _classifier()
	c.feed(&"pressed", 0, Vector2(100, 100), 1000)
	c.feed(&"pressed", 1, Vector2(200, 200), 1000)
	var r0: StringName = c.feed(&"released", 0, Vector2(100, 101), 1100)
	var r1: StringName = c.feed(&"released", 1, Vector2(250, 200), 1100)
	assert_eq(r0, "tap", "jari 0: tap")
	assert_eq(r1, "drag", "jari 1: drag")
