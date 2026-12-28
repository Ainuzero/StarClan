class_name CraftingPanel
extends Control
## Station-filtered fuzzy-searchable crafting & cooking UI supporting batch crafting (1..99).

signal crafted_successfully(recipe_id: StringName, qty: int)

const COL_BG := Color("#101C2B")
const COL_PANEL := Color("#172638")
const COL_BORDER := Color("#435D78")
const COL_GREEN := Color("#5CE08C")
const COL_RED := Color("#E85D5D")
const COL_GOLD := Color("#FFD94D")
const COL_TEXT := Color("#E7F0FA")
const COL_MUTED := Color("#8FA3B8")

@onready var _search_edit: LineEdit = %CraftSearchEdit
@onready var _station_all_btn: Button = %StationAllBtn
@onready var _station_kompor_btn: Button = %StationKomporBtn
@onready var _station_mesin_btn: Button = %StationMesinBtn
@onready var _station_fab_btn: Button = %StationFabBtn
@onready var _station_upgrade_btn: Button = %StationUpgradeBtn
@onready var _recipe_list: VBoxContainer = %RecipeListVBox
@onready var _detail_title: Label = %CraftDetailTitle
@onready var _detail_meta: Label = %CraftDetailMeta
@onready var _inputs_box: VBoxContainer = %CraftInputsVBox
@onready var _outputs_label: Label = %CraftOutputsLabel
@onready var _reason_label: Label = %CraftReasonLabel
@onready var _qty_minus_btn: Button = %QtyMinusBtn
@onready var _qty_label: Label = %QtyValueLabel
@onready var _qty_plus_btn: Button = %QtyPlusBtn
@onready var _craft_btn: Button = %DoCraftBtn

var _cargo: CargoGrid = null
var _stats: PlayerStats = null
var _flags: FlagStore = null
var _crafting: CraftingService = null
var _item_defs: Dictionary = {}
var _loc_names: Dictionary = {}

var _active_station: StringName = &""
var _selected_recipe: StringName = &""
var _batch_qty: int = 1
var _stamina_per_craft: int = 2
var _visible_recipes: Array[StringName] = []


func _ready() -> void:
	_apply_styles()
	if _search_edit != null:
		_search_edit.text_changed.connect(_on_search_changed)
	if _station_all_btn != null:
		_station_all_btn.pressed.connect(func() -> void: set_station_filter(&""))
	if _station_kompor_btn != null:
		_station_kompor_btn.pressed.connect(func() -> void: set_station_filter(&"kompor"))
	if _station_mesin_btn != null:
		_station_mesin_btn.pressed.connect(func() -> void: set_station_filter(&"bangku_mesin"))
	if _station_fab_btn != null:
		_station_fab_btn.pressed.connect(func() -> void: set_station_filter(&"fabricator_base"))
	if _station_upgrade_btn != null:
		_station_upgrade_btn.pressed.connect(func() -> void: set_station_filter(&"bangku_upgrade"))
	if _qty_minus_btn != null:
		_qty_minus_btn.pressed.connect(func() -> void: _set_batch_qty(_batch_qty - 1))
	if _qty_plus_btn != null:
		_qty_plus_btn.pressed.connect(func() -> void: _set_batch_qty(_batch_qty + 1))
	if _craft_btn != null:
		_craft_btn.pressed.connect(_on_craft_pressed)

	bind_defaults_from_autoloads()


func bind_defaults_from_autoloads() -> void:
	if GameState == null or DataDB == null:
		return
	var cargo_sys: CargoGrid = GameState.get_system(&"cargo") as CargoGrid
	var stats_sys: PlayerStats = GameState.get_system(&"player_stats") as PlayerStats
	var flags_sys: FlagStore = GameState.get_system(&"flags") as FlagStore
	var craft_cfg: Dictionary = DataDB.balance(&"crafting", {}) as Dictionary
	var service: CraftingService = CraftingService.new(
		DataDB.table(&"recipes"),
		DataDB.table(&"items"),
		craft_cfg
	)
	bind_state(cargo_sys, stats_sys, flags_sys, service, DataDB.table(&"items"), craft_cfg)


func bind_state(
	p_cargo: CargoGrid,
	p_stats: PlayerStats,
	p_flags: FlagStore,
	p_crafting: CraftingService,
	p_items: Dictionary,
	p_craft_cfg: Dictionary = {}
) -> void:
	_cargo = p_cargo
	_stats = p_stats
	_flags = p_flags
	_crafting = p_crafting
	_item_defs = ItemDef.load_catalog(p_items)
	_stamina_per_craft = maxi(0, int(p_craft_cfg.get("stamina_per_craft", 2)))
	_rebuild_loc_names()
	refresh()


func set_station_filter(station: StringName) -> void:
	_active_station = station
	_batch_qty = 1
	refresh()


func set_search_query(q: String) -> void:
	if _search_edit != null:
		_search_edit.text = q
	refresh()


func get_visible_recipes() -> Array[StringName]:
	return _visible_recipes.duplicate()


func refresh() -> void:
	if _crafting == null:
		return
	var query: String = _search_edit.text if _search_edit != null else ""
	_visible_recipes = _crafting.search(query, _active_station, _loc_names, 50)
	_rebuild_recipe_list()

	if _selected_recipe.is_empty() or not _visible_recipes.has(_selected_recipe):
		_selected_recipe = _visible_recipes[0] if not _visible_recipes.is_empty() else &""
	_refresh_detail()


func _on_search_changed(_new_text: String) -> void:
	refresh()


func _set_batch_qty(next_qty: int) -> void:
	_batch_qty = clampi(next_qty, 1, 99)
	_refresh_detail()


func _on_craft_pressed() -> void:
	if _crafting == null or _cargo == null or _selected_recipe.is_empty():
		return
	var stamina_cost: float = float(_stamina_per_craft * _batch_qty)
	if _stats != null and _stats.get_stat(&"stamina") < stamina_cost:
		if _reason_label != null:
			_reason_label.text = _tr("ui.event.low_stamina", "Stamina tidak cukup.")
			_reason_label.add_theme_color_override("font_color", COL_RED)
		return

	var res: Dictionary = _crafting.craft(
		_selected_recipe,
		_cargo,
		_stats,
		_flags,
		_active_station,
		_batch_qty,
		not _active_station.is_empty()
	)
	if not bool(res.get("ok", false)):
		_refresh_detail()
		return

	if _stats != null and stamina_cost > 0.0:
		_stats.spend_stamina(stamina_cost)
	var mins: int = int(res.get("minutes", 0))
	if TimeSystem != null and mins > 0:
		TimeSystem.advance_minutes(mins)
	if EventBus != null:
		EventBus.item_crafted.emit(_selected_recipe, _batch_qty)
		EventBus.cargo_changed.emit({"op": "craft", "recipe": String(_selected_recipe), "qty": _batch_qty})

	crafted_successfully.emit(_selected_recipe, _batch_qty)
	refresh()


func _rebuild_recipe_list() -> void:
	if _recipe_list == null:
		return
	for child: Node in _recipe_list.get_children():
		child.queue_free()

	for rid: StringName in _visible_recipes:
		var r: RecipeDef = _crafting.get_recipe(rid)
		if r == null:
			continue
		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(0, 36)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.text = _tr(r.name_key, String(rid))
		var check: Dictionary = _crafting.can_craft(rid, _cargo, _stats, _flags, _active_station, 1, not _active_station.is_empty())
		var can_make: bool = bool(check.get("ok", false))
		btn.add_theme_color_override("font_color", COL_GREEN if can_make else COL_TEXT)
		btn.pressed.connect(func() -> void:
			_selected_recipe = rid
			_batch_qty = 1
			_refresh_detail()
		)
		_recipe_list.add_child(btn)


func _refresh_detail() -> void:
	if _qty_label != null:
		_qty_label.text = "%dx" % _batch_qty
	if _craft_btn != null:
		_craft_btn.text = _tr("ui.crafting.craft_btn", "Buat ({0}x)", [_batch_qty])

	if _selected_recipe.is_empty() or _crafting == null:
		if _detail_title != null:
			_detail_title.text = "-"
		if _craft_btn != null:
			_craft_btn.disabled = true
		return

	var r: RecipeDef = _crafting.get_recipe(_selected_recipe)
	if r == null:
		return
	if _detail_title != null:
		_detail_title.text = _tr(r.name_key, String(r.id))
	if _detail_meta != null:
		var st_name: String = _tr("ui.station.%s" % String(r.station), String(r.station))
		var sk_name: String = _tr("ui.skill.%s" % String(r.skill_name), String(r.skill_name))
		_detail_meta.text = "%s | %s Lv.%d | %d mnt | %d Stamina" % [
			st_name, sk_name, r.skill_level, r.minutes * _batch_qty, _stamina_per_craft * _batch_qty
		]

	if _inputs_box != null:
		for ch: Node in _inputs_box.get_children():
			ch.queue_free()
		for inp: Dictionary in r.inputs:
			var iid: StringName = inp["item"] as StringName
			var need: int = int(inp["qty"]) * _batch_qty
			var have: int = _cargo.count(iid) if _cargo != null else 0
			var lbl: Label = Label.new()
			lbl.add_theme_font_size_override("font_size", 9)
			var iname: String = _item_title(iid)
			lbl.text = "%s: %d / %d" % [iname, have, need]
			lbl.add_theme_color_override("font_color", COL_GREEN if have >= need else COL_RED)
			_inputs_box.add_child(lbl)

	if _outputs_label != null:
		var outs: Array[String] = []
		for out_e: Dictionary in r.outputs:
			var oid: StringName = out_e["item"] as StringName
			outs.append("%s x%d" % [_item_title(oid), int(out_e["qty"]) * _batch_qty])
		_outputs_label.text = "Hasil: %s" % ", ".join(outs)

	var check: Dictionary = _crafting.can_craft(
		_selected_recipe, _cargo, _stats, _flags, _active_station, _batch_qty, not _active_station.is_empty()
	)
	var ok_craft: bool = bool(check.get("ok", false))
	var reason_sn: StringName = check.get("reason", &"ok") as StringName
	var stamina_ok: bool = _stats == null or _stats.get_stat(&"stamina") >= float(_stamina_per_craft * _batch_qty)
	if _craft_btn != null:
		_craft_btn.disabled = not (ok_craft and stamina_ok)
	if _reason_label != null:
		if not stamina_ok and ok_craft:
			_reason_label.text = _tr("ui.event.low_stamina", "Stamina rendah")
			_reason_label.add_theme_color_override("font_color", COL_RED)
		else:
			_reason_label.text = _tr("ui.crafting.reason.%s" % String(reason_sn), String(reason_sn))
			_reason_label.add_theme_color_override("font_color", COL_GREEN if ok_craft else COL_RED)


func _rebuild_loc_names() -> void:
	_loc_names.clear()
	if _crafting == null:
		return
	for rid: StringName in _crafting.recipe_ids():
		var r: RecipeDef = _crafting.get_recipe(rid)
		if r != null:
			_loc_names[r.name_key] = _tr(r.name_key, String(rid))
	for iid_v: Variant in _item_defs.keys():
		var def: ItemDef = _item_defs[iid_v] as ItemDef
		_loc_names[def.name_key] = _tr(def.name_key, String(def.id))


func _item_title(item_id: StringName) -> String:
	if _item_defs.has(item_id):
		var def: ItemDef = _item_defs[item_id] as ItemDef
		return _tr(def.name_key, String(item_id))
	return String(item_id)


func _apply_styles() -> void:
	var bg_box: StyleBoxFlat = StyleBoxFlat.new()
	bg_box.bg_color = COL_PANEL
	bg_box.border_color = COL_BORDER
	bg_box.set_border_width_all(1)
	bg_box.set_content_margin_all(6)


func _tr(key: String, fallback: String, args: Array = []) -> String:
	if Loc != null:
		var res: String = Loc.t(key, args)
		if not res.begins_with("!"):
			return res
	var out: String = fallback
	for i: int in range(args.size()):
		out = out.replace("{%d}" % i, str(args[i]))
	return out
