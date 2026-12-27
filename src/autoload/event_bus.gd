extends Node
# EventBus: HANYA sinyal bertipe dari NAMING E-6. Tidak ada logika.
# Catatan: autoload skrip TIDAK boleh memakai class_name.

signal game_started(seed: int)
signal game_loaded(slot: int)
signal scene_change_requested(scene_id: StringName, spawn_id: StringName)
signal room_entered(room_id: StringName)
signal room_exited(room_id: StringName)
signal interaction_requested(action_id: StringName, target_id: StringName)
signal toast_requested(text_key: String, args: Array)
signal settings_changed(key: StringName)
signal ship_fast_traveled(from_room: StringName, to_room: StringName, door_count: int)
