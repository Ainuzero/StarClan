class_name RadarHandler
extends RefCounted
## Handles radar console interactions to open RadarPanel.


static func execute(_target_id: StringName, parent_node: Node) -> void:
	var rad_res: PackedScene = load("res://scenes/ui/radar_panel.tscn") as PackedScene
	if rad_res == null:
		return
	var panel: RadarPanel = rad_res.instantiate() as RadarPanel
	parent_node.add_child(panel)
	panel.open_panel()
	panel.panel_closed.connect(func() -> void: panel.queue_free())
