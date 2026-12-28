class_name UpgradePanel
extends Control
## Panel for upgrading ship modules in Engine Room.

signal panel_closed

@onready var _close_btn: Button = %CloseButton
@onready var _list_box: VBoxContainer = %UpgradeListVBox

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
	if _list_box == null:
		return
	for ch: Node in _list_box.get_children():
		ch.queue_free()

	var upgrades: ShipUpgrades = GameState.get_system(&"ship_upgrades") as ShipUpgrades
	var cargo: CargoGrid = GameState.get_system(&"cargo") as CargoGrid
	if upgrades == null or cargo == null:
		return

	for u_id: StringName in upgrades.all_upgrade_ids():
		var lvl: int = upgrades.get_level(u_id)
		var max_l: int = upgrades.get_max_level(u_id)
		var row: HBoxContainer = HBoxContainer.new()
		var lbl: Label = Label.new()
		lbl.size_flags_horizontal = 3
		lbl.text = "%s (Lv %d/%d)" % [String(u_id), lvl, max_l]
		row.add_child(lbl)

		var btn: Button = Button.new()
		btn.text = "Tingkatkan" if lvl < max_l else "Maks"
		btn.disabled = lvl >= max_l
		btn.pressed.connect(func() -> void:
			var res: Dictionary = ShipUpgradeService.apply_upgrade(u_id, upgrades, cargo)
			if bool(res.get("ok", false)):
				refresh()
		)
		row.add_child(btn)
		_list_box.add_child(row)
