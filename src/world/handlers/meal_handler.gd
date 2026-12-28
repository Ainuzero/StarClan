class_name MealHandler
extends RefCounted
## Handles eating meals from cargo at the dining table or fridge snack grab.


static func execute(target_id: StringName, parent_node: Node) -> void:
	if String(target_id).contains("kulkas"):
		_grab_snack()
		return

	var meal_res: PackedScene = load("res://scenes/ui/meal_panel.tscn") as PackedScene
	if meal_res == null:
		return
	var panel: MealPanel = meal_res.instantiate() as MealPanel
	parent_node.add_child(panel)
	panel.open_panel()
	panel.panel_closed.connect(func() -> void: panel.queue_free())


static func _grab_snack() -> void:
	var cargo: CargoGrid = GameState.get_system(&"cargo") as CargoGrid
	var stats: PlayerStats = GameState.get_system(&"player_stats") as PlayerStats
	if cargo == null or stats == null:
		return

	# Find first food item
	var snack_id: StringName = &""
	for p: Dictionary in cargo.placements():
		var iid: StringName = p["item_id"] as StringName
		var def: ItemDef = cargo.get_item_def(iid)
		if def != null and def.category == &"food":
			snack_id = iid
			break

	if snack_id.is_empty():
		if EventBus != null:
			EventBus.toast_requested.emit("ui.meal.empty", [])
		return

	cargo.remove_item(snack_id, 1)
	stats.change(&"kenyang", 15.0)
	stats.change(&"stamina", 8.0)
	if TimeSystem != null:
		TimeSystem.advance_minutes(5)
	if EventBus != null:
		EventBus.toast_requested.emit("ui.event.eat_done", [])
