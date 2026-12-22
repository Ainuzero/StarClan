class_name VirtualJoystickControl
extends Control
# S7: joystick virtual (nama class diubah dari VirtualJoystick karena bentrok dengan class bawaan Godot 4.8).
# Mode "tetap" (kiri-bawah) atau "melayang" (muncul di titik sentuh).
# Multitouch per index, deadzone 0.2, skala Settings.touch_scale.

signal direction_changed(dir: Vector2)

const BASE_RADIUS: float = 28.0
const DEFAULT_DEADZONE: float = 0.2

var mode: StringName = &"tetap"
var deadzone: float = DEFAULT_DEADZONE
var touch_scale: float = 1.0
var _active_index: int = -1
var _origin: Vector2 = Vector2.ZERO
var _knob: Vector2 = Vector2.ZERO
var _dir: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	touch_scale = float(Settings.get_value(&"touch_scale", 1.0))
	deadzone = float(Settings.get_value(&"touch_deadzone", DEFAULT_DEADZONE))
	_apply_layout()
	resized.connect(_recenter)
	_recenter()


func _apply_layout() -> void:
	var radius: float = BASE_RADIUS * touch_scale
	custom_minimum_size = Vector2(radius * 2.0, radius * 2.0)
	if mode == &"melayang":
		anchor_left = 0.0
		anchor_top = 0.0
		anchor_right = 0.5
		anchor_bottom = 1.0
		offset_left = 0.0
		offset_top = 0.0
		offset_right = 0.0
		offset_bottom = 0.0
	else:
		anchor_left = 0.0
		anchor_top = 1.0
		anchor_right = 0.0
		anchor_bottom = 1.0
		offset_left = 8.0
		offset_top = -radius * 2.0 - 8.0
		offset_right = 8.0 + radius * 2.0
		offset_bottom = -8.0


func _recenter() -> void:
	if mode != &"melayang":
		_origin = size * 0.5
		queue_redraw()


func _radius() -> float:
	return BASE_RADIUS * touch_scale


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t: InputEventScreenTouch = event as InputEventScreenTouch
		if t.pressed and _active_index == -1:
			_press(t.index, t.position)
			accept_event()
		elif not t.pressed and t.index == _active_index:
			_release()
			accept_event()
	elif event is InputEventScreenDrag:
		var d: InputEventScreenDrag = event as InputEventScreenDrag
		if d.index == _active_index:
			_drag_to(d.position)
			accept_event()


func _press(index: int, pos: Vector2) -> void:
	_active_index = index
	if mode == &"melayang":
		_origin = pos
	_knob = Vector2.ZERO
	_emit_dir()


func _drag_to(pos: Vector2) -> void:
	var delta: Vector2 = pos - _origin
	var radius: float = _radius()
	_knob = delta.limit_length(radius)
	_emit_dir()


func _release() -> void:
	_active_index = -1
	_knob = Vector2.ZERO
	if mode == &"melayang":
		_origin = size * 0.5
	_emit_dir()
	queue_redraw()


func _emit_dir() -> void:
	var radius: float = maxf(1.0, _radius())
	var new_dir: Vector2 = Vector2.ZERO
	if _active_index != -1:
		var norm: float = _knob.length() / radius
		if norm >= deadzone:
			new_dir = _knob.normalized() * norm
	if new_dir != _dir:
		_dir = new_dir
		direction_changed.emit(_dir)
	queue_redraw()


func direction() -> Vector2:
	return _dir


func _draw() -> void:
	var radius: float = _radius()
	if mode == &"melayang" and _active_index == -1:
		return
	draw_circle(_origin, radius, Color(0.12, 0.16, 0.28, 0.45))
	draw_arc(_origin, radius, 0.0, TAU, 24, Color(0.55, 0.75, 0.9, 0.6), 1.0)
	draw_circle(_origin + _knob, radius * 0.42, Color(0.75, 0.92, 1.0, 0.8))
