class_name Interactable
extends Node2D
## Draws a room prop and exposes its interaction data to ShipWorld.

const TILE_SIZE: int = 16

var action_id: StringName = &""
var target_id: StringName = &""
var name_key: String = ""
var kind: String = ""


func configure(definition: Dictionary) -> void:
	action_id = StringName(str(definition.get("action", "")))
	target_id = StringName(str(definition.get("id", "")))
	name_key = str(definition.get("name_key", ""))
	kind = str(definition.get("kind", "console"))
	var cell: Array = definition.get("cell", []) as Array
	if cell.size() == 2:
		position = Vector2(int(cell[0]) * TILE_SIZE + 8, int(cell[1]) * TILE_SIZE + 8)
	queue_redraw()


func activate() -> void:
	if action_id.is_empty() or target_id.is_empty():
		return
	if EventBus != null:
		EventBus.interaction_requested.emit(action_id, target_id)


func _draw() -> void:
	var base: Rect2 = Rect2(Vector2(-7.0, -5.0), Vector2(14.0, 10.0))
	draw_rect(base, Color("#24374B"))
	draw_rect(Rect2(Vector2(-6.0, -4.0), Vector2(12.0, 7.0)), Color("#8C9EAC"))
	match kind:
		"console":
			draw_rect(Rect2(Vector2(-4.0, -3.0), Vector2(8.0, 3.0)), Color("#68B8C4"))
			draw_rect(Rect2(Vector2(-2.0, 1.0), Vector2(4.0, 2.0)), Color("#34485E"))
		"bed":
			draw_rect(Rect2(Vector2(-5.0, -3.0), Vector2(10.0, 5.0)), Color("#526A83"))
			draw_rect(Rect2(Vector2(-4.0, -3.0), Vector2(3.0, 2.0)), Color("#E7F0FA"))
		"window":
			draw_rect(Rect2(Vector2(-6.0, -3.0), Vector2(12.0, 6.0)), Color("#17344C"))
			draw_rect(Rect2(Vector2(-4.0, -2.0), Vector2(8.0, 1.0)), Color("#68B8C4"))
		"shower":
			draw_rect(Rect2(Vector2(-4.0, -4.0), Vector2(8.0, 8.0)), Color("#5D9EA9"))
		"seat":
			draw_rect(Rect2(Vector2(-3.0, -4.0), Vector2(6.0, 8.0)), Color("#394F67"))
		"stove":
			draw_rect(Rect2(Vector2(-5.0, -3.0), Vector2(10.0, 5.0)), Color("#45586B"))
			draw_circle(Vector2.ZERO, 2.0, Color("#FFD94D"))
		_:
			draw_rect(Rect2(Vector2(-3.0, -2.0), Vector2(6.0, 4.0)), Color("#D8DDE1"))
