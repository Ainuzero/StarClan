extends Node
# game_root.tscn (Fase 03): ShipWorld + TouchControls + FadeLayer + PauseOverlay.
# Tap dunia -> jalur sel. Joystick/WASD -> gerak. Enter/Space/tombol Aksi -> interaksi.

const TOAST_SECONDS: float = 2.5
const TOAST_LAYER: int = 110
const START_ROOM: StringName = &"kokpit"
const START_SPAWN: StringName = &"default"

var world: ShipWorld = null
var touch: TouchControls = null
var pause_overlay: PauseOverlay = null
var fade: FadeLayer = null
var _classifier: TouchGestureClassifier = null
var _toast_label: Label = null
var _toast_timer: float = 0.0
var _joy_dir: Vector2 = Vector2.ZERO


func _ready() -> void:
	_classifier = TouchGestureClassifier.new()
	_build_world()
	_build_toast()
	_build_controls()
	EventBus.toast_requested.connect(_on_toast_requested)
	world.enter_room(START_ROOM, START_SPAWN)


func _exit_tree() -> void:
	if EventBus.toast_requested.is_connected(_on_toast_requested):
		EventBus.toast_requested.disconnect(_on_toast_requested)
	if is_inside_tree():
		get_tree().paused = false


func _build_world() -> void:
	fade = FadeLayer.new()
	fade.name = "FadeLayer"
	add_child(fade)
	world = ShipWorld.new()
	world.name = "ShipWorld"
	world.fade = fade
	add_child(world)


func _build_toast() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "ToastLayer"
	layer.layer = TOAST_LAYER
	add_child(layer)
	_toast_label = Label.new()
	_toast_label.name = "ToastLabel"
	_toast_label.visible = false
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.anchor_left = 0.12
	_toast_label.anchor_right = 0.88
	_toast_label.anchor_top = 0.7
	_toast_label.anchor_bottom = 0.72
	_toast_label.offset_bottom = 40.0
	layer.add_child(_toast_label)


func _build_controls() -> void:
	touch = TouchControls.new()
	touch.name = "TouchControls"
	add_child(touch)
	touch.move_input.connect(_on_move_input)
	touch.action_pressed.connect(_on_action_pressed)
	touch.menu_pressed.connect(_on_menu_pressed)
	pause_overlay = PauseOverlay.new()
	pause_overlay.name = "PauseOverlay"
	add_child(pause_overlay)


func _process(delta: float) -> void:
	_apply_movement()
	_update_action_hint()
	_update_toast(delta)


func _apply_movement() -> void:
	if world == null or world.ryu == null:
		return
	var kb: Vector2 = _keyboard_dir()
	var dir: Vector2 = kb if kb.length() > 0.05 else _joy_dir
	world.ryu.set_move_input(dir)


func _keyboard_dir() -> Vector2:
	var v: Vector2 = Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		v.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		v.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		v.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		v.y += 1.0
	return v.normalized()


func _update_action_hint() -> void:
	if touch == null or world == null or world.ryu == null:
		return
	var itg: Interactable = world.ryu.current_interactable()
	if itg != null:
		touch.set_action(true, itg.prompt_text())
	else:
		touch.set_action(false, Loc.t("ui.hud.action"))


func _update_toast(delta: float) -> void:
	if _toast_timer <= 0.0:
		return
	_toast_timer -= delta
	if _toast_timer <= 0.0 and _toast_label != null:
		_toast_label.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t: InputEventScreenTouch = event as InputEventScreenTouch
		var et: StringName = &"down" if t.pressed else &"up"
		var res: StringName = _classifier.feed(et, t.index, t.position, Time.get_ticks_msec())
		if res == &"tap":
			_tap_world(t.position)
		return
	if event is InputEventScreenDrag:
		var d: InputEventScreenDrag = event as InputEventScreenDrag
		_classifier.feed(&"move", d.index, d.position, Time.get_ticks_msec())
		return
	if event is InputEventKey:
		var k: InputEventKey = event as InputEventKey
		if k.pressed and not k.echo:
			_on_key(k)


func _on_key(k: InputEventKey) -> void:
	if k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER or k.keycode == KEY_SPACE:
		_on_action_pressed()
	elif k.keycode == KEY_ESCAPE:
		_on_menu_pressed()


func _tap_world(screen_pos: Vector2) -> void:
	if world == null:
		return
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var world_pos: Vector2 = vp.get_canvas_transform().affine_inverse() * screen_pos
	world.tap_at(world_pos)


func _on_move_input(dir: Vector2) -> void:
	_joy_dir = dir


func _on_action_pressed() -> void:
	if pause_overlay != null and pause_overlay.is_open():
		return
	if world != null:
		world.do_action()


func _on_menu_pressed() -> void:
	if pause_overlay != null and not pause_overlay.is_open():
		pause_overlay.open()


func _on_toast_requested(text_key: String, args: Array) -> void:
	if _toast_label == null:
		return
	_toast_label.text = Loc.t(text_key, args)
	_toast_label.visible = true
	_toast_timer = TOAST_SECONDS


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and pause_overlay != null:
		if pause_overlay.is_open():
			pause_overlay.close()
		else:
			pause_overlay.open()
