class_name EntertainmentHandler
extends RefCounted
## Handles entertainment console and journal access.


static func execute(target_id: StringName, parent_node: Node) -> void:
	var t_str: String = String(target_id)
	if t_str.contains("jurnal") or t_str.contains("jurnal_ryu"):
		var j_res: PackedScene = load("res://scenes/ui/journal_panel.tscn") as PackedScene
		if j_res == null:
			return
		var panel: JournalPanel = j_res.instantiate() as JournalPanel
		parent_node.add_child(panel)
		panel.open_panel()
		panel.panel_closed.connect(func() -> void: panel.queue_free())
		return

	var stats: PlayerStats = GameState.get_system(&"player_stats") as PlayerStats
	var lore_log: LoreLog = GameState.get_system(&"lore_log") as LoreLog
	if stats != null:
		stats.change(&"moral", 6.0)
		stats.change(&"stres", -8.0)
	if TimeSystem != null:
		TimeSystem.advance_minutes(60)

	if lore_log != null:
		var all_frags: Array[StringName] = [
			&"lore_game_1", &"lore_game_2", &"lore_game_3", &"lore_game_4",
			&"lore_game_5", &"lore_game_6", &"lore_game_7", &"lore_game_8"
		]
		var unlocked_id: StringName = lore_log.unlock_next(all_frags)
		if not unlocked_id.is_empty() and EventBus != null:
			EventBus.toast_requested.emit("ui.event.lore_unlocked", [String(unlocked_id)])
		elif EventBus != null:
			EventBus.toast_requested.emit("ui.event.entertainment_done", [])
