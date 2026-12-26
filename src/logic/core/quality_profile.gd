class_name QualityProfile
extends RefCounted
# Profil kualitas grafis (rendah/sedang/tinggi). Sumber utama: data/balance.json bagian "quality"
# via DataDB; nilai bawaan dipakai bila DataDB belum memuat balance.


static func tiers() -> Array[StringName]:
	return [&"rendah", &"sedang", &"tinggi"]


static func for_tier(tier: StringName) -> Dictionary:
	var key: StringName = tier if tiers().has(tier) else &"sedang"
	var from_db: Variant = DataDB.balance(&"quality", {})
	if from_db is Dictionary:
		var qmap: Dictionary = from_db as Dictionary
		var skey: String = str(key)
		if qmap.has(skey) and qmap[skey] is Dictionary:
			return (qmap[skey] as Dictionary).duplicate(true)
	# Fallback minimal bila DataDB belum memuat balance
	push_warning("QualityProfile: kualitas '%s' tak ada di DataDB, pakai fallback" % str(key))
	var fallback: Dictionary = {
		"postfx": 1,
		"max_lights": 4,
		"particles": 0.5,
		"normal_maps": false,
		"max_fps": 60,
		"parallax_layers": 2,
	}
	return fallback.duplicate(true)
