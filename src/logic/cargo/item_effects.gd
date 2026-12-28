class_name ItemEffects
extends RefCounted
## Shared DSL interpreter for item "use" effects ("stat+=N" / "stat-=N"), refactored via EffectToken.

const SHIP_STAT_KEYS: Array[StringName] = [&"fuel", &"oxygen", &"hull"]
const PLAYER_STAT_KEYS: Array[StringName] = [&"stamina", &"kenyang", &"kebersihan", &"stres", &"moral"]


static func parse_token(token: String) -> Dictionary:
	var tok: EffectToken = EffectToken.parse(token)
	if not tok.valid or tok.kind != &"stat":
		return {"valid": false}

	var stat_sn: StringName = tok.target
	if not SHIP_STAT_KEYS.has(stat_sn) and not PLAYER_STAT_KEYS.has(stat_sn):
		return {"valid": false}

	var amt: float = float(tok.value)
	if amt < 0.0:
		return {"valid": false}

	return {
		"valid": true,
		"stat": stat_sn,
		"op": tok.op,
		"amount": amt,
	}


static func is_valid_token(token: String) -> bool:
	var parsed: Dictionary = parse_token(token)
	return bool(parsed.get("valid", false))


static func apply(
	effects: Array,
	vitals: ShipVitals,
	stats: PlayerStats,
	multiplier: float = 1.0
) -> Dictionary:
	var results: Dictionary = {}
	var safe_mult: float = clampf(multiplier, 0.1, 2.0)

	for raw_token: Variant in effects:
		var parsed: Dictionary = parse_token(str(raw_token))
		if not bool(parsed.get("valid", false)):
			continue
		var stat_sn: StringName = parsed["stat"] as StringName
		var op: String = str(parsed["op"])
		var base_amt: float = float(parsed["amount"]) * safe_mult
		var signed_delta: float = base_amt if op == "+=" else -base_amt
		var stat_key: String = String(stat_sn)

		if SHIP_STAT_KEYS.has(stat_sn) and vitals != null:
			var before: float = vitals.get_vital(stat_sn)
			var after: float = vitals.add(stat_sn, signed_delta)
			results[stat_key] = float(results.get(stat_key, 0.0)) + (after - before)
		elif PLAYER_STAT_KEYS.has(stat_sn) and stats != null:
			var before_p: float = stats.get_stat(stat_sn)
			var after_p: float = stats.change(stat_sn, signed_delta)
			results[stat_key] = float(results.get(stat_key, 0.0)) + (after_p - before_p)
	return results
