class_name TestCase
extends RefCounted

var failures: Array[String] = []
var assertions: int = 0


func setup() -> void:
	pass


func teardown() -> void:
	pass


func assert_true(c: bool, msg: String = "") -> void:
	assertions += 1
	if not c:
		failures.append(msg if msg else "assert_true gagal")


func assert_eq(a: Variant, b: Variant, msg: String = "") -> void:
	assertions += 1
	if a != b:
		failures.append(msg if msg else "assert_eq: %s != %s" % [str(a), str(b)])


func assert_ne(a: Variant, b: Variant, msg: String = "") -> void:
	assertions += 1
	if a == b:
		failures.append(msg if msg else "assert_ne: sama (%s)" % str(a))


func assert_false(c: bool, msg: String = "") -> void:
	assertions += 1
	if c:
		failures.append(msg if msg else "assert_false gagal")


func assert_near(a: float, b: float, eps: float = 0.0001, msg: String = "") -> void:
	assertions += 1
	if abs(a - b) > eps:
		failures.append(msg if msg else "assert_near: %s != %s (eps %s)" % [str(a), str(b), str(eps)])


func fail(msg: String) -> void:
	assertions += 1
	failures.append(msg)
