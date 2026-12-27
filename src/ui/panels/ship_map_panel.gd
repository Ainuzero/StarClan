class_name ShipMapPanel
extends CanvasLayer
# S3: Peta mini kapal. Skema 10 ruangan sesuai topologi; ruangan saat ini disorot.
# Tap ruangan -> ShipWorld.fast_travel(room_id).
# Diodenjon aktif saat ShipWorld.input_locked (mode cutscene/dialog).

const PANEL_SIZE: Vector2 = Vector2(300.0, 200.0)
const ROOM_BOX: Vector2 = Vector2(52.0, 26.0)

# Posisi skema (x, y) dalam ruang panel 300x200 - mengikuti topologi kapal.
const SCHEMA: Dictionary = {
	&"kokpit": Vector2(24.0, 12.0),
	&"ruang_tengah": Vector2(24.0, 58.0),
	&"ruang_meeting": Vector2(124.0, 20.0),
	&"pentri": Vector2(124.0, 58.0),
	&"kamar_ryu": Vector2(24.0, 104.0),
	&"kamar_kru": Vector2(24.0, 140.0),
	&"kamar_mandi_ryu": Vector2(124.0, 104.0),
	&"kamar_mandi_kru": Vector2(124.0, 140.0),
	&"storage": Vector2(200.0, 58.0),
	&"ruang_mesin": Vector2(200.0, 12.0),
}

var ship_world: ShipWorld = null
var _panel: PanelContainer = null
var _canvas: Control = null
var _buttons: Dictionary = {}  # StringName -> Button
var _current_room: StringName = &""


func _ready() -> void:
	layer = 210
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("ship_map")
	visible = false
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.size = PANEL_SIZE
	add_child(_panel)
	var vbox: VBoxContainer = VBoxContainer.new()
	_panel.add_child(vbox)
	var title: Label = Label.new()
	title.text = Loc.t("ui.map.title")
	title.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	_canvas = Control.new()
	_canvas.custom_minimum_size = Vector2(280.0, 160.0)
	_canvas.size = Vector2(280.0, 160.0)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_canvas)
	_build_rooms()


func _build_rooms() -> void:
	for room_id: StringName in SCHEMA.keys():
		var pos: Vector2 = SCHEMA[room_id] as Vector2
		var button: Button = Button.new()
		button.name = str(room_id)
		button.text = Loc.t("ui.room." + str(room_id))
		button.size = ROOM_BOX
		button.custom_minimum_size = ROOM_BOX
		button.position = pos
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_on_room_pressed.bind(room_id))
		_canvas.add_child(button)
		_buttons[room_id] = button


func _on_room_pressed(room_id: StringName) -> void:
	if ship_world == null:
		return
	if ship_world.fast_travel(room_id):
		close_map()


func open_map(world: ShipWorld) -> void:
	ship_world = world
	if world != null and world.current_room != null:
		_current_room = world.current_room.room_id
	_refresh_highlight()
	visible = true


func close_map() -> void:
	visible = false


func is_open() -> bool:
	return visible


func _refresh_highlight() -> void:
	for room_id: StringName in _buttons.keys():
		var button: Button = _buttons[room_id] as Button
		if room_id == _current_room:
			button.modulate = Color(1.0, 0.85, 0.3, 1.0)
			button.disabled = true
		else:
			button.modulate = Color(0.8, 0.88, 1.0, 1.0)
			button.disabled = false


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch and event.is_pressed():
		close_map()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.is_pressed() and (event as InputEventKey).keycode == KEY_ESCAPE:
		close_map()
		get_viewport().set_input_as_handled()
