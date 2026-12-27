extends TestCase
# S2: ShipTopology — graf terhubung (10 simpul), kamar_mandi_* hanya bertetangga
# dengan kamarnya, path kokpit->ruang_mesin = [kokpit, ruang_tengah, storage, ruang_mesin],
# jumlah pintu = 9.

const EXPECTED_ROOMS: Array[String] = [
	"kokpit", "ruang_tengah", "ruang_meeting", "pentri", "kamar_ryu",
	"kamar_mandi_ryu", "kamar_kru", "kamar_mandi_kru", "storage", "ruang_mesin",
]


func _topology() -> ShipTopology:
	return ShipTopology.from_files("res://data/ship_layout.json", "res://data/ship_doors.json")


func test_graph_has_10_rooms() -> void:
	var t: ShipTopology = _topology()
	assert_eq(t.rooms().size(), 10, "topologi punya 10 ruangan")
	for room_id: String in EXPECTED_ROOMS:
		assert_true(t.rooms().has(StringName(room_id)), "ruangan %s ada" % room_id)


func test_door_count_is_9() -> void:
	var t: ShipTopology = _topology()
	assert_eq(t.door_count(), 9, "jumlah pintu = 9")


func test_graph_fully_connected() -> void:
	var t: ShipTopology = _topology()
	for a: StringName in t.rooms():
		for b: StringName in t.rooms():
			if a == b:
				continue
			var route: Array[StringName] = t.path(a, b)
			assert_true(route.size() >= 2, "terhubung: %s -> %s" % [str(a), str(b)])


func test_path_kokpit_to_ruang_mesin() -> void:
	var t: ShipTopology = _topology()
	var route: Array[StringName] = t.path(&"kokpit", &"ruang_mesin")
	assert_eq(route.size(), 4, "jalur kokpit->ruang_mesin punya 4 simpul")
	if route.size() == 4:
		assert_eq(route[0], "kokpit", "simpul pertama kokpit")
		assert_eq(route[1], "ruang_tengah", "simpul kedua ruang_tengah")
		assert_eq(route[2], "storage", "simpul ketiga storage")
		assert_eq(route[3], "ruang_mesin", "simpul keempat ruang_mesin")


func test_bathroom_only_connected_to_its_room() -> void:
	var t: ShipTopology = _topology()
	var ry: Array[StringName] = t.neighbors(&"kamar_mandi_ryu")
	assert_eq(ry.size(), 1, "kamar_mandi_ryu punya 1 tetangga")
	assert_eq(ry[0], "kamar_ryu", "tetangga kamar_mandi_ryu = kamar_ryu")
	var kru: Array[StringName] = t.neighbors(&"kamar_mandi_kru")
	assert_eq(kru.size(), 1, "kamar_mandi_kru punya 1 tetangga")
	assert_eq(kru[0], "kamar_kru", "tetangga kamar_mandi_kru = kamar_kru")


func test_door_between() -> void:
	var t: ShipTopology = _topology()
	assert_eq(t.door_between(&"kokpit", &"ruang_tengah"), "d_kokpit_tengah", "pintu kokpit-tengah")
	assert_eq(t.door_between(&"ruang_tengah", &"kokpit"), "d_kokpit_tengah", "pintu dua arah")
	assert_eq(t.door_between(&"kokpit", &"storage"), "", "tidak ada pintu langsung kokpit-storage")


func test_dead_end_rooms() -> void:
	var t: ShipTopology = _topology()
	assert_true(t.is_dead_end(&"kamar_mandi_ryu"), "kamar mandi ryu = dead end")
	assert_true(t.is_dead_end(&"kamar_mandi_kru"), "kamar mandi kru = dead end")
	assert_false(t.is_dead_end(&"ruang_tengah"), "ruang tengah bukan dead end")


func test_path_unreachable_returns_empty() -> void:
	var t: ShipTopology = ShipTopology.from_data([], [])
	assert_eq(t.path(&"a", &"b").size(), 0, "graf kosong -> jalur kosong")
