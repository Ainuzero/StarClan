class_name SectorData
extends RefCounted
## Sector group containing star systems.

var id: StringName = &""
var name: String = ""
var system_ids: Array[StringName] = []
var center: Vector2 = Vector2.ZERO
var faction_hint: StringName = &""


func _init(
	p_id: StringName = &"",
	p_name: String = "",
	p_system_ids: Array[StringName] = [],
	p_center: Vector2 = Vector2.ZERO,
	p_faction_hint: StringName = &""
) -> void:
	id = p_id
	name = p_name
	system_ids = p_system_ids.duplicate()
	center = p_center
	faction_hint = p_faction_hint


func to_dict() -> Dictionary:
	var ids: Array[String] = []
	for sid: StringName in system_ids:
		ids.append(String(sid))
	return {
		"id": String(id),
		"name": name,
		"system_ids": ids,
		"center": [center.x, center.y],
		"faction_hint": String(faction_hint)
	}


static func from_dict(d: Dictionary) -> SectorData:
	var ids: Array[StringName] = []
	for sid: Variant in (d.get("system_ids", []) as Array):
		ids.append(StringName(str(sid)))
	var c_raw: Array = d.get("center", [0, 0]) as Array
	var c: Vector2 = Vector2(float(c_raw[0]), float(c_raw[1])) if c_raw.size() >= 2 else Vector2.ZERO
	return SectorData.new(
		StringName(str(d.get("id", ""))),
		str(d.get("name", "")),
		ids,
		c,
		StringName(str(d.get("faction_hint", "")))
	)
