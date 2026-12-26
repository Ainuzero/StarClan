class_name ShipWorld
extends Node
# S7: ShipWorld mengelola transisi antar ruangan.
# enter_room(room_id, spawn_id) -> void: fade out -> bebas ruangan lama -> muat scene baru -> RoomBuilder.build -> tempatkan Ryu -> atur kamera -> fade in.
# DoorNode memanggil enter_room(target) saat Ryu melewati pintu.

var current_room: RoomBase = null
var ryu: Ryu = null
var fade_layer: FadeLayer = null
var rooms: Dictionary = {}  # room_id -> RoomBase
var grid: RoomGrid = null
var _fade_tween: Tween = null


func _ready() -> void:
	add_to_group("ship_world")


func set_ryu(r: Ryu) -> void:
	ryu = r


func set_fade_layer(f: FadeLayer) -> void:
	fade_layer = f


func enter_room(room_id: StringName, spawn_id: StringName) -> void:
	if current_room != null:
		emit_signal("room_exited", current_room.room_id)
		# bebaskan ruangan lama
		current_room.queue_free()
		current_room = null
	# fade out
	if fade_layer != null:
		fade_layer.fade_out()
	await get_tree().create_timer(0.3).timeout
	# muat layout
	var layout: RoomLayout = null
	var path: String = ""
	# cari path dari ship_layout.json
	var ship_layout_file := FileAccess.open("res://data/ship_layout.json", FileAccess.READ)
	if ship_layout_file != null:
		var text := ship_layout_file.get_as_text()
		ship_layout_file.close()
		var parsed: Variant = JSON.parse_string(text)
		if parsed is Dictionary:
			var rooms_arr: Array = parsed.get("rooms", []) as Array
			for r: Dictionary in rooms_arr:
				var rd: Dictionary = r as Dictionary
				if str(rd.get("room_id", "")) == str(room_id):
					path = str(rd.get("path", ""))
					break
	if path.is_empty():
		push_error("ShipWorld: layout tak ditemukan untuk %s" % str(room_id))
		return
	layout = RoomLayout.load(StringName(room_id), path)
	var errors: Array[String] = layout.validate()
	if errors.size() > 0:
		for e: String in errors:
			push_warning("RoomLayout %s: %s" % [str(room_id), e])
	# bangun ruangan
	current_room = RoomBuilder.build(room_id, layout)
	add_child(current_room)
	grid = current_room.get_grid()
	# tempatkan Ryu di spawn
	var spawn: Array[int] = layout.get_spawn(StringName(spawn_id))
	var world_pos: Vector2 = grid.cell_to_world(Vector2i(spawn[0], spawn[1]))
	if ryu != null:
		ryu.position = world_pos
		ryu.current_room = current_room
		ryu.grid = grid
		current_room.get_node("Objects").add_child(ryu)
	# atur kamera
	_apply_camera(layout)
	# fade in
	if fade_layer != null:
		fade_layer.fade_in()
	await get_tree().create_timer(0.3).timeout
	emit_signal("room_entered", room_id)


func _apply_camera(layout: RoomLayout) -> void:
	if ryu == null:
		return
	var camera: Camera2D = ryu.get_node_or_null("Camera2D")
	if camera == null:
		return
	var room_px: Vector2i = layout.size * 16
	var view: Vector2i = Vector2i(480, 270)
	var margin: int = int(DataDB.balance("camera", {}).get("margin", 8))
	var bounds: Rect2i = CameraRig.compute(room_px, view, margin)
	camera.limit_left = bounds.position.x
	camera.limit_right = bounds.position.x + bounds.size.x
	camera.limit_top = bounds.position.y
	camera.limit_bottom = bounds.position.y + bounds.size.y
	camera.offset = Vector2(240.0, 135.0)
	camera.current = true


func get_grid() -> RoomGrid:
	return grid


func get_current_room() -> RoomBase:
	return current_room

signal room_entered(room_id: StringName)
signal room_exited(room_id: StringName)
