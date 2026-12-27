extends TestCase
# S3: TileSetFactory: ukuran tile 32 (referensi Apollo-NASA), semua nama punya
# koordinat unik, walkable/solid konsisten, tileset tak dikenal -> TileSet kosong.

func setup() -> void:
	DataDB.load_all()
	AssetLib.clear_cache()


func test_build_ship_tileset() -> void:
	var ts: TileSet = TileSetFactory.build(&"tileset.ship")
	assert_true(ts != null, "TileSet non-null")
	assert_eq(ts.tile_size, Vector2i(32, 32), "tile_size 32x32")
	assert_eq(ts.get_source_count(), 1, "1 atlas source")
	var source: TileSetAtlasSource = ts.get_source(0) as TileSetAtlasSource
	assert_true(source != null, "source adalah TileSetAtlasSource")


func test_tile_coordinates_unique() -> void:
	var ts: TileSet = TileSetFactory.build(&"tileset.ship")
	var source: TileSetAtlasSource = ts.get_source(0) as TileSetAtlasSource
	var expected: Array[StringName] = [
		&"floor_a", &"floor_b", &"floor_vent", &"floor_hazard",
		&"floor_strip", &"void", &"wall_top", &"wall_front",
		&"wall_corner", &"wall_strip", &"door_closed", &"door_open",
		&"porthole", &"floor_detail", &"floor_grid",
	]
	var seen: Dictionary = {}
	for tname: StringName in expected:
		var c: Vector2i = TileSetFactory.coords(&"tileset.ship", tname)
		assert_true(c.x >= 0 and c.y >= 0, "koordinat valid untuk " + str(tname))
		assert_false(seen.has(c), "koordinat unik untuk " + str(tname))
		seen[c] = true
		var td: TileData = source.get_tile_data(c, 0)
		assert_true(td != null, "TileData ada untuk " + str(tname))


func test_walkable_and_solid_flags() -> void:
	var ts: TileSet = TileSetFactory.build(&"tileset.ship")
	var source: TileSetAtlasSource = ts.get_source(0) as TileSetAtlasSource
	var walkable_tiles: Array[StringName] = [
		&"floor_a", &"floor_b", &"floor_vent", &"floor_hazard",
		&"floor_strip", &"door_open", &"floor_detail", &"floor_grid",
	]
	for tname: StringName in walkable_tiles:
		var c: Vector2i = TileSetFactory.coords(&"tileset.ship", tname)
		var td: TileData = source.get_tile_data(c, 0)
		assert_true(bool(td.get_custom_data("walkable")), str(tname) + " walkable")
		assert_eq(td.get_collision_polygons_count(0), 0, str(tname) + " tanpa kolisi")
	var solid_tiles: Array[StringName] = [
		&"void", &"wall_top", &"wall_front", &"wall_corner",
		&"wall_strip", &"door_closed", &"porthole",
	]
	for tname: StringName in solid_tiles:
		var c: Vector2i = TileSetFactory.coords(&"tileset.ship", tname)
		var td: TileData = source.get_tile_data(c, 0)
		assert_false(bool(td.get_custom_data("walkable")), str(tname) + " tidak walkable")
		assert_eq(td.get_collision_polygons_count(0), 1, str(tname) + " solid punya 1 poligon")


func test_unknown_tileset_returns_empty() -> void:
	var ts: TileSet = TileSetFactory.build(&"tileset.tidak.ada")
	assert_true(ts != null, "TileSet non-null walau kosong")
	assert_eq(ts.get_source_count(), 0, "tileset tak dikenal tanpa source")
