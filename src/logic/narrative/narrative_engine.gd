class_name NarrativeEngine
extends RefCounted
## Pure RefCounted session factory for narrative branching events.


static func start(event_def: EventDef, host: NarrativeHost, rng: SeededRng) -> NarrativeSession:
	return NarrativeSession.new(event_def, host, rng)
