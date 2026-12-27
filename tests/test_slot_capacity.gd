extends TestCase
# test_slot_capacity.gd (S5): total kapasitas slot per aktivitas >= minimum.
# Minimum: tidur 4, makan 5, mandi 2, kerja 8, santai 5, rapat 6.

const MIN_CAPACITY: Dictionary = {
	"tidur": 4,
	"makan": 5,
	"mandi": 2,
	"kerja": 8,
	"santai": 5,
	"rapat": 6,
}


func _sum_capacities() -> Dictionary:
	var layout: ShipLayout = ShipLayout.load_file()
	var totals: Dictionary = {}
	for reg: Dictionary in layout.regions:
		for sl: Dictionary in reg.get("slots", []) as Array:
			var cap: int = int(sl.get("capacity", 0))
			for activity: String in sl.get("activities", []) as Array:
				totals[activity] = int(totals.get(activity, 0)) + cap
	return totals


func test_minimum_capacity_per_activity() -> void:
	var totals: Dictionary = _sum_capacities()
	for activity: String in MIN_CAPACITY.keys():
		var need: int = int(MIN_CAPACITY[activity])
		var have: int = int(totals.get(activity, 0))
		assert_true(have >= need, "kapasitas '%s' = %d, minimal %d" % [activity, have, need])


func test_every_room_has_slots_except_kokpit() -> void:
	var layout: ShipLayout = ShipLayout.load_file()
	for reg: Dictionary in layout.regions:
		var room_id: String = str(reg.get("room_id", ""))
		if room_id == "kokpit":
			continue
		assert_true((reg.get("slots", []) as Array).size() > 0, "ruangan %s punya slot aktivitas" % room_id)


func test_slot_cells_are_walkable() -> void:
	var layout: ShipLayout = ShipLayout.load_file()
	var grid: RoomGrid = RoomGrid.build(layout)
	for reg: Dictionary in layout.regions:
		var origin: Array = reg.get("origin", [0, 0]) as Array
		for sl: Dictionary in reg.get("slots", []) as Array:
			var cell: Array = sl.get("cell", [0, 0]) as Array
			if cell.size() < 2:
				continue
			var pos: Vector2i = Vector2i(int(cell[0]) + int(origin[0]), int(cell[1]) + int(origin[1]))
			assert_true(grid.is_walkable(pos), "slot %s walkable" % str(sl.get("id", "")))
