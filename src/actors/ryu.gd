class_name Ryu
extends CharacterBody2D
# S4: Ryu (CharacterBody2D, layer fisika 2, mask 1). AnimatedSprite2D (AssetLib.character_frames(&"char.ryu")),
# CollisionShape2D di kaki, bayangan fx.shadow_blob, InteractionSensor (Area2D mask layer 4).
# Gerak: kecepatan balance.player.walk_speed; arah hadap 4; animasi idle_/walk_ per arah.
# API: set_move_input(v); follow_path(cells, grid); cancel_path(); face(dir).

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
	# AnimatedSprite2D
	_sprite = AnimatedSprite2D.new()
	_sprite.frames = AssetLib.character_frames(&"char.ryu")
	_sprite.play("idle_down")
	# Pixel art: centered = false (dokumentasi Godot: sprite centered bisa
	# terdistorsi karena posisi antar-piksel). Kaki karakter berada di baris
	# bawah frame 16x32, jadi frame digeser ke atas agar kaki sejajar dengan
	# CollisionShape2D di y = +6 (origin di kaki ala Stardew).
	_sprite.centered = false
	_sprite.offset = Vector2(0.0, -26.0)
	add_child(_sprite)
	# CollisionShape2D di kaki
	var shape: CapsuleShape2D = CapsuleShape2D.new()
	shape.radius = 5.0
	shape.height = 6.0
	var col: CollisionShape2D = CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(0.0, 6.0)
	add_child(col)
	# bayangan
	_shadow = Sprite2D.new()
	_shadow.texture = AssetLib.texture(&"fx.shadow_blob")
	_shadow.position = Vector2(0.0, 8.0)
	_shadow.modulate = Color(0.0, 0.0, 0.0, 0.4)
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


func _physics_process(delta: float) -> void:
	if _is_moving and _current_path.size() > 0:
		_follow_path_step(delta)
	elif _move_input.length() > 0.0:
		_move_manual(delta)
	position = position.snapped(Vector2(1.0, 1.0))


func set_move_input(v: Vector2) -> void:
	_move_input = v
	if v.length() > 0.0:
		cancel_path()
		_face_direction(v)


func _move_manual(delta: float) -> void:
	var dir: Vector2 = _move_input.normalized()
	position += dir * walk_speed * delta
	_face_direction(dir)


func _face_direction(v: Vector2) -> void:
	var abs_x: float = absf(v.x)
	var abs_y: float = absf(v.y)
	if abs_x > abs_y:
		_facing = "right" if v.x > 0.0 else "left"
	else:
		_facing = "down" if v.y > 0.0 else "up"
	var anim: String = "idle_" + str(_facing)
	if _is_moving:
		var walk_anim: String = "walk_" + str(_facing)
		if _has_anim(walk_anim):
			anim = walk_anim
	if _has_anim(anim):
		_sprite.play(anim)


func _has_anim(anim_name: String) -> bool:
	# AnimatedSprite2D tidak punya has_animation(); cek lewat SpriteFrames.
	if _sprite == null or _sprite.sprite_frames == null:
		return false
	return _sprite.sprite_frames.has_animation(StringName(anim_name))


func face(dir: StringName) -> void:
	_facing = dir
	var anim: String = "idle_" + str(dir)
	if _has_anim(anim):
		_sprite.play(anim)


func follow_path(cells: Array[Vector2i], room_grid: RoomGrid) -> void:
	_current_path = cells
	_path_index = 0
	_is_moving = true
	grid = room_grid


func cancel_path() -> void:
	_current_path = []
	_path_index = 0
	_is_moving = false


func _follow_path_step(delta: float) -> void:
	if _path_index >= _current_path.size():
		cancel_path()
		face(_facing)
		moved_to_cell.emit(grid.world_to_cell(position) if grid != null else Vector2i.ZERO)
		return
	var target: Vector2 = grid.cell_to_world(_current_path[_path_index])
	var to_target: Vector2 = target - position
	if to_target.length() <= 2.0:
		_path_index += 1
		if _path_index >= _current_path.size():
			cancel_path()
			face(_facing)
			moved_to_cell.emit(grid.world_to_cell(position))
		return
	var dir: Vector2 = to_target.normalized()
	position += dir * walk_speed * delta
	_face_direction(dir)
	moved_to_cell.emit(grid.world_to_cell(position))


func current_interactable() -> Interactable:
	var best: Interactable = null
	var best_dist: float = 1.0e9
	for body: Node2D in _interact_sensor.get_overlapping_bodies():
		if body is Interactable:
			var candidate: Interactable = body as Interactable
			var d: float = position.distance_to(candidate.position)
			if d < best_dist and d < interact_radius:
				best_dist = d
				best = candidate
	return best


signal moved_to_cell(cell: Vector2i)
