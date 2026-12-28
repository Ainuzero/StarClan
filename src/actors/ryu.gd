class_name Ryu
extends CharacterBody2D
## Lightweight pixel-art player actor controlled by keyboard or the touch pad.

const SUIT_COLOR: Color = Color("#D9E1E9")
const TRIM_COLOR: Color = Color("#B64E4B")

var _move_input: Vector2 = Vector2.ZERO
var _move_speed: float = 56.0


func _ready() -> void:
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(9.0, 8.0)
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.position = Vector2(0.0, -4.0)
	collider.shape = shape
	add_child(collider)
	queue_redraw()


func set_move_input(direction: Vector2) -> void:
	_move_input = direction.limit_length(1.0)


func set_move_speed(speed: float) -> void:
	_move_speed = maxf(0.0, speed)


func _physics_process(_delta: float) -> void:
	var keyboard: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction: Vector2 = keyboard if not keyboard.is_zero_approx() else _move_input
	velocity = direction * _move_speed
	move_and_slide()


func _draw() -> void:
	draw_rect(Rect2(Vector2(-5.0, -3.0), Vector2(10.0, 3.0)), Color("#152336"))
	draw_rect(Rect2(Vector2(-4.0, -19.0), Vector2(8.0, 6.0)), Color("#182337"))
	draw_rect(Rect2(Vector2(-4.0, -13.0), Vector2(8.0, 9.0)), SUIT_COLOR)
	draw_rect(Rect2(Vector2(-4.0, -10.0), Vector2(8.0, 3.0)), TRIM_COLOR)
	draw_rect(Rect2(Vector2(-5.0, -4.0), Vector2(4.0, 3.0)), Color("#41536B"))
	draw_rect(Rect2(Vector2(1.0, -4.0), Vector2(4.0, 3.0)), Color("#41536B"))
	draw_rect(Rect2(Vector2(-2.0, -16.0), Vector2(4.0, 2.0)), Color("#68B8C4"))
