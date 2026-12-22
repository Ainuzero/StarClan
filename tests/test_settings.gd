extends TestCase
# S5: Settings: default, simpan/muat ke path sementara. Kunci & default sesuai S5.
# Catatan: Settings._ready memuat user://settings.json. Tes pakai temp path via _values langsung.

const KEY_DEFAULTS: Dictionary = {
	"language": "id",
	"music_volume": 0.8,
	"sfx_volume": 0.9,
	"quality": "sedang",
	"max_fps": 60,
	"text_speed": 1.0,
	"touch_scale": 1.0,
	"romance_harmony": true,
}


func test_defaults_match() -> void:
	for key: Variant in KEY_DEFAULTS.keys():
		assert_eq(Settings.DEFAULTS[key], KEY_DEFAULTS[key], "default '%s'" % str(key))


func test_get_value_returns_default() -> void:
	assert_eq(Settings.get_value(&"max_fps", 60), 60, "max_fps default 60")
	assert_true(Settings.get_value(&"romance_harmony", true), "romance_harmony default true")


func test_set_value_persist_in_memory() -> void:
	# set_value menyimpan ke _values & file; cek nilai kembali
	Settings.set_value(&"max_fps", 120)
	assert_eq(Settings.get_value(&"max_fps", 60), 120, "set_value max_fps 120")
	# pulihkan default agar tidak meninggalkan perubahan
	Settings.set_value(&"max_fps", 60)
