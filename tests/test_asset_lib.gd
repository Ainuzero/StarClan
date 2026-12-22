extends TestCase
# S2: AssetLib: id hilang -> fallback tekstur magenta 16x16 tanpa crash;
# character_frames punya 12 animasi (idle 2 / walk 4 / interact 2); canvas_texture membawa normal bila ada.

func setup() -> void:
	DataDB.load_all()
	AssetLib.clear_cache()


func test_has_and_ids_of_kind() -> void:
	assert_true(AssetLib.has(&"tileset.ship"), "tileset.ship ada")
	assert_true(AssetLib.has(&"char.ryu"), "char.ryu ada")
	assert_false(AssetLib.has(&"nope.missing"), "id hilang = false")
	var chars: Array[StringName] = AssetLib.ids_of_kind(&"character")
	assert_true(chars.has(&"char.ryu"), "ids_of_kind character memuat char.ryu")
	assert_true(chars.has(&"char.crew_generic"), "ids_of_kind character memuat char.crew_generic")


func test_missing_id_returns_fallback() -> void:
	var tex: Texture2D = AssetLib.texture(&"id.tidak.ada")
	assert_true(tex != null, "fallback texture non-null")
	assert_eq(tex.get_width(), 16, "fallback lebar 16")
	assert_eq(tex.get_height(), 16, "fallback tinggi 16")


func test_canvas_texture_with_normal() -> void:
	var ct: CanvasTexture = AssetLib.canvas_texture(&"char.ryu")
	assert_true(ct != null, "canvas_texture non-null")
	assert_true(ct.diffuse_texture != null, "diffuse_texture ada")
	assert_true(ct.normal_texture != null, "char.ryu punya normal_texture")


func test_character_frames_12_anims() -> void:
	var sf: SpriteFrames = AssetLib.character_frames(&"char.ryu")
	assert_true(sf != null, "SpriteFrames non-null")
	var names: PackedStringArray = sf.get_animation_names()
	assert_eq(names.size(), 12, "wajib 12 animasi (4 arah x 3 state)")
	for dir_name: String in ["down", "up", "left", "right"]:
		var idle: StringName = StringName("idle_" + dir_name)
		var walk: StringName = StringName("walk_" + dir_name)
		var inter: StringName = StringName("interact_" + dir_name)
		assert_true(sf.has_animation(idle), "anim " + str(idle))
		assert_true(sf.has_animation(walk), "anim " + str(walk))
		assert_true(sf.has_animation(inter), "anim " + str(inter))
		assert_eq(sf.get_frame_count(idle), 2, "idle 2 frame")
		assert_eq(sf.get_frame_count(walk), 4, "walk 4 frame")
		assert_eq(sf.get_frame_count(inter), 2, "interact 2 frame")
		assert_true(sf.get_animation_loop(idle), "idle loop")
		assert_true(sf.get_animation_loop(walk), "walk loop")
		assert_false(sf.get_animation_loop(inter), "interact tidak loop")
