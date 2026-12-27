class_name DoorNode
extends Node2D
# Pintu geser: SETIAP pintu adalah bukaan di dinding kapal. Tidak ada teleport -
# pemain berjalan melewati bukaan ini.
# Node ini hanya penanda visual (tile door_closed/door_open) + sfx saat dilewati.

const OPEN_DISTANCE: float = 40.0

var door_id: StringName = ""
var locked_flag: StringName = ""
var width: int = 1
var cell: Vector2i = Vector2i(0, 0)
var ship_world: ShipWorld = null
var _tiles: Array[Sprite2D] = []
var _is_open: bool = false
var _last_pos: Vector2 = Vector2.ZERO
var _cooldown: float = 0.0


func _ready() -> void:
	add_to_group("door")
	_build_tiles()


func _build_tiles() -> void:
	var tex: Texture2D = AssetLib.texture(&"tileset.ship")
	for i: int in range(width):
		var sprite: Sprite2D = Sprite2D.new()
		sprite.name = "DoorTile%d" % i
		sprite.texture = tex
		sprite.centered = false
		sprite.region_enabled = true
		sprite.region_rect = Rect2(96.0, 32.0, 32.0, 32.0)  # door_closed
		sprite.position = Vector2(float(i) * 32.0, 0.0)
		add_child(sprite)
		_tiles.append(sprite)


func set_open(open_: bool) -> void:
	if _is_open == open_:
		return
	_is_open = open_
	var region: Rect2 = Rect2(128.0, 32.0, 32.0, 32.0) if open_ else Rect2(96.0, 32.0, 32.0, 32.0)
	for sprite: Sprite2D in _tiles:
		sprite.region_rect = region


func is_open() -> bool:
	return _is_open


func _process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown -= delta
		return
	if ship_world == null or ship_world.ryu == null:
		return
	var pos: Vector2 = ship_world.ryu.position
	if pos.distance_to(position) < OPEN_DISTANCE and pos.distance_to(_last_pos) > 1.0:
		_last_pos = pos
		_cooldown = 0.6
		if not is_locked():
			set_open(true)
			if AudioManager != null:
				AudioManager.play_sfx(&"sfx.door")


func is_locked() -> bool:
	if locked_flag == StringName(""):
		return false
	if GameState == null:
		return false
	var flags: RefCounted = GameState.get_system(&"flags")
	if flags == null or not flags.has_method("has_flag"):
		return false
	return bool(flags.call("has_flag", locked_flag))
