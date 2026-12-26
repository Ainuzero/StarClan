extends TestCase
# test_player_data.gd: round-trip to_dict/from_dict.

func test_default_values() -> void:
	var p := PlayerData.default()
	assert_eq(p.room_id, "kokpit", "default room_id kokpit")
	assert_eq(p.cell.x, 3, "default cell x 3")
	assert_eq(p.cell.y, 6, "default cell y 6")
	assert_eq(p.facing, "down", "default facing down")
	assert_eq(p.credits, 500, "default credits 500")


func test_round_trip() -> void:
	var p := PlayerData.default()
	p.credits = 750
	p.room_id = "ruang_tengah"
	p.cell = Vector2i(10, 5)
	p.facing = "left"
	var d: Dictionary = p.to_dict()
	var restored: PlayerData = PlayerData.from_dict(d)
	assert_eq(restored.room_id, "ruang_tengah", "restore room_id")
	assert_eq(restored.cell.x, 10, "restore cell x")
	assert_eq(restored.cell.y, 5, "restore cell y")
	assert_eq(restored.facing, "left", "restore facing")
	assert_eq(restored.credits, 750, "restore credits")
