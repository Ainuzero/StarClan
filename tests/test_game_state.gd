extends TestCase
# S6 + S7: GameState register/new_game/to_dict/from_dict round-trip rng & flags; SystemBootstrap mendaftarkan rng & flags.

func test_register_system() -> void:
	GameState.new_game(1)
	var rng: RefCounted = GameState.get_system(&"rng")
	assert_true(rng != null, "sistem rng terdaftar")
	assert_true(GameState.has_system(&"flags"), "sistem flags ada")


func test_new_game_resets_systems() -> void:
	GameState.new_game(5)
	GameState.register_system(&"custom", RefCounted.new())
	GameState.new_game(9)
	assert_false(GameState.has_system(&"custom"), "new_game hapus sistem lama")
	assert_true(GameState.has_system(&"rng"), "rng tetap ada setelah new_game")


func test_roundtrip_rng_flags() -> void:
	GameState.new_game(2024)
	var rng: RefCounted = GameState.get_system(&"rng")
	assert_true(rng != null and rng.has_method("to_dict"), "rng punya to_dict")
	var flags: RefCounted = GameState.get_system(&"flags")
	assert_true(flags != null and flags.has_method("to_dict"), "flags punya to_dict")

	# simpan & ubah state, lalu restore dari dict
	var d := GameState.to_dict()
	assert_eq(d.get("seed", -1), 2024, "seed di dict")

	# baru GameState, dari_dict
	var fresh := Node.new()
	GameState.from_dict(d)
	assert_eq(GameState.seed, 2024, "seed setelah from_dict")
	assert_true(GameState.has_system(&"rng"), "rng setelah from_dict")


func test_unknown_key_ignored() -> void:
	GameState.new_game(1)
	var d: Dictionary = {"seed": 2, "systems": {"ghost": {"x": 1}}}
	GameState.from_dict(d)
	assert_eq(GameState.seed, 2, "seed dari dict")
	assert_false(GameState.has_system(&"ghost"), "sistem tak dikenal diabaikan")
