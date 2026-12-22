extends TestCase
# Muat semua res://src/**/*.gd (rekursif); assert non-null dan can_instantiate().
# Abaikan file yang bergantung autoload saat dimuat lewat ResourceLoader (hanya load script, bukan instant).

func test_all_scripts_load() -> void:
	var files: Array[String] = []
	var dir := DirAccess.open("res://src")
	if dir == null:
		fail("folder res://src tidak ada")
		return
	_stack_files(dir, "res://src", files)
	files.sort()
	assert_true(files.size() > 0, "tidak ada file .gd di src")
	for path: String in files:
		var script: Script = load(path) as Script
		assert_true(script != null, "load gagal: %s" % path)
		if script != null:
			assert_true(script.can_instantiate(), "tidak bisa instantiate: %s" % path)


func _stack_files(dir: DirAccess, prefix: String, out: Array[String]) -> void:
	var files: PackedStringArray = dir.get_files()
	for f: String in files:
		if f.ends_with(".gd"):
			out.append(prefix + "/" + f)
	var dirs: PackedStringArray = dir.get_directories()
	for d: String in dirs:
		if d.begins_with("."):
			continue
		var sub := DirAccess.open(prefix + "/" + d)
		if sub != null:
			_stack_files(sub, prefix + "/" + d, out)
