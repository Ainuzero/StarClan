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
var _sprite: AnimatedSprite2D = null


func _ready() -> void:
	monitoring = true
	monitor_layers = 4  # layer interactable
	collision_layer = 0
	collision_mask = 2  # layer fisika 2 (Ryu)
	# animasi sprite door
	_sprite = AnimatedSprite2D.new()
	_sprite.frames = AssetLib.character_frames(&"char.ryu")  # placeholder, diganti door sprite nanti
	add_child(_sprite)
	set_deferred("position", cell_to_world())


func cell_to_world() -> Vector2:
	return Vector2(float(cell.x) * 16.0 + 8.0, float(cell.y) * 16.0 + 8.0)


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Ryu" and ship_world != null:
		var dist: float = body.position.distance_to(position)
		if dist < 24.0:
			_sprite.play("door_open")
			ship_world.enter_room(target_room, target_spawn)
