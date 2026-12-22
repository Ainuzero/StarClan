class_name RoomBase
extends Node2D
# S1: tree ruangan: Floor | Walls | Objects (y-sort) | Lights | Overlay.

@export var room_id: StringName = &""

var layout: RoomLayout = null
var grid: RoomGrid = null
var floor_layer: TileMapLayer = null
var wall_layer: TileMapLayer = null
var objects: Node2D = null
var lights_root: Node2D = null
var overlay: Node2D = null


func _ready() -> void:
	ensure_structure()


func ensure_structure() -> void:
	if objects != null:
		return
	floor_layer = _make_tile_layer("Floor", false)
	wall_layer = _make_tile_layer("Walls", true)
	objects = _make_node("Objects", true)
	lights_root = _make_node("Lights", false)
	overlay = _make_node("Overlay", false)


func _make_tile_layer(node_name: String, ys: bool) -> TileMapLayer:
	var existing: Node = get_node_or_null(node_name)
	var layer: TileMapLayer = null
	if existing is TileMapLayer:
		layer = existing as TileMapLayer
	if layer == null:
		layer = TileMapLayer.new()
		layer.name = node_name
		add_child(layer)
	layer.y_sort_enabled = ys
	return layer


func _make_node(node_name: String, ys: bool) -> Node2D:
	var existing: Node = get_node_or_null(node_name)
	var n: Node2D = null
	if existing is Node2D:
		n = existing as Node2D
	if n == null:
		n = Node2D.new()
		n.name = node_name
		add_child(n)
	n.y_sort_enabled = ys
	return n
