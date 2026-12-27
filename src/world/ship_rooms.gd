class_name ShipRooms
extends Node2D
# Menempatkan potongan gambar referensi (tools/slice_user_assets.py) di atas peta.
# Posisi dalam piksel dunia; 1 tile = 32 px.

const DIR: String = "res://assets/art/ships/apollo/"


func _ready() -> void:
	z_index = -2
	var cockpit: Vector2i = layout.region_origin(&"kokpit")
	var engine: Vector2i = layout.region_origin(&"ruang_mesin")
	# moncong kaca di depan kokpit, antena, dan tiga pendorong di buritan
	var front: Vector2 = Vector2(cockpit * 32) + Vector2(11.0 * 32.0, -40.0)
	_place("nose", front)
	_place("dish", front + Vector2(8.0, -30.0))
	for i: int in 3:
		_place("thruster", Vector2(engine * 32) + Vector2(-118.0, -14.0 + 52.0 * i))


var layout: ShipLayout = null


func _place(art_name: String, at: Vector2) -> void:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = load(DIR + art_name + ".png")
	sprite.centered = false
	sprite.position = at
	add_child(sprite)
