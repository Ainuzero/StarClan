class_name EventDef
extends RefCounted
## Data definition of a branching narrative event.

var id: StringName = &""
var tags: Array[StringName] = []
var weight: int = 10
var conditions: Array[String] = []
var once: bool = false
var cooldown_days: int = 0
var negative: bool = false
var title_key: String = ""
var start_node: StringName = &"n_start"
var nodes: Dictionary = {}


static func from_dict(d: Dictionary) -> EventDef:
	var ev: EventDef = EventDef.new()
	ev.id = StringName(str(d.get("id", "")))
	var raw_tags: Variant = d.get("tags", [])
	if raw_tags is Array:
		for t: Variant in (raw_tags as Array):
			ev.tags.append(StringName(str(t)))
	ev.weight = int(d.get("weight", 10))
	var raw_cond: Variant = d.get("conditions", [])
	if raw_cond is Array:
		for c: Variant in (raw_cond as Array):
			ev.conditions.append(str(c))
	ev.once = bool(d.get("once", false))
	ev.cooldown_days = int(d.get("cooldown_days", 0))
	ev.negative = bool(d.get("negative", false))
	ev.title_key = str(d.get("title_key", ""))
	ev.start_node = StringName(str(d.get("start", "n_start")))
	var raw_nodes: Variant = d.get("nodes", {})
	if raw_nodes is Dictionary:
		ev.nodes = (raw_nodes as Dictionary).duplicate(true)
	return ev


func to_dict() -> Dictionary:
	var tag_strs: Array[String] = []
	for t: StringName in tags:
		tag_strs.append(String(t))
	return {
		"id": String(id),
		"tags": tag_strs,
		"weight": weight,
		"conditions": conditions.duplicate(),
		"once": once,
		"cooldown_days": cooldown_days,
		"negative": negative,
		"title_key": title_key,
		"start": String(start_node),
		"nodes": nodes.duplicate(true),
	}
