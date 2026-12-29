extends "res://tests/test_case.gd"
## The forest's concept art opens, and the player can walk in it behind a tree that
## fades. How it looks needs eyes.


func test_the_player_walks_and_trees_in_the_way_fade() -> void:
	var forest: Node3D = (
		(load("res://scenes/concepts/forest/forest.tscn") as PackedScene).instantiate()
	)
	tree().root.add_child(forest)
	var player: Player = forest.get_node("Player")
	var start: Vector3 = player.position
	send(_press(KEY_D, true))
	await run_physics(1.0)
	send(_press(KEY_D, false))
	check(player.position.x > start.x + 2.0, "walks right with D")
	check(absf(player.position.y) < 0.1, "stands on the ground")

	var see_through: SeeThrough = forest.get_node("SeeThrough")
	var rig: CameraRig = forest.get_node("CameraRig")
	# Behind the giant at the front of the wild side, as the camera sees it.
	player.position = Vector3(3.6, 0, 5.6)
	player.reset_physics_interpolation()
	settle_camera(rig)
	see_through._process(10.0)
	var fading: int = 0
	for mesh: MeshInstance3D in forest.find_children("*", "MeshInstance3D", true, false):
		if mesh.transparency > 0.0:
			fading += 1
	check(fading > 0, "something in the way fades")
	forest.free()


func _press(key: Key, pressed: bool) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = key
	event.pressed = pressed
	return event
