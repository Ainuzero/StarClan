class_name CharacterAppearance
extends RefCounted
## Runtime appearance composer: LPC layers first, palette recolor second.
const SOURCE := "res://assets/art/characters/ryu/ryu_sheet.png"
const CATALOG_PATH := "res://data/lpc_layer_catalog.json"
const DEFAULTS_PATH := "res://data/lpc_layer_defaults.json"
const CELL := 64
const OUTPUT_WIDTH := 768
const OUTPUT_HEIGHT := 256
const LPC_ROW_TO_OUTPUT := [2, 0, 1, 3]
const WALK_SOURCE_COLUMNS := [0, 2, 4, 6]
const HAIR_SOURCE := [Color8(0,0,0),Color8(8,10,10),Color8(16,20,20),Color8(28,34,34),Color8(49,49,62),Color8(74,80,87)]
const SKIN_SOURCE := [Color8(80,55,52),Color8(120,89,70),Color8(147,104,73),Color8(186,132,84),Color8(199,147,95)]
const SUIT_SOURCE := [Color8(8,7,11),Color8(14,12,18),Color8(20,18,26),Color8(26,24,32),Color8(30,28,37),Color8(43,41,52),Color8(51,48,60),Color8(85,80,95)]
const ARMOR_SOURCE := [Color8(28,9,10),Color8(42,15,16),Color8(69,22,21),Color8(94,31,28),Color8(122,42,35),Color8(142,51,42),Color8(168,69,57),Color8(194,90,76),Color8(224,138,118)]
const DEFAULT_COLORS := {
	"hair_color": Color("#252b38"),
	"skin_color": Color("#bd896b"),
	"suit_color": Color("#263b59"),
	"armor_color": Color("#27aebd")
}


static func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


static func get_layer_catalog() -> Dictionary:
	return _read_json(CATALOG_PATH)


static func get_layer_defaults() -> Dictionary:
	var data := _read_json(DEFAULTS_PATH)
	var selection: Variant = data.get("selection", {})
	return selection if selection is Dictionary else {}


static func get_layer_categories() -> Array[String]:
	var result: Array[String] = []
	var catalog := get_layer_catalog()
	for value: Variant in catalog.get("categories", []):
		result.append(str(value))
	result.sort()
	return result


static func get_layer_options(category: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var catalog := get_layer_catalog()
	for value: Variant in catalog.get("options", []):
		if value is Dictionary and str(value.get("category", "")) == category:
			result.append(value)
	return result


static func _ramp(source: Array, base: Color) -> Array[Color]:
	var result: Array[Color] = []
	var middle: float = maxf(0.08, source[int(source.size() / 2)].v)
	for source_color: Color in source:
		var ratio: float = source_color.v / middle
		var value: float = clampf(base.v * ratio, 0.025, 1.0)
		result.append(Color.from_hsv(base.h, base.s, value, 1.0))
	return result


static func _load_layer_image(path: String) -> Image:
	if path.is_empty() or not ResourceLoader.exists(path):
		push_warning("CharacterAppearance: layer tidak ditemukan: " + path)
		return null
	var texture := load(path) as Texture2D
	if texture == null:
		return null
	var image := texture.get_image()
	if image == null or image.is_empty():
		return null
	if image.is_compressed() and image.decompress() != OK:
		return null
	return image


static func _selected_layer_options(selection: Dictionary) -> Array[Dictionary]:
	var catalog := get_layer_catalog()
	var by_id: Dictionary = {}
	for value: Variant in catalog.get("options", []):
		if value is Dictionary:
			by_id[str(value.get("id", ""))] = value
	var chosen := selection
	if chosen.is_empty():
		chosen = get_layer_defaults()
	var result: Array[Dictionary] = []
	for category: Variant in chosen:
		var option_id := str(chosen[category])
		if by_id.has(option_id):
			result.append(by_id[option_id])
	var selected_categories: Dictionary = {}
	for option: Dictionary in result:
		selected_categories[str(option.get("category", ""))] = true
	for required_category: String in ["body", "head", "eyes", "torso", "legs", "feet"]:
		if not selected_categories.has(required_category):
			return []
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("z_pos", 0)) < int(b.get("z_pos", 0))
	)
	return result


static func _make_layered_image(selection: Dictionary) -> Image:
	var options := _selected_layer_options(selection)
	if options.is_empty():
		return null
	var output := Image.create(OUTPUT_WIDTH, OUTPUT_HEIGHT, false, Image.FORMAT_RGBA8)
	var idle_images: Array[Image] = []
	var walk_images: Array[Image] = []
	for option: Dictionary in options:
		var runtime: Dictionary = option.get("runtime", {})
		var idle := _load_layer_image(str(runtime.get("idle", "")))
		var walk := _load_layer_image(str(runtime.get("walk", "")))
		if idle == null or walk == null:
			return null
		if idle.get_width() < CELL * 2 or walk.get_width() < CELL * 8:
			push_warning("CharacterAppearance: grid LPC tidak memenuhi ukuran minimum.")
			return null
		if idle.get_height() < CELL * 4 or walk.get_height() < CELL * 4:
			push_warning("CharacterAppearance: layer LPC harus memiliki empat arah.")
			return null
		idle_images.append(idle)
		walk_images.append(walk)

	for output_row: int in range(4):
		var source_row: int = LPC_ROW_TO_OUTPUT[output_row]
		for output_col: int in range(12):
			var source_col: int
			if output_col < 2:
				source_col = output_col
			elif output_col < 10:
				source_col = WALK_SOURCE_COLUMNS[(output_col - 2) % WALK_SOURCE_COLUMNS.size()]
			else:
				animation_image = null
				source_col = output_col - 10
			var source_images: Array[Image] = idle_images if output_col < 2 or output_col >= 10 else walk_images
			var destination := Vector2i(output_col * CELL, output_row * CELL)
			for layer_index: int in range(source_images.size()):
				var source_rect := Rect2i(source_col * CELL, source_row * CELL, CELL, CELL)
				output.blend_rect(source_images[layer_index], source_rect, destination)
	return output


static func _apply_palette(img: Image, look: Dictionary) -> void:
	var hair_base: Color = look.get("hair_color", DEFAULT_COLORS["hair_color"])
	var skin_base: Color = look.get("skin_color", DEFAULT_COLORS["skin_color"])
	var suit_base: Color = look.get("suit_color", DEFAULT_COLORS["suit_color"])
	var armor_base: Color = look.get("armor_color", DEFAULT_COLORS["armor_color"])
	var hair_ramp := _ramp(HAIR_SOURCE, hair_base)
	var skin_ramp := _ramp(SKIN_SOURCE, skin_base)
	var suit_ramp := _ramp(SUIT_SOURCE, suit_base)
	var armor_ramp := _ramp(ARMOR_SOURCE, armor_base)
	for y: int in range(img.get_height()):
		for x: int in range(img.get_width()):
			var c := img.get_pixel(x, y)
			if c.a <= 0.01:
				continue
			var rgb := Color8(roundi(c.r * 255.0), roundi(c.g * 255.0), roundi(c.b * 255.0))
			var idx: int = HAIR_SOURCE.find(rgb)
			if idx >= 0:
				var h: Color = hair_ramp[idx]
				img.set_pixel(x, y, Color(h.r, h.g, h.b, c.a))
				continue
			idx = SKIN_SOURCE.find(rgb)
			if idx >= 0:
				var sk: Color = skin_ramp[idx]
				img.set_pixel(x, y, Color(sk.r, sk.g, sk.b, c.a))
				continue
			idx = SUIT_SOURCE.find(rgb)
			if idx >= 0:
				var suit: Color = suit_ramp[idx]
				img.set_pixel(x, y, Color(suit.r, suit.g, suit.b, c.a))
				continue
			idx = ARMOR_SOURCE.find(rgb)
			if idx >= 0:
				var armor: Color = armor_ramp[idx]
				img.set_pixel(x, y, Color(armor.r, armor.g, armor.b, c.a))


static func make_texture(look: Dictionary) -> Texture2D:
	var selection_value: Variant = look.get("layer_selection", {})
	var selection: Dictionary = selection_value if selection_value is Dictionary else {}
	var img := _make_layered_image(selection)
	if img == null:
		var source := load(SOURCE) as Texture2D
		if source == null:
			push_warning("CharacterAppearance: sheet karakter tidak ditemukan.")
			return null
		img = source.get_image()
		if img == null or img.is_empty():
			return null
		if img.is_compressed() and img.decompress() != OK:
			push_warning("CharacterAppearance: tidak bisa membuka sheet karakter untuk recolor.")
			return null
	_apply_palette(img, look)
	return ImageTexture.create_from_image(img)
