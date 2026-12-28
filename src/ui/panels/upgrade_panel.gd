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

	var catalog: Dictionary = ShipUpgradeService.get_catalog()
	var flags: FlagStore = GameState.get_system(&"flags") as FlagStore
	if flags == null:
		return
	if not flags.has_flag(&"credits_initialized"):
		flags.set_flag(&"credits_initialized")
		flags.add_counter(&"credits", 500)
	var credits: int = flags.get_counter(&"credits")

	for u_id_raw: String in catalog:
		var u_id: StringName = StringName(u_id_raw)
		var def: Dictionary = catalog[u_id_raw] as Dictionary
		var lvl: int = upgrades.get_level(u_id)
		var max_l: int = int(def.get("max_level", 1))
		var row: HBoxContainer = HBoxContainer.new()
		var lbl: Label = Label.new()
		lbl.size_flags_horizontal = 3
		lbl.text = Loc.t("upgrade.level").format([Loc.t(str(def.get("name_key", ""))), lvl, max_l])
		row.add_child(lbl)

		var btn: Button = Button.new()
		btn.text = Loc.t("upgrade.action") if lvl < max_l else Loc.t("upgrade.max")
		btn.disabled = lvl >= max_l
		btn.pressed.connect(_apply_upgrade.bind(u_id, upgrades, cargo, credits, flags))
		row.add_child(btn)
		_list_box.add_child(row)


func _apply_upgrade(
	upgrade_id: StringName,
	upgrades: ShipUpgrades,
	cargo: CargoGrid,
	credits: int,
	flags: FlagStore
) -> void:
	var vitals: ShipVitals = GameState.get_system(&"vitals") as ShipVitals
	var result: Dictionary = ShipUpgradeService.apply_upgrade(
		upgrade_id, upgrades, cargo, credits, vitals, flags
	)
	if bool(result.get("ok", false)):
		refresh()
		return
	var reason: String = str(result.get("reason", "unknown_upgrade"))
	if EventBus != null:
		EventBus.toast_requested.emit("upgrade.reason." + reason, [])
