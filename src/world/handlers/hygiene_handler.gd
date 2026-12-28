class_name HygieneHandler
extends RefCounted
## Handles bathroom shower and sink interactions (hygiene and stress relief).


static func execute(target_id: StringName, _parent_node: Node) -> void:
	var stats: PlayerStats = GameState.get_system(&"player_stats") as PlayerStats
	if stats == null:
		return

	if String(target_id).contains("shower") or String(target_id).contains("mandi"):
		stats.change(&"kebersihan", 100.0 - stats.get_stat(&"kebersihan"))
		stats.change(&"stres", -10.0)
		stats.change(&"moral", 3.0)
		if TimeSystem != null:
			TimeSystem.advance_minutes(15)
		if EventBus != null:
			EventBus.toast_requested.emit("ui.event.shower_done", [])
	else:
		stats.change(&"kebersihan", 10.0)
		stats.change(&"stamina", 2.0)
		if TimeSystem != null:
			TimeSystem.advance_minutes(3)
		if EventBus != null:
			EventBus.toast_requested.emit("ui.event.wash_done", [])
