class_name BagHudButton
extends Control
## HUD button "Tas" opening CargoPanel cleanly with TimeSystem pause management.

@onready var _bag_button: Button = %TasHudButton
@export var cargo_panel_scene: PackedScene

var _panel_instance: CargoPanel = null


func _ready() -> void:
	if _bag_button != null:
		_bag_button.text = _tr("ui.hud.tas", "Tas")
		_bag_button.pressed.connect(open_bag)


func open_bag(open_crafting: bool = false, station_filter: StringName = &"") -> void:
	if _panel_instance == null:
		var scene_res: PackedScene = cargo_panel_scene
		if scene_res == null and ResourceLoader.exists("res://scenes/ui/cargo_panel.tscn"):
			scene_res = load("res://scenes/ui/cargo_panel.tscn") as PackedScene
		if scene_res == null:
			return
		_panel_instance = scene_res.instantiate() as CargoPanel
		get_tree().root.add_child(_panel_instance)
	_panel_instance.open_panel(open_crafting, station_filter)


func _tr(key: String, fallback: String) -> String:
	if Loc != null:
		var res: String = Loc.t(key, [])
		if not res.begins_with("!"):
			return res
	return fallback
