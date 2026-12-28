class_name NavigationHandler
extends RefCounted
## Handles navigation console and pilot chair interactions to open StarMapPanel.


static func execute(_target_id: StringName, parent_node: Node) -> void:
	var map_res: PackedScene = load("res://scenes/ui/star_map_panel.tscn") as PackedScene
	if map_res == null:
		return
	var panel: StarMapPanel = map_res.instantiate() as StarMapPanel
	parent_node.add_child(panel)
	panel.open_panel()
	panel.panel_closed.connect(func() -> void: panel.queue_free())
