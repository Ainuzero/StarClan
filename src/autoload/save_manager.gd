extends Node
## Save & load slot manager writing atomic JSON slot saves to user://saves/slot_01.json (Autoload without class_name).

const SAVE_VERSION: int = 1
const SLOT_DIR: String = "user://saves"


func slot_path(slot: int) -> String:
	return "%s/slot_%02d.json" % [SLOT_DIR, maxi(0, slot)]


func slot_exists(slot: int) -> bool:
	return FileAccess.file_exists(slot_path(slot))


func autosave() -> bool:
	var enabled: bool = true
	if Settings != null:
		enabled = bool(Settings.get_value(&"autosave", true))
	if not enabled:
		return false
	return save_slot(0)


func save_slot(slot: int) -> bool:
	var da: DirAccess = DirAccess.open("user://")
	if da != null and not da.dir_exists("saves"):
		da.make_dir("saves")

	var path: String = slot_path(slot)
	var tmp_path: String = path + ".tmp"
	var payload: Dictionary = {
		"version": SAVE_VERSION,
		"saved_at": int(Time.get_unix_time_from_system()),
		"game": GameState.to_dict() if GameState != null else {},
	}

	var f: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		push_error("SaveManager: failed to open temp save file %s" % tmp_path)
		return false
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()

	var err: Error = DirAccess.rename_absolute(tmp_path, path)
	if err != OK:
		push_error("SaveManager: failed to rename temp save file to %s (error %d)" % [path, err])
		return false

	if EventBus != null:
		EventBus.game_loaded.emit(slot)
	return true


func load_slot(slot: int) -> bool:
	var path: String = slot_path(slot)
	if not FileAccess.file_exists(path):
		return false
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var raw: String = f.get_as_text()
	f.close()

	var parsed: Variant = JSON.parse_string(raw)
	if not (parsed is Dictionary):
		push_error("SaveManager: invalid JSON in save slot %d" % slot)
		return false

	var dict: Dictionary = parsed as Dictionary
	var game_data: Dictionary = dict.get("game", {}) as Dictionary
	if GameState != null:
		GameState.from_dict(game_data)

	if EventBus != null:
		EventBus.game_loaded.emit(slot)
	return true


func delete_slot(slot: int) -> void:
	var path: String = slot_path(slot)
	if FileAccess.file_exists(path):
		var da: DirAccess = DirAccess.open(SLOT_DIR)
		if da != null:
			da.remove(path.get_file())
