extends Node
## Pause-stack & daily game clock controller (Autoload without class_name).

signal time_advanced(minutes: int)
signal pause_stack_changed(is_paused: bool)

var _pause_stack: Array[StringName] = []
var day: int = 1
var minute_of_day: int = 360


func push_pause(tag: StringName) -> void:
	_pause_stack.append(tag)
	pause_stack_changed.emit(is_paused())


func pop_pause(tag: StringName) -> void:
	for i: int in range(_pause_stack.size() - 1, -1, -1):
		if _pause_stack[i] == tag:
			_pause_stack.remove_at(i)
			break
	pause_stack_changed.emit(is_paused())


func is_paused() -> bool:
	return not _pause_stack.is_empty()


func advance_minutes(minutes: int) -> void:
	if minutes <= 0:
		return
	minute_of_day += minutes
	while minute_of_day >= 1440:
		minute_of_day -= 1440
		day += 1
	time_advanced.emit(minutes)
