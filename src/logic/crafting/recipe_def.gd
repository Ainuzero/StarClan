class_name RecipeDef
extends RefCounted
## Data-driven crafting recipe definition parsed from data/recipes.json.

const VALID_STATIONS: Array[StringName] = [
	&"bangku_mesin", &"kompor", &"fabricator_base", &"bangku_upgrade"
]

var id: StringName = &""
var name_key: String = ""
var station: StringName = &"bangku_mesin"
var category: StringName = &"material"
var inputs: Array[Dictionary] = []
var outputs: Array[Dictionary] = []
var minutes: int = 10
var skill_name: StringName = &"engineering"
var skill_level: int = 1
var unlock_flag: StringName = &""


static func from_dict(d: Dictionary) -> RecipeDef:
	var r: RecipeDef = RecipeDef.new()
	r.id = StringName(str(d.get("id", "")))
	r.name_key = str(d.get("name_key", ""))
	r.station = StringName(str(d.get("station", "bangku_mesin")))
	r.category = StringName(str(d.get("category", "material")))
	r.minutes = maxi(1, int(d.get("minutes", 10)))
	r.unlock_flag = StringName(str(d.get("unlock_flag", "")))

	var skill_d: Dictionary = d.get("skill", {}) as Dictionary
	r.skill_name = StringName(str(skill_d.get("name", "engineering")))
	r.skill_level = maxi(1, int(skill_d.get("level", 1)))

	r.inputs = _parse_io(d.get("inputs", []))
	r.outputs = _parse_io(d.get("outputs", []))
	return r


static func _parse_io(raw: Variant) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if raw is Array:
		for entry_v: Variant in (raw as Array):
			if entry_v is Dictionary:
				var e: Dictionary = entry_v as Dictionary
				var item_sn: StringName = StringName(str(e.get("item", "")))
				var qty_val: int = maxi(1, int(e.get("qty", 1)))
				if not item_sn.is_empty():
					out.append({"item": item_sn, "qty": qty_val})
	return out


static func load_catalog(source: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	if source.has("rows") and source["rows"] is Array:
		for row_v: Variant in (source["rows"] as Array):
			if row_v is Dictionary:
				var r: RecipeDef = RecipeDef.from_dict(row_v as Dictionary)
				if not r.id.is_empty():
					out[r.id] = r
		return out

	for k_v: Variant in source.keys():
		var val_v: Variant = source[k_v]
		if val_v is RecipeDef:
			var existing: RecipeDef = val_v as RecipeDef
			out[existing.id] = existing
		elif val_v is Dictionary:
			var r: RecipeDef = RecipeDef.from_dict(val_v as Dictionary)
			if r.id.is_empty():
				r.id = StringName(str(k_v))
			out[r.id] = r
	return out
