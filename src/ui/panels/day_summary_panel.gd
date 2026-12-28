class_name DaySummaryPanel
extends Control
## Displays morning summary after sleeping (vitals, stats, rescue debt, new day).

signal summary_closed

const COL_BG := Color("#101C2B")
const COL_PANEL := Color("#172638")
const COL_BORDER := Color("#435D78")
const COL_GOLD := Color("#FFD94D")
const COL_TEXT := Color("#E7F0FA")

@onready var _title_label: Label = %SummaryTitleLabel
@onready var _content_label: Label = %SummaryContentLabel
@onready var _ok_btn: Button = %SummaryOkButton

var _pause_pushed: bool = false


func _ready() -> void:
	if _ok_btn != null:
		_ok_btn.pressed.connect(close_summary)
	visible = false


func open_summary(day: int, hours: float, collapsed: bool) -> void:
	if _title_label != null:
		_title_label.text = _tr("ui.hud.day_full", "Hari %d", [day])
	if _content_label != null:
		var notes: Array[String] = []
		notes.append("Tidur nyenyak: %.1f jam." % hours)
		if collapsed:
			notes.append("Ryu sempat pingsan semalam karena kelelahan.")
		notes.append("Kondisi Ryu & Saber berhasil disimpan otomatis.")
		_content_label.text = "\n\n".join(notes)

	visible = true
	if not _pause_pushed and TimeSystem != null:
		TimeSystem.push_pause(&"day_summary")
		_pause_pushed = true


func close_summary() -> void:
	visible = false
	if _pause_pushed and TimeSystem != null:
		TimeSystem.pop_pause(&"day_summary")
		_pause_pushed = false
	summary_closed.emit()


func _tr(key: String, fallback: String, args: Array = []) -> String:
	if Loc != null:
		var res: String = Loc.t(key, args)
		if not res.begins_with("!"):
			return res
	var out: String = fallback
	for i: int in range(args.size()):
		out = out.replace("{%d}" % i, str(args[i]))
	return out
