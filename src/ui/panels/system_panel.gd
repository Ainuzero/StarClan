class_name SystemPanel
extends Control
## Displays planetary and station details of a star system.

signal panel_closed

@onready var _title_label: Label = %SystemTitle
@onready var _close_btn: Button = %CloseButton
@onready var _scan_btn: Button = %ScanButton
@onready var _planets_vbox: VBoxContainer = %PlanetsVBox
@onready var _station_label: Label = %StationLabel

var _system_id: StringName = &""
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


func open_system(sid: StringName) -> void:
	_system_id = sid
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
	if galaxy == null or _system_id.is_empty():
		return

	var s: StarSystemData = galaxy.system(_system_id)
	if s == null:
		return

	if _title_label != null:
		_title_label.text = "%s (Kelas %s)" % [s.name, s.star_class]

	if _station_label != null:
		if s.has_station:
			_station_label.text = "Stasiun Orbital: %s" % s.station_name
		else:
			_station_label.text = "Stasiun Orbital: Tidak ada stasiun aktif"

	if _planets_vbox != null:
		for ch: Node in _planets_vbox.get_children():
			ch.queue_free()

		var is_scanned: bool = (nav != null and nav.is_scanned(_system_id))
		for pl: PlanetData in s.planets:
			var card: PanelContainer = PanelContainer.new()
			var vbox: VBoxContainer = VBoxContainer.new()
			card.add_child(vbox)

			var name_lbl: Label = Label.new()
			name_lbl.text = "%s [%s] - Ukuran %d" % [pl.name, String(pl.biome), pl.size]
			vbox.add_child(name_lbl)

			var info_lbl: Label = Label.new()
			info_lbl.add_theme_font_size_override("font_size", 8)
			var land_str: String = "Bisa Mendarat" if pl.landable else "Gas (Tidak Bisa Mendarat)"
			var res_str: String = ""
			if is_scanned:
				var res_keys: Array = pl.resources.keys()
				res_str = " | Sumber Daya: " + ", ".join(res_keys) if not res_keys.is_empty() else ""
			info_lbl.text = "%s | Gravitasi: %.1fG | Bahaya: %.1f%s" % [
				land_str, pl.gravity, pl.radiation * 100.0, res_str
			]
			vbox.add_child(info_lbl)

			_planets_vbox.add_child(card)

		if s.planets.is_empty():
			var empty_lbl: Label = Label.new()
			empty_lbl.text = "Tidak ada planet terdeteksi di sekitar bintang ini."
			_planets_vbox.add_child(empty_lbl)


func _on_scan_pressed() -> void:
	if GameState == null or _system_id.is_empty():
		return
	var nav: NavState = GameState.get_system(&"nav") as NavState
	if nav != null:
		nav.mark_scanned(_system_id)
		if EventBus != null:
			EventBus.system_scanned.emit(_system_id)
			EventBus.toast_requested.emit("ui.event.radar_scanned", [])
		refresh()
