extends Control
# game_root.tscn (S18): label "ui.game.phase_ok" + tombol kembali ke menu. Semua teks via Loc.t.

@onready var _phase_label: Label = $VBox/PhaseLabel
@onready var _back_button: Button = $VBox/BackButton


func _ready() -> void:
	_phase_label.text = Loc.t("ui.game.phase_ok")
	_back_button.text = Loc.t("ui.common.back")
	_back_button.pressed.connect(_on_back)


func _on_back() -> void:
	SceneRouter.goto_scene(SceneRouter.MENU)
