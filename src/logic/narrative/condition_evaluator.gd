class_name ConditionEvaluator
extends RefCounted
## Evaluates DSL condition strings against a NarrativeHost.

const STAT_NAMES: Array[StringName] = [
	&"fuel", &"oxygen", &"hull",
	&"stamina", &"kenyang", &"kebersihan", &"stres", &"moral"
]


static func evaluate(conditions: Array, host: NarrativeHost, rng: SeededRng = null) -> bool:
	if conditions.is_empty():
		return true
	for cond_v: Variant in conditions:
		var cond_str: String = str(cond_v).strip_edges()
		if cond_str.is_empty():
			continue
		if not evaluate_clause(cond_str, host, rng):
			return false
	return true


static func evaluate_clause(clause: String, host: NarrativeHost, rng: SeededRng = null) -> bool:
	var cleaned: String = clause.strip_edges()
	if cleaned.is_empty():
		return true

	# OR splitting
	if cleaned.contains("|"):
		var or_parts: PackedStringArray = cleaned.split("|", false)
		for part: String in or_parts:
			if evaluate_clause(part.strip_edges(), host, rng):
				return true
		return false

	# Negation
	var negated: bool = false
	if cleaned.begins_with("!"):
		negated = true
		cleaned = cleaned.substr(1).strip_edges()

	var result: bool = _eval_atomic(cleaned, host, rng)
	return not result if negated else result


static func _eval_atomic(expr: String, host: NarrativeHost, rng: SeededRng = null) -> bool:
	if host == null:
		return false

	# Special cases without operators first
	if expr.begins_with("quest:"):
		var q_parts: PackedStringArray = expr.split(":", false)
		if q_parts.size() == 3:
			var q_id: StringName = StringName(q_parts[1].strip_edges())
			var req_st: String = q_parts[2].strip_edges()
			return host.get_quest_state(q_id) == req_st

	if expr.begins_with("flag:"):
		var f_sub: String = expr.substr(5).strip_edges()
		if not (f_sub.contains(">=") or f_sub.contains("<=") or f_sub.contains("==") or f_sub.contains("!=") or f_sub.contains(">") or f_sub.contains("<")):
			return host.has_flag(StringName(f_sub))

	if expr == "loc:station":
		return bool(host.get_loc_info().get("station", false))

	if expr == "loc:anomaly":
		var anom: Variant = host.get_loc_info().get("anomaly", &"")
		return not String(anom).is_empty()

	if expr.begins_with("crew:has:"):
		var c_id: StringName = StringName(expr.substr(9).strip_edges())
		return host.has_crew(c_id)

	# Find operator
	var op: String = ""
	var lhs: String = ""
	var rhs: String = ""

	for candidate: String in [">=", "<=", "!=", "==", ">", "<", "="]:
		if expr.contains(candidate):
			op = candidate
			var parts: PackedStringArray = expr.split(candidate, false, 1)
			if parts.size() == 2:
				lhs = parts[0].strip_edges()
				rhs = parts[1].strip_edges()
				break

	if op.is_empty():
		# Fallback item:<id> check
		if expr.begins_with("item:"):
			var i_id: StringName = StringName(expr.substr(5).strip_edges())
			return host.get_item_count(i_id) >= 1
		return false

	# Match domain / key
	if lhs == "rand":
		var roll: float = rng.randf() if rng != null else randf()
		return _compare_nums(roll, float(rhs), op)

	if lhs == "day":
		return _compare_nums(float(host.get_day()), float(rhs), op)

	if lhs == "hour":
		return _compare_nums(float(host.get_hour()), float(rhs), op)

	if lhs == "period":
		if op == "==" or op == "=":
			return host.get_period() == rhs
		if op == "!=":
			return host.get_period() != rhs
		return false

	if lhs == "credits":
		return _compare_nums(float(host.get_credits()), float(rhs), op)

	var lhs_sn: StringName = StringName(lhs)
	if STAT_NAMES.has(lhs_sn):
		return _compare_nums(host.get_stat(lhs_sn), float(rhs), op)

	if lhs.begins_with("item:"):
		var itm_id: StringName = StringName(lhs.substr(5).strip_edges())
		return _compare_nums(float(host.get_item_count(itm_id)), float(rhs), op)

	if lhs.begins_with("counter:"):
		var c_id: StringName = StringName(lhs.substr(8).strip_edges())
		return _compare_nums(float(host.get_counter(c_id)), float(rhs), op)

	if lhs == "crew:count":
		return _compare_nums(float(host.get_crew_count()), float(rhs), op)

	if lhs.begins_with("affection:"):
		var cr_id: StringName = StringName(lhs.substr(10).strip_edges())
		return _compare_nums(float(host.get_affection(cr_id)), float(rhs), op)

	if lhs.begins_with("faction:"):
		var fc_id: StringName = StringName(lhs.substr(8).strip_edges())
		return _compare_nums(float(host.get_faction_rel(fc_id)), float(rhs), op)

	if lhs == "loc:system":
		var cur_sys: Variant = host.get_loc_info().get("system", &"")
		if op == "==" or op == "=":
			return String(cur_sys) == rhs
		if op == "!=":
			return String(cur_sys) != rhs

	if lhs == "loc:anomaly":
		var anom_v: Variant = host.get_loc_info().get("anomaly", &"")
		if op == "==" or op == "=":
			return String(anom_v) == rhs
		if op == "!=":
			return String(anom_v) != rhs

	if lhs == "loc:faction":
		var fac_v: Variant = host.get_loc_info().get("faction", &"")
		if op == "==" or op == "=":
			return String(fac_v) == rhs
		if op == "!=":
			return String(fac_v) != rhs

	if lhs.begins_with("skill:"):
		var sk_name: StringName = StringName(lhs.substr(6).strip_edges())
		return _compare_nums(float(host.get_skill_level(sk_name)), float(rhs), op)

	if lhs.begins_with("upgrade:"):
		var up_id: StringName = StringName(lhs.substr(8).strip_edges())
		return _compare_nums(float(host.get_upgrade_level(up_id)), float(rhs), op)

	return false


static func _compare_nums(a: float, b: float, op: String) -> bool:
	match op:
		">=":
			return a >= b
		"<=":
			return a <= b
		">":
			return a > b
		"<":
			return a < b
		"==", "=":
			return is_equal_approx(a, b)
		"!=":
			return not is_equal_approx(a, b)
	return false
