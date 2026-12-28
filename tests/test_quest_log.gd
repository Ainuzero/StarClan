extends TestCase
## Unit tests for QuestLog and QuestDef lifecycle and serialization.

class MockQuestHost extends NarrativeHost:
	var flags: Dictionary = {}
	var rewarded_tokens: Array[EffectToken] = []

	func has_flag(fid: StringName) -> bool:
		return bool(flags.get(String(fid), false))

	func apply_effect(token: EffectToken, _risky: bool = false) -> void:
		rewarded_tokens.append(token)


func test_quest_lifecycle() -> void:
	var qlog: QuestLog = QuestLog.new()
	var qid: StringName = &"mercusuar_kejora"

	assert_eq(qlog.get_quest_state(qid), &"not_started")
	assert_true(qlog.start_quest(qid))
	assert_eq(qlog.get_quest_state(qid), &"active")
	assert_eq(qlog.get_step_index(qid), 0)

	var host: MockQuestHost = MockQuestHost.new()
	qlog.advance_quest(qid, host)
	assert_eq(qlog.get_step_index(qid), 1)


func test_auto_advance() -> void:
	var qlog: QuestLog = QuestLog.new()
	var qid: StringName = &"jejak_penyelamat"
	qlog.start_quest(qid)

	var host: MockQuestHost = MockQuestHost.new()
	host.flags["investigated_starclan"] = false
	var adv: Array[StringName] = qlog.check_auto_advance(host)
	assert_eq(adv.size(), 0)

	# When condition met
	host.flags["investigated_starclan"] = true
	adv = qlog.check_auto_advance(host)
	assert_true(adv.has(qid))
	assert_eq(qlog.get_quest_state(qid), &"done")
	assert_true(host.rewarded_tokens.size() > 0, "Rewards must be granted on completion")


func test_serialization() -> void:
	var q1: QuestLog = QuestLog.new()
	q1.start_quest(&"mercusuar_kejora")
	q1.advance_quest(&"mercusuar_kejora")
	q1.start_quest(&"panggilan_pertama")
	q1.complete_quest(&"panggilan_pertama")

	var d: Dictionary = q1.to_dict()
	var q2: QuestLog = QuestLog.new()
	q2.from_dict(d)

	assert_eq(q2.get_quest_state(&"mercusuar_kejora"), &"active")
	assert_eq(q2.get_step_index(&"mercusuar_kejora"), 1)
	assert_eq(q2.get_quest_state(&"panggilan_pertama"), &"done")
