class_name TouchControls
extends CanvasLayer
# S7: TouchControls (CanvasLayer layer 100): joystick, ActionButton, tombol menu -> PauseOverlay.
# World tap -> TouchGestureClassifier -> tap: titik layar -> dunia -> sel -> RoomGrid.find_path -> Ryu.follow_path.
# Mouse (desktop) via emulate_touch_from_mouse; keyboard WASD/panah + Enter/Space sebagai Aksi untuk uji desktop.

@onready var _joystick: VirtualJoystick = $VirtualJoystick
@onready var _action_button: ActionButton = $ActionButton
@onready var _menu_button: Button = $MenuButton
@onready var _ryu_label: Label = $RyuLabel

var _ryu: Ryu = null
var _gesture: TouchGestureClassifier = TouchGestureClassifier.new()
var _tap_target: Vector2 = Vector2.ZERO
var _tap_mode: bool = false


func _ready() -> void:
	layer = 100
	_joystick.direction_changed.connect(_on_joystick_direction)
	_menu_button.pressed.connect(_on_menu_pressed)
	_set_ryu()


func _set_ryu() -> void:
	var ship_world: Node = get_tree().get_first_node_in_group("ship_world")
	if ship_world != null:
		_ryu = ship_world.get_node_or_null("Ryu")


func _process(delta: float) -> void:
	if _ryu == null:
		_set_ryu()
		return
	# joystick input
	var dir: Vector2 = _joystick.get_direction()
	if dir.length() > 0.0:
		_ryu.set_move_input(dir)
	# keyboard (desktop)
	var move: Vector2 = Vector2.ZERO
	if Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
		move.x += 1.0
	if Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A):
		move.x -= 1.0
	if Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
		move.y += 1.0
	if Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W):
		move.y -= 1.0
	if move.length() > 0.0:
		_ryu.set_move_input(move)
	if Input.is_action_just_pressed("ui_accept") or Input.is_key_just_pressed(KEY_RETURN) or Input.is_key_just_pressed(KEY_SPACE):
		_on_action_pressed()
	# update action button target
	var interactable: Interactable = _ryu.current_interactable()
	if interactable != null:
		_action_button.set_active(true, interactable.prompt_key, interactable.action)
		_action_button.target_id = interactable.id
	else:
		_action_button.set_active(false)


func _on_joystick_direction(dir: Vector2) -> void:
	if _ryu != null:
		_ryu.set_move_input(dir)


func _on_action_pressed() -> void:
	if _ryu != null:
		var interactable: Interactable = _ryu.current_interactable()
		if interactable != null and EventBus != null:
			EventBus.interaction_requested.emit(interactable.action, interactable.id)


func _on_menu_pressed() -> void:
	var overlay: PauseOverlay = get_node_or_null("../overlays/PauseOverlay")
	if overlay != null:
		overlay.show()
	get_tree().paused = true


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t: InputEventScreenTouch = event as InputEventScreenTouch
		if t.pressed:
			_tap_mode = _gesture.feed(&"pressed", t.index, t.position, Time.get_ticks_msec())
		else:
			var result: StringName = _gesture.feed(&"released", t.index, t.position, Time.get_ticks_msec())
			if result == &"tap" and _ryu != null:
				_tap_to_world(t.position)
	elif event is InputEventScreenDrag:
		var d: InputEventScreenDrag = event as InputEventScreenDrag
		_gesture.feed(&"dragged", d.index, d.position, Time.get_ticks_msec())


func _tap_to_world(screen_pos: Vector2) -> void:
	if _ryu == null or _ryu.grid == null:
		return
	var world_pos: Vector2 = get_canvas_transform().affine_inverse() * screen_pos
	var cell: Vector2i = _ryu.grid.world_to_cell(world_pos)
	var ryu_cell: Vector2i = _ryu.grid.world_to_cell(_ryu.position)
	var path: Array[Vector2i] = _ryu.grid.find_path(ryu_cell, cell)
	if path.size() > 0:
		_ryu.follow_path(path, _ryu.grid)
