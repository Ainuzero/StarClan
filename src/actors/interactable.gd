class_name Interactable
extends Area2D
# S5: Interactable (Area2D, layer 4, group "interactable").
# id, prompt_key, examine_key, action diisi dari data/interactables.json.
# Ryu memilih interactable terdekat di depannya.

@export var id: StringName = ""
@export var prompt_key: String = ""
@export var examine_key: String = ""
@export var action: StringName = ""
@export var radius: float = 14.0
@export var room: StringName = ""


func _ready() -> void:
	add_to_group("interactable")
	monitoring = true
	monitorable = true
	collision_layer = 4
	collision_mask = 2  # Ryu layer 2
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = radius
	var col: CollisionShape2D = CollisionShape2D.new()
	col.shape = shape
	add_child(col)
