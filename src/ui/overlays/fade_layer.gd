class_name FadeLayer
extends CanvasLayer
# Lapisan fade hitam (layer 90). fade_out/fade_in hanya efek visual.

var _rect: ColorRect = null
var _tween: Tween = null


func _ready() -> void:
	layer = 90
	if _rect != null:
		return
	_rect = ColorRect.new()
	_rect.name = "FadeRect"
	_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rect)
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func fade_out(dur: float = 0.15) -> void:
	_tween_to(1.0, dur)


func fade_in(dur: float = 0.15) -> void:
	_tween_to(0.0, dur)


func is_covering() -> bool:
	return _rect != null and _rect.color.a >= 0.999


func _tween_to(target_alpha: float, dur: float) -> void:
	_ensure_rect()
	if _tween != null and _tween.is_valid():
		_tween.kill()
	var from: float = _rect.color.a
	if not is_inside_tree():
		_rect.color = Color(0.0, 0.0, 0.0, target_alpha)
		return
	_tween = create_tween()
	_tween.tween_method(_set_alpha, from, target_alpha, maxf(0.01, dur))


func _ensure_rect() -> void:
	if _rect == null:
		_ready()


func _set_alpha(a: float) -> void:
	if _rect != null:
		_rect.color = Color(0.0, 0.0, 0.0, clampf(a, 0.0, 1.0))
