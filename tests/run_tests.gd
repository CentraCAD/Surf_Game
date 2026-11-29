extends SceneTree
## Minimal test runner: finds every tests/test_*.gd, runs each test_* method,
## prints the results and exits with code 1 if anything failed.
##
##   godot --headless --import            (once, so class names are known)
##   godot --headless --script res://tests/run_tests.gd

const TEST_DIR := "res://tests"


func _initialize() -> void:
	var passed := 0
	var failed := 0
	for file in _test_files():
		var suite: TestCase = load(TEST_DIR.path_join(file)).new()
		for method in suite.get_method_list():
			var name: String = method["name"]
			if not name.begins_with("test_"):
				continue
			suite.failures.clear()
			suite.call(name)
			if suite.failures.is_empty():
				passed += 1
			else:
				failed += 1
				print("FAIL %s :: %s" % [file, name])
				for failure in suite.failures:
					print("     %s" % failure)
	print("%d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func _test_files() -> PackedStringArray:
	var files := PackedStringArray()
	for file in DirAccess.get_files_at(TEST_DIR):
		if file.begins_with("test_") and file.ends_with(".gd"):
			files.append(file)
	files.sort()
	return files
