class_name PlayerData
extends RefCounted
# S10: PlayerData {room_id, cell, facing, credits}. Key save "player".

var room_id: StringName = "kokpit"
var cell: Vector2i = Vector2i(3, 6)
var facing: StringName = "down"
var credits: int = 500


static func default() -> PlayerData:
	var p: PlayerData = PlayerData.new()
	p.room_id = &"kokpit"
	p.cell = Vector2i(3, 6)
	p.facing = &"down"
	p.credits = 500
	return p


func to_dict() -> Dictionary:
	return {
		"room_id": str(room_id),
		"cell": [cell.x, cell.y],
		"facing": str(facing),
		"credits": credits
	}


static func from_dict(d: Dictionary) -> PlayerData:
	var p: PlayerData = PlayerData.new()
	p.room_id = StringName(str(d.get("room_id", "kokpit")))
	var cell_arr: Array = d.get("cell", [3, 6]) as Array
	if cell_arr.size() >= 2:
		p.cell = Vector2i(int(cell_arr[0]), int(cell_arr[1]))
	p.facing = StringName(str(d.get("facing", "down")))
	p.credits = int(d.get("credits", 500))
	return p
