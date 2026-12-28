class_name ShipWorld
extends Node2D
## Builds and runs the walkable Apollo-styled Saber interior from JSON tables,
## wired to curated Apollo/Ryu sprites and Fase 06-08B HUD/panels.

const TILE_SIZE: int = 16
const WALL_THICKNESS: float = 6.0
const WALL_COLOR: Color = Color("#192535")
const STEEL_COLOR: Color = Color("#AEBBC7")
const FLOOR_COLOR: Color = Color("#D9E0E5")
const NAVY_COLOR: Color = Color("#24364A")
const TEAL_COLOR: Color = Color("#68B8C4")
const GOLD_COLOR: Color = Color("#FFD94D")
const DOOR_TEXTURE_PATH: String = "res://assets/art/ships/apollo/door.png"

var _layout: ShipLayout = ShipLayout.new()
var _player: Ryu
var _props: Array[Interactable] = []
var _active_prop: Interactable
var _router: InteractionRouter
var _hud: Control
var _room_label: Label
var _action_button: Button
var _movement_buttons: Dictionary = {
	&"left": false, &"right": false, &"up": false, &"down": false,
}
var _current_room: StringName = &""
var _interact_radius: float = 20.0
var _door_texture: Texture2D = null


func _ready() -> void:
	add_to_group("ship_world")
	if GameState != null and not GameState.has_system(&"player_stats"):
		GameState.new_game(1)
	if not _load_layout():
		set_process(false)
		return
	if ResourceLoader.exists(DOOR_TEXTURE_PATH):
		_door_texture = load(DOOR_TEXTURE_PATH) as Texture2D
	_router = InteractionRouter.new()
	_router.name = "InteractionRouter"
	add_child(_router)
	_build_room_walls()
	_add_apollo_sprites()
	_build_door_sprites()
	_build_props()
	_build_player()
	_build_hud()
	_mount_toast_layer()
	_change_room(&"kokpit")
	queue_redraw()


func _process(_delta: float) -> void:
	_update_room_from_player()
	_update_nearest_prop()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key: InputEventKey = event as InputEventKey
		if key.keycode == KEY_E or key.keycode == KEY_ENTER:
			_activate_prop()
		elif key.keycode == KEY_ESCAPE or key.keycode == KEY_BACK:
			if _room_label != null:
				_room_label.text = Loc.t("ship.hud.hint")


func _load_layout() -> bool:
	var map_config: Dictionary = DataDB.balance(&"ship_map", {}) as Dictionary
	var player_config: Dictionary = DataDB.balance(&"player", {}) as Dictionary
	_interact_radius = float(player_config.get("interact_radius", 20.0))
	var layout_data: Dictionary = {
		"width": int(map_config.get("width", 65)),
		"height": int(map_config.get("height", 18)),
		"rows": _table_rows(DataDB.table(&"ship_layout")),
	}
	_layout.load_data(
		layout_data,
		{"rows": _table_rows(DataDB.table(&"ship_doors"))},
		{"rows": _table_rows(DataDB.table(&"interactables"))}
	)
	var errors: Array[String] = _layout.validate()
	for error_text: String in errors:
		push_error("ShipWorld: %s" % error_text)
	return errors.is_empty()


func _table_rows(table_data: Dictionary) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for value: Variant in table_data.values():
		if value is Dictionary:
			rows.append(value as Dictionary)
	return rows


func _build_room_walls() -> void:
	for room_id: StringName in _layout.room_ids():
		var room_data: Dictionary = _layout.room(room_id)
		var rect: Rect2i = _room_rect(room_data)
		for side: String in ShipLayout.SIDES:
			for segment: Vector2i in _wall_segments(room_id, side, rect):
				_add_wall_collision(_edge_rect(rect, side, segment))


func _wall_segments(room_id: StringName, side: String, rect: Rect2i) -> Array[Vector2i]:
	var openings: Array[Vector2i] = []
	var horizontal: bool = side == "top" or side == "bottom"
	for door_id: String in _layout.doors:
		var door_data: Dictionary = _layout.doors[door_id] as Dictionary
		var door_side: String = ""
		if str(door_data.get("room_a", "")) == String(room_id):
			door_side = str(door_data.get("side_a", ""))
		elif str(door_data.get("room_b", "")) == String(room_id):
			door_side = str(door_data.get("side_b", ""))
		if door_side != side:
			continue
		var cell: Array = door_data.get("cell", []) as Array
		var offset: int = int(cell[0]) - rect.position.x if horizontal else int(cell[1]) - rect.position.y
		openings.append(Vector2i(offset, int(door_data.get("width", 1))))
	return _complement_segments(rect.size.x if horizontal else rect.size.y, openings)


func _complement_segments(edge_length: int, openings: Array[Vector2i]) -> Array[Vector2i]:
	var segments: Array[Vector2i] = []
	var sorted_openings: Array[Vector2i] = openings.duplicate()
	_sort_openings(sorted_openings)
	var cursor: int = 0
	for opening: Vector2i in sorted_openings:
		var open_start: int = clampi(opening.x, cursor, edge_length)
		var open_end: int = clampi(opening.x + opening.y, open_start, edge_length)
		if open_start > cursor:
			segments.append(Vector2i(cursor, open_start - cursor))
		cursor = maxi(cursor, open_end)
	if cursor < edge_length:
		segments.append(Vector2i(cursor, edge_length - cursor))
	return segments


func _sort_openings(openings: Array[Vector2i]) -> void:
	for first: int in range(openings.size()):
		for second: int in range(first + 1, openings.size()):
			if openings[second].x < openings[first].x:
				var swap: Vector2i = openings[first]
				openings[first] = openings[second]
				openings[second] = swap


func _edge_rect(room_rect: Rect2i, side: String, segment: Vector2i) -> Rect2:
	var origin: Vector2 = Vector2(room_rect.position) * TILE_SIZE
	var extent: float = float(segment.y * TILE_SIZE)
	if side == "top" or side == "bottom":
		var y: float = origin.y if side == "top" else float(room_rect.end.y * TILE_SIZE)
		return Rect2(Vector2(origin.x + segment.x * TILE_SIZE, y), Vector2(extent, WALL_THICKNESS))
	var x: float = origin.x if side == "left" else float(room_rect.end.x * TILE_SIZE)
	return Rect2(Vector2(x, origin.y + segment.x * TILE_SIZE), Vector2(WALL_THICKNESS, extent))


func _add_wall_collision(wall_rect: Rect2) -> void:
	if wall_rect.size.x <= 0.0 or wall_rect.size.y <= 0.0:
		return
	var body: StaticBody2D = StaticBody2D.new()
	body.position = wall_rect.position + wall_rect.size * 0.5
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = wall_rect.size
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	body.add_child(collision)
	add_child(body)


func _add_apollo_sprites() -> void:
	# Hanya pasang elemen eksterior (thruster buritan & moncong kokpit)
	# agar tidak ada potongan dinding melayang menutupi pintu/lorong.
	_add_sprite(&"ship.apollo.thruster", Vector2(-24.0, 180.0), 0.42, true)
	_add_sprite(&"ship.apollo.cockpit_nose", Vector2(1018.0, 144.0), 0.62, false)


func _build_door_sprites() -> void:
	if _door_texture == null:
		return
	for door_id: String in _layout.doors:
		var door_data: Dictionary = _layout.doors[door_id] as Dictionary
		var cell: Array = door_data.get("cell", []) as Array
		if cell.size() != 2:
			continue
		var side: String = str(door_data.get("side_a", ""))
		var door_width_tiles: float = float(door_data.get("width", 2))
		var vertical: bool = side == "left" or side == "right"
		var start: Vector2 = Vector2(int(cell[0]), int(cell[1])) * TILE_SIZE
		var sprite: Sprite2D = Sprite2D.new()
		sprite.name = "Door_" + door_id
		sprite.texture = _door_texture
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.centered = true
		if vertical:
			sprite.position = start + Vector2(3.0, door_width_tiles * TILE_SIZE * 0.5)
			sprite.rotation_degrees = 90.0
			sprite.scale = Vector2(0.85, 0.35)
		else:
			sprite.position = start + Vector2(door_width_tiles * TILE_SIZE * 0.5, 3.0)
			sprite.scale = Vector2(0.95, 0.35)
		sprite.z_index = 1
		add_child(sprite)


func _add_sprite(asset_id: StringName, at: Vector2, scale_factor: float, top_left: bool) -> void:
	var texture: Texture2D = AssetLib.get_texture(asset_id)
	if texture == null:
		push_error("ShipWorld: missing Apollo texture '%s'" % String(asset_id))
		return
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = texture
	sprite.centered = not top_left
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2.ONE * scale_factor
	sprite.position = at
	add_child(sprite)


func _build_props() -> void:
	for prop_id: String in _layout.interactables:
		var prop_node: Interactable = Interactable.new()
		prop_node.configure(_layout.prop(StringName(prop_id)))
		prop_node.name = prop_id
		add_child(prop_node)
		_props.append(prop_node)


func _build_player() -> void:
	_player = Ryu.new()
	_player.name = "Ryu"
	var spawn: Vector2 = Vector2(59 * TILE_SIZE + 8, 9 * TILE_SIZE + 8)
	_player.position = spawn
	var player_config: Dictionary = DataDB.balance(&"player", {}) as Dictionary
	_player.set_move_speed(float(player_config.get("walk_speed", 56.0)))
	add_child(_player)
	var camera: Camera2D = Camera2D.new()
	camera.enabled = true
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	camera.limit_left = -32
	camera.limit_right = _layout.size.x * TILE_SIZE + 32
	camera.limit_top = 0
	camera.limit_bottom = _layout.size.y * TILE_SIZE
	_player.add_child(camera)


func _build_hud() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	_hud = Control.new()
	_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_hud)
	_add_hud_labels()
	_add_quick_panel_buttons()
	_add_touch_pad()
	_add_action_button()


func _add_hud_labels() -> void:
	var badge: PanelContainer = PanelContainer.new()
	badge.position = Vector2(6.0, 4.0)
	badge.add_theme_stylebox_override("panel", _badge_style())
	_hud.add_child(badge)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 1)
	badge.add_child(vbox)

	var title: Label = Label.new()
	title.text = Loc.t("ship.hud.hint")
	title.add_theme_color_override("font_color", Color("#E7F0FA"))
	title.add_theme_font_size_override("font_size", 8)
	vbox.add_child(title)

	_room_label = Label.new()
	_room_label.add_theme_color_override("font_color", TEAL_COLOR)
	_room_label.add_theme_font_size_override("font_size", 8)
	vbox.add_child(_room_label)


func _badge_style() -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color("#101C2BD8")
	style.border_color = Color("#435D78")
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 6.0
	style.content_margin_right = 6.0
	style.content_margin_top = 3.0
	style.content_margin_bottom = 3.0
	return style


func _add_quick_panel_buttons() -> void:
	var tas_btn: Button = _make_button("Tas", Vector2(226.0, 6.0), Vector2(44.0, 24.0))
	tas_btn.pressed.connect(_dispatch_quick_action.bind(&"kargo", &"konsol_kargo"))
	var map_btn: Button = _make_button("Peta", Vector2(274.0, 6.0), Vector2(46.0, 24.0))
	map_btn.pressed.connect(_dispatch_quick_action.bind(&"navigasi", &"konsol_navigasi"))
	var quest_btn: Button = _make_button("Misi", Vector2(324.0, 6.0), Vector2(46.0, 24.0))
	quest_btn.pressed.connect(_dispatch_quick_action.bind(&"papan_misi", &"papan_misi"))
	var status_btn: Button = _make_button("Kapal", Vector2(374.0, 6.0), Vector2(48.0, 24.0))
	status_btn.pressed.connect(_dispatch_quick_action.bind(&"status", &"konsol_status"))
	var journal_btn: Button = _make_button("Log", Vector2(426.0, 6.0), Vector2(44.0, 24.0))
	journal_btn.pressed.connect(_dispatch_quick_action.bind(&"jurnal", &"jurnal_kapal"))


func _dispatch_quick_action(action_id: StringName, target_id: StringName) -> void:
	InteractionRouter.dispatch(action_id, target_id, self)


func _mount_toast_layer() -> void:
	var toast_layer: ToastLayer = ToastLayer.new()
	toast_layer.name = "ToastLayer"
	add_child(toast_layer)


func _add_touch_pad() -> void:
	_add_move_button("<", Vector2(8.0, 218.0), &"left")
	_add_move_button(">", Vector2(88.0, 218.0), &"right")
	_add_move_button("^", Vector2(48.0, 178.0), &"up")
	_add_move_button("v", Vector2(48.0, 218.0), &"down")


func _add_move_button(title: String, at: Vector2, direction: StringName) -> void:
	var button: Button = _make_button(title, at, Vector2(38.0, 38.0))
	button.button_down.connect(_on_move_button_down.bind(direction))
	button.button_up.connect(_on_move_button_up.bind(direction))


func _add_action_button() -> void:
	_action_button = _make_button(Loc.t("ship.hud.interact"), Vector2(360.0, 216.0), Vector2(110.0, 42.0))
	_action_button.pressed.connect(_activate_prop)
	_action_button.disabled = true


func _make_button(title: String, at: Vector2, button_size: Vector2) -> Button:
	var button: Button = Button.new()
	button.text = title
	button.position = at
	button.size = button_size
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 9)
	button.add_theme_color_override("font_color", Color("#E7F0FA"))
	button.add_theme_color_override("font_hover_color", GOLD_COLOR)
	button.add_theme_stylebox_override("normal", _button_style(Color("#172638E6")))
	button.add_theme_stylebox_override("pressed", _button_style(Color("#2A5564")))
	_hud.add_child(button)
	return button


func _button_style(fill: Color) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = TEAL_COLOR
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	return style


func _on_move_button_down(direction: StringName) -> void:
	_movement_buttons[direction] = true
	_update_touch_direction()


func _on_move_button_up(direction: StringName) -> void:
	_movement_buttons[direction] = false
	_update_touch_direction()


func _update_touch_direction() -> void:
	if _player == null:
		return
	var vector: Vector2 = Vector2(
		float(bool(_movement_buttons[&"right"])) - float(bool(_movement_buttons[&"left"])),
		float(bool(_movement_buttons[&"down"])) - float(bool(_movement_buttons[&"up"]))
	)
	_player.set_move_input(vector)


func _update_nearest_prop() -> void:
	if _player == null:
		return
	var nearest: Interactable
	var nearest_distance: float = _interact_radius
	for prop_node: Interactable in _props:
		var distance: float = _player.global_position.distance_to(prop_node.global_position)
		if distance <= nearest_distance:
			nearest = prop_node
			nearest_distance = distance
	if nearest == _active_prop:
		return
	if _active_prop != null:
		_active_prop.set_highlighted(false)
	_active_prop = nearest
	if _active_prop != null:
		_active_prop.set_highlighted(true)
	_action_button.disabled = _active_prop == null
	_action_button.text = Loc.t("ship.hud.interact") if _active_prop == null else Loc.t(_active_prop.name_key)


func _activate_prop() -> void:
	if _active_prop != null:
		_active_prop.activate()


func _update_room_from_player() -> void:
	if _player == null:
		return
	var cell: Vector2i = Vector2i(floori(_player.position.x / TILE_SIZE), floori(_player.position.y / TILE_SIZE))
	var room_id: StringName = _layout.room_at(cell)
	if not room_id.is_empty() and room_id != _current_room:
		_change_room(room_id)


func _change_room(room_id: StringName) -> void:
	if not _current_room.is_empty() and EventBus != null:
		EventBus.room_exited.emit(_current_room)
	_current_room = room_id
	if GameState != null:
		GameState.current_room_id = room_id
	if EventBus != null:
		EventBus.room_entered.emit(room_id)
	if _room_label != null:
		_room_label.text = Loc.t("ship.hud.room").format([Loc.t(str(_layout.room(room_id).get("name_key", "")))])


func _draw() -> void:
	_draw_hull()
	_draw_room_floors()
	_draw_wall_edges()
	_draw_door_gaps()
	_draw_apollo_stripes()
	_draw_navigation_beacons()


func _draw_hull() -> void:
	var outer: PackedVector2Array = PackedVector2Array([
		Vector2(-2, 12), Vector2(1, 8), Vector2(7, 6), Vector2(12, 6),
		Vector2(13, 0), Vector2(41, 0), Vector2(43, 1), Vector2(54, 1),
		Vector2(57, 4), Vector2(62, 4), Vector2(66, 7), Vector2(66, 11),
		Vector2(62, 14), Vector2(54, 14), Vector2(51, 17), Vector2(13, 17),
		Vector2(12, 16), Vector2(2, 16), Vector2(-2, 14),
	])
	var outer_px: PackedVector2Array = _scale_points(outer, TILE_SIZE)
	draw_colored_polygon(outer_px, WALL_COLOR)
	draw_polyline(_closed_points(outer_px), STEEL_COLOR, 3.0, true)
	var inner: PackedVector2Array = PackedVector2Array([
		Vector2(0, 12), Vector2(2, 9), Vector2(8, 7), Vector2(13, 7),
		Vector2(14, 1), Vector2(53, 2), Vector2(56, 5), Vector2(62, 6),
		Vector2(64, 8), Vector2(64, 10), Vector2(61, 12), Vector2(53, 13),
		Vector2(50, 16), Vector2(14, 16), Vector2(12, 15), Vector2(3, 15),
	])
	draw_colored_polygon(_scale_points(inner, TILE_SIZE), Color("#8595A4"))


func _draw_room_floors() -> void:
	for room_id: StringName in _layout.room_ids():
		var room_data: Dictionary = _layout.room(room_id)
		var room_rect: Rect2i = _room_rect(room_data)
		var area: Rect2 = Rect2(Vector2(room_rect.position) * TILE_SIZE, Vector2(room_rect.size) * TILE_SIZE)
		draw_rect(area, _room_color(str(room_data.get("style", ""))))
		draw_rect(area, Color("#63778A"), false, 1.0)
		_draw_floor_grid(area)
		var label: String = Loc.t(str(room_data.get("name_key", "")))
		draw_string(ThemeDB.fallback_font, area.position + Vector2(6.0, 16.0), label, HORIZONTAL_ALIGNMENT_LEFT, area.size.x - 12.0, 6, Color("#3B4F63"))


func _room_color(style: String) -> Color:
	match style:
		"engine":
			return Color("#75818A")
		"storage":
			return Color("#A5B0B8")
		"meeting":
			return Color("#B5C0C7")
		"corridor":
			return Color("#C7D0D6")
		"cockpit":
			return Color("#C1CCD5")
		"bath":
			return Color("#AFC8CD")
		"galley":
			return Color("#D4D9D5")
		_:
			return FLOOR_COLOR


func _draw_floor_grid(area: Rect2) -> void:
	var x: float = area.position.x
	while x < area.end.x:
		draw_line(Vector2(x, area.position.y), Vector2(x, area.end.y), Color("#71829244"), 1.0)
		x += TILE_SIZE
	var y: float = area.position.y
	while y < area.end.y:
		draw_line(Vector2(area.position.x, y), Vector2(area.end.x, y), Color("#71829244"), 1.0)
		y += TILE_SIZE


func _draw_wall_edges() -> void:
	for room_id: StringName in _layout.room_ids():
		var room_rect: Rect2i = _room_rect(_layout.room(room_id))
		for side: String in ShipLayout.SIDES:
			for segment: Vector2i in _wall_segments(room_id, side, room_rect):
				draw_rect(_edge_rect(room_rect, side, segment), WALL_COLOR)
				draw_rect(_edge_rect(room_rect, side, segment).grow(-1.0), STEEL_COLOR)


func _draw_door_gaps() -> void:
	for door_id: String in _layout.doors:
		var door_data: Dictionary = _layout.doors[door_id] as Dictionary
		var cell: Array = door_data.get("cell", []) as Array
		var start: Vector2 = Vector2(int(cell[0]), int(cell[1])) * TILE_SIZE
		var side: String = str(door_data.get("side_a", ""))
		var door_w: float = float(door_data.get("width", 2)) * TILE_SIZE
		var rect: Rect2 = Rect2(start, Vector2(door_w, WALL_THICKNESS))
		if side == "left" or side == "right":
			rect = Rect2(start, Vector2(WALL_THICKNESS, door_w))
		draw_rect(rect, Color("#2A3D50"))


func _draw_apollo_stripes() -> void:
	for room_id: StringName in [StringName("kokpit"), StringName("ruang_tengah"), StringName("pentri")]:
		var rect: Rect2i = _room_rect(_layout.room(room_id))
		var start: Vector2 = Vector2(rect.position.x * TILE_SIZE, rect.position.y * TILE_SIZE + 2.0)
		var length: float = rect.size.x * TILE_SIZE
		draw_rect(Rect2(start, Vector2(length, 2.0)), Color("#263B5B"))
		draw_rect(Rect2(start + Vector2(0.0, 3.0), Vector2(length, 2.0)), Color("#C7544E"))
		draw_rect(Rect2(start + Vector2(0.0, 6.0), Vector2(length, 2.0)), GOLD_COLOR)


func _draw_navigation_beacons() -> void:
	draw_circle(Vector2(1020.0, 92.0), 3.0, Color("#E85D5D"))
	draw_circle(Vector2(1020.0, 204.0), 3.0, GOLD_COLOR)
	draw_circle(Vector2(39.0, 238.0), 3.0, TEAL_COLOR)


func _room_rect(room_data: Dictionary) -> Rect2i:
	var values: Array = room_data.get("rect", []) as Array
	return Rect2i(Vector2i(int(values[0]), int(values[1])), Vector2i(int(values[2]), int(values[3])))


func _scale_points(points: PackedVector2Array, scale_factor: float) -> PackedVector2Array:
	var scaled: PackedVector2Array = PackedVector2Array()
	for point: Vector2 in points:
		scaled.append(point * scale_factor)
	return scaled


func _closed_points(points: PackedVector2Array) -> PackedVector2Array:
	var closed: PackedVector2Array = points.duplicate()
	if not closed.is_empty():
		closed.append(closed[0])
	return closed
