class_name WardrobeHandler
extends RefCounted
## Handler aksi "lemari" di kamar Ryu untuk membuka menu Wardrobe & kustomisasi LPC.

const WARDROBE_SCRIPT_PATH: String = "res://src/ui/panels/wardrobe_panel.gd"


static func execute(_target_id: StringName, caller_node: Node) -> void:
	if caller_node == null or caller_node.get_tree() == null:
		return
	var tree: SceneTree = caller_node.get_tree()
	var root: Node = tree.root
	var ryu: Ryu = _find_player(tree)
	if ryu == null:
		if EventBus != null:
			EventBus.toast_requested.emit("Karakter Ryu belum siap.", [])
		return

	var existing: Node = root.get_node_or_null("WardrobePanel")
	if existing != null:
		existing.queue_free()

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
	panel.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(panel)
	if panel.has_method("open_for"):
		panel.call("open_for", ryu)


static func _find_player(tree: SceneTree) -> Ryu:
	var tagged: Node = tree.get_first_node_in_group("player")
	if tagged is Ryu:
		return tagged as Ryu
	var world: Node = tree.get_first_node_in_group("ship_world")
	if world != null:
		var node: Node = world.get_node_or_null("Ryu")
		if node is Ryu:
			return node as Ryu
	return null
