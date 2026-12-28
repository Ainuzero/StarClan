class_name QuestLog
extends RefCounted
## Pure RefCounted quest tracker managing active steps, completion, auto-advance, and rewards.

var active_quests: Dictionary = {} # quest_id -> step_index (int)
var completed_quests: Array[StringName] = []
var quest_defs: Dictionary = {} # quest_id -> QuestDef


func _init() -> void:
	load_defs_from_json()


func load_defs_from_json(path: String = "res://data/quests.json") -> void:
	if not FileAccess.file_exists(path):
		return
	var fa: FileAccess = FileAccess.open(path, FileAccess.READ)
	if fa == null:
		return
	var txt: String = fa.get_as_text()
	fa.close()
	var parsed: Variant = JSON.parse_string(txt)
	if not (parsed is Dictionary):
		return
	var rows: Variant = (parsed as Dictionary).get("rows", [])
	if rows is Array:
		for row: Variant in (rows as Array):
			if row is Dictionary:
				var qdef: QuestDef = QuestDef.from_dict(row as Dictionary)
				quest_defs[qdef.id] = qdef


func register_def(qdef: QuestDef) -> void:
	if qdef != null:
		quest_defs[qdef.id] = qdef


func get_def(quest_id: StringName) -> QuestDef:
	return quest_defs.get(quest_id, null) as QuestDef


func get_quest_state(quest_id: StringName) -> StringName:
	if completed_quests.has(quest_id):
		return &"done"
	if active_quests.has(quest_id):
		return &"active"
	return &"not_started"


func get_step_index(quest_id: StringName) -> int:
	return int(active_quests.get(quest_id, 0))


func start_quest(quest_id: StringName) -> bool:
	if completed_quests.has(quest_id) or active_quests.has(quest_id):
		return false
	active_quests[quest_id] = 0
	_emit_quest_updated(quest_id, &"active")
	return true


func advance_quest(quest_id: StringName, host: NarrativeHost = null) -> bool:
	if not active_quests.has(quest_id):
		return false
	var cur_step: int = int(active_quests[quest_id])
	var qdef: QuestDef = get_def(quest_id)
	var max_steps: int = qdef.step_count() if qdef != null else 1
	var next_step: int = cur_step + 1

	if next_step >= max_steps:
		return complete_quest(quest_id, host)

	active_quests[quest_id] = next_step
	_emit_quest_updated(quest_id, &"active")
	return true


func complete_quest(quest_id: StringName, host: NarrativeHost = null) -> bool:
	if completed_quests.has(quest_id):
		return false
	active_quests.erase(quest_id)
	completed_quests.append(quest_id)

	var qdef: QuestDef = get_def(quest_id)
	if qdef != null and host != null and not qdef.rewards.is_empty():
		EffectRunner.run_effects(qdef.rewards, host, false)

	_emit_quest_updated(quest_id, &"done")
	return true


func check_auto_advance(host: NarrativeHost, rng: SeededRng = null) -> Array[StringName]:
	var advanced: Array[StringName] = []
	if host == null:
		return advanced

	# Copy keys to avoid mutation during iteration
	var q_ids: Array = active_quests.keys()
	for q_key: Variant in q_ids:
		var q_id: StringName = q_key as StringName
		var step_idx: int = int(active_quests.get(q_id, 0))
		var qdef: QuestDef = get_def(q_id)
		if qdef == null:
			continue

		var step: Dictionary = qdef.get_step(step_idx)
		if step.is_empty():
			continue

		var conds: Array = step.get("complete_when", []) as Array
		if not conds.is_empty() and ConditionEvaluator.evaluate(conds, host, rng):
			advance_quest(q_id, host)
			advanced.append(q_id)

	return advanced


func _emit_quest_updated(quest_id: StringName, state: StringName) -> void:
	var eb: Node = Engine.get_main_loop().root.get_node_or_null("/root/EventBus") if Engine.get_main_loop() != null else null
	if eb != null and eb.has_signal("quest_updated"):
		eb.call("emit_signal", "quest_updated", quest_id, state)


func to_dict() -> Dictionary:
	var active_out: Dictionary = {}
	for k: StringName in active_quests.keys():
		active_out[String(k)] = int(active_quests[k])
	var comp_out: Array[String] = []
	for c: StringName in completed_quests:
		comp_out.append(String(c))
	return {
		"active_quests": active_out,
		"completed_quests": comp_out,
	}


func from_dict(d: Dictionary) -> void:
	active_quests.clear()
	var in_active: Dictionary = d.get("active_quests", {}) as Dictionary
	for k: Variant in in_active.keys():
		active_quests[StringName(str(k))] = int(in_active[k])

	completed_quests.clear()
	var in_comp: Array = d.get("completed_quests", []) as Array
	for c: Variant in in_comp:
		completed_quests.append(StringName(str(c)))
