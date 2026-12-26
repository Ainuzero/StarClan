extends Node
# SceneRouter: func goto_scene(path) -> void (change_scene_to_file dgn pengaman: path tak ada -> push_error).
# Konstanta path: BOOT, MENU, GAME.

const BOOT: String = "res://scenes/boot/boot.tscn"
const MENU: String = "res://scenes/menu/main_menu.tscn"
const GAME: String = "res://scenes/game/game_root.tscn"
const VISUAL_TEST: String = "res://scenes/debug/visual_test.tscn"


func goto_scene(path: String) -> void:
	if not ResourceLoader.exists(path) and not FileAccess.file_exists(path):
		push_error("SceneRouter: scene tak ada: " + path)
		return
	get_tree().change_scene_to_file(path)


func go_to_room(room_id: StringName, spawn_id: StringName) -> void:
	var ship_world: Node = get_tree().get_first_node_in_group("ship_world")
	if ship_world != null and ship_world.has_method("enter_room"):
		ship_world.enter_room(room_id, spawn_id)
	else:
		push_error("SceneRouter: ShipWorld tidak ditemukan di grup ship_world")

