class_name DoorNode
extends Area2D
# S7: DoorNode (Area2D di sel pintu, animasi door_closed->door_open saat Ryu < 24 px).
# Memanggil ShipWorld.enter_room(target) saat Ryu melewati.

var door_id: StringName = ""
var target_room: StringName = ""
var target_spawn: StringName = ""
var width: int = 2
var cell: Vector2i = Vector2i(0, 0)
var ship_world: ShipWorld = null
var _triggered: bool = false


func _ready() -> void:
	add_to_group("door")
	monitoring = true
	monitorable = false
	collision_layer = 0
	collision_mask = 2  # layer fisika Ryu
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(16.0 * float(width), 8.0)
	var col: CollisionShape2D = CollisionShape2D.new()
	col.shape = shape
	col.position = Vector2(8.0, 4.0)
	add_child(col)
	body_entered.connect(_on_body_entered)


func cell_to_world() -> Vector2:
	return Vector2(float(cell.x) * 16.0 + 8.0, float(cell.y) * 16.0 + 8.0)


func _on_body_entered(body: Node2D) -> void:
	if _triggered or ship_world == null:
		return
	if not (body is CharacterBody2D):
		return
	var dist: float = body.position.distance_to(position)
	if dist < 24.0:
		_triggered = true
		ship_world.enter_room(target_room, target_spawn)
