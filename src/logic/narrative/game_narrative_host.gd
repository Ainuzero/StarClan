class_name GameNarrativeHost
extends NarrativeHost
## Concrete narrative host connecting NarrativeEngine to GameState subsystems and TimeSystem.

var state_ref: Node = null
var _warned_tokens: Dictionary = {}


func _init(state: Node = null) -> void:
	state_ref = state if state != null else Engine.get_main_loop().root.get_node_or_null("/root/GameState") if Engine.get_main_loop() != null else null


func _get_sys(name: StringName) -> RefCounted:
	if state_ref != null and state_ref.has_method("get_system"):
		return state_ref.call("get_system", name) as RefCounted
	return null


func get_stat(stat_name: StringName) -> float:
	var vitals: ShipVitals = _get_sys(&"vitals") as ShipVitals
	if vitals != null and (stat_name == &"fuel" or stat_name == &"oxygen" or stat_name == &"hull"):
		return vitals.get_vital(stat_name)

	var pstats: PlayerStats = _get_sys(&"player_stats") as PlayerStats
	if pstats != null:
		return pstats.get_stat(stat_name)
	return 0.0


func get_credits() -> int:
	var flags: FlagStore = _get_sys(&"flags") as FlagStore
	if flags != null:
		if not flags.has_flag(&"credits_initialized"):
			flags.set_flag(&"credits_initialized")
			flags.add_counter(&"credits", 500)
		return flags.get_counter(&"credits")
	return 500


func get_item_count(item_id: StringName) -> int:
	var cargo: CargoGrid = _get_sys(&"cargo") as CargoGrid
	if cargo != null:
		return cargo.count_item(item_id)
	return 0


func has_flag(flag_id: StringName) -> bool:
	var flags: FlagStore = _get_sys(&"flags") as FlagStore
	if flags != null:
		return flags.has_flag(flag_id)
	return false


func get_counter(counter_id: StringName) -> int:
	var flags: FlagStore = _get_sys(&"flags") as FlagStore
	if flags != null:
		return flags.get_counter(counter_id)
	return 0


func get_day() -> int:
	var ts: Node = Engine.get_main_loop().root.get_node_or_null("/root/TimeSystem") if Engine.get_main_loop() != null else null
	if ts != null:
		return int(ts.get("day"))
	return 1


func get_hour() -> int:
	var ts: Node = Engine.get_main_loop().root.get_node_or_null("/root/TimeSystem") if Engine.get_main_loop() != null else null
	if ts != null:
		return int(ts.get("hour"))
	return 6


func get_period() -> String:
	var ts: Node = Engine.get_main_loop().root.get_node_or_null("/root/TimeSystem") if Engine.get_main_loop() != null else null
	if ts != null and ts.has_method("period_name"):
		return str(ts.call("period_name"))
	return "pagi"


func has_crew(crew_id: StringName) -> bool:
	return false


func get_crew_count() -> int:
	return 0


func get_affection(crew_id: StringName) -> int:
	return 0


func get_faction_rel(faction_id: StringName) -> int:
	return 0


func get_loc_info() -> Dictionary:
	var nav: NavState = _get_sys(&"nav") as NavState
	var galaxy: GalaxyData = _get_sys(&"galaxy") as GalaxyData
	var sys_id: StringName = nav.current_system_id if nav != null else &""
	var anomaly_name: StringName = &""
	var has_station: bool = false
	var faction_id: StringName = &""

	if galaxy != null and not String(sys_id).is_empty():
		var sys_node: GalaxyData.SystemNode = galaxy.get_system(sys_id)
		if sys_node != null:
			anomaly_name = sys_node.anomaly_name
			has_station = sys_node.has_station
			faction_id = sys_node.faction_id

	return {
		"system": sys_id,
		"anomaly": anomaly_name,
		"station": has_station,
		"faction": faction_id,
	}


func get_quest_state(quest_id: StringName) -> String:
	var quests: QuestLog = _get_sys(&"quests") as QuestLog
	if quests != null:
		return String(quests.get_quest_state(quest_id))
	return "not_started"


func get_skill_level(skill_name: StringName) -> int:
	var pstats: PlayerStats = _get_sys(&"player_stats") as PlayerStats
	if pstats != null:
		return pstats.skill_level(skill_name)
	return 1


func get_upgrade_level(upgrade_id: StringName) -> int:
	var upgrades: ShipUpgrades = _get_sys(&"ship_upgrades") as ShipUpgrades
	if upgrades != null:
		return upgrades.get_level(upgrade_id)
	return 0


func apply_effect(token: EffectToken, is_risky: bool = false) -> void:
	if token == null or not token.valid:
		push_warning("GameNarrativeHost: attempting to apply invalid token")
		return

	if token.future_phase > 8:
		if not _warned_tokens.has(token.kind):
			_warned_tokens[token.kind] = true
			push_warning("GameNarrativeHost: token '%s' belongs to Phase %d, skipped" % [token.raw, token.future_phase])
		return

	match token.kind:
		&"stat":
			_apply_stat_effect(token, is_risky)
		&"item":
			_apply_item_effect(token)
		&"flag":
			_apply_flag_effect(token)
		&"counter":
			_apply_counter_effect(token)
		&"time":
			var ts: Node = Engine.get_main_loop().root.get_node_or_null("/root/TimeSystem") if Engine.get_main_loop() != null else null
			if ts != null and ts.has_method("advance_minutes"):
				ts.call("advance_minutes", float(token.value))
		&"skill":
			var pstats: PlayerStats = _get_sys(&"player_stats") as PlayerStats
			if pstats != null:
				pstats.add_skill_xp(token.target, int(token.value))
		&"quest":
			var quests: QuestLog = _get_sys(&"quests") as QuestLog
			if quests != null:
				var q_act: String = str(token.value)
				if q_act == "start":
					quests.start_quest(token.target)
				elif q_act == "advance":
					quests.advance_quest(token.target, self)
				elif q_act == "complete":
					quests.complete_quest(token.target, self)
		&"unlock":
			if token.target == &"recipe":
				var flags: FlagStore = _get_sys(&"flags") as FlagStore
				if flags != null:
					flags.set_flag(StringName("recipe_unlocked_" + str(token.value)))
		&"toast":
			var eb: Node = Engine.get_main_loop().root.get_node_or_null("/root/EventBus") if Engine.get_main_loop() != null else null
			if eb != null and eb.has_signal("toast_requested"):
				eb.call("emit_signal", "toast_requested", str(token.target), [])
		&"goto", &"start_event":
			pass
		_:
			push_warning("GameNarrativeHost: unhandled effect token '%s'" % token.raw)


func _apply_stat_effect(token: EffectToken, is_risky: bool) -> void:
	var stat_sn: StringName = token.target
	var amt: float = float(token.value)
	var delta: float = amt if token.op == "+=" else -amt

	if stat_sn == &"fuel" or stat_sn == &"oxygen" or stat_sn == &"hull":
		var vitals: ShipVitals = _get_sys(&"vitals") as ShipVitals
		if vitals != null:
			if delta < 0.0 and not is_risky:
				var cur: float = vitals.get_vital(stat_sn)
				var clamped_loss: float = EventFloor.clamp_loss(cur, -delta)
				delta = -clamped_loss
			vitals.add(stat_sn, delta)
	elif stat_sn == &"credits":
		var flags: FlagStore = _get_sys(&"flags") as FlagStore
		if flags != null:
			if not flags.has_flag(&"credits_initialized"):
				flags.set_flag(&"credits_initialized")
				flags.add_counter(&"credits", 500)
			flags.add_counter(&"credits", int(delta))
	else:
		var pstats: PlayerStats = _get_sys(&"player_stats") as PlayerStats
		if pstats != null:
			pstats.change(stat_sn, delta)


func _apply_item_effect(token: EffectToken) -> void:
	var cargo: CargoGrid = _get_sys(&"cargo") as CargoGrid
	if cargo != null:
		var qty: int = int(token.value)
		if token.op == "+=":
			cargo.add_item(token.target, qty)
		elif token.op == "-=":
			cargo.remove_item(token.target, qty)


func _apply_flag_effect(token: EffectToken) -> void:
	var flags: FlagStore = _get_sys(&"flags") as FlagStore
	if flags != null:
		if token.op == "-=":
			flags.clear_flag(token.target)
		else:
			flags.set_flag(token.target)


func _apply_counter_effect(token: EffectToken) -> void:
	var flags: FlagStore = _get_sys(&"flags") as FlagStore
	if flags != null:
		var val: int = int(token.value)
		var delta: int = val if token.op == "+=" else -val
		flags.add_counter(token.target, delta)
