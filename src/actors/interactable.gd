class_name Interactable
extends Node2D
## Draws a curated Apollo ship prop sprite (with fallback) and exposes interaction metadata.

const TILE_SIZE: int = 16
const APOLLO_DIR: String = "res://assets/art/ships/apollo/"

const PROP_SPRITES: Dictionary = {
	&"konsol_navigasi": "nav_pedestal_front.png",
	&"konsol_radar": "radar_table_front.png",
	&"konsol_status": "diag_console_front.png",
	&"kursi_pilot": "swivel_chair_front.png",
	&"papan_misi": "desk_pc_front.png",
	&"kasur_ryu": "bed_front.png",
	&"lemari_ryu": "locker_front.png",
	&"shower_ryu": "shower_front.png",
	&"kasur_kru": "bed_front.png",
	&"shower_kru": "shower_front.png",
	&"kompor_pentri": "galley_front.png",
	&"meja_makan": "dining_front.png",
	&"konsol_kargo": "crate_front.png",
	&"panel_perawatan": "console_front.png",
	&"upgrade_bench": "reactor_front.png",
	&"meja_rapat": "coffee_table_front.png",
	&"jurnal_kapal": "book_shelf_front.png",
}

var action_id: StringName = &""
var target_id: StringName = &""
var name_key: String = ""
var kind: String = ""
var _sprite: Sprite2D = null
var _has_sprite: bool = false
var _highlighted: bool = false


func configure(definition: Dictionary) -> void:
	action_id = StringName(str(definition.get("action", "")))
	target_id = StringName(str(definition.get("id", "")))
	name_key = str(definition.get("name_key", ""))
	kind = str(definition.get("kind", "console"))
	var cell: Array = definition.get("cell", []) as Array
	if cell.size() == 2:
		position = Vector2(int(cell[0]) * TILE_SIZE + 8, int(cell[1]) * TILE_SIZE + 8)
	_load_sprite()
	queue_redraw()


func set_highlighted(active: bool) -> void:
	if _highlighted == active:
		return
	_highlighted = active
	queue_redraw()


func _load_sprite() -> void:
	if _sprite != null:
		_sprite.queue_free()
		_sprite = null
	_has_sprite = false
	var filename: String = str(PROP_SPRITES.get(target_id, ""))
	if filename.is_empty():
		return
	var full_path: String = APOLLO_DIR + filename
	if not ResourceLoader.exists(full_path):
		return
	var tex: Texture2D = load(full_path) as Texture2D
	if tex == null:
		return
	_sprite = Sprite2D.new()
	_sprite.texture = tex
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.centered = true
	var tex_size: Vector2 = tex.get_size()
	var max_dim: float = maxf(tex_size.x, tex_size.y)
	var scale_factor: float = clampf(24.0 / maxf(max_dim, 1.0), 0.3, 0.85)
	_sprite.scale = Vector2.ONE * scale_factor
	_sprite.position = Vector2(0.0, -4.0)
	_has_sprite = true
	add_child(_sprite)


func activate() -> void:
	if action_id.is_empty() or target_id.is_empty():
		return
	if EventBus != null:
		EventBus.interaction_requested.emit(action_id, target_id)


func _draw() -> void:
	if _highlighted:
		draw_arc(Vector2.ZERO, 12.0, 0.0, TAU, 24, Color("#FFD94D"), 1.5, true)
	if _has_sprite:
		return
	var base: Rect2 = Rect2(Vector2(-7.0, -5.0), Vector2(14.0, 10.0))
	draw_rect(base, Color("#24374B"))
	draw_rect(Rect2(Vector2(-6.0, -4.0), Vector2(12.0, 7.0)), Color("#8C9EAC"))
	match kind:
		"console":
			draw_rect(Rect2(Vector2(-4.0, -3.0), Vector2(8.0, 3.0)), Color("#68B8C4"))
			draw_rect(Rect2(Vector2(-2.0, 1.0), Vector2(4.0, 2.0)), Color("#34485E"))
		"bed":
			draw_rect(Rect2(Vector2(-5.0, -3.0), Vector2(10.0, 5.0)), Color("#526A83"))
			draw_rect(Rect2(Vector2(-4.0, -3.0), Vector2(3.0, 2.0)), Color("#E7F0FA"))
		"window":
			draw_rect(Rect2(Vector2(-6.0, -3.0), Vector2(12.0, 6.0)), Color("#17344C"))
			draw_rect(Rect2(Vector2(-4.0, -2.0), Vector2(8.0, 1.0)), Color("#68B8C4"))
		"shower":
			draw_rect(Rect2(Vector2(-4.0, -4.0), Vector2(8.0, 8.0)), Color("#5D9EA9"))
		"seat":
			draw_rect(Rect2(Vector2(-3.0, -4.0), Vector2(6.0, 8.0)), Color("#394F67"))
		"stove":
			draw_rect(Rect2(Vector2(-5.0, -3.0), Vector2(10.0, 5.0)), Color("#45586B"))
			draw_circle(Vector2.ZERO, 2.0, Color("#FFD94D"))
		_:
			draw_rect(Rect2(Vector2(-3.0, -2.0), Vector2(6.0, 4.0)), Color("#D8DDE1"))
