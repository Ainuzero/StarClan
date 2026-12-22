class_name TouchGestureClassifier
extends RefCounted
# S6: klasifikasi gestur sentuh per jari (index).
# feed(event_type, index, pos, t_msec) -> &"tap" | &"drag" | &"long_press" | &"none".
# event_type: &"down", &"move", &"up", &"cancel".

var tap_ms: int = 250
var tap_px: float = 8.0
var long_ms: int = 500

var _touches: Dictionary = {}  # int -> Dictionary


func _init() -> void:
	var cfg: Variant = DataDB.balance(&"touch", {}) if DataDB != null else {}
	if cfg is Dictionary:
		var d: Dictionary = cfg as Dictionary
		tap_ms = int(d.get("tap_ms", tap_ms))
		tap_px = float(d.get("tap_px", tap_px))
		long_ms = int(d.get("long_ms", long_ms))


func feed(event_type: StringName, index: int, pos: Vector2, t_msec: int) -> StringName:
	if event_type == &"down":
		_touches[index] = {
			"start": pos,
			"start_t": t_msec,
			"dragged": false,
		}
		return &"none"
	if not _touches.has(index):
		return &"none"
	var state: Dictionary = _touches[index]
	if event_type == &"move":
		return _on_move(index, state, pos)
	if event_type == &"cancel":
		_touches.erase(index)
		return &"none"
	if event_type == &"up":
		return _on_up(index, state, pos, t_msec)
	return &"none"


func _on_move(index: int, state: Dictionary, pos: Vector2) -> StringName:
	if bool(state["dragged"]):
		return &"none"
	var start: Vector2 = state["start"] as Vector2
	if start.distance_to(pos) > tap_px:
		state["dragged"] = true
		_touches[index] = state
		return &"drag"
	return &"none"


func _on_up(index: int, state: Dictionary, pos: Vector2, t_msec: int) -> StringName:
	_touches.erase(index)
	var start: Vector2 = state["start"] as Vector2
	var dur: int = t_msec - int(state["start_t"])
	var moved: float = start.distance_to(pos)
	var dragged: bool = bool(state["dragged"]) or moved > tap_px
	if dragged:
		return &"drag"
	if dur >= long_ms:
		return &"long_press"
	if dur < tap_ms and moved < tap_px:
		return &"tap"
	return &"none"


func active_count() -> int:
	return _touches.size()
