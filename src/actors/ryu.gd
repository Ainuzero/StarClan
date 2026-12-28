class_name Ryu
extends CharacterBody2D
## Playable Ryu actor using the curated spritesheet (with graceful fallback).

const SHEET_PATH: String = "res://assets/art/characters/ryu/ryu_sheet.png"
const SHADOW_PATH: String = "res://assets/art/fx/shadow_blob.png"
const FRAME_SIZE: Vector2i = Vector2i(64, 64)
const COLS: int = 12
const ROWS: int = 4
const WALK_FPS: float = 8.0

# Row order matching standard 4-direction character sheet (768x256 -> 12x4 @ 64x64)
const ROW_DOWN: int = 0
const ROW_LEFT: int = 1
const ROW_RIGHT: int = 2
const ROW_UP: int = 3

var _move_input: Vector2 = Vector2.ZERO
var _move_speed: float = 56.0
var _facing_row: int = ROW_DOWN
var _anim_time: float = 0.0
var _sprite: Sprite2D = null
var _shadow: Sprite2D = null
var _has_sheet: bool = false


func _ready() -> void:
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(9.0, 8.0)
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.position = Vector2(0.0, -4.0)
	collider.shape = shape
	add_child(collider)
	_build_visuals()
	queue_redraw()


func _build_visuals() -> void:
	if ResourceLoader.exists(SHADOW_PATH):
		var shadow_tex: Texture2D = load(SHADOW_PATH) as Texture2D
		if shadow_tex != null:
			_shadow = Sprite2D.new()
			_shadow.texture = shadow_tex
			_shadow.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_shadow.modulate = Color(1.0, 1.0, 1.0, 0.45)
			_shadow.scale = Vector2(0.6, 0.35)
			_shadow.position = Vector2(0.0, 1.0)
			_shadow.z_index = -1
			add_child(_shadow)

	if ResourceLoader.exists(SHEET_PATH):
		var sheet_tex: Texture2D = load(SHEET_PATH) as Texture2D
		if sheet_tex != null:
			_sprite = Sprite2D.new()
			_sprite.texture = sheet_tex
			_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_sprite.region_enabled = true
			_sprite.centered = true
			_sprite.scale = Vector2(0.55, 0.55)
			_sprite.position = Vector2(0.0, -14.0)
			_has_sheet = true
			add_child(_sprite)
			_apply_frame(0)


func set_move_input(direction: Vector2) -> void:
	_move_input = direction.limit_length(1.0)


func set_move_speed(speed: float) -> void:
	_move_speed = maxf(0.0, speed)


func _physics_process(delta: float) -> void:
	var keyboard: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction: Vector2 = keyboard if not keyboard.is_zero_approx() else _move_input
	velocity = direction * _move_speed
	move_and_slide()
	_update_animation(direction, delta)


func _update_animation(direction: Vector2, delta: float) -> void:
	if not _has_sheet or _sprite == null:
		return
	if direction.is_zero_approx():
		_anim_time = 0.0
		_apply_frame(0)
		return
	if absf(direction.x) > absf(direction.y):
		_facing_row = ROW_RIGHT if direction.x > 0.0 else ROW_LEFT
	else:
		_facing_row = ROW_DOWN if direction.y > 0.0 else ROW_UP
	_anim_time += delta * WALK_FPS
	var frame_col: int = 1 + (int(floor(_anim_time)) % (COLS - 1))
	_apply_frame(frame_col)


func _apply_frame(col: int) -> void:
	if _sprite == null:
		return
	var safe_col: int = clampi(col, 0, COLS - 1)
	var safe_row: int = clampi(_facing_row, 0, ROWS - 1)
	_sprite.region_rect = Rect2(
		Vector2(float(safe_col * FRAME_SIZE.x), float(safe_row * FRAME_SIZE.y)),
		Vector2(float(FRAME_SIZE.x), float(FRAME_SIZE.y))
	)


func _draw() -> void:
	if _has_sheet:
		return
	# Fallback jika tekstur spritesheet tidak tersedia pada runtime minimal.
	draw_rect(Rect2(Vector2(-5.0, -3.0), Vector2(10.0, 3.0)), Color("#152336"))
	draw_rect(Rect2(Vector2(-4.0, -19.0), Vector2(8.0, 6.0)), Color("#182337"))
	draw_rect(Rect2(Vector2(-4.0, -13.0), Vector2(8.0, 9.0)), Color("#D9E1E9"))
	draw_rect(Rect2(Vector2(-4.0, -10.0), Vector2(8.0, 3.0)), Color("#B64E4B"))
	draw_rect(Rect2(Vector2(-5.0, -4.0), Vector2(4.0, 3.0)), Color("#41536B"))
	draw_rect(Rect2(Vector2(1.0, -4.0), Vector2(4.0, 3.0)), Color("#41536B"))
	draw_rect(Rect2(Vector2(-2.0, -16.0), Vector2(4.0, 2.0)), Color("#68B8C4"))
