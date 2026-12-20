extends Node

# Jalankan semua tests/test_*.gd (urut nama). Setiap file = one script; tiap method "test_"
# dipanggil. Kumpulkan failures; cetak "HASIL: file=N tes=N assert=N gagal=N" dan
# "GAGAL <file>::<method> -> pesan"; quit(1 if gagal>0 else 0).

const FILE_GLOB: String = "tests/test_*.gd"


func _ready() -> void:
	var files: Array[String] = []
	var dir := DirAccess.open("res://tests")
	if dir != null:
		for f in dir.get_files():
			if f.begins_with("test_") and f.ends_with(".gd"):
				files.append("res://tests/" + f)
	files.sort()

	var total_files: int = 0
	var total_tests: int = 0
	var total_assertions: int = 0
	var total_failures: int = 0
	var failures_out: Array[String] = []

	for path in files:
		var script: Script = load(path)
		if script == null:
			failures_out.append("GAGAL %s::<load> -> script tidak bisa dimuat" % path)
			continue
		var case: TestCase = script.new()
		if case == null:
			failures_out.append("GAGAL %s::<new> -> instantiate gagal" % path)
			continue
		if case.setup != null:
			case.setup()
		var methods: Array[String] = []
		for m in case.get_method_list():
			if str(m.get("name", "")).begins_with("test_"):
				methods.append(str(m["name"]))
		methods.sort()
		total_files += 1
		for m in methods:
			total_tests += 1
			var callable: Callable = case.get(m)
			if callable == null:
				continue
			if callable.is_valid():
				if callable.is_coroutine():
					callable.call()
				else:
					callable.call()
			total_assertions += case.assertions
			if not case.failures.is_empty():
				total_failures += case.failures.size()
				for msg in case.failures:
					failures_out.append("GAGAL %s::%s -> %s" % [path, m, msg])
				case.failures.clear()

	print("HASIL: file=%d tes=%d assert=%d gagal=%d" % [total_files, total_tests, total_assertions, total_failures])
	for line in failures_out:
		print(line)
	get_tree().quit(1 if total_failures > 0 else 0)
