class_name GalaxyData
extends RefCounted
## Deterministic galaxy container holding systems, sectors, lanes, and mutation deltas.

var seed_val: int = 1
var params_hash: String = ""
var systems: Dictionary = {} # StringName -> StarSystemData
var sectors: Dictionary = {} # StringName -> SectorData
var lanes: Array = [] # Array of Array[StringName] (size 2: [a, b])
var deltas: Dictionary = {} # StringName -> Dictionary

var _adjacency: Dictionary = {} # StringName -> Array[StringName]


func _init(p_seed: int = 1, p_params_hash: String = "") -> void:
	seed_val = p_seed
	params_hash = p_params_hash


func system(id: StringName) -> StarSystemData:
	return systems.get(id, null) as StarSystemData


func neighbors(id: StringName) -> Array[StringName]:
	if _adjacency.is_empty():
		_rebuild_adjacency()
	var res: Array = _adjacency.get(id, []) as Array
	var out: Array[StringName] = []
	for n: Variant in res:
		out.append(n as StringName)
	return out


func lane_length(a: StringName, b: StringName) -> float:
	var sys_a: StarSystemData = system(a)
	var sys_b: StarSystemData = system(b)
	if sys_a == null or sys_b == null:
		return 0.0
	return sys_a.pos.distance_to(sys_b.pos)


func systems_in_sector(sec_id: StringName) -> Array[StarSystemData]:
	var out: Array[StarSystemData] = []
	var sec: SectorData = sectors.get(sec_id, null) as SectorData
	if sec != null:
		for sid: StringName in sec.system_ids:
			var s: StarSystemData = system(sid)
			if s != null:
				out.append(s)
	return out


func all_systems() -> Array[StarSystemData]:
	var out: Array[StarSystemData] = []
	for sid: Variant in systems.keys():
		out.append(systems[sid] as StarSystemData)
	return out


func add_lane(a: StringName, b: StringName) -> void:
	if a == b:
		return
	var pair: Array[StringName] = []
	if String(a) < String(b):
		pair.append(a)
		pair.append(b)
	else:
		pair.append(b)
		pair.append(a)
	for existing: Variant in lanes:
		var ex: Array = existing as Array
		if ex.size() >= 2 and ex[0] == pair[0] and ex[1] == pair[1]:
			return
	lanes.append(pair)
	_adjacency.clear()


func apply_delta(system_id: StringName, key: String, val: Variant) -> void:
	if not deltas.has(String(system_id)):
		deltas[String(system_id)] = {}
	var d_sys: Dictionary = deltas[String(system_id)] as Dictionary
	d_sys[key] = val
	var s: StarSystemData = system(system_id)
	if s != null:
		match key:
			"owner_faction":
				s.owner_faction = StringName(str(val))
			"anomaly":
				s.anomaly = StringName(str(val))


func apply_all_deltas() -> void:
	for s_key: String in deltas.keys():
		var sid: StringName = StringName(s_key)
		var s: StarSystemData = system(sid)
		if s == null:
			continue
		var d_sys: Dictionary = deltas[s_key] as Dictionary
		for k: String in d_sys.keys():
			match k:
				"owner_faction":
					s.owner_faction = StringName(str(d_sys[k]))
				"anomaly":
					s.anomaly = StringName(str(d_sys[k]))


func content_hash() -> String:
	var tokens: PackedStringArray = PackedStringArray()
	tokens.append(str(seed_val))
	var s_keys: Array = systems.keys()
	s_keys.sort()
	for k: Variant in s_keys:
		var sys_node: StarSystemData = systems[k] as StarSystemData
		tokens.append("%s:%s:%d:%d:%s:%d" % [
			String(sys_node.id),
			sys_node.name,
			int(sys_node.pos.x),
			int(sys_node.pos.y),
			sys_node.star_class,
			sys_node.planets.size()
		])
	for l_pair: Variant in lanes:
		var lp: Array = l_pair as Array
		tokens.append("%s-%s" % [String(lp[0]), String(lp[1])])
	var raw_str: String = ";".join(tokens)
	return raw_str.sha256_text()


func to_dict() -> Dictionary:
	return {
		"seed": seed_val,
		"params_hash": params_hash,
		"deltas": deltas.duplicate(true)
	}


static func from_dict(d: Dictionary, params: Dictionary = {}) -> GalaxyData:
	var s_val: int = int(d.get("seed", 1))
	var p_hash: String = str(d.get("params_hash", ""))
	var g: GalaxyData = GalaxyGenerator.generate(s_val, params)
	if not p_hash.is_empty() and g.params_hash != p_hash:
		push_warning("GalaxyData: params_hash mismatch! Regenerating anyway.")
	g.deltas = (d.get("deltas", {}) as Dictionary).duplicate(true)
	g.apply_all_deltas()
	return g



func _rebuild_adjacency() -> void:
	_adjacency.clear()
	for k: Variant in systems.keys():
		_adjacency[k as StringName] = []
	for l_var: Variant in lanes:
		var pair: Array = l_var as Array
		if pair.size() >= 2:
			var u: StringName = pair[0] as StringName
			var v: StringName = pair[1] as StringName
			if not _adjacency.has(u):
				_adjacency[u] = []
			if not _adjacency.has(v):
				_adjacency[v] = []
			var arr_u: Array = _adjacency[u] as Array
			var arr_v: Array = _adjacency[v] as Array
			if not arr_u.has(v):
				arr_u.append(v)
			if not arr_v.has(u):
				arr_v.append(u)
