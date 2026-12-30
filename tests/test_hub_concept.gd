extends "res://tests/test_case.gd"
## The hub's concept art opens and can be looked around in. How it looks needs
## eyes.


func test_both_versions_open_and_the_view_can_change() -> void:
	var window_before: Vector2i = tree().root.size
	tree().root.size = Vector2i(1920, 1080)
	for file: String in ["hub.tscn", "hub_early.tscn"]:
		var hub: Node3D = (load("res://scenes/concepts/hub/" + file) as PackedScene).instantiate()
		tree().root.add_child(hub)
		await tree().physics_frame
		var rig: CameraRig = hub.get_node("CameraRig")
		var view: PixelView = hub.get_node("PixelView")
		hub.call("_unhandled_input", _press(KEY_E))
		check_eq(rig.step, 1, "E turns the camera in %s" % file)
		var far: float = view.source.size
		hub.call("_unhandled_input", _press(KEY_Z))
		view.update()
		check(view.source.size < far, "Z goes nearer in %s" % file)
		hub.free()
	tree().root.size = window_before


func _press(key: Key) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	return event
