class_name NameGenerator
extends RefCounted
## Deterministic name generator using syllable tables.

var _prefixes: Array[String] = []
var _mids: Array[String] = []
var _suffixes: Array[String] = []
var _used_names: Dictionary = {}


func _init(syllables_dict: Dictionary = {}) -> void:
	_prefixes.assign(syllables_dict.get("prefixes", ["Al", "Sol", "Ke", "Ta", "An", "Ze", "Va", "Si", "Me", "Lu"]))
	_mids.assign(syllables_dict.get("mids", ["jo", "ra", "ri", "ta", "ka", "lan", "ma", "ru", "na", "sa"]))
	_suffixes.assign(syllables_dict.get("suffixes", ["ra", "us", "is", "on", "ia", "ar", "os", "an", "ex", "or"]))


func generate_system_name(rng: SeededRng, fallback_id: String = "") -> String:
	for attempt: int in range(100):
		var pre: String = str(rng.pick(_prefixes))
		var suf: String = str(rng.pick(_suffixes))
		var cand: String = ""
		if rng.chance(0.65):
			var mid: String = str(rng.pick(_mids))
			cand = "%s%s%s" % [pre, mid, suf]
		else:
			cand = "%s%s" % [pre, suf]
		cand = cand.capitalize()
		if not _used_names.has(cand):
			_used_names[cand] = true
			return cand
	var fallback: String = "Star-" + fallback_id if not fallback_id.is_empty() else "Star-%d" % _used_names.size()
	_used_names[fallback] = true
	return fallback


func generate_planet_name(system_name: String, planet_index: int) -> String:
	var letter: String = String.chr(98 + planet_index) # 'b', 'c', 'd'...
	return "%s %s" % [system_name, letter]


func reset() -> void:
	_used_names.clear()
