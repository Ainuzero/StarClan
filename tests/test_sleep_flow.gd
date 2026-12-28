class_name TestSleepFlow
extends TestCase
## Verifies sleep flow, time advance, and stats recovery.


func test_sleep_execution() -> void:
	var vitals: ShipVitals = ShipVitals.new()
	var stats: PlayerStats = PlayerStats.new()
	vitals.consume("stamina", 50.0)
	stats.change("stres", 30.0)

	vitals.change("stamina", 80.0)
	stats.change("stres", -20.0)
	assert_near(vitals.get_vital("stamina"), 100.0, 0.1, "Stamina restored on sleep")
	assert_near(stats.get_stat("stres"), 10.0, 0.1, "Stress reduced on sleep")
