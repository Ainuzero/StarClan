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
var _panel: PanelContainer
var _content_root: Control
var _preview_panel: PanelContainer
var _picker_panel: PanelContainer
var _preset_scroll: ScrollContainer
var _category_row: HBoxContainer
var _item_grid: GridContainer
var _selected_category := "torso"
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
static var _preset_thumbnail_cache: Dictionary = {}
static var _item_texture_cache: Dictionary = {}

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
	dim.name = "DimBackground"
	dim.color = Color(0.008, 0.016, 0.03, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	_panel = PanelContainer.new()
	_panel.name = "WardrobePanel"
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.offset_left = 12
	_panel.offset_top = 12
	_panel.offset_right = -12
	_panel.offset_bottom = -12
	_panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(_panel)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 9)
	_panel.add_child(root)

	var header := HBoxContainer.new()
	header.custom_minimum_size.y = 42
	root.add_child(header)
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 0)
	header.add_child(title_box)
	var title := Label.new()
	title.text = "WARDROBE"
	title.add_theme_font_size_override("font_size", 17)
	title.add_theme_color_override("font_color", Color("edf5ff"))
	title_box.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Kamar Ryu  •  2D Character Equipment"
	subtitle.add_theme_font_size_override("font_size", 9)
	subtitle.add_theme_color_override("font_color", Color("91abc4"))
	title_box.add_child(subtitle)
	var close := Button.new()
	close.text = "×"
	close.custom_minimum_size = Vector2(44, 40)
	close.focus_mode = Control.FOCUS_NONE
	_style_button(close, Color("718ba6"))
	close.pressed.connect(_close)
	header.add_child(close)

	_content_root = Control.new()
	_content_root.name = "ContentRoot"
	_content_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(_content_root)

	_preview_panel = PanelContainer.new()
	_preview_panel.name = "PreviewPanel"
	_preview_panel.add_theme_stylebox_override("panel", _subpanel_style())
	_content_root.add_child(_preview_panel)
	var preview_box := VBoxContainer.new()
	preview_box.add_theme_constant_override("separation", 5)
	preview_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_preview_panel.add_child(preview_box)
	var preview_caption := Label.new()
	preview_caption.text = "LIVE 2D PREVIEW"
	preview_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview_caption.add_theme_font_size_override("font_size", 9)
	preview_caption.add_theme_color_override("font_color", Color("8fb8ce"))
	preview_box.add_child(preview_caption)
	var sprite_stage := CenterContainer.new()
	sprite_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sprite_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_box.add_child(sprite_stage)
	_preview = TextureRect.new()
	_preview.name = "CharacterSprite"
	_preview.custom_minimum_size = Vector2(92, 104)
	_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite_stage.add_child(_preview)
	_current_preset_label = Label.new()
	_current_preset_label.text = _preset_name
	_current_preset_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_current_preset_label.add_theme_font_size_override("font_size", 12)
	_current_preset_label.add_theme_color_override("font_color", Color("f0f6ff"))
	preview_box.add_child(_current_preset_label)
	var sprite_note := Label.new()
	sprite_note.text = "PIXEL SPRITE  •  LPC"
	sprite_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sprite_note.add_theme_font_size_override("font_size", 8)
	sprite_note.add_theme_color_override("font_color", Color("829bb3"))
	preview_box.add_child(sprite_note)

	_picker_panel = PanelContainer.new()
	_picker_panel.name = "PickerPanel"
	_picker_panel.add_theme_stylebox_override("panel", _subpanel_style())
	_content_root.add_child(_picker_panel)
	var picker_box := VBoxContainer.new()
	picker_box.add_theme_constant_override("separation", 7)
	_picker_panel.add_child(picker_box)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	picker_box.add_child(tabs)
	_tab_presets = Button.new()
	_tab_presets.text = "SET PAKAIAN"
	_tab_presets.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_presets.custom_minimum_size.y = 38
	_tab_presets.focus_mode = Control.FOCUS_NONE
	_style_button(_tab_presets, Color("68b8c4"))
	_tab_presets.pressed.connect(_set_tab.bind(false))
	tabs.add_child(_tab_presets)
	_tab_custom = Button.new()
	_tab_custom.text = "CUSTOM"
	_tab_custom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_custom.custom_minimum_size.y = 38
	_tab_custom.focus_mode = Control.FOCUS_NONE
	_style_button(_tab_custom, Color("68b8c4"))
	_tab_custom.pressed.connect(_set_tab.bind(true))
	tabs.add_child(_tab_custom)

	_preset_scroll = ScrollContainer.new()
	_preset_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_preset_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preset_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	picker_box.add_child(_preset_scroll)
	_preset_grid = GridContainer.new()
	_preset_grid.name = "PresetGrid"
	_preset_grid.columns = 2
	_preset_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preset_grid.add_theme_constant_override("h_separation", 7)
	_preset_grid.add_theme_constant_override("v_separation", 7)
	_preset_scroll.add_child(_preset_grid)
	for preset: Dictionary in PRESETS:
		var card := Button.new()
		card.custom_minimum_size = Vector2(0, 74)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.focus_mode = Control.FOCUS_NONE
		card.add_theme_stylebox_override("normal", _card_style(Color(str(preset["accent"])), false))
		card.add_theme_stylebox_override("hover", _card_style(Color(str(preset["accent"])), true))
		card.add_theme_stylebox_override("pressed", _card_style(Color(str(preset["accent"])), true))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 7)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(row)
		var thumb := TextureRect.new()
		thumb.custom_minimum_size = Vector2(42, 54)
		thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		thumb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		thumb.texture = _make_preset_thumbnail(preset)
		thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(thumb)
		var labels := VBoxContainer.new()
		labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		labels.alignment = BoxContainer.ALIGNMENT_CENTER
		labels.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(labels)
		var name_label := Label.new()
		name_label.text = str(preset["name"])
		name_label.add_theme_font_size_override("font_size", 10)
		name_label.add_theme_color_override("font_color", Color("edf5ff"))
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		labels.add_child(name_label)
		var desc := Label.new()
		desc.text = str(preset["desc"])
		desc.add_theme_font_size_override("font_size", 8)
		desc.add_theme_color_override("font_color", Color("9bb2c8"))
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		labels.add_child(desc)
		card.pressed.connect(_apply_preset.bind(str(preset["id"])))
		_preset_grid.add_child(card)

	_custom_box = VBoxContainer.new()
	_custom_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_custom_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_custom_box.add_theme_constant_override("separation", 6)
	picker_box.add_child(_custom_box)
	_build_custom_controls()

	_status = Label.new()
	_status.text = "Pilih outfit, lalu sesuaikan bagian-bagiannya di Custom."
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.add_theme_font_size_override("font_size", 9)
	_status.add_theme_color_override("font_color", Color("a9c0d8"))
	root.add_child(_status)
	var footer := HBoxContainer.new()
	footer.custom_minimum_size.y = 42
	footer.add_theme_constant_override("separation", 7)
	root.add_child(footer)
	var hint := Label.new()
	hint.text = "PERUBAHAN SEMENTARA"
	hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 8)
	hint.add_theme_color_override("font_color", Color("7893ad"))
	footer.add_child(hint)
	var cancel := Button.new()
	cancel.text = "Batal"
	cancel.custom_minimum_size = Vector2(76, 40)
	cancel.focus_mode = Control.FOCUS_NONE
	_style_button(cancel, Color("71839b"))
	cancel.pressed.connect(_close)
	footer.add_child(cancel)
	var apply := Button.new()
	apply.text = "Terapkan"
	apply.custom_minimum_size = Vector2(100, 40)
	apply.focus_mode = Control.FOCUS_NONE
	_style_button(apply, Color("68b8c4"))
	apply.pressed.connect(_apply)
	footer.add_child(apply)
	get_viewport().size_changed.connect(_layout_wardrobe)
	_layout_wardrobe()
	_set_tab(false)


func _layout_wardrobe() -> void:
	if not is_instance_valid(_content_root):
		return
	var view := get_viewport().get_visible_rect().size
	var portrait := view.x / maxf(view.y, 1.0) < 1.15
	if portrait:
		_preview_panel.anchor_left = 0.0
		_preview_panel.anchor_right = 1.0
		_preview_panel.anchor_top = 0.0
		_preview_panel.anchor_bottom = 0.0
		_preview_panel.offset_left = 0
		_preview_panel.offset_top = 0
		_preview_panel.offset_right = 0
		_preview_panel.offset_bottom = 116
		_picker_panel.anchor_left = 0.0
		_picker_panel.anchor_right = 1.0
		_picker_panel.anchor_top = 0.0
		_picker_panel.anchor_bottom = 1.0
		_picker_panel.offset_left = 0
		_picker_panel.offset_top = 124
		_picker_panel.offset_right = 0
		_picker_panel.offset_bottom = 0
		_preview_panel.custom_minimum_size = Vector2(0, 116)
		_preview.custom_minimum_size = Vector2(72, 80)
	else:
		_preview_panel.anchor_left = 0.0
		_preview_panel.anchor_right = 0.34
		_preview_panel.anchor_top = 0.0
		_preview_panel.anchor_bottom = 1.0
		_preview_panel.offset_left = 0
		_preview_panel.offset_top = 0
		_preview_panel.offset_right = -7
		_preview_panel.offset_bottom = 0
		_picker_panel.anchor_left = 0.34
		_picker_panel.anchor_right = 1.0
		_picker_panel.anchor_top = 0.0
		_picker_panel.anchor_bottom = 1.0
		_picker_panel.offset_left = 7
		_picker_panel.offset_top = 0
		_picker_panel.offset_right = 0
		_picker_panel.offset_bottom = 0
		_preview_panel.custom_minimum_size = Vector2(116, 0)
		_preview.custom_minimum_size = Vector2(92, 112)
	_preview_panel.queue_sort()
	_picker_panel.queue_sort()
	if is_instance_valid(_item_grid):
		_item_grid.columns = 2 if portrait else (4 if view.x >= 1000.0 else 3)
	if is_instance_valid(_preset_grid):
		_preset_grid.columns = 2 if portrait else (3 if view.x >= 1000.0 else 2)


func _make_preset_thumbnail(preset: Dictionary) -> Texture2D:
	var preset_id := str(preset.get("id", ""))
	if _preset_thumbnail_cache.has(preset_id):
		return _preset_thumbnail_cache[preset_id]
	var look := _working.duplicate(true)
	var selection: Dictionary = CharacterAppearance.get_layer_defaults().duplicate(true)
	var keywords: Dictionary = preset.get("keywords", {})
	for category: Variant in keywords:
		var best_id := ""
		var best_score := 0
		for option: Dictionary in CharacterAppearance.get_layer_options(str(category)):
			var searchable := (str(option.get("name", "")) + " " + str(option.get("type_name", "")) + " " + str(option.get("id", ""))).to_lower()
			var score := 0
			for term: Variant in keywords[category]:
				if searchable.contains(str(term).to_lower()):
					score += 1
			if score > best_score:
				best_score = score
				best_id = str(option.get("id", ""))
		if not best_id.is_empty():
			selection[str(category)] = best_id
	look["layer_selection"] = selection
	look["suit_color"] = Color(str(preset["color"]))
	look["armor_color"] = Color(str(preset["accent"]))
	var sheet := CharacterAppearance.make_texture(look)
	if sheet == null:
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(0, 0, 64, 64)
	_preset_thumbnail_cache[preset_id] = atlas
	return atlas


func _build_custom_controls() -> void:
	var category_scroll := ScrollContainer.new()
	category_scroll.name = "CategoryScroll"
	category_scroll.custom_minimum_size.y = 38
	category_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	category_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_custom_box.add_child(category_scroll)
	_category_row = HBoxContainer.new()
	_category_row.add_theme_constant_override("separation", 5)
	category_scroll.add_child(_category_row)
	var categories := CharacterAppearance.get_layer_categories()
	for category: String in categories:
		var category_button := Button.new()
		category_button.text = category.replace("_", " ").capitalize()
		category_button.custom_minimum_size = Vector2(82, 34)
		category_button.focus_mode = Control.FOCUS_NONE
		_style_button(category_button, Color("68b8c4"))
		category_button.pressed.connect(_select_category.bind(category))
		_category_row.add_child(category_button)

	var item_scroll := ScrollContainer.new()
	item_scroll.name = "ItemScroll"
	item_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	item_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_custom_box.add_child(item_scroll)
	_item_grid = GridContainer.new()
	_item_grid.name = "ItemGrid"
	_item_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_item_grid.add_theme_constant_override("h_separation", 6)
	_item_grid.add_theme_constant_override("v_separation", 6)
	item_scroll.add_child(_item_grid)

	var color_title := Label.new()
	color_title.text = "PALET WARNA"
	color_title.add_theme_font_size_override("font_size", 9)
	color_title.add_theme_color_override("font_color", Color("8fb8ce"))
	_custom_box.add_child(color_title)
	var color_row := HBoxContainer.new()
	color_row.add_theme_constant_override("separation", 6)
	_custom_box.add_child(color_row)
	for key: String in COLOR_FIELDS:
		var picker := ColorPickerButton.new()
		picker.custom_minimum_size = Vector2(34, 32)
		picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		picker.color = _working.get(key, CharacterAppearance.DEFAULT_COLORS[key])
		picker.edit_alpha = false
		picker.tooltip_text = TITLES[key]
		picker.color_changed.connect(_on_color_changed.bind(key))
		color_row.add_child(picker)
		_pickers[key] = picker
	var randomize_button := Button.new()
	randomize_button.text = "Acak warna"
	randomize_button.custom_minimum_size.y = 34
	_style_button(randomize_button, Color("68b8c4"))
	randomize_button.pressed.connect(_randomize)
	_custom_box.add_child(randomize_button)
	_select_category(_selected_category if categories.has(_selected_category) else (categories[0] if not categories.is_empty() else ""))


func _select_category(category: String) -> void:
	_selected_category = category
	if not is_instance_valid(_item_grid):
		return
	for child: Node in _category_row.get_children():
		if child is Button:
			var button := child as Button
			var selected := button.text.to_lower() == category.replace("_", " ").to_lower()
			button.add_theme_stylebox_override("normal", _card_style(Color("68b8c4") if selected else Color("40566d"), selected))
	_refresh_item_grid()


func _refresh_item_grid() -> void:
	if not is_instance_valid(_item_grid):
		return
	for child: Node in _item_grid.get_children():
		child.queue_free()
	var options := CharacterAppearance.get_layer_options(_selected_category)
	var selection: Dictionary = _working.get("layer_selection", {})
	var selected_id := str(selection.get(_selected_category, ""))
	var view := get_viewport().get_visible_rect().size
	var portrait := view.x / maxf(view.y, 1.0) < 1.15
	_item_grid.columns = 2 if portrait else (4 if view.x >= 1000.0 else 3)
	for option: Dictionary in options:
		var item_id := str(option.get("id", ""))
		var active := item_id == selected_id
		var card := Button.new()
		card.custom_minimum_size = Vector2(0, 66)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.focus_mode = Control.FOCUS_NONE
		card.add_theme_stylebox_override("normal", _card_style(Color("68b8c4") if active else Color("40566d"), active))
		card.add_theme_stylebox_override("hover", _card_style(Color("68b8c4"), true))
		card.add_theme_stylebox_override("pressed", _card_style(Color("68b8c4"), true))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 5)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(row)
		var thumb := TextureRect.new()
		thumb.custom_minimum_size = Vector2(42, 50)
		thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		thumb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var runtime: Dictionary = option.get("runtime", {})
		var idle_path := str(runtime.get("idle", ""))
		if not idle_path.is_empty():
			if _item_texture_cache.has(idle_path):
				thumb.texture = _item_texture_cache[idle_path]
			elif ResourceLoader.exists(idle_path):
				var source := load(idle_path) as Texture2D
				if source != null:
					var atlas := AtlasTexture.new()
					atlas.atlas = source
					atlas.region = Rect2(0, 0, 64, 64)
					_item_texture_cache[idle_path] = atlas
					thumb.texture = atlas
		row.add_child(thumb)
		var label := Label.new()
		var item_name := str(option.get("name", option.get("type_name", item_id)))
		label.text = ("✓ " if active else "") + item_name
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_font_size_override("font_size", 8)
		label.add_theme_color_override("font_color", Color("e7f0fa"))
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(label)
		card.pressed.connect(_on_item_card_pressed.bind(item_id))
		_item_grid.add_child(card)


func _on_item_card_pressed(item_id: String) -> void:
	var selection: Dictionary = _working.get("layer_selection", {})
	selection[_selected_category] = item_id
	_working["layer_selection"] = selection
	_preset_name = "Custom"
	_refresh_preview()
	_refresh_item_grid()


func _set_tab(show_custom: bool) -> void:
	_show_custom = show_custom
	if is_instance_valid(_preset_scroll):
		_preset_scroll.visible = not show_custom
	if is_instance_valid(_custom_box):
		_custom_box.visible = show_custom
	if is_instance_valid(_tab_presets):
		_tab_presets.disabled = not show_custom
		_tab_presets.modulate = Color("ffffff") if not show_custom else Color("91a5b9")
	if is_instance_valid(_tab_custom):
		_tab_custom.disabled = show_custom
		_tab_custom.modulate = Color("ffffff") if show_custom else Color("91a5b9")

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
	_refresh_item_grid()
	_set_tab(false)
	_status.text = _preset_name + " dipilih • " + str(matched) + " kategori cocok. Bisa diubah di Custom."

func _randomize_layers() -> void:
	_seed += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	var selection: Dictionary = _working.get("layer_selection", {}).duplicate(true)
	for category: String in CharacterAppearance.get_layer_categories():
		var options := CharacterAppearance.get_layer_options(category)
		if options.is_empty():
			continue
		var option: Dictionary = options[rng.randi_range(0, options.size() - 1)]
		selection[category] = str(option.get("id", ""))
	_working["layer_selection"] = selection
	_working["seed"] = _seed
	_preset_name = "Custom"
	_refresh_preview()
	_refresh_item_grid()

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
