extends CanvasLayer
class_name TimeHUD
## Lightweight two-layer Galactic Clock HUD + interactive Detail/Anomaly Popup.
## Updates text ONLY on boundary-crossing signals (zero _process string formatting).

const COL_BG_NAVY := Color("#101C2B")
const COL_SURFACE_SLATE := Color("#172638")
const COL_BORDER_SLATE := Color("#435D78")
const COL_TEAL := Color("#68B8C4")
const COL_TEAL_BRIGHT := Color("#8EF0FF")
const COL_GOLD := Color("#FFD94D")
const COL_TEXT_MAIN := Color("#E7F0FA")
const COL_TEXT_MUTED := Color("#8FA3B8")

const PHASE_COLORS: Dictionary = {
	TimeManager.DayPhase.DAWN: Color("#F8C88B"),
	TimeManager.DayPhase.DAY: Color("#8EF0FF"),
	TimeManager.DayPhase.DUSK: Color("#E58B35"),
	TimeManager.DayPhase.NIGHT: Color("#7A8EC8"),
}

@export var auto_apply_day_night_tint: bool = true
@export var target_canvas_modulate: CanvasModulate

@onready var _hud_button: Button = %HudTriggerButton
@onready var _primary_label: Label = %PrimaryClockLabel
@onready var _secondary_label: Label = %SecondaryGstLabel
@onready var _phase_dot: ColorRect = %PhaseDot
@onready var _phase_badge: Label = %PhaseBadgeLabel
@onready var _aging_badge: Label = %AgingBadgeLabel
@onready var _speed_badge: Label = %SpeedBadgeLabel

@onready var _detail_popup: PanelContainer = %DetailPopup
@onready var _close_button: Button = %ClosePopupButton
@onready var _ship_mode_btn: Button = %ShipModeButton
@onready var _planet_mode_btn: Button = %PlanetModeButton
@onready var _scale_pause_btn: Button = %ScalePauseButton
@onready var _scale_anomaly_btn: Button = %ScaleAnomalyButton
@onready var _scale_normal_btn: Button = %ScaleNormalButton
@onready var _scale_fast_btn: Button = %ScaleFastButton
@onready var _sleep_skip_btn: Button = %SleepSkipButton
@onready var _aging_toggle_btn: CheckButton = %BiologicalAgingToggle
@onready var _planet_rot_fast_btn: Button = %PlanetFastButton
@onready var _planet_rot_slow_btn: Button = %PlanetSlowButton
@onready var _detail_summary_label: Label = %DetailSummaryLabel


func _ready() -> void:
	_apply_pixel_panel_styles()
	_detail_popup.visible = false

	_hud_button.pressed.connect(_on_toggle_detail_popup)
	_close_button.pressed.connect(_on_close_detail_popup)
	_ship_mode_btn.pressed.connect(func() -> void: TimeManager.set_space_ship_mode())
	_planet_mode_btn.pressed.connect(func() -> void: TimeManager.set_planet_mode(1.5, 180.0))
	_scale_pause_btn.pressed.connect(func() -> void: TimeManager.set_time_scale(0.0))
	_scale_anomaly_btn.pressed.connect(func() -> void: TimeManager.set_time_scale(0.25))
	_scale_normal_btn.pressed.connect(func() -> void: TimeManager.set_time_scale(1.0))
	_scale_fast_btn.pressed.connect(func() -> void: TimeManager.set_time_scale(10.0))
	_sleep_skip_btn.pressed.connect(func() -> void: TimeManager.advance_galactic_minutes(240.0))
	_aging_toggle_btn.toggled.connect(func(pressed: bool) -> void: TimeManager.set_biological_aging_enabled(pressed))
	_planet_rot_fast_btn.pressed.connect(func() -> void: TimeManager.set_planet_mode(2.0, 120.0))
	_planet_rot_slow_btn.pressed.connect(func() -> void: TimeManager.set_planet_mode(0.5, 600.0))

	TimeManager.minute_changed.connect(_on_minute_changed)
	TimeManager.day_changed.connect(_on_day_changed)
	TimeManager.local_phase_changed.connect(_on_local_phase_changed)
	TimeManager.location_mode_changed.connect(_on_state_changed)
	TimeManager.time_scale_changed.connect(_on_scale_or_aging_changed)
	TimeManager.biological_aging_changed.connect(_on_scale_or_aging_changed)

	_refresh_clock_labels()
	_refresh_status_badges()
	_refresh_lighting_tint()


func _on_minute_changed(_galactic_hour: int, _galactic_minute: int) -> void:
	_refresh_clock_labels()
	_refresh_lighting_tint()


func _on_day_changed(_current_day: int, _current_cycle: int) -> void:
	_refresh_clock_labels()


func _on_local_phase_changed(_new_phase: int) -> void:
	_refresh_clock_labels()
	_refresh_lighting_tint()


func _on_state_changed(_val: int) -> void:
	_refresh_clock_labels()
	_refresh_status_badges()
	_refresh_lighting_tint()


func _on_scale_or_aging_changed(_val: Variant) -> void:
	_refresh_status_badges()


func _on_toggle_detail_popup() -> void:
	_detail_popup.visible = not _detail_popup.visible
	if _detail_popup.visible:
		_refresh_clock_labels()
		_refresh_status_badges()


func _on_close_detail_popup() -> void:
	_detail_popup.visible = false


func _refresh_clock_labels() -> void:
	var gst_str: String = TimeManager.format_gst()
	var phase: TimeManager.DayPhase = TimeManager.day_phase
	var phase_name: String = TimeManager.get_phase_name(phase)
	var phase_col: Color = PHASE_COLORS.get(phase, COL_TEAL_BRIGHT)

	_phase_dot.color = phase_col
	_phase_badge.add_theme_color_override("font_color", phase_col)

	if TimeManager.current_location_mode == TimeManager.LocationMode.SPACE_SHIP:
		_primary_label.text = gst_str
		_primary_label.add_theme_color_override("font_color", COL_TEXT_MAIN)
		_secondary_label.visible = false
		_phase_badge.text = "SHIP"
		_phase_dot.color = COL_TEAL
	else:
		_primary_label.text = "%s · %s" % [TimeManager.format_local_time(), phase_name]
		_primary_label.add_theme_color_override("font_color", phase_col)
		_secondary_label.text = gst_str
		_secondary_label.visible = true
		_phase_badge.text = phase_name

	if _detail_popup.visible:
		_detail_summary_label.text = "%s | Local %s (%s) | Sun %.2f | Rot %.2fx" % [
			gst_str,
			TimeManager.format_local_time(),
			phase_name,
			TimeManager.sun_angle,
			TimeManager.rotation_speed
		]


func _refresh_status_badges() -> void:
	if TimeManager.biological_aging_enabled:
		_aging_badge.text = "AGING ON"
		_aging_badge.add_theme_color_override("font_color", COL_GOLD)
	else:
		_aging_badge.text = "STASIS"
		_aging_badge.add_theme_color_override("font_color", COL_TEAL)

	_aging_toggle_btn.set_pressed_no_signal(TimeManager.biological_aging_enabled)

	if is_zero_approx(TimeManager.time_scale):
		_speed_badge.text = "PAUSED"
		_speed_badge.add_theme_color_override("font_color", COL_GOLD)
	elif TimeManager.time_scale < 1.0:
		_speed_badge.text = "%.2fx ANOM" % TimeManager.time_scale
		_speed_badge.add_theme_color_override("font_color", COL_TEAL_BRIGHT)
	elif TimeManager.time_scale > 1.0:
		_speed_badge.text = "%.0fx FAST" % TimeManager.time_scale
		_speed_badge.add_theme_color_override("font_color", COL_GOLD)
	else:
		_speed_badge.text = "1.0x"
		_speed_badge.add_theme_color_override("font_color", COL_TEXT_MUTED)


func _refresh_lighting_tint() -> void:
	if not auto_apply_day_night_tint:
		return
	var mod: CanvasModulate = target_canvas_modulate
	if mod == null:
		mod = get_tree().get_first_node_in_group("world_daylight_modulate") as CanvasModulate
	if mod == null:
		return

	if TimeManager.current_location_mode == TimeManager.LocationMode.SPACE_SHIP:
		mod.color = Color.WHITE
	else:
		mod.color = TimeManager.get_sun_tint_color()


func _apply_pixel_panel_styles() -> void:
	var hud_box := StyleBoxFlat.new()
	hud_box.bg_color = Color(COL_BG_NAVY.r, COL_BG_NAVY.g, COL_BG_NAVY.b, 0.90)
	hud_box.border_color = COL_BORDER_SLATE
	hud_box.set_border_width_all(2)
	hud_box.set_corner_radius_all(4)
	hud_box.set_content_margin_all(8)
	%HudPanel.add_theme_stylebox_override("panel", hud_box)

	var popup_box := StyleBoxFlat.new()
	popup_box.bg_color = Color(COL_BG_NAVY.r, COL_BG_NAVY.g, COL_BG_NAVY.b, 0.96)
	popup_box.border_color = COL_TEAL
	popup_box.set_border_width_all(2)
	popup_box.set_corner_radius_all(6)
	popup_box.set_content_margin_all(12)
	_detail_popup.add_theme_stylebox_override("panel", popup_box)
