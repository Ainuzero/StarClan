extends SceneTree
## Runtime smoke test; run after stage_lpc_runtime.py and Godot --import.

const Appearance = preload("res://src/logic/characters/character_appearance.gd")
const REQUIRED_CATEGORIES := ["body", "head", "eyes", "hair", "torso", "legs", "feet"]

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var catalog: Dictionary = Appearance.get_layer_catalog()
	var options: Array = catalog.get("options", [])
	if options.is_empty():
		push_error("LPC runtime catalog kosong atau tidak ditemukan.")
		quit(1)
		return

	var defaults: Dictionary = Appearance.get_layer_defaults()
	for category: String in REQUIRED_CATEGORIES:
		if not defaults.has(category):
			push_error("Pilihan default LPC tidak tersedia untuk kategori: " + category)
			quit(1)
			return

	var image: Image = Appearance._make_layered_image(defaults)
	if image == null:
		push_error("Kompositor LPC gagal menghasilkan spritesheet.")
		quit(1)
		return
	if image.get_width() != 768 or image.get_height() != 256:
		push_error("Ukuran hasil kompositor harus 768x256.")
		quit(1)
		return

	print("LPC_RUNTIME_OK options=", options.size(), " categories=", catalog.get("categories", []))
	quit(0)
