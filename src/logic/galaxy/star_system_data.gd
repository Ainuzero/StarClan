class_name StarSystemData
extends RefCounted
## Deterministic star system data model.

var id: StringName = &""
var name: String = ""
var star_class: String = "G"
var pos: Vector2 = Vector2.ZERO
var sector_id: StringName = &""
var planets: Array[PlanetData] = []
var has_station: bool = false
var station_name: String = ""
var anomaly: StringName = &""
var owner_faction: StringName = &""
var event_tags: Array[StringName] = []


func _init(
	p_id: StringName = &"",
	p_name: String = "",
	p_star_class: String = "G",
	p_pos: Vector2 = Vector2.ZERO,
	p_sector_id: StringName = &"",
	p_planets: Array[PlanetData] = [],
	p_has_station: bool = false,
	p_station_name: String = "",
	p_anomaly: StringName = &"",
	p_owner_faction: StringName = &"",
	p_event_tags: Array[StringName] = []
) -> void:
	id = p_id
	name = p_name
	star_class = p_star_class
	pos = p_pos
	sector_id = p_sector_id
	planets = p_planets.duplicate()
	has_station = p_has_station
	station_name = p_station_name
	anomaly = p_anomaly
	owner_faction = p_owner_faction
	event_tags = p_event_tags.duplicate()


func landable_planets_count() -> int:
	var count: int = 0
	for pl: PlanetData in planets:
		if pl.landable:
			count += 1
	return count


func to_dict() -> Dictionary:
	var pl_arr: Array[Dictionary] = []
	for pl: PlanetData in planets:
		pl_arr.append(pl.to_dict())
	var tags_arr: Array[String] = []
	for tg: StringName in event_tags:
		tags_arr.append(String(tg))
	return {
		"id": String(id),
		"name": name,
		"star_class": star_class,
		"pos": [pos.x, pos.y],
		"sector_id": String(sector_id),
		"planets": pl_arr,
		"has_station": has_station,
		"station_name": station_name,
		"anomaly": String(anomaly),
		"owner_faction": String(owner_faction),
		"event_tags": tags_arr
	}


static func from_dict(d: Dictionary) -> StarSystemData:
	var pl_arr: Array[PlanetData] = []
	var raw_pl: Array = d.get("planets", []) as Array
	for pl_dict: Variant in raw_pl:
		if pl_dict is Dictionary:
			pl_arr.append(PlanetData.from_dict(pl_dict as Dictionary))
	var pos_raw: Array = d.get("pos", [0, 0]) as Array
	var p: Vector2 = Vector2(float(pos_raw[0]), float(pos_raw[1])) if pos_raw.size() >= 2 else Vector2.ZERO
	var tags_raw: Array = d.get("event_tags", []) as Array
	var tags: Array[StringName] = []
	for tg: Variant in tags_raw:
		tags.append(StringName(str(tg)))

	var sys: StarSystemData = StarSystemData.new(
		StringName(str(d.get("id", ""))),
		str(d.get("name", "")),
		str(d.get("star_class", "G")),
		p,
		StringName(str(d.get("sector_id", ""))),
		pl_arr,
		bool(d.get("has_station", false)),
		str(d.get("station_name", "")),
		StringName(str(d.get("anomaly", ""))),
		StringName(str(d.get("owner_faction", ""))),
		tags
	)
	return sys
