class_name DoorNode
extends Area2D
# S8: pintu di sel pintu. Terbuka saat Ryu < 24 px, memanggil ShipWorld saat Ryu melewati.

signal door_entered(door_id: StringName, target_room: StringName, target_spawn: StringName)

const OPEN_DIST: float = 24.0
const ENTER_DIST: float = 8.0
const RESET_DIST: float = 40.0
const TILESET_ID: StringName = &"tileset.ship"

var door_id: StringName = &""
var target_room: StringName = &""
var target_spawn: StringName = &""
var _sprite: Sprite2D = null
var _atlas: AtlasTexture = null
var _closed_region: Rect2 = Rect2()
var _open_region: Rect2 = Rect2()
var _is_open: bool = false
var _armed: bool = true


func setup(p_door: StringName, target: StringName, spawn: StringName, center: Vector2, width: int, horizontal: bool) -> void:
	door_id = p_door
	target_room = target
	target_spawn = spawn
	position = center.round()
	collision_layer = 8
	collision_mask = 0
	monitoring = true
	monitorable = false
	add_to_group(&"door")
	_closed_region = _region_of(&"door_closed")
	_open_region = _region_of(&"door_open")
	_atlas = AtlasTexture.new()
	_atlas.atlas = AssetLib.texture(TILESET_ID)
	_atlas.region = _closed_region
	_sprite = Sprite2D.new()
	_sprite.texture = _atlas
	_sprite.scale = Vector2(float(width), 1.0) if horizontal else Vector2(1.0, float(width))
	_sprite.rotation = 0.0 if horizontal else PI * 0.5
	add_child(_sprite)
	var shape: CollisionShape2D = CollisionShape2D.new()
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = Vector2(16.0 * float(width), 16.0) if horizontal else Vector2(16.0, 16.0 * float(width))
	shape.shape = rect
	add_child(shape)


func _region_of(tile_name: StringName) -> Rect2:
	var c: Vector2i = TileSetFactory.coords(TILESET_ID, tile_name)
	if c.x < 0:
		return Rect2(0, 0, 16, 16)
	return Rect2(c.x * 16, c.y * 16, 16, 16)


func _process(_delta: float) -> void:
	var player: Node = get_tree().get_first_node_in_group(&"ryu")
	if player == null:
		return
	var dist: float = global_position.distance_to((player as Node2D).global_position)
	_set_open(dist < OPEN_DIST)
	if dist >= RESET_DIST:
		_armed = true
	if _armed and dist < ENTER_DIST:
		_armed = false
		door_entered.emit(door_id, target_room, target_spawn)


func _set_open(open: bool) -> void:
	if _is_open == open:
		return
	_is_open = open
	_atlas.region = _open_region if open else _closed_region


func is_open() -> bool:
	return _is_open
