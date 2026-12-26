class_name VirtualJoystick
extends Control
# S7: VirtualJoystick (kiri-bawah, radius 28 unit dasar) atau melayang.
# deadzone 0.2, multitouch via index, signal direction_changed(dir: Vector2).
# Skala Settings.touch_scale. Tidak boleh mencuri sentuhan dari ActionButton.

@export var mode: String = "tetap"  # "tetap" atau "melayang"
var _center: Vector2 = Vector2.ZERO
var _knob: Vector2 = Vector2.ZERO
var _active_index: int = -1
var _radius: float = 28.0
var _deadzone: float = 0.2


func _ready() -> void:
	_radius = 28.0 * float(Settings.get_value(&"touch_scale", 1.0))
	_deadzone = float(DataDB.balance("touch", {}).get("deadzone", 0.2))
	if mode == "tetap":
		_center = Vector2(60.0, 380.0)  # kiri-bawah dalam koordinat 480x270 di-scale
		# dipindahkan via _process untuk menyesuaikan viewport


func _draw() -> void:
	if _active_index == -1 and mode == "tetap":
		draw_circle(_center, _radius, Color(1.0, 1.0, 1.0, 0.15))
	if _active_index != -1:
		draw_circle(_center, _radius, Color(1.0, 1.0, 1.0, 0.25))
		draw_circle(_knob, 12.0, Color(1.0, 1.0, 1.0, 0.7))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t: InputEventScreenTouch = event as InputEventScreenTouch
		if t.pressed:
			if _active_index == -1:
				var pos: Vector2 = get_global_mouse_position()
				var dist: float = pos.distance_to(_center)
				if mode == "melayang" or dist <= _radius:
					_active_index = t.index
					_center = pos
					_knob = pos
					queue_redraw()
		else:
			if t.index == _active_index:
				_active_index = -1
				_knob = _center
				queue_redraw()
				emit_signal("direction_changed", Vector2.ZERO)
	elif event is InputEventScreenDrag:
		var d: InputEventScreenDrag = event as InputEventScreenDrag
		if d.index == _active_index:
			var pos: Vector2 = d.global_position
			var offset: Vector2 = pos - _center
			var dist: float = offset.length()
			if dist > _radius:
				offset = offset.normalized() * _radius
			_knob = _center + offset
			queue_redraw()
			var dir: Vector2 = offset / _radius
			if dir.length() > _deadzone:
				emit_signal("direction_changed", dir)
			else:
				emit_signal("direction_changed", Vector2.ZERO)


func get_direction() -> Vector2:
	if _active_index == -1:
		return Vector2.ZERO
	var offset: Vector2 = _knob - _center
	var dir: Vector2 = offset / _radius
	if dir.length() > _deadzone:
		return dir
	return Vector2.ZERO

signal direction_changed(dir: Vector2)
