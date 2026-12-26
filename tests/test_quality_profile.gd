extends TestCase
# S4: QualityProfile: 3 tier (rendah/sedang/tinggi) + fallback tier tak dikenal -> sedang.


func setup() -> void:
	DataDB.load_all()


func test_tiers_list() -> void:
	var ts: Array[StringName] = QualityProfile.tiers()
	assert_eq(ts.size(), 3, "3 tier kualitas")
	assert_eq(ts[0], &"rendah", "tier 0 rendah")
	assert_eq(ts[1], &"sedang", "tier 1 sedang")
	assert_eq(ts[2], &"tinggi", "tier 2 tinggi")


func test_profile_values() -> void:
	var lo: Dictionary = QualityProfile.for_tier(&"rendah")
	var mid: Dictionary = QualityProfile.for_tier(&"sedang")
	var hi: Dictionary = QualityProfile.for_tier(&"tinggi")
	assert_eq(int(lo["postfx"]), 0, "rendah postfx 0")
	assert_eq(int(lo["max_lights"]), 2, "rendah max_lights 2")
	assert_eq(int(lo["max_fps"]), 30, "rendah max_fps 30")
	assert_eq(int(mid["postfx"]), 1, "sedang postfx 1")
	assert_eq(int(mid["max_lights"]), 4, "sedang max_lights 4")
	assert_eq(int(hi["postfx"]), 2, "tinggi postfx 2")
	assert_eq(int(hi["max_lights"]), 8, "tinggi max_lights 8")
	assert_true(bool(hi["normal_maps"]), "tinggi normal_maps true")


func test_unknown_tier_falls_back_to_sedang() -> void:
	var mid: Dictionary = QualityProfile.for_tier(&"sedang")
	var unk: Dictionary = QualityProfile.for_tier(&"ultra_tidak_ada")
	assert_eq(int(unk["postfx"]), int(mid["postfx"]), "fallback postfx sedang")
	assert_eq(int(unk["max_lights"]), int(mid["max_lights"]), "fallback max_lights sedang")
