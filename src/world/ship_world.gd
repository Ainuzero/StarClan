class_name ShipWorld
extends Node
# S8: memuat ruangan, menempatkan Ryu, kamera, pintu, interaksi, fade.
# enter_room sinkron (fade hanya visual) agar mudah diuji headless.

const DEFAULT_ROOM_SCENE: String = "res://scenes/ship/room_base.tscn"
const VIEW_SIZE: Vector2i = Vector2i(480, 270)
const FADE_TIME: float = 0.15

var room: RoomBase = null
var ryu: Ryu = null
var grid: RoomGrid = null
var fade: FadeLayer = null
var current_room_id: StringName = &""
var _camera: Camera2D = null
var _transitioning: bool = false
var _pending_interact: Interactable = null
var _player: PlayerData = null


func _ready() -> void:
	_ensure_init()


func _ensure_init() -> void:
	if ryu == null:
		_ryu_setup()
	if not EventBus.interaction_requested.is_connected(_on_interaction_requested):
		EventBus.interaction_requested.connect(_on_interaction_requested)
	if not EventBus.settings_changed.is_connected(_on_settings_changed):
		EventBus.settings_changed.connect(_on_settings_changed)


func _exit_tree() -> void:
	if EventBus.interaction_requested.is_connected(_on_interaction_requested):
		EventBus.interaction_requested.disconnect(_on_interaction_requested)
	if EventBus.settings_changed.is_connected(_on_settings_changed):
		EventBus.settings_changed.disconnect(_on_settings_changed)


func _ryu_setup() -> void:
	ryu = Ryu.new()
	ryu.name = "Ryu"
	add_child(ryu)
	ryu.ensure_built()
	_camera = Camera2D.new()
	_camera.name = "Camera"
	_camera.zoom = Vector2.ONE
	_camera.position_smoothing_enabled = false
	_camera.enabled = true
	ryu.add_child(_camera)
	ryu.moved_to_cell.connect(_on_ryu_moved_to_cell)


func enter_room(room_id: StringName, spawn_id: StringName = &"default") -> void:
	_ensure_init()
	if _transitioning:
		return
	if not RoomLayout.exists(room_id):
		push_error("ShipWorld: ruangan belum punya layout: " + str(room_id))
		return
	_transitioning = true
	_cancel_interact()
	if fade != null:
		fade.fade_out(FADE_TIME)
	_clear_room()
	var layout: RoomLayout = RoomLayout.load_room(room_id)
	if layout == null:
		_transitioning = false
		return
	room = _instantiate_room(room_id)
	room.room_id = room_id
	add_child(room)
	grid = RoomBuilder.build(room, layout)
	_place_ryu(layout, spawn_id)
	_setup_camera(layout)
	current_room_id = room_id
	_save_player(layout, spawn_id)
	if fade != null:
		fade.fade_in(FADE_TIME)
	_transitioning = false
	EventBus.room_entered.emit(room_id)


func _clear_room() -> void:
	if room == null:
		return
	var old_id: StringName = current_room_id
	if ryu != null and ryu.get_parent() != null and ryu.get_parent() != self:
		ryu.get_parent().remove_child(ryu)
		if not ryu.is_inside_tree():
			add_child(ryu)
	room.queue_free()
	room = null
	grid = null
	EventBus.room_exited.emit(old_id)


func _instantiate_room(room_id: StringName) -> RoomBase:
	var scene_path: String = _room_scene_path(room_id)
	var packed: PackedScene = _load_packed(scene_path)
	if packed != null:
		var inst: Node = packed.instantiate()
		if inst is RoomBase:
			return inst as RoomBase
		inst.free()
	return RoomBase.new()


func _room_scene_path(room_id: StringName) -> String:
	if DataDB.has_table(&"rooms"):
		var row: Dictionary = DataDB.row(&"rooms", room_id)
		var p: String = str(row.get("scene", ""))
		if not p.is_empty() and ResourceLoader.exists(p):
			return p
	return DEFAULT_ROOM_SCENE


func _load_packed(path: String) -> PackedScene:
	if not ResourceLoader.exists(path):
		return null
	var err: Error = ResourceLoader.load_threaded_request(path)
	if err == OK:
		for i: int in range(120):
			var st: int = ResourceLoader.load_threaded_get_status(path)
			if st == ResourceLoader.THREAD_LOAD_LOADED:
				var res: Resource = ResourceLoader.load_threaded_get(path)
				if res is PackedScene:
					return res as PackedScene
				break
			if st == ResourceLoader.THREAD_LOAD_FAILED or st == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				break
			OS.delay_msec(1)
	var fallback: Resource = load(path)
	if fallback is PackedScene:
		return fallback as PackedScene
	return null


func _place_ryu(layout: RoomLayout, spawn_id: StringName) -> void:
	var cell: Vector2i = layout.spawn_cell(spawn_id)
	if not grid.is_walkable(cell):
		cell = grid.nearest_walkable(cell)
	if ryu.get_parent() != null:
		ryu.get_parent().remove_child(ryu)
	room.objects.add_child(ryu)
	ryu.global_position = grid.cell_to_world(cell).round()
	ryu.velocity = Vector2.ZERO
	ryu.cancel_path()
	ryu.face(&"down")


func _setup_camera(layout: RoomLayout) -> void:
	if _camera == null:
		return
	var margin: int = 8
	var cfg: Variant = DataDB.balance(&"camera", {})
	if cfg is Dictionary:
		margin = int((cfg as Dictionary).get("margin", margin))
	var view: Vector2i = VIEW_SIZE
	if ProjectSettings.has_setting("display/window/size/viewport_width"):
		view = Vector2i(
			int(ProjectSettings.get_setting("display/window/size/viewport_width")),
			int(ProjectSettings.get_setting("display/window/size/viewport_height"))
		)
	var room_px: Vector2i = Vector2i(layout.size.x * RoomGrid.TILE, layout.size.y * RoomGrid.TILE)
	var bounds: Rect2i = CameraRig.compute(room_px, view, margin)
	CameraRig.apply_to_camera(_camera, bounds)
	if _camera.is_inside_tree():
		_camera.make_current()
		_camera.reset_smoothing()


func _save_player(layout: RoomLayout, spawn_id: StringName) -> void:
	if not GameState.has_system(&"player"):
		return
	var obj: RefCounted = GameState.get_system(&"player")
	if not (obj is PlayerData):
		return
	_player = obj as PlayerData
	var cell: Vector2i = grid.world_to_cell(ryu.global_position)
	_player.set_position(layout.room_id, cell, ryu.facing)


func player_position() -> Vector2i:
	if grid == null or ryu == null:
		return Vector2i.ZERO
	return grid.world_to_cell(ryu.global_position)


func tap_at(world_pos: Vector2) -> void:
	if grid == null or ryu == null:
		return
	var cell: Vector2i = grid.world_to_cell(world_pos)
	var itg: Interactable = _interactable_at(world_pos)
	var goal: Vector2i = grid.nearest_walkable(cell)
	if cell == grid.world_to_cell(ryu.global_position):
		if itg != null:
			_interact_with(itg)
		return
	var path: Array[Vector2i] = grid.find_path(grid.world_to_cell(ryu.global_position), goal)
	if path.is_empty():
		return
	_pending_interact = itg
	ryu.follow_path(path, grid)


func do_action() -> void:
	if ryu == null:
		return
	var itg: Interactable = ryu.current_interactable()
	if itg != null:
		_interact_with(itg)


func _interact_with(itg: Interactable) -> void:
	_cancel_interact()
	EventBus.interaction_requested.emit(itg.action, itg.id)


func _cancel_interact() -> void:
	_pending_interact = null


func _interactable_at(world_pos: Vector2) -> Interactable:
	if room == null:
		return null
	for child: Node in room.objects.get_children():
		if not (child is Interactable):
			continue
		var itg: Interactable = child as Interactable
		if itg.global_position.distance_to(world_pos) <= 14.0:
			return itg
	return null


func _on_ryu_moved_to_cell(_cell: Vector2i) -> void:
	if _pending_interact == null:
		return
	var target: Interactable = _pending_interact
	if ryu.current_interactable() == target:
		_interact_with(target)


func _on_door_entered(_door_id: StringName, target_room: StringName, target_spawn: StringName) -> void:
	call_deferred(&"enter_room", target_room, target_spawn)


func _on_interaction_requested(_action_id: StringName, target_id: StringName) -> void:
	# Fase 03: belum ada handler fungsional (dibuat Fase 07) -> tampilkan examine.
	var row: Dictionary = DataDB.row(&"interactables", target_id)
	if row.is_empty():
		return
	var key: String = str(row.get("examine_key", ""))
	if not key.is_empty():
		EventBus.toast_requested.emit(key, [])


func _on_settings_changed(key: StringName) -> void:
	if key == &"quality" and room != null and room.layout != null:
		_setup_camera(room.layout)
