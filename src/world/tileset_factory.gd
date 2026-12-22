class_name TileSetFactory
extends RefCounted
# Membangun TileSet 16x16 dari definisi katalog AssetLib tanpa ketergantungan editor.
# Physics layer 0 (layer 1 dunia solid) diisi poligon penuh 16x16 untuk tile solid.
# Custom data layers: "walkable" (bool) dan "front" (bool).

const TILE_SIZE: int = 16
const LAYER_WALKABLE: String = "walkable"
const LAYER_FRONT: String = "front"


static func build(tileset_id: StringName) -> TileSet:
	var ts: TileSet = TileSet.new()
	ts.tile_size = Vector2i(TILE_SIZE, TILE_SIZE)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	ts.set_physics_layer_collision_mask(0, 0)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, LAYER_WALKABLE)
	ts.set_custom_data_layer_type(0, TYPE_BOOL)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(1, LAYER_FRONT)
	ts.set_custom_data_layer_type(1, TYPE_BOOL)

	var def: Dictionary = AssetLib.tileset_def(tileset_id)
	if def.is_empty():
		push_warning("TileSetFactory: tileset tak dikenal: " + str(tileset_id))
		return ts

	var tex: Texture2D = AssetLib.texture(tileset_id)
	var source: TileSetAtlasSource = TileSetAtlasSource.new()
	source.texture = tex
	source.texture_region_size = Vector2i(TILE_SIZE, TILE_SIZE)
	# Wajib ditambahkan ke TileSet sebelum mengatur custom data / physics polygon
	ts.add_source(source, 0)

	var tiles: Dictionary = def.get("tiles", {})
	var half: float = float(TILE_SIZE) * 0.5
	var full_poly: PackedVector2Array = PackedVector2Array([
		Vector2(-half, -half),
		Vector2(half, -half),
		Vector2(half, half),
		Vector2(-half, half),
	])

	for key: Variant in tiles.keys():
		var entry: Variant = tiles[key]
		if not (entry is Array) or (entry as Array).size() < 3:
			continue
		var arr: Array = entry as Array
		var coord: Vector2i = Vector2i(int(arr[0]), int(arr[1]))
		var flags: Dictionary = arr[2] as Dictionary if arr[2] is Dictionary else {}
		source.create_tile(coord)
		var td: TileData = source.get_tile_data(coord, 0)
		if td == null:
			continue
		td.set_custom_data(LAYER_WALKABLE, bool(flags.get("walkable", false)))
		td.set_custom_data(LAYER_FRONT, bool(flags.get("front", false)))
		if bool(flags.get("solid", false)):
			td.add_collision_polygon(0)
			td.set_collision_polygon_points(0, 0, full_poly)

	return ts


static func coords(tileset_id: StringName, tile_name: StringName) -> Vector2i:
	var def: Dictionary = AssetLib.tileset_def(tileset_id)
	if def.is_empty():
		push_error("TileSetFactory: tileset tak dikenal: " + str(tileset_id))
		return Vector2i(-1, -1)
	var tiles: Dictionary = def.get("tiles", {})
	var key_str: String = str(tile_name)
	if not tiles.has(key_str):
		push_error("TileSetFactory: tile '%s' tak ada di '%s'" % [key_str, str(tileset_id)])
		return Vector2i(-1, -1)
	var arr: Array = tiles[key_str] as Array
	return Vector2i(int(arr[0]), int(arr[1]))
