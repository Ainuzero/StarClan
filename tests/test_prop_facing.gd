extends TestCase


func test_view_follows_wall() -> void:
	var layout: ShipLayout = ShipLayout.load_file()
	var origin: Vector2i = layout.region_origin(&"storage")
	var one: Vector2i = Vector2i(1, 1)
	assert_eq(PropFacing.view_for(layout, origin + Vector2i(3, 0), one), &"front", "dinding atas")
	assert_eq(PropFacing.view_for(layout, origin + Vector2i(3, 3), one), &"back", "dinding bawah")
	assert_eq(PropFacing.view_for(layout, origin + Vector2i(0, 2), one), &"right", "dinding kiri")
	assert_eq(PropFacing.view_for(layout, origin + Vector2i(5, 2), one), &"left", "dinding kanan")
