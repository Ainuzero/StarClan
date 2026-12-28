extends TestCase
## Tests GalaxyGraph Kruskal MST, BFS pathfinding, and connectivity.


func test_mst_and_pathfinding() -> void:
	var sys_a: StarSystemData = StarSystemData.new(&"sys_0001", "A", "G", Vector2(0, 0))
	var sys_b: StarSystemData = StarSystemData.new(&"sys_0002", "B", "G", Vector2(50, 0))
	var sys_c: StarSystemData = StarSystemData.new(&"sys_0003", "C", "G", Vector2(100, 0))
	var sys_d: StarSystemData = StarSystemData.new(&"sys_0004", "D", "G", Vector2(150, 0))

	var list: Array[StarSystemData] = [sys_a, sys_b, sys_c, sys_d]
	var mst: Array = GalaxyGraph.kruskal_mst(list)
	assert_eq(mst.size(), 3, "MST connects 4 nodes with 3 edges")

	var galaxy: GalaxyData = GalaxyData.new(1)
	galaxy.systems[&"sys_0001"] = sys_a
	galaxy.systems[&"sys_0002"] = sys_b
	galaxy.systems[&"sys_0003"] = sys_c
	galaxy.systems[&"sys_0004"] = sys_d

	for p: Variant in mst:
		var pair: Array = p as Array
		galaxy.add_lane(pair[0] as StringName, pair[1] as StringName)

	assert_true(GalaxyGraph.is_fully_connected(galaxy, &"sys_0001"), "Graph is fully connected")
	var path: Array[StringName] = GalaxyGraph.find_path(&"sys_0001", &"sys_0004", galaxy)
	assert_eq(path.size(), 4, "Path from sys_0001 to sys_0004 has 4 nodes")
	assert_eq(path[0], &"sys_0001", "Path starts at sys_0001")
	assert_eq(path[3], &"sys_0004", "Path ends at sys_0004")
