class_name ShipWorld
extends Node
# S7: ShipWorld mengelola transisi antar ruangan.
# enter_room(room_id, spawn_id): fade out -> bebaskan ruangan lama -> muat scene baru ->
# RoomBuilder.build -> tempatkan Ryu -> atur kamera -> fade in.
# Kamera dimiliki ShipWorld (bukan Ryu) dan diposisikan eksplisit tiap frame dengan
# CameraRig.clamp_center() supaya ruangan kecil selalu terpusat.
#
# S3 (Fase 04): fast_travel(room_id) memakai ShipTopology untuk menghitung jumlah
# pintu, lalu pindah ruangan & memancarkan EventBus.ship_fast_traveled.

const VIEW_SIZE: Vector2i = Vector2i(480, 270)

var current_room: RoomBase = null
var ryu: Ryu = null
var fade_layer: FadeLayer = null
var grid: RoomGrid = null
var topology: ShipTopology = null
var input_locked: bool = false
var _layout_table: Dictionary = {}
var _camera: Camera2D = null


func _ready() -> void:
	add_to_group("ship_world")
	_ensure_layout_table()
	topology = ShipTopology.from_files("res://data/ship_layout.json", "res://data/ship_doors.json")
	_camera = Camera2D.new()
	_camera.name = "ShipCamera"
	_camera.zoom = Vector2.ONE
	_camera.ignore_rotation = true
	_camera.position_smoothing_enabled = false
	add_child(_camera)
	# Godot 4: Camera2D.current sudah diganti menjadi Camera2D.enabled
	_camera.enabled = true


func _process(_delta: float) -> void:
	_update_camera()


func set_ryu(r: Ryu) -> void:
	ryu = r


func set_fade_layer(f: FadeLayer) -> void:
	fade_layer = f


func _ensure_layout_table() -> void:
	if not _layout_table.is_empty():
		return
	_layout_table = _load_layout_table()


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
	_update_camera()
	return true


func _place_ryu(layout: RoomLayout, spawn_id: StringName) -> void:
	if ryu == null or grid == null:
		return
	var spawn: Array = layout.get_spawn(spawn_id)
	var cell: Vector2i = Vector2i(
		int(spawn[0]) if spawn.size() > 0 else 0,
		int(spawn[1]) if spawn.size() > 1 else 0
	)
	ryu.position = grid.cell_to_world(cell)
	ryu.current_room = current_room
	ryu.grid = grid
	var objects: Node = current_room.get_node_or_null("Objects")
	if objects != null:
		if ryu.get_parent() != null:
			ryu.reparent(objects)
		else:
			objects.add_child(ryu)


func _update_camera() -> void:
	if _camera == null or ryu == null or current_room == null or current_room.layout == null:
		return
	var room_px: Vector2i = current_room.layout.size * 16
	var cam_cfg: Dictionary = DataDB.balance(&"camera", {}) as Dictionary
	var margin: int = int(cam_cfg.get("margin", 8))
	_camera.position = CameraRig.clamp_center(room_px, VIEW_SIZE, margin, ryu.position)


# ------------------------------------------------------- perjalanan cepat
func fast_travel(target_room: StringName) -> bool:
	"""Pindah ruangan lewat peta mini. Mengembalikan true bila berhasil."""
	if input_locked:
		return false
	if current_room == null:
		return false
	var from_room: StringName = current_room.room_id
	if from_room == target_room:
		return false
	if topology == null:
		topology = ShipTopology.from_files("res://data/ship_layout.json", "res://data/ship_doors.json")
	var route: Array[StringName] = topology.path(from_room, target_room)
	if route.size() < 2:
		push_warning("ShipWorld: fast travel ke %s tidak terhubung" % str(target_room))
		return false
	var door_count: int = route.size() - 1
	enter_room(target_room, &"default")
	if EventBus != null:
		EventBus.ship_fast_traveled.emit(from_room, target_room, door_count)
	return true


func door_count_to(target_room: StringName) -> int:
	if topology == null:
		topology = ShipTopology.from_files("res://data/ship_layout.json", "res://data/ship_doors.json")
	var from_room: StringName = current_room.room_id if current_room != null else StringName("")
	var route: Array[StringName] = topology.path(from_room, target_room)
	return maxi(0, route.size() - 1)


func get_grid() -> RoomGrid:
	return grid


func get_current_room() -> RoomBase:
	return current_room


func get_topology() -> ShipTopology:
	return topology


signal room_entered(room_id: StringName)
signal room_exited(room_id: StringName)
