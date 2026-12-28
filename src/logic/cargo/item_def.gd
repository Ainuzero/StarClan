class_name ItemDef
extends RefCounted
## Data-driven item definition model parsed from data/items.json.

const VALID_CATEGORIES: Array[StringName] = [
	&"resource", &"material", &"module", &"food", &"meal",
	&"trade_good", &"tool", &"fuel", &"oxygen", &"repair",
	&"gift", &"key", &"consumable"
]

var id: StringName = &""
var name_key: String = ""
var desc_key: String = ""
var category: StringName = &"resource"
var size: Vector2i = Vector2i(1, 1)
var stack_max: int = 1
var base_price: int = 0
var rarity: int = 1
var tags: Array[StringName] = []
var icon: String = ""
var use: Array[String] = []
var gift_tags: Dictionary = {"loved": [], "liked": [], "disliked": []}


static func from_dict(d: Dictionary) -> ItemDef:
	var def: ItemDef = ItemDef.new()
	def.id = StringName(str(d.get("id", "")))
	def.name_key = str(d.get("name_key", ""))
	def.desc_key = str(d.get("desc_key", ""))
	def.category = StringName(str(d.get("category", "resource")))

	var size_v: Variant = d.get("size", [1, 1])
	if size_v is Array and (size_v as Array).size() >= 2:
		var arr: Array = size_v as Array
		def.size = Vector2i(maxi(1, int(arr[0])), maxi(1, int(arr[1])))
	elif size_v is Vector2i:
		var sv: Vector2i = size_v as Vector2i
		def.size = Vector2i(maxi(1, sv.x), maxi(1, sv.y))

	def.stack_max = maxi(1, int(d.get("stack_max", 1)))
	def.base_price = maxi(0, int(d.get("base_price", 0)))
	def.rarity = clampi(int(d.get("rarity", 1)), 1, 5)
	def.icon = str(d.get("icon", ""))

	var raw_tags: Variant = d.get("tags", [])
	if raw_tags is Array:
		for t_v: Variant in (raw_tags as Array):
			var sn: StringName = StringName(str(t_v))
			if not sn.is_empty():
				def.tags.append(sn)

	var raw_use: Variant = d.get("use", [])
	if raw_use is Array:
		for u_v: Variant in (raw_use as Array):
			var u_str: String = str(u_v)
			if not u_str.is_empty():
				def.use.append(u_str)

	var raw_gift: Variant = d.get("gift_tags", {})
	if raw_gift is Dictionary:
		var gd: Dictionary = raw_gift as Dictionary
		def.gift_tags = {
			"loved": _to_str_array(gd.get("loved", [])),
			"liked": _to_str_array(gd.get("liked", [])),
			"disliked": _to_str_array(gd.get("disliked", [])),
		}
	return def


static func _to_str_array(v: Variant) -> Array[String]:
	var out: Array[String] = []
	if v is Array:
		for e: Variant in (v as Array):
			out.append(str(e))
	return out


static func load_catalog(source: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	if source.has("rows") and source["rows"] is Array:
		for row_v: Variant in (source["rows"] as Array):
			if row_v is Dictionary:
				var def: ItemDef = ItemDef.from_dict(row_v as Dictionary)
				if not def.id.is_empty():
					out[def.id] = def
		return out

	for k_v: Variant in source.keys():
		var val_v: Variant = source[k_v]
		if val_v is ItemDef:
			var existing: ItemDef = val_v as ItemDef
			out[existing.id] = existing
		elif val_v is Dictionary:
			var def: ItemDef = ItemDef.from_dict(val_v as Dictionary)
			if def.id.is_empty():
				def.id = StringName(str(k_v))
			out[def.id] = def
	return out


func size_for_rotation(rotated: bool) -> Vector2i:
	if rotated:
		return Vector2i(size.y, size.x)
	return size


func is_rotatable() -> bool:
	return size.x != size.y


func has_tag(tag: StringName) -> bool:
	return tags.has(tag)


func to_dict() -> Dictionary:
	var str_tags: Array[String] = []
	for tg: StringName in tags:
		str_tags.append(String(tg))
	return {
		"id": String(id),
		"name_key": name_key,
		"desc_key": desc_key,
		"category": String(category),
		"size": [size.x, size.y],
		"stack_max": stack_max,
		"base_price": base_price,
		"rarity": rarity,
		"tags": str_tags,
		"icon": icon,
		"use": use.duplicate(),
		"gift_tags": gift_tags.duplicate(true),
	}
