class_name QuestDef
extends RefCounted
## Definition and step sequence of a quest.

var id: StringName = &""
var title_key: String = ""
var desc_key: String = ""
var category: StringName = &"utama"
var steps: Array[Dictionary] = []
var rewards: Array[String] = []


static func from_dict(d: Dictionary) -> QuestDef:
	var q: QuestDef = QuestDef.new()
	q.id = StringName(str(d.get("id", "")))
	q.title_key = str(d.get("title_key", ""))
	q.desc_key = str(d.get("desc_key", ""))
	q.category = StringName(str(d.get("category", "utama")))

	var raw_steps: Variant = d.get("steps", [])
	if raw_steps is Array:
		for s_v: Variant in (raw_steps as Array):
			if s_v is Dictionary:
				q.steps.append((s_v as Dictionary).duplicate(true))

	var raw_rewards: Variant = d.get("rewards", [])
	if raw_rewards is Array:
		for r_v: Variant in (raw_rewards as Array):
			q.rewards.append(str(r_v))

	return q


func to_dict() -> Dictionary:
	return {
		"id": String(id),
		"title_key": title_key,
		"desc_key": desc_key,
		"category": String(category),
		"steps": steps.duplicate(true),
		"rewards": rewards.duplicate(),
	}


func get_step(step_idx: int) -> Dictionary:
	if step_idx >= 0 and step_idx < steps.size():
		return steps[step_idx]
	return {}


func step_count() -> int:
	return steps.size()
