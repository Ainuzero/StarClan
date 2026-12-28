class_name DoorNode
extends Node2D
# Pintu airlock geser: membuka saat Ryu mendekat, menutup lagi saat menjauh.

const OPEN_DISTANCE: float = 56.0

var door_id: StringName = ""
var locked_flag: StringName = ""
var cells: Array = []
var _amount: float = 0.0
var _is_open: bool = false
var _rect: Rect2 = Rect2()
var _vertical: bool = false
var _art: Texture2D = load("res://assets/art/ships/apollo/door.png")


func _ready() -> void:
	add_to_group("door")
	var first: Array = cells[0]
	var last: Array = cells[cells.size() - 1]
	var from: Vector2 = Vector2(int(first[0]), int(first[1])) * 32.0
	var to: Vector2 = Vector2(int(last[0]) + 1, int(last[1]) + 1) * 32.0
	_vertical = int(first[0]) == int(last[0]) and cells.size() > 1
	position = (from + to) * 0.5
	_rect = Rect2(from - position, to - from)
	z_index = -1


func set_open(open_: bool) -> void:
	_is_open = open_


func is_open() -> bool:
	return _is_open


func _process(delta: float) -> void:
	var world: ShipWorld = get_tree().get_first_node_in_group("ship_world") as ShipWorld
	if world == null or world.ryu == null:
		return
	var want: bool = world.ryu.position.distance_to(position) < OPEN_DISTANCE and not is_locked()
	if want != _is_open:
		set_open(want)
		if want:
			AudioManager.play_sfx(&"sfx.door")
	var target: float = 1.0 if _is_open else 0.0
	if _amount != target:
		_amount = move_toward(_amount, target, delta * 4.0)
		queue_redraw()


func _draw() -> void:
	# garis hazard di ambang + dua daun pintu yang bergeser
	draw_rect(_rect, Color("e2b33c"), false, 3.0)
	if not _vertical:
		# pintu airlock dari sheet: tergeser ke atas saat dibuka
		var keep: float = 1.0 - _amount * 0.85
		draw_texture_rect_region(_art, Rect2(-16.0, -24.0, 32.0, 40.0 * keep), Rect2(0.0, 40.0 * (1.0 - keep), 32.0, 40.0 * keep))
		return
	var length: float = _rect.size.y if _vertical else _rect.size.x
	var leaf: float = length * 0.5 * (1.0 - _amount * 0.85)
	for side: int in 2:
		var r: Rect2 = _rect
		if _vertical:
			r.size.y = leaf
			r.position.y += (length - leaf) * side
			r = r.grow_individual(-9.0, 0.0, -9.0, 0.0)
		else:
			r.size.x = leaf
			r.position.x += (length - leaf) * side
			r = r.grow_individual(0.0, -9.0, 0.0, -9.0)
		draw_rect(r, Color("c7d3df"))
		draw_rect(Rect2(r.get_center() - Vector2(r.size.x * 0.5, 2.0), Vector2(r.size.x, 4.0)), Color("e2b33c"))
		draw_rect(r, Color("1f2d42"), false, 2.0)


func is_locked() -> bool:
	if locked_flag == StringName(""):
		return false
	var flags: RefCounted = GameState.get_system(&"flags")
	if flags == null or not flags.has_method("has_flag"):
		return false
	return bool(flags.call("has_flag", locked_flag))
