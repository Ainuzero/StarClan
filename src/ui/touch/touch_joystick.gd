class_name TouchJoystick
extends Control
# S7: Virtual joystick (kiri-bawah, radius 28 unit dasar) atau melayang.
# deadzone 0.2, multitouch via index, signal direction_changed(dir: Vector2).
# Skala Settings.touch_scale. Tidak mencuri sentuhan dari ActionButton.

@export var mode: String = "tetap"  # "tetap" atau "melayang"
const BASE_RADIUS: float = 28.0
const KNOB_RADIUS: float = 12.0

var _center: Vector2 = Vector2.ZERO
var _knob: Vector2 = Vector2.ZERO
var _active_index: int = -1
var _radius: float = BASE_RADIUS
var _deadzone: float = 0.2
var _base_pos: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_radius = BASE_RADIUS * float(Settings.get_value(&"touch_scale", 1.0))
	var touch_cfg: Dictionary = DataDB.balance(&"touch", {}) as Dictionary
	_deadzone = float(touch_cfg.get("deadzone", 0.2))
	_base_pos = Vector2(BASE_RADIUS + 24.0, 0.0)
	_update_base()


func _update_base() -> void:
	var h: float = size.y if size.y > 1.0 else 270.0
	_center = Vector2(_base_pos.x, h - _radius - 24.0)
	_knob = _center
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_base()


func _draw() -> void:
	# alas joystick selalu terlihat pada mode "tetap" supaya pemain tahu area sentuh
	if mode == "tetap" or _active_index != -1:
		draw_circle(_center, _radius, Color(0.75, 0.85, 1.0, 0.18))
		draw_arc(_center, _radius, 0.0, TAU, 48, Color(0.85, 0.92, 1.0, 0.55), 1.5, true)
	if _active_index != -1:
		draw_circle(_knob, KNOB_RADIUS, Color(0.9, 0.95, 1.0, 0.75))
		draw_arc(_knob, KNOB_RADIUS, 0.0, TAU, 24, Color(1.0, 1.0, 1.0, 0.9), 1.5, true)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed:
			if _active_index == -1:
				if mode == "melayang" or touch.position.distance_to(_center) <= _radius * 1.6:
					_active_index = touch.index
					_center = touch.position
					_knob = touch.position
					queue_redraw()
		else:
			if touch.index == _active_index:
				_active_index = -1
				_center = _base_pos
				_knob = _center
				queue_redraw()
				direction_changed.emit(Vector2.ZERO)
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


func get_direction() -> Vector2:
	if _active_index == -1:
		return Vector2.ZERO
	var offset: Vector2 = _knob - _center
	var dir: Vector2 = offset / _radius
	if dir.length() > _deadzone:
		return dir
	return Vector2.ZERO


signal direction_changed(dir: Vector2)
