class_name WardrobePanel
extends CanvasLayer
## Floating appearance editor opened from Ryu's bedroom wardrobe.
## Preview changes are temporary until Apply; Close restores the last applied look.
const Generator: Script = preload("res://src/logic/characters/character_appearance.gd")
const PALETTES := {"hair":["Midnight","Chestnut","Ash","Sand"],"skin":["Warm","Tan","Deep","Porcelain"],"suit":["Navy","Teal","Burgundy","Ivory"],"accent":["Cyan","Amber","Rose","Lime"]}
const TITLES := {"hair":"Rambut","skin":"Kulit","suit":"Seragam","accent":"Aksen"}
var _ryu: Ryu
var _working: Dictionary = {}
var _applied: Dictionary = {}
var _preview: TextureRect
var _status: Label
var _selectors: Dictionary = {}
var _seed: int = 1

func open_for(player: Ryu) -> void:
	_ryu = player
	_applied = player.get_appearance()
	_working = _applied.duplicate(true)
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
	panel.offset_left = -205
	panel.offset_top = -122
	panel.offset_right = 205
	panel.offset_bottom = 122
	panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(panel)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 7)
	panel.add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	var title := Label.new()
	title.text = "PERSONALISASI KARAKTER"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color("eaf4ff"))
	header.add_child(title)
	var close := Button.new()
	close.text = "✕"
	close.custom_minimum_size = Vector2(28, 26)
	close.pressed.connect(_close)
	header.add_child(close)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(body)
	var preview_box := PanelContainer.new()
	preview_box.custom_minimum_size = Vector2(112, 0)
	preview_box.add_theme_stylebox_override("panel", _subpanel_style())
	body.add_child(preview_box)
	var pv := VBoxContainer.new()
	pv.alignment = BoxContainer.ALIGNMENT_CENTER
	preview_box.add_child(pv)
	_preview = TextureRect.new()
	_preview.custom_minimum_size = Vector2(96, 112)
	_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pv.add_child(_preview)
	var preview_label := Label.new()
	preview_label.text = "PREVIEW"
	preview_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview_label.add_theme_font_size_override("font_size", 9)
	pv.add_child(preview_label)
	var choices := VBoxContainer.new()
	choices.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	choices.add_theme_constant_override("separation", 5)
	body.add_child(choices)
	for key: String in ["hair","skin","suit","accent"]:
		var line := HBoxContainer.new()
		choices.add_child(line)
		var label := Label.new()
		label.text = TITLES[key]
		label.custom_minimum_size = Vector2(58, 0)
		label.add_theme_font_size_override("font_size", 10)
		line.add_child(label)
		var option := OptionButton.new()
		option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		option.add_theme_font_size_override("font_size", 10)
		for item: String in PALETTES[key]:
			option.add_item(item)
		option.item_selected.connect(_on_palette_selected.bind(key))
		line.add_child(option)
		_selectors[key] = option
		option.select(maxi(0, PALETTES[key].find(str(_working.get(key, PALETTES[key][0])))))
	var seed_line := HBoxContainer.new()
	choices.add_child(seed_line)
	var seed_label := Label.new()
	seed_label.text = "Variasi"
	seed_label.custom_minimum_size = Vector2(58, 0)
	seed_label.add_theme_font_size_override("font_size", 10)
	seed_line.add_child(seed_label)
	var randomize := Button.new()
	randomize.text = "Acak desain"
	randomize.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	randomize.pressed.connect(_randomize)
	seed_line.add_child(randomize)
	_status = Label.new()
	_status.text = "Perubahan belum diterapkan."
	_status.add_theme_font_size_override("font_size", 8)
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

func _on_palette_selected(index: int, key: String) -> void:
	_working[key] = PALETTES[key][index]
	_refresh_preview()

func _randomize() -> void:
	_seed += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed
	for key: String in PALETTES:
		var options: Array = PALETTES[key]
		var idx := rng.randi_range(0, options.size() - 1)
		_working[key] = options[idx]
		(_selectors[key] as OptionButton).select(idx)
	_working["seed"] = _seed
	_refresh_preview()

func _refresh_preview() -> void:
	if _preview == null:
		return
	var texture: Texture2D = Generator.make_texture(_working)
	if texture == null:
		_status.text = "Preview gagal dibuat; tampilan asli tetap dipakai."
		return
	var atlas := AtlasTexture.new()
	atlas.atlas = texture
	atlas.region = Rect2(0, 0, 64, 64)
	_preview.texture = atlas
	_status.text = "Preview siap • tekan Terapkan untuk menyimpan."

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
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s

func _subpanel_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color("1a2a42")
	s.border_color = Color("344e6b")
	s.set_border_width_all(1)
	s.set_corner_radius_all(8)
	return s
