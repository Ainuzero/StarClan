extends TestCase
## Unit tests for EventSelector weighted selection and pity/bad luck scaling.


func _create_test_events() -> Array[EventDef]:
	var list: Array[EventDef] = []
	# Scripted first
	var ev1: EventDef = EventDef.from_dict({
		"id": "derelict_kejora_01",
		"tags": ["scripted_first"],
		"weight": 50,
		"conditions": [],
		"once": true,
		"cooldown_days": 0,
		"negative": false,
		"start": "n_start",
		"nodes": {"n_start": {"choices": [{"next": "END"}]}}
	})
	list.append(ev1)

	# Negative event
	var ev_neg: EventDef = EventDef.from_dict({
		"id": "pirate_ambush",
		"tags": ["hostile"],
		"weight": 50,
		"conditions": [],
		"once": false,
		"cooldown_days": 1,
		"negative": true,
		"start": "n_start",
		"nodes": {"n_start": {"choices": [{"next": "END"}]}}
	})
	list.append(ev_neg)

	# Windfall positive event
	var ev_win: EventDef = EventDef.from_dict({
		"id": "lucky_merchant",
		"tags": ["merchant", "windfall"],
		"weight": 10,
		"conditions": [],
		"once": false,
		"cooldown_days": 0,
		"negative": false,
		"start": "n_start",
		"nodes": {"n_start": {"choices": [{"next": "END"}]}}
	})
	list.append(ev_win)

	return list


func test_scripted_first_arrival() -> void:
	var events: Array[EventDef] = _create_test_events()
	var host: NarrativeHost = NarrativeHost.new()
	var tracker: BadLuckTracker = BadLuckTracker.new()
	var state: Dictionary = {}

	var picked: StringName = EventSelector.pick(
		&"arrival",
		{"first_visit": true},
		events,
		host,
		SeededRng.new(42),
		tracker,
		state
	)

	assert_eq(picked, &"derelict_kejora_01", "First arrival must pick scripted derelict_kejora_01")
	assert_true(state.get("completed_once", []).has(&"derelict_kejora_01"))


func test_forced_windfall_on_bad_streak() -> void:
	var events: Array[EventDef] = _create_test_events()
	var host: NarrativeHost = NarrativeHost.new()
	var tracker: BadLuckTracker = BadLuckTracker.new(5) # Streak 5 forces windfall
	var state: Dictionary = {"completed_once": [&"derelict_kejora_01"]}

	var picked: StringName = EventSelector.pick(
		&"explore",
		{},
		events,
		host,
		SeededRng.new(100),
		tracker,
		state
	)

	assert_eq(picked, &"lucky_merchant", "Streak >= 5 must force windfall positive event")


func test_daily_limit() -> void:
	var events: Array[EventDef] = _create_test_events()
	var host: NarrativeHost = NarrativeHost.new()
	var tracker: BadLuckTracker = BadLuckTracker.new()
	var state: Dictionary = {
		"completed_once": [&"derelict_kejora_01"],
		"daily_day": 1,
		"daily_count": 3
	}

	var picked: StringName = EventSelector.pick(
		&"arrival",
		{"arrival_chance": 1.0, "max_per_day": 3},
		events,
		host,
		SeededRng.new(1),
		tracker,
		state
	)

	assert_eq(picked, &"", "Arrival event must be skipped when daily limit reached")
