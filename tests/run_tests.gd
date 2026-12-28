extends Node
## Headless test runner executing all res://tests/test_*.gd files.


func _ready() -> void:
	await get_tree().process_frame
	var files: Array[String] = _collect_test_files("res://tests")
	files.sort()

	var total_tests: int = 0
	var total_asserts: int = 0
	var total_failures: int = 0

	for path: String in files:
		var script_res: GDScript = load(path) as GDScript
		if script_res == null:
			push_error("Failed to load test script: %s" % path)
			total_failures += 1
			continue
		for m_info: Dictionary in script_res.get_script_method_list():
			var m_name: String = str(m_info.get("name", ""))
			if not m_name.begins_with("test_"):
				continue
			total_tests += 1
			var case_obj: TestCase = script_res.new() as TestCase
			case_obj.setup()
			await case_obj.call(m_name)
			await get_tree().process_frame
			total_asserts += case_obj.assertions
			if not case_obj.failures.is_empty():
				total_failures += case_obj.failures.size()
				for fmsg: String in case_obj.failures:
					print("GAGAL %s::%s -> %s" % [path.get_file(), m_name, fmsg])

	print("HASIL: file=%d tes=%d assert=%d gagal=%d" % [
		files.size(), total_tests, total_asserts, total_failures
	])
	get_tree().quit(1 if total_failures > 0 else 0)


func _collect_test_files(dir_path: String) -> Array[String]:
	var out: Array[String] = []
	var da: DirAccess = DirAccess.open(dir_path)
	if da == null:
		return out
	da.list_dir_begin()
	var fname: String = da.get_next()
	while not fname.is_empty():
		if not da.current_is_dir() and fname.begins_with("test_") and fname.ends_with(".gd") and fname != "test_case.gd":
			out.append("%s/%s" % [dir_path, fname])
		fname = da.get_next()
	da.list_dir_end()
	return out
