class_name RoomBuilder
extends RefCounted
# S7: RoomBuilder.build(room, layout) -> RoomBase. Memuat scene room_base.tscn dan pasang layout.

static func build(room_id: StringName, layout: RoomLayout, scene_path: String = "res://scenes/ship/room_base.tscn") -> RoomBase:
	var scene: PackedScene = load(scene_path) as PackedScene
	if scene == null:
		push_error("RoomBuilder: scene tak ada: " + scene_path)
		return null
	var room: RoomBase = scene.instantiate() as RoomBase
	room.room_id = room_id
	room.build(layout)
	return room
