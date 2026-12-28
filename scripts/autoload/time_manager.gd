extends Node
## Two-layer Galactic Clock Autoload singleton (res://scripts/autoload/time_manager.gd).
## NOTE: Intentionally omits `class_name` so Godot's Autoload global `TimeManager` has zero conflict.

signal minute_changed(galactic_hour: int, galactic_minute: int)
signal day_changed(current_day: int, current_cycle: int)
signal local_phase_changed(new_phase: int)
signal location_mode_changed(new_mode: int)
signal time_scale_changed(new_scale: float)
signal biological_aging_changed(enabled: bool)

enum LocationMode {
	SPACE_SHIP,
	PLANET_SURFACE,
}

enum DayPhase {
	DAWN,
	DAY,
	DUSK,
	NIGHT,
}

const MINUTES_PER_DAY: float = 1440.0
const DAYS_PER_CYCLE: int = 365

# Dawn: 05:00..07:59 (300..479), Day: 08:00..16:59 (480..1019),
# Dusk: 17:00..19:59 (1020..1199), Night: 20:00..04:59 (1200..1439, 0..299)
const DAWN_START_MIN: int = 300
const DAY_START_MIN: int = 480
const DUSK_START_MIN: int = 1020
const NIGHT_START_MIN: int = 1200

## Real-world seconds per 1 Galactic Standard Minute at time_scale = 1.0.
@export_range(0.01, 60.0, 0.01) var real_seconds_per_galactic_minute: float = 0.5
@export var days_per_cycle: int = DAYS_PER_CYCLE

## Master continuous clock in Galactic Standard Time (GST) minutes from epoch.
## Default epoch offset starts at C01 · D001 · 06:00 (360.0 minutes).
var galactic_minutes: float = 360.0

## Active view/simulation mode.
var current_location_mode: LocationMode = LocationMode.SPACE_SHIP

## Per-planet dynamic clock parameters.
var rotation_speed: float = 1.0
var time_offset_minutes: float = 0.0

## Time flow multiplier: 0.0 = paused, 1.0 = normal, >1.0 = fast-forward/sleep, <1.0 = anomaly dilation.
var time_scale: float = 1.0

## Lore flag: galactic days advance normally even when biological aging is frozen by world anomaly.
var biological_aging_enabled: bool = false

# Derived local planet state (cached to avoid per-frame recalculation or redundant emissions).
var local_minutes: float = 360.0
var local_hour: int = 6
var local_minute: int = 0
var day_phase: DayPhase = DayPhase.DAWN
var sun_angle: float = 0.25

# Integer boundary caches for Android CPU/UI savings.
var _cached_total_minute: int = -1
var _cached_total_day: int = -1
var _cached_local_phase: int = -1
var _cached_local_minute_int: int = -1


func _ready() -> void:
	_recompute_and_emit(false)


func _process(delta: float) -> void:
	if time_scale <= 0.0 or real_seconds_per_galactic_minute <= 0.0:
		return

	var gst_delta: float = (delta / real_seconds_per_galactic_minute) * time_scale
	if gst_delta <= 0.0:
		return

	galactic_minutes += gst_delta
	_recompute_and_emit(true)


func advance_galactic_minutes(minutes: float) -> void:
	if minutes <= 0.0:
		return
	galactic_minutes += minutes
	_recompute_and_emit(true)


func set_time_scale(new_scale: float) -> void:
	var clamped: float = maxf(0.0, new_scale)
	if is_equal_approx(time_scale, clamped):
		return
	time_scale = clamped
	time_scale_changed.emit(time_scale)


func set_biological_aging_enabled(enabled: bool) -> void:
	if biological_aging_enabled == enabled:
		return
	biological_aging_enabled = enabled
	biological_aging_changed.emit(biological_aging_enabled)


func set_location_mode(mode: LocationMode) -> void:
	if current_location_mode == mode:
		return
	current_location_mode = mode
	location_mode_changed.emit(current_location_mode)


func set_space_ship_mode() -> void:
	set_location_mode(LocationMode.SPACE_SHIP)


func set_planet_mode(planet_rotation_speed: float = 1.0, planet_offset_minutes: float = 0.0) -> void:
	rotation_speed = maxf(0.05, planet_rotation_speed)
	time_offset_minutes = planet_offset_minutes
	current_location_mode = LocationMode.PLANET_SURFACE
	_recompute_and_emit(true)
	location_mode_changed.emit(current_location_mode)


func configure_planet(planet_rotation_speed: float, planet_offset_minutes: float) -> void:
	rotation_speed = maxf(0.05, planet_rotation_speed)
	time_offset_minutes = planet_offset_minutes
	_recompute_and_emit(true)


func get_galactic_cycle() -> int:
	var total_days: int = maxi(0, int(floor(galactic_minutes / MINUTES_PER_DAY)))
	return (total_days / maxi(1, days_per_cycle)) + 1


func get_galactic_day() -> int:
	var total_days: int = maxi(0, int(floor(galactic_minutes / MINUTES_PER_DAY)))
	return (total_days % maxi(1, days_per_cycle)) + 1


func get_galactic_hour() -> int:
	var minute_in_day: int = int(floor(fposmod(galactic_minutes, MINUTES_PER_DAY)))
	return (minute_in_day / 60) % 24


func get_galactic_minute() -> int:
	var minute_in_day: int = int(floor(fposmod(galactic_minutes, MINUTES_PER_DAY)))
	return minute_in_day % 60


## Call ONLY when minute_changed / day_changed fires — never inside _process().
func format_gst() -> String:
	return "GST C%02d · D%03d · %02d:%02d" % [
		get_galactic_cycle(),
		get_galactic_day(),
		get_galactic_hour(),
		get_galactic_minute()
	]


## Call ONLY when minute_changed / local_phase_changed fires — never inside _process().
func format_local_time() -> String:
	return "%02d:%02d" % [local_hour, local_minute]


func get_phase_name(phase: DayPhase = day_phase) -> String:
	match phase:
		DayPhase.DAWN:
			return "DAWN"
		DayPhase.DAY:
			return "DAY"
		DayPhase.DUSK:
			return "DUSK"
		DayPhase.NIGHT:
			return "NIGHT"
	return "DAY"


## Smooth ambient lighting color based on sun_angle (0.0..1.0) for CanvasModulate.
func get_sun_tint_color() -> Color:
	var dawn_col := Color(0.95, 0.78, 0.68, 1.0)
	var day_col := Color(1.0, 1.0, 1.0, 1.0)
	var dusk_col := Color(0.94, 0.66, 0.50, 1.0)
	var night_col := Color(0.28, 0.34, 0.56, 1.0)

	var angle: float = fposmod(sun_angle, 1.0)
	# Key stops: 0.00 midnight, 0.21 (05:00) dawn, 0.33 (08:00) day, 0.71 (17:00) dusk, 0.83 (20:00) night
	if angle < 0.21:
		var t: float = clampf((angle - 0.16) / 0.05, 0.0, 1.0)
		return night_col.lerp(dawn_col, t)
	if angle < 0.33:
		var t: float = clampf((angle - 0.21) / 0.12, 0.0, 1.0)
		return dawn_col.lerp(day_col, t)
	if angle < 0.71:
		return day_col
	if angle < 0.83:
		var t: float = clampf((angle - 0.71) / 0.12, 0.0, 1.0)
		return day_col.lerp(dusk_col, minf(1.0, t * 1.4)) if t < 0.5 else dusk_col.lerp(night_col, (t - 0.5) * 2.0)
	return night_col


func get_save_data() -> Dictionary:
	return {
		"galactic_minutes": galactic_minutes,
		"current_location_mode": int(current_location_mode),
		"rotation_speed": rotation_speed,
		"time_offset_minutes": time_offset_minutes,
		"time_scale": time_scale,
		"biological_aging_enabled": biological_aging_enabled,
	}


func load_save_data(data: Dictionary) -> void:
	galactic_minutes = maxf(0.0, float(data.get("galactic_minutes", 360.0)))
	var mode_int: int = int(data.get("current_location_mode", int(LocationMode.SPACE_SHIP)))
	current_location_mode = LocationMode.PLANET_SURFACE if mode_int == int(LocationMode.PLANET_SURFACE) else LocationMode.SPACE_SHIP
	rotation_speed = maxf(0.05, float(data.get("rotation_speed", 1.0)))
	time_offset_minutes = float(data.get("time_offset_minutes", 0.0))
	time_scale = maxf(0.0, float(data.get("time_scale", 1.0)))
	biological_aging_enabled = bool(data.get("biological_aging_enabled", false))

	_cached_total_minute = -1
	_cached_total_day = -1
	_cached_local_phase = -1
	_cached_local_minute_int = -1
	_recompute_and_emit(true)
	location_mode_changed.emit(current_location_mode)
	time_scale_changed.emit(time_scale)
	biological_aging_changed.emit(biological_aging_enabled)


func _recompute_and_emit(emit_signals: bool) -> void:
	# 1. Derive planet local time cleanly via fposmod
	local_minutes = fposmod(galactic_minutes * rotation_speed + time_offset_minutes, MINUTES_PER_DAY)
	sun_angle = local_minutes / MINUTES_PER_DAY

	var local_min_int: int = int(floor(local_minutes)) % int(MINUTES_PER_DAY)
	local_hour = (local_min_int / 60) % 24
	local_minute = local_min_int % 60
	day_phase = _phase_for_minute(local_min_int)

	# 2. Detect integer boundary crossings
	var total_gst_minute: int = int(floor(galactic_minutes))
	var total_gst_day: int = int(floor(galactic_minutes / MINUTES_PER_DAY))
	var new_phase_int: int = int(day_phase)

	var gst_min_crossed: bool = total_gst_minute != _cached_total_minute
	var local_min_crossed: bool = local_min_int != _cached_local_minute_int
	var day_crossed: bool = total_gst_day != _cached_total_day
	var phase_crossed: bool = new_phase_int != _cached_local_phase

	_cached_total_minute = total_gst_minute
	_cached_local_minute_int = local_min_int
	_cached_total_day = total_gst_day
	_cached_local_phase = new_phase_int

	if not emit_signals:
		return

	if gst_min_crossed or local_min_crossed:
		minute_changed.emit(get_galactic_hour(), get_galactic_minute())
	if day_crossed:
		day_changed.emit(get_galactic_day(), get_galactic_cycle())
	if phase_crossed:
		local_phase_changed.emit(new_phase_int)


func _phase_for_minute(min_of_day: int) -> DayPhase:
	if min_of_day >= DAWN_START_MIN and min_of_day < DAY_START_MIN:
		return DayPhase.DAWN
	if min_of_day >= DAY_START_MIN and min_of_day < DUSK_START_MIN:
		return DayPhase.DAY
	if min_of_day >= DUSK_START_MIN and min_of_day < NIGHT_START_MIN:
		return DayPhase.DUSK
	return DayPhase.NIGHT
