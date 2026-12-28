extends TestCase
## Verifies interaction coverage against data/interactables.json and InteractionRouter.


func test_interaction_coverage() -> void:
	var raw: Dictionary = load_json_dict("res://data/interactables.json")
	var list: Array = raw.get("interactables", []) as Array
	assert_true(list.size() > 0, "Interactables list loaded")

	for item: Variant in list:
		if not item is Dictionary:
			continue
		var d: Dictionary = item as Dictionary
		var aid: StringName = StringName(d.get("action", ""))
		var examine_only: bool = bool(d.get("examine_only", false))
		if aid.is_empty():
			continue

		if examine_only:
			continue

		var has_handler: bool = InteractionRouter.has_handler(aid)
		var has_pending: bool = InteractionRouter.PENDING_ACTIONS.has(aid)
		assert_true(has_handler or has_pending, "Action '%s' must have handler or be pending" % String(aid))
