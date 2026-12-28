class_name NarrativeSession
extends RefCounted
## Manages an active branching narrative event session, tracking state and history.

var event_def: EventDef = null
var host: NarrativeHost = null
var rng: SeededRng = null

var current_node_id: StringName = &""
var finished: bool = false
var outcome: StringName = &"neutral"
var step_count: int = 0
var history_log: Array[Dictionary] = []

const MAX_STEPS: int = 200


func _init(ev: EventDef, h: NarrativeHost, r: SeededRng) -> void:
	event_def = ev
	host = h
	rng = r
	if event_def != null:
		_enter_node(event_def.start_node)


func current_node() -> Dictionary:
	if event_def == null or not event_def.nodes.has(String(current_node_id)):
		return {}
	return event_def.nodes[String(current_node_id)] as Dictionary


func visible_choices() -> Array[Dictionary]:
	var node: Dictionary = current_node()
	if node.is_empty():
		return []
	var raw_choices: Variant = node.get("choices", [])
	var list: Array[Dictionary] = []
	if not (raw_choices is Array):
		return list

	for idx: int in range((raw_choices as Array).size()):
		var c_dict: Dictionary = (raw_choices as Array)[idx] as Dictionary
		var conds: Array = c_dict.get("conditions", []) as Array
		var available: bool = ConditionEvaluator.evaluate(conds, host, rng)
		var entry: Dictionary = c_dict.duplicate(true)
		entry["choice_index"] = idx
		entry["available"] = available
		list.append(entry)
	return list


func choose(choice_index: int) -> Dictionary:
	if finished:
		return {"finished": true, "effects_applied": [], "next": "END", "outcome": outcome}

	step_count += 1
	if step_count > MAX_STEPS:
		finished = true
		return {"finished": true, "effects_applied": [], "next": "END", "outcome": outcome}

	var node: Dictionary = current_node()
	var raw_choices: Array = node.get("choices", []) as Array
	if choice_index < 0 or choice_index >= raw_choices.size():
		return {"finished": finished, "effects_applied": [], "next": String(current_node_id), "outcome": outcome}

	var choice: Dictionary = raw_choices[choice_index] as Dictionary
	var is_risky: bool = bool(node.get("risky", false))

	# Run choice effects
	var effects: Array = choice.get("effects", []) as Array
	var applied: Array[Dictionary] = EffectRunner.run_effects(effects, host, is_risky)

	# Determine next node (check risk first)
	var next_target: String = str(choice.get("next", "END"))
	var risk_dict: Variant = choice.get("risk", null)
	var risk_success: bool = true
	if risk_dict is Dictionary:
		var r_d: Dictionary = risk_dict as Dictionary
		var success_rate: float = float(r_d.get("success", 0.5))
		var roll: float = rng.randf() if rng != null else randf()
		if roll <= success_rate:
			risk_success = true
			next_target = str(r_d.get("on_success", next_target))
		else:
			risk_success = false
			next_target = str(r_d.get("on_fail", next_target))

	var record: Dictionary = {
		"node": String(current_node_id),
		"choice_index": choice_index,
		"risk_rolled": risk_dict is Dictionary,
		"risk_success": risk_success,
		"next": next_target,
		"effects_count": applied.size(),
	}
	history_log.append(record)

	if next_target == "END" or next_target.is_empty():
		finished = true
		_update_outcome(node)
		return {
			"finished": true,
			"effects_applied": applied,
			"next": "END",
			"outcome": outcome,
			"risk_success": risk_success,
		}

	_enter_node(StringName(next_target))
	return {
		"finished": finished,
		"effects_applied": applied,
		"next": next_target,
		"outcome": outcome,
		"risk_success": risk_success,
	}


func _enter_node(node_id: StringName) -> void:
	current_node_id = node_id
	var node: Dictionary = current_node()
	if node.is_empty():
		finished = true
		return

	_update_outcome(node)
	var enter_effects: Array = node.get("effects_on_enter", []) as Array
	var is_risky: bool = bool(node.get("risky", false))
	if not enter_effects.is_empty():
		EffectRunner.run_effects(enter_effects, host, is_risky)


func _update_outcome(node: Dictionary) -> void:
	var out_str: String = str(node.get("outcome", ""))
	if not out_str.is_empty():
		outcome = StringName(out_str)
	elif event_def != null and event_def.negative:
		outcome = &"negative"


func log() -> Array[Dictionary]:
	return history_log.duplicate(true)
