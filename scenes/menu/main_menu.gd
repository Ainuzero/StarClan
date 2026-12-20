extends Control
# main_menu.tscn (S18): judul "StarClan", tombol Mulai Baru (GameState.new_game(randi()) lalu GAME),
# tombol Bahasa (toggle id/en, teks berubah langsung), Area Uji Sentuh (label koordinat & jumlah jari saat disentuh, multitouch).
# Semua teks via Loc.t.

@onready var _title_label: Label = $VBox/TitleLabel
@onready var _new_game_button: Button = $VBox/NewGameButton
@onready var _language_button: Button = $VBox/LanguageButton
@onready var _touch_label: Label = $TouchPanel/TouchLabel
@onready var _touch_view: Control = $TouchPanel/TouchView

var _touch_points: Array = []


func _ready() -> void:
	_title_label.text = Loc.t("ui.menu.title")
	_new_game_button.text = Loc.t("ui.menu.new_game")
	_language_button.text = Loc.t("ui.menu.language")
	_new_game_button.pressed.connect(_on_new_game)
	_language_button.pressed.connect(_on_toggle_language)
	_touch_view.gui_input.connect(_on_touch_input)


func _on_new_game() -> void:
	GameState.new_game(randi())
	SceneRouter.goto_scene(SceneRouter.GAME)


func _on_toggle_language() -> void:
	if Loc.language() == &"id":
		Loc.set_language(&"en")
	else:
		Loc.set_language(&"id")
	_language_button.text = Loc.t("ui.menu.language")
	_new_game_button.text = Loc.t("ui.menu.new_game")


func _on_touch_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t: InputEventScreenTouch = event
		if t.pressed:
			if not _touch_points.has(t.index):
				_touch_points.append(t.index)
				_update_touch_label()
		else:
			_touch_points.erase(t.index)
			_update_touch_label()
	elif event is InputEventScreenDrag:
		var d: InputEventScreenDrag = event
		if _touch_points.has(d.index):
			_update_touch_label()


func _update_touch_label() -> void:
	_touch_label.text = "Jari: %d\n" % _touch_points.size()
	for i in range(_touch_points.size()):
		_touch_label.text += "finger %d\n" % _touch_points[i]
