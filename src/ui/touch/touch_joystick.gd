class_name TouchJoystick
extends Control
# S7: Virtual joystick. Control ini harus punya ukuran nyata agar menerima
# event GUI (Control di dalam CanvasLayer tidak otomatis mengikuti viewport).
# Area kontrol: 120x120 px di kiri-bawah (viewport 480x270).
# deadzone 0.2, multitouch via index, signal direction_changed(dir: Vector2).

@export var mode: String = "tetap"  # "tetap" atau "melayang"
const AREA_SIZE: Vector2 = Vector2(120.0, 120.0)
const BASE_RADIUS: float = 28.0
const KNOB_RADIUS: float = 12.0

var _center: Vector2 = Vector2(60.0, 60.0)
var _knob: Vector2 = Vector2(60.0, 60.0)
var _active_index: int = -1
var _radius: float = BASE_RADIUS
var _deadzone: float = 0.2


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	# CATATAN: jangan set position di sini - parent yang menentukan posisi
	# (kiri-bawah). Meng-reset position di _ready() akan membuat joystick muncul di kiri-atas.
	custom_minimum_size = AREA_SIZE
	size = AREA_SIZE
	_radius = BASE_RADIUS * float(Settings.get_value(&"touch_scale", 1.0))
	var touch_cfg: Dictionary = DataDB.balance(&"touch", {}) as Dictionary
	_deadzone = float(touch_cfg.get("deadzone", 0.2))
	_center = size * 0.5
	_knob = _center


func _draw() -> void:
	# alas joystick selalu terlihat supaya pemain tahu area sentuhnya
	if mode == "tetap" or _active_index != -1:
		draw_circle(_center, _radius, Color(0.55, 0.70, 0.95, 0.22))
		draw_arc(_center, _radius, 0.0, TAU, 40, Color(0.85, 0.92, 1.0, 0.75), 1.5, true)
	if _active_index != -1:
		draw_circle(_knob, KNOB_RADIUS, Color(0.9, 0.95, 1.0, 0.85))
		draw_arc(_knob, KNOB_RADIUS, 0.0, TAU, 24, Color(1.0, 1.0, 1.0, 0.95), 1.5, true)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed:
			if _active_index == -1:
				if mode == "melayang" or touch.position.distance_to(_center) <= _radius * 1.8:
					_active_index = touch.index
					_center = touch.position
					_knob = touch.position
					queue_redraw()
		else:
			if touch.index == _active_index:
				_release()
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		if drag.index == _active_index:
			var offset: Vector2 = drag.position - _center
			if offset.length() > _radius:
				offset = offset.normalized() * _radius
			_knob = _center + offset
			queue_redraw()
			var dir: Vector2 = offset / _radius
			if dir.length() > _deadzone:
				direction_changed.emit(dir)
			else:
				direction_changed.emit(Vector2.ZERO)


func _release() -> void:
	_active_index = -1
	_center = size * 0.5
	_knob = _center
	queue_redraw()
	direction_changed.emit(Vector2.ZERO)


func get_direction() -> Vector2:
	if _active_index == -1:
		return Vector2.ZERO
	var offset: Vector2 = _knob - _center
	var dir: Vector2 = offset / _radius
	if dir.length() > _deadzone:
		return dir
	return Vector2.ZERO


signal direction_changed(dir: Vector2)
