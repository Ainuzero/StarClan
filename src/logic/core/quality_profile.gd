class_name QualityProfile
extends RefCounted
# Profil kualitas grafis (rendah/sedang/tinggi). Sumber utama: data/balance.json bagian "quality"
# via DataDB; nilai bawaan dipakai bila DataDB belum memuat balance.

const DEFAULT_PROFILES: Dictionary = {
	&"rendah": {
		"postfx": 0,
		"max_lights": 2,
		"particles": 0.0,
		"normal_maps": false,
		"max_fps": 30,
		"parallax_layers": 1,
	},
	&"sedang": {
		"postfx": 1,
		"max_lights": 4,
		"particles": 0.5,
		"normal_maps": false,
		"max_fps": 60,
		"parallax_layers": 2,
	},
	&"tinggi": {
		"postfx": 2,
		"max_lights": 8,
		"particles": 1.0,
		"normal_maps": true,
		"max_fps": 60,
		"parallax_layers": 3,
	},
}


static func tiers() -> Array[StringName]:
	return [&"rendah", &"sedang", &"tinggi"]


static func for_tier(tier: StringName) -> Dictionary:
	var key: StringName = tier if DEFAULT_PROFILES.has(tier) else &"sedang"
	var from_db: Variant = DataDB.balance(&"quality", {})
	if from_db is Dictionary:
		var qmap: Dictionary = from_db as Dictionary
		var skey: String = str(key)
		if qmap.has(skey) and qmap[skey] is Dictionary:
			return (qmap[skey] as Dictionary).duplicate(true)
	return (DEFAULT_PROFILES[key] as Dictionary).duplicate(true)
