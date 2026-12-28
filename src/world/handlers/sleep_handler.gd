class_name SleepHandler
extends RefCounted
## Handles bed interaction ("tidur"), presenting ChoicePanel, running sleep transition, autosave, and DaySummaryPanel.


static func execute(_target_id: StringName, parent_node: Node) -> void:
	var choice_res: PackedScene = load("res://scenes/ui/choice_panel.tscn") as PackedScene
	if choice_res == null:
		return
	var choice: ChoicePanel = choice_res.instantiate() as ChoicePanel
	parent_node.add_child(choice)

	var options: Array[String] = ["Tidur sampai pagi", "Batal"]
	var period: int = TimeSystem.minute_of_day if TimeSystem != null else 360
	if period < 1140:
		options.insert(1, "Tidur siang 2 jam")

	choice.open_choices("Pilih Waktu Istirahat", options)
	choice.choice_made.connect(func(idx: int) -> void:
		choice.queue_free()
		_handle_choice(idx, parent_node)
	)
	choice.cancelled.connect(func() -> void:
		choice.queue_free()
	)


static func _handle_choice(idx: int, parent_node: Node) -> void:
	var stats: PlayerStats = GameState.get_system(&"player_stats") as PlayerStats
	if stats == null:
		return

	if idx == 0:
		# Sleep until morning (06:00 next day)
		var cur_min: int = TimeSystem.minute_of_day if TimeSystem != null else 360
		var mins_to_morning: int = ((1440 + 360) - cur_min) % 1440
		if mins_to_morning <= 0:
			mins_to_morning = 1440
		var hours: float = clampf(float(mins_to_morning) / 60.0, 3.0, 10.0)

		if TimeSystem != null:
			TimeSystem.advance_minutes(mins_to_morning)
		var stressed: bool = stats.get_stat(&"stres") >= 80.0
		var max_s: float = 85.0 if stressed else 100.0
		stats.change(&"stamina", clampi(int(hours * 12.0), 20, int(max_s)))
		stats.change(&"moral", 5.0)

		if SaveManager != null:
			SaveManager.autosave()

		if EventBus != null:
			EventBus.sleep_completed.emit(TimeSystem.day if TimeSystem != null else 1)

		var sum_res: PackedScene = load("res://scenes/ui/day_summary_panel.tscn") as PackedScene
		if sum_res != null:
			var sum_panel: DaySummaryPanel = sum_res.instantiate() as DaySummaryPanel
			parent_node.add_child(sum_panel)
			sum_panel.open_summary(TimeSystem.day if TimeSystem != null else 1, hours, false)
			sum_panel.summary_closed.connect(func() -> void: sum_panel.queue_free())

	elif idx == 1 and (TimeSystem != null and TimeSystem.minute_of_day < 1140):
		# Nap 2 hours (120 mins)
		if TimeSystem != null:
			TimeSystem.advance_minutes(120)
		stats.change(&"stamina", 25.0)
		stats.change(&"stres", -8.0)
		if EventBus != null:
			EventBus.toast_requested.emit("ui.event.sleep_done", [])
