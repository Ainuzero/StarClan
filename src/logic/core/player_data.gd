class_name PlayerData
extends RefCounted
# S8: data pemain yang disimpan (kunci save "player").

const DEFAULT_CREDITS: int = 500

var room_id: StringName = &"kokpit"
var cell: Vector2i = Vector2i.ZERO
var facing: StringName = &"down"
var credits: int = DEFAULT_CREDITS


func setup(start_credits: int = DEFAULT_CREDITS) -> void:
	credits = start_credits


func set_position(p_room: StringName, p_cell: Vector2i, p_facing: StringName) -> void:
	room_id = p_room
	cell = p_cell
	if p_facing != &"":
		facing = p_facing


func to_dict() -> Dictionary:
	return {
		"room_id": str(room_id),
		"cell": [cell.x, cell.y],
		"facing": str(facing),
		"credits": credits,
	}


func from_dict(d: Dictionary) -> void:
	room_id = StringName(str(d.get("room_id", "kokpit")))
	cell = RoomLayout.cell_of(d.get("cell", [0, 0]))
	var f: String = str(d.get("facing", "down"))
	facing = StringName(f) if f != "" else &"down"
	credits = int(d.get("credits", DEFAULT_CREDITS))
