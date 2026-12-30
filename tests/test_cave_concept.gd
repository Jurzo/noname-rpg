extends "res://tests/test_case.gd"
## The crystal cave's concept art opens, and its keys lead to places where the
## player stands on open floor. How it looks needs eyes.


func test_the_number_keys_lead_to_places_on_the_floor() -> void:
	var cave: Node3D = (
		(load("res://scenes/concepts/crystal-cave/cave.tscn") as PackedScene).instantiate()
	)
	tree().root.add_child(cave)
	await tree().physics_frame
	var player: Node3D = cave.get_node("Player")
	var seen: Array[Vector3] = []
	for key: Key in [KEY_1, KEY_2, KEY_3, KEY_4] as Array[Key]:
		var event: InputEventKey = InputEventKey.new()
		event.physical_keycode = key
		event.pressed = true
		cave.call("_unhandled_input", event)
		var at: Vector3 = player.position
		check(at not in seen, "key %s leads somewhere new" % OS.get_keycode_string(key))
		seen.append(at)
		# The player is 0.4 m from middle to side.
		var out: float = (cave.call("_shape", at.x, at.z) as Vector2).y
		check(out < -0.5, "key %s leads to open floor" % OS.get_keycode_string(key))
	cave.free()


func test_the_player_stands_on_the_floor_and_rock_in_front_fades() -> void:
	var cave: Node3D = (
		(load("res://scenes/concepts/crystal-cave/cave.tscn") as PackedScene).instantiate()
	)
	tree().root.add_child(cave)
	var player: Player = cave.get_node("Player")
	var see_through: SeeThrough = cave.get_node("SeeThrough")
	for place: int in 4:
		cave.call("go_to", place)
		var arrived: Vector3 = player.position
		for frame: int in 20:
			await tree().physics_frame
		check(player.is_on_floor(), "stands at place %d" % (place + 1))
		check_near(player.position.x, arrived.x, 0.02, "nothing pushes it aside")
		check_near(player.position.z, arrived.z, 0.02, "nothing pushes it aside")
	# Behind the pillar at (-4.8, 1.4), as the camera sees it.
	player.position = Vector3(-4.8, 0.1, -0.7)
	player.reset_physics_interpolation()
	await tree().physics_frame
	see_through._process(10.0)
	var hidden: int = 0
	var solid: int = 0
	for node: Node in tree().get_nodes_in_group(SeeThrough.GROUP):
		for mesh: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
			if mesh.transparency > 0.0:
				hidden += 1
			else:
				solid += 1
	check(hidden > 0, "the pillar fades")
	check(solid > hidden * 10, "the rest of the cave stays solid")
	cave.free()


## Pushes the player at things from all sides, and looks whether it gets inside.
func test_what_looks_solid_stops_the_player() -> void:
	var cave: Node3D = (
		(load("res://scenes/concepts/crystal-cave/cave.tscn") as PackedScene).instantiate()
	)
	tree().root.add_child(cave)
	(cave.get_node("PlayerInput") as Node).process_mode = Node.PROCESS_MODE_DISABLED
	var player: Player = cave.get_node("Player")
	# The middle of an ore, a crystal to gather, a pillar, an enemy and the boss.
	for middle: Vector3 in [
		Vector3(-7.2, 0, 4.6), Vector3(-1.4, 0, 5.0), Vector3(-4.8, 0, 1.4),
		Vector3(6.4, 0, 1.4), Vector3(46.2, 0, -6.0)
	] as Array[Vector3]:
		player.position = middle + Vector3(0, 0.1, 2.2)
		player.velocity = Vector3.ZERO
		player.move_direction = Vector3.FORWARD
		for frame: int in 60:
			await tree().physics_frame
		var gap: float = Vector2(player.position.x - middle.x, player.position.z - middle.z).length()
		check(gap > 0.5, "stopped by what stands at %s" % middle)
	for mesh: MeshInstance3D in cave.find_children("*", "MeshInstance3D", true, false):
		var look: ShaderMaterial = mesh.material_override as ShaderMaterial
		if look != null and look.shader == CaveKit.GEM:
			check(mesh.get_child_count() == 1, "crystal at %s is solid" % mesh.global_position)
	cave.free()