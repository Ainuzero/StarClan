class_name EventPanel
extends Control
## UI panel displaying branching narrative events with typewriter text, direct risk percentages, and choice selection.

signal panel_closed

@onready var _title_label: Label = %TitleLabel
@onready var _speaker_label: Label = %SpeakerLabel
@onready var _content_label: Label = %ContentLabel
@onready var _choices_container: VBoxContainer = %ChoicesContainer
@onready var _skip_btn: Button = %SkipButton

var session: NarrativeSession = null
var _pause_pushed: bool = false
var _full_text: String = ""
var _visible_chars: int = 0
var _is_typing: bool = false
var _char_interval: float = 0.025
var _typewriter_timer: float = 0.0


func _ready() -> void:
	visible = false
	if _skip_btn != null:
		_skip_btn.pressed.connect(skip_typewriter)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		if _is_typing:
			skip_typewriter()


func _process(delta: float) -> void:
	if not _is_typing:
		return

	_typewriter_timer += delta
	while _typewriter_timer >= _char_interval and _visible_chars < _full_text.length():
		_typewriter_timer -= _char_interval
		_visible_chars += 1

	if _content_label != null:
		_content_label.visible_characters = _visible_chars

	if _visible_chars >= _full_text.length():
		_finish_typing()


func open_event(ev_def: EventDef, host: NarrativeHost = null, rng: SeededRng = null) -> void:
	var h: NarrativeHost = host if host != null else GameNarrativeHost.new()
	var r: SeededRng = rng if rng != null else GameState.get_system(&"rng") as SeededRng
	if r == null:
		r = SeededRng.new(1)

	session = NarrativeEngine.start(ev_def, h, r)
	if not _pause_pushed and TimeSystem != null:
		TimeSystem.push_pause(&"event")
		_pause_pushed = true

	if EventBus != null and session != null and session.event_def != null:
		EventBus.event_started.emit(session.event_def.id)

	visible = true
	_render_node()


func _render_node() -> void:
	if session == null:
		close_panel()
		return

	var node: Dictionary = session.current_node()
	if node.is_empty():
		close_panel()
		return

	# Title
	if _title_label != null and session.event_def != null:
		_title_label.text = Loc.t(session.event_def.title_key)

	# Speaker
	var spk: String = str(node.get("speaker", ""))
	if _speaker_label != null:
		if spk.is_empty():
			_speaker_label.visible = false
		else:
			_speaker_label.visible = true
			_speaker_label.text = spk

	# Content text with typewriter
	var text_key: String = str(node.get("text_key", ""))
	_full_text = Loc.t(text_key)
	_visible_chars = 0
	_typewriter_timer = 0.0
	_is_typing = true

	if _content_label != null:
		_content_label.text = _full_text
		_content_label.visible_characters = 0

	if _skip_btn != null:
		_skip_btn.visible = true

	# Clear previous choices
	_clear_choices()


func skip_typewriter() -> void:
	if not _is_typing:
		return
	_visible_chars = _full_text.length()
	if _content_label != null:
		_content_label.visible_characters = _visible_chars
	_finish_typing()


func _finish_typing() -> void:
	_is_typing = false
	if _skip_btn != null:
		_skip_btn.visible = false
	_populate_choices()


func _clear_choices() -> void:
	if _choices_container == null:
		return
	for child: Node in _choices_container.get_children():
		child.queue_free()


func _populate_choices() -> void:
	if _choices_container == null or session == null:
		return

	var choices: Array[Dictionary] = session.visible_choices()
	for c_dict: Dictionary in choices:
		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(0, 48)
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		var label_txt: String = Loc.t(str(c_dict.get("text_key", "")))
		var risk_val: Variant = c_dict.get("risk", null)
		if risk_val is Dictionary:
			var success_pct: int = int(float((risk_val as Dictionary).get("success", 0.5)) * 100.0)
			label_txt += "  [%s]" % Loc.t("ui.event.chance_fmt", [success_pct])

		btn.text = label_txt
		var available: bool = bool(c_dict.get("available", true))
		btn.disabled = not available

		var c_idx: int = int(c_dict.get("choice_index", 0))
		btn.pressed.connect(func() -> void: _on_choice_pressed(c_idx))
		_choices_container.add_child(btn)


func _on_choice_pressed(choice_idx: int) -> void:
	if session == null or _is_typing:
		return

	var result: Dictionary = session.choose(choice_idx)
	var applied: Array = result.get("effects_applied", []) as Array
	if not applied.is_empty():
		var toast_lines: Array[String] = []
		for eff: Variant in applied:
			if eff is Dictionary:
				var e_d: Dictionary = eff as Dictionary
				var raw: String = str(e_d.get("raw", ""))
				toast_lines.append(raw)
		if EventBus != null and not toast_lines.is_empty():
			EventBus.toast_effects.emit(toast_lines)

	if bool(result.get("finished", false)):
		_finish_event(result.get("outcome", &"neutral") as StringName)
	else:
		_render_node()


func _finish_event(outcome: StringName) -> void:
	if session != null and session.event_def != null:
		var ev_id: StringName = session.event_def.id
		var narrative_sys: NarrativeState = GameState.get_system(&"narrative") as NarrativeState
		if narrative_sys != null and narrative_sys.tracker != null:
			if outcome == &"negative":
				narrative_sys.tracker.record(true)
			elif outcome == &"positive":
				narrative_sys.tracker.record(false)

		if EventBus != null:
			EventBus.event_finished.emit(ev_id, outcome)

	close_panel()


func close_panel() -> void:
	visible = false
	if _pause_pushed and TimeSystem != null:
		TimeSystem.pop_pause(&"event")
		_pause_pushed = false
	panel_closed.emit()
	queue_free()
