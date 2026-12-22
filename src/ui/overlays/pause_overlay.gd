class_name PauseOverlay
extends CanvasLayer
# S11: overlay jeda (layer 120, process_mode ALWAYS). Lanjut / Menu Utama.

signal closed()

var _root: Control = null
var _title: Label = null
var _resume: Button = null
var _main_menu: Button = null


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func _build() -> void:
	if _root != null:
		return
	_root = Control.new()
	_root.name = "Root"
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.02, 0.02, 0.06, 0.6)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box: VBoxContainer = VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	_root.add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_title)
	_resume = Button.new()
	_resume.custom_minimum_size = Vector2(140, 36)
	_resume.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_resume.pressed.connect(close)
	box.add_child(_resume)
	_main_menu = Button.new()
	_main_menu.custom_minimum_size = Vector2(140, 36)
	_main_menu.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_main_menu.pressed.connect(_on_main_menu)
	box.add_child(_main_menu)


func open() -> void:
	_ensure()
	_title.text = Loc.t("ui.pause.title")
	_resume.text = Loc.t("ui.pause.resume")
	_main_menu.text = Loc.t("ui.pause.main_menu")
	visible = true
	if is_inside_tree():
		get_tree().paused = true


func close() -> void:
	visible = false
	if is_inside_tree():
		get_tree().paused = false
	closed.emit()


func is_open() -> bool:
	return visible


func _on_main_menu() -> void:
	close()
	SceneRouter.goto_scene(SceneRouter.MENU)


func _ensure() -> void:
	if _root == null:
		_build()
