extends TestCase
# S8 (headless): ShipWorld + Ryu, enter_room(kokpit) -> Ryu di spawn walkable + room_entered;
# pindah ke ruang_tengah lewat enter_room; room_exited emit; tidak ada node bocor.

func setup() -> void:
	DataDB.load_all()


func _make_world() -> ShipWorld:
	# World dibuat di luar SceneTree (test runner berjalan saat root sibuk); ShipWorld menyiapkan diri lewat _ensure_init().
	return ShipWorld.new()


func _dispose(world: ShipWorld) -> void:
	if world == null:
		return
	world.free()


func test_enter_room_places_ryu_and_emits() -> void:
	var world: ShipWorld = _make_world()
	var entered: Array[StringName] = []
	var on_entered: Callable = func(rid: StringName) -> void:
		entered.append(rid)
	EventBus.room_entered.connect(on_entered)
	world.enter_room(&"kokpit", &"default")
	EventBus.room_entered.disconnect(on_entered)
	assert_true(world.room != null, "room kokpit termuat")
	assert_true(world.ryu != null, "Ryu ada")
	assert_true(world.grid != null, "grid ada")
	if world.grid != null:
		var cell: Vector2i = world.player_position()
		assert_true(world.grid.is_walkable(cell), "Ryu di sel walkable")
		assert_eq(cell, Vector2i(9, 9), "Ryu di spawn default kokpit")
	assert_eq(entered.size(), 1, "room_entered emit sekali")
	if entered.size() == 1:
		assert_eq(entered[0], &"kokpit", "room_entered kokpit")
	_dispose(world)


func test_transition_between_rooms_no_leak() -> void:
	var world: ShipWorld = _make_world()
	var exited: Array[StringName] = []
	var entered: Array[StringName] = []
	var on_exited: Callable = func(rid: StringName) -> void:
		exited.append(rid)
	var on_entered: Callable = func(rid: StringName) -> void:
		entered.append(rid)
	EventBus.room_exited.connect(on_exited)
	EventBus.room_entered.connect(on_entered)
	world.enter_room(&"kokpit", &"default")
	world.enter_room(&"ruang_tengah", &"from_kokpit")
	EventBus.room_exited.disconnect(on_exited)
	EventBus.room_entered.disconnect(on_entered)
	assert_eq(exited.size(), 1, "room_exited emit sekali")
	if exited.size() == 1:
		assert_eq(exited[0], &"kokpit", "room_exited kokpit")
	assert_eq(entered.size(), 2, "room_entered emit 2x")
	if entered.size() == 2:
		assert_eq(entered[1], &"ruang_tengah", "room_entered ruang_tengah")
	assert_true(world.room != null, "ruang_tengah termuat")
	if world.room != null:
		assert_eq(world.room.room_id, &"ruang_tengah", "room_id aktif")
		assert_eq(world.player_position(), Vector2i(11, 1), "Ryu di spawn from_kokpit")
	var active_rooms: int = 0
	for child: Node in world.get_children():
		if child is RoomBase and not child.is_queued_for_deletion():
			active_rooms += 1
	assert_eq(active_rooms, 1, "hanya 1 RoomBase aktif (tidak bocor)")
	_dispose(world)


func test_all_rooms_and_doors_transition() -> void:
	GameState.new_game(11)
	var world: ShipWorld = _make_world()
	var entered: Array[StringName] = []
	var exited: Array[StringName] = []
	var on_entered: Callable = func(rid: StringName) -> void:
		entered.append(rid)
	var on_exited: Callable = func(rid: StringName) -> void:
		exited.append(rid)
	EventBus.room_entered.connect(on_entered)
	EventBus.room_exited.connect(on_exited)
	world.enter_room(&"kokpit", &"default")
	for did: Variant in DataDB.ids(&"doors"):
		var row: Dictionary = DataDB.row(&"doors", StringName(str(did)))
		var a: StringName = StringName(str(row.get("room_a", "")))
		var b: StringName = StringName(str(row.get("room_b", "")))
		for target: StringName in [b, a]:
			var lay: RoomLayout = RoomLayout.load_room(target)
			var spawn_name: StringName = &"default"
			if lay != null:
				for door: Dictionary in lay.doors:
					if str(door.get("door", "")) == str(did):
						spawn_name = StringName(str(door.get("spawn", "default")))
			world.enter_room(target, spawn_name)
			assert_eq(world.current_room_id, target, "masuk ruangan %s lewat %s" % [str(target), str(did)])
			if world.grid != null:
				assert_true(world.grid.is_walkable(world.player_position()), "Ryu walkable di %s" % str(target))
			var active_rooms: int = 0
			for child: Node in world.get_children():
				if child is RoomBase and not child.is_queued_for_deletion():
					active_rooms += 1
			assert_eq(active_rooms, 1, "1 RoomBase aktif setelah transisi %s" % str(did))
	EventBus.room_entered.disconnect(on_entered)
	EventBus.room_exited.disconnect(on_exited)
	assert_eq(entered.size(), exited.size() + 1, "room_exited = room_entered - 1")
	_dispose(world)


func test_unknown_room_has_no_layout() -> void:
	# RoomLayout.exists() penjaga sebelum ShipWorld.enter_room; ruangan tak dikenal tidak punya layout.
	assert_false(RoomLayout.exists(&"ruang_hilang"), "ruangan tak dikenal tanpa layout")
	var world: ShipWorld = _make_world()
	world.enter_room(&"kokpit", &"default")
	assert_eq(world.current_room_id, &"kokpit", "kokpit termuat")
	assert_true(RoomLayout.exists(&"kokpit"), "kokpit punya layout")
	_dispose(world)


func test_interaction_fallback_emits_toast() -> void:
	DataDB.load_all()
	GameState.new_game(7)
	var world: ShipWorld = _make_world()
	world.enter_room(&"kokpit", &"default")
	var toasts: Array[String] = []
	var on_toast: Callable = func(key: String, _args: Array) -> void:
		toasts.append(key)
	EventBus.toast_requested.connect(on_toast)
	EventBus.interaction_requested.emit(&"navigasi", &"konsol_navigasi")
	EventBus.toast_requested.disconnect(on_toast)
	assert_eq(toasts.size(), 1, "toast examine emit")
	if toasts.size() == 1:
		assert_eq(toasts[0], "interact.konsol_navigasi.examine", "toast memakai examine_key")
	var pobj: RefCounted = GameState.get_system(&"player")
	if pobj is PlayerData:
		assert_eq((pobj as PlayerData).room_id, &"kokpit", "PlayerData ikut terisi")
	_dispose(world)
