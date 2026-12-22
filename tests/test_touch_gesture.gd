extends TestCase
# S6: TouchGestureClassifier: tap / drag / long_press, multitouch independen.

func test_tap() -> void:
	var c: TouchGestureClassifier = TouchGestureClassifier.new()
	assert_eq(c.feed(&"down", 0, Vector2(100, 100), 1000), &"none", "down = none")
	assert_eq(c.feed(&"up", 0, Vector2(102, 101), 1100), &"tap", "cepat & dekat = tap")


func test_drag() -> void:
	var c: TouchGestureClassifier = TouchGestureClassifier.new()
	assert_eq(c.feed(&"down", 0, Vector2(100, 100), 1000), &"none", "down = none")
	assert_eq(c.feed(&"move", 0, Vector2(140, 100), 1050), &"drag", "gerak jauh = drag")
	assert_eq(c.feed(&"up", 0, Vector2(140, 100), 1100), &"drag", "up setelah drag = drag")


func test_long_press() -> void:
	var c: TouchGestureClassifier = TouchGestureClassifier.new()
	assert_eq(c.feed(&"down", 0, Vector2(50, 50), 2000), &"none", "down = none")
	assert_eq(c.feed(&"up", 0, Vector2(51, 50), 2600), &"long_press", "tahan >= 500 ms = long_press")


func test_multitouch_independent() -> void:
	var c: TouchGestureClassifier = TouchGestureClassifier.new()
	assert_eq(c.feed(&"down", 0, Vector2(10, 10), 3000), &"none", "jari 0 down")
	assert_eq(c.feed(&"down", 1, Vector2(200, 200), 3010), &"none", "jari 1 down")
	assert_eq(c.feed(&"move", 1, Vector2(240, 200), 3020), &"drag", "jari 1 drag")
	assert_eq(c.feed(&"up", 0, Vector2(11, 10), 3080), &"tap", "jari 0 tetap tap")
	assert_eq(c.feed(&"up", 1, Vector2(240, 200), 3090), &"drag", "jari 1 tetap drag")
	assert_eq(c.active_count(), 0, "semua jari lepas")


func test_unknown_index_none() -> void:
	var c: TouchGestureClassifier = TouchGestureClassifier.new()
	assert_eq(c.feed(&"up", 5, Vector2.ZERO, 10), &"none", "up tanpa down = none")
