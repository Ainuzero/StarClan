class_name PinchZoom
extends RefCounted
# Cubit dua jari di bagian tengah layar -> nilai zoom kamera.
# Tepi kiri dan kanan dikecualikan agar tidak bentrok dengan joystick dan tombol aksi.

const MAX_ZOOM: float = 2.0
const AREA_LEFT: float = 0.2
const AREA_RIGHT: float = 0.85

var zoom: float = 1.0
var min_zoom: float = 0.2
var _points: Dictionary = {}  # index -> Vector2
var _start_distance: float = 0.0
var _start_zoom: float = 1.0


func press(index: int, pos: Vector2, view: Vector2) -> void:
	if pos.x < view.x * AREA_LEFT or pos.x > view.x * AREA_RIGHT:
		return
	if _points.size() >= 2:
		return
	_points[index] = pos
	_restart()


func drag(index: int, pos: Vector2) -> void:
	if not _points.has(index):
		return
	_points[index] = pos
	if is_active() and _start_distance > 1.0:
		zoom = clampf(_start_zoom * _distance() / _start_distance, min_zoom, MAX_ZOOM)


func release(index: int) -> void:
	_points.erase(index)
	_restart()


func reset() -> void:
	_points.clear()
	_restart()


func is_active() -> bool:
	return _points.size() == 2


## Batas zoom out: seluruh peta kapal muat di layar.
func set_bounds(view: Vector2, world: Vector2) -> void:
	min_zoom = minf(1.0, minf(view.x / world.x, view.y / world.y) * 0.95)
	zoom = clampf(zoom, min_zoom, MAX_ZOOM)


func _restart() -> void:
	_start_zoom = zoom
	_start_distance = _distance() if is_active() else 0.0


func _distance() -> float:
	var values: Array = _points.values()
	return (values[0] as Vector2).distance_to(values[1] as Vector2)
