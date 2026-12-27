class_name ShipWorld
extends Node
# SATU area permainan: seluruh interior kapal dibangun sekali dari data/ship_world.json.
# Pemain berjalan bebas di antara ruangan & lorong (TANPA teleport / tanpa scene reload).
# Kamera mengikuti Ryu dengan deadzone + clamp ke batas kapal.
# Fast travel hanya tersedia lewat peta mini (debug/alternatif), bukan navigasi utama.

const VIEW_SIZE: Vector2i = Vector2i(480, 270)
const DEADZONE: Vector2 = Vector2(48.0, 32.0)

var layout: ShipLayout = null
var grid: RoomGrid = null
var interior: ShipInterior = null
var ryu: Ryu = null
var fade_layer: FadeLayer = null
var map_panel: ShipMapPanel = null
var input_locked: bool = false
var _camera: Camera2D = null
var _pinch: PinchZoom = PinchZoom.new()
var _pinch_ms: int = -1000


func _ready() -> void:
	add_to_group("ship_world")
	layout = ShipLayout.load_file()
	interior = ShipInterior.new()
	interior.name = "Interior"
	add_child(interior)
	interior.build(layout)
	grid = interior.get_grid()
	_camera = Camera2D.new()
	_camera.name = "ShipCamera"
	_camera.zoom = Vector2.ONE
	_camera.ignore_rotation = true
	_camera.position_smoothing_enabled = false
	add_child(_camera)
	# Godot 4: Camera2D.current -> Camera2D.enabled
	_camera.enabled = true


func set_ryu(r: Ryu) -> void:
	ryu = r
	if r == null or interior == null:
		return
	r.current_room = null
	r.grid = grid
	var objects: Node2D = interior.objects
	if objects != null:
		if r.get_parent() != null:
			r.reparent(objects)
		else:
			objects.add_child(r)


func set_fade_layer(f: FadeLayer) -> void:
	fade_layer = f


func set_map_panel(p: ShipMapPanel) -> void:
	map_panel = p


func place_player(room_id: StringName, spawn_id: StringName) -> void:
	if ryu == null or grid == null:
		return
	var cell: Vector2i = layout.spawn_cell(room_id, spawn_id)
	if not grid.is_walkable(cell):
		cell = grid.nearest_walkable(cell)
	ryu.position = grid.cell_to_world(cell)
	_update_camera(true)


func _process(_delta: float) -> void:
	_apply_zoom()
	_update_camera(false)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed:
			_pinch.press(touch.index, touch.position, get_viewport().get_visible_rect().size)
		else:
			_pinch.release(touch.index)
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		_pinch.drag(drag.index, drag.position)
	if _pinch.is_active():
		_pinch_ms = Time.get_ticks_msec()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		_pinch.reset()


## True saat (atau sesaat setelah) mencubit, supaya jari yang diangkat tidak dihitung tap.
func is_pinching() -> bool:
	return _pinch.is_active() or Time.get_ticks_msec() - _pinch_ms < 300


func _apply_zoom() -> void:
	if _camera == null or layout == null:
		return
	_pinch.set_bounds(get_viewport().get_visible_rect().size, Vector2(layout.size * 32))
	_camera.zoom = Vector2.ONE * _pinch.zoom


func _update_camera(snap: bool) -> void:
	if _camera == null or ryu == null or layout == null:
		return
	var view: Vector2 = get_viewport().get_visible_rect().size
	var half: Vector2 = view * 0.5 / _camera.zoom.x
	var world_px: Vector2 = Vector2(float(layout.size.x * 32), float(layout.size.y * 32))
	var target: Vector2 = ryu.position
	if snap:
		_camera.position = target
	else:
		var diff: Vector2 = target - _camera.position
		if absf(diff.x) > DEADZONE.x:
			_camera.position.x = target.x - signf(diff.x) * DEADZONE.x
		if absf(diff.y) > DEADZONE.y:
			_camera.position.y = target.y - signf(diff.y) * DEADZONE.y
	# clamp ke batas kapal (bila kapal lebih kecil dari viewport -> tengah)
	var min_x: float = half.x
	var max_x: float = world_px.x - half.x
	var min_y: float = half.y
	var max_y: float = world_px.y - half.y
	if min_x > max_x:
		min_x = world_px.x * 0.5
		max_x = min_x
	if min_y > max_y:
		min_y = world_px.y * 0.5
		max_y = min_y
	_camera.position.x = clampf(_camera.position.x, min_x, max_x)
	_camera.position.y = clampf(_camera.position.y, min_y, max_y)


## Teleport debug (peta mini / pengujian) - BUKAN navigasi utama.
func go_to_room(room_id: StringName, spawn_id: StringName) -> bool:
	if input_locked or ryu == null or layout == null:
		return false
	if not layout.region(room_id).is_empty():
		place_player(room_id, spawn_id)
		return true
	return false


func current_region_id() -> StringName:
	if layout == null or ryu == null:
		return &"kokpit"
	return layout.region_at(layout.world_to_cell(ryu.position))


func get_grid() -> RoomGrid:
	return grid


func get_layout() -> ShipLayout:
	return layout


signal room_entered(room_id: StringName)
signal room_exited(room_id: StringName)
