class_name ShipRooms
extends Node2D
# Menempatkan potongan gambar referensi (tools/slice_user_assets.py) di atas peta.
# Posisi dalam piksel dunia; 1 tile = 32 px.

const DIR: String = "res://assets/art/ships/apollo/"


func _ready() -> void:
	z_index = -2
	var cockpit: Vector2i = layout.region_origin(&"kokpit")
	var quarters: Vector2i = layout.region_origin(&"kamar_ryu")
	# kokpit: titik (28, 305) pada potongan sumber = sudut lantai interior
	_place("kokpit", Vector2(cockpit * 32) - Vector2(11.0, 130.0))
	_place("kamar_ryu", Vector2(quarters * 32) - Vector2(0.0, 55.0))
	var engine: Vector2i = layout.region_origin(&"ruang_mesin")
	_place("thrusters", Vector2(engine * 32) + Vector2(-128.0, -50.0))


var layout: ShipLayout = null


func _place(art_name: String, at: Vector2) -> void:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.name = art_name
	sprite.texture = load(DIR + art_name + ".png")
	sprite.centered = false
	sprite.position = at
	add_child(sprite)
