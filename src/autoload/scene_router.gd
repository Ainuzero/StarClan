extends Node
## Scene navigation router (Autoload without class_name).

const BOOT: String = "res://scenes/boot/boot.tscn"
const MENU: String = "res://scenes/menu/main_menu.tscn"
const GAME: String = "res://scenes/game/game_root.tscn"


func goto_scene(path: String, spawn_id: StringName = &"default") -> void:
	if not ResourceLoader.exists(path):
		push_error("SceneRouter: scene path does not exist: %s" % path)
		return
	if EventBus != null:
		EventBus.scene_change_requested.emit(StringName(path), spawn_id)
	get_tree().change_scene_to_file(path)


func go_to_boot() -> void:
	goto_scene(BOOT)


func go_to_menu() -> void:
	goto_scene(MENU)


func go_to_game() -> void:
	goto_scene(GAME)
