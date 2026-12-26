extends TestCase
# S3: TileSetFactory: ukuran tile 16, semua nama punya koordinat unik,
# walkable/solid konsisten, tileset tak dikenal -> TileSet kosong.

func setup() -> void:
	DataDB.load_all()
	AssetLib.clear_cache()


func test_build_ship_tileset() -> void:
	var ts: TileSet = TileSetFactory.build(&"tileset.ship")
	assert_true(ts != null, "TileSet non-null")
	assert_eq(ts.tile_size, Vector2i(16, 16), "tile_size 16x16")
	assert_eq(ts.get_source_count(), 1, "1 atlas source")
	var source: TileSetAtlasSource = ts.get_source(0) as TileSetAtlasSource
	assert_true(source != null, "source adalah TileSetAtlasSource")

	var expected: Array[StringName] = [
		&"floor_a", &"floor_b", &"wall_top", &"wall_front",
		&"wall_corner", &"door_closed", &"door_open", &"void",
	]
	var seen: Dictionary = {}
	for tname: StringName in expected:
		var c: Vector2i = TileSetFactory.coords(&"tileset.ship", tname)
		assert_true(c.x >= 0 and c.y >= 0, "koordinat valid untuk " + str(tname))
		assert_false(seen.has(c), "koordinat unik untuk " + str(tname))
		seen[c] = true
		var td: TileData = source.get_tile_data(c, 0)
		assert_true(td != null, "TileData ada untuk " + str(tname))
		var walkable: bool = bool(td.get_custom_data("walkable"))
		var poly_count: int = td.get_collision_polygons_count(0)
		if tname == &"floor_a" or tname == &"floor_b" or tname == &"door_open":
			assert_true(walkable, str(tname) + " harus walkable")
			assert_eq(poly_count, 0, str(tname) + " tanpa kolisi")
		else:
			assert_false(walkable, str(tname) + " tidak walkable")
			assert_eq(poly_count, 1, str(tname) + " solid punya 1 poligon")


func test_unknown_tileset_returns_empty() -> void:
	var ts: TileSet = TileSetFactory.build(&"tileset.tidak_ada")
	assert_true(ts != null, "TileSet non-null walau kosong")
	assert_eq(ts.get_source_count(), 0, "tileset tak dikenal tanpa source")
