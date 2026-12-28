class_name StarMapPanel
extends Control
## Fullscreen landscape interactive star map (pan, pinch-zoom, tap-select, warp jump).

signal panel_closed
signal jump_finished(system_id: StringName)

const COL_BG := Color("#0B131E")
const COL_LANE_DEFAULT := Color("#23364A")
const COL_LANE_ACTIVE := Color("#4D749B")
const COL_LANE_NEIGHBOR := Color("#68B8C4")
const COL_SELECTED := Color("#FFD94D")
const COL_SHIP := Color("#39D98A")
const COL_FOG := Color(0.25, 0.35, 0.45, 0.4)

@onready var _close_btn: Button = %CloseButton
@onready var _recenter_btn: Button = %RecenterButton
@onready var _current_sys_btn: Button = %CurrentSysButton
@onready var _search_edit: LineEdit = %SearchEdit
@onready var _canvas: Control = %MapCanvas

# System card elements
@onready var _card_panel: PanelContainer = %SystemCard
@onready var _card_title: Label = %CardTitle
@onready var _card_class: Label = %CardClass
@onready var _card_faction: Label = %CardFaction
@onready var _card_planets: Label = %CardPlanets
@onready var _card_station: Label = %CardStation
@onready var _card_cost: Label = %CardCost
@onready var _jump_btn: Button = %JumpButton

var _galaxy: GalaxyData = null
var _nav: NavState = null
var _vitals: ShipVitals = null
var _selected_id: StringName = &""
var _view_offset: Vector2 = Vector2.ZERO
var _zoom: float = 1.0
var _pause_pushed: bool = false

# Touch & gesture tracking
var _touches: Dictionary = {} # index -> Vector2
var _drag_start_pos: Vector2 = Vector2.ZERO
var _is_dragging: bool = false
var _initial_pinch_dist: float = 0.0
var _initial_pinch_zoom: float = 1.0

# Warp jump animation
var _jumping: bool = false
var _warp_progress: float = 0.0
var _target_jump_id: StringName = &""


func _ready() -> void:
	if _close_btn != null:
		_close_btn.pressed.connect(close_panel)
	if _recenter_btn != null:
		_recenter_btn.pressed.connect(recenter_on_ship)
	if _current_sys_btn != null:
		_current_sys_btn.pressed.connect(open_current_system_panel)
	if _search_edit != null:
		_search_edit.text_changed.connect(_on_search_text_changed)
	if _jump_btn != null:
		_jump_btn.pressed.connect(_on_jump_pressed)
	if _canvas != null:
		_canvas.draw.connect(_on_canvas_draw)
		_canvas.gui_input.connect(_on_canvas_gui_input)

	bind_defaults_from_autoloads()
	recenter_on_ship()


func _exit_tree() -> void:
	if _pause_pushed and TimeSystem != null:
		TimeSystem.pop_pause(&"panel")
		_pause_pushed = false


func bind_defaults_from_autoloads() -> void:
	if GameState != null:
		var g_sys: GalaxyData = GameState.get_system(&"galaxy") as GalaxyData
		var n_sys: NavState = GameState.get_system(&"nav") as NavState
		var v_sys: ShipVitals = GameState.get_system(&"vitals") as ShipVitals
		bind_state(g_sys, n_sys, v_sys)


func bind_state(p_galaxy: GalaxyData, p_nav: NavState, p_vitals: ShipVitals = null) -> void:
	_galaxy = p_galaxy
	_nav = p_nav
	_vitals = p_vitals
	if _nav != null and _selected_id.is_empty():
		_selected_id = _nav.current_system
	refresh_ui()


func open_panel() -> void:
	visible = true
	if not _pause_pushed and TimeSystem != null:
		TimeSystem.push_pause(&"panel")
		_pause_pushed = true
	bind_defaults_from_autoloads()
	recenter_on_ship()
	refresh_ui()


func close_panel() -> void:
	visible = false
	if _pause_pushed and TimeSystem != null:
		TimeSystem.pop_pause(&"panel")
		_pause_pushed = false
	panel_closed.emit()


func recenter_on_ship() -> void:
	if _nav == null or _galaxy == null:
		_view_offset = size * 0.5
		_queue_redraw()
		return
	var curr_sys: StarSystemData = _galaxy.system(_nav.current_system)
	if curr_sys != null:
		_view_offset = (size * 0.5) - curr_sys.pos * _zoom
	_queue_redraw()


func select_system(sid: StringName) -> void:
	_selected_id = sid
	refresh_ui()
	_queue_redraw()


func refresh_ui() -> void:
	if _galaxy == null or _nav == null:
		if _card_panel != null:
			_card_panel.visible = false
		return

	if _selected_id.is_empty():
		_selected_id = _nav.current_system

	var s: StarSystemData = _galaxy.system(_selected_id)
	if s == null:
		if _card_panel != null:
			_card_panel.visible = false
		return

	if _card_panel != null:
		_card_panel.visible = true

	var is_vis: bool = _nav.is_visible(_selected_id, _galaxy)
	var is_curr: bool = (_selected_id == _nav.current_system)
	var title_str: String = s.name if is_vis else "???"
	if is_curr:
		title_str += " (Saber)"

	if _card_title != null:
		_card_title.text = title_str
	if _card_class != null:
		_card_class.text = "Kelas: %s" % (s.star_class if is_vis else "?")
	if _card_faction != null:
		var fac_text: String = "Bebas"
		if not s.owner_faction.is_empty() and Loc != null:
			fac_text = Loc.t("faction." + String(s.owner_faction).replace("faksi_", ""), [])
		_card_faction.text = "Faksi: %s" % (fac_text if is_vis else "?")
	if _card_planets != null:
		_card_planets.text = "Planet: %d" % s.planets.size() if is_vis else "Planet: ?"
	if _card_station != null:
		var st_info: String = "Ada" if s.has_station else "-"
		if is_vis and not s.anomaly.is_empty():
			st_info += " | Anomali: %s" % String(s.anomaly)
		_card_station.text = "Stasiun: %s" % (st_info if is_vis else "?")

	# Calculate travel plan
	if is_curr:
		if _card_cost != null:
			_card_cost.text = "Kapal berada di sistem ini."
		if _jump_btn != null:
			_jump_btn.text = "Sistem Ini"
			_jump_btn.disabled = false
	else:
		var plan_res: Dictionary = TravelService.plan(_galaxy, _nav, _selected_id, _vitals, 1)
		var ok: bool = bool(plan_res.get("ok", false))
		var f_cost: float = float(plan_res.get("fuel", 0.0))
		var o_cost: float = float(plan_res.get("oxygen", 0.0))
		var mins: int = int(plan_res.get("minutes", 0))

		if _card_cost != null:
			if plan_res.get("reason") == &"not_neighbor":
				_card_cost.text = "Bukan rute hiperruang langsung!"
			else:
				_card_cost.text = "Biaya: %.1f Fuel, %.1f O2 (%d mnt)" % [f_cost, o_cost, mins]

		if _jump_btn != null:
			_jump_btn.disabled = not ok or _jumping
			if ok:
				_jump_btn.text = "Lompat Hiperruang"
			else:
				match plan_res.get("reason"):
					&"not_neighbor":
						_jump_btn.text = "Terlalu Jauh"
					&"insufficient_fuel":
						_jump_btn.text = "Fuel Kurang (Pity)"
					&"insufficient_oxygen":
						_jump_btn.text = "O2 Kurang"
					_:
						_jump_btn.text = "Tidak Bisa Lompat"


func open_current_system_panel() -> void:
	if _nav == null or _galaxy == null:
		return
	var s_res: PackedScene = load("res://scenes/ui/system_panel.tscn") as PackedScene
	if s_res == null:
		return
	var panel: SystemPanel = s_res.instantiate() as SystemPanel
	add_child(panel)
	panel.open_system(_nav.current_system)
	panel.panel_closed.connect(func() -> void: panel.queue_free())


func _on_jump_pressed() -> void:
	if _jumping or _nav == null or _galaxy == null:
		return
	if _selected_id == _nav.current_system:
		open_current_system_panel()
		return

	_jumping = true
	_target_jump_id = _selected_id
	_warp_progress = 0.0
	refresh_ui()

	# Start 1-second warp jump tween animation
	var tw: Tween = create_tween()
	tw.tween_method(func(v: float) -> void:
		_warp_progress = v
		_queue_redraw()
	, 0.0, 1.0, 1.0)
	tw.tween_callback(_finish_jump)


func _finish_jump() -> void:
	_jumping = false
	_warp_progress = 0.0
	var res: Dictionary = TravelService.jump(_galaxy, _nav, _vitals, _target_jump_id, 1)
	if bool(res.get("ok", false)):
		_selected_id = _target_jump_id
		recenter_on_ship()
		refresh_ui()
		_queue_redraw()
		jump_finished.emit(_target_jump_id)
		open_current_system_panel()
	else:
		refresh_ui()
		_queue_redraw()


func _on_search_text_changed(query: String) -> void:
	if query.strip_edges().is_empty() or _galaxy == null or _nav == null:
		return
	var candidates: PackedStringArray = PackedStringArray()
	var cand_ids: Array[StringName] = []
	for s_node: StarSystemData in _galaxy.all_systems():
		if _nav.is_visible(s_node.id, _galaxy):
			candidates.append(s_node.name)
			cand_ids.append(s_node.id)

	var matches: Array[int] = FuzzyFinder.search(query, candidates, 1)
	if not matches.is_empty():
		var idx: int = matches[0]
		if idx >= 0 and idx < cand_ids.size():
			select_system(cand_ids[idx])


func _on_canvas_gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			_touches[st.index] = st.position
			if _touches.size() == 1:
				_drag_start_pos = st.position
				_is_dragging = false
			elif _touches.size() == 2:
				var p0: Vector2 = _touches[0]
				var p1: Vector2 = _touches[1]
				_initial_pinch_dist = maxf(1.0, p0.distance_to(p1))
				_initial_pinch_zoom = _zoom
		else:
			if _touches.has(st.index):
				_touches.erase(st.index)
			if _touches.is_empty():
				if not _is_dragging:
					_handle_tap(st.position)
				_is_dragging = false

	elif event is InputEventScreenDrag:
		var sd: InputEventScreenDrag = event as InputEventScreenDrag
		_touches[sd.index] = sd.position
		if _touches.size() == 1:
			if sd.position.distance_to(_drag_start_pos) > 8.0:
				_is_dragging = true
			_view_offset += sd.relative
			_queue_redraw()
		elif _touches.size() >= 2:
			_is_dragging = true
			var p0: Vector2 = _touches[0]
			var p1: Vector2 = _touches[1]
			var dist: float = maxf(1.0, p0.distance_to(p1))
			var ratio: float = dist / _initial_pinch_dist
			_zoom = clampf(_initial_pinch_zoom * ratio, 0.5, 3.0)
			_queue_redraw()

	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_zoom = clampf(_zoom * 1.15, 0.5, 3.0)
			_queue_redraw()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_zoom = clampf(_zoom * 0.85, 0.5, 3.0)
			_queue_redraw()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_drag_start_pos = mb.position
				_is_dragging = false
			else:
				if not _is_dragging:
					_handle_tap(mb.position)
				_is_dragging = false

	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		if (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			if mm.position.distance_to(_drag_start_pos) > 6.0:
				_is_dragging = true
			_view_offset += mm.relative
			_queue_redraw()


func _handle_tap(screen_pos: Vector2) -> void:
	if _galaxy == null:
		return
	var map_pos: Vector2 = (screen_pos - _view_offset) / _zoom
	var best_sid: StringName = &""
	var best_d: float = 24.0 / _zoom # hit radius
	for s_node: StarSystemData in _galaxy.all_systems():
		var d: float = s_node.pos.distance_to(map_pos)
		if d < best_d:
			best_d = d
			best_sid = s_node.id
	if not best_sid.is_empty():
		select_system(best_sid)


func _on_canvas_draw() -> void:
	if _canvas == null or _galaxy == null:
		return

	# Background fill
	_canvas.draw_rect(Rect2(Vector2.ZERO, size), COL_BG)

	# 1. Draw hyperlanes
	for l_pair: Variant in _galaxy.lanes:
		var lp: Array = l_pair as Array
		if lp.size() < 2:
			continue
		var a_id: StringName = lp[0] as StringName
		var b_id: StringName = lp[1] as StringName
		var a_sys: StarSystemData = _galaxy.system(a_id)
		var b_sys: StarSystemData = _galaxy.system(b_id)
		if a_sys == null or b_sys == null:
			continue

		var p_a: Vector2 = a_sys.pos * _zoom + _view_offset
		var p_b: Vector2 = b_sys.pos * _zoom + _view_offset

		var is_current_lane: bool = false
		if _nav != null and (_nav.current_system == a_id or _nav.current_system == b_id):
			is_current_lane = true

		var col: Color = COL_LANE_NEIGHBOR if is_current_lane else COL_LANE_DEFAULT
		var width: float = 1.5 if is_current_lane else 1.0
		_canvas.draw_line(p_a, p_b, col, width)

	# 2. Draw star systems
	var neighbors_of_curr: Array[StringName] = []
	if _nav != null:
		neighbors_of_curr = _galaxy.neighbors(_nav.current_system)

	var default_font: Font = ThemeDB.fallback_font
	var font_sz: int = maxi(7, int(9 * _zoom))

	for s_node: StarSystemData in _galaxy.all_systems():
		var pt: Vector2 = s_node.pos * _zoom + _view_offset
		if pt.x < -40 or pt.y < -40 or pt.x > size.x + 40 or pt.y > size.y + 40:
			continue

		var is_vis: bool = (_nav != null and _nav.is_visible(s_node.id, _galaxy))
		var star_col: Color = _star_color(s_node.star_class) if is_vis else COL_FOG
		var radius: float = (3.5 + _star_radius_bonus(s_node.star_class)) * _zoom

		# Faction aura if visible
		if is_vis and not s_node.owner_faction.is_empty():
			var fac_col: Color = _faction_color(s_node.owner_faction)
			fac_col.a = 0.25
			_canvas.draw_circle(pt, radius + 5.0 * _zoom, fac_col)

		# Star circle
		_canvas.draw_circle(pt, radius, star_col)

		# Highlight current ship system
		if _nav != null and s_node.id == _nav.current_system:
			_canvas.draw_arc(pt, radius + 4.0 * _zoom, 0, TAU, 16, COL_SHIP, 2.0)

		# Selection ring
		if s_node.id == _selected_id:
			_canvas.draw_arc(pt, radius + 6.0 * _zoom, 0, TAU, 16, COL_SELECTED, 1.5)

		# Text label
		if _zoom >= 0.7 or s_node.id == _selected_id or s_node.id == _nav.current_system:
			var txt: String = s_node.name if is_vis else "?"
			var t_col: Color = Color.WHITE if is_vis else Color(0.6, 0.6, 0.6, 0.6)
			_canvas.draw_string(default_font, pt + Vector2(-16 * _zoom, radius + 10 * _zoom), txt, HORIZONTAL_ALIGNMENT_CENTER, -1, font_sz, t_col)

	# 3. Warp jump animation overlay
	if _jumping:
		var flash_col: Color = Color(0.8, 0.9, 1.0, sin(_warp_progress * PI) * 0.75)
		_canvas.draw_rect(Rect2(Vector2.ZERO, size), flash_col)


func _queue_redraw() -> void:
	if _canvas != null:
		_canvas.queue_redraw()


func _star_color(s_class: String) -> Color:
	match s_class:
		"O": return Color("#9BB0FF")
		"B": return Color("#BBCCFF")
		"A": return Color("#F8F9FF")
		"F": return Color("#FFFFED")
		"G": return Color("#FFF4E8")
		"K": return Color("#FFD2A1")
		"M": return Color("#FF6060")
		_: return Color("#FFFFFF")


func _star_radius_bonus(s_class: String) -> float:
	match s_class:
		"O", "B": return 2.0
		"A", "F": return 1.0
		"G": return 0.5
		"M": return -0.5
		_: return 0.0


func _faction_color(fid: StringName) -> Color:
	match fid:
		&"faksi_solaria": return Color("#FFD54F")
		&"faksi_vanguard": return Color("#EF5350")
		&"faksi_astralis": return Color("#42A5F5")
		&"faksi_sintetik": return Color("#26A69A")
		&"faksi_pemberontak": return Color("#AB47BC")
		_: return Color("#90A4AE")
