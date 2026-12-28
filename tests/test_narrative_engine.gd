extends TestCase
## Unit tests for NarrativeEngine and NarrativeSession deterministic branching.


func _create_sample_event() -> EventDef:
	var d: Dictionary = {
		"id": "test_event",
		"tags": ["test"],
		"weight": 10,
		"conditions": [],
		"once": false,
		"cooldown_days": 0,
		"negative": false,
		"title_key": "event.test.title",
		"start": "n_start",
		"nodes": {
			"n_start": {
				"text_key": "event.test.start",
				"choices": [
					{
						"text_key": "c_risk",
						"conditions": [],
						"effects": [],
						"risk": {"success": 0.5, "on_success": "n_win", "on_fail": "n_lose"},
						"next": "n_win"
					},
					{
						"text_key": "c_safe",
						"conditions": [],
						"effects": ["moral+=5"],
						"next": "END"
					}
				],
				"effects_on_enter": [],
				"risky": false,
				"outcome": "neutral"
			},
			"n_win": {
				"text_key": "event.test.win",
				"choices": [
					{"text_key": "c_leave", "conditions": [], "effects": ["credits+=100"], "next": "END"}
				],
				"effects_on_enter": [],
				"risky": false,
				"outcome": "positive"
			},
			"n_lose": {
				"text_key": "event.test.lose",
				"choices": [
					{"text_key": "c_leave", "conditions": [], "effects": ["stres+=10"], "next": "END"}
				],
				"effects_on_enter": [],
				"risky": true,
				"outcome": "negative"
			}
		}
	}
	return EventDef.from_dict(d)


func test_session_lifecycle() -> void:
	var ev: EventDef = _create_sample_event()
	var host: NarrativeHost = NarrativeHost.new()
	var rng: SeededRng = SeededRng.new(12345)

	var session: NarrativeSession = NarrativeEngine.start(ev, host, rng)
	assert_false(session.finished)
	assert_eq(session.current_node_id, &"n_start")

	var choices: Array[Dictionary] = session.visible_choices()
	assert_eq(choices.size(), 2)

	# Safe choice goes straight to END
	var res: Dictionary = session.choose(1)
	assert_true(res.finished)
	assert_true(session.finished)
	assert_eq(session.log().size(), 1)


func test_deterministic_risk_roll() -> void:
	var ev: EventDef = _create_sample_event()

	# Run 1 with seed 999
	var s1: NarrativeSession = NarrativeEngine.start(ev, NarrativeHost.new(), SeededRng.new(999))
	var res1: Dictionary = s1.choose(0)

	# Run 2 with same seed 999
	var s2: NarrativeSession = NarrativeEngine.start(ev, NarrativeHost.new(), SeededRng.new(999))
	var res2: Dictionary = s2.choose(0)

	assert_eq(res1.next, res2.next, "Deterministic sessions with same seed must yield same outcome")
	assert_eq(res1.risk_success, res2.risk_success)
