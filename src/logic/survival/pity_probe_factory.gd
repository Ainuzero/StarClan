class_name PityProbeFactory
extends RefCounted
## Builds a CargoPityProbe from a GameState node or dictionary state bundle.


static func from_state(state: Variant) -> CargoPityProbe:
	var cargo: CargoGrid = null
	var stats: PlayerStats = null
	var flags: FlagStore = null
	var crafting: CraftingService = null

	if state is Dictionary:
		var d: Dictionary = state as Dictionary
		cargo = d.get("cargo", null) as CargoGrid
		stats = d.get("player_stats", d.get("stats", null)) as PlayerStats
		flags = d.get("flags", null) as FlagStore
		crafting = d.get("crafting", null) as CraftingService
	elif state is Object:
		var obj: Object = state as Object
		if obj.has_method("get_system"):
			cargo = obj.call("get_system", &"cargo") as CargoGrid
			stats = obj.call("get_system", &"player_stats") as PlayerStats
			flags = obj.call("get_system", &"flags") as FlagStore

	if crafting == null and DataDB != null and DataDB.has_table(&"recipes") and DataDB.has_table(&"items"):
		var craft_cfg: Dictionary = {}
		var bal_v: Variant = DataDB.balance(&"crafting", {})
		if bal_v is Dictionary:
			craft_cfg = bal_v as Dictionary
		crafting = CraftingService.new(DataDB.table(&"recipes"), DataDB.table(&"items"), craft_cfg)

	return CargoPityProbe.inspect(cargo, crafting, stats, flags)
