class_name TouchControls
extends CanvasLayer
const VIEW_SIZE: Vector2 = Vector2(480.0,270.0)
var _surface: Control
var _room_label: Label
var _joystick: TouchJoystick
var _action_button: ActionButton
var _menu_button: Button
var _map_button: Button
var _ryu: Ryu
var _gesture: TouchGestureClassifier = TouchGestureClassifier.new()
var _wardrobe: WardrobePanel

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
	_surface = Control.new()
	_surface.name = "TouchSurface"
	_surface.mouse_filter = Control.MOUSE_FILTER_PASS
	_surface.size = VIEW_SIZE
	add_child(_surface)
	_surface.gui_input.connect(_on_surface_input)
	_joystick = TouchJoystick.new()
	_joystick.name = "TouchJoystick"
	add_child(_joystick)
	_joystick.custom_minimum_size = TouchJoystick.AREA_SIZE
	_joystick.size = TouchJoystick.AREA_SIZE
	_joystick.position = Vector2(0.0,VIEW_SIZE.y-TouchJoystick.AREA_SIZE.y)
	_action_button = ActionButton.new()
	_action_button.name = "ActionButton"
	add_child(_action_button)
	_action_button.custom_minimum_size = Vector2(44.0,44.0)
	_action_button.size = Vector2(44.0,44.0)
	_action_button.position = Vector2(VIEW_SIZE.x-52.0,VIEW_SIZE.y-52.0)
	_menu_button = Button.new()
	_menu_button.name = "MenuButton"
	add_child(_menu_button)
	_menu_button.custom_minimum_size = Vector2(34.0,34.0)
	_menu_button.size = Vector2(34.0,34.0)
	_menu_button.position = Vector2(VIEW_SIZE.x-32.0,4.0)
	_menu_button.focus_mode = Control.FOCUS_NONE
	_menu_button.text = "☰"
	_menu_button.tooltip_text = "Menu"
	_map_button = Button.new()
	_map_button.name = "MapButton"
	add_child(_map_button)
	_map_button.custom_minimum_size = Vector2(34.0,34.0)
	_map_button.size = Vector2(34.0,34.0)
	_map_button.position = Vector2(VIEW_SIZE.x-64.0,4.0)
	_map_button.focus_mode = Control.FOCUS_NONE
	_map_button.text = "⌖"
	_map_button.tooltip_text = "Peta"

func _build_hud() -> void:
	HudStyle.apply(_action_button,22)
	HudStyle.apply(_menu_button,8)
	HudStyle.apply(_map_button,8)
	var chip := Button.new()
	HudStyle.apply(chip,8)
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.position = Vector2(10.0,8.0)
	chip.size = Vector2(132.0,34.0)
	chip.text = ""
	chip.tooltip_text = "Status karakter dan lokasi"
	add_child(chip)
	var face := TextureRect.new()
	face.texture = AssetLib.texture(&"portrait.ryu.netral")
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.position = Vector2(5.0,5.0)
	face.size = Vector2(24.0,24.0)
	chip.add_child(face)
	_room_label = Label.new()
	_room_label.position = Vector2(34.0,4.0)
	_room_label.size = Vector2(94.0,26.0)
	_room_label.add_theme_font_size_override("font_size",9)
	_room_label.add_theme_color_override("font_color", Color("dce9f5"))
	chip.add_child(_room_label)
	HudStyle.apply(chip, 9)

func _layout_ui() -> void:
	var view := get_viewport().get_visible_rect().size
	_surface.size = view
	_joystick.position = Vector2(12.0,view.y-TouchJoystick.AREA_SIZE.y-8.0)
	_action_button.position = view-Vector2(58.0,58.0)
	_menu_button.position = Vector2(view.x-44.0,8.0)
	_map_button.position = Vector2(view.x-84.0,8.0)

func _process(_delta: float) -> void:
	if _ryu == null:
		_ryu = _find_ryu()
		if _ryu == null: return
	var world := _find_ship_world()
	if world != null: _room_label.text = "RYU  •  "+str(world.current_region_id()).capitalize()
	if get_tree().paused: return
	var dir := _joystick.get_direction()
	if dir.length() > 0.0: _ryu.set_move_input(dir)
	var move := Vector2.ZERO
	if Input.is_action_pressed("ui_right") or Input.is_physical_key_pressed(KEY_D): move.x += 1.0
	if Input.is_action_pressed("ui_left") or Input.is_physical_key_pressed(KEY_A): move.x -= 1.0
	if Input.is_action_pressed("ui_down") or Input.is_physical_key_pressed(KEY_S): move.y += 1.0
	if Input.is_action_pressed("ui_up") or Input.is_physical_key_pressed(KEY_W): move.y -= 1.0
	if move.length() > 0.0: _ryu.set_move_input(move)
	var interactable := _ryu.current_interactable()
	if interactable != null:
		_action_button.set_active(true,interactable.prompt_key,interactable.action)
		_action_button.target_id = interactable.id
	else: _action_button.set_active(false)

func _find_ryu() -> Ryu:
	var found := get_tree().get_first_node_in_group("ship_world")
	return (found as ShipWorld).ryu if found != null else null

func _on_joystick_direction(dir: Vector2) -> void:
	if _ryu != null and not get_tree().paused: _ryu.set_move_input(dir)

func _on_action_pressed() -> void:
	if _ryu == null: return
	var target := _ryu.current_interactable()
	if target != null: EventBus.interaction_requested.emit(target.action,target.id)

func _on_interaction_requested(action_id: StringName,target_id: StringName) -> void:
	if target_id == &"lemari_ryu":
		_open_wardrobe()
		return
	EventBus.toast_requested.emit("ui.examine."+str(target_id),[])

func _open_wardrobe() -> void:
	if _wardrobe != null and is_instance_valid(_wardrobe): return
	if _ryu == null: _ryu = _find_ryu()
	if _ryu == null: return
	_ryu.cancel_path()
	_ryu.set_move_input(Vector2.ZERO)
	_wardrobe = WardrobePanel.new()
	add_child(_wardrobe)
	_wardrobe.tree_exited.connect(_on_wardrobe_tree_exited)
	_wardrobe.open_for(_ryu)

func _on_wardrobe_tree_exited() -> void:
	_wardrobe = null

func _on_menu_pressed() -> void:
	var panel := _find_pause_overlay()
	if panel != null: panel.open_overlay()
	else: get_tree().paused = true

func _on_map_pressed() -> void:
	var world := _find_ship_world()
	if world == null: return
	var panel := _find_map_panel()
	if panel != null: panel.open_map(world)

func _find_ship_world() -> ShipWorld:
	return get_tree().get_first_node_in_group("ship_world") as ShipWorld

func _find_map_panel() -> ShipMapPanel:
	return get_tree().get_first_node_in_group("ship_map") as ShipMapPanel

func _find_pause_overlay() -> PauseOverlay:
	return get_tree().get_first_node_in_group("pause_overlay") as PauseOverlay

func _on_surface_input(event: InputEvent) -> void:
	if get_tree().paused: return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed: _gesture.feed(&"pressed",touch.index,touch.position,Time.get_ticks_msec())
		else:
			var result: StringName = _gesture.feed(&"released",touch.index,touch.position,Time.get_ticks_msec())
			var world := _find_ship_world()
			if result == &"tap" and (world == null or not world.is_pinching()): _tap_to_world(touch.position)
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		_gesture.feed(&"dragged",drag.index,drag.position,Time.get_ticks_msec())

func _tap_to_world(screen_pos: Vector2) -> void:
	if _ryu == null or _ryu.grid == null: return
	var world_pos := get_viewport().get_canvas_transform().affine_inverse()*screen_pos
	var cell := _ryu.grid.world_to_cell(world_pos)
	var player_cell := _ryu.grid.world_to_cell(_ryu.position)
	var path := _ryu.grid.find_path(player_cell,cell)
	if path.size() > 0: _ryu.follow_path(path,_ryu.grid)
