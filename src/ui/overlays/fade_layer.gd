class_name FadeLayer
extends CanvasLayer
# S11: FadeLayer - transisi fade in/out antar ruangan.

var _rect: ColorRect = null


func _ready() -> void:
	layer = 90
	_rect = ColorRect.new()
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_rect.visible = false
	add_child(_rect)


func fade_out() -> void:
	_rect.visible = true
	var tween: Tween = create_tween()
	tween.tween_property(_rect, "modulate:a", 1.0, 0.3)


func fade_in() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_rect, "modulate:a", 0.0, 0.3)
	tween.tween_callable(Callable(self, "_hide_rect")).set_delay(0.3)


func _hide_rect() -> void:
	_rect.visible = false
