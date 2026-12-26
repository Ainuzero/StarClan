extends Node
# SaveManager (dasar): const SAVE_VERSION: int = 1.
#   save_slot(slot) -> bool (tulis atomik: .tmp lalu rename ke user://saves/slot_N.json,
#     isi {"version","saved_at","game": GameState.to_dict()})
#   load_slot(slot) -> bool; slot_exists(slot) -> bool; delete_slot(slot) -> void.
# Migrasi/autosave/UI dikerjakan Fase 19.

const SAVE_VERSION: int = 1
const SAVE_DIR: String = "user://saves"


<<<<<<< HEAD
func slot_path(slot: int) -> String:
=======
func _slot_path(slot: int) -> String:
>>>>>>> origin2/main
	return "%s/slot_%d.json" % [SAVE_DIR, slot]


func save_slot(slot: int) -> bool:
	var dir := DirAccess.open(SAVE_DIR)
	if dir == null:
		if DirAccess.make_dir_recursive_absolute(SAVE_DIR) != OK:
			push_error("SaveManager: tidak bisa buat folder " + SAVE_DIR)
			return false

	var payload := {
		"version": SAVE_VERSION,
		"saved_at": Time.get_datetime_string_from_system(true),
		"game": GameState.to_dict(),
	}
<<<<<<< HEAD
	var tmp := slot_path(slot) + ".tmp"
=======
	var tmp := _slot_path(slot) + ".tmp"
>>>>>>> origin2/main
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: tidak bisa tulis " + tmp)
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()

<<<<<<< HEAD
	if DirAccess.rename_absolute(tmp, slot_path(slot)) != OK:
=======
	if DirAccess.rename_absolute(tmp, _slot_path(slot)) != OK:
>>>>>>> origin2/main
		push_error("SaveManager: gagal rename ke slot " + str(slot))
		return false
	return true


func load_slot(slot: int) -> bool:
<<<<<<< HEAD
	var path := slot_path(slot)
=======
	var path := _slot_path(slot)
>>>>>>> origin2/main
	if not FileAccess.file_exists(path):
		push_error("SaveManager: slot tidak ada: " + path)
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("SaveManager: tidak bisa buka " + path)
		return false
	var parser: JSON = JSON.new()
	if parser.parse(file.get_as_text()) != OK or not (parser.data is Dictionary):
		push_warning("SaveManager: slot rusak: " + path)
		return false
	var parsed: Dictionary = parser.data as Dictionary
	if int(parsed.get("version", 0)) != SAVE_VERSION:
		push_warning("SaveManager: versi slot %s != SAVE_VERSION %s (diperluas di Fase 19)" % [str(parsed.get("version")), str(SAVE_VERSION)])
	if parsed.has("game"):
		GameState.from_dict(parsed["game"])
		return true
	push_error("SaveManager: slot tanpa 'game': " + path)
	return false


func slot_exists(slot: int) -> bool:
<<<<<<< HEAD
	return FileAccess.file_exists(slot_path(slot))


func delete_slot(slot: int) -> void:
	var path := slot_path(slot)
=======
	return FileAccess.file_exists(_slot_path(slot))


func delete_slot(slot: int) -> void:
	var path := _slot_path(slot)
>>>>>>> origin2/main
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
