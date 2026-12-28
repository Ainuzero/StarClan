class_name WardrobePanel
extends CanvasLayer
## Apollo sci-fi mobile Wardrobe Studio with crisp native UI, labeled presets,
## layered LPC customization, color swatches, and live character preview.

const COL_BACKDROP: Color = Color("#050B12B8")
const COL_BG: Color = Color("#0E1928")
const COL_SURFACE: Color = Color("#152438")
const COL_CARD: Color = Color("#1B2D44")
const COL_CARD_ACTIVE: Color = Color("#203B52")
const COL_BORDER: Color = Color("#3D5B78")
const COL_TEAL: Color = Color("#68B8C4")
const COL_GOLD: Color = Color("#FFD94D")
const COL_TEXT: Color = Color("#E7F0FA")
const COL_MUTED: Color = Color("#8FA3B8")
const COL_DANGER: Color = Color("#E85D5D")

const COLOR_FIELDS: Array[String] = ["hair_color", "skin_color", "suit_color", "armor_color"]
const COLOR_LABELS: Dictionary = {
	"hair_color": "Rambut",
	"skin_color": "Kulit",
	"suit_color": "Baju",
	"armor_color": "Armor",
}
const CATEGORY_LABELS: Dictionary = {
	"body": "Tubuh",
	"head": "Kepala",
	"eyes": "Mata",
	"hair": "Rambut",
	"torso": "Baju",
	"torso_armor": "Armor",
	"legs": "Celana",
	"leg_armor": "Pelindung",
	"feet": "Sepatu",
	"hands": "Tangan",
	"gloves": "Sarung",
	"cape": "Jubah",
	"headwear": "Topi",
	"accessories": "Aksesori",
	"neckwear": "Leher",
	"weapon": "Senjata",
	"shield": "Perisai",
}

const PRESETS: Array[Dictionary] = [
	{
		"id": "astronaut",
		"name": "Astronaut",
		"desc": "Eksplorasi antariksa",
		"accent": "#68B8C4",
		"hair_color": "#2D2A3D",
		"suit_color": "#D9E4ED",
		"armor_color": "#41536B",
		"keywords": {"torso": ["spacesuit", "jumpsuit", "suit", "shirt"], "legs": ["pants", "trousers"], "feet": ["boots"]},
	},
	{
		"id": "captain",
		"name": "Kapten Saber",
		"desc": "Seragam biru-emas",
		"accent": "#FFD94D",
		"hair_color": "#1E2233",
		"suit_color": "#2B4A6F",
		"armor_color": "#C99A3B",
		"keywords": {"torso": ["jacket", "coat", "tunic", "vest"], "legs": ["pants"], "feet": ["boots"]},
	},
	{
		"id": "battle",
		"name": "Battle Gear",
		"desc": "Pelindung tempur",
		"accent": "#E85D5D",
		"hair_color": "#2A2429",
		"suit_color": "#38414F",
		"armor_color": "#9B3D3A",
		"keywords": {"torso_armor": ["plate", "armor", "chainmail"], "leg_armor": ["plate", "armor"], "headwear": ["helm", "helmet"]},
	},
	{
		"id": "mechanic",
		"name": "Teknisi",
		"desc": "Praktis & santai",
		"accent": "#F0A85B",
		"hair_color": "#3B2F2F",
		"suit_color": "#4B5D6E",
		"armor_color": "#D4883A",
		"keywords": {"torso": ["vest", "shirt", "longsleeve"], "gloves": ["gloves"], "feet": ["boots"]},
	},
	{
		"id": "scout",
		"name": "Pengintai",
		"desc": "Ringan & lincah",
		"accent": "#5CE08C",
		"hair_color": "#2C353D",
		"suit_color": "#2F5149",
		"armor_color": "#4A665E",
		"keywords": {"cape": ["cape", "cloak"], "legs": ["pants"], "feet": ["boots"]},
	},
	{
		"id": "casual",
		"name": "Santai",
		"desc": "Harian di kabin",
		"accent": "#8AA8D8",
		"hair_color": "#242838",
		"suit_color": "#647B99",
		"armor_color": "#3B4A5E",
		"keywords": {"torso": ["shirt", "tshirt", "longsleeve"], "legs": ["pants"]},
	},
]

var _ryu: Ryu = null
var _working: Dictionary = {}
var _applied: Dictionary = {}
var _selected_preset_id: String = ""
var _selected_category: String = "torso"
var _show_custom: bool = false
var _zoom: float = 2.0
var _seed: int = 1

var _preview_tex_rect: TextureRect = null
var _preset_name_label: Label = null
var _status_label: Label = null
var _tab_presets_btn: Button = null
var _tab_custom_btn: Button = null
var _presets_scroll: ScrollContainer = null
var _custom_box: VBoxContainer = null
var _preset_cards: Dictionary = {}
var _category_buttons: Dictionary = {}
var _item_grid: GridContainer = null
var _color_pickers: Dictionary = {}


func open_for(player: Ryu) -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ryu = player
	_applied = player.get_appearance()
	_working = _applied.duplicate(true)
	var saved_layers: Variant = _working.get("layer_selection", {})
	if typeof(saved_layers) != TYPE_DICTIONARY or (saved_layers as Dictionary).is_empty():
		_working["layer_selection"] = CharacterAppearance.get_layer_defaults()
	_seed = int(_working.get("seed", 1))
	_build_ui()
	_refresh_preview()
	_set_tab(false)
	get_tree().paused = true


func _build_ui() -> void:
	var backdrop: ColorRect = ColorRect.new()
	backdrop.color = COL_BACKDROP
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(backdrop)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	add_child(margin)

	var window: PanelContainer = PanelContainer.new()
	window.add_theme_stylebox_override("panel", _panel_style(COL_BG, COL_BORDER, 2, 6))
	margin.add_child(window)

	var root_vbox: VBoxContainer = VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 6)
	window.add_child(root_vbox)

	_build_header(root_vbox)

	var body_hbox: HBoxContainer = HBoxContainer.new()
	body_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hbox.add_theme_constant_override("separation", 8)
	root_vbox.add_child(body_hbox)

	_build_preview_column(body_hbox)
	_build_editor_column(body_hbox)

	_build_footer(root_vbox)


func _build_header(parent: VBoxContainer) -> void:
	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 6)
	parent.add_child(header)

	var accent_bar: ColorRect = ColorRect.new()
	accent_bar.color = COL_GOLD
	accent_bar.custom_minimum_size = Vector2(3.0, 14.0)
	header.add_child(accent_bar)

	var title: Label = Label.new()
	title.text = "LEMARI PAKAIAN RYU"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 10)
	title.add_theme_color_override("font_color", COL_TEXT)
	header.add_child(title)

	var close_btn: Button = _make_button("Tutup", COL_CARD, COL_BORDER, COL_TEXT, Vector2(46.0, 20.0))
	close_btn.pressed.connect(_close.bind(false))
	header.add_child(close_btn)


func _build_preview_column(parent: HBoxContainer) -> void:
	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(130.0, 0.0)
	card.add_theme_stylebox_override("panel", _panel_style(COL_SURFACE, COL_BORDER, 1, 5))
	parent.add_child(card)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 5)
	card.add_child(vbox)

	var stage: PanelContainer = PanelContainer.new()
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.add_theme_stylebox_override("panel", _panel_style(Color("#0B1522"), Color("#2E4A66"), 1, 4))
	vbox.add_child(stage)

	_preview_tex_rect = TextureRect.new()
	_preview_tex_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_preview_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stage.add_child(_preview_tex_rect)

	_preset_name_label = Label.new()
	_preset_name_label.text = "Tampilan Saat Ini"
	_preset_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_preset_name_label.add_theme_font_size_override("font_size", 8)
	_preset_name_label.add_theme_color_override("font_color", COL_GOLD)
	vbox.add_child(_preset_name_label)

	var controls: HBoxContainer = HBoxContainer.new()
	controls.alignment = BoxContainer.ALIGNMENT_CENTER
	controls.add_theme_constant_override("separation", 4)
	vbox.add_child(controls)

	var zoom_out: Button = _make_button("-", COL_CARD, COL_BORDER, COL_TEXT, Vector2(28.0, 22.0))
	zoom_out.pressed.connect(_change_zoom.bind(-0.25))
	controls.add_child(zoom_out)

	var zoom_in: Button = _make_button("+", COL_CARD, COL_BORDER, COL_TEXT, Vector2(28.0, 22.0))
	zoom_in.pressed.connect(_change_zoom.bind(0.25))
	controls.add_child(zoom_in)

	var rand_btn: Button = _make_button("Acak", COL_CARD, COL_TEAL, COL_TEAL, Vector2(46.0, 22.0))
	rand_btn.pressed.connect(_randomize)
	controls.add_child(rand_btn)


func _build_editor_column(parent: HBoxContainer) -> void:
	var right_card: PanelContainer = PanelContainer.new()
	right_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_card.add_theme_stylebox_override("panel", _panel_style(COL_SURFACE, COL_BORDER, 1, 5))
	parent.add_child(right_card)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	right_card.add_child(vbox)

	var tab_row: HBoxContainer = HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 6)
	vbox.add_child(tab_row)

	_tab_presets_btn = _make_button("Preset", COL_CARD_ACTIVE, COL_GOLD, COL_GOLD, Vector2(0.0, 22.0))
	_tab_presets_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_presets_btn.pressed.connect(_set_tab.bind(false))
	tab_row.add_child(_tab_presets_btn)

	_tab_custom_btn = _make_button("Kustom", COL_CARD, COL_BORDER, COL_MUTED, Vector2(0.0, 22.0))
	_tab_custom_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_custom_btn.pressed.connect(_set_tab.bind(true))
	tab_row.add_child(_tab_custom_btn)

	_build_presets_view(vbox)
	_build_custom_view(vbox)


func _build_presets_view(parent: VBoxContainer) -> void:
	_presets_scroll = ScrollContainer.new()
	_presets_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_presets_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(_presets_scroll)

	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	_presets_scroll.add_child(grid)

	_preset_cards.clear()
	for preset: Dictionary in PRESETS:
		var preset_id: String = str(preset.get("id", ""))
		var accent: Color = Color(str(preset.get("accent", "#68B8C4")))
		var card_btn: Button = Button.new()
		card_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card_btn.custom_minimum_size = Vector2(0.0, 52.0)
		card_btn.focus_mode = Control.FOCUS_NONE
		card_btn.add_theme_stylebox_override("normal", _panel_style(COL_CARD, accent.darkened(0.35), 1, 4))
		card_btn.add_theme_stylebox_override("hover", _panel_style(COL_CARD_ACTIVE, accent, 1, 4))
		card_btn.add_theme_stylebox_override("pressed", _panel_style(COL_CARD_ACTIVE, COL_GOLD, 2, 4))
		card_btn.pressed.connect(_apply_preset.bind(preset_id))

		var hbox: HBoxContainer = HBoxContainer.new()
		hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_theme_constant_override("separation", 6)
		card_btn.add_child(hbox)

		var pad_l: Control = Control.new()
		pad_l.custom_minimum_size = Vector2(2.0, 0.0)
		hbox.add_child(pad_l)

		var thumb: TextureRect = TextureRect.new()
		thumb.custom_minimum_size = Vector2(36.0, 36.0)
		thumb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var thumb_look: Dictionary = _build_preset_look(preset)
		thumb.texture = _extract_front_frame(CharacterAppearance.make_texture(thumb_look))
		hbox.add_child(thumb)

		var info: VBoxContainer = VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.alignment = BoxContainer.ALIGNMENT_CENTER
		info.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.add_theme_constant_override("separation", 1)
		hbox.add_child(info)

		var name_lbl: Label = Label.new()
		name_lbl.text = str(preset.get("name", ""))
		name_lbl.add_theme_font_size_override("font_size", 9)
		name_lbl.add_theme_color_override("font_color", COL_TEXT)
		info.add_child(name_lbl)

		var desc_lbl: Label = Label.new()
		desc_lbl.text = str(preset.get("desc", ""))
		desc_lbl.add_theme_font_size_override("font_size", 7)
		desc_lbl.add_theme_color_override("font_color", COL_MUTED)
		info.add_child(desc_lbl)

		var bar: ColorRect = ColorRect.new()
		bar.color = accent
		bar.custom_minimum_size = Vector2(3.0, 0.0)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(bar)

		_preset_cards[preset_id] = card_btn
		grid.add_child(card_btn)


func _build_custom_view(parent: VBoxContainer) -> void:
	_custom_box = VBoxContainer.new()
	_custom_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_custom_box.add_theme_constant_override("separation", 5)
	_custom_box.visible = false
	parent.add_child(_custom_box)

	var cat_scroll: ScrollContainer = ScrollContainer.new()
	cat_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cat_scroll.custom_minimum_size = Vector2(0.0, 24.0)
	_custom_box.add_child(cat_scroll)

	var cat_row: HBoxContainer = HBoxContainer.new()
	cat_row.add_theme_constant_override("separation", 4)
	cat_scroll.add_child(cat_row)

	var categories: Array[String] = CharacterAppearance.get_layer_categories()
	if not categories.is_empty() and not categories.has(_selected_category):
		_selected_category = categories[0]
	_category_buttons.clear()
	for cat: String in categories:
		var lbl: String = str(CATEGORY_LABELS.get(cat, cat.capitalize()))
		var btn: Button = _make_button(lbl, COL_CARD, COL_BORDER, COL_TEXT, Vector2(0.0, 20.0))
		btn.pressed.connect(_select_category.bind(cat))
		_category_buttons[cat] = btn
		cat_row.add_child(btn)

	var item_scroll: ScrollContainer = ScrollContainer.new()
	item_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	item_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_custom_box.add_child(item_scroll)

	_item_grid = GridContainer.new()
	_item_grid.columns = 2
	_item_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_item_grid.add_theme_constant_override("h_separation", 4)
	_item_grid.add_theme_constant_override("v_separation", 4)
	item_scroll.add_child(_item_grid)

	var color_row: HBoxContainer = HBoxContainer.new()
	color_row.add_theme_constant_override("separation", 6)
	_custom_box.add_child(color_row)

	_color_pickers.clear()
	for field: String in COLOR_FIELDS:
		var item_box: HBoxContainer = HBoxContainer.new()
		item_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		item_box.add_theme_constant_override("separation", 3)
		color_row.add_child(item_box)

		var clbl: Label = Label.new()
		clbl.text = str(COLOR_LABELS.get(field, field))
		clbl.add_theme_font_size_override("font_size", 7)
		clbl.add_theme_color_override("font_color", COL_MUTED)
		item_box.add_child(clbl)

		var picker: ColorPickerButton = ColorPickerButton.new()
		picker.custom_minimum_size = Vector2(24.0, 18.0)
		picker.color = Color(str(_working.get(field, "#ffffff")))
		picker.color_changed.connect(_on_color_changed.bind(field))
		_color_pickers[field] = picker
		item_box.add_child(picker)

	_refresh_item_grid()


func _build_footer(parent: VBoxContainer) -> void:
	var footer: HBoxContainer = HBoxContainer.new()
	footer.add_theme_constant_override("separation", 6)
	parent.add_child(footer)

	_status_label = Label.new()
	_status_label.text = "Pilih preset atau ubah layer, lalu ketuk Terapkan."
	_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_label.add_theme_font_size_override("font_size", 7)
	_status_label.add_theme_color_override("font_color", COL_MUTED)
	footer.add_child(_status_label)

	var cancel_btn: Button = _make_button("Batal", COL_CARD, COL_DANGER, COL_TEXT, Vector2(54.0, 24.0))
	cancel_btn.pressed.connect(_close.bind(false))
	footer.add_child(cancel_btn)

	var apply_btn: Button = _make_button("Terapkan", Color("#255A66"), COL_GOLD, COL_GOLD, Vector2(72.0, 24.0))
	apply_btn.pressed.connect(_apply)
	footer.add_child(apply_btn)


func _set_tab(show_custom: bool) -> void:
	_show_custom = show_custom
	if _presets_scroll != null:
		_presets_scroll.visible = not show_custom
	if _custom_box != null:
		_custom_box.visible = show_custom
	if _tab_presets_btn != null:
		_tab_presets_btn.add_theme_stylebox_override(
			"normal",
			_panel_style(COL_CARD_ACTIVE if not show_custom else COL_CARD, COL_GOLD if not show_custom else COL_BORDER, 1, 4)
		)
		_tab_presets_btn.add_theme_color_override("font_color", COL_GOLD if not show_custom else COL_MUTED)
	if _tab_custom_btn != null:
		_tab_custom_btn.add_theme_stylebox_override(
			"normal",
			_panel_style(COL_CARD_ACTIVE if show_custom else COL_CARD, COL_GOLD if show_custom else COL_BORDER, 1, 4)
		)
		_tab_custom_btn.add_theme_color_override("font_color", COL_GOLD if show_custom else COL_MUTED)


func _select_category(cat: String) -> void:
	_selected_category = cat
	for key: Variant in _category_buttons.keys():
		var btn: Button = _category_buttons[key] as Button
		var active: bool = str(key) == cat
		btn.add_theme_stylebox_override(
			"normal",
			_panel_style(COL_CARD_ACTIVE if active else COL_CARD, COL_TEAL if active else COL_BORDER, 1, 3)
		)
		btn.add_theme_color_override("font_color", COL_TEAL if active else COL_TEXT)
	_refresh_item_grid()


func _refresh_item_grid() -> void:
	if _item_grid == null:
		return
	for child: Node in _item_grid.get_children():
		child.queue_free()
	var options: Array[Dictionary] = CharacterAppearance.get_layer_options(_selected_category)
	var layers: Dictionary = _working.get("layer_selection", {}) as Dictionary
	var current_id: String = str(layers.get(_selected_category, ""))
	for opt: Dictionary in options:
		var opt_id: String = str(opt.get("id", ""))
		var opt_name: String = str(opt.get("name", opt_id))
		if opt_name.length() > 16:
			opt_name = opt_name.substr(0, 15) + "…"
		var active: bool = opt_id == current_id
		var btn: Button = _make_button(
			opt_name,
			COL_CARD_ACTIVE if active else COL_CARD,
			COL_GOLD if active else COL_BORDER,
			COL_GOLD if active else COL_TEXT,
			Vector2(0.0, 22.0)
		)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(_select_layer_item.bind(_selected_category, opt_id, str(opt.get("name", opt_id))))
		_item_grid.add_child(btn)


func _select_layer_item(category: String, item_id: String, item_name: String) -> void:
	var layers: Dictionary = (_working.get("layer_selection", {}) as Dictionary).duplicate(true)
	layers[category] = item_id
	_working["layer_selection"] = layers
	_selected_preset_id = ""
	if _preset_name_label != null:
		_preset_name_label.text = item_name
	_refresh_item_grid()
	_refresh_preview()


func _build_preset_look(preset: Dictionary) -> Dictionary:
	var look: Dictionary = _working.duplicate(true)
	look["hair_color"] = str(preset.get("hair_color", look.get("hair_color", "#2D2A3D")))
	look["suit_color"] = str(preset.get("suit_color", look.get("suit_color", "#D9E4ED")))
	look["armor_color"] = str(preset.get("armor_color", look.get("armor_color", "#41536B")))
	var layers: Dictionary = CharacterAppearance.get_layer_defaults().duplicate(true)
	var kw_map: Dictionary = preset.get("keywords", {}) as Dictionary
	for cat_key: Variant in kw_map.keys():
		var cat: String = str(cat_key)
		var words: Array = kw_map[cat_key] as Array
		var matched: String = _find_matching_option(cat, words)
		if not matched.is_empty():
			layers[cat] = matched
	look["layer_selection"] = layers
	return look


func _find_matching_option(category: String, keywords: Array) -> String:
	var options: Array[Dictionary] = CharacterAppearance.get_layer_options(category)
	for kw: Variant in keywords:
		var needle: String = str(kw).to_lower()
		for opt: Dictionary in options:
			var hay: String = (str(opt.get("name", "")) + " " + str(opt.get("sprite_path", ""))).to_lower()
			if hay.contains(needle):
				return str(opt.get("id", ""))
	return ""


func _apply_preset(preset_id: String) -> void:
	for preset: Dictionary in PRESETS:
		if str(preset.get("id", "")) == preset_id:
			_selected_preset_id = preset_id
			_working = _build_preset_look(preset)
			if _preset_name_label != null:
				_preset_name_label.text = str(preset.get("name", "Preset"))
			_sync_color_pickers()
			_refresh_preview()
			_highlight_selected_preset()
			return


func _highlight_selected_preset() -> void:
	for preset: Dictionary in PRESETS:
		var pid: String = str(preset.get("id", ""))
		var card: Button = _preset_cards.get(pid, null) as Button
		if card == null:
			continue
		var accent: Color = Color(str(preset.get("accent", "#68B8C4")))
		var active: bool = pid == _selected_preset_id
		card.add_theme_stylebox_override(
			"normal",
			_panel_style(COL_CARD_ACTIVE if active else COL_CARD, COL_GOLD if active else accent.darkened(0.35), 2 if active else 1, 4)
		)


func _on_color_changed(color: Color, field: String) -> void:
	_working[field] = "#" + color.to_html(false)
	_selected_preset_id = ""
	_refresh_preview()


func _sync_color_pickers() -> void:
	for field: String in COLOR_FIELDS:
		var picker: ColorPickerButton = _color_pickers.get(field, null) as ColorPickerButton
		if picker != null:
			picker.color = Color(str(_working.get(field, "#FFFFFF")))


func _randomize() -> void:
	_seed += 1
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = _seed * 7919
	var layers: Dictionary = (_working.get("layer_selection", {}) as Dictionary).duplicate(true)
	for cat: String in CharacterAppearance.get_layer_categories():
		var opts: Array[Dictionary] = CharacterAppearance.get_layer_options(cat)
		if not opts.is_empty():
			layers[cat] = str(opts[rng.randi_range(0, opts.size() - 1)].get("id", ""))
	_working["layer_selection"] = layers
	_working["seed"] = _seed
	if _preset_name_label != null:
		_preset_name_label.text = "Acak #%d" % _seed
	_selected_preset_id = ""
	_highlight_selected_preset()
	_refresh_item_grid()
	_refresh_preview()


func _change_zoom(delta: float) -> void:
	_zoom = clampf(_zoom + delta, 1.0, 3.0)
	if _preview_tex_rect != null:
		_preview_tex_rect.scale = Vector2(_zoom * 0.55, _zoom * 0.55)
		_preview_tex_rect.pivot_offset = _preview_tex_rect.size * 0.5


func _refresh_preview() -> void:
	if _preview_tex_rect == null:
		return
	var sheet: Texture2D = CharacterAppearance.make_texture(_working)
	_preview_tex_rect.texture = _extract_front_frame(sheet)


func _extract_front_frame(sheet: Texture2D) -> Texture2D:
	if sheet == null:
		return null
	var atlas_tex: AtlasTexture = AtlasTexture.new()
	atlas_tex.atlas = sheet
	var fw: float = maxf(1.0, float(sheet.get_width()) / 12.0)
	var fh: float = maxf(1.0, float(sheet.get_height()) / 4.0)
	atlas_tex.region = Rect2(0.0, 0.0, fw, fh)
	return atlas_tex


func _apply() -> void:
	if _ryu != null:
		_ryu.apply_appearance(_working, true)
	_applied = _working.duplicate(true)
	_close(true)


func _close(applied: bool = false) -> void:
	if is_instance_valid(_ryu) and not applied:
		_ryu.apply_appearance(_applied, false)
	get_tree().paused = false
	queue_free()


func _make_button(label_text: String, bg: Color, border: Color, fg: Color, min_size: Vector2) -> Button:
	var btn: Button = Button.new()
	btn.text = label_text
	btn.custom_minimum_size = min_size
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 8)
	btn.add_theme_color_override("font_color", fg)
	btn.add_theme_color_override("font_hover_color", COL_GOLD)
	btn.add_theme_stylebox_override("normal", _panel_style(bg, border, 1, 3))
	btn.add_theme_stylebox_override("hover", _panel_style(COL_CARD_ACTIVE, COL_GOLD, 1, 3))
	btn.add_theme_stylebox_override("pressed", _panel_style(COL_CARD_ACTIVE, COL_TEAL, 1, 3))
	return btn


func _panel_style(bg: Color, border: Color, border_width: int, radius: int) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 4.0
	style.content_margin_right = 4.0
	style.content_margin_top = 4.0
	style.content_margin_bottom = 4.0
	return style
