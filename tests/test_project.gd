extends "res://tests/test_case.gd"


func test_main_scene_instantiates() -> void:
	var path: String = ProjectSettings.get_setting("application/run/main_scene")
	var scene: PackedScene = load(path)
	check(scene != null, "main scene loads from %s" % path)
	if scene == null:
		return
	var root: Node = scene.instantiate()
	check(root != null, "main scene instantiates")
	if root != null:
		root.free()
