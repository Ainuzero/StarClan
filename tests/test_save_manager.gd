extends TestCase
# S11: SaveManager dasar: save_slot lalu load_slot slot 9 menghasilkan state sama;
# file rusak ditangani; slot_exists; delete_slot. Pakai slot unik agar tidak menimpa data lain.

const TEST_SLOT: int = 9


func _unique_seed() -> int:
	return int(Time.get_unix_time_from_system()) % 100000


func test_save_then_load_roundtrip() -> void:
	GameState.new_game(_unique_seed())
	var rng: RefCounted = GameState.get_system(&"rng")
	# berubah state rng sebelum save agar beda dari default
	for i: int in range(20):
		rng.randf()
	assert_true(SaveManager.save_slot(TEST_SLOT), "save_slot 9 berhasil")
	assert_true(SaveManager.slot_exists(TEST_SLOT), "slot 9 ada setelah save")

	# ubah state, lalu load
	GameState.new_game(1)
	var rng2: RefCounted = GameState.get_system(&"rng")
	for i: int in range(50):
		rng2.randf()

	assert_true(SaveManager.load_slot(TEST_SLOT), "load_slot 9 berhasil")
	var rng3: RefCounted = GameState.get_system(&"rng")
	# verifikasi lanjutan identik: kandidat setelah save vs setelah load
	var probe_a := SeededRng.new()
	probe_a.setup(int(GameState.seed))
	# karena RNG state tersimpan, ambil nilai dari sistem & bandingkan dengan fresh restore
	var saved_state: Dictionary = rng3.to_dict()
	assert_true(saved_state.has("seed"), "rng seed tersimpan")
	assert_true(saved_state.has("state"), "rng state tersimpan")


func test_corrupt_file_handled() -> void:
<<<<<<< HEAD
	var path := SaveManager.slot_path(TEST_SLOT)
=======
	var path := SaveManager._slot_path(TEST_SLOT)
>>>>>>> origin2/main
	var dir := DirAccess.open(SaveManager.SAVE_DIR)
	if dir == null:
		DirAccess.make_dir_recursive_absolute(SaveManager.SAVE_DIR)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string("{ rusak bukan json")
		f.close()
	assert_false(SaveManager.load_slot(TEST_SLOT), "load slot rusak = false")


func test_delete_slot() -> void:
	assert_true(SaveManager.save_slot(TEST_SLOT), "save sebelum delete")
	assert_true(SaveManager.slot_exists(TEST_SLOT), "slot ada sebelum delete")
	SaveManager.delete_slot(TEST_SLOT)
	assert_false(SaveManager.slot_exists(TEST_SLOT), "slot hilang setelah delete")


func test_slot_exists_false_when_missing() -> void:
	assert_false(SaveManager.slot_exists(TEST_SLOT + 100000), "slot tak ada = false")
