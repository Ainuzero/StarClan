class_name TouchGestureClassifier
extends RefCounted
# S6: feed(event_type, index, pos, t_msec) -> StringName.
# &"tap" (durasi < 250ms & gerak < 8px), &"drag", &"long_press" (>= 500ms), &"none".

var _start_pos: Dictionary = {}  # index -> Vector2
var _start_time: Dictionary = {}  # index -> int
var _last_pos: Dictionary = {}  # index -> Vector2


func feed(event_type: StringName, index: int, pos: Vector2, t_msec: int) -> StringName:
	if event_type == &"pressed":
		_start_pos[index] = pos
		_start_time[index] = t_msec
		_last_pos[index] = pos
		return &"none"
	elif event_type == &"dragged":
		_last_pos[index] = pos
		var dist: float = pos.distance_to(_start_pos.get(index, pos))
		if dist >= 8.0:
			return &"drag"
		return &"none"
	elif event_type == &"released":
		var start: Vector2 = _start_pos.get(index, pos)
		var start_t: int = _start_time.get(index, t_msec)
		var dist: float = pos.distance_to(start)
		var dur: int = t_msec - start_t
		_start_pos.erase(index)
		_start_time.erase(index)
		_last_pos.erase(index)
		if dur < 250 and dist < 8.0:
			return &"tap"
		if dur >= 500:
			return &"long_press"
		if dist >= 8.0:
			return &"drag"
		return &"tap"
	return &"none"
