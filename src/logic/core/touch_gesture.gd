class_name TouchGestureClassifier
extends RefCounted
# S6: feed(event_type, index, pos, t_msec) -> StringName.
# &"tap" (durasi < 250ms & gerak < 8 px), &"drag", &"long_press" (>= 500ms), &"none".

const TAP_MS: int = 250
const TAP_PX: float = 8.0
const LONG_MS: int = 500

var _start_pos: Dictionary = {}  # index -> Vector2
var _start_time: Dictionary = {}  # index -> int


func feed(event_type: StringName, index: int, pos: Vector2, t_msec: int) -> StringName:
	if event_type == &"pressed":
		_start_pos[index] = pos
		_start_time[index] = t_msec
		return &"none"
	if event_type == &"dragged":
		var drag_start: Vector2 = _start_pos.get(index, pos) as Vector2
		if pos.distance_to(drag_start) >= TAP_PX:
			return &"drag"
		return &"none"
	if event_type == &"released":
		var start: Vector2 = _start_pos.get(index, pos) as Vector2
		var start_t: int = int(_start_time.get(index, t_msec))
		var dist: float = pos.distance_to(start)
		var dur: int = t_msec - start_t
		_start_pos.erase(index)
		_start_time.erase(index)
		if dur < TAP_MS and dist < TAP_PX:
			return &"tap"
		if dur >= LONG_MS:
			return &"long_press"
		if dist >= TAP_PX:
			return &"drag"
		return &"tap"
	return &"none"
