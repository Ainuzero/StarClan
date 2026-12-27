class_name DoorNode
extends Node2D
# S4: Pintu geser. Menampilkan tile door_closed / door_open dari tileset kapal.
# Membuka saat Ryu <= 24 px (atau kru lewat), memutar sfx "door" (diam bila id
# belum ada di katalog audio), lalu memanggil ShipWorld.enter_room(target).
# "locked_flag" disiapkan di data: bila terisi & flag itu aktif, pintu tidak dibuka.

const OPEN_DISTANCE: float = 24.0

var door_id: StringName = ""
var target_room: StringName = ""
var target_spawn: StringName = ""
var locked_flag: StringName = ""
var width: int = 2
var cell: Vector2i = Vector2i(0, 0)
var ship_world: ShipWorld = null
var _tiles: Array[Sprite2D] = []
var _is_open: bool = false
var _triggered: bool = false
var _tileset_id: StringName = &"tileset.ship"


func _ready() -> void:
	add_to_group("door")
	_build_tiles()


func _build_tiles() -> void:
	var tex: Texture2D = AssetLib.texture(_tileset_id)
	for i: int in range(width):
		var sprite: Sprite2D = Sprite2D.new()
		sprite.name = "DoorTile%d" % i
		sprite.texture = tex
		sprite.centered = false
		sprite.region_enabled = true
		sprite.region_rect = Rect2(16.0, 16.0, 16.0, 16.0)  # door_closed
		sprite.position = Vector2(float(i) * 16.0, 0.0)
		add_child(sprite)
		_tiles.append(sprite)
	position = cell_to_world()


func cell_to_world() -> Vector2:
	return Vector2(float(cell.x) * 16.0, float(cell.y) * 16.0)


func set_open(open_: bool) -> void:
	if _is_open == open_:
		return
	_is_open = open_
	var region: Rect2 = Rect2(32.0, 16.0, 16.0, 16.0) if open_ else Rect2(16.0, 16.0, 16.0, 16.0)
	for sprite: Sprite2D in _tiles:
		sprite.region_rect = region


func is_open() -> bool:
	return _is_open


func _process(_delta: float) -> void:
	if _triggered or ryu_distance() < 0.0:
		return
	var d: float = ryu_distance()
	if d < 0.0:
		return
	if d <= OPEN_DISTANCE:
		_try_open()


func ryu_distance() -> float:
	if ship_world == null or ship_world.ryu == null:
		return -1.0
	return ship_world.ryu.position.distance_to(position)


func _try_open() -> void:
	if is_locked():
		return
	set_open(true)
	if AudioManager != null:
		AudioManager.play_sfx(&"sfx.door")
	_triggered = true
	if ship_world != null:
		ship_world.enter_room(target_room, target_spawn)


func is_locked() -> bool:
	if locked_flag == StringName(""):
		return false
	if GameState == null:
		return false
	var flags: RefCounted = GameState.get_system(&"flags")
	if flags == null or not flags.has_method("has_flag"):
		return false
	return bool(flags.call("has_flag", locked_flag))
