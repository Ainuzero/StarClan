extends TestCase
## Tests GalaxyGenerator deterministic generation across 25 seeds, Kruskal connectivity, Kejora invariants, and serialization.


func test_25_seeds_and_invariants() -> void:
	var params: Dictionary = load_json_dict("res://data/galaxy_params.json")
	assert_true(params.size() > 0, "galaxy_params.json loaded")

	var factions: Array[StringName] = [
		&"faksi_solaria", &"faksi_vanguard", &"faksi_astralis", &"faksi_sintetik", &"faksi_pemberontak"
	]

	for i: int in range(25):
		var test_seed: int = 1000 + i * 47
		var galaxy: GalaxyData = GalaxyGenerator.generate(test_seed, params)

		# 1. System count exactly 120
		assert_eq(galaxy.systems.size(), 120, "Seed %d has 120 systems" % test_seed)

		# 2. Graph fully connected from sys_0001
		var connected: bool = GalaxyGraph.is_fully_connected(galaxy, &"sys_0001")
		assert_true(connected, "Seed %d graph fully connected" % test_seed)

		# 3. Kejora checks
		var kejora: StarSystemData = galaxy.system(&"sys_0001")
		assert_true(kejora != null, "Kejora exists")
		assert_eq(kejora.name, "Kejora", "Start system name is Kejora")
		assert_true(kejora.has_station, "Kejora has orbital station")
		assert_eq(kejora.anomaly, &"derelict", "Kejora anomaly is derelict")
		assert_true(galaxy.neighbors(&"sys_0001").size() >= 3, "Kejora has >= 3 lanes")

		var landable_kejora: int = 0
		for pl: PlanetData in kejora.planets:
			if pl.landable and (pl.biome == &"gurun" or pl.biome == &"batuan"):
				landable_kejora += 1
		assert_true(landable_kejora >= 1, "Kejora has >= 1 landable desert/rock planet")

		# 4. Each faction has >= 12 systems
		var faction_counts: Dictionary = {}
		for f_id: StringName in factions:
			faction_counts[f_id] = 0

		var station_count: int = 0
		var systems_with_landable: int = 0
		var all_names: Dictionary = {}

		for s_node: StarSystemData in galaxy.all_systems():
			if not all_names.has(s_node.name):
				all_names[s_node.name] = true
			if s_node.has_station:
				station_count += 1
			if s_node.landable_planets_count() >= 1:
				systems_with_landable += 1
			if not s_node.owner_faction.is_empty():
				faction_counts[s_node.owner_faction] = int(faction_counts.get(s_node.owner_faction, 0)) + 1

		for f_id: StringName in factions:
			var c: int = int(faction_counts.get(f_id, 0))
			assert_true(c >= 12, "Faction %s has >= 12 systems (got %d in seed %d)" % [String(f_id), c, test_seed])

		assert_true(station_count >= 30, "Seed %d has >= 30 stations (got %d)" % [test_seed, station_count])
		assert_true(systems_with_landable >= 48, "Seed %d has >= 40%% landable systems (got %d)" % [test_seed, systems_with_landable])

		# 5. Deterministic hash
		var hash_a: String = galaxy.content_hash()
		var galaxy_b: GalaxyData = GalaxyGenerator.generate(test_seed, params)
		assert_eq(hash_a, galaxy_b.content_hash(), "Identical seed produces identical content hash")


func test_serialization_and_deltas() -> void:
	var params: Dictionary = load_json_dict("res://data/galaxy_params.json")
	var g1: GalaxyData = GalaxyGenerator.generate(42, params)
	g1.apply_delta(&"sys_0005", "owner_faction", &"faksi_solaria")
	g1.apply_delta(&"sys_0010", "anomaly", &"beacon")

	var dict_data: Dictionary = g1.to_dict()
	var g2: GalaxyData = GalaxyData.from_dict(dict_data, params)

	assert_eq(g2.system(&"sys_0005").owner_faction, &"faksi_solaria", "Delta owner_faction preserved")
	assert_eq(g2.system(&"sys_0010").anomaly, &"beacon", "Delta anomaly preserved")
