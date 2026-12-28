class_name MaintenancePanel
extends Control
## Panel for ship maintenance (Hull repair, Oxygen/Fuel refill).

signal panel_closed

@onready var _close_btn: Button = %CloseButton
@onready var _repair_btn: Button = %RepairHullButton
@onready var _refill_o2_btn: Button = %RefillO2Button
@onready var _refill_fuel_btn: Button = %RefillFuelButton
@onready var _status_label: Label = %StatusLabel

var _pause_pushed: bool = false


func _ready() -> void:
	if _close_btn != null:
		_close_btn.pressed.connect(close_panel)
	if _repair_btn != null:
		_repair_btn.pressed.connect(func() -> void:
			var vitals: ShipVitals = GameState.get_system(&"vitals") as ShipVitals
			var cargo: CargoGrid = GameState.get_system(&"cargo") as CargoGrid
			MaintenanceService.repair_hull(vitals, cargo)
			refresh()
		)
	if _refill_o2_btn != null:
		_refill_o2_btn.pressed.connect(func() -> void:
			var vitals: ShipVitals = GameState.get_system(&"vitals") as ShipVitals
			var cargo: CargoGrid = GameState.get_system(&"cargo") as CargoGrid
			MaintenanceService.refill_oxygen(vitals, cargo)
			refresh()
		)
	if _refill_fuel_btn != null:
		_refill_fuel_btn.pressed.connect(func() -> void:
			var vitals: ShipVitals = GameState.get_system(&"vitals") as ShipVitals
			var cargo: CargoGrid = GameState.get_system(&"cargo") as CargoGrid
			MaintenanceService.refill_fuel(vitals, cargo)
			refresh()
		)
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
	if _status_label == null:
		return
	var vitals: ShipVitals = GameState.get_system(&"vitals") as ShipVitals
	if vitals == null:
		return
	_status_label.text = "Hull: %.1f/%.1f\nO2: %.1f/%.1f\nFuel: %.1f/%.1f" % [
		vitals.get_vital("hull"), vitals.get_max("hull"),
		vitals.get_vital("oxygen"), vitals.get_max("oxygen"),
		vitals.get_vital("fuel"), vitals.get_max("fuel")
	]
