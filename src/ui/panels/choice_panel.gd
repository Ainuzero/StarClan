class_name ChoicePanel
extends Control
## Reusable modal dialog presenting up to 4 choices for actions like sleeping or cooking.

signal choice_made(index: int)
signal cancelled

const COL_BG := Color("#101C2B")
const COL_PANEL := Color("#172638")
const COL_BORDER := Color("#435D78")
const COL_TEAL := Color("#68B8C4")
const COL_TEXT := Color("#E7F0FA")

@onready var _title_label: Label = %ChoiceTitleLabel
@onready var _buttons_vbox: VBoxContainer = %ChoiceButtonsVBox
@onready var _cancel_btn: Button = %ChoiceCancelButton

var _pause_pushed: bool = false


func _ready() -> void:
	if _cancel_btn != null:
		_cancel_btn.pressed.connect(cancel_dialog)
	visible = false


func open_choices(title: String, options: Array[String]) -> void:
	if _title_label != null:
		_title_label.text = title
	if _buttons_vbox != null:
		for ch: Node in _buttons_vbox.get_children():
			ch.queue_free()
		for i: int in range(options.size()):
			var opt_text: String = options[i]
			var btn: Button = Button.new()
			btn.custom_minimum_size = Vector2(0, 44)
			btn.text = opt_text
			var idx: int = i
			btn.pressed.connect(func() -> void:
				close_dialog()
				choice_made.emit(idx)
			)
			_buttons_vbox.add_child(btn)

	visible = true
	if not _pause_pushed and TimeSystem != null:
		TimeSystem.push_pause(&"choice_panel")
		_pause_pushed = true


func cancel_dialog() -> void:
	close_dialog()
	cancelled.emit()


func close_dialog() -> void:
	visible = false
	if _pause_pushed and TimeSystem != null:
		TimeSystem.pop_pause(&"choice_panel")
		_pause_pushed = false
