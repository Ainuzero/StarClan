extends TestCase
# S8: PlayerData round-trip to_dict/from_dict dan terdaftar di SystemBootstrap.

func setup() -> void:
	DataDB.load_all()


func test_round_trip() -> void:
	var p: PlayerData = PlayerData.new()
	p.set_position(&"ruang_tengah", Vector2i(12, 7), &"left")
	p.credits = 420
	var d: Dictionary = p.to_dict()
	var q: PlayerData = PlayerData.new()
	q.from_dict(d)
	assert_eq(q.room_id, &"ruang_tengah", "room_id pulih")
	assert_eq(q.cell, Vector2i(12, 7), "cell pulih")
	assert_eq(q.facing, &"left", "facing pulih")
	assert_eq(q.credits, 420, "credits pulih")


func test_defaults_from_empty_dict() -> void:
	var q: PlayerData = PlayerData.new()
	q.from_dict({})
	assert_eq(q.room_id, &"kokpit", "room default kokpit")
	assert_eq(q.credits, 500, "credits default 500")
	assert_eq(q.facing, &"down", "facing default down")


func test_bootstrap_registers_player() -> void:
	var state: Node = GameState
	state.new_game(123)
	assert_true(state.has_system(&"player"), "sistem player terdaftar")
	var obj: RefCounted = state.get_system(&"player")
	assert_true(obj is PlayerData, "sistem player bertipe PlayerData")
	if obj is PlayerData:
		assert_eq((obj as PlayerData).credits, 500, "start_credits dari balance 500")
	var dump: Dictionary = state.to_dict()
	var sys: Dictionary = dump.get("systems", {}) as Dictionary
	assert_true(sys.has(&"player"), "player ikut to_dict GameState")
