extends Node2D
## Example planet scene script showing how to register planet rotation parameters
## and connect to TimeManager.local_phase_changed for day/night lighting and NPC schedules.

@export var planet_rotation_speed: float = 1.5
@export var planet_time_offset_minutes: float = 240.0

@onready var _daylight_modulate: CanvasModulate = $CanvasModulate


func _ready() -> void:
	# 1. Register this planet's clock speed and phase offset, switching HUD to PLANET_SURFACE mode.
	TimeManager.set_planet_mode(planet_rotation_speed, planet_time_offset_minutes)

	# 2. Connect integer-boundary signals (low CPU overhead on Android).
	TimeManager.local_phase_changed.connect(_on_local_phase_changed)
	TimeManager.minute_changed.connect(_on_minute_changed)

	# 3. Apply initial lighting immediately.
	_update_day_night_lighting()


func _exit_tree() -> void:
	# Optional: return HUD to SPACE_SHIP mode when leaving planet surface.
	TimeManager.set_space_ship_mode()


func _on_local_phase_changed(new_phase: int) -> void:
	# React to major phase shifts (DAWN, DAY, DUSK, NIGHT) for streetlights, ambience, or NPC schedules.
	match new_phase:
		TimeManager.DayPhase.DAWN:
			pass # Wake morning crew / dim exterior floodlights
		TimeManager.DayPhase.DAY:
			pass # Peak solar generation
		TimeManager.DayPhase.DUSK:
			pass # Turn on colony lamps
		TimeManager.DayPhase.NIGHT:
			pass # Night shift NPCs
	_update_day_night_lighting()


func _on_minute_changed(_galactic_hour: int, _galactic_minute: int) -> void:
	_update_day_night_lighting()


func _update_day_night_lighting() -> void:
	if _daylight_modulate == null:
		return
	var tween: Tween = create_tween()
	tween.tween_property(_daylight_modulate, "color", TimeManager.get_sun_tint_color(), 0.35)
