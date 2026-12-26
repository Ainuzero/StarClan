extends TestCase
# S3: DataDB dengan fixture manifest mini (tests/fixtures/manifest_min.json -> items_min.json).
# API: load_from_dict, has_table, table, row, ids, balance.

const FIXTURE_MANIFEST: String = "res://tests/fixtures/manifest_min.json"
const FIXTURE_ITEMS: String = "res://tests/fixtures/items_min.json"


func _reset() -> void:
	DataDB.load_from_dict({"tables": {"items": FIXTURE_ITEMS}})


func test_load_has_table() -> void:
	_reset()
	assert_true(DataDB.has_table(&"items"), "tabel items ada")
	assert_false(DataDB.has_table(&"missing"), "tabel missing tak ada")


func test_table_and_row() -> void:
	_reset()
	var t: Dictionary = DataDB.table(&"items")
	assert_true(t.has(&"iron"), "table items punya id iron")
	assert_eq(t[&"iron"]["name"], "Besi", "baris iron name")
	assert_eq(DataDB.row(&"items", &"wood")["name"], "Kayu", "row wood name")


func test_row_missing() -> void:
	_reset()
	# row tak ada -> kosong + push_error (di headless push_error tidak crash)
	var r: Dictionary = DataDB.row(&"items", &"nope")
	assert_eq(r.size(), 0, "row tak ada = kosong")


func test_ids_sorted() -> void:
	_reset()
	var ids: Array[StringName] = DataDB.ids(&"items")
	assert_eq(ids.size(), 2, "2 id di items")
	assert_eq(ids[0], &"iron", "ids urut abjad")
	assert_eq(ids[1], &"wood", "ids urut abjad wood")


func test_balance_missing_key() -> void:
	_reset()
	# balance kosong di fixture -> fallback default
	assert_eq(DataDB.balance(&"nope", 7), 7, "balance fallback default")


func test_manifest_missing_table_skipped() -> void:
	DataDB.load_from_dict({"tables": {"ghost": "res://data/nope.json"}})
	assert_false(DataDB.has_table(&"ghost"), "tabel tak ada dilewati tanpa error")
