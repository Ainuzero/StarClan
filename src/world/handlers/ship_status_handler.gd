class_name ShipStatusHandler
extends RefCounted
## Opens ShipStatusPanel from cockpit status console.


static func execute(_target_id: StringName, parent_node: Node) -> void:
	var stat_res: PackedScene = load("res://scenes/ui/ship_status_panel.tscn") as PackedScene
	if stat_res == null:
		return
	var panel: ShipStatusPanel = stat_res.instantiate() as ShipStatusPanel
	parent_node.add_child(panel)
	panel.open_panel()
	panel.panel_closed.connect(func() -> void: panel.queue_free())
