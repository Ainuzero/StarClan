class_name ShipStatusPanel
extends Control
## Displays ship status, vitals, and rescue debt.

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
	var lines: Array[String] = []
	lines.append("=== STATUS KAPAL SABER ===")
	if GameState != null:
		var vitals: ShipVitals = GameState.get_system(&"vitals") as ShipVitals
		if vitals != null:
			lines.append("Hull (Lambung): %.1f / %.1f" % [vitals.get_vital("hull"), vitals.get_max("hull")])
			lines.append("Oxygen (O2): %.1f / %.1f" % [vitals.get_vital("oxygen"), vitals.get_max("oxygen")])
			lines.append("Fuel (Bahan Bakar): %.1f / %.1f" % [vitals.get_vital("fuel"), vitals.get_max("fuel")])
			lines.append("Rescue Debt (Utang Penyelamatan): %d CR" % int(vitals.rescue_debt))
		var upgrades: ShipUpgrades = GameState.get_system(&"ship_upgrades") as ShipUpgrades
		if upgrades != null:
			lines.append("\nModul Terpasang:")
			for u_id: StringName in upgrades.installed_upgrades():
				lines.append("- %s (Lv %d)" % [String(u_id), upgrades.get_level(u_id)])
	_content_label.text = "\n".join(lines)
