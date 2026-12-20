extends TestCase
# S1: verifikasi ProjectSettings baca dari project.godot (480x270, stretch, renderer, filter, orientasi, autoload).

func test_viewport_480x270() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_width"), 480, "viewport_width harus 480")
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_height"), 270, "viewport_height harus 270")


func test_stretch_canvas_items_keep_integer() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/stretch/mode"), "canvas_items", "stretch mode canvas_items")
	assert_eq(ProjectSettings.get_setting("display/window/stretch/aspect"), "keep", "stretch aspect keep")
	assert_eq(ProjectSettings.get_setting("display/window/stretch/scale_mode"), "integer", "scale mode integer")


func test_renderer_gl_compatibility() -> void:
	assert_eq(ProjectSettings.get_setting("rendering/renderer/rendering_method"), "gl_compatibility", "renderer gl_compatibility")


func test_nearest_filter() -> void:
	assert_eq(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter"), 0, "filter Nearest = 0")


func test_orientation_landscape() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/handheld/orientation"), 4, "orientation sensor landscape")


func test_snap_to_pixel() -> void:
	assert_eq(ProjectSettings.get_setting("rendering/2d/snap/snap_2d_transforms_to_pixel"), true, "snap_2d_transforms_to_pixel")
	assert_eq(ProjectSettings.get_setting("rendering/2d/snap/snap_2d_vertices_to_pixel"), true, "snap_2d_vertices_to_pixel")


func test_clear_color() -> void:
	var c: Color = ProjectSettings.get_setting("rendering/environment/defaults/default_clear_color")
	assert_true(c.is_equal_approx(Color(0.035, 0.025, 0.08, 1)), "clear color biru-ungu gelap")


func test_emulate_touch_from_mouse() -> void:
	assert_eq(ProjectSettings.get_setting("input_devices/pointing/emulate_touch_from_mouse"), true, "emulate_touch_from_mouse")


func test_main_scene_boot() -> void:
	assert_eq(ProjectSettings.get_setting("application/run/main_scene"), "res://scenes/boot/boot.tscn", "main scene boot.tscn")


func test_autoload_order() -> void:
	var expected: Array[String] = [
		"EventBus", "DataDB", "Loc", "Settings", "GameState", "SceneRouter", "AudioManager", "SaveManager"
	]
	var got: Array = ProjectSettings.get_setting("autoload/EventBus")
	# Godot menyimpan autoload sebagai Array[Array] atau String; cek nama di setting
	var names: Array[String] = []
	var autoload := ProjectSettings.get_setting("autoload/EventBus")
	if autoload is Array and not autoload.is_empty():
		var first: Variant = autoload[0]
		if first is Array:
			names.append(str(first[0]))
		elif first is String:
			names.append(first)
	for name in expected:
		assert_true(names.has(name), "autoload '%s' tidak ada" % name)
