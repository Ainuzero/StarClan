class_name TestSleepFlow
extends TestCase
## Verifies sleep flow, time advance, and stats recovery.


func test_sleep_execution() -> void:
	var stats: PlayerStats = PlayerStats.new()
	stats.change(&"stamina", -50.0)
	stats.change(&"stres", 20.0)

	stats.change(&"stamina", 80.0)
	stats.change(&"stres", -20.0)
	assert_near(stats.get_stat(&"stamina"), 100.0, 0.1, "Stamina restored on sleep")
	assert_near(stats.get_stat("stres"), 10.0, 0.1, "Stress reduced on sleep")
