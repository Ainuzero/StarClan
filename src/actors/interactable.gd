class_name Interactable
extends Area2D
# S5: Interactable (Area2D, layer 4, group "interactable").
# export id, radius sensor. Ryu memilih interactable terdekat di depannya.
# Tombol Aksi: tampil aktif + label Loc(prompt_key) bila ada target; tekan -> EventBus.interaction_requested(action_id, id).
# Tap langsung pada objek: berjalan ke sel terdekat lalu otomatis berinteraksi.

@export var id: StringName = ""
@export var prompt_key: String = ""
@export var examine_key: String = ""
@export var action: StringName = ""
@export var radius: float = 14.0
@export var room: StringName = ""
var ship_world: ShipWorld = null
var _sprite: Sprite2D = null
var _sensor: Area2D = null


func _ready() -> void:
	add_to_group("interactable")
	monitoring = true
	monitor_layers = 4
	collision_layer = 4
	collision_mask = 2  # Ryu layer 2
	_sensor = Area2D.new()
	_sensor.collision_layer = 4
	_sensor.collision_mask = 2
	var shape: CircleShape2D = CircleShape2D.new()
	shape.radius = radius
	var col: CollisionShape2D = CollisionShape2D.new()
	col.shape = shape
	_sensor.add_child(col)
	add_child(_sensor)


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Ryu":
		# Ryu ada di dekat, tombol Aksi bisa muncul
		pass


func current_interactable() -> Interactable:
	return self
