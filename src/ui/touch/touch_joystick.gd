class_name TouchJoystick
extends Control
# S7: Virtual joystick (kiri-bawah, radius 28 unit dasar) atau melayang.
# deadzone 0.2, multitouch via index, signal direction_changed(dir: Vector2).
# Skala Settings.touch_scale. Tidak mencuri sentuhan dari ActionButton.

@export var mode: String = "tetap"  # "tetap" atau "melayang"
var _center: Vector2 = Vector2.ZERO
var _knob: Vector2 = Vector2.ZERO
var _active_index: int = -1
var _radius: float = 28.0
var _deadzone: float = 0.2


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_radius = 28.0 * float(Settings.get_value(&"touch_scale", 1.0))
	var touch_cfg: Dictionary = DataDB.balance(&"touch", {}) as Dictionary
	_deadzone = float(touch_cfg.get("deadzone", 0.2))
	_center = Vector2(60.0, 210.0)


func _draw() -> void:
	if _active_index == -1:
		return
	draw_circle(_center, _radius, Color(1.0, 1.0, 1.0, 0.25))
	draw_circle(_knob, 12.0, Color(1.0, 1.0, 1.0, 0.7))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed:
			if _active_index == -1:
				if mode == "melayang" or touch.position.distance_to(_center) <= _radius:
					_active_index = touch.index
					_center = touch.position
					_knob = touch.position
					queue_redraw()
		else:
			if touch.index == _active_index:
				_active_index = -1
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
