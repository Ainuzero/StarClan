extends Node
# SceneRouter: func goto_scene(path) -> void (change_scene_to_file dgn pengaman: path tak ada -> push_error).
# Konstanta path: BOOT, MENU, GAME.

const BOOT: String = "res://scenes/boot/boot.tscn"
const MENU: String = "res://scenes/menu/main_menu.tscn"
const GAME: String = "res://scenes/game/game_root.tscn"


func goto_scene(path: String) -> void:
	if not FileAccess.file_exists(path):
		push_error("SceneRouter: scene tak ada: " + path)
		return
	change_scene_to_file(path)
