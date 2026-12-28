class_name Hd2dPost
extends CanvasLayer
# Layer post-FX HD-2D dasar (layer 50; UI wajib layer >= 100).
# Anak ColorRect penuh layar (mouse_filter IGNORE) ber-ShaderMaterial hd2d_post.gdshader.
# Tier kualitas: postfx 0 = sembunyikan, 1 = blur + vignette saja (grade_amount 0), 2 = penuh.

const POST_SHADER_PATH: String = "res://src/fx/shaders/hd2d_post.gdshader"

var _rect: ColorRect = null
var _material: ShaderMaterial = null
var _current_tier: StringName = &"sedang"


func _ready() -> void:
	layer = 50
	_rect = ColorRect.new()
	_rect.name = "PostFXRect"
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.color = Color(1.0, 1.0, 1.0, 1.0)
	_material = ShaderMaterial.new()
	var sh: Shader = load(POST_SHADER_PATH) as Shader
	if sh != null:
		_material.shader = sh
	_rect.material = _material
	add_child(_rect)

	if EventBus != null:
		EventBus.settings_changed.connect(_on_settings_changed)
	var saved_tier: String = str(Settings.get_value(&"quality", "sedang"))
	apply_quality(StringName(saved_tier))


func _exit_tree() -> void:
	if EventBus != null and EventBus.settings_changed.is_connected(_on_settings_changed):
		EventBus.settings_changed.disconnect(_on_settings_changed)


func apply_quality(tier: StringName) -> void:
	_current_tier = tier
	var profile: Dictionary = QualityProfile.for_tier(tier)
	var level: int = int(profile.get("postfx", 1))
	if _rect == null or _material == null:
		return
	if level <= 0:
		_rect.visible = false
		return
	_rect.visible = true
	if level == 1:
		set_params({"blur_strength": 1.2, "vignette_strength": 0.22, "grade_amount": 0.0, "saturation": 1.0})
	else:
		set_params({"blur_strength": 1.5, "vignette_strength": 0.25, "grade_amount": 0.6, "saturation": 1.08})


func set_params(p: Dictionary) -> void:
	if _material == null:
		return
	for key: Variant in p.keys():
		_material.set_shader_parameter(StringName(str(key)), p[key])


func current_tier() -> StringName:
	return _current_tier


func _on_settings_changed(key: StringName) -> void:
	if key == &"quality":
		var val: String = str(Settings.get_value(&"quality", "sedang"))
		apply_quality(StringName(val))
