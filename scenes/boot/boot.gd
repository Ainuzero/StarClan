extends Control
## Starts a new playable ship session after autoload data has loaded.


func _ready() -> void:
	if GameState != null and not GameState.has_system(&"player_stats"):
		GameState.new_game(1)
	call_deferred("_open_ship")


func _open_ship() -> void:
	var result: Error = get_tree().change_scene_to_file("res://scenes/game/game_root.tscn")
	if result != OK:
		push_error("Boot: could not open game root scene (error %d)" % result)
