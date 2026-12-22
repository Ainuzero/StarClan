class_name Ryu
extends CharacterBody2D
# S4: pemain. Layer fisika 2, mask 1. Origin di kaki. Gerak joystick atau jalur sel.

signal moved_to_cell(cell: Vector2i)

const CHAR_ID: StringName = &"char.ryu"
const SHADOW_ID: StringName = &"fx.shadow_blob"
const BODY_SIZE: Vector2 = Vector2(10.0, 6.0)
const BODY_OFFSET: Vector2 = Vector2(0.0, -3.0)
const SENSOR_RADIUS: float = 10.0
const ARRIVE_EPS: float = 2.0

var walk_speed: float = 56.0
var facing: StringName = &"down"
var _sprite: AnimatedSprite2D = null
var _sensor: Area2D = null
var _input_dir: Vector2 = Vector2.ZERO
var _path: Array[Vector2i] = []
var _path_idx: int = 0
var _grid: RoomGrid = null


func _ready() -> void:
	ensure_built()


func ensure_built() -> void:
	if _sprite != null:
		return
	add_to_group(&"ryu")
	collision_layer = 2
	collision_mask = 1
	var cfg: Variant = DataDB.balance(&"player", {})
	if cfg is Dictionary:
		walk_speed = float((cfg as Dictionary).get("walk_speed", walk_speed))
	_build_nodes()
	_play_anim(false)


func _build_nodes() -> void:
	var shadow: Sprite2D = Sprite2D.new()
	shadow.name = "Shadow"
	shadow.texture = AssetLib.texture(SHADOW_ID)
	shadow.position = Vector2(0.0, -1.0)
	add_child(shadow)
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "Sprite"
	_sprite.sprite_frames = AssetLib.character_frames(CHAR_ID)
	_sprite.position = Vector2(0.0, -16.0)
	add_child(_sprite)
	var shape: CollisionShape2D = CollisionShape2D.new()
	shape.name = "Body"
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = BODY_SIZE
	shape.shape = rect
	shape.position = BODY_OFFSET
	add_child(shape)
	_sensor = Area2D.new()
	_sensor.name = "InteractionSensor"
	_sensor.collision_layer = 0
	_sensor.collision_mask = 4
	_sensor.monitoring = true
	_sensor.monitorable = false
	var scol: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = SENSOR_RADIUS
	scol.shape = circle
	_sensor.add_child(scol)
	add_child(_sensor)
	_update_sensor()


func set_move_input(v: Vector2) -> void:
	if v.length() > 0.05:
		cancel_path()
	_input_dir = v.limit_length(1.0)


func follow_path(cells: Array[Vector2i], grid: RoomGrid) -> void:
	_path.clear()
	_path_idx = 0
	_grid = grid
	if cells.is_empty() or grid == null:
		return
	var here: Vector2i = grid.world_to_cell(global_position)
	_path = cells.duplicate()
	if _path[0] == here and _path.size() > 1:
		_path_idx = 1
	elif _path[0] == here:
		_path_idx = 1


func cancel_path() -> void:
	_path.clear()
	_path_idx = 0


func has_path() -> bool:
	return not _path.is_empty() and _path_idx < _path.size()


func face(dir: StringName) -> void:
	if dir != &"down" and dir != &"up" and dir != &"left" and dir != &"right":
		return
	facing = dir
	_update_sensor()
	_play_anim(_is_moving())


func current_interactable() -> Interactable:
	if _sensor == null:
		return null
	var best: Interactable = null
	var best_d: float = 1.0e9
	var sensor_pos: Vector2 = _sensor.global_position
	for area: Area2D in _sensor.get_overlapping_areas():
		if not (area is Interactable):
			continue
		var itg: Interactable = area as Interactable
		var d: float = sensor_pos.distance_to(itg.global_position)
		if d < best_d:
			best_d = d
			best = itg
	return best


func _physics_process(delta: float) -> void:
	if has_path():
		_follow_path_step(delta)
	else:
		velocity = _input_dir * walk_speed
		if _input_dir.length() > 0.05:
			_face_from_vector(_input_dir)
		else:
			velocity = Vector2.ZERO
		move_and_slide()
	_play_anim(_is_moving())


func _follow_path_step(delta: float) -> void:
	if _grid == null:
		cancel_path()
		return
	var target_cell: Vector2i = _path[_path_idx]
	var target: Vector2 = _grid.cell_to_world(target_cell)
	var to_target: Vector2 = target - global_position
	if to_target.length() <= maxf(ARRIVE_EPS, walk_speed * delta):
		global_position = target
		velocity = Vector2.ZERO
		_on_reached(target_cell)
		return
	var dir: Vector2 = to_target.normalized()
	velocity = dir * walk_speed
	_face_from_vector(dir)
	move_and_slide()


func _on_reached(cell: Vector2i) -> void:
	moved_to_cell.emit(cell)
	_path_idx += 1
	if _path_idx >= _path.size():
		cancel_path()


func _face_from_vector(v: Vector2) -> void:
	if absf(v.x) >= absf(v.y):
		face(&"right" if v.x > 0.0 else &"left")
	else:
		face(&"down" if v.y > 0.0 else &"up")


func _is_moving() -> bool:
	return has_path() or _input_dir.length() > 0.05


func _update_sensor() -> void:
	if _sensor == null:
		return
	var offset: Vector2 = Vector2(0.0, -6.0)
	if facing == &"up":
		offset = Vector2(0.0, -13.0)
	elif facing == &"left":
		offset = Vector2(-9.0, -5.0)
	elif facing == &"right":
		offset = Vector2(9.0, -5.0)
	_sensor.position = offset


func _play_anim(moving: bool) -> void:
	if _sprite == null:
		return
	var base: String = "walk_" if moving else "idle_"
	var aname: StringName = StringName(base + str(facing))
	if _sprite.sprite_frames != null and _sprite.sprite_frames.has_animation(aname):
		if _sprite.animation != aname or not _sprite.is_playing():
			_sprite.play(aname)
