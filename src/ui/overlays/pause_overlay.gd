class_name PauseOverlay
extends CanvasLayer
# S11: PauseOverlay - tombol Android Back atau tombol menu -> overlay Lanjut / Menu Utama.
# Game dijeda (get_tree().paused) kecuali overlay.

var _panel: PanelContainer = null


func _ready() -> void:
	layer = 200
	visible = false
	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.size = Vector2(240.0, 120.0)
	add_child(_panel)
	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGN_CENTER
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.add_child(vbox)
	var lbl: Label = Label.new()
	lbl.text = "Game Dijeda"
	lbl.align = Label.ALIGN_CENTER
	vbox.add_child(lbl)
	var btn_lanjut: Button = Button.new()
	btn_lanjut.text = "Lanjut"
	btn_lanjut.custom_minimum_size = Vector2(120.0, 36.0)
	btn_lanjut.pressed.connect(_on_lanjut)
	vbox.add_child(btn_lanjut)
	var btn_menu: Button = Button.new()
	btn_menu.text = "Menu Utama"
	btn_menu.custom_minimum_size = Vector2(120.0, 36.0)
	btn_menu.pressed.connect(_on_menu)
	vbox.add_child(btn_menu)


func show() -> void:
	visible = true
	get_tree().paused = true


func hide() -> void:
	visible = false
	get_tree().paused = false


func _on_lanjut() -> void:
	hide()


func _on_menu() -> void:
	hide()
	if SceneRouter != null:
		SceneRouter.goto_scene(SceneRouter.MENU)
