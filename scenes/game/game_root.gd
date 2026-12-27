extends Control
# game_root.tscn: SATU area permainan = seluruh interior kapal.
# ShipWorld membangun ship_world.json (lantai + dinding + prop + pintu + lampu) sekali.
# Pemain berjalan bebas; tidak ada perpindahan scene.

@onready var _ship_world: ShipWorld = $ShipWorld as ShipWorld
@onready var _ryu: Ryu = $ShipWorld/Ryu as Ryu
@onready var _touch: TouchControls = $TouchControls as TouchControls
@onready var _fade: FadeLayer = $FadeLayer as FadeLayer
@onready var _pause: PauseOverlay = $PauseOverlay as PauseOverlay
@onready var _map: ShipMapPanel = $ShipMapPanel as ShipMapPanel


func _ready() -> void:
	_ship_world.set_ryu(_ryu)
	_ship_world.set_fade_layer(_fade)
	_ship_world.set_map_panel(_map)
	# mulai di kokpit
	_ship_world.place_player(&"kokpit", &"default")
	# tombol Back Android -> PauseOverlay (bukan keluar game)
	ProjectSettings.set_setting("application/config/quit_on_go_back", false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_pause.open_overlay()
