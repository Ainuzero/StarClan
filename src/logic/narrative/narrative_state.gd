class_name NarrativeState
extends RefCounted
## Holds saveable state for the narrative engine (save key "narrative").

var tracker: BadLuckTracker = BadLuckTracker.new()
var completed_once: Array[StringName] = []
var cooldowns: Dictionary = {}
var daily_count: int = 0
var daily_day: int = 1


func to_selector_state() -> Dictionary:
	return {
		"completed_once": completed_once,
		"cooldowns": cooldowns,
		"daily_count": daily_count,
		"daily_day": daily_day,
	}


func sync_from_selector_state(d: Dictionary) -> void:
	completed_once.clear()
	for c: Variant in d.get("completed_once", []):
		completed_once.append(StringName(str(c)))
	cooldowns.clear()
	var in_cds: Dictionary = d.get("cooldowns", {}) as Dictionary
	for k: Variant in in_cds.keys():
		cooldowns[StringName(str(k))] = int(in_cds[k])
	daily_count = int(d.get("daily_count", 0))
	daily_day = int(d.get("daily_day", 1))


func to_dict() -> Dictionary:
	var comp_strs: Array[String] = []
	for c: StringName in completed_once:
		comp_strs.append(String(c))
	var cd_strs: Dictionary = {}
	for k: StringName in cooldowns.keys():
		cd_strs[String(k)] = int(cooldowns[k])
	return {
		"tracker": tracker.to_dict(),
		"completed_once": comp_strs,
		"cooldowns": cd_strs,
		"daily_count": daily_count,
		"daily_day": daily_day,
	}


func from_dict(d: Dictionary) -> void:
	if d.has("tracker"):
		tracker.from_dict(d["tracker"] as Dictionary)
	completed_once.clear()
	for c: Variant in d.get("completed_once", []):
		completed_once.append(StringName(str(c)))
	cooldowns.clear()
	var in_cds: Dictionary = d.get("cooldowns", {}) as Dictionary
	for k: Variant in in_cds.keys():
		cooldowns[StringName(str(k))] = int(in_cds[k])
	daily_count = int(d.get("daily_count", 0))
	daily_day = int(d.get("daily_day", 1))
