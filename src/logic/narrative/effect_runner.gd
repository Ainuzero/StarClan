class_name EffectRunner
extends RefCounted
## Executes sequences of DSL effect tokens against a NarrativeHost.

static var _warned_future_tokens: Dictionary = {}

static var REGISTRY: Dictionary = {
	&"stat": {"phase": 8, "handler": Callable()},
	&"item": {"phase": 8, "handler": Callable()},
	&"flag": {"phase": 8, "handler": Callable()},
	&"counter": {"phase": 8, "handler": Callable()},
	&"time": {"phase": 8, "handler": Callable()},
	&"skill": {"phase": 8, "handler": Callable()},
	&"quest": {"phase": 8, "handler": Callable()},
	&"unlock": {"phase": 8, "handler": Callable()},
	&"goto": {"phase": 8, "handler": Callable()},
	&"start_event": {"phase": 8, "handler": Callable()},
	&"toast": {"phase": 8, "handler": Callable()},
	&"recruit": {"phase": 9, "handler": Callable()},
	&"affection": {"phase": 10, "handler": Callable()},
	&"faction": {"phase": 15, "handler": Callable()},
	&"battle": {"phase": 16, "handler": Callable()},
}


static func is_registered_token(token_kind: StringName) -> bool:
	return REGISTRY.has(token_kind)


static func run_effects(effects: Array, host: NarrativeHost, is_risky: bool = false) -> Array[Dictionary]:
	var executed: Array[Dictionary] = []
	if host == null:
		return executed

	for eff_v: Variant in effects:
		var eff_str: String = str(eff_v).strip_edges()
		if eff_str.is_empty():
			continue

		var token: EffectToken = EffectToken.parse(eff_str)
		if not token.valid:
			push_warning("EffectRunner: invalid token '%s'" % eff_str)
			continue

		var entry: Dictionary = REGISTRY.get(token.kind, {}) as Dictionary
		var phase: int = int(entry.get("phase", 8))
		if phase > 8 or token.future_phase > 8:
			if not _warned_future_tokens.has(token.kind):
				_warned_future_tokens[token.kind] = true
				push_warning("EffectRunner: token '%s' belongs to Phase %d, skipped" % [eff_str, phase])
			continue

		host.apply_effect(token, is_risky)
		executed.append({
			"raw": eff_str,
			"kind": token.kind,
			"target": token.target,
			"op": token.op,
			"value": token.value,
		})

	return executed
