class_name QuestPanel
extends Control
## UI panel for the Quest Board with separate tabs for Main and Side quests.

signal panel_closed

@onready var _close_btn: Button = %CloseButton
@onready var _tab_main_btn: Button = %MainTabButton
@onready var _tab_side_btn: Button = %SideTabButton
@onready var _list_container: VBoxContainer = %QuestListContainer
@onready var _empty_label: Label = %EmptyLabel

var _current_tab: StringName = &"utama"
var _pause_pushed: bool = false


func _ready() -> void:
	visible = false
	if _close_btn != null:
		_close_btn.pressed.connect(close_panel)
	if _tab_main_btn != null:
		_tab_main_btn.pressed.connect(func() -> void: _switch_tab(&"utama"))
	if _tab_side_btn != null:
		_tab_side_btn.pressed.connect(func() -> void: _switch_tab(&"samping"))
	if EventBus != null and EventBus.has_signal("quest_updated"):
		EventBus.quest_updated.connect(func(_qid: StringName, _st: StringName) -> void: refresh())


func open_panel() -> void:
	visible = true
	if not _pause_pushed and TimeSystem != null:
		TimeSystem.push_pause(&"panel")
		_pause_pushed = true
	_switch_tab(&"utama")


func close_panel() -> void:
	visible = false
	if _pause_pushed and TimeSystem != null:
		TimeSystem.pop_pause(&"panel")
		_pause_pushed = false
	panel_closed.emit()


func _switch_tab(category: StringName) -> void:
	_current_tab = category
	if _tab_main_btn != null:
		_tab_main_btn.button_pressed = (category == &"utama")
	if _tab_side_btn != null:
		_tab_side_btn.button_pressed = (category == &"samping")
	refresh()


func refresh() -> void:
	if _list_container == null:
		return

	for child: Node in _list_container.get_children():
		child.queue_free()

	var quests: QuestLog = GameState.get_system(&"quests") as QuestLog
	if quests == null:
		if _empty_label != null:
			_empty_label.visible = true
		return

	# Auto advance active quests
	var host: GameNarrativeHost = GameNarrativeHost.new()
	quests.check_auto_advance(host)

	var count_rendered: int = 0
	for qid: Variant in quests.quest_defs.keys():
		var qdef: QuestDef = quests.quest_defs[qid] as QuestDef
		if qdef == null or qdef.category != _current_tab:
			continue

		var state: StringName = quests.get_quest_state(qdef.id)
		var item_card: PanelContainer = _create_quest_card(qdef, state, quests)
		_list_container.add_child(item_card)
		count_rendered += 1

	if _empty_label != null:
		_empty_label.visible = (count_rendered == 0)


func _create_quest_card(qdef: QuestDef, state: StringName, quests: QuestLog) -> PanelContainer:
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.theme_override_constants.separation = 4
	card.add_child(vbox)

	# Header (Title + Status badge)
	var hbox: HBoxContainer = HBoxContainer.new()
	vbox.add_child(hbox)

	var title_lbl: Label = Label.new()
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.text = Loc.t(qdef.title_key)
	hbox.add_child(title_lbl)

	var status_lbl: Label = Label.new()
	var st_key: String = "ui.quest.status.not_started"
	if state == &"active":
		st_key = "ui.quest.status.active"
	elif state == &"done":
		st_key = "ui.quest.status.done"
	status_lbl.text = "[%s]" % Loc.t(st_key)
	hbox.add_child(status_lbl)

	# Description
	var desc_lbl: Label = Label.new()
	desc_lbl.text = Loc.t(qdef.desc_key)
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(desc_lbl)

	# Steps
	var cur_step: int = quests.get_step_index(qdef.id) if state == &"active" else (qdef.step_count() if state == &"done" else 0)
	var step_prog: Label = Label.new()
	step_prog.text = Loc.t("ui.quest.step_fmt", [mini(cur_step + 1, qdef.step_count()), qdef.step_count()])
	vbox.add_child(step_prog)

	for s_idx: int in range(qdef.steps.size()):
		var s_data: Dictionary = qdef.steps[s_idx]
		var step_lbl: Label = Label.new()
		var is_done: bool = (state == &"done") or (state == &"active" and s_idx < cur_step)
		var is_active: bool = (state == &"active" and s_idx == cur_step)
		var prefix: String = "[V] " if is_done else ("[*] " if is_active else "[ ] ")
		step_lbl.text = prefix + Loc.t(str(s_data.get("text_key", "")))
		step_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(step_lbl)

	# Rewards
	if not qdef.rewards.is_empty():
		var rew_lbl: Label = Label.new()
		rew_lbl.text = Loc.t("ui.quest.rewards_header") + " " + ", ".join(qdef.rewards)
		vbox.add_child(rew_lbl)

	return card
