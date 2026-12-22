class_name TouchControls
extends CanvasLayer
# S7: layer 100: joystick kiri-bawah, tombol Aksi kanan-bawah, tombol menu kanan-atas.

signal move_input(dir: Vector2)
signal action_pressed()
signal menu_pressed()

const MENU_SIZE: float = 28.0

var joystick: VirtualJoystickControl = null
var action_button: ActionButton = null
var menu_button: Button = null


func _ready() -> void:
	layer = 100
	_build()


func _build() -> void:
	if joystick != null:
		return
	var mode_str: String = str(Settings.get_value(&"joystick_mode", "tetap"))
	joystick = VirtualJoystickControl.new()
	joystick.name = "VirtualJoystick"
	joystick.mode = StringName(mode_str)
	add_child(joystick)
	joystick.direction_changed.connect(_on_joystick_dir)
	action_button = ActionButton.new()
	action_button.name = "ActionButton"
	add_child(action_button)
	action_button.pressed.connect(_on_action_pressed)
	menu_button = Button.new()
	menu_button.name = "MenuButton"
	menu_button.custom_minimum_size = Vector2(MENU_SIZE, MENU_SIZE)
	menu_button.anchor_left = 1.0
	menu_button.anchor_top = 0.0
	menu_button.anchor_right = 1.0
	menu_button.anchor_bottom = 0.0
	menu_button.offset_left = -MENU_SIZE - 6.0
	menu_button.offset_top = 6.0
	menu_button.offset_right = -6.0
	menu_button.offset_bottom = 6.0 + MENU_SIZE
	menu_button.text = "="
	menu_button.pressed.connect(_on_menu_pressed)
	add_child(menu_button)


func set_action(is_available: bool, text: String) -> void:
	if action_button != null:
		action_button.set_state(is_available, text)


func _on_joystick_dir(dir: Vector2) -> void:
	move_input.emit(dir)


func _on_action_pressed() -> void:
	action_pressed.emit()


func _on_menu_pressed() -> void:
	menu_pressed.emit()
