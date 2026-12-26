extends Control
# boot.tscn (S18): Control penuh; label Loc "ui.boot.loading"; _ready: DataDB.load_all(),
# Settings dimuat otomatis, tunggu 1 frame, SceneRouter.goto_scene(MENU).

@onready var _loading_label: Label = $LoadingLabel


func _ready() -> void:
	DataDB.load_all()
	await get_tree().process_frame
	SceneRouter.goto_scene(SceneRouter.MENU)
