extends TestCase
## Tests NameGenerator uniqueness, syllable synthesis, and planet designations.


func test_name_generation() -> void:
	var raw: Dictionary = load_json_dict("res://data/name_syllables.json")
	var gen: NameGenerator = NameGenerator.new(raw)
	var rng: SeededRng = SeededRng.new(777)

	var names: Dictionary = {}
	for i: int in range(150):
		var s_name: String = gen.generate_system_name(rng, str(i))
		assert_true(not s_name.is_empty(), "Name must not be empty")
		assert_true(not names.has(s_name), "Generated names must be unique: %s" % s_name)
		names[s_name] = true

		var pl_name: String = gen.generate_planet_name(s_name, 0)
		assert_true(pl_name.ends_with(" b"), "First planet designated with 'b'")
