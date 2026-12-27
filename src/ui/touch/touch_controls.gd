class_name TouchControls
extends CanvasLayer
# UI sentuh (CanvasLayer layer 100):
#  - TouchSurface : Control 480x270 penuh, menangkap tap/drag di dunia -> tap-to-move.
#  - TouchJoystick: 120x120 di kiri-bawah.
#  - ActionButton : 44x40 di kanan-bawah.
#  - MenuButton    : 28x28 di kanan-atas -> PauseOverlay.
#  - MapButton    : 28x28 di kanan-atas (dekat menu) -> peta mini (alternatif/debug).
# Semua posisi dihitung dari ukuran viewport -> responsif terhadap rasio layar.

const VIEW_SIZE: Vector2 = Vector2(480.0, 270.0)

var _surface: Control = null
var _room_label: Label = null
var _joystick: TouchJoystick = null
var _action_button: ActionButton = null
var _menu_button: Button = null
var _map_button: Button = null
var _ryu: Ryu = null
var _gesture: TouchGestureClassifier = TouchGestureClassifier.new()


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_build_hud()
	get_viewport().size_changed.connect(_layout_ui)
	_layout_ui()
	_joystick.direction_changed.connect(_on_joystick_direction)
	_menu_button.pressed.connect(_on_menu_pressed)
	_map_button.pressed.connect(_on_map_pressed)
	EventBus.interaction_requested.connect(_on_interaction_requested)


func _build_ui() -> void:
	# permukaan dunia (tap-to-move) - paling bawah
	_surface = Control.new()
	_surface.name = "TouchSurface"
	_surface.mouse_filter = Control.MOUSE_FILTER_PASS
	_surface.position = Vector2.ZERO
	_surface.size = VIEW_SIZE
	add_child(_surface)
	_surface.gui_input.connect(_on_surface_input)

	# joystick kiri-bawah
	_joystick = TouchJoystick.new()
	_joystick.name = "TouchJoystick"
	add_child(_joystick)
	_joystick.custom_minimum_size = TouchJoystick.AREA_SIZE
	_joystick.size = TouchJoystick.AREA_SIZE
	_joystick.position = Vector2(0.0, VIEW_SIZE.y - TouchJoystick.AREA_SIZE.y)

	# tombol aksi kanan-bawah
	_action_button = ActionButton.new()
	_action_button.name = "ActionButton"
	add_child(_action_button)
	_action_button.custom_minimum_size = Vector2(44.0, 44.0)
	_action_button.size = Vector2(44.0, 44.0)
	_action_button.position = Vector2(VIEW_SIZE.x - 52.0, VIEW_SIZE.y - 52.0)

	# tombol menu kanan-atas
	_menu_button = Button.new()
	_menu_button.name = "MenuButton"
	add_child(_menu_button)
	_menu_button.custom_minimum_size = Vector2(28.0, 28.0)
	_menu_button.size = Vector2(28.0, 28.0)
	_menu_button.position = Vector2(VIEW_SIZE.x - 32.0, 4.0)
	_menu_button.focus_mode = Control.FOCUS_NONE
	_menu_button.text = "II"

	# tombol peta (alternatif/debug, bukan navigasi utama)
	_map_button = Button.new()
	_map_button.name = "MapButton"
	add_child(_map_button)
	_map_button.custom_minimum_size = Vector2(28.0, 28.0)
	_map_button.size = Vector2(28.0, 28.0)
	_map_button.position = Vector2(VIEW_SIZE.x - 64.0, 4.0)
	_map_button.focus_mode = Control.FOCUS_NONE
	_map_button.text = "MAP"


func _build_hud() -> void:
	HudStyle.apply(_action_button, 22)
	HudStyle.apply(_menu_button, 8)
	HudStyle.apply(_map_button, 8)
	var chip: Button = Button.new()
	HudStyle.apply(chip, 8)
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.position = Vector2(10.0, 8.0)
	chip.size = Vector2(112.0, 30.0)
	add_child(chip)
	var face: TextureRect = TextureRect.new()
	face.texture = AssetLib.texture(&"portrait.ryu.netral")
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.position = Vector2(3.0, 3.0)
	face.size = Vector2(24.0, 24.0)
	chip.add_child(face)
	_room_label = Label.new()
	_room_label.position = Vector2(31.0, 3.0)
	_room_label.add_theme_font_size_override("font_size", 8)
	chip.add_child(_room_label)


func _layout_ui() -> void:
	var view: Vector2 = get_viewport().get_visible_rect().size
	_surface.size = view
	_joystick.position = Vector2(12.0, view.y - TouchJoystick.AREA_SIZE.y - 8.0)
	_action_button.position = view - Vector2(58.0, 58.0)
	_menu_button.position = Vector2(view.x - 38.0, 8.0)
	_map_button.position = Vector2(view.x - 72.0, 8.0)


func _process(_delta: float) -> void:
	if _ryu == null:
		_ryu = _find_ryu()
		if _ryu == null:
			return
	var world: ShipWorld = _find_ship_world()
	if world != null:
		_room_label.text = "RYU\n" + str(world.current_region_id()).capitalize()
	var dir: Vector2 = _joystick.get_direction()
	if dir.length() > 0.0:
		_ryu.set_move_input(dir)
	# keyboard (desktop): WASD + panah
	var move: Vector2 = Vector2.ZERO
	if Input.is_action_pressed("ui_right") or Input.is_physical_key_pressed(KEY_D):
		move.x += 1.0
	if Input.is_action_pressed("ui_left") or Input.is_physical_key_pressed(KEY_A):
		move.x -= 1.0
	if Input.is_action_pressed("ui_down") or Input.is_physical_key_pressed(KEY_S):
		move.y += 1.0
	if Input.is_action_pressed("ui_up") or Input.is_physical_key_pressed(KEY_W):
		move.y -= 1.0
	if move.length() > 0.0:
		_ryu.set_move_input(move)
	# Enter / Space sebagai tombol Aksi
	if Input.is_physical_key_pressed(KEY_ENTER) or Input.is_physical_key_pressed(KEY_SPACE):
		_on_action_pressed()
	# update tombol Aksi
	var interactable: Interactable = _ryu.current_interactable()
	if interactable != null:
		_action_button.set_active(true, interactable.prompt_key, interactable.action)
		_action_button.target_id = interactable.id
	else:
		_action_button.set_active(false)


func _find_ryu() -> Ryu:
	var ship_world: Node = get_tree().get_first_node_in_group("ship_world")
	if ship_world == null:
		return null
	return (ship_world as ShipWorld).ryu


func _on_joystick_direction(dir: Vector2) -> void:
	if _ryu != null:
		_ryu.set_move_input(dir)


func _on_action_pressed() -> void:
	if _ryu == null:
		return
	var interactable: Interactable = _ryu.current_interactable()
	if interactable != null and EventBus != null:
		EventBus.interaction_requested.emit(interactable.action, interactable.id)


func _on_interaction_requested(action_id: StringName, target_id: StringName) -> void:
	# Fase 07 membuat handler fungsional; sekarang tampilkan examine sebagai toast
	var key: String = "ui.examine." + str(target_id)
	EventBus.toast_requested.emit(key, [])


func _on_menu_pressed() -> void:
	var overlay: PauseOverlay = _find_pause_overlay()
	if overlay != null:
		overlay.open_overlay()
	else:
		get_tree().paused = true


func _on_map_pressed() -> void:
	var world: ShipWorld = _find_ship_world()
	if world == null:
		return
	var panel: ShipMapPanel = _find_map_panel()
	if panel != null:
		panel.open_map(world)


func _find_ship_world() -> ShipWorld:
	var found: Node = get_tree().get_first_node_in_group("ship_world")
	return found as ShipWorld


func _find_map_panel() -> ShipMapPanel:
	var found: Node = get_tree().get_first_node_in_group("ship_map")
	return found as ShipMapPanel


func _find_pause_overlay() -> PauseOverlay:
	var found: Node = get_tree().get_first_node_in_group("pause_overlay")
	return found as PauseOverlay


func _on_surface_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed:
			_gesture.feed(&"pressed", touch.index, touch.position, Time.get_ticks_msec())
		else:
			var result: StringName = _gesture.feed(&"released", touch.index, touch.position, Time.get_ticks_msec())
			var world: ShipWorld = _find_ship_world()
			if result == &"tap" and (world == null or not world.is_pinching()):
				_tap_to_world(touch.position)
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		_gesture.feed(&"dragged", drag.index, drag.position, Time.get_ticks_msec())


func _tap_to_world(screen_pos: Vector2) -> void:
	if _ryu == null or _ryu.grid == null:
		return
	var world_pos: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * screen_pos
	var cell: Vector2i = _ryu.grid.world_to_cell(world_pos)
	var ryu_cell: Vector2i = _ryu.grid.world_to_cell(_ryu.position)
	var path: Array[Vector2i] = _ryu.grid.find_path(ryu_cell, cell)
	if path.size() > 0:
		_ryu.follow_path(path, _ryu.grid)
