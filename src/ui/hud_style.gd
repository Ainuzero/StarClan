class_name HudStyle
extends RefCounted

const PANEL := Color("101c2b")
const PANEL_EDGE := Color("435d78")
const TEXT_MAIN := Color("e7f0fa")
const ACCENT := Color("68b8c4")

static func apply(button: Button, radius: int) -> void:
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Color("172638", 0.94) if state != "pressed" else Color("254353", 0.98)
		box.border_color = ACCENT if state in ["hover", "pressed", "focus"] else PANEL_EDGE
		box.set_border_width_all(1)
		box.set_corner_radius_all(radius)
		box.content_margin_left = 7
		box.content_margin_right = 7
		box.content_margin_top = 4
		box.content_margin_bottom = 4
		button.add_theme_stylebox_override(state, box)
	button.add_theme_font_size_override("font_size", 10)
	button.add_theme_color_override("font_color", TEXT_MAIN)
	button.add_theme_color_override("font_hover_color", Color("ffffff"))
	button.add_theme_color_override("font_disabled_color", Color("8293a5"))
