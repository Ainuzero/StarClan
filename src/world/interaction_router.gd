class_name InteractionRouter
extends Node
## Central interaction router listening to EventBus.interaction_requested and dispatching actions to registered handlers.

const PENDING_ACTIONS: Dictionary = {
	&"rapat_kru": 9,
	&"kamar_kru": 10,
	&"manajemen_armada": 14,
	&"kebijakan_planet": 15,
	&"diplomasi": 15,
	&"strategi_perang": 16,
}

static var _static_handlers: Dictionary = {}
var _instance_handlers: Dictionary = {}


func _ready() -> void:
	if EventBus != null:
		EventBus.interaction_requested.connect(_on_interaction_requested)


static func register_handler(action_id: StringName, handler: Callable) -> void:
	_static_handlers[action_id] = handler


func register(action_id: StringName, handler: Callable) -> void:
	_instance_handlers[action_id] = handler
	_static_handlers[action_id] = handler


static func unregister(action_id: StringName) -> void:
	_static_handlers.erase(action_id)


static func has_handler(action_id: StringName) -> bool:
	if _static_handlers.has(action_id):
		return true
	match action_id:
		&"tidur", &"mandi", &"masak", &"makan", &"kargo", &"status", &"perawatan", &"upgrade", &"rekreasi", &"jurnal", &"navigasi", &"radar", &"duduk_pilot", &"papan_misi", &"pandang_luar", &"lemari":
			return true
	return false


static func dispatch(action_id: StringName, target_id: StringName, caller_node: Node = null) -> void:
	if _static_handlers.has(action_id):
		var callable: Callable = _static_handlers[action_id] as Callable
		if callable.is_valid():
			callable.call(target_id)
			return

	var fallback_node: Node = caller_node if caller_node != null else Engine.get_main_loop().root if Engine.get_main_loop() != null else null
	if fallback_node == null:
		return

	match action_id:
		&"navigasi", &"duduk_pilot":
			NavigationHandler.execute(target_id, fallback_node)
			return
		&"radar":
			RadarHandler.execute(target_id, fallback_node)
			return
		&"tidur":
			SleepHandler.execute(target_id, fallback_node)
			return
		&"mandi":
			HygieneHandler.execute(target_id, fallback_node)
			return
		&"masak":
			CookingHandler.execute(target_id, fallback_node)
			return
		&"makan":
			MealHandler.execute(target_id, fallback_node)
			return
		&"kargo":
			CargoConsoleHandler.execute(target_id, fallback_node)
			return
		&"status":
			ShipStatusHandler.execute(target_id, fallback_node)
			return
		&"perawatan":
			MaintenanceHandler.execute(target_id, fallback_node)
			return
		&"upgrade":
			UpgradeHandler.execute(target_id, fallback_node)
			return
		&"rekreasi":
			ComfortHandler.execute(target_id, fallback_node)
			return
		&"jurnal":
			EntertainmentHandler.execute(target_id, fallback_node)
			return
		&"papan_misi":
			QuestBoardHandler.execute(target_id, fallback_node)
			return
		&"lemari":
			WardrobeHandler.execute(target_id, fallback_node)
			return
		&"pandang_luar":
			if EventBus != null:
				EventBus.toast_requested.emit("ship.examine.window", [])
			return

	if PENDING_ACTIONS.has(action_id):
		if EventBus != null:
			EventBus.toast_requested.emit("ui.action.pending", [str(action_id)])
		return

	if EventBus != null:
		EventBus.toast_requested.emit("ui.action.default", [str(action_id)])


func _on_interaction_requested(action_id: StringName, target_id: StringName) -> void:
	dispatch(action_id, target_id, self)
