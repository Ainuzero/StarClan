extends Control
# main_menu.tscn (S18 + Fase 02 Uji Visual): judul "StarClan", tombol Mulai Baru,
# tombol Uji Visual, tombol Bahasa (id/en), dan Area Uji Sentuh (multitouch).

@onready var _title_label: Label = $VBox/TitleLabel
@onready var _new_game_button: Button = $VBox/NewGameButton
@onready var _visual_test_button: Button = $VBox/VisualTestButton
@onready var _language_button: Button = $VBox/LanguageButton
@onready var _touch_label: Label = $TouchPanel/TouchLabel
@onready var _touch_view: Control = $TouchPanel/TouchView

var _touch_points: Array[int] = []


func _ready() -> void:
	_refresh_texts()
	_new_game_button.pressed.connect(_on_new_game)
	_visual_test_button.pressed.connect(_on_visual_test)
	_language_button.pressed.connect(_on_toggle_language)
	_touch_view.gui_input.connect(_on_touch_input)


func _refresh_texts() -> void:
	_title_label.text = Loc.t("ui.menu.title")
	_new_game_button.text = Loc.t("ui.menu.new_game")
	_visual_test_button.text = Loc.t("ui.menu.visual_test")
	_language_button.text = Loc.t("ui.menu.language")


func _on_new_game() -> void:
<<<<<<< HEAD
	GameState.new_game(int(Time.get_unix_time_from_system()))
=======
	GameState.new_game(randi())
>>>>>>> origin2/main
	SceneRouter.goto_scene(SceneRouter.GAME)


func _on_visual_test() -> void:
	SceneRouter.goto_scene(SceneRouter.VISUAL_TEST)


func _on_toggle_language() -> void:
	if Loc.language() == &"id":
		Loc.set_language(&"en")
	else:
		Loc.set_language(&"id")
	_refresh_texts()


func _on_touch_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t: InputEventScreenTouch = event as InputEventScreenTouch
		if t.pressed:
			if not _touch_points.has(t.index):
				_touch_points.append(t.index)
				_update_touch_label()
		else:
			_touch_points.erase(t.index)
			_update_touch_label()
	elif event is InputEventScreenDrag:
		var d: InputEventScreenDrag = event as InputEventScreenDrag
		if _touch_points.has(d.index):
			_update_touch_label()


func _update_touch_label() -> void:
	_touch_label.text = "%s: %d" % [Loc.t("ui.menu.touch_test"), _touch_points.size()]
