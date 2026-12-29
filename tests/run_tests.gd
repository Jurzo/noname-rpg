extends SceneTree
## Runs every `test_*` method in `tests/test_*.gd`. Exits 1 if any fails.
## A test may `await`, for example to let physics run.
## Started by `tools/check.py`, which also fails on script errors in the output.

const TEST_DIR: String = "res://tests"
const TestCase: GDScript = preload("res://tests/test_case.gd")


func _initialize() -> void:
	# Nodes that tests add only work once the tree runs.
	await process_frame
	var ran: int = 0
	var failed: int = 0
	for file: String in DirAccess.get_files_at(TEST_DIR):
		if not file.begins_with("test_") or not file.ends_with(".gd") or file == "test_case.gd":
			continue
		var script: GDScript = load(TEST_DIR.path_join(file))
		if script == null or not script.can_instantiate():
			print("FAIL %s: does not load" % file)
			failed += 1
			continue
		for method: Dictionary in script.get_script_method_list():
			var method_name: String = method["name"]
			if not method_name.begins_with("test_"):
				continue
			var test: TestCase = script.new()
			await test.call(method_name)
			ran += 1
			if test.failures.is_empty():
				print("ok   %s %s" % [file, method_name])
			else:
				failed += 1
				for failure: String in test.failures:
					print("FAIL %s %s: %s" % [file, method_name, failure])
	print("%d tests run, %d failed" % [ran, failed])
	quit(1 if failed > 0 or ran == 0 else 0)
