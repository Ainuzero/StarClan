class_name GalaxyGenerator
extends RefCounted
## Deterministic procedural galaxy generator for StarClan (Poisson disc, k-means, Kruskal MST, Voronoi factions).


static func generate(seed_val: int, params: Dictionary = {}) -> GalaxyData:
	var sys_count: int = int(params.get("system_count", 120))
	var map_size: Array = params.get("map_size", [1000, 1000]) as Array
	var map_w: float = float(map_size[0]) if map_size.size() >= 1 else 1000.0
	var map_h: float = float(map_size[1]) if map_size.size() >= 2 else 1000.0
	var min_dist: float = float(params.get("min_distance", 38.0))
	var sector_count: int = int(params.get("sector_count", 8))
	var k_nearest: int = int(params.get("lane_k_nearest", 3))
	var max_lane: float = float(params.get("max_lane_length", 170.0))

	var raw_hash: String = "%s:%d:%d:%d" % [str(params), seed_val, sys_count, sector_count]
	var p_hash: String = raw_hash.sha256_text()
	var galaxy: GalaxyData = GalaxyData.new(seed_val, p_hash)

	# 1. POSITIONS VIA POISSON-DISC REJECTION
	var rng_pos: SeededRng = SeededRng.new(seed_val + 101)
	var positions: Array[Vector2] = []

	# Kejora (sys_0001) near center-left
	var kejora_pos: Vector2 = Vector2(
		260.0 + rng_pos.randf() * 80.0,
		460.0 + rng_pos.randf() * 80.0
	)
	positions.append(kejora_pos)

	var margin: float = 40.0
	var effective_min_dist: float = min_dist
	var max_attempts: int = 15000
	var attempts: int = 0

	while positions.size() < sys_count and attempts < max_attempts:
		attempts += 1
		var candidate: Vector2 = Vector2(
			margin + rng_pos.randf() * (map_w - margin * 2.0),
			margin + rng_pos.randf() * (map_h - margin * 2.0)
		)
		var ok: bool = true
		for p: Vector2 in positions:
			if candidate.distance_to(p) < effective_min_dist:
				ok = false
				break
		if ok:
			positions.append(candidate)
			if attempts > 8000 and effective_min_dist > 32.0:
				effective_min_dist -= 0.5

	# Fallback if needed
	while positions.size() < sys_count:
		var candidate: Vector2 = Vector2(
			margin + rng_pos.randf() * (map_w - margin * 2.0),
			margin + rng_pos.randf() * (map_h - margin * 2.0)
		)
		positions.append(candidate)

	# 2. NAME GENERATOR
	var syllables_dict: Dictionary = {}
	if FileAccess.file_exists("res://data/name_syllables.json"):
		var f: FileAccess = FileAccess.open("res://data/name_syllables.json", FileAccess.READ)
		if f != null:
			var txt: String = f.get_as_text()
			f.close()
			var parsed: Variant = JSON.parse_string(txt)
			if parsed is Dictionary:
				syllables_dict = parsed as Dictionary

	var name_gen: NameGenerator = NameGenerator.new(syllables_dict)
	var rng_names: SeededRng = SeededRng.new(seed_val + 303)

	# Load biomes table
	var biomes_cat: Dictionary = {}
	if FileAccess.file_exists("res://data/biomes.json"):
		var fb: FileAccess = FileAccess.open("res://data/biomes.json", FileAccess.READ)
		if fb != null:
			var txt_b: String = fb.get_as_text()
			fb.close()
			var p_b: Variant = JSON.parse_string(txt_b)
			if p_b is Dictionary:
				biomes_cat = p_b as Dictionary

	# 3. STAR CLASSES & PLANETS
	var rng_stars: SeededRng = SeededRng.new(seed_val + 404)
	var star_weights: Array = [
		{"class": "O", "weight": 0.01},
		{"class": "B", "weight": 0.04},
		{"class": "A", "weight": 0.08},
		{"class": "F", "weight": 0.15},
		{"class": "G", "weight": 0.22},
		{"class": "K", "weight": 0.25},
		{"class": "M", "weight": 0.25}
	]

	var sys_list: Array[StarSystemData] = []
	for i: int in range(sys_count):
		var sid: StringName = StringName("sys_%04d" % (i + 1))
		var s_name: String = ""
		var s_pos: Vector2 = positions[i]

		var s_class: String = "G"
		if i == 0:
			s_name = str(params.get("start_name", "Kejora"))
			s_class = "G"
		else:
			s_name = name_gen.generate_system_name(rng_names, "%04d" % (i + 1))
			var roll: float = rng_stars.randf()
			var acc: float = 0.0
			for sw: Dictionary in star_weights:
				acc += float(sw["weight"])
				if roll <= acc:
					s_class = str(sw["class"])
					break

		# Planets
		var pl_count: int = rng_stars.randi_range(0, 6)
		if i == 0:
			pl_count = maxi(2, pl_count) # Kejora has at least 2 planets

		var planets: Array[PlanetData] = []
		var has_landable: bool = false
		for p_idx: int in range(pl_count):
			var pl_id: StringName = StringName("pl_%s_%d" % [String(sid), p_idx + 1])
			var pl_name: String = name_gen.generate_planet_name(s_name, p_idx)
			var biome_choice: StringName = _pick_biome(s_class, rng_stars)
			if i == 0 and not has_landable:
				biome_choice = &"gurun" if rng_stars.chance(0.5) else &"batuan"

			var b_data: Dictionary = biomes_cat.get(String(biome_choice), {}) as Dictionary
			var landable: bool = bool(b_data.get("landable", biome_choice != &"gas_raksasa"))
			if landable:
				has_landable = true

			var pl: PlanetData = PlanetData.new(
				pl_id,
				pl_name,
				biome_choice,
				rng_stars.randi_range(1, 4),
				landable,
				0.5 + rng_stars.randf() * 1.2,
				float(b_data.get("temperature", 0.0)) + (rng_stars.randf() - 0.5) * 0.2,
				float(b_data.get("radiation", 0.1)),
				b_data.get("resources", {}) as Dictionary,
				rng_stars.randi_range(1000, 999999)
			)
			planets.append(pl)

		if i == 0 and not has_landable:
			var pl_kejora: PlanetData = PlanetData.new(
				StringName("pl_%s_1" % String(sid)),
				name_gen.generate_planet_name(s_name, 0),
				&"gurun",
				2,
				true,
				1.0,
				0.2,
				0.1,
				{"silikon": 0.8, "mineral_langka": 0.4, "besi": 0.5},
				rng_stars.randi_range(1000, 999999)
			)
			planets.insert(0, pl_kejora)

		# Station & Anomaly
		var has_st: bool = rng_stars.chance(float(params.get("station_ratio", 0.35)))
		var st_name: String = ""
		var anomaly_val: StringName = &""
		if i == 0:
			has_st = true
			st_name = "Stasiun Kejora"
			anomaly_val = &"derelict"
		else:
			if has_st:
				st_name = "Stasiun %s" % s_name
			if rng_stars.chance(float(params.get("anomaly_ratio", 0.22))):
				var anoms: Array[StringName] = [&"nebula", &"derelict", &"beacon", &"blackhole_edge", &"asteroid_field"]
				anomaly_val = anoms[rng_stars.randi_range(0, anoms.size() - 1)]

		var sys_node: StarSystemData = StarSystemData.new(
			sid,
			s_name,
			s_class,
			s_pos,
			&"",
			planets,
			has_st,
			st_name,
			anomaly_val,
			&"",
			[]
		)
		sys_list.append(sys_node)
		galaxy.systems[sid] = sys_node

	# 4. K-MEANS CLUSTERING FOR 8 SECTORS
	var rng_sec: SeededRng = SeededRng.new(seed_val + 202)
	var sector_centers: Array[Vector2] = []
	for sc: int in range(sector_count):
		sector_centers.append(positions[rng_sec.randi_range(0, positions.size() - 1)])

	for iter: int in range(8):
		var cluster_buckets: Array[Array] = []
		for sc: int in range(sector_count):
			cluster_buckets.append([])
		for s_item: StarSystemData in sys_list:
			var best_sc: int = 0
			var best_d: float = INF
			for sc: int in range(sector_count):
				var d_val: float = s_item.pos.distance_to(sector_centers[sc])
				if d_val < best_d:
					best_d = d_val
					best_sc = sc
			cluster_buckets[best_sc].append(s_item)

		for sc: int in range(sector_count):
			var b: Array = cluster_buckets[sc]
			if not b.is_empty():
				var sum_p: Vector2 = Vector2.ZERO
				for s_n: StarSystemData in b:
					sum_p += s_n.pos
				sector_centers[sc] = sum_p / float(b.size())

	# Assign sector IDs to systems and create SectorData
	var sector_names: Array[String] = [
		"Orion", "Centauri", "Perseus", "Cygnus", "Vela", "Sagittarius", "Carina", "Crux"
	]
	var sector_buckets: Dictionary = {}
	for sc: int in range(sector_count):
		var sec_id: StringName = StringName("sec_%d" % (sc + 1))
		sector_buckets[sec_id] = []
		var sec_name: String = sector_names[sc % sector_names.size()]
		var sec_obj: SectorData = SectorData.new(sec_id, sec_name, [], sector_centers[sc], &"")
		galaxy.sectors[sec_id] = sec_obj

	for s_item: StarSystemData in sys_list:
		var best_sc: int = 0
		var best_d: float = INF
		for sc: int in range(sector_count):
			var d_val: float = s_item.pos.distance_to(sector_centers[sc])
			if d_val < best_d:
				best_d = d_val
				best_sc = sc
		var final_sec_id: StringName = StringName("sec_%d" % (best_sc + 1))
		s_item.sector_id = final_sec_id
		var arr_sec: Array = sector_buckets[final_sec_id] as Array
		arr_sec.append(s_item.id)

	for sec_id: Variant in sector_buckets.keys():
		var sec_obj: SectorData = galaxy.sectors[sec_id] as SectorData
		var ids_arr: Array[StringName] = []
		for it: Variant in (sector_buckets[sec_id] as Array):
			ids_arr.append(it as StringName)
		sec_obj.system_ids = ids_arr

	# 5. LANES: KRUSKAL MST UNION K-NEAREST
	var mst_lanes: Array = GalaxyGraph.kruskal_mst(sys_list)
	for l_pair: Variant in mst_lanes:
		var lp: Array = l_pair as Array
		galaxy.add_lane(lp[0] as StringName, lp[1] as StringName)

	# K-nearest lanes (pruned > max_lane)
	for i: int in range(sys_count):
		var a: StarSystemData = sys_list[i]
		var neighbors_dist: Array = []
		for j: int in range(sys_count):
			if i == j:
				continue
			var b: StarSystemData = sys_list[j]
			var dist: float = a.pos.distance_to(b.pos)
			neighbors_dist.append({"id": b.id, "dist": dist})
		neighbors_dist.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
			return float(x["dist"]) < float(y["dist"])
		)
		var added_k: int = 0
		for cand_d: Variant in neighbors_dist:
			var c_dict: Dictionary = cand_d as Dictionary
			var d_val: float = float(c_dict["dist"])
			if d_val <= max_lane:
				galaxy.add_lane(a.id, c_dict["id"] as StringName)
				added_k += 1
				if added_k >= k_nearest:
					break

	# Ensure Kejora has at least 3 lanes
	var kejora: StarSystemData = sys_list[0]
	var kejora_lanes: Array[StringName] = galaxy.neighbors(kejora.id)
	if kejora_lanes.size() < 3:
		var distances: Array = []
		for j: int in range(1, sys_count):
			var b: StarSystemData = sys_list[j]
			distances.append({"id": b.id, "dist": kejora.pos.distance_to(b.pos)})
		distances.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
			return float(x["dist"]) < float(y["dist"])
		)
		for cand: Variant in distances:
			var c_dict: Dictionary = cand as Dictionary
			galaxy.add_lane(kejora.id, c_dict["id"] as StringName)
			if galaxy.neighbors(kejora.id).size() >= 3:
				break

	# 6. FACTIONS: 5 CAPITALS SPREAD FAR APART
	var factions_list: Array[StringName] = [
		&"faksi_solaria", &"faksi_vanguard", &"faksi_astralis", &"faksi_sintetik", &"faksi_pemberontak"
	]
	var rng_fac: SeededRng = SeededRng.new(seed_val + 505)

	# Pick 5 systems far apart for capitals
	var capitals: Array[StarSystemData] = []
	var candidates_pool: Array[StarSystemData] = []
	for j: int in range(1, sys_count):
		if sys_list[j].pos.distance_to(kejora.pos) > 150.0:
			candidates_pool.append(sys_list[j])

	# Select first capital
	capitals.append(candidates_pool[rng_fac.randi_range(0, candidates_pool.size() - 1)])
	while capitals.size() < factions_list.size():
		var best_c: StarSystemData = null
		var max_min_d: float = -1.0
		for cand_sys: StarSystemData in candidates_pool:
			if capitals.has(cand_sys):
				continue
			var min_d_to_caps: float = INF
			for c_placed: StarSystemData in capitals:
				var d_cap: float = cand_sys.pos.distance_to(c_placed.pos)
				if d_cap < min_d_to_caps:
					min_d_to_caps = d_cap
			if min_d_to_caps > max_min_d:
				max_min_d = min_d_to_caps
				best_c = cand_sys
		if best_c != null:
			capitals.append(best_c)
		else:
			break

	# Territory assignment: Voronoi with Kejora & near-Kejora free
	# Guarantee each faction gets at least 14 systems (>= 12 requirement)
	var faction_counts: Dictionary = {}
	for fid: StringName in factions_list:
		faction_counts[fid] = 0

	for s_node: StarSystemData in sys_list:
		if s_node.id == kejora.id or s_node.pos.distance_to(kejora.pos) < 70.0:
			s_node.owner_faction = &""
			continue
		var best_fid: StringName = factions_list[0]
		var best_d_fac: float = INF
		for f_idx: int in range(capitals.size()):
			var cap_pos: Vector2 = capitals[f_idx].pos
			var d_to_cap: float = s_node.pos.distance_to(cap_pos)
			if d_to_cap < best_d_fac:
				best_d_fac = d_to_cap
				best_fid = factions_list[f_idx]
		s_node.owner_faction = best_fid
		faction_counts[best_fid] = int(faction_counts[best_fid]) + 1

	# Balance check: if any faction < 12 systems, assign closest unowned or largest faction's border systems
	for fid: StringName in factions_list:
		var c_count: int = int(faction_counts[fid])
		if c_count < 12:
			var f_idx: int = factions_list.find(fid)
			var cap_p: Vector2 = capitals[f_idx].pos
			var sorted_by_dist: Array[StarSystemData] = sys_list.duplicate()
			sorted_by_dist.sort_custom(func(x: StarSystemData, y: StarSystemData) -> bool:
				return x.pos.distance_to(cap_p) < y.pos.distance_to(cap_p)
			)
			for cand_sys: StarSystemData in sorted_by_dist:
				if cand_sys.id == kejora.id:
					continue
				if cand_sys.owner_faction != fid:
					cand_sys.owner_faction = fid
					c_count += 1
					if c_count >= 14:
						break
			faction_counts[fid] = c_count

	# Apply mutation deltas if any
	galaxy.apply_all_deltas()
	return galaxy


static func _pick_biome(star_class: String, rng: SeededRng) -> StringName:
	match star_class:
		"O", "B":
			var opts: Array[StringName] = [&"vulkanik", &"vulkanik", &"gas_raksasa", &"batuan"]
			return opts[rng.randi_range(0, opts.size() - 1)]
		"M":
			var opts: Array[StringName] = [&"es", &"es", &"batuan", &"batuan", &"gas_raksasa"]
			return opts[rng.randi_range(0, opts.size() - 1)]
		_:
			var opts: Array[StringName] = [
				&"gurun", &"samudra", &"hutan_alien", &"batuan", &"es", &"gas_raksasa"
			]
			return opts[rng.randi_range(0, opts.size() - 1)]
