class_name NarrativeService
extends RefCounted
## Helper service to load event definitions and coordinate event selection and presentation.

static var _cached_events: Array[EventDef] = []
static var _event_map: Dictionary = {}


static func load_all_events(dir_path: String = "res://data/events") -> Array[EventDef]:
	if not _cached_events.is_empty():
		return _cached_events

	var list: Array[EventDef] = []
	var filenames: Array[String] = [
		"derelict.json", "anomaly.json", "merchant.json",
		"distress.json", "hostile.json", "planet.json",
		"lore.json", "pity.json"
	]

	for fname: String in filenames:
		var full_p: String = dir_path + "/" + fname
		if not FileAccess.file_exists(full_p):
			continue
		var fa: FileAccess = FileAccess.open(full_p, FileAccess.READ)
		if fa == null:
			continue
		var txt: String = fa.get_as_text()
		fa.close()
		var parsed: Variant = JSON.parse_string(txt)
		if not (parsed is Dictionary):
			continue
		var rows: Variant = (parsed as Dictionary).get("rows", [])
		if rows is Array:
			for row: Variant in (rows as Array):
				if row is Dictionary:
					var edef: EventDef = EventDef.from_dict(row as Dictionary)
					list.append(edef)
					_event_map[edef.id] = edef

	_cached_events = list
	return _cached_events


static func get_event(event_id: StringName) -> EventDef:
	if _cached_events.is_empty():
		load_all_events()
	return _event_map.get(event_id, null) as EventDef


static func trigger_arrival(system_id: StringName, first_visit: bool, parent_node: Node) -> StringName:
	var events: Array[EventDef] = load_all_events()
	var host: GameNarrativeHost = GameNarrativeHost.new()
	var rng: SeededRng = GameState.get_system(&"rng") as SeededRng
	if rng == null:
		rng = SeededRng.new(1)

	var narr_state: NarrativeState = GameState.get_system(&"narrative") as NarrativeState
	if narr_state == null:
		narr_state = NarrativeState.new()
		if GameState != null and GameState.has_method("register_system"):
			GameState.call("register_system", &"narrative", narr_state)

	var tracker: BadLuckTracker = narr_state.tracker
	var sel_state: Dictionary = narr_state.to_selector_state()

	var picked_id: StringName = EventSelector.pick(
		&"arrival",
		{"first_visit": first_visit, "system_id": system_id},
		events,
		host,
		rng,
		tracker,
		sel_state
	)

	narr_state.sync_from_selector_state(sel_state)

	if not String(picked_id).is_empty() and parent_node != null:
		open_event_ui(picked_id, parent_node)

	return picked_id


static func open_event_ui(event_id: StringName, parent_node: Node) -> EventPanel:
	var edef: EventDef = get_event(event_id)
	if edef == null or parent_node == null:
		return null

	var scene_res: PackedScene = load("res://scenes/ui/event_panel.tscn") as PackedScene
	if scene_res == null:
		return null

	var panel: EventPanel = scene_res.instantiate() as EventPanel
	parent_node.add_child(panel)
	panel.open_event(edef)
	return panel
