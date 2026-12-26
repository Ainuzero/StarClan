extends Control
# game_root.tscn (Fase 03): host ShipWorld + Ryu + TouchControls + overlays.
# Memuat ruangan dari data JSON melalui ShipWorld.enter_room.

@onready var _ship_world: Node = $ShipWorld
@onready var _ryu: Ryu = $ShipWorld/Ryu
@onready var _touch: TouchControls = $TouchControls
@onready var _fade: FadeLayer = $FadeLayer
@onready var _pause: PauseOverlay = $PauseOverlay


func _ready() -> void:
	var sw: ShipWorld = _ship_world as ShipWorld
	sw.set_ryu(_ryu)
	sw.set_fade_layer(_fade)
	_ryu.current_room = null
	_ryu.grid = null
	# mulai di kokpit
	sw.enter_room(&"kokpit", &"default")
	# handle Android Back
	if OS.has_feature("Android"):
		Application.quit_on_go_back = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_pause.show()
		get_tree().paused = true
