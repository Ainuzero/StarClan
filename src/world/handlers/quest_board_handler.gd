class_name QuestBoardHandler
extends RefCounted
## Handles quest board interactions to open QuestPanel.


static func execute(_target_id: StringName, parent_node: Node) -> void:
	var quest_res: PackedScene = load("res://scenes/ui/quest_panel.tscn") as PackedScene
	if quest_res == null:
		return
	var panel: QuestPanel = quest_res.instantiate() as QuestPanel
	parent_node.add_child(panel)
	panel.open_panel()
	panel.panel_closed.connect(func() -> void: panel.queue_free())
