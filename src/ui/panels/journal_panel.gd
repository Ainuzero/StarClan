class_name JournalPanel
extends Control
## Panel displaying unlocked lore fragments and journal entries.

signal panel_closed

@onready var _close_btn: Button = %CloseButton
@onready var _content_label: Label = %ContentLabel

var _pause_pushed: bool = false


func _ready() -> void:
	if _close_btn != null:
		_close_btn.pressed.connect(close_panel)
	visible = false


func open_panel() -> void:
	refresh()
	visible = true
	if not _pause_pushed and TimeSystem != null:
		TimeSystem.push_pause(&"panel")
		_pause_pushed = true


func close_panel() -> void:
	visible = false
	if _pause_pushed and TimeSystem != null:
		TimeSystem.pop_pause(&"panel")
		_pause_pushed = false
	panel_closed.emit()


func refresh() -> void:
	if _content_label == null:
		return
	var lore_log: LoreLog = GameState.get_system(&"lore_log") as LoreLog
	if lore_log == null:
		_content_label.text = "Lore log tidak tersedia."
		return
	var lines: Array[String] = []
	lines.append("=== JURNAL & LORE SABER ===")
	for fid: StringName in lore_log.unlocked_fragments():
		var fragment: Dictionary = DataDB.row(&"lore_fragments", fid)
		lines.append("\n[%s]" % Loc.t(str(fragment.get("title_key", String(fid)))))
		lines.append(Loc.t(str(fragment.get("text_key", ""))))
	if lines.size() == 1:
		lines.append("\nBelum ada fragmen lore yang terbuka. Kunjungi konsol hiburan atau lakukan rekreasi.")
	_content_label.text = "\n".join(lines)
