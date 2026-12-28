class_name PlanetData
extends RefCounted
## Deterministic planet data model in a star system.

var id: StringName = &""
var name: String = ""
var biome: StringName = &"batuan"
var size: int = 1
var landable: bool = true
var gravity: float = 1.0
var temperature: float = 0.0
var radiation: float = 0.1
var resources: Dictionary = {}
var surface_seed: int = 0
var owner_faction: StringName = &""
var colony_id: StringName = &""


func _init(
	p_id: StringName = &"",
	p_name: String = "",
	p_biome: StringName = &"batuan",
	p_size: int = 1,
	p_landable: bool = true,
	p_gravity: float = 1.0,
	p_temperature: float = 0.0,
	p_radiation: float = 0.1,
	p_resources: Dictionary = {},
	p_surface_seed: int = 0,
	p_owner_faction: StringName = &"",
	p_colony_id: StringName = &""
) -> void:
	id = p_id
	name = p_name
	biome = p_biome
	size = p_size
	landable = p_landable if biome != &"gas_raksasa" else false
	gravity = p_gravity
	temperature = p_temperature
	radiation = p_radiation
	resources = p_resources.duplicate()
	surface_seed = p_surface_seed
	owner_faction = p_owner_faction
	colony_id = p_colony_id


func to_dict() -> Dictionary:
	return {
		"id": String(id),
		"name": name,
		"biome": String(biome),
		"size": size,
		"landable": landable,
		"gravity": gravity,
		"temperature": temperature,
		"radiation": radiation,
		"resources": resources.duplicate(),
		"surface_seed": surface_seed,
		"owner_faction": String(owner_faction),
		"colony_id": String(colony_id)
	}


static func from_dict(d: Dictionary) -> PlanetData:
	var pl: PlanetData = PlanetData.new(
		StringName(str(d.get("id", ""))),
		str(d.get("name", "")),
		StringName(str(d.get("biome", "batuan"))),
		int(d.get("size", 1)),
		bool(d.get("landable", true)),
		float(d.get("gravity", 1.0)),
		float(d.get("temperature", 0.0)),
		float(d.get("radiation", 0.1)),
		d.get("resources", {}) as Dictionary,
		int(d.get("surface_seed", 0)),
		StringName(str(d.get("owner_faction", ""))),
		StringName(str(d.get("colony_id", "")))
	)
	return pl
