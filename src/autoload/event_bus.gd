extends Node
## Global typed signal bus (Autoload without class_name).

signal game_started(seed: int)
signal game_loaded(slot: int)
signal scene_change_requested(scene_id: StringName, spawn_id: StringName)
signal room_entered(room_id: StringName)
signal room_exited(room_id: StringName)
signal interaction_requested(action_id: StringName, target_id: StringName)
signal toast_requested(text_key: String, args: Array)
signal settings_changed(key: StringName)
signal ship_fast_traveled(from_room: StringName, to_room: StringName, door_count: int)

# Fase 06
signal cargo_changed(delta: Dictionary)
signal item_used(item_id: StringName, result: Dictionary)
signal item_crafted(recipe_id: StringName, qty: int)

# Fase 07
signal sleep_completed(day: int)
signal meal_eaten(item_id: StringName, companions: Array)
signal maintenance_done(kind: StringName, amount: float)
signal upgrade_applied(upgrade_id: StringName, level: int)
signal lore_unlocked(fragment_id: StringName)

# Fase 08A
signal system_arrived(system_id: StringName, first_visit: bool)
signal jump_completed(from_id: StringName, to_id: StringName)
signal system_scanned(system_id: StringName)

# Fase 08B
signal event_started(event_id: StringName)
signal event_finished(event_id: StringName, outcome: StringName)
signal quest_updated(quest_id: StringName, state: StringName)
signal toast_effects(lines: Array)

