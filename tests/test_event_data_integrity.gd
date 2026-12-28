extends TestCase
## Integration tests verifying event graph integrity and content quotas.


func test_total_event_quota() -> void:
	var events: Array[EventDef] = NarrativeService.load_all_events()
	assert_true(events.size() >= 44, "Total events must be at least 44, found %d" % events.size())


func test_event_graph_integrity() -> void:
	var events: Array[EventDef] = NarrativeService.load_all_events()
	for ev: EventDef in events:
		assert_false(String(ev.id).is_empty(), "Event ID must not be empty")
		assert_true(ev.nodes.has(String(ev.start_node)), "Event %s missing start node %s" % [ev.id, ev.start_node])

		for nid: Variant in ev.nodes.keys():
			var node: Dictionary = ev.nodes[nid] as Dictionary
			var choices: Array = node.get("choices", []) as Array
			assert_true(choices.size() > 0, "Event %s node %s must have choices" % [ev.id, nid])

			var has_unconditional: bool = false
			for c_v: Variant in choices:
				var c: Dictionary = c_v as Dictionary
				var conds: Array = c.get("conditions", []) as Array
				if conds.is_empty():
					has_unconditional = true
				var nxt: String = str(c.get("next", "END"))
				if nxt != "END":
					assert_true(ev.nodes.has(nxt), "Event %s node %s choice next points to non-existent node %s" % [ev.id, nid, nxt])

			assert_true(has_unconditional, "Event %s node %s must have at least one unconditional choice" % [ev.id, nid])


func test_quests_integrity() -> void:
	var qlog: QuestLog = QuestLog.new()
	assert_true(qlog.quest_defs.size() >= 5, "Must have at least 5 quest defs, found %d" % qlog.quest_defs.size())

	var main_q: QuestDef = qlog.get_def(&"mercusuar_kejora")
	assert_true(main_q != null, "mercusuar_kejora must be registered")
	assert_eq(main_q.step_count(), 8, "Mercusuar Kejora must have exactly 8 steps")
