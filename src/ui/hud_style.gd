class_name HudStyle
extends RefCounted


static func apply(button: Button, radius: int) -> void:
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		var box: StyleBoxFlat = StyleBoxFlat.new()
		box.bg_color = Color(0.24, 0.66, 0.78, 0.85) if state == "pressed" else Color(0.06, 0.09, 0.17, 0.72)
		box.border_color = Color(0.55, 0.88, 0.96, 0.9)
		box.set_border_width_all(1)
		box.set_corner_radius_all(radius)
		button.add_theme_stylebox_override(state, box)
	button.add_theme_font_size_override("font_size", 9)
	button.add_theme_color_override("font_color", Color("e8f6ff"))
