class_name SystemBootstrap
extends RefCounted
# S7: static func build(state: Node, seed: int) -> void. Fase 01 mendaftarkan &"rng" (SeededRng) dan
#   &"flags" (FlagStore). Tiap fase berikutnya MENAMBAH baris di sini (append).
# state harus punya register_system(key, obj).

static func build(state: Node, seed: int) -> void:
	if state == null or not state.has_method("register_system"):
		push_error("SystemBootstrap: state bukan GameState")
		return
	var rng := SeededRng.new()
	rng.setup(seed)
	state.register_system(&"rng", rng)
	var flags := FlagStore.new()
	state.register_system(&"flags", flags)
	var player := PlayerData.default()
	state.register_system(&"player", player)
