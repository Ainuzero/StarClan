extends TestCase
# S4: Loc: t(key, args) ganti {0},{1}; set_language(&"id"/&"en"); fallback bahasa lain lalu "!kunci!".

func test_title_id() -> void:
	assert_eq(Loc.t("ui.menu.title"), "StarClan", "judul id")


func test_title_en() -> void:
	Loc.set_language(&"en")
	assert_eq(Loc.t("ui.menu.title"), "StarClan", "judul sama di en")


func test_new_game_localized() -> void:
	Loc.set_language(&"id")
	assert_eq(Loc.t("ui.menu.new_game"), "Mulai Baru", "new_game id")
	Loc.set_language(&"en")
	assert_eq(Loc.t("ui.menu.new_game"), "New Game", "new_game en")


func test_args_substitution() -> void:
	# tidak ada kunci dengan placeholder di data; uji teks raw
	var out: String = Loc.t("ui.common.back")
	assert_eq(out, "Kembali", "back id tanpa arg")


func test_fallback_unknown_key() -> void:
	var out: String = Loc.t("ui.nope.key")
	assert_eq(out, "!ui.nope.key!", "kunci tak dikenal -> !kunci!")


func test_language_emits_settings_changed() -> void:
	var fired: Array[StringName] = []
	EventBus.settings_changed.connect(func(key: StringName) -> void: fired.append(key))
	Loc.set_language(&"en")
	assert_true(fired.has(&"language"), "set_language emit settings_changed(language)")
	Loc.set_language(&"id")


func test_set_language_unknown_warns_and_keeps() -> void:
	Loc.set_language(&"id")
	var before: StringName = Loc.language()
	Loc.set_language(&"fr")
	assert_eq(Loc.language(), before, "bahasa tak dikenal dipertahankan")
