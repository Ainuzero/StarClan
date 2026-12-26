class_name ShipWorld
extends Node
# S7: ShipWorld mengelola transisi antar ruangan.
# enter_room(room_id, spawn_id): fade out -> bebaskan ruangan lama -> muat scene baru -> RoomBuilder.build ->
# tempatkan Ryu -> atur kamera -> fade in. DoorNode memanggil enter_room(target) saat Ryu melewati.

var current_room: RoomBase = null
var ryu: Ryu = null
var fade_layer: FadeLayer = null
var grid: RoomGrid = null
var _layout_table: Dictionary = {}


func _ready() -> void:
	add_to_group("ship_world")
	_ensure_layout_table()


func _ensure_layout_table() -> void:
	if not _layout_table.is_empty():
		return
	_layout_table = _load_layout_table()


func set_ryu(r: Ryu) -> void:
	ryu = r


func set_fade_layer(f: FadeLayer) -> void:
	fade_layer = f


func _load_layout_table() -> Dictionary:
	var out: Dictionary = {}
	var file: FileAccess = FileAccess.open("res://data/ship_layout.json", FileAccess.READ)
	if file == null:
		return out
	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		for room_def: Dictionary in (parsed as Dictionary).get("rooms", []) as Array:
			out[StringName(str(room_def.get("room_id", "")))] = str(room_def.get("path", ""))
	return out


func enter_room(room_id: StringName, spawn_id: StringName) -> void:
	if current_room != null:
		room_exited.emit(current_room.room_id)
		current_room.queue_free()
		current_room = null
	if fade_layer != null:
		fade_layer.fade_out()
		await get_tree().create_timer(0.3).timeout
	if not _build_room(room_id, spawn_id):
		return
	if fade_layer != null:
		fade_layer.fade_in()
	room_entered.emit(room_id)


func _build_room(room_id: StringName, spawn_id: StringName) -> bool:
	_ensure_layout_table()
	var path: String = str(_layout_table.get(room_id, ""))
	if path.is_empty():
		push_warning("ShipWorld: layout tak ditemukan untuk %s" % str(room_id))
		return false
	var layout: RoomLayout = RoomLayout.from_file(room_id, path)
	for problem: String in layout.validate():
		push_warning("RoomLayout %s: %s" % [str(room_id), problem])
	current_room = RoomBuilder.build(room_id, layout)
	if current_room == null:
		return false
	add_child(current_room)
	grid = current_room.get_grid()
	_place_ryu(layout, spawn_id)
	_apply_camera(layout)
	return true


func _place_ryu(layout: RoomLayout, spawn_id: StringName) -> void:
	if ryu == null or grid == null:
		return
	var spawn: Array = layout.get_spawn(spawn_id)
	var cell: Vector2i = Vector2i(int(spawn[0]) if spawn.size() > 0 else 0, int(spawn[1]) if spawn.size() > 1 else 0)
	ryu.position = grid.cell_to_world(cell)
	ryu.current_room = current_room
	ryu.grid = grid
	var objects: Node = current_room.get_node_or_null("Objects")
	if objects != null:
		if ryu.get_parent() != null:
			ryu.reparent(objects)
		else:
			objects.add_child(ryu)


func _apply_camera(layout: RoomLayout) -> void:
	if ryu == null:
		return
	var camera: Camera2D = ryu.get_node_or_null("Camera2D") as Camera2D
	if camera == null:
		return
	var room_px: Vector2i = layout.size * 16
	var view: Vector2i = Vector2i(480, 270)
	var cam_cfg: Dictionary = DataDB.balance(&"camera", {}) as Dictionary
	var margin: int = int(cam_cfg.get("margin", 8))
	var bounds: Rect2i = CameraRig.compute(room_px, view, margin)
	camera.limit_left = bounds.position.x
	camera.limit_right = bounds.position.x + bounds.size.x
	camera.limit_top = bounds.position.y
	camera.limit_bottom = bounds.position.y + bounds.size.y
	camera.offset = Vector2.ZERO
	camera.position_smoothing_enabled = false
	camera.ignore_rotation = true
	camera.current = true


func get_grid() -> RoomGrid:
	return grid


func get_current_room() -> RoomBase:
	return current_room


signal room_entered(room_id: StringName)
signal room_exited(room_id: StringName)
