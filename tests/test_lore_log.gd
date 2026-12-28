class_name TestLoreLog
extends TestCase
## Verifies LoreLog storing and unlocking fragments.


func test_lore_log_unlock() -> void:
	var raw: Dictionary = load_json_dict("res://data/lore_fragments.json")
	var log: LoreLog = LoreLog.new(raw)
	assert_eq(log.unlocked_count(), 0, "Initially 0 unlocked")

	var frags: Array[StringName] = [&"lore_game_1", &"lore_game_2"]
	var unlocked: StringName = log.unlock_next(frags)
	assert_eq(unlocked, &"lore_game_1", "First fragment unlocked")
	assert_eq(log.unlocked_count(), 1, "Count is 1")
	assert_true(log.is_unlocked(&"lore_game_1"), "is_unlocked true")
