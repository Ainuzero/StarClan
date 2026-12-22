class_name ActionButton
extends Control
# S7: tombol Aksi 40x40 unit dasar, kanan-bawah. Aktif hanya bila ada target.

signal pressed()

const BASE_SIZE: float = 40.0

var available: bool = false
var label_text: String = ""
var touch_scale: float = 1.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	touch_scale = float(Settings.get_value(&"touch_scale", 1.0))
	_apply_layout()


func _apply_layout() -> void:
	var sz: float = BASE_SIZE * touch_scale
	custom_minimum_size = Vector2(sz, sz)
	size = Vector2(sz, sz)
	anchor_left = 1.0
	anchor_top = 1.0
	anchor_right = 1.0
	anchor_bottom = 1.0
	offset_left = -sz - 12.0
	offset_top = -sz - 12.0
	offset_right = -12.0
	offset_bottom = -12.0


func set_state(is_available: bool, text: String) -> void:
	if available == is_available and label_text == text:
		return
	available = is_available
	label_text = text
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t: InputEventScreenTouch = event as InputEventScreenTouch
		if t.pressed:
			if available:
				pressed.emit()
			accept_event()


func _draw() -> void:
	var r: float = BASE_SIZE * touch_scale
	var bg: Color = Color(0.1, 0.42, 0.5, 0.9) if available else Color(0.16, 0.18, 0.26, 0.55)
	var edge: Color = Color(0.75, 0.98, 0.95, 0.9) if available else Color(0.4, 0.45, 0.55, 0.5)
	draw_circle(Vector2(r * 0.5, r * 0.5), r * 0.48, bg)
	draw_arc(Vector2(r * 0.5, r * 0.5), r * 0.48, 0.0, TAU, 28, edge, 1.0)
	if label_text.is_empty():
		return
	var font: Font = ThemeDB.fallback_font
	if font == null:
		return
	var font_size: int = 7
	var text_size: Vector2 = font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var pos: Vector2 = Vector2((r - text_size.x) * 0.5, r * 0.5 + text_size.y * 0.28)
	draw_string(font, pos, label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(1, 1, 1, 0.95))
