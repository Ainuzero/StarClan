class_name SystemBootstrap
extends RefCounted
## Registers all pure game systems onto GameState (save keys: rng, flags, player_stats, vitals, cargo, ship_upgrades, lore_log).


static func build(state: Node, game_seed: int) -> void:
	var rng: SeededRng = SeededRng.new(game_seed)
	var flags: FlagStore = FlagStore.new()
	var stats: PlayerStats = PlayerStats.new()
	var vitals: ShipVitals = ShipVitals.new()
	var ship_upgrades: ShipUpgrades = ShipUpgrades.new()
	var lore_log: LoreLog = LoreLog.new()

	var item_defs: Dictionary = {}
	var cargo_cfg: Dictionary = {}
	if DataDB != null:
		if DataDB.has_table(&"items"):
			item_defs = DataDB.table(&"items")
		var c_v: Variant = DataDB.balance(&"cargo", {})
		if c_v is Dictionary:
			cargo_cfg = c_v as Dictionary

	var start_w: int = int(cargo_cfg.get("start_w", 8))
	var start_h: int = int(cargo_cfg.get("start_h", 6))
	var max_w: int = int(cargo_cfg.get("max_w", 16))
	var max_h: int = int(cargo_cfg.get("max_h", 12))
	var cargo: CargoGrid = CargoGrid.new(start_w, start_h, item_defs, max_w, max_h)

	var starters: Variant = cargo_cfg.get("starter_items", [])
	if starters is Array and not item_defs.is_empty():
		for s_v: Variant in (starters as Array):
			if s_v is Dictionary:
				var s_d: Dictionary = s_v as Dictionary
				var item_sn: StringName = StringName(str(s_d.get("item", "")))
				var qty_val: int = maxi(1, int(s_d.get("qty", 1)))
				cargo.add_item(item_sn, qty_val)

	# Fase 08A: Galaxy & Nav
	var gal_params: Dictionary = {}
	if FileAccess.file_exists("res://data/galaxy_params.json"):
		var fg: FileAccess = FileAccess.open("res://data/galaxy_params.json", FileAccess.READ)
		if fg != null:
			var txt_g: String = fg.get_as_text()
			fg.close()
			var p_g: Variant = JSON.parse_string(txt_g)
			if p_g is Dictionary:
				gal_params = p_g as Dictionary
	var galaxy: GalaxyData = GalaxyGenerator.generate(game_seed, gal_params)
	var nav: NavState = NavState.new()
	var quests: QuestLog = QuestLog.new()
	quests.start_quest(&"mercusuar_kejora")
	var narrative: NarrativeState = NarrativeState.new()

	state.call("register_system", &"rng", rng)
	state.call("register_system", &"flags", flags)
	state.call("register_system", &"player_stats", stats)
	state.call("register_system", &"vitals", vitals)
	state.call("register_system", &"cargo", cargo)
	state.call("register_system", &"ship_upgrades", ship_upgrades)
	state.call("register_system", &"lore_log", lore_log)
	state.call("register_system", &"galaxy", galaxy)
	state.call("register_system", &"nav", nav)
	state.call("register_system", &"quests", quests)
	state.call("register_system", &"narrative", narrative)

