class_name TestLoreLog
extends TestCase
## Verifies LoreLog storing and unlocking fragments.


func test_lore_log_unlock() -> void:
	var log: LoreLog = LoreLog.new()
	assert_eq(log.unlocked.size(), 0, "Initially 0 unlocked")

	var frags: Array[StringName] = [&"lore_game_1", &"lore_game_2"]
	var unlocked: StringName = log.unlock_next(frags)
	assert_eq(unlocked, &"lore_game_1", "First fragment unlocked")
	assert_eq(log.unlocked.size(), 1, "Count is 1")
	assert_true(log.is_unlocked(&"lore_game_1"), "is_unlocked true")
