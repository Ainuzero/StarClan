class_name EventSelector
extends RefCounted
## Selects suitable narrative events based on triggers, weights, BadLuckTracker, and pity conditions.


static func pick(
	trigger: StringName,
	ctx: Dictionary,
	events: Array[EventDef],
	host: NarrativeHost,
	rng: SeededRng,
	tracker: BadLuckTracker,
	state: Dictionary
) -> StringName:
	if events.is_empty() or host == null:
		return &""

	var completed_once: Array = state.get("completed_once", []) as Array
	var cooldowns: Dictionary = state.get("cooldowns", {}) as Dictionary
	var cur_day: int = host.get_day()

	# Check scripted first arrival in Kejora
	var first_visit: bool = bool(ctx.get("first_visit", false))
	if trigger == &"arrival" and first_visit:
		for ev: EventDef in events:
			if ev.id == &"derelict_kejora_01" and not completed_once.has(&"derelict_kejora_01"):
				_record_picked(ev, state, cur_day)
				return ev.id

	# Daily limit check for arrival
	if trigger == &"arrival":
		var daily_day: int = int(state.get("daily_day", cur_day))
		var daily_count: int = int(state.get("daily_count", 0)) if daily_day == cur_day else 0
		var max_per_day: int = int(ctx.get("max_per_day", 3))
		if daily_count >= max_per_day:
			return &""

		# Arrival chance roll
		var arrival_chance: float = float(ctx.get("first_visit_chance", 0.8)) if first_visit else float(ctx.get("arrival_chance", 0.55))
		var roll: float = rng.randf() if rng != null else randf()
		if roll > arrival_chance:
			return &""

	# Windfall forced by bad luck tracker
	var must_windfall: bool = tracker.force_windfall() if tracker != null else false
	var candidates: Array[Dictionary] = []

	var anom_str: String = str(host.get_loc_info().get("anomaly", ""))

	for ev: EventDef in events:
		# Check once
		if ev.once and completed_once.has(ev.id):
			continue

		# Check cooldown
		if ev.cooldown_days > 0 and cooldowns.has(ev.id):
			var last_day: int = int(cooldowns[ev.id])
			if (cur_day - last_day) < ev.cooldown_days:
				continue

		# Check conditions
		if not ConditionEvaluator.evaluate(ev.conditions, host, rng):
			continue

		# If forced windfall, must have tag &"windfall" and not negative
		if must_windfall:
			if ev.negative or not ev.tags.has(&"windfall"):
				continue

		# Calculate dynamic weight
		var w: float = float(ev.weight)
		if ev.negative and tracker != null:
			w *= tracker.weight_multiplier()

		if not anom_str.is_empty():
			for tag: StringName in ev.tags:
				if String(tag) == anom_str or tag == &"anomaly":
					w *= 1.5
					break

		if w > 0.001:
			candidates.append({"event": ev, "weight": w})

	if candidates.is_empty():
		return &""

	# Roulette selection
	var total_w: float = 0.0
	for c: Dictionary in candidates:
		total_w += float(c["weight"])

	var r_val: float = (rng.randf() if rng != null else randf()) * total_w
	var accum: float = 0.0
	var chosen_ev: EventDef = candidates[0]["event"] as EventDef

	for c: Dictionary in candidates:
		accum += float(c["weight"])
		if r_val <= accum:
			chosen_ev = c["event"] as EventDef
			break

	_record_picked(chosen_ev, state, cur_day)
	return chosen_ev.id


static func _record_picked(ev: EventDef, state: Dictionary, cur_day: int) -> void:
	if ev == null:
		return

	if ev.once:
		var comp: Array = state.get("completed_once", []) as Array
		if not comp.has(ev.id):
			comp.append(ev.id)
		state["completed_once"] = comp

	if ev.cooldown_days > 0:
		var cds: Dictionary = state.get("cooldowns", {}) as Dictionary
		cds[ev.id] = cur_day
		state["cooldowns"] = cds

	var daily_day: int = int(state.get("daily_day", cur_day))
	var daily_count: int = int(state.get("daily_count", 0)) if daily_day == cur_day else 0
	state["daily_day"] = cur_day
	state["daily_count"] = daily_count + 1
