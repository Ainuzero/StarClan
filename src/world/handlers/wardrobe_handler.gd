class_name WardrobeHandler
extends RefCounted
## Handler aksi "lemari" di kamar Ryu untuk membuka menu Wardrobe & kustomisasi LPC.

const WARDROBE_SCRIPT_PATH: String = "res://src/ui/panels/wardrobe_panel.gd"


static func execute(_target_id: StringName, caller_node: Node) -> void:
	if caller_node == null:
		return
	var root: Node = caller_node.get_tree().root if caller_node.get_tree() != null else caller_node
	var existing: Node = root.get_node_or_null("WardrobePanel")
	if existing != null:
		if existing.has_method("open"):
			existing.call("open")
		else:
			existing.set("visible", true)
		return

	if not ResourceLoader.exists(WARDROBE_SCRIPT_PATH):
		if EventBus != null:
			EventBus.toast_requested.emit("ui.action.pending", ["lemari"])
		return

	var script_res: Script = load(WARDROBE_SCRIPT_PATH) as Script
	if script_res == null:
		return
	var panel: Node = script_res.new() as Node
	if panel == null:
		return
	panel.name = "WardrobePanel"
	root.add_child(panel)
	if panel.has_method("open"):
		panel.call("open")
