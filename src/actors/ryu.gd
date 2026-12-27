class_name Ryu
extends CharacterBody2D
# Ryu: CharacterBody2D, collision_layer 2 (karakter), mask 1 (dunia solid).
# - AnimatedSprite2D (AssetLib.character_frames(&"char.ryu"))
# - CollisionShape2D di kaki (origin di kaki ala Stardew)
# - bayangan fx.shadow_blob
# - InteractionSensor (Area2D, mask layer 4)
# Gerak: velocity + move_and_slide() -> tidak menembus dinding/furnitur.
# Arah hadap 4; animasi idle_/walk_ per arah.

@export var walk_speed: float = 72.0
@export var interact_radius: float = 16.0

const BODY_W: float = 10.0
const BODY_H: float = 6.0
const ACCEL: float = 900.0
const FRICTION: float = 1100.0
const SENSOR_OFFSET: float = 12.0

var _sprite: AnimatedSprite2D = null
var _shadow: Sprite2D = null
var _interact_sensor: Area2D = null
var _current_path: Array[Vector2i] = []
var _path_index: int = 0
var _move_input: Vector2 = Vector2.ZERO
var _facing: StringName = "down"
var current_room: Node = null
var grid: RoomGrid = null
var _is_moving: bool = false


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	safe_margin = 0.5
	# AnimatedSprite2D
	_sprite = AnimatedSprite2D.new()
	_sprite.frames = AssetLib.character_frames(&"char.ryu")
	_sprite.centered = false
	# frame 16x32: kaki di baris bawah, lebar 16 -> geser sprite agar kaki di origin
	_sprite.offset = Vector2(-32.0, -62.0)
	_sprite.play("idle_down")
	add_child(_sprite)
	# CollisionShape2D di kaki
	var shape: CapsuleShape2D = CapsuleShape2D.new()
	shape.radius = BODY_W * 0.5
	shape.height = BODY_H
	var col: CollisionShape2D = CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(0.0, BODY_H * 0.5)
	add_child(col)
	# bayangan
	_shadow = Sprite2D.new()
	_shadow.texture = AssetLib.texture(&"fx.shadow_blob")
	_shadow.centered = true
	_shadow.position = Vector2(0.0, -1.0)
	_shadow.modulate = Color(0.0, 0.0, 0.0, 0.35)
	_shadow.show_behind_parent = true
	add_child(_shadow)
	# InteractionSensor
	_interact_sensor = Area2D.new()
	_interact_sensor.collision_layer = 0
	_interact_sensor.collision_mask = 4
	var shape2: CircleShape2D = CircleShape2D.new()
	shape2.radius = interact_radius
	var col2: CollisionShape2D = CollisionShape2D.new()
	col2.shape = shape2
	_interact_sensor.add_child(col2)
	add_child(_interact_sensor)
	_update_sensor()


func _physics_process(delta: float) -> void:
	if _is_moving and _current_path.size() > 0:
		_follow_path_step(delta)
	else:
		var dir: Vector2 = _move_input
		if dir.length() > 0.0:
			dir = dir.normalized()
			velocity = velocity.move_toward(dir * walk_speed, ACCEL * delta)
			_face_direction(dir)
		else:
			velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)
			_play_anim("idle_" + str(_facing))
	move_and_slide()
	position = position.snapped(Vector2(1.0, 1.0))


func set_move_input(v: Vector2) -> void:
	if v.length() > 0.0:
		cancel_path()
	_move_input = v


func _face_direction(v: Vector2) -> void:
	var abs_x: float = absf(v.x)
	var abs_y: float = absf(v.y)
	if abs_x > abs_y:
		_facing = "right" if v.x > 0.0 else "left"
	else:
		_facing = "down" if v.y > 0.0 else "up"
	_update_sensor()
	_play_anim(("walk_" if velocity.length() > 5.0 else "idle_") + str(_facing))


func _facing_vector() -> Vector2:
	match _facing:
		"up":
			return Vector2.UP
		"down":
			return Vector2.DOWN
		"left":
			return Vector2.LEFT
		_:
			return Vector2.RIGHT


func _update_sensor() -> void:
	# sensor interaksi bergeser ke arah hadap
	if _interact_sensor == null:
		return
	_interact_sensor.position = _facing_vector() * SENSOR_OFFSET


func _play_anim(anim: String) -> void:
	if _sprite == null or _sprite.sprite_frames == null:
		return
	if _sprite.sprite_frames.has_animation(StringName(anim)):
		if _sprite.animation != StringName(anim):
			_sprite.play(anim)


func face(dir: StringName) -> void:
	_facing = dir
	_play_anim("idle_" + str(dir))


func follow_path(cells: Array[Vector2i], room_grid: RoomGrid) -> void:
	_current_path = cells
	_path_index = 0
	_is_moving = true
	grid = room_grid


func cancel_path() -> void:
	_current_path = []
	_path_index = 0
	_is_moving = false
	_move_input = Vector2.ZERO


func _follow_path_step(delta: float) -> void:
	if _path_index >= _current_path.size() or grid == null:
		cancel_path()
		return
	var target: Vector2 = grid.cell_to_world(_current_path[_path_index])
	var to_target: Vector2 = target - position
	if to_target.length() <= 3.0:
		_path_index += 1
		if _path_index >= _current_path.size():
			cancel_path()
			moved_to_cell.emit(grid.world_to_cell(position))
		return
	var dir: Vector2 = to_target.normalized()
	velocity = velocity.move_toward(dir * walk_speed, ACCEL * delta)
	_face_direction(dir)
	moved_to_cell.emit(grid.world_to_cell(position))


func current_interactable() -> Interactable:
	# Interactable adalah Area2D ->Area2D terdeteksi lewat get_overlapping_areas(),
	# bukan get_overlapping_bodies() (hanya mengembalikan PhysicsBody2D).
	var best: Interactable = null
	var best_dist: float = 1.0e9
	if _interact_sensor == null:
		return null
	for area: Area2D in _interact_sensor.get_overlapping_areas():
		if area is Interactable:
			var candidate: Interactable = area as Interactable
			var d: float = _interact_sensor.global_position.distance_to(candidate.global_position)
			if d < best_dist and d < interact_radius * 2.0:
				best_dist = d
				best = candidate
	return best


signal moved_to_cell(cell: Vector2i)
