extends TestCase
## End-to-end headless flow test for event selection, session execution, and quest board.


func test_full_event_execution_flow() -> void:
	# 1. Setup mock GameState environment
	var game_state: Node = Engine.get_main_loop().root.get_node_or_null("/root/GameState")
	if game_state != null and game_state.has_method("new_game"):
		game_state.call("new_game", 42)

	var edef: EventDef = NarrativeService.get_event(&"derelict_kejora_01")
	assert_true(edef != null, "derelict_kejora_01 must be loadable")

	var host: GameNarrativeHost = GameNarrativeHost.new()
	var session: NarrativeSession = NarrativeEngine.start(edef, host, SeededRng.new(42))

	assert_false(session.finished)
	assert_eq(session.current_node_id, &"n_start")

	# Choose option 0 (salvage scrap & fuel)
	var res1: Dictionary = session.choose(0)
	assert_false(res1.finished)
	assert_eq(res1.next, "n_success")

	# Choose option 1 to leave and set flag=kejora_derelict_salvaged.
	var res2: Dictionary = session.choose(1)
	assert_true(res2.finished)
	assert_eq(res2.next, "END")
	assert_true(host.has_flag(&"kejora_derelict_salvaged"), "Flag must be set after choosing leave")


func test_quest_board_tab_switching() -> void:
	var qp_res: PackedScene = load("res://scenes/ui/quest_panel.tscn") as PackedScene
	assert_true(qp_res != null, "quest_panel.tscn must be loadable")

	var panel: QuestPanel = qp_res.instantiate() as QuestPanel
	assert_true(panel != null)

	panel.open_panel()
	assert_true(panel.visible)

	panel.close_panel()
	assert_false(panel.visible)
	panel.queue_free()
