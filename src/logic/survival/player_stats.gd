class_name PlayerStats
extends RefCounted
## Pure Ryu needs and XP skill tracker (save key "player_stats").

const STAT_KEYS: Array[StringName] = [&"stamina", &"kenyang", &"kebersihan", &"stres", &"moral"]
const SKILL_KEYS: Array[StringName] = [&"cooking", &"engineering", &"piloting", &"diplomacy", &"combat"]

var stats: Dictionary = {
	&"stamina": 100.0,
	&"kenyang": 70.0,
	&"kebersihan": 80.0,
	&"stres": 10.0,
	&"moral": 60.0,
}

var skill_xp: Dictionary = {
	&"cooking": 0,
	&"engineering": 0,
	&"piloting": 0,
	&"diplomacy": 0,
	&"combat": 0,
}

var skill_levels: Dictionary = {
	&"cooking": 1,
	&"engineering": 1,
	&"piloting": 1,
	&"diplomacy": 1,
	&"combat": 1,
}


func get_stat(key: StringName) -> float:
	return float(stats.get(key, 0.0))


func change(key: StringName, delta: float) -> float:
	var prev: float = float(stats.get(key, 0.0))
	var next_val: float = clampf(prev + delta, 0.0, 100.0)
	stats[key] = next_val
	return next_val


func spend_stamina(amount: float) -> bool:
	var cur: float = get_stat(&"stamina")
	if cur < amount:
		return false
	change(&"stamina", -amount)
	return true


func skill_level(skill_name: StringName) -> int:
	return int(skill_levels.get(skill_name, 1))


func get_skill_xp(skill_name: StringName) -> int:
	return int(skill_xp.get(skill_name, 0))


func add_skill_xp(skill_name: StringName, xp: int, xp_base: int = 100, max_level: int = 10) -> int:
	if xp <= 0:
		return skill_level(skill_name)
	var cur_xp: int = int(skill_xp.get(skill_name, 0)) + xp
	var cur_lv: int = int(skill_levels.get(skill_name, 1))
	while cur_lv < max_level:
		var threshold: int = cur_lv * xp_base
		if cur_xp < threshold:
			break
		cur_xp -= threshold
		cur_lv += 1
	skill_xp[skill_name] = cur_xp
	skill_levels[skill_name] = cur_lv
	return cur_lv


func set_skill_level(skill_name: StringName, level: int) -> void:
	skill_levels[skill_name] = clampi(level, 1, 10)


func to_dict() -> Dictionary:
	var out_stats: Dictionary = {}
	for k: StringName in STAT_KEYS:
		out_stats[String(k)] = float(stats.get(k, 0.0))
	var out_xp: Dictionary = {}
	var out_lv: Dictionary = {}
	for s: StringName in SKILL_KEYS:
		out_xp[String(s)] = int(skill_xp.get(s, 0))
		out_lv[String(s)] = int(skill_levels.get(s, 1))
	return {
		"stats": out_stats,
		"skill_xp": out_xp,
		"skill_levels": out_lv,
	}


func from_dict(d: Dictionary) -> void:
	var in_stats: Dictionary = d.get("stats", {}) as Dictionary
	for k: StringName in STAT_KEYS:
		if in_stats.has(String(k)):
			stats[k] = clampf(float(in_stats[String(k)]), 0.0, 100.0)
	var in_xp: Dictionary = d.get("skill_xp", {}) as Dictionary
	var in_lv: Dictionary = d.get("skill_levels", {}) as Dictionary
	for s: StringName in SKILL_KEYS:
		if in_xp.has(String(s)):
			skill_xp[s] = maxi(0, int(in_xp[String(s)]))
		if in_lv.has(String(s)):
			skill_levels[s] = clampi(int(in_lv[String(s)]), 1, 10)
