class_name ComfortHandler
extends RefCounted
## Handles sofa resting and looking out windows.


static func execute(target_id: StringName, _parent_node: Node) -> void:
	var stats: PlayerStats = GameState.get_system(&"player_stats") as PlayerStats
	if stats == null:
		return

	var t_str: String = String(target_id)
	if t_str.contains("jendela") or t_str.contains("pandang"):
		stats.change(&"stres", -2.0)
		stats.change(&"moral", 1.0)
		if TimeSystem != null:
			TimeSystem.advance_minutes(10)
		if EventBus != null:
			EventBus.toast_requested.emit("ui.examine.pandang_luar", [])
	else:
		stats.change(&"stres", -3.0)
		stats.change(&"moral", 1.0)
		if TimeSystem != null:
			TimeSystem.advance_minutes(30)
		if EventBus != null:
			EventBus.toast_requested.emit("ui.examine.duduk", [])
