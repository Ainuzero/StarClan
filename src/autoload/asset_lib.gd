extends Node
# AssetLib (autoload ke-7, TANPA class_name).
# Membaca katalog aset dari DataDB tabel &"assets" (data/asset_catalog.json).
# Cache tekstur, CanvasTexture (+normal), SpriteFrames karakter 128x128 (frame 16x32),
# definisi tileset, serta fallback kotak-catur magenta 16x16 untuk id/berkas yang hilang.

const TABLE_NAME: StringName = &"assets"
const FALLBACK_SIZE: int = 16
const CHAR_FRAME_W: int = 64
const CHAR_FRAME_H: int = 64
const DIRECTIONS: Array[String] = ["down", "up", "left", "right"]

var _tex_cache: Dictionary = {}
var _canvas_cache: Dictionary = {}
var _frames_cache: Dictionary = {}
var _warned: Dictionary = {}
var _fallback_tex: Texture2D = null


func has(id: StringName) -> bool:
	if not _ensure_loaded():
		return false
	return DataDB.table(TABLE_NAME).has(id)


func texture(id: StringName) -> Texture2D:
	if _tex_cache.has(id):
		return _tex_cache[id] as Texture2D
	if not has(id):
		_warn_once(id, "id aset tak ditemukan di katalog")
		return _get_fallback_texture()
	var row: Dictionary = DataDB.row(TABLE_NAME, id)
	var src: String = str(row.get("src", ""))
	var tex: Texture2D = _load_texture_path(src)
	if tex == null:
		_warn_once(id, "berkas aset gagal dimuat: " + src)
		return _get_fallback_texture()
	_tex_cache[id] = tex
	return tex


func canvas_texture(id: StringName) -> CanvasTexture:
	if _canvas_cache.has(id):
		return _canvas_cache[id] as CanvasTexture
	var ct: CanvasTexture = CanvasTexture.new()
	ct.diffuse_texture = texture(id)
	if has(id):
		var row: Dictionary = DataDB.row(TABLE_NAME, id)
		var norm_path: String = str(row.get("normal", ""))
		if not norm_path.is_empty():
			var norm_tex: Texture2D = _load_texture_path(norm_path)
			if norm_tex != null:
				ct.normal_texture = norm_tex
	_canvas_cache[id] = ct
	return ct


func character_frames(id: StringName) -> SpriteFrames:
	if _frames_cache.has(id):
		return _frames_cache[id] as SpriteFrames
	var sf: SpriteFrames = SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	var sheet: Texture2D = texture(id)
	for row_idx: int in range(DIRECTIONS.size()):
		var dir_name: String = DIRECTIONS[row_idx]
		_add_anim(sf, sheet, "idle_" + dir_name, row_idx, 0, 2, 2.0, true)
		_add_anim(sf, sheet, "walk_" + dir_name, row_idx, 2, 8, 10.0, true)
		_add_anim(sf, sheet, "interact_" + dir_name, row_idx, 10, 2, 6.0, false)
	_frames_cache[id] = sf
	return sf

## Build animation frames from a generated appearance texture (same LPC 64x64 layout).
func character_frames_from_texture(sheet: Texture2D) -> SpriteFrames:
	var sf := SpriteFrames.new()
	for row_idx: int in range(DIRECTIONS.size()):
		var dir_name := DIRECTIONS[row_idx]
		_add_anim(sf,sheet,"idle_"+dir_name,row_idx,0,2,2.0,true)
		_add_anim(sf,sheet,"walk_"+dir_name,row_idx,2,8,10.0,true)
		_add_anim(sf,sheet,"interact_"+dir_name,row_idx,10,2,6.0,false)
	return sf


func tileset_def(id: StringName) -> Dictionary:
	if not has(id):
		return {}
	return DataDB.row(TABLE_NAME, id)


func ids_of_kind(kind: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	if not _ensure_loaded():
		return out
	var target: String = str(kind)
	var tbl: Dictionary = DataDB.table(TABLE_NAME)
	for key: Variant in tbl.keys():
		var row: Dictionary = tbl[key]
		if str(row.get("kind", "")) == target:
			out.append(StringName(str(key)))
	out.sort()
	return out


func clear_cache() -> void:
	_tex_cache.clear()
	_canvas_cache.clear()
	_frames_cache.clear()


func _ensure_loaded() -> bool:
	if DataDB.has_table(TABLE_NAME):
		return true
	DataDB.load_all()
	return DataDB.has_table(TABLE_NAME)


func _add_anim(
	sf: SpriteFrames,
	sheet: Texture2D,
	anim_name: String,
	row_idx: int,
	start_col: int,
	count: int,
	fps: float,
	loop: bool
) -> void:
	var aname: StringName = StringName(anim_name)
	sf.add_animation(aname)
	sf.set_animation_speed(aname, fps)
	sf.set_animation_loop(aname, loop)
	for i: int in range(count):
		var atlas: AtlasTexture = AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(float((start_col + i) * 64), float(row_idx * 64), 64.0, 64.0)
		sf.add_frame(aname, atlas)


func _load_texture_path(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if ResourceLoader.exists(path):
		var res: Resource = load(path)
		if res is Texture2D:
			return res as Texture2D
	if FileAccess.file_exists(path):
		var img: Image = Image.load_from_file(path)
		if img != null and not img.is_empty():
			return ImageTexture.create_from_image(img)
	return null


func _get_fallback_texture() -> Texture2D:
	if _fallback_tex != null:
		return _fallback_tex
	var img: Image = Image.create(FALLBACK_SIZE, FALLBACK_SIZE, false, Image.FORMAT_RGBA8)
	var magenta: Color = Color(1.0, 0.0, 1.0, 1.0)
	var dark: Color = Color(0.08, 0.04, 0.12, 1.0)
	for y: int in range(FALLBACK_SIZE):
		for x: int in range(FALLBACK_SIZE):
			var checker: bool = ((x / 4) + (y / 4)) % 2 == 0
			img.set_pixel(x, y, magenta if checker else dark)
	_fallback_tex = ImageTexture.create_from_image(img)
	return _fallback_tex


func _warn_once(id: StringName, reason: String) -> void:
	if _warned.has(id):
		return
	_warned[id] = true
	push_warning("AssetLib: '%s' -> %s" % [str(id), reason])
