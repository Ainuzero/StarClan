class_name MaintenanceHandler
extends RefCounted
## Opens MaintenancePanel for fuel, oxygen, or hull servicing.


static func execute(target_id: StringName, parent_node: Node) -> void:
	var maint_res: PackedScene = load("res://scenes/ui/maintenance_panel.tscn") as PackedScene
	if maint_res == null:
		return
	var panel: MaintenancePanel = maint_res.instantiate() as MaintenancePanel
	parent_node.add_child(panel)
	panel.open_panel()
	panel.panel_closed.connect(func() -> void: panel.queue_free())
