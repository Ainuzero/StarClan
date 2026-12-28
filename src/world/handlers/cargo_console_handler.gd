class_name CargoConsoleHandler
extends RefCounted
## Opens full CargoPanel for cargo storage console interaction.


static func execute(_target_id: StringName, parent_node: Node) -> void:
	var bag_res: PackedScene = load("res://scenes/ui/cargo_panel.tscn") as PackedScene
	if bag_res == null:
		return
	var panel: CargoPanel = bag_res.instantiate() as CargoPanel
	parent_node.add_child(panel)
	panel.open_panel(false)
	panel.panel_closed.connect(func() -> void: panel.queue_free())
