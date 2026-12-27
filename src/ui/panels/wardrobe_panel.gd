class_name WardrobePanel
extends CanvasLayer
## Mobile-first character studio. Presets and manual layer/color editing share one preview.

const COLOR_FIELDS := ["hair_color", "skin_color", "suit_color", "armor_color"]
const TITLES := {"hair_color":"Rambut", "skin_color":"Kulit", "suit_color":"Pakaian", "armor_color":"Armor"}
const PRESETS := [
	{"id":"astronaut","name":"Astronaut Suit","desc":"Suit eksplorasi luar angkasa","color":"#d9e4ed","accent":"#e58b35","keywords":{"torso":["spacesuit","space suit","jumpsuit","suit"],"torso_armor":["spacesuit","space suit","armor","chest"],"legs":["spacesuit","pants","trousers"],"leg_armor":["space","armor","knee"],"headwear":["helmet","space helmet"],"feet":["boots","space"]}},
	{"id":"battle","name":"Battle Gear","desc":"Perlengkapan tempur berat","color":"#343e4c","accent":"#b84d42","keywords":{"torso":["armor","battle","chainmail","cuirass"],"torso_armor":["armor","plate","chainmail"],"legs":["pants","trousers"],"leg_armor":["armor","plate","greaves"],"headwear":["helmet","helm"],"feet":["boots","greaves"],"gloves":["gauntlet","gloves"]}},
	{"id":"exo","name":"Exoskeleton Gear","desc":"Rangka mekanis futuristik","color":"#303d4a","accent":"#36b9b2","keywords":{"torso":["exo","mechanical","tech","suit"],"torso_armor":["exo","mechanical","tech","armor"],"legs":["tech","pants","trousers"],"leg_armor":["exo","mechanical","armor"],"headwear":["visor","helmet"],"feet":["boots"],"gloves":["mechanical","gloves"]}},
	{"id":"murim","name":"Murim / Wuxia","desc":"Jubah pendekar dunia persilatan","color":"#20242d","accent":"#b99a58","keywords":{"torso":["robe","tunic","coat","shirt"],"torso_armor":["robe","coat","vest"],"legs":["pants","trousers"],"headwear":["hood","hat","headband"],"neckwear":["scarf","neck"],"feet":["boots","shoes"]}},
	{"id":"explorer","name":"Star Explorer","desc":"Seragam penjelajah antarbintang","color":"#33485b","accent":"#d1a65b","keywords":{"torso":["jacket","shirt","suit"],"torso_armor":["vest","armor"],"legs":["pants","trousers"],"headwear":["cap","hood"],"feet":["boots"],"accessories":["goggles","bag"]}},
	{"id":"casual","name":"Crew Casual","desc":"Pakaian santai kru kapal","color":"#34465b","accent":"#5c9eae","keywords":{"torso":["shirt","longsleeve","tunic"],"legs":["pants","trousers"],"feet":["shoes","boots"],"headwear":["hair"]}}
]

var _ryu: Ryu
var _working: Dictionary = {}
var _applied: Dictionary = {}
var _preview: TextureRect
var _current_preset_label: Label
var _status: Label
var _content: VBoxContainer
var _preset_grid: GridContainer
var _custom_box: VBoxContainer
var _pickers: Dictionary = {}
var _layer_selectors: Dictionary = {}
var _tab_presets: Button
var _tab_custom: Button
var _preset_name := "Custom"
var _seed: int = 1
var _show_custom := false

func open_for(player: Ryu) -> void:
	_ryu = player
	_applied = player.get_appearance()
	_working = _applied.duplicate(true)
	var saved_layers: Variant = _working.get("layer_selection", {})
	if typeof(saved_layers) != TYPE_DICTIONARY or (saved_layers as Dictionary).is_empty():
		_working["layer_selection"] = CharacterAppearance.get_layer_defaults()
	_seed = int(_working.get("seed", 1))
	_build()
	_refresh_preview()
	get_tree().paused = true

func _build() -> void:
	layer = 250
	process_mode = Node.PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.color = Color(0.015, 0.025, 0.05, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var panel := PanelContainer.new()
	panel.name = "WardrobeWindow"
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var viewport_size := get_viewport().get_visible_rect().size
	var safe_margin := 10.0 if viewport_size.x < 600.0 else 22.0
	panel.offset_left = safe_margin
	panel.offset_top = safe_margin
	panel.offset_right = -safe_margin
	panel.offset_bottom = -safe_margin
	panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	panel.add_child(root)

	var header := HBoxContainer.new()
	header.custom_minimum_size.y = 28
	root.add_child(header)
	var title := Label.new()
	title.text = "WARDROBE"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color("eaf4ff"))
	header.add_child(title)
	var close := Button.new()
	close.text = "✕"
	close.custom_minimum_size = Vector2(42, 36)
	_style_button(close, Color("7895b4"))
	close.pressed.connect(_close)
	header.add_child(close)

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 5)
	root.add_child(tabs)
	_tab_presets = Button.new()
	_tab_presets.text = "SET PAKAIAN"
	_tab_presets.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_presets.custom_minimum_size.y = 38
	_style_button(_tab_presets, Color("56a9b8"))
	_tab_presets.pressed.connect(_set_tab.bind(false))
	tabs.add_child(_tab_presets)
	_tab_custom = Button.new()
	_tab_custom.text = "CUSTOM"
	_tab_custom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_custom.custom_minimum_size.y = 38
	_style_button(_tab_custom, Color("56a9b8"))
	_tab_custom.pressed.connect(_set_tab.bind(true))
	tabs.add_child(_tab_custom)

	var preview_row := HBoxContainer.new()
	preview_row.custom_minimum_size.y = 82
	preview_row.add_theme_constant_override("separation", 10)
	root.add_child(preview_row)
	var preview_box := PanelContainer.new()
	preview_box.custom_minimum_size = Vector2(82, 82)
	preview_box.add_theme_stylebox_override("panel", _subpanel_style())
	preview_row.add_child(preview_box)
	_preview = TextureRect.new()
	_preview.custom_minimum_size = Vector2(76, 76)
	_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	preview_box.add_child(_preview)
	var preview_info := VBoxContainer.new()
	preview_info.alignment = BoxContainer.ALIGNMENT_CENTER
	preview_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_row.add_child(preview_info)
	var preview_label := Label.new()
	preview_label.text = "KARAKTER SAAT INI"
	preview_label.add_theme_font_size_override("font_size", 9)
	preview_label.add_theme_color_override("font_color", Color("9fc2df"))
	preview_info.add_child(preview_label)
	_current_preset_label = Label.new()
	_current_preset_label.text = _preset_name
	_current_preset_label.add_theme_font_size_override("font_size", 13)
	_current_preset_label.add_theme_color_override("font_color", Color("f1f6ff"))
	preview_info.add_child(_current_preset_label)
	var preview_hint := Label.new()
	preview_hint.text = "Pilih koleksi. Ubah detailnya di tab Custom."
	preview_hint.add_theme_font_size_override("font_size", 9)
	preview_hint.add_theme_color_override("font_color", Color("a9c0d8"))
	preview_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	preview_info.add_child(preview_hint)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	root.add_child(scroll)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", 6)
	scroll.add_child(_content)

	_preset_grid = GridContainer.new()
	_preset_grid.columns = 2 if get_viewport().get_visible_rect().size.x >= 350.0 else 1
	_preset_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preset_grid.add_theme_constant_override("h_separation", 6)
	_preset_grid.add_theme_constant_override("v_separation", 6)
	_content.add_child(_preset_grid)
	for preset: Dictionary in PRESETS:
		var card := Button.new()
		card.text = "◈  " + str(preset["name"]) + "\n" + str(preset["desc"])
		card.custom_minimum_size = Vector2(0, 66)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_font_size_override("font_size", 11)
		card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.alignment = HORIZONTAL_ALIGNMENT_LEFT
		card.add_theme_stylebox_override("normal", _card_style(Color(str(preset["accent"])), false))
		card.add_theme_stylebox_override("hover", _card_style(Color(str(preset["accent"])), true))
		card.add_theme_stylebox_override("pressed", _card_style(Color(str(preset["accent"])), true))
		card.add_theme_color_override("font_color", Color("e7f0fa"))
		card.add_theme_color_override("font_hover_color", Color("ffffff"))
		card.pressed.connect(_apply_preset.bind(str(preset["id"])))
		_preset_grid.add_child(card)

	_custom_box = VBoxContainer.new()
	_custom_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_custom_box.add_theme_constant_override("separation", 5)
	_content.add_child(_custom_box)
	_build_custom_controls()
	_set_tab(false)

	_status = Label.new()
	_status.text = "Pilih set pakaian atau racik kombinasi sendiri."
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.add_theme_font_size_override("font_size", 9)
	_status.add_theme_color_override("font_color", Color("a9c0d8"))
	root.add_child(_status)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.custom_minimum_size.y = 34
	root.add_child(footer)
	var cancel := Button.new()
	cancel.text = "Batal"
	cancel.custom_minimum_size = Vector2(84, 38)
	_style_button(cancel, Color("71839b"))
	cancel.pressed.connect(_close)
	footer.add_child(cancel)
	var apply := Button.new()
	apply.text = "Terapkan"
	apply.custom_minimum_size = Vector2(112, 38)
	_style_button(apply, Color("56a9b8"))
	apply.pressed.connect(_apply)
	footer.add_child(apply)

func _build_custom_controls() -> void:
	var colors_title := Label.new()
	colors_title.text = "WARNA KARAKTER"
	colors_title.add_theme_font_size_override("font_size", 11)
	colors_title.add_theme_color_override("font_color", Color("9fd5e8"))
	_custom_box.add_child(colors_title)
	for key: String in COLOR_FIELDS:
		var line := HBoxContainer.new()
		line.custom_minimum_size.y = 36
		_custom_box.add_child(line)
		var label := Label.new()
		label.text = TITLES[key]
		label.custom_minimum_size.x = 82
		label.add_theme_font_size_override("font_size", 10)
		line.add_child(label)
		var picker := ColorPickerButton.new()
		picker.custom_minimum_size = Vector2(0, 32)
		picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		picker.color = _working.get(key, CharacterAppearance.DEFAULT_COLORS[key])
		picker.edit_alpha = false
		picker.color_changed.connect(_on_color_changed.bind(key))
		line.add_child(picker)
		_pickers[key] = picker

	var layers_title := Label.new()
	layers_title.text = "PAKAIAN & AKSESORI"
	layers_title.add_theme_font_size_override("font_size", 11)
	layers_title.add_theme_color_override("font_color", Color("9fd5e8"))
	_custom_box.add_child(layers_title)
	var categories := CharacterAppearance.get_layer_categories()
	if categories.is_empty():
		var unavailable := Label.new()
		unavailable.text = "Katalog pakaian akan muncul setelah aset LPC dimuat."
		unavailable.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_custom_box.add_child(unavailable)
	else:
		var selection: Dictionary = _working.get("layer_selection", {})
		for category: String in categories:
			var options := CharacterAppearance.get_layer_options(category)
			if options.is_empty():
				continue
			var line := HBoxContainer.new()
			line.custom_minimum_size.y = 34
			_custom_box.add_child(line)
			var label := Label.new()
			label.text = category.replace("_", " ").capitalize()
			label.custom_minimum_size.x = 94
			label.add_theme_font_size_override("font_size", 10)
			line.add_child(label)
			var picker := OptionButton.new()
			picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			picker.custom_minimum_size.y = 32
			var selected_index := 0
			for option_index: int in range(options.size()):
				var option: Dictionary = options[option_index]
				picker.add_item(str(option.get("name", option.get("type_name", "Pilihan"))))
				picker.set_item_metadata(option_index, str(option.get("id", "")))
				if str(selection.get(category, "")) == str(option.get("id", "")):
					selected_index = option_index
			picker.select(selected_index)
			picker.item_selected.connect(_on_layer_selected.bind(category, picker))
			line.add_child(picker)
			_layer_selectors[category] = picker
			if not selection.has(category) and picker.item_count > 0:
				selection[category] = picker.get_item_metadata(selected_index)
		_working["layer_selection"] = selection

	var randomize_layers := Button.new()
	randomize_layers.text = "Acak pakaian & aksesori"
	randomize_layers.custom_minimum_size.y = 38
	randomize_layers.pressed.connect(_randomize_layers)
	_custom_box.add_child(randomize_layers)
	var randomize_colors := Button.new()
	randomize_colors.text = "Acak kombinasi warna"
	randomize_colors.custom_minimum_size.y = 38
	randomize_colors.pressed.connect(_randomize)
	_custom_box.add_child(randomize_colors)

func _set_tab(show_custom: bool) -> void:
	_show_custom = show_custom
	if _preset_grid != null:
		_preset_grid.visible = not show_custom
	if _custom_box != null:
		_custom_box.visible = show_custom
	if _tab_presets != null:
		_tab_presets.disabled = not show_custom
	if _tab_custom != null:
		_tab_custom.disabled = show_custom

func _apply_preset(preset_id: String) -> void:
	var preset: Dictionary = {}
	for candidate: Dictionary in PRESETS:
		if str(candidate["id"]) == preset_id:
			preset = candidate
			break
	if preset.is_empty():
		return
	var selection: Dictionary = CharacterAppearance.get_layer_defaults().duplicate(true)
	var matched := 0
	var keywords: Dictionary = preset.get("keywords", {})
	for category: Variant in keywords:
		var options := CharacterAppearance.get_layer_options(str(category))
		var terms: Array = keywords[category]
		var best_id := ""
		var best_score := 0
		for option: Dictionary in options:
			var searchable := (str(option.get("name", "")) + " " + str(option.get("type_name", "")) + " " + str(option.get("id", ""))).to_lower()
			var score := 0
			for term: Variant in terms:
				if searchable.contains(str(term).to_lower()):
					score += 1
			if score > best_score:
				best_score = score
				best_id = str(option.get("id", ""))
		if not best_id.is_empty():
			selection[str(category)] = best_id
			matched += 1
	_working["layer_selection"] = selection
	_working["suit_color"] = Color(str(preset["color"]))
	_working["armor_color"] = Color(str(preset["accent"]))
	if _pickers.has("suit_color"):
		(_pickers["suit_color"] as ColorPickerButton).color = _working["suit_color"]
	if _pickers.has("armor_color"):
		(_pickers["armor_color"] as ColorPickerButton).color = _working["armor_color"]
	_preset_name = str(preset["name"])
	for category: String in _layer_selectors:
		var picker := _layer_selectors[category] as OptionButton
		for i: int in range(picker.item_count):
			if str(picker.get_item_metadata(i)) == str(selection.get(category, "")):
				picker.select(i)
				break
	_refresh_preview()
	_set_tab(false)
	_status.text = _preset_name + " dipilih • " + str(matched) + " kategori cocok. Bisa diubah di Custom."

func _randomize_layers() -> void:
	_seed += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	var selection: Dictionary = {}
	for category: Variant in _layer_selectors:
		var picker := _layer_selectors[category] as OptionButton
		if picker.item_count <= 0:
			continue
		var index := rng.randi_range(0, picker.item_count - 1)
		picker.select(index)
		selection[str(category)] = picker.get_item_metadata(index)
	_working["layer_selection"] = selection
	_working["seed"] = _seed
	_preset_name = "Custom"
	_refresh_preview()

func _on_layer_selected(index: int, category: String, picker: OptionButton) -> void:
	var selection: Dictionary = _working.get("layer_selection", {})
	selection[category] = picker.get_item_metadata(index)
	_working["layer_selection"] = selection
	_preset_name = "Custom"
	_refresh_preview()

func _on_color_changed(color: Color, key: String) -> void:
	_working[key] = color
	_preset_name = "Custom"
	_refresh_preview()

func _randomize() -> void:
	_seed += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	for key: String in COLOR_FIELDS:
		var color := Color.from_hsv(rng.randf(), rng.randf_range(0.45, 0.85), rng.randf_range(0.55, 0.95))
		_working[key] = color
		(_pickers[key] as ColorPickerButton).color = color
	_working["seed"] = _seed
	_preset_name = "Custom"
	_refresh_preview()

func _refresh_preview() -> void:
	if _preview == null:
		return
	var texture: Texture2D = CharacterAppearance.make_texture(_working)
	if texture == null:
		_status.text = "Preview gagal dibuat; tampilan asli tetap dipakai."
		return
	var atlas := AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(0, 0, 64, 64)
	_preview.texture = atlas
	if is_instance_valid(_current_preset_label):
		_current_preset_label.text = _preset_name
	_status.text = "Preview aktif • Terapkan untuk menyimpan."

func _apply() -> void:
	if _ryu == null:
		return
	_ryu.apply_appearance(_working, true)
	_applied = _working.duplicate(true)
	_close(true)

func _close(applied: bool = false) -> void:
	if is_instance_valid(_ryu) and not applied:
		_ryu.apply_appearance(_applied, false)
	get_tree().paused = false
	queue_free()

func _panel_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color("101c2b")
	s.border_color = Color("435d78")
	s.set_border_width_all(1)
	s.set_corner_radius_all(12)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s


func _card_style(accent: Color, highlighted: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("1b2a3c") if not highlighted else Color("22384b")
	style.border_color = accent if highlighted else Color("344b63")
	style.set_border_width_all(1)
	style.border_width_left = 3
	style.set_corner_radius_all(9)
	style.content_margin_left = 10
	style.content_margin_right = 8
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	return style

func _style_button(button: Button, accent: Color) -> void:
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("1b2a3c") if state != "pressed" else Color("244354")
		style.border_color = accent if state != "disabled" else Color("34465a")
		style.set_border_width_all(1)
		style.set_corner_radius_all(8)
		button.add_theme_stylebox_override(state, style)
	button.add_theme_color_override("font_color", Color("e7f0fa"))
	button.add_theme_font_size_override("font_size", 11)

func _subpanel_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color("1a2a42")
	s.border_color = Color("344e6b")
	s.set_border_width_all(1)
	s.set_corner_radius_all(7)
	return s
