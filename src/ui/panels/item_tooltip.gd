class_name ItemTooltip
extends PanelContainer
## Reusable detail card for displaying item metadata, DSL effects, quality bonus, and tags.

const COL_BG := Color("#172638")
const COL_BORDER := Color("#435D78")
const COL_TEAL := Color("#68B8C4")
const COL_GOLD := Color("#FFD94D")
const COL_TEXT := Color("#E7F0FA")
const COL_MUTED := Color("#8FA3B8")

@onready var _icon_rect: TextureRect = %TooltipIcon
@onready var _title_label: Label = %TooltipTitle
@onready var _meta_label: Label = %TooltipMeta
@onready var _desc_label: Label = %TooltipDesc
@onready var _effects_label: Label = %TooltipEffects
@onready var _tags_label: Label = %TooltipTags

var _icon_cache: Dictionary = {}


func _ready() -> void:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = COL_BG
	box.border_color = COL_BORDER
	box.set_border_width_all(2)
	box.set_corner_radius_all(4)
	box.set_content_margin_all(6)
	add_theme_stylebox_override("panel", box)
	clear_item()


func clear_item() -> void:
	if _icon_rect != null:
		_icon_rect.texture = null
	if _title_label != null:
		_title_label.text = _tr("ui.cargo.empty_selection", "Ketuk item untuk melihat detail.")
	if _meta_label != null:
		_meta_label.text = ""
	if _desc_label != null:
		_desc_label.text = ""
	if _effects_label != null:
		_effects_label.text = ""
	if _tags_label != null:
		_tags_label.text = ""


func show_item(def: ItemDef, qty: int = 1, rotated: bool = false, quality_mult: float = 1.0) -> void:
	if def == null:
		clear_item()
		return

	var dims: Vector2i = def.size_for_rotation(rotated and def.is_rotatable())
	if _title_label != null:
		_title_label.text = _tr(def.name_key, String(def.id))
		_title_label.add_theme_color_override("font_color", COL_GOLD if def.rarity >= 4 else COL_TEXT)

	if _meta_label != null:
		var cat_label: String = _tr("ui.category.%s" % String(def.category), String(def.category))
		var size_line: String = _tr("ui.cargo.size_fmt", "%dx%d | %d/%d", [dims.x, dims.y, qty, def.stack_max])
		var price_line: String = _tr("ui.cargo.price_fmt", "%d Cr | R%d", [def.base_price, def.rarity])
		_meta_label.text = "%s\n%s\n%s" % [cat_label, size_line, price_line]

	if _desc_label != null:
		_desc_label.text = _tr(def.desc_key, "")

	if _effects_label != null:
		var eff_lines: Array[String] = []
		if not def.use.is_empty():
			eff_lines.append("Efek: %s" % ", ".join(def.use))
		if quality_mult > 1.01:
			var pct: int = int(round((quality_mult - 1.0) * 100.0))
			eff_lines.append(_tr("ui.cargo.quality_bonus", "+%d%%", [pct]))
		_effects_label.text = "\n".join(eff_lines)
		_effects_label.add_theme_color_override("font_color", COL_TEAL)

	if _tags_label != null:
		var t_strs: Array[String] = []
		for tg: StringName in def.tags:
			t_strs.append("#%s" % String(tg))
		_tags_label.text = " ".join(t_strs)
		_tags_label.add_theme_color_override("font_color", COL_MUTED)

	if _icon_rect != null:
		_icon_rect.texture = _load_icon_texture(def)


func _load_icon_texture(def: ItemDef) -> Texture2D:
	var key: String = String(def.id)
	if _icon_cache.has(key):
		return _icon_cache[key] as Texture2D
	var path: String = "res://assets/art/icons/item_%s.png" % key
	if ResourceLoader.exists(path):
		var tex: Texture2D = load(path) as Texture2D
		_icon_cache[key] = tex
		return tex
	return null


func _tr(key: String, fallback: String, args: Array = []) -> String:
	if Engine.has_singleton("Loc") or (Loc != null):
		var res: String = Loc.t(key, args)
		if not res.begins_with("!"):
			return res
	var out: String = fallback
	for i: int in range(args.size()):
		out = out.replace("{%d}" % i, str(args[i]))
	return out
