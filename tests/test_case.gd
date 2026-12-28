class_name TestCase
extends RefCounted
## Base test fixture for StarClan headless Godot unit & property tests.

var failures: Array[String] = []
var assertions: int = 0


func setup() -> void:
	pass


func assert_true(cond: bool, msg: String = "") -> void:
	assertions += 1
	if not cond:
		failures.append(msg if not msg.is_empty() else "Expected true, got false")


func assert_false(cond: bool, msg: String = "") -> void:
	assertions += 1
	if cond:
		failures.append(msg if not msg.is_empty() else "Expected false, got true")


func assert_eq(a: Variant, b: Variant, msg: String = "") -> void:
	assertions += 1
	if a != b:
		var detail: String = "Expected %s == %s" % [str(a), str(b)]
		failures.append(("%s (%s)" % [msg, detail]) if not msg.is_empty() else detail)


func assert_ne(a: Variant, b: Variant, msg: String = "") -> void:
	assertions += 1
	if a == b:
		var detail: String = "Expected %s != %s" % [str(a), str(b)]
		failures.append(("%s (%s)" % [msg, detail]) if not msg.is_empty() else detail)


func assert_near(a: float, b: float, eps: float = 0.001, msg: String = "") -> void:
	assertions += 1
	if absf(a - b) > eps:
		var detail: String = "Expected %.4f ~= %.4f" % [a, b]
		failures.append(("%s (%s)" % [msg, detail]) if not msg.is_empty() else detail)


func fail(msg: String) -> void:
	assertions += 1
	failures.append(msg)


func load_json_dict(path: String) -> Dictionary:
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		fail("Unable to open %s" % path)
		return {}
	var txt: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	if parsed is Dictionary:
		return parsed as Dictionary
	fail("Invalid JSON dict in %s" % path)
	return {}
