class_name Ryu
extends CharacterBody2D
# S4: Ryu (CharacterBody2D, layer fisika 2, mask 1). AnimatedSprite2D (AssetLib.character_frames(&"char.ryu")),
# CollisionShape2D 10x6 di kaki, bayangan fx.shadow_blob, InteractionSensor.
# Gerak: kecepatan balance.player.walk_speed (56 px/dtk); arah hadap 4; animasi idle_/walk_ per arah.
# API: set_move_input(v: Vector2); follow_path(cells: Array[Vector2i], grid: RoomGrid); cancel_path(); face(dir: StringName).
# signal moved_to_cell(cell: Vector2i); func current_interactable() -> Interactable.

@export var walk_speed: float = 56.0
@export var interact_radius: float = 14.0

var _sprite: AnimatedSprite2D = null
var _shadow: Sprite2D = null
var _interact_sensor: Area2D = null
var _current_path: Array[Vector2i] = []
var _path_index: int = 0
var _move_input: Vector2 = Vector2.ZERO
var _facing: StringName = "down"
var current_room: RoomBase = null
var grid: RoomGrid = null
var _is_moving: bool = false


func _ready() -> void:
	set_physics_process(false)
	# AnimatedSprite2D
	_sprite = AnimatedSprite2D.new()
	_sprite.frames = AssetLib.character_frames(&"char.ryu")
	_sprite.play("idle_down")
	add_child(_sprite)
	# CollisionShape2D 10x6 di kaki
	var shape: CapsuleShape2D = CapsuleShape2D.new()
	shape.radius = 5.0
	shape.height = 6.0
	var col: CollisionShape2D = CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(0.0, 6.0)
	add_child(col)
	# bayangan shadow_blob
	_shadow = Sprite2D.new()
	_shadow.texture = AssetLib.texture(&"fx.shadow_blob")
	_shadow.position = Vector2(0.0, 8.0)
	_shadow.modulate = Color(0.0, 0.0, 0.0, 0.4)
	add_child(_shadow)
	# InteractionSensor (Area2D mask layer 4)
	_interact_sensor = Area2D.new()
	_interact_sensor.collision_layer = 0
	_interact_sensor.collision_mask = 4
	var shape2: CircleShape2D = CircleShape2D.new()
	shape2.radius = interact_radius
	var col2: CollisionShape2D = CollisionShape2D.new()
	col2.shape = shape2
	_interact_sensor.add_child(col2)
	add_child(_interact_sensor)
	# kamera anak Ryu
	var cam: Camera2D = Camera2D.new()
	cam.zoom = Vector2.ONE
	add_child(cam)
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	if _is_moving and _current_path.size() > 0:
		_follow_path_step(delta)
	elif _move_input.length() > 0.0:
		_move_manual(delta)
	position = position.snapped(Vector2(1.0, 1.0))  # bulatkan ke piksel


func set_move_input(v: Vector2) -> void:
	_move_input = v
	_cancel_path()
	if v.length() > 0.0:
		_face_direction(v)


func _move_manual(delta: float) -> void:
	var dir: Vector2 = _move_input.normalized()
	var vel: Vector2 = dir * walk_speed * delta
	position += vel
	_face_direction(vel)


func _face_direction(v: Vector2) -> void:
	var abs_x: float = abs(v.x)
	var abs_y: float = abs(v.y)
	if abs_x > abs_y:
		_facing = "right" if v.x > 0 else "left"
	else:
		_facing = "down" if v.y > 0 else "up"
	var anim: String = "walk_" + str(_facing) if _is_moving else "idle_" + str(_facing)
	if _sprite.has_animation(anim):
		_sprite.play(anim)
	elif _sprite.has_animation("idle_down"):
		_sprite.play("idle_down")


func face(dir: StringName) -> void:
	_facing = dir
	var anim: String = "idle_" + str(dir)
	if _sprite.has_animation(anim):
		_sprite.play(anim)


func follow_path(cells: Array[Vector2i], grid: RoomGrid) -> void:
	_current_path = cells
	_path_index = 0
	_is_moving = true
	set_physics_process(true)


func cancel_path() -> void:
	_current_path = []
	_path_index = 0
	_is_moving = false


func _follow_path_step(delta: float) -> void:
	if _path_index >= _current_path.size():
		_is_moving = false
		_current_path = []
		face(_facing)
		return
	var target: Vector2 = grid.cell_to_world(_current_path[_path_index])
	var to_target: Vector2 = target - position
	if to_target.length() <= 2.0:
		_path_index += 1
		if _path_index >= _current_path.size():
			_is_moving = false
			_current_path = []
			face(_facing)
			var cell: Vector2i = grid.world_to_cell(position)
			emit_signal("moved_to_cell", cell)
		return
	var dir: Vector2 = to_target.normalized()
	var vel: Vector2 = dir * walk_speed * delta
	position += vel
	_face_direction(vel)
	var cell: Vector2i = grid.world_to_cell(position)
	emit_signal("moved_to_cell", cell)


func current_interactable() -> Interactable:
	var bodies: Array[Node2D] = _interact_sensor.get_overlapping_bodies()
	var best: Interactable = null
	var best_dist: float = 1e9
	for b: Node2D in bodies:
		if b is Interactable:
			var d: float = position.distance_to(b.position)
			if d < best_dist and d < interact_radius:
				best_dist = d
				best = b as Interactable
	return best

signal moved_to_cell(cell: Vector2i)
