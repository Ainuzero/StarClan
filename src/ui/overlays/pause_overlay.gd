class_name PauseOverlay
extends CanvasLayer
# S11: PauseOverlay - tombol Android Back atau tombol menu -> overlay Lanjut / Menu Utama.
# Game dijeda (get_tree().paused) kecuali overlay.

var _panel: PanelContainer = null
var _resume_button: Button = null
var _menu_button: Button = null


func _ready() -> void:
	layer = 200
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("pause_overlay")
	visible = false
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.size = Vector2(240.0, 120.0)
	add_child(_panel)
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_panel.add_child(vbox)
	var lbl: Label = Label.new()
	lbl.text = "Game Dijeda"
	lbl.horizontal_alignment = HorizontalAlignment.HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(lbl)
	_resume_button = Button.new()
	_resume_button.text = "Lanjut"
	_resume_button.custom_minimum_size = Vector2(120.0, 36.0)
	_resume_button.pressed.connect(_on_lanjut)
	vbox.add_child(_resume_button)
	_menu_button = Button.new()
	_menu_button.text = "Menu Utama"
	_menu_button.custom_minimum_size = Vector2(120.0, 36.0)
	_menu_button.pressed.connect(_on_menu)
	vbox.add_child(_menu_button)


func open_overlay() -> void:
	visible = true
	get_tree().paused = true


func close_overlay() -> void:
	visible = false
	get_tree().paused = false


func _on_lanjut() -> void:
	close_overlay()


func _on_menu() -> void:
	close_overlay()
	if SceneRouter != null:
		SceneRouter.goto_scene(SceneRouter.MENU)
