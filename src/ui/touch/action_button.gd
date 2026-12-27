class_name ActionButton
extends Button
# S7: ActionButton (kanan-bawah, 40x40 unit dasar). Selalu terlihat; menampilkan
# label "Aksi" saat tidak ada target (redup) dan label Loc(prompt_key) bila ada
# target di depan Ryu. Tekan -> EventBus.interaction_requested(action_id, id).

@export var prompt_key: String = ""
@export var action_id: StringName = ""
@export var target_id: StringName = ""
var _active: bool = false


func _ready() -> void:
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP
	pressed.connect(_on_pressed)
	set_active(false)


func set_active(active: bool, key: String = "", id: StringName = "") -> void:
	_active = active
	if active:
		text = Loc.t(key)
		action_id = id
		modulate = Color(1.0, 1.0, 1.0, 1.0)
		tooltip_text = Loc.t(key)
	else:
		text = Loc.t("ui.action.default")
		action_id = StringName("")
		modulate = Color(0.85, 0.9, 1.0, 0.65)
		tooltip_text = ""


func _on_pressed() -> void:
	if _active and EventBus != null:
		EventBus.interaction_requested.emit(action_id, target_id)
