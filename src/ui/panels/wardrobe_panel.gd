class_name WardrobePanel
extends CanvasLayer
## Mobile-first character studio. Presets and manual layer/color editing share one preview.


const ATLAS_PATH := "res://assets/ui/wardrobe/wardrobe_ui_atlas.svg"
const ATLAS_REGIONS := {
	"panel_preview": Rect2(0, 0, 148, 160),
	"panel_picker": Rect2(152, 0, 180, 160),
	"panel_main": Rect2(336, 0, 176, 160),
	"card_normal": Rect2(0, 164, 96, 92),
	"card_selected": Rect2(100, 164, 96, 92),
	"tab_normal": Rect2(200, 164, 120, 40),
	"tab_selected": Rect2(324, 164, 120, 40),
	"tab_pill_normal": Rect2(200, 208, 90, 32),
	"tab_pill_selected": Rect2(294, 208, 90, 32),
	"button_apply_normal": Rect2(388, 208, 110, 40),
	"button_apply_pressed": Rect2(0, 260, 110, 40),
	"button_secondary_normal": Rect2(114, 260, 110, 40),
	"button_secondary_pressed": Rect2(228, 260, 110, 40),
	"button_ghost_normal": Rect2(342, 260, 80, 40),
	"button_ghost_pressed": Rect2(426, 260, 80, 40),
	"icon_close_normal": Rect2(0, 304, 32, 32),
	"icon_zoom_out_normal": Rect2(35, 304, 32, 32),
	"icon_zoom_in_normal": Rect2(69, 304, 32, 32),
	"icon_reset_normal": Rect2(103, 304, 32, 32),
	"icon_color_reset_normal": Rect2(137, 304, 32, 32),
	"category_body_normal": Rect2(0, 340, 36, 36),
	"category_body_selected": Rect2(0, 380, 36, 36),
	"category_hair_normal": Rect2(40, 340, 36, 36),
	"category_hair_selected": Rect2(40, 380, 36, 36),
	"category_torso_normal": Rect2(80, 340, 36, 36),
	"category_torso_selected": Rect2(80, 380, 36, 36),
	"category_legs_normal": Rect2(120, 340, 36, 36),
	"category_legs_selected": Rect2(120, 380, 36, 36),
	"category_boots_normal": Rect2(160, 340, 36, 36),
	"category_boots_selected": Rect2(160, 380, 36, 36),
	"category_gloves_normal": Rect2(200, 340, 36, 36),
	"category_gloves_selected": Rect2(200, 380, 36, 36),
	"category_helmet_normal": Rect2(240, 340, 36, 36),
	"category_helmet_selected": Rect2(240, 380, 36, 36),
	"category_backpack_normal": Rect2(280, 340, 36, 36),
	"category_backpack_selected": Rect2(280, 380, 36, 36),
	"category_belt_normal": Rect2(320, 340, 36, 36),
	"category_belt_selected": Rect2(320, 380, 36, 36)
}
const CATEGORY_ICONS := {
	"body":"body", "head":"body", "eyes":"body", "hair":"hair", "torso":"torso",
	"torso_armor":"torso", "legs":"legs", "leg_armor":"legs", "feet":"boots",
	"hands":"gloves", "gloves":"gloves", "cape":"backpack", "headwear":"helmet",
	"accessories":"backpack", "neckwear":"belt", "weapon":"backpack", "shield":"backpack"
}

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
var _atlas: Texture2D
var _zoom_label: Label
var _category_buttons: Dictionary = {}
var _preset_cards: Dictionary = {}
var _preset_thumbnail_nodes: Dictionary = {}
var _zoom := 1.0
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
var _selected_preset_id := ""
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
	_atlas = load(ATLAS_PATH) as Texture2D
	_build()
	_refresh_preview()
	get_tree().paused = true


func _build() -> void:
	layer = 250
	process_mode = Node.PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.name = "DimBackground"
	dim.color = Color(0.008, 0.016, 0.03, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	_panel = PanelContainer.new()
	_panel.name = "WardrobePanel"
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.offset_left = 8
	_panel.offset_top = 7
	_panel.offset_right = -8
	_panel.offset_bottom = -7
	_panel.add_theme_stylebox_override("panel", _atlas_style("panel_main", 20))
	add_child(_panel)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 4)
	_panel.add_child(root)

	var header := HBoxContainer.new()
	header.custom_minimum_size.y = 25
	root.add_child(header)
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 0)
	header.add_child(title_box)
	var title := Label.new()
	title.text = "WARDROBE"
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", Color("edf5ff"))
	title_box.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Kamar Ryu"
	subtitle.add_theme_font_size_override("font_size", 8)
	subtitle.add_theme_color_override("font_color", Color("9bb2c8"))
	title_box.add_child(subtitle)
	var close := Button.new()
	close.custom_minimum_size = Vector2(28, 25)
	close.icon = _atlas_texture("icon_close_normal")
	close.expand_icon = true
	close.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	close.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	close.focus_mode = Control.FOCUS_NONE
	close.add_theme_stylebox_override("normal", _flat_style(Color("1a2a42"), Color("536c86")))
	close.add_theme_stylebox_override("pressed", _flat_style(Color("244354"), Color("36b9b2")))
	close.pressed.connect(_close)
	header.add_child(close)

	_content_root = Control.new()
	_content_root.name = "ContentRoot"
	_content_root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(_content_root)

	_preview_panel = PanelContainer.new()
	_preview_panel.name = "PreviewPanel"
	_preview_panel.add_theme_stylebox_override("panel", _atlas_style("panel_preview", 22))
	_content_root.add_child(_preview_panel)
	var preview_box := VBoxContainer.new()
	preview_box.add_theme_constant_override("separation", 3)
	_preview_panel.add_child(preview_box)
	var preview_caption := Label.new()
	preview_caption.text = "LIVE PREVIEW"
	preview_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview_caption.add_theme_font_size_override("font_size", 8)
	preview_caption.add_theme_color_override("font_color", Color("8fb8ce"))
	preview_box.add_child(preview_caption)
	var sprite_stage := CenterContainer.new()
	sprite_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sprite_stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_box.add_child(sprite_stage)
	_preview = TextureRect.new()
	_preview.name = "CharacterSprite"
	_preview.custom_minimum_size = Vector2(76, 90)
	_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite_stage.add_child(_preview)
	var zoom_row := HBoxContainer.new()
	zoom_row.alignment = BoxContainer.ALIGNMENT_CENTER
	zoom_row.add_theme_constant_override("separation", 4)
	preview_box.add_child(zoom_row)
	_add_zoom_button(zoom_row, "icon_zoom_out_normal", -0.1, "Zoom out")
	_zoom_label = Label.new()
	_zoom_label.text = "100%"
	_zoom_label.custom_minimum_size.x = 30
	_zoom_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_zoom_label.add_theme_font_size_override("font_size", 8)
	_zoom_label.add_theme_color_override("font_color", Color("c8d8e8"))
	zoom_row.add_child(_zoom_label)
	_add_zoom_button(zoom_row, "icon_zoom_in_normal", 0.1, "Zoom in")
	_add_zoom_button(zoom_row, "icon_reset_normal", 0.0, "Reset zoom")
	_current_preset_label = Label.new()
	_current_preset_label.text = _preset_name
	_current_preset_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_current_preset_label.add_theme_font_size_override("font_size", 9)
	_current_preset_label.add_theme_color_override("font_color", Color("edf5ff"))
	preview_box.add_child(_current_preset_label)

	_picker_panel = PanelContainer.new()
	_picker_panel.name = "PickerPanel"
	_picker_panel.add_theme_stylebox_override("panel", _atlas_style("panel_picker", 22))
	_content_root.add_child(_picker_panel)
	var picker_box := VBoxContainer.new()
	picker_box.add_theme_constant_override("separation", 4)
	_picker_panel.add_child(picker_box)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 4)
	picker_box.add_child(tabs)
	_tab_presets = Button.new()
	_tab_presets.text = "SET OUTFIT"
	_tab_presets.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_presets.custom_minimum_size.y = 25
	_tab_presets.focus_mode = Control.FOCUS_NONE
	_tab_presets.add_theme_color_override("font_color", Color("edf5ff"))
	_tab_presets.add_theme_font_size_override("font_size", 9)
	_tab_presets.pressed.connect(_set_tab.bind(false))
	tabs.add_child(_tab_presets)
	_tab_custom = Button.new()
	_tab_custom.text = "CUSTOM"
	_tab_custom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tab_custom.custom_minimum_size.y = 25
	_tab_custom.focus_mode = Control.FOCUS_NONE
	_tab_custom.add_theme_color_override("font_color", Color("edf5ff"))
	_tab_custom.add_theme_font_size_override("font_size", 9)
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
	_preset_grid.add_theme_constant_override("h_separation", 5)
	_preset_grid.add_theme_constant_override("v_separation", 5)
	_preset_scroll.add_child(_preset_grid)
	for preset: Dictionary in PRESETS:
		var card := Button.new()
		card.custom_minimum_size = Vector2(0, 64)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.focus_mode = Control.FOCUS_NONE
		card.add_theme_stylebox_override("normal", _atlas_style("card_normal", 14))
		card.add_theme_stylebox_override("hover", _atlas_style("card_selected", 14))
		card.add_theme_stylebox_override("pressed", _atlas_style("card_selected", 14))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(row)
		var thumb := TextureRect.new()
		thumb.custom_minimum_size = Vector2(34, 46)
		thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		thumb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		thumb.texture = _preset_thumbnail_cache.get(str(preset["id"]))
		_preset_thumbnail_nodes[str(preset["id"])] = thumb
		thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(thumb)
		var labels := VBoxContainer.new()
		labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		labels.alignment = BoxContainer.ALIGNMENT_CENTER
		labels.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(labels)
		var name_label := Label.new()
		name_label.text = str(preset["name"])
		name_label.add_theme_font_size_override("font_size", 8)
		name_label.add_theme_color_override("font_color", Color("edf5ff"))
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		labels.add_child(name_label)
		var desc := Label.new()
		desc.text = str(preset["desc"])
		desc.add_theme_font_size_override("font_size", 7)
		desc.add_theme_color_override("font_color", Color("9bb2c8"))
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		labels.add_child(desc)
		card.pressed.connect(_apply_preset.bind(str(preset["id"])))
		_preset_cards[str(preset["id"])] = card
		_preset_grid.add_child(card)

	_custom_box = VBoxContainer.new()
	_custom_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_custom_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_custom_box.add_theme_constant_override("separation", 3)
	picker_box.add_child(_custom_box)
	_build_custom_controls()

	var footer := HBoxContainer.new()
	footer.custom_minimum_size.y = 28
	footer.add_theme_constant_override("separation", 4)
	root.add_child(footer)
	_status = Label.new()
	_status.text = "Preview sementara"
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status.add_theme_font_size_override("font_size", 8)
	_status.add_theme_color_override("font_color", Color("a9c0d8"))
	_status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	footer.add_child(_status)

	var reset := Button.new()
	reset.text = "Reset"
	reset.custom_minimum_size = Vector2(46, 26)
	reset.focus_mode = Control.FOCUS_NONE
	reset.add_theme_font_size_override("font_size", 8)
	reset.add_theme_color_override("font_color", Color("c8d8e8"))
	reset.add_theme_stylebox_override("normal", _atlas_style("button_ghost_normal", 9))
	reset.add_theme_stylebox_override("pressed", _atlas_style("button_ghost_pressed", 9))
	reset.pressed.connect(_reset_preview)
	footer.add_child(reset)
	var cancel := Button.new()
	cancel.text = "Batal"
	cancel.custom_minimum_size = Vector2(50, 26)
	cancel.focus_mode = Control.FOCUS_NONE
	cancel.add_theme_font_size_override("font_size", 8)
	cancel.add_theme_color_override("font_color", Color("edf5ff"))
	cancel.add_theme_stylebox_override("normal", _atlas_style("button_secondary_normal", 9))
	cancel.add_theme_stylebox_override("pressed", _atlas_style("button_secondary_pressed", 9))
	cancel.pressed.connect(_close)
	footer.add_child(cancel)
	var apply := Button.new()
	apply.text = "Terapkan"
	apply.custom_minimum_size = Vector2(64, 26)
	apply.focus_mode = Control.FOCUS_NONE
	apply.add_theme_font_size_override("font_size", 8)
	apply.add_theme_color_override("font_color", Color("172435"))
	apply.add_theme_stylebox_override("normal", _atlas_style("button_apply_normal", 9))
	apply.add_theme_stylebox_override("pressed", _atlas_style("button_apply_pressed", 9))
	apply.pressed.connect(_apply)
	footer.add_child(apply)

	get_viewport().size_changed.connect(_layout_wardrobe)
	_layout_wardrobe()
	_set_tab(false)
	call_deferred("_load_preset_thumbnails")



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
		_preview_panel.offset_bottom = 92
		_picker_panel.anchor_left = 0.0
		_picker_panel.anchor_right = 1.0
		_picker_panel.anchor_top = 0.0
		_picker_panel.anchor_bottom = 1.0
		_picker_panel.offset_left = 0
		_picker_panel.offset_top = 97
		_picker_panel.offset_right = 0
		_picker_panel.offset_bottom = 0
		_preview_panel.custom_minimum_size = Vector2(0, 92)
		_preview.custom_minimum_size = Vector2(58, 62)
	else:
		_preview_panel.anchor_left = 0.0
		_preview_panel.anchor_right = 0.32
		_preview_panel.anchor_top = 0.0
		_preview_panel.anchor_bottom = 1.0
		_preview_panel.offset_left = 0
		_preview_panel.offset_top = 0
		_preview_panel.offset_right = -4
		_preview_panel.offset_bottom = 0
		_picker_panel.anchor_left = 0.32
		_picker_panel.anchor_right = 1.0
		_picker_panel.anchor_top = 0.0
		_picker_panel.anchor_bottom = 1.0
		_picker_panel.offset_left = 4
		_picker_panel.offset_top = 0
		_picker_panel.offset_right = 0
		_picker_panel.offset_bottom = 0
		_preview_panel.custom_minimum_size = Vector2(0, 0)
		_preview.custom_minimum_size = Vector2(76, 90)
	_preview_panel.queue_sort()
	_picker_panel.queue_sort()
	if is_instance_valid(_item_grid):
		_item_grid.columns = 2 if portrait else (4 if view.x >= 720.0 else 3)
	if is_instance_valid(_preset_grid):
		_preset_grid.columns = 2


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
	category_scroll.custom_minimum_size.y = 34
	category_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	category_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_custom_box.add_child(category_scroll)
	_category_row = HBoxContainer.new()
	_category_row.add_theme_constant_override("separation", 3)
	category_scroll.add_child(_category_row)
	var categories := CharacterAppearance.get_layer_categories()
	for category: String in categories:
		var button := Button.new()
		button.custom_minimum_size = Vector2(38, 30)
		button.focus_mode = Control.FOCUS_NONE
		button.tooltip_text = category.replace("_", " ").capitalize()
		button.icon = _atlas_texture(_category_icon_key(category, false))
		button.expand_icon = true
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
		button.add_theme_stylebox_override("normal", _atlas_style("tab_pill_normal", 8))
		button.add_theme_stylebox_override("pressed", _atlas_style("tab_pill_selected", 8))
		button.pressed.connect(_select_category.bind(category))
		_category_buttons[category] = button
		_category_row.add_child(button)

	var item_scroll := ScrollContainer.new()
	item_scroll.name = "ItemScroll"
	item_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	item_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_custom_box.add_child(item_scroll)
	_item_grid = GridContainer.new()
	_item_grid.name = "ItemGrid"
	_item_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_item_grid.add_theme_constant_override("h_separation", 4)
	_item_grid.add_theme_constant_override("v_separation", 4)
	item_scroll.add_child(_item_grid)

	var color_row := HBoxContainer.new()
	color_row.add_theme_constant_override("separation", 4)
	_custom_box.add_child(color_row)
	var color_title := Label.new()
	color_title.text = "WARNA"
	color_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	color_title.add_theme_font_size_override("font_size", 8)
	color_title.add_theme_color_override("font_color", Color("8fb8ce"))
	color_row.add_child(color_title)
	for key: String in COLOR_FIELDS:
		var picker := ColorPickerButton.new()
		picker.custom_minimum_size = Vector2(24, 22)
		picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		picker.color = _working.get(key, CharacterAppearance.DEFAULT_COLORS[key])
		picker.edit_alpha = false
		picker.tooltip_text = TITLES[key]
		picker.color_changed.connect(_on_color_changed.bind(key))
		color_row.add_child(picker)
		_pickers[key] = picker
	var reset_color := Button.new()
	reset_color.custom_minimum_size = Vector2(23, 22)
	reset_color.icon = _atlas_texture("icon_color_reset_normal")
	reset_color.expand_icon = true
	reset_color.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reset_color.tooltip_text = "Reset warna"
	reset_color.focus_mode = Control.FOCUS_NONE
	reset_color.add_theme_stylebox_override("normal", _flat_style(Color("1b2a3c"), Color("40566d")))
	reset_color.pressed.connect(_reset_colors)
	color_row.add_child(reset_color)
	_select_category(_selected_category if categories.has(_selected_category) else (categories[0] if not categories.is_empty() else ""))

func _category_icon_key(category: String, selected: bool) -> String:
	var icon_name := str(CATEGORY_ICONS.get(category, "backpack"))
	var suffix := "_selected" if selected else "_normal"
	var key := "category_" + icon_name + suffix
	if not ATLAS_REGIONS.has(key):
		key = "category_backpack" + suffix
	return key



func _select_category(category: String) -> void:
	_selected_category = category
	for key: String in _category_buttons:
		var button := _category_buttons[key] as Button
		var selected := key == category
		button.icon = _atlas_texture(_category_icon_key(key, selected))
		button.add_theme_stylebox_override("normal", _atlas_style("tab_pill_selected" if selected else "tab_pill_normal", 8))
	if is_instance_valid(_item_grid):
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
	_item_grid.columns = 2 if portrait else (4 if view.x >= 720.0 else 3)
	for option: Dictionary in options:
		var item_id := str(option.get("id", ""))
		var active := item_id == selected_id
		var card := Button.new()
		card.custom_minimum_size = Vector2(0, 62)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.focus_mode = Control.FOCUS_NONE
		card.add_theme_stylebox_override("normal", _atlas_style("card_selected" if active else "card_normal", 14))
		card.add_theme_stylebox_override("hover", _atlas_style("card_selected", 14))
		card.add_theme_stylebox_override("pressed", _atlas_style("card_selected", 14))
		var card_box := VBoxContainer.new()
		card_box.alignment = BoxContainer.ALIGNMENT_CENTER
		card_box.add_theme_constant_override("separation", 1)
		card_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(card_box)
		var thumb := TextureRect.new()
		thumb.custom_minimum_size = Vector2(30, 34)
		thumb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
		card_box.add_child(thumb)
		var label := Label.new()
		var item_name := str(option.get("name", option.get("type_name", item_id)))
		label.text = ("✓ " if active else "") + item_name
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		label.tooltip_text = item_name
		label.add_theme_font_size_override("font_size", 8)
		label.add_theme_color_override("font_color", Color("edf5ff"))
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card_box.add_child(label)
		card.tooltip_text = ("Equipped: " if active else "") + item_name
		card.pressed.connect(_on_item_card_pressed.bind(item_id))
		_item_grid.add_child(card)


func _on_item_card_pressed(item_id: String) -> void:
	var selection: Dictionary = _working.get("layer_selection", {})
	selection[_selected_category] = item_id
	_working["layer_selection"] = selection
	_preset_name = "Custom"
	_selected_preset_id = ""
	_refresh_preview()
	_refresh_item_grid()
	_refresh_preset_cards()



func _set_tab(show_custom: bool) -> void:
	_show_custom = show_custom
	if is_instance_valid(_preset_scroll):
		_preset_scroll.visible = not show_custom
	if is_instance_valid(_custom_box):
		_custom_box.visible = show_custom
	if is_instance_valid(_tab_presets):
		_tab_presets.add_theme_stylebox_override("normal", _atlas_style("tab_selected" if not show_custom else "tab_normal", 8))
		_tab_presets.add_theme_stylebox_override("pressed", _atlas_style("tab_selected", 8))
	if is_instance_valid(_tab_custom):
		_tab_custom.add_theme_stylebox_override("normal", _atlas_style("tab_selected" if show_custom else "tab_normal", 8))
		_tab_custom.add_theme_stylebox_override("pressed", _atlas_style("tab_selected", 8))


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
	_selected_preset_id = preset_id
	for category: String in _layer_selectors:
		var picker := _layer_selectors[category] as OptionButton
		for i: int in range(picker.item_count):
			if str(picker.get_item_metadata(i)) == str(selection.get(category, "")):
				picker.select(i)
				break
	_refresh_preview()
	_refresh_item_grid()
	_set_tab(false)
	_status.text = _preset_name + " • " + str(matched) + " kategori cocok"
	_refresh_preset_cards()

func _randomize_layers() -> void:
	_seed += 1
	_selected_preset_id = ""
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
	_selected_preset_id = ""
	_refresh_preview()
	_refresh_preset_cards()

func _randomize() -> void:
	_seed += 1
	_selected_preset_id = ""
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	for key: String in COLOR_FIELDS:
		var color := Color.from_hsv(rng.randf(), rng.randf_range(0.45, 0.85), rng.randf_range(0.55, 0.95))
		_working[key] = color
		(_pickers[key] as ColorPickerButton).color = color
	_working["seed"] = _seed
	_preset_name = "Custom"
	_selected_preset_id = ""
	_refresh_preview()
	_refresh_preset_cards()


func _refresh_preview() -> void:
	if _preview == null:
		return
	var texture: Texture2D = CharacterAppearance.make_texture(_working)
	if texture == null:
		if is_instance_valid(_status):
			_status.text = "Preview gagal; karakter asli dipertahankan"
		return
	var atlas := AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(0, 0, 64, 64)
	_preview.texture = atlas
	_preview.scale = Vector2(_zoom, _zoom)
	if is_instance_valid(_current_preset_label):
		_current_preset_label.text = _preset_name
	if is_instance_valid(_status):
		_status.text = "Preview sementara • Terapkan untuk simpan"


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


func _load_preset_thumbnails() -> void:
	for preset: Dictionary in PRESETS:
		var preset_id := str(preset.get("id", ""))
		if _preset_thumbnail_nodes.has(preset_id):
			var thumb := _preset_thumbnail_nodes[preset_id] as TextureRect
			if is_instance_valid(thumb) and thumb.texture == null:
				thumb.texture = _make_preset_thumbnail(preset)
		await get_tree().process_frame

func _refresh_preset_cards() -> void:
	for preset_id: String in _preset_cards:
		var card := _preset_cards[preset_id] as Button
		card.add_theme_stylebox_override("normal", _atlas_style("card_selected" if preset_id == _selected_preset_id else "card_normal", 14))

func _reset_preview() -> void:
	_working = _applied.duplicate(true)
	_seed = int(_working.get("seed", 1))
	_preset_name = "Custom"
	_selected_preset_id = ""
	for key: String in COLOR_FIELDS:
		if _pickers.has(key):
			(_pickers[key] as ColorPickerButton).color = _working.get(key, CharacterAppearance.DEFAULT_COLORS[key])
	_refresh_preview()
	_refresh_item_grid()
	_refresh_preset_cards()
	_status.text = "Preview dikembalikan ke awal"

func _reset_colors() -> void:
	for key: String in COLOR_FIELDS:
		var value: Color = _applied.get(key, CharacterAppearance.DEFAULT_COLORS[key])
		_working[key] = value
		if _pickers.has(key):
			(_pickers[key] as ColorPickerButton).color = value
	_preset_name = "Custom"
	_selected_preset_id = ""
	_refresh_preview()
	_refresh_preset_cards()

func _add_zoom_button(parent: HBoxContainer, atlas_key: String, amount: float, hint: String) -> void:
	var button := Button.new()
	button.custom_minimum_size = Vector2(20, 20)
	button.icon = _atlas_texture(atlas_key)
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	button.tooltip_text = hint
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_stylebox_override("normal", _flat_style(Color("1b2a3c"), Color("40566d")))
	button.add_theme_stylebox_override("pressed", _flat_style(Color("244354"), Color("36b9b2")))
	button.pressed.connect(_change_zoom.bind(amount))
	parent.add_child(button)

func _change_zoom(amount: float) -> void:
	_zoom = 1.0 if is_zero_approx(amount) else clampf(_zoom + amount, 0.7, 1.6)
	if is_instance_valid(_preview):
		_preview.scale = Vector2(_zoom, _zoom)
	if is_instance_valid(_zoom_label):
		_zoom_label.text = str(roundi(_zoom * 100.0)) + "%"

func _atlas_texture(key: String) -> Texture2D:
	if _atlas == null or not ATLAS_REGIONS.has(key):
		return null
	var texture := AtlasTexture.new()
	texture.atlas = _atlas
	texture.region = ATLAS_REGIONS[key]
	return texture

func _flat_style(bg: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 2
	style.content_margin_right = 2
	style.content_margin_top = 2
	style.content_margin_bottom = 2
	return style

func _atlas_style(key: String, margin: float = 14.0) -> StyleBox:
	var texture := _atlas_texture(key)
	if texture == null:
		return _flat_style(Color("1b2a3c"), Color("40566d"))
	var style := StyleBoxTexture.new()
	style.texture = texture
	style.texture_margin_left = margin * 0.5
	style.texture_margin_top = margin * 0.5
	style.texture_margin_right = margin * 0.5
	style.texture_margin_bottom = margin * 0.5
	style.draw_center = true
	style.modulate_color = Color.WHITE
	return style
