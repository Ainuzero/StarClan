class_name GalaxyGraph
extends RefCounted
## Graph algorithms for galaxy hyperlanes (Kruskal MST, BFS pathfinding, connectivity).


static func kruskal_mst(sys_list: Array[StarSystemData]) -> Array:
	var edges: Array = []
	var n: int = sys_list.size()
	for i: int in range(n):
		for j: int in range(i + 1, n):
			var a: StarSystemData = sys_list[i]
			var b: StarSystemData = sys_list[j]
			var dist: float = a.pos.distance_to(b.pos)
			edges.append({"u": a.id, "v": b.id, "dist": dist})

	edges.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
		return float(x["dist"]) < float(y["dist"])
	)

	var parent: Dictionary = {}
	for s: StarSystemData in sys_list:
		parent[s.id] = s.id

	var mst_lanes: Array = []
	for e_dict: Variant in edges:
		var e: Dictionary = e_dict as Dictionary
		var u: StringName = e["u"] as StringName
		var v: StringName = e["v"] as StringName
		var root_u: StringName = _find_root(parent, u)
		var root_v: StringName = _find_root(parent, v)
		if root_u != root_v:
			parent[root_u] = root_v
			var pair: Array[StringName] = []
			if String(u) < String(v):
				pair.append(u)
				pair.append(v)
			else:
				pair.append(v)
				pair.append(u)
			mst_lanes.append(pair)
			if mst_lanes.size() == n - 1:
				break

	return mst_lanes


static func _find_root(parent: Dictionary, node: StringName) -> StringName:
	var root: StringName = node
	while (parent[root] as StringName) != root:
		root = parent[root] as StringName
	var current: StringName = node
	while current != root:
		var next: StringName = parent[current] as StringName
		parent[current] = root
		current = next
	return root


static func is_fully_connected(galaxy: GalaxyData, start_id: StringName = &"sys_0001") -> bool:
	if galaxy == null or galaxy.systems.is_empty():
		return false
	var visited: Dictionary = {}
	var queue: Array[StringName] = [start_id]
	visited[start_id] = true

	while not queue.is_empty():
		var curr: StringName = queue.pop_front()
		for n_id: StringName in galaxy.neighbors(curr):
			if not visited.has(n_id):
				visited[n_id] = true
				queue.push_back(n_id)

	return visited.size() == galaxy.systems.size()


static func connected_count(galaxy: GalaxyData, start_id: StringName = &"sys_0001") -> int:
	if galaxy == null or not galaxy.systems.has(start_id):
		return 0
	var visited: Dictionary = {}
	var queue: Array[StringName] = [start_id]
	visited[start_id] = true

	while not queue.is_empty():
		var curr: StringName = queue.pop_front()
		for n_id: StringName in galaxy.neighbors(curr):
			if not visited.has(n_id):
				visited[n_id] = true
				queue.push_back(n_id)

	return visited.size()


static func find_path(from_id: StringName, to_id: StringName, galaxy: GalaxyData) -> Array[StringName]:
	if from_id == to_id:
		return [from_id]
	if galaxy == null or not galaxy.systems.has(from_id) or not galaxy.systems.has(to_id):
		return []

	var prev: Dictionary = {}
	var visited: Dictionary = {}
	var queue: Array[StringName] = [from_id]
	visited[from_id] = true

	var found: bool = false
	while not queue.is_empty():
		var curr: StringName = queue.pop_front()
		if curr == to_id:
			found = true
			break
		for n_id: StringName in galaxy.neighbors(curr):
			if not visited.has(n_id):
				visited[n_id] = true
				prev[n_id] = curr
				queue.push_back(n_id)

	if not found:
		return []

	var path: Array[StringName] = []
	var step: StringName = to_id
	while step != from_id:
		path.push_front(step)
		step = prev[step] as StringName
	path.push_front(from_id)
	return path
