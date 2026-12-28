class_name CookingHandler
extends RefCounted
## Opens CraftingPanel filtered to station kompor for cooking meals.


static func execute(_target_id: StringName, parent_node: Node) -> void:
	var bag_res: PackedScene = load("res://scenes/ui/cargo_panel.tscn") as PackedScene
	if bag_res == null:
		return
	var panel: CargoPanel = bag_res.instantiate() as CargoPanel
	parent_node.add_child(panel)
	panel.open_panel(true, &"kompor")
	panel.panel_closed.connect(func() -> void: panel.queue_free())
