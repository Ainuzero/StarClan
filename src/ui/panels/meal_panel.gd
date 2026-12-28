class_name MealPanel
extends Control
## Panel for selecting and eating meals from inventory.

signal panel_closed

@onready var _close_btn: Button = %CloseButton
@onready var _meal_list_box: VBoxContainer = %MealListVBox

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
	if _meal_list_box == null:
		return
	for ch: Node in _meal_list_box.get_children():
		ch.queue_free()

	var cargo: CargoGrid = GameState.get_system(&"cargo") as CargoGrid
	var vitals: ShipVitals = GameState.get_system(&"vitals") as ShipVitals
	var stats: PlayerStats = GameState.get_system(&"player_stats") as PlayerStats
	if cargo == null:
		return

	for p: Dictionary in cargo.placements():
		var item_id: StringName = p["item_id"] as StringName
		var def: ItemDef = cargo.get_item_def(item_id)
		if def != null and (def.category == &"meal" or def.category == &"food"):
			var btn: Button = Button.new()
			btn.custom_minimum_size = Vector2(0, 36)
			btn.text = "Makan: %s (x%d)" % [String(item_id), int(p["qty"])]
			var pid: int = int(p["id"])
			btn.pressed.connect(func() -> void:
				CargoRuntime.use_placement(cargo, pid, vitals, stats)
				EventBus.meal_eaten.emit(item_id, [])
				refresh()
			)
			_meal_list_box.add_child(btn)
