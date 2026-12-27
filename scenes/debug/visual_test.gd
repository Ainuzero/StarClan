extends Node2D
# Scene Uji Visual (Fase 02): verifikasi tileset 16 px, prop, karakter 4 arah,
# PointLight2D + CanvasModulate, fx.light_cone, Hd2dPost, FPS & ganti tier kualitas.

const PROP_IDS: Array[StringName] = [
	&"prop.ship.bed_a",
	&"prop.ship.console_a",
	&"prop.ship.table_a",
	&"prop.ship.chair_a",
	&"prop.ship.crate_a",
	&"prop.ship.locker_a",
	&"prop.ship.sofa_a",
	&"prop.ship.reactor",
	&"prop.ship.plant_a",
	&"prop.ship.desk_small",
	&"prop.ship.rug_a",
	&"prop.ship.stove",
]
const TILE_NAMES: Array[StringName] = [
	&"floor_a", &"floor_b", &"floor_vent", &"floor_hazard",
	&"floor_strip", &"void", &"wall_top", &"wall_front",
	&"wall_corner", &"door_closed", &"door_open", &"porthole",
]
const PATROL_POINTS: Array[Vector2] = [
	Vector2(360, 240),
	Vector2(600, 240),
	Vector2(600, 370),
	Vector2(360, 370),
]
const PATROL_DIRS: Array[String] = ["right", "down", "left", "up"]
const WALK_SPEED: float = 42.0

var _post: Hd2dPost = null
var _ryu: AnimatedSprite2D = null
var _fps_label: Label = null
var _tier_button: Button = null
var _postfx_button: Button = null
var _back_button: Button = null
var _lights: Array[PointLight2D] = []
var _tiers: Array[StringName] = []
var _tier_idx: int = 1
var _postfx_enabled: bool = true
var _patrol_idx: int = 0


func _ready() -> void:
	_tiers = QualityProfile.tiers()
	_build_world()
	_build_lighting()
	_build_postfx()
	_build_ui()
	_apply_tier(_tiers[_tier_idx])


func _process(delta: float) -> void:
	_update_ryu_patrol(delta)
	if _fps_label != null:
		_fps_label.text = "FPS: %d | %s" % [Engine.get_frames_per_second(), str(_tiers[_tier_idx])]


func _build_world() -> void:
	var tile_layer: TileMapLayer = TileMapLayer.new()
	tile_layer.name = "ShipTileLayer"
	tile_layer.tile_set = TileSetFactory.build(&"tileset.ship")
	add_child(tile_layer)

	# Lantai & dinding grid untuk demonstrasi semua tile (tile 32 px)
	for y: int in range(3, 14):
		for x: int in range(4, 26):
			var tname: StringName = &"floor_a" if (x + y) % 2 == 0 else &"floor_b"
			if y == 3:
				tname = &"wall_top"
			elif y == 4:
				tname = &"wall_front"
			elif x == 4 or x == 25:
				tname = &"wall_corner"
			elif y == 13:
				tname = &"door_open" if (x == 14 or x == 15) else &"wall_front"
			tile_layer.set_cell(Vector2i(x, y), 0, TileSetFactory.coords(&"tileset.ship", tname))

	# Baris contoh semua tile di bagian atas
	for i: int in range(TILE_NAMES.size()):
		tile_layer.set_cell(
			Vector2i(4 + (i % 12), 1),
			0,
			TileSetFactory.coords(&"tileset.ship", TILE_NAMES[i])
		)

	# 1 prop tiap jenis
	for i: int in range(PROP_IDS.size()):
		var spr: Sprite2D = Sprite2D.new()
		spr.texture = AssetLib.texture(PROP_IDS[i])
		spr.centered = false
		spr.position = Vector2(96.0 + float(i % 6) * 72.0, 480.0 + float(i / 6) * 120.0)
		add_child(spr)

	# Sinar lampu fx.light_cone
	var cone: Sprite2D = Sprite2D.new()
	cone.texture = AssetLib.texture(&"fx.light_cone")
	cone.position = Vector2(480.0, 236.0)
	add_child(cone)

	# Karakter Ryu berjalan memutari 4 arah
	_ryu = AnimatedSprite2D.new()
	_ryu.name = "RyuDemo"
	_ryu.sprite_frames = AssetLib.character_frames(&"char.ryu")
	_ryu.position = PATROL_POINTS[0]
	_ryu.play(&"walk_right")
	add_child(_ryu)


func _build_lighting() -> void:
	var modulate: CanvasModulate = CanvasModulate.new()
	modulate.color = Color(0.76, 0.80, 0.94, 1.0)
	add_child(modulate)

	var positions: Array[Vector2] = [Vector2(150, 100), Vector2(310, 165)]
	var colors: Array[Color] = [Color(1.0, 0.86, 0.56), Color(0.45, 0.92, 0.96)]
	for i: int in range(positions.size()):
		var light: PointLight2D = PointLight2D.new()
		light.position = positions[i]
		light.color = colors[i]
		light.energy = 0.85
		var grad: Gradient = Gradient.new()
		grad.set_color(0, Color(1, 1, 1, 1))
		grad.set_color(1, Color(1, 1, 1, 0))
		var gtex: GradientTexture2D = GradientTexture2D.new()
		gtex.gradient = grad
		gtex.fill = GradientTexture2D.FILL_RADIAL
		gtex.fill_from = Vector2(0.5, 0.5)
		gtex.fill_to = Vector2(0.5, 0.0)
		gtex.width = 128
		gtex.height = 128
		light.texture = gtex
		add_child(light)
		_lights.append(light)


func _build_postfx() -> void:
	_post = Hd2dPost.new()
	_post.name = "Hd2dPost"
	add_child(_post)


func _build_ui() -> void:
	var ui: CanvasLayer = CanvasLayer.new()
	ui.name = "DebugUI"
	ui.layer = 100
	add_child(ui)

	# Panel debug kecil di kiri-atas (tidak menutupi area gameplay / tombol sentuh)
	var panel: PanelContainer = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.offset_left = 4.0
	panel.offset_top = 4.0
	panel.custom_minimum_size = Vector2(150.0, 0.0)
	panel.modulate = Color(1.0, 1.0, 1.0, 0.85)
	ui.add_child(panel)

	var bar: HBoxContainer = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 4)
	panel.add_child(bar)

	_fps_label = Label.new()
	_fps_label.custom_minimum_size = Vector2(62.0, 0.0)
	_fps_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.add_child(_fps_label)

	_tier_button = Button.new()
	_tier_button.custom_minimum_size = Vector2(44.0, 26.0)
	_tier_button.pressed.connect(_on_cycle_tier)
	bar.add_child(_tier_button)

	_postfx_button = Button.new()
	_postfx_button.custom_minimum_size = Vector2(44.0, 26.0)
	_postfx_button.pressed.connect(_on_toggle_postfx)
	bar.add_child(_postfx_button)

	_back_button = Button.new()
	_back_button.custom_minimum_size = Vector2(44.0, 26.0)
	_back_button.text = Loc.t("ui.common.back")
	_back_button.pressed.connect(_on_back)
	bar.add_child(_back_button)


func _update_ryu_patrol(delta: float) -> void:
	if _ryu == null:
		return
	var target: Vector2 = PATROL_POINTS[_patrol_idx]
	var to_target: Vector2 = target - _ryu.position
	if to_target.length() <= 2.0:
		var dir_idx: int = _patrol_idx
		_patrol_idx = (_patrol_idx + 1) % PATROL_POINTS.size()
		_ryu.play(StringName("walk_" + PATROL_DIRS[dir_idx]))
		return
	_ryu.position += to_target.normalized() * WALK_SPEED * delta


func _apply_tier(tier: StringName) -> void:
	var profile: Dictionary = QualityProfile.for_tier(tier)
	var max_lights: int = int(profile.get("max_lights", 2))
	for i: int in range(_lights.size()):
		_lights[i].visible = i < max_lights
	if _post != null:
		if _postfx_enabled:
			_post.apply_quality(tier)
		else:
			_post.apply_quality(&"rendah")
	if _tier_button != null:
		_tier_button.text = Loc.t("ui.visual.tier", [str(tier)])
	if _postfx_button != null:
		var state_txt: String = Loc.t("ui.visual.postfx_on" if _postfx_enabled else "ui.visual.postfx_off")
		_postfx_button.text = Loc.t("ui.visual.postfx", [state_txt])


func _on_cycle_tier() -> void:
	_tier_idx = (_tier_idx + 1) % _tiers.size()
	var t: StringName = _tiers[_tier_idx]
	Settings.set_value(&"quality", str(t))
	_apply_tier(t)


func _on_toggle_postfx() -> void:
	_postfx_enabled = not _postfx_enabled
	_apply_tier(_tiers[_tier_idx])


func _on_back() -> void:
	SceneRouter.goto_scene(SceneRouter.MENU)
