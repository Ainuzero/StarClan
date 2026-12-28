class_name BadLuckTracker
extends RefCounted
## Tracks negative event streaks to scale down negative weights and force windfall events.

var negative_streak: int = 0
var total_recorded: int = 0
var positive_count: int = 0
var negative_count: int = 0

const HALF_STREAK_THRESHOLD: int = 3
const ZERO_STREAK_THRESHOLD: int = 5


func _init(streak: int = 0) -> void:
	negative_streak = streak


func record(is_negative: bool) -> void:
	total_recorded += 1
	if is_negative:
		negative_streak += 1
		negative_count += 1
	else:
		negative_streak = 0
		positive_count += 1


func weight_multiplier() -> float:
	if negative_streak >= ZERO_STREAK_THRESHOLD:
		return 0.0
	elif negative_streak >= HALF_STREAK_THRESHOLD:
		return 0.5
	return 1.0


func force_windfall() -> bool:
	return negative_streak >= ZERO_STREAK_THRESHOLD


func reset() -> void:
	negative_streak = 0


func to_dict() -> Dictionary:
	return {
		"negative_streak": negative_streak,
		"total_recorded": total_recorded,
		"positive_count": positive_count,
		"negative_count": negative_count,
	}


func from_dict(d: Dictionary) -> void:
	negative_streak = int(d.get("negative_streak", 0))
	total_recorded = int(d.get("total_recorded", 0))
	positive_count = int(d.get("positive_count", 0))
	negative_count = int(d.get("negative_count", 0))
