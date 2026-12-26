class_name ActionButton
extends Button
# S7: ActionButton (kanan-bawah, 40x40 unit dasar). Tampil aktif + label Loc(prompt_key) bila ada target.
# Tekan -> EventBus.interaction_requested(action_id, target_id).

@export var prompt_key: String = ""
@export var action_id: StringName = ""
@export var target_id: StringName = ""
var _active: bool = false


func _ready() -> void:
	text = ""
	pressed.connect(_on_pressed)
	set_active(false)


func set_active(active: bool, key: String = "", id: StringName = "") -> void:
	_active = active
	visible = active
	if active:
		text = Loc.t(key)
		action_id = id
	else:
		text = ""
		action_id = StringName("")


func _on_pressed() -> void:
	if _active and EventBus != null:
		EventBus.interaction_requested.emit(action_id, target_id)
