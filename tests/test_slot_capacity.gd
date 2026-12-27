extends TestCase
# S5: total kapasitas slot per aktivitas harus >= minimum.
# Minimum: tidur 4, makan 5, mandi 2, kerja 8, santai 5, rapat 6.

const MIN_CAPACITY: Dictionary = {
	"tidur": 4,
	"makan": 5,
	"mandi": 2,
	"kerja": 8,
	"santai": 5,
	"rapat": 6,
}

const ROOM_FILES: Array[String] = [
	"kokpit", "ruang_tengah", "ruang_meeting", "pentri", "kamar_ryu",
	"kamar_mandi_ryu", "kamar_kru", "kamar_mandi_kru", "storage", "ruang_mesin",
]


func _sum_capacities() -> Dictionary:
	var totals: Dictionary = {}
	for room_id: String in ROOM_FILES:
		var layout: RoomLayout = RoomLayout.from_file(StringName(room_id), "res://data/rooms/%s.json" % room_id)
		for slot: Dictionary in layout.slots:
			var cap: int = int(slot.get("capacity", 0))
			for activity: String in slot.get("activities", []) as Array:
				totals[activity] = int(totals.get(activity, 0)) + cap
	return totals


func test_minimum_capacity_per_activity() -> void:
	var totals: Dictionary = _sum_capacities()
	for activity: String in MIN_CAPACITY.keys():
		var need: int = int(MIN_CAPACITY[activity])
		var have: int = int(totals.get(activity, 0))
		assert_true(have >= need, "kapasitas '%s' = %d, minimal %d" % [activity, have, need])


func test_every_room_has_slots() -> void:
	# kokpit tidak punya slot (S1 tidak mewajibkan; hanya tempat kerja kru)
	for room_id: String in ROOM_FILES:
		if room_id == "kokpit":
			continue
		var layout: RoomLayout = RoomLayout.from_file(StringName(room_id), "res://data/rooms/%s.json" % room_id)
		assert_true(layout.slots.size() > 0, "ruangan %s punya slot aktivitas" % room_id)


func test_slot_cells_are_walkable() -> void:
	for room_id: String in ROOM_FILES:
		var layout: RoomLayout = RoomLayout.from_file(StringName(room_id), "res://data/rooms/%s.json" % room_id)
		for slot: Dictionary in layout.slots:
			var pos: Array = slot.get("cell", [0, 0]) as Array
			if pos.size() < 2:
				continue
			var cell: Vector2i = Vector2i(int(pos[0]), int(pos[1]))
			assert_true(layout.is_cell_walkable(cell), "slot %s di %s walkable" % [str(slot.get("id", "")), room_id])
