class_name UpgradeHandler
extends RefCounted
## Opens UpgradePanel at the upgrade bench in the engine room.


static func execute(_target_id: StringName, parent_node: Node) -> void:
	var up_res: PackedScene = load("res://scenes/ui/upgrade_panel.tscn") as PackedScene
	if up_res == null:
		return
	var panel: UpgradePanel = up_res.instantiate() as UpgradePanel
	parent_node.add_child(panel)
	panel.open_panel()
	panel.panel_closed.connect(func() -> void: panel.queue_free())
