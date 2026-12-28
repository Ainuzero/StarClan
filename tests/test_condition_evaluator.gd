extends TestCase
## Unit tests for ConditionEvaluator DSL logic.

class MockHost extends NarrativeHost:
	var stats: Dictionary = {"fuel": 50.0, "oxygen": 20.0, "stamina": 80.0, "moral": 60.0}
	var items: Dictionary = {"scrap": 5, "pemindai_tangan": 1}
	var flags: Dictionary = {"investigated_starclan": true}
	var counters: Dictionary = {"visits": 3}
	var quests: Dictionary = {"mercusuar_kejora": "active"}
	var skills: Dictionary = {"engineering": 3}

	func get_stat(sn: StringName) -> float:
		return float(stats.get(String(sn), 0.0))

	func get_item_count(id: StringName) -> int:
		return int(items.get(String(id), 0))

	func has_flag(id: StringName) -> bool:
		return bool(flags.get(String(id), false))

	func get_counter(id: StringName) -> int:
		return int(counters.get(String(id), 0))

	func get_quest_state(id: StringName) -> String:
		return str(quests.get(String(id), "not_started"))

	func get_skill_level(sn: StringName) -> int:
		return int(skills.get(String(sn), 1))

	func get_loc_info() -> Dictionary:
		return {"system": &"kejora", "anomaly": &"kristal", "station": true, "faction": &"solaria"}


func test_basic_comparisons() -> void:
	var host: MockHost = MockHost.new()
	assert_true(ConditionEvaluator.evaluate(["fuel>=40"], host))
	assert_true(ConditionEvaluator.evaluate(["fuel>40"], host))
	assert_true(ConditionEvaluator.evaluate(["fuel<=50"], host))
	assert_true(ConditionEvaluator.evaluate(["fuel==50"], host))
	assert_false(ConditionEvaluator.evaluate(["fuel<40"], host))
	assert_false(ConditionEvaluator.evaluate(["fuel!=50"], host))


func test_and_logic() -> void:
	var host: MockHost = MockHost.new()
	assert_true(ConditionEvaluator.evaluate(["fuel>=40", "oxygen>=15", "moral>=50"], host))
	assert_false(ConditionEvaluator.evaluate(["fuel>=40", "oxygen>=50"], host))


func test_or_logic() -> void:
	var host: MockHost = MockHost.new()
	assert_true(ConditionEvaluator.evaluate_clause("fuel<20|moral>=50", host))
	assert_false(ConditionEvaluator.evaluate_clause("fuel<20|oxygen>80", host))


func test_negation_logic() -> void:
	var host: MockHost = MockHost.new()
	assert_true(ConditionEvaluator.evaluate_clause("!flag:unknown_flag", host))
	assert_false(ConditionEvaluator.evaluate_clause("!flag:investigated_starclan", host))


func test_domain_conditions() -> void:
	var host: MockHost = MockHost.new()
	assert_true(ConditionEvaluator.evaluate_clause("item:scrap>=3", host))
	assert_true(ConditionEvaluator.evaluate_clause("item:pemindai_tangan", host))
	assert_true(ConditionEvaluator.evaluate_clause("flag:investigated_starclan", host))
	assert_true(ConditionEvaluator.evaluate_clause("counter:visits>=2", host))
	assert_true(ConditionEvaluator.evaluate_clause("quest:mercusuar_kejora:active", host))
	assert_true(ConditionEvaluator.evaluate_clause("skill:engineering>=2", host))
	assert_true(ConditionEvaluator.evaluate_clause("loc:system=kejora", host))
	assert_true(ConditionEvaluator.evaluate_clause("loc:station", host))
	assert_true(ConditionEvaluator.evaluate_clause("loc:anomaly", host))


func test_rand_condition() -> void:
	var host: MockHost = MockHost.new()
	var rng: SeededRng = SeededRng.new(42)
	var roll: float = rng.randf()
	rng.setup(42)
	assert_near(rng.randf(), roll, 0.000001, "Resetting the seed reproduces the same roll")
	rng.setup(42)
	assert_true(ConditionEvaluator.evaluate_clause("rand<=%.9f" % (roll + 0.001), host, rng))
	rng.setup(42)
	assert_false(ConditionEvaluator.evaluate_clause("rand<=%.9f" % (roll - 0.001), host, rng))
