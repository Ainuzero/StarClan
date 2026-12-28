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
		_repair_btn.pressed.connect(_apply_maintenance.bind(&"hull", &"patch_lambung"))
	if _refill_o2_btn != null:
		_refill_o2_btn.pressed.connect(_apply_maintenance.bind(&"oxygen", &"tabung_oksigen"))
	if _refill_fuel_btn != null:
		_refill_fuel_btn.pressed.connect(_apply_maintenance.bind(&"fuel", &"sel_fuel_kecil"))
	visible = false


func _apply_maintenance(kind: StringName, item_id: StringName) -> void:
	var vitals: ShipVitals = GameState.get_system(&"vitals") as ShipVitals
	var cargo: CargoGrid = GameState.get_system(&"cargo") as CargoGrid
	var stats: PlayerStats = GameState.get_system(&"player_stats") as PlayerStats
	var result: Dictionary = MaintenanceService.apply(kind, item_id, 1, vitals, cargo, stats)
	if not bool(result.get("ok", false)):
		var reason: String = str(result.get("reason", "unknown_kind"))
		_status_label.text = Loc.t("maintenance.failed").format([
			Loc.t("maintenance.reason." + reason),
		])
		return
	refresh()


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
