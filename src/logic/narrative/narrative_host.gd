class_name NarrativeHost
extends RefCounted
## Interface / base class for narrative state queries and mutations.


func get_stat(stat_name: StringName) -> float:
	return 0.0


func get_item_count(item_id: StringName) -> int:
	return 0


func has_flag(flag_id: StringName) -> bool:
	return false


func get_counter(counter_id: StringName) -> int:
	return 0


func get_day() -> int:
	return 1


func get_hour() -> int:
	return 6


func get_period() -> String:
	return "pagi"


func get_credits() -> int:
	return 0


func has_crew(crew_id: StringName) -> bool:
	return false


func get_crew_count() -> int:
	return 0


func get_affection(crew_id: StringName) -> int:
	return 0


func get_faction_rel(faction_id: StringName) -> int:
	return 0


func get_loc_info() -> Dictionary:
	return {
		"system": &"",
		"anomaly": &"",
		"station": false,
		"faction": &"",
	}


func get_quest_state(quest_id: StringName) -> String:
	return "not_started"


func get_skill_level(skill_name: StringName) -> int:
	return 1


func get_upgrade_level(upgrade_id: StringName) -> int:
	return 0


func apply_effect(token: EffectToken, is_risky: bool = false) -> void:
	pass
