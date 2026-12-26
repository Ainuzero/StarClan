extends Node

# Jalankan semua tests/test_*.gd (urut nama). Setiap file = one script; tiap method "test_"
# dipanggil. Kumpulkan failures; cetak "HASIL: file=N tes=N assert=N gagal=N" dan
# "GAGAL <file>::<method> -> pesan"; quit(1 if gagal>0 else 0).

const FILE_GLOB: String = "tests/test_*.gd"


func _ready() -> void:
	var files: Array[String] = []
	var dir := DirAccess.open("res://tests")
	if dir != null:
		for f: String in dir.get_files():
			if f.begins_with("test_") and f.ends_with(".gd"):
				files.append("res://tests/" + f)
	files.sort()

	var total_files: int = 0
	var total_tests: int = 0
	var total_assertions: int = 0
	var total_failures: int = 0
	var failures_out: Array[String] = []

	for path: String in files:
		var script: Script = load(path) as Script
		if script == null:
			failures_out.append("GAGAL %s::<load> -> script tidak bisa dimuat" % path)
			total_failures += 1
			continue
		var instance: Object = script.new()
		if not (instance is TestCase):
			failures_out.append("GAGAL %s::<new> -> bukan turunan TestCase" % path)
			total_failures += 1
			continue
		var case: TestCase = instance as TestCase
		var methods: Array[String] = []
		for m: Dictionary in case.get_method_list():
			var mname: String = str(m.get("name", ""))
			if mname.begins_with("test_"):
				methods.append(mname)
		methods.sort()
		total_files += 1
		for m: String in methods:
			total_tests += 1
			case.setup()
			var callable: Callable = Callable(case, m)
			if callable.is_valid():
				callable.call()
			total_assertions += case.assertions
			case.assertions = 0
			if not case.failures.is_empty():
				total_failures += case.failures.size()
				for msg: String in case.failures:
					failures_out.append("GAGAL %s::%s -> %s" % [path, m, msg])
				case.failures.clear()
			if case.has_method("teardown"):
				case.teardown()

	print("HASIL: file=%d tes=%d assert=%d gagal=%d" % [total_files, total_tests, total_assertions, total_failures])
	for line: String in failures_out:
		print(line)
	get_tree().quit(1 if total_failures > 0 else 0)
