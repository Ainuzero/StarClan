extends TestCase
## Verifies FuzzyFinder typo matching across both Godot 4.8 FuzzySearch and fallback modes.


func test_fuzzy_finder_typos_and_fallback_parity() -> void:
	var targets: PackedStringArray = PackedStringArray([
		"Rongsokan Logam scrap logam",
		"Nasi Goreng Antariksa nasi_goreng_antariksa makanan hangat masakan",
		"Pelat Lambung pelat_lambung logam kuat perbaikan",
		"Kue Bintang kue_bintang makanan manis bintang masakan",
	])

	for mode_fallback: bool in [true, false]:
		FuzzyFinder.force_fallback = mode_fallback

		var nasi_hits: Array[int] = FuzzyFinder.search("nasi gorng", targets, 5)
		assert_true(not nasi_hits.is_empty(), "Expected hit for 'nasi gorng' (fallback=%s)" % str(mode_fallback))
		assert_eq(nasi_hits[0], 1, "Top hit for 'nasi gorng' must be nasi_goreng_antariksa")

		var pelat_hits: Array[int] = FuzzyFinder.search("pelat lambng", targets, 5)
		assert_true(not pelat_hits.is_empty(), "Expected hit for 'pelat lambng' (fallback=%s)" % str(mode_fallback))
		assert_eq(pelat_hits[0], 2, "Top hit for 'pelat lambng' must be pelat_lambung")

		var empty_hits: Array[int] = FuzzyFinder.search("", targets, 2)
		assert_eq(empty_hits.size(), 2, "Empty query respects max_results=2")
		assert_eq(empty_hits[0], 0)
		assert_eq(empty_hits[1], 1)

	# Determinism check for fallback mode
	FuzzyFinder.force_fallback = true
	var run1: Array[int] = FuzzyFinder.search("makanan", targets, 4)
	var run2: Array[int] = FuzzyFinder.search("makanan", targets, 4)
	assert_eq(run1, run2, "Fallback order deterministic")
	FuzzyFinder.force_fallback = false
