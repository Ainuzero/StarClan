class_name RadarPanel
extends Control
## Radar console for scanning neighbor systems and identifying orbital contacts.

signal panel_closed

@onready var _close_btn: Button = %CloseButton
@onready var _scan_btn: Button = %ScanButton
@onready var _contacts_vbox: VBoxContainer = %ContactsVBox

var _pause_pushed: bool = false


func _ready() -> void:
	if _close_btn != null:
		_close_btn.pressed.connect(close_panel)
	if _scan_btn != null:
		_scan_btn.pressed.connect(_on_scan_pressed)
	visible = false


func _exit_tree() -> void:
	if _pause_pushed and TimeSystem != null:
		TimeSystem.pop_pause(&"panel")
		_pause_pushed = false


func open_panel() -> void:
	visible = true
	if not _pause_pushed and TimeSystem != null:
		TimeSystem.push_pause(&"panel")
		_pause_pushed = true
	refresh()


func close_panel() -> void:
	visible = false
	if _pause_pushed and TimeSystem != null:
		TimeSystem.pop_pause(&"panel")
		_pause_pushed = false
	panel_closed.emit()


func refresh() -> void:
	if GameState == null:
		return
	var galaxy: GalaxyData = GameState.get_system(&"galaxy") as GalaxyData
	var nav: NavState = GameState.get_system(&"nav") as NavState
	if galaxy == null or nav == null:
		return

	if _contacts_vbox != null:
		for ch: Node in _contacts_vbox.get_children():
			ch.queue_free()

		var neighbors: Array[StringName] = galaxy.neighbors(nav.current_system)
		for n_id: StringName in neighbors:
			var s: StarSystemData = galaxy.system(n_id)
			if s == null:
				continue

			var card: PanelContainer = PanelContainer.new()
			var vbox: VBoxContainer = VBoxContainer.new()
			card.add_child(vbox)

			var is_scanned: bool = nav.is_scanned(n_id)
			var dist: float = galaxy.lane_length(nav.current_system, n_id)

			var title_lbl: Label = Label.new()
			title_lbl.text = "%s (Jarak: %.1f LY) [%s]" % [
				s.name if is_scanned else "???",
				dist,
				"Terpindai" if is_scanned else "Belum Dipindai"
			]
			vbox.add_child(title_lbl)

			if is_scanned:
				var detail_lbl: Label = Label.new()
				detail_lbl.add_theme_font_size_override("font_size", 8)
				var st_str: String = "Stasiun: " + s.station_name if s.has_station else "Tanpa Stasiun"
				var anom_str: String = " | Anomali: " + String(s.anomaly) if not s.anomaly.is_empty() else ""
				detail_lbl.text = "%s%s | Planet: %d" % [st_str, anom_str, s.planets.size()]
				vbox.add_child(detail_lbl)

			_contacts_vbox.add_child(card)

		if neighbors.is_empty():
			var empty_lbl: Label = Label.new()
			empty_lbl.text = "Tidak ada sinyal hiperruang terdeteksi di sekitar sistem."
			_contacts_vbox.add_child(empty_lbl)


func _on_scan_pressed() -> void:
	if GameState == null:
		return
	var galaxy: GalaxyData = GameState.get_system(&"galaxy") as GalaxyData
	var nav: NavState = GameState.get_system(&"nav") as NavState
	var stats: PlayerStats = GameState.get_system(&"player_stats") as PlayerStats

	if stats != null:
		stats.change(&"stamina", -1.0)
	if TimeSystem != null:
		TimeSystem.advance_minutes(5)

	if galaxy != null and nav != null:
		var neighbors: Array[StringName] = galaxy.neighbors(nav.current_system)
		for n_id: StringName in neighbors:
			nav.mark_scanned(n_id)
			if EventBus != null:
				EventBus.system_scanned.emit(n_id)

	if EventBus != null:
		EventBus.toast_requested.emit("ui.event.radar_scanned", [])

	refresh()
