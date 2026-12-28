class_name LoreLog
extends RefCounted
## Tracks unlocked lore fragments and journal notes (save key "lore_log").

var unlocked: Array[StringName] = []
var journal_notes: Array[Dictionary] = []


func unlocked_fragments() -> Array[StringName]:
	return unlocked.duplicate()


func unlock_next(all_fragment_ids: Array[StringName]) -> StringName:
	for fid: StringName in all_fragment_ids:
		if not unlocked.has(fid):
			unlocked.append(fid)
			if EventBus != null:
				EventBus.lore_unlocked.emit(fid)
			return fid
	return &""


func is_unlocked(fragment_id: StringName) -> bool:
	return unlocked.has(fragment_id)


func add_note(title_key: String, text_key: String, day: int) -> void:
	journal_notes.append({
		"title_key": title_key,
		"text_key": text_key,
		"day": day,
	})


func to_dict() -> Dictionary:
	var str_unlocked: Array[String] = []
	for u: StringName in unlocked:
		str_unlocked.append(String(u))
	return {
		"unlocked": str_unlocked,
		"journal_notes": journal_notes.duplicate(true),
	}


func from_dict(d: Dictionary) -> void:
	unlocked.clear()
	var raw_u: Variant = d.get("unlocked", [])
	if raw_u is Array:
		for e: Variant in (raw_u as Array):
			var sn: StringName = StringName(str(e))
			if not sn.is_empty():
				unlocked.append(sn)
	var raw_n: Variant = d.get("journal_notes", [])
	if raw_n is Array:
		journal_notes.clear()
		for n_v: Variant in (raw_n as Array):
			if n_v is Dictionary:
				journal_notes.append((n_v as Dictionary).duplicate(true))
