class_name DayRunner
extends RefCounted
## Daily transition runner wiring ShipVitals upkeep and CargoPityProbe evaluation.


static func run(
	state: Variant,
	vitals: ShipVitals,
	stats: PlayerStats,
	crew_count: int = 1
) -> Dictionary:
	if vitals != null:
		vitals.add(&"fuel", -4.0)
		vitals.add(&"oxygen", -2.2 * float(maxi(1, crew_count)))
		vitals.add(&"hull", -0.5)

	if stats != null:
		stats.change(&"stamina", 30.0)

	var probe: CargoPityProbe = PityProbeFactory.from_state(state)
	var rescues: Array[StringName] = probe.evaluate(vitals)
	var applied: Array[StringName] = []

	for r: StringName in rescues:
		match r:
			&"fuel_tow":
				vitals.add(&"fuel", vitals.fuel_max * 0.30)
				applied.append(r)
			&"oxygen_cache":
				vitals.add(&"oxygen", vitals.oxygen_max * 0.50)
				applied.append(r)
			&"hull_patch":
				vitals.add(&"hull", vitals.hull_max * 0.35)
				applied.append(r)

	return {
		"probe": probe,
		"rescues": applied,
	}
