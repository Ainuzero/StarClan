class_name Interactable
extends Area2D
# S5: Area2D layar 4, grup "interactable". Baris tabel interactables:
# {"id","room","action","prompt_key","examine_key"}.

var id: StringName = &""
var action: StringName = &""
var prompt_key: String = ""
var examine_key: String = ""
var cell: Vector2i = Vector2i.ZERO


func setup(row: Dictionary, world_pos: Vector2, p_cell: Vector2i) -> void:
	id = StringName(str(row.get("id", "")))
	action = StringName(str(row.get("action", "")))
	prompt_key = str(row.get("prompt_key", ""))
	examine_key = str(row.get("examine_key", ""))
	cell = p_cell
	position = world_pos
	collision_layer = 4
	collision_mask = 0
	monitoring = false
	monitorable = true
	add_to_group(&"interactable")
	var shape: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = float(row.get("radius", 12))
	shape.shape = circle
	add_child(shape)


func prompt_text() -> String:
	if prompt_key.is_empty():
		return ""
	return Loc.t(prompt_key)


func examine_text() -> String:
	if examine_key.is_empty():
		return ""
	return Loc.t(examine_key)
