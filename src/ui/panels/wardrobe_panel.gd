class_name WardrobePanel
extends CanvasLayer
## Floating color studio. Color changes preview immediately; Apply persists them.
const COLOR_FIELDS := ["hair_color", "skin_color", "suit_color", "armor_color"]
const TITLES := {"hair_color":"Rambut", "skin_color":"Kulit", "suit_color":"Pakaian", "armor_color":"Armor / aksen"}
var _ryu: Ryu
var _working: Dictionary = {}
var _applied: Dictionary = {}
var _preview: TextureRect
var _status: Label
var _pickers: Dictionary = {}
var _layer_selectors: Dictionary = {}
var _seed: int = 1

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
	dim.color = Color(0.015, 0.025, 0.05, 0.78)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var panel := PanelContainer.new()
	panel.name = "WardrobeWindow"
	panel.anchor_left = 0.5
	panel.anchor_top = 0.5
	panel.anchor_right = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -220
	panel.offset_top = -132
	panel.offset_right = 220
	panel.offset_bottom = 132
	panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(panel)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	panel.add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	var title := Label.new()
	title.text = "STUDIO KARAKTER"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color("eaf4ff"))
	header.add_child(title)
	var close := Button.new()
	close.text = "✕"
	close.custom_minimum_size = Vector2(34, 30)
	close.pressed.connect(_close)
	header.add_child(close)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(body)
	var preview_box := PanelContainer.new()
	preview_box.custom_minimum_size = Vector2(128, 0)
	preview_box.add_theme_stylebox_override("panel", _subpanel_style())
	body.add_child(preview_box)
	var pv := VBoxContainer.new()
	pv.alignment = BoxContainer.ALIGNMENT_CENTER
	preview_box.add_child(pv)
	_preview = TextureRect.new()
	_preview.custom_minimum_size = Vector2(112, 132)
	_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pv.add_child(_preview)
	var preview_label := Label.new()
	preview_label.text = "LIVE PREVIEW"
	preview_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview_label.add_theme_font_size_override("font_size", 9)
	pv.add_child(preview_label)
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(230, 170)
	body.add_child(scroll)
	var choices := VBoxContainer.new()
	choices.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choices.add_theme_constant_override("separation", 8)
	scroll.add_child(choices)
	for key: String in COLOR_FIELDS:
		var line := HBoxContainer.new()
		line.custom_minimum_size.y = 42
		choices.add_child(line)
		var label := Label.new()
		label.text = TITLES[key]
		label.custom_minimum_size = Vector2(94, 0)
		label.add_theme_font_size_override("font_size", 11)
		line.add_child(label)
		var picker := ColorPickerButton.new()
		picker.custom_minimum_size = Vector2(150, 34)
		picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		picker.color = _working.get(key, CharacterAppearance.DEFAULT_COLORS[key])
		picker.edit_alpha = false
		picker.color_changed.connect(_on_color_changed.bind(key))
		line.add_child(picker)
		_pickers[key] = picker
	var hint := Label.new()
	hint.text = "Pilih warna pada panel warna. Preview berubah langsung."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 9)
	hint.add_theme_color_override("font_color", Color("a9c0d8"))
	choices.add_child(hint)
	_add_layer_selectors(choices)
	var randomize_layers := Button.new()
	randomize_layers.text = "✦  Acak pakaian & aksesori"
	randomize_layers.pressed.connect(_randomize_layers)
	choices.add_child(randomize_layers)
	var randomize := Button.new()
	randomize.text = "✦  Acak kombinasi warna"
	randomize.pressed.connect(_randomize)
	choices.add_child(randomize)
	_status = Label.new()
	_status.text = "Perubahan belum diterapkan."
	_status.add_theme_font_size_override("font_size", 9)
	_status.add_theme_color_override("font_color", Color("a9c0d8"))
	root.add_child(_status)
	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	root.add_child(footer)
	var cancel := Button.new()
	cancel.text = "Tutup"
	cancel.pressed.connect(_close)
	footer.add_child(cancel)
	var apply := Button.new()
	apply.text = "Terapkan"
	apply.pressed.connect(_apply)
	footer.add_child(apply)


func _add_layer_selectors(parent: VBoxContainer) -> void:
	var categories := CharacterAppearance.get_layer_categories()
	if categories.is_empty():
		var unavailable := Label.new()
		unavailable.text = "Pilihan layer LPC akan tersedia setelah paket aset LPC dimuat."
		unavailable.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		unavailable.add_theme_font_size_override("font_size", 9)
		parent.add_child(unavailable)
		return
	var section := Label.new()
	section.text = "PAKAIAN & AKSESORI TERPISAH"
	section.add_theme_font_size_override("font_size", 10)
	section.add_theme_color_override("font_color", Color("9fd5e8"))
	parent.add_child(section)
	var selection: Dictionary = _working.get("layer_selection", {})
	for category: String in categories:
		var options := CharacterAppearance.get_layer_options(category)
		if options.is_empty():
			continue
		var line := HBoxContainer.new()
		line.custom_minimum_size.y = 30
		parent.add_child(line)
		var label := Label.new()
		label.text = category.replace("_", " ").capitalize()
		label.custom_minimum_size = Vector2(76, 0)
		label.add_theme_font_size_override("font_size", 9)
		line.add_child(label)
		var picker := OptionButton.new()
		picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		picker.custom_minimum_size = Vector2(130, 28)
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
	_refresh_preview()


func _on_layer_selected(index: int, category: String, picker: OptionButton) -> void:
	var selection: Dictionary = _working.get("layer_selection", {})
	selection[category] = picker.get_item_metadata(index)
	_working["layer_selection"] = selection
	_refresh_preview()

func _on_color_changed(color: Color, key: String) -> void:
	_working[key] = color
	_refresh_preview()

func _randomize() -> void:
	_seed += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	for key: String in COLOR_FIELDS:
		var color := Color.from_hsv(rng.randf(), rng.randf_range(0.55, 0.9), rng.randf_range(0.55, 0.95))
		_working[key] = color
		(_pickers[key] as ColorPickerButton).color = color
	_working["seed"] = _seed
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
	_status.text = "Preview aktif • Terapkan untuk menyimpan warna."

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
	s.bg_color = Color("111d31")
	s.border_color = Color("6689a9")
	s.set_border_width_all(1)
	s.set_corner_radius_all(10)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s

func _subpanel_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color("1a2a42")
	s.border_color = Color("344e6b")
	s.set_border_width_all(1)
	s.set_corner_radius_all(8)
	return s
