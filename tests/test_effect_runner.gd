extends TestCase
## Unit tests for EffectRunner execution and EventFloor protection.

class MockRunnerHost extends NarrativeHost:
	var vitals: Dictionary = {"fuel": 20.0, "oxygen": 10.0, "hull": 8.0}
	var applied_tokens: Array[EffectToken] = []

	func apply_effect(token: EffectToken, is_risky: bool = false) -> void:
		applied_tokens.append(token)
		if token.kind == &"stat" and vitals.has(String(token.target)):
			var amt: float = float(token.value)
			var delta: float = amt if token.op == "+=" else -amt
			if delta < 0.0 and not is_risky:
				var clamped_loss: float = EventFloor.clamp_loss(vitals[String(token.target)], -delta, 5.0)
				delta = -clamped_loss
			vitals[String(token.target)] += delta


func test_registry_coverage() -> void:
	assert_true(EffectRunner.is_registered_token(&"stat"))
	assert_true(EffectRunner.is_registered_token(&"item"))
	assert_true(EffectRunner.is_registered_token(&"flag"))
	assert_true(EffectRunner.is_registered_token(&"counter"))
	assert_true(EffectRunner.is_registered_token(&"time"))
	assert_true(EffectRunner.is_registered_token(&"skill"))
	assert_true(EffectRunner.is_registered_token(&"quest"))
	assert_true(EffectRunner.is_registered_token(&"unlock"))
	assert_true(EffectRunner.is_registered_token(&"recruit"))
	assert_true(EffectRunner.is_registered_token(&"affection"))
	assert_true(EffectRunner.is_registered_token(&"faction"))
	assert_true(EffectRunner.is_registered_token(&"battle"))


func test_run_effects_execution() -> void:
	var host: MockRunnerHost = MockRunnerHost.new()
	var effects: Array[String] = ["fuel+=15", "item+=scrap:2", "flag=salvage_done"]
	var result: Array[Dictionary] = EffectRunner.run_effects(effects, host, false)
	assert_eq(result.size(), 3)
	assert_eq(host.applied_tokens.size(), 3)
	assert_near(host.vitals["fuel"], 35.0)


func test_event_floor_clamp() -> void:
	var host: MockRunnerHost = MockRunnerHost.new()
	# Hull is 8.0, clamp floor is 5.0 -> max loss allowed on non-risky is 3.0
	EffectRunner.run_effects(["hull-=10"], host, false)
	assert_near(host.vitals["hull"], 5.0, 0.001, "Hull should clamp at 5.0 on non-risky loss")


func test_risky_allows_lethal_loss() -> void:
	var host: MockRunnerHost = MockRunnerHost.new()
	host.vitals["hull"] = 8.0
	EffectRunner.run_effects(["hull-=10"], host, true)
	assert_near(host.vitals["hull"], -2.0, 0.001, "Risky choices allow loss beyond floor")


func test_future_phase_skipped() -> void:
	var host: MockRunnerHost = MockRunnerHost.new()
	var result: Array[Dictionary] = EffectRunner.run_effects(["recruit=kru_01", "battle=enemy_01"], host, false)
	assert_eq(result.size(), 0, "Future phase tokens should be skipped without throwing errors")
