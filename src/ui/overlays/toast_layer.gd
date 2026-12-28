class_name ToastLayer
extends CanvasLayer
## Heads-up display toast message overlay listening to EventBus.toast_requested.

const COL_BG := Color("#172638")
const COL_TEAL := Color("#68B8C4")
const COL_TEXT := Color("#E7F0FA")

@onready var _panel: PanelContainer = %ToastPanel
@onready var _label: Label = %ToastLabel

var _tween: Tween = null


func _ready() -> void:
	if _panel != null:
		_panel.visible = false
	if EventBus != null:
		EventBus.toast_requested.connect(show_toast)


func show_toast(text_key: String, args: Array = []) -> void:
    # lint:allow-untyped
	var msg: String = text_key
	if Loc != null:
		var tr: String = Loc.t(text_key, args)
		if not tr.begins_with("!"):
			msg = tr
	else:
		for i: int in range(args.size()):
			msg = msg.replace("{%d}" % i, str(args[i]))

	if _label == null or _panel == null:
		return
	_label.text = msg
	_panel.visible = true
	_panel.modulate = Color.WHITE

	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_interval(2.5)
	_tween.tween_property(_panel, "modulate:a", 0.0, 0.6)
	_tween.tween_callback(func() -> void:
		_panel.visible = false
		_panel.modulate = Color.WHITE
	)
