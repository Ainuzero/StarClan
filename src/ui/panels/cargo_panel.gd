class_name CargoPanel
extends Control
## Fullscreen landscape mobile Cargo Grid (8x6, 20px cells) & Crafting tab host.
## Implements tap-pick -> tap-place with Rotate toggle, green/red cell preview, FuzzyFinder filter, and Compact.

signal panel_closed

const CELL_SIZE: int = 20
const COL_BG := Color("#101C2B")
const COL_SURFACE := Color("#172638")
const COL_BORDER := Color("#435D78")
const COL_CELL_EMPTY := Color("#132030")
const COL_CELL_ITEM := Color("#233D58")
const COL_CELL_SELECTED := Color("#FFD94D")
const COL_PREVIEW_OK := Color("#39D98A")
const COL_PREVIEW_BAD := Color("#E85D5D")
const COL_TEAL := Color("#68B8C4")
const COL_TEXT := Color("#E7F0FA")

@onready var _tab_cargo_btn: Button = %TabCargoButton
@onready var _tab_craft_btn: Button = %TabCraftingButton
@onready var _close_btn: Button = %CloseCargoButton
@onready var _cells_label: Label = %CellsUsedLabel
@onready var _search_edit: LineEdit = %CargoSearchEdit
@onready var _compact_btn: Button = %CompactButton
@onready var _cargo_body: HBoxContainer = %CargoBody
@onready var _crafting_panel: CraftingPanel = %EmbeddedCraftingPanel
@onready var _item_list_box: VBoxContainer = %CargoItemListVBox
@onready var _grid_container: GridContainer = %CargoGridCells
@onready var _hint_label: Label = %CargoHintLabel
@onready var _tooltip: ItemTooltip = %CargoItemTooltip
@onready var _use_btn: Button = %BtnUseItem
@onready var _rotate_btn: Button = %BtnRotateItem
@onready var _move_btn: Button = %BtnMoveItem
@onready var _split_btn: Button = %BtnSplitItem
@onready var _discard_btn: Button = %BtnDiscardItem

var _cargo: CargoGrid = null
var _vitals: ShipVitals = null
var _stats: PlayerStats = null
var _selected_id: int = -1
var _move_mode: bool = false
var _move_rotated: bool = false
var _preview_cell: Vector2i = Vector2i(-1, -1)
var _filtered_ids: Array[int] = []
var _cell_buttons: Array[Button] = []
var _pause_pushed: bool = false


func _ready() -> void:
	_apply_panel_style()
	if _tab_cargo_btn != null:
		_tab_cargo_btn.pressed.connect(func() -> void: show_tab(false))
	if _tab_craft_btn != null:
		_tab_craft_btn.pressed.connect(func() -> void: show_tab(true))
	if _close_btn != null:
		_close_btn.pressed.connect(close_panel)
	if _search_edit != null:
		_search_edit.text_changed.connect(func(_t: String) -> void: refresh())
	if _compact_btn != null:
		_compact_btn.pressed.connect(_on_compact_pressed)
	if _use_btn != null:
		_use_btn.pressed.connect(_on_use_pressed)
	if _rotate_btn != null:
		_rotate_btn.pressed.connect(toggle_rotate)
	if _move_btn != null:
		_move_btn.pressed.connect(_on_move_toggle_pressed)
	if _split_btn != null:
		_split_btn.pressed.connect(_on_split_pressed)
	if _discard_btn != null:
		_discard_btn.pressed.connect(_on_discard_pressed)
	if _crafting_panel != null:
		_crafting_panel.crafted_successfully.connect(func(_rid: StringName, _q: int) -> void: refresh())

	bind_defaults_from_autoloads()


func _exit_tree() -> void:
	if _pause_pushed and TimeSystem != null:
		TimeSystem.pop_pause(&"panel")
		_pause_pushed = false


func bind_defaults_from_autoloads() -> void:
	if GameState == null:
		return
	var cargo_sys: CargoGrid = GameState.get_system(&"cargo") as CargoGrid
	var vitals_sys: ShipVitals = GameState.get_system(&"vitals") as ShipVitals
	var stats_sys: PlayerStats = GameState.get_system(&"player_stats") as PlayerStats
	if cargo_sys != null:
		bind_state(cargo_sys, vitals_sys, stats_sys)


func bind_state(p_cargo: CargoGrid, p_vitals: ShipVitals = null, p_stats: PlayerStats = null) -> void:
	_cargo = p_cargo
	_vitals = p_vitals
	_stats = p_stats
	_selected_id = -1
	_move_mode = false
	_build_grid_buttons()
	refresh()


func open_panel(open_crafting_tab: bool = false, station_filter: StringName = &"") -> void:
	visible = true
	if not _pause_pushed and TimeSystem != null:
		TimeSystem.push_pause(&"panel")
		_pause_pushed = true
	show_tab(open_crafting_tab)
	if open_crafting_tab and _crafting_panel != null and not station_filter.is_empty():
		_crafting_panel.set_station_filter(station_filter)
	refresh()


func close_panel() -> void:
	visible = false
	_move_mode = false
	if _pause_pushed and TimeSystem != null:
		TimeSystem.pop_pause(&"panel")
		_pause_pushed = false
	panel_closed.emit()


func show_tab(crafting_tab: bool) -> void:
	if _cargo_body != null:
		_cargo_body.visible = not crafting_tab
	if _crafting_panel != null:
		_crafting_panel.visible = crafting_tab
		if crafting_tab:
			_crafting_panel.refresh()


func set_search_query(q: String) -> void:
	if _search_edit != null:
		_search_edit.text = q
	refresh()


func get_filtered_placement_ids() -> Array[int]:
	return _filtered_ids.duplicate()


func select_placement(placement_id: int) -> void:
	if _cargo == null:
		return
	var p: Dictionary = _cargo.get_placement(placement_id)
	if p.is_empty():
		_selected_id = -1
		_move_mode = false
		_preview_cell = Vector2i(-1, -1)
	else:
		_selected_id = placement_id
		_move_rotated = bool(p.get("rotated", false))
	_refresh_selection_ui()
	_refresh_grid_visuals()


func enter_move_mode() -> void:
	if not _can_rearrange_grid() or _selected_id == -1 or _cargo == null:
		return
	var p: Dictionary = _cargo.get_placement(_selected_id)
	if p.is_empty():
		return
	_move_mode = true
	_move_rotated = bool(p.get("rotated", false))
	_preview_cell = Vector2i(int(p["x"]), int(p["y"]))
	_refresh_selection_ui()
	_refresh_grid_visuals()


func toggle_rotate() -> void:
	if not _can_rearrange_grid() or _cargo == null or _selected_id == -1:
		return
	var p: Dictionary = _cargo.get_placement(_selected_id)
	if p.is_empty():
		return
	if _move_mode:
		_move_rotated = not _move_rotated
		_refresh_grid_visuals()
		return
	var target_rot: bool = not bool(p.get("rotated", false))
	if _cargo.move(_selected_id, int(p["x"]), int(p["y"]), target_rot):
		_move_rotated = target_rot
		CargoRuntime.notify_mutated("rotate", p["item_id"] as StringName, 0)
		refresh()


func tap_cell(x: int, y: int) -> void:
	if _cargo == null:
		return
	if _move_mode and _selected_id != -1 and _can_rearrange_grid():
		_preview_cell = Vector2i(x, y)
		var p: Dictionary = _cargo.get_placement(_selected_id)
		if not p.is_empty():
			var ok: bool = _cargo.move(_selected_id, x, y, _move_rotated)
			if ok:
				_move_mode = false
				_preview_cell = Vector2i(-1, -1)
				CargoRuntime.notify_mutated("move", p["item_id"] as StringName, 0)
				refresh()
				return
		_refresh_grid_visuals()
		return

	var pid: int = _cargo.placement_at(x, y)
	if pid != -1:
		if pid == _selected_id and _can_rearrange_grid():
			enter_move_mode()
		else:
			select_placement(pid)


func refresh() -> void:
	if _cargo == null:
		return
	if _cells_label != null:
		_cells_label.text = _tr("ui.cargo.cells_used", "Sel: {0}/{1}", [_cargo.used_cells(), _cargo.total_cells()])

	_compute_filtered_placements()
	_rebuild_item_list()
	_refresh_selection_ui()
	_refresh_grid_visuals()
	if _crafting_panel != null and _crafting_panel.visible:
		_crafting_panel.refresh()


func _can_rearrange_grid() -> bool:
	var anywhere: bool = true
	if Settings != null:
		anywhere = bool(Settings.get_value(&"cargo_anywhere", true))
	if anywhere:
		return true
	if GameState != null:
		return GameState.current_room_id == &"storage"
	return true


func _compute_filtered_placements() -> void:
	_filtered_ids.clear()
	var list: Array[Dictionary] = _cargo.placements()
	var query: String = _search_edit.text if _search_edit != null else ""
	if query.strip_edges().is_empty():
		for p: Dictionary in list:
			_filtered_ids.append(int(p["id"]))
		return

	var targets: PackedStringArray = PackedStringArray()
	var all_ids: Array[int] = []
	for p: Dictionary in list:
		var item_id: StringName = p["item_id"] as StringName
		var def: ItemDef = _cargo.get_item_def(item_id)
		var label_str: String = String(item_id)
		var tags_str: String = ""
		if def != null:
			label_str = _tr(def.name_key, String(item_id))
			var t_parts: Array[String] = []
			for tg: StringName in def.tags:
				t_parts.append(String(tg))
			tags_str = " ".join(t_parts)
		targets.append("%s %s %s" % [label_str, String(item_id), tags_str])
		all_ids.append(int(p["id"]))

	var matched: Array[int] = FuzzyFinder.search(query, targets, targets.size())
	for idx: int in matched:
		if idx >= 0 and idx < all_ids.size():
			_filtered_ids.append(all_ids[idx])


func _rebuild_item_list() -> void:
	if _item_list_box == null:
		return
	for ch: Node in _item_list_box.get_children():
		ch.queue_free()

	for pid: int in _filtered_ids:
		var p: Dictionary = _cargo.get_placement(pid)
		if p.is_empty():
			continue
		var item_id: StringName = p["item_id"] as StringName
		var def: ItemDef = _cargo.get_item_def(item_id)
		var title: String = _tr(def.name_key, String(item_id)) if def != null else String(item_id)
		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(0, 36)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.text = "%s x%d" % [title, int(p["qty"])]
		if pid == _selected_id:
			btn.add_theme_color_override("font_color", COL_CELL_SELECTED)
		btn.pressed.connect(func() -> void:
			_move_mode = false
			select_placement(pid)
		)
		_item_list_box.add_child(btn)


func _build_grid_buttons() -> void:
	if _grid_container == null or _cargo == null:
		return
	for ch: Node in _grid_container.get_children():
		ch.queue_free()
	_cell_buttons.clear()

	_grid_container.columns = _cargo.width
	for cy: int in range(_cargo.height):
		for cx: int in range(_cargo.width):
			var btn: Button = Button.new()
			btn.custom_minimum_size = Vector2(CELL_SIZE, CELL_SIZE)
			btn.size_flags_horizontal = 0
			btn.size_flags_vertical = 0
			btn.text = ""
			btn.add_theme_font_size_override("font_size", 8)
			btn.pressed.connect(func() -> void: tap_cell(cx, cy))
			_grid_container.add_child(btn)
			_cell_buttons.append(btn)


func _refresh_grid_visuals() -> void:
	if _cargo == null or _cell_buttons.size() != _cargo.width * _cargo.height:
		return

	var preview_cells: Dictionary = {}
	var preview_ok: bool = false
	if _move_mode and _selected_id != -1 and _preview_cell.x >= 0 and _preview_cell.y >= 0:
		var sel_p: Dictionary = _cargo.get_placement(_selected_id)
		if not sel_p.is_empty():
			var sel_id_sn: StringName = sel_p["item_id"] as StringName
			var sel_def: ItemDef = _cargo.get_item_def(sel_id_sn)
			if sel_def != null:
				preview_ok = _cargo.can_place(sel_id_sn, _preview_cell.x, _preview_cell.y, _move_rotated, _selected_id)
				var dims: Vector2i = sel_def.size_for_rotation(_move_rotated and sel_def.is_rotatable())
				for dy: int in range(dims.y):
					for dx: int in range(dims.x):
						preview_cells[Vector2i(_preview_cell.x + dx, _preview_cell.y + dy)] = true

	for cy: int in range(_cargo.height):
		for cx: int in range(_cargo.width):
			var idx: int = cy * _cargo.width + cx
			var btn: Button = _cell_buttons[idx]
			var pid: int = _cargo.placement_at(cx, cy)
			var cell_col: Color = COL_CELL_EMPTY
			var border_col: Color = COL_BORDER
			var cell_text: String = ""

			if pid != -1:
				var p: Dictionary = _cargo.get_placement(pid)
				var dimmed: bool = not _filtered_ids.has(pid)
				cell_col = COL_CELL_ITEM if not dimmed else Color(0.11, 0.17, 0.24, 0.6)
				if pid == _selected_id:
					border_col = COL_CELL_SELECTED
				if int(p["x"]) == cx and int(p["y"]) == cy:
					cell_text = str(int(p["qty"]))

			if preview_cells.has(Vector2i(cx, cy)):
				cell_col = COL_PREVIEW_OK if preview_ok else COL_PREVIEW_BAD
				border_col = Color.WHITE

			var sb: StyleBoxFlat = StyleBoxFlat.new()
			sb.bg_color = cell_col
			sb.border_color = border_col
			sb.set_border_width_all(1)
			btn.add_theme_stylebox_override("normal", sb)
			btn.add_theme_stylebox_override("hover", sb)
			btn.add_theme_stylebox_override("pressed", sb)
			btn.text = cell_text


func _refresh_selection_ui() -> void:
	var rearrange: bool = _can_rearrange_grid()
	if _compact_btn != null:
		_compact_btn.disabled = not rearrange

	if _hint_label != null:
		if not rearrange:
			_hint_label.text = _tr("ui.cargo.storage_only_hint", "Pindah hanya di Storage.")
		elif _move_mode:
			_hint_label.text = _tr("ui.cargo.move_hint", "Ketuk sel tujuan (Hijau/Merah).")
		else:
			_hint_label.text = ""

	if _cargo == null or _selected_id == -1:
		if _tooltip != null:
			_tooltip.clear_item()
		_set_action_buttons_enabled(false, false, false, false, false)
		return

	var p: Dictionary = _cargo.get_placement(_selected_id)
	if p.is_empty():
		_selected_id = -1
		if _tooltip != null:
			_tooltip.clear_item()
		_set_action_buttons_enabled(false, false, false, false, false)
		return

	var def: ItemDef = _cargo.get_item_def(p["item_id"] as StringName)
	if _tooltip != null:
		_tooltip.show_item(def, int(p["qty"]), bool(p["rotated"]), float(p.get("quality_mult", 1.0)))

	var can_use: bool = def != null and not def.use.is_empty()
	var can_rotate: bool = rearrange and def != null and def.is_rotatable()
	var can_split: bool = rearrange and int(p["qty"]) > 1
	if _move_btn != null:
		_move_btn.text = _tr("ui.cargo.cancel_move", "Batal") if _move_mode else _tr("ui.cargo.move", "Pindah")
	_set_action_buttons_enabled(can_use, can_rotate, rearrange, can_split, true)


func _set_action_buttons_enabled(u: bool, r: bool, m: bool, s: bool, d: bool) -> void:
	if _use_btn != null:
		_use_btn.disabled = not u
	if _rotate_btn != null:
		_rotate_btn.disabled = not r
	if _move_btn != null:
		_move_btn.disabled = not m
	if _split_btn != null:
		_split_btn.disabled = not s
	if _discard_btn != null:
		_discard_btn.disabled = not d


func _on_compact_pressed() -> void:
	if not _can_rearrange_grid() or _cargo == null:
		return
	_move_mode = false
	_cargo.compact()
	CargoRuntime.notify_mutated("compact")
	refresh()


func _on_use_pressed() -> void:
	if _cargo == null or _selected_id == -1:
		return
	var res: Dictionary = CargoRuntime.use_placement(_cargo, _selected_id, _vitals, _stats)
	if bool(res.get("ok", false)):
		_move_mode = false
		refresh()


func _on_move_toggle_pressed() -> void:
	if _move_mode:
		_move_mode = false
		_preview_cell = Vector2i(-1, -1)
		_refresh_selection_ui()
		_refresh_grid_visuals()
	else:
		enter_move_mode()


func _on_split_pressed() -> void:
	if not _can_rearrange_grid() or _cargo == null or _selected_id == -1:
		return
	var p: Dictionary = _cargo.get_placement(_selected_id)
	if p.is_empty():
		return
	var q: int = int(p["qty"])
	if q <= 1:
		return
	var split_amt: int = maxi(1, q / 2)
	var new_id: int = _cargo.split_stack(_selected_id, split_amt)
	if new_id != -1:
		CargoRuntime.notify_mutated("split", p["item_id"] as StringName, split_amt)
		refresh()


func _on_discard_pressed() -> void:
	if _cargo == null or _selected_id == -1:
		return
	var p: Dictionary = _cargo.get_placement(_selected_id)
	if p.is_empty():
		return
	var discarded: int = _cargo.discard(_selected_id, 1)
	if discarded > 0:
		CargoRuntime.notify_mutated("discard", p["item_id"] as StringName, -discarded)
		refresh()


func _apply_panel_style() -> void:
	var root_box: StyleBoxFlat = StyleBoxFlat.new()
	root_box.bg_color = Color(COL_BG.r, COL_BG.g, COL_BG.b, 0.96)
	root_box.border_color = COL_TEAL
	root_box.set_border_width_all(2)
	root_box.set_content_margin_all(8)
	if has_node("%CargoFrame"):
		get_node("%CargoFrame").add_theme_stylebox_override("panel", root_box)


func _tr(key: String, fallback: String, args: Array = []) -> String:
	if Loc != null:
		var res: String = Loc.t(key, args)
		if not res.begins_with("!"):
			return res
	var out: String = fallback
	for i: int in range(args.size()):
		out = out.replace("{%d}" % i, str(args[i]))
	return out
