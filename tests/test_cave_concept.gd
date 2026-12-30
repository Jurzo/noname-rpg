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


## The portal fades when it hides the player. The boss stays solid.
func test_the_portal_fades_and_the_boss_does_not() -> void:
	var cave: Node3D = _open()
	var player: Player = cave.get_node("Player")
	var see_through: SeeThrough = cave.get_node("SeeThrough")
	await _walk(player, Vector3(-30.9, 0.1, -1.6), Vector3.ZERO, 2)
	see_through._process(10.0)
	check(_faded_near(cave, Vector3(-30.4, 0, 0.6)) > 0, "the portal fades")
	await _walk(player, Vector3(46.2, 0.1, -8.3), Vector3.ZERO, 2)
	see_through._process(10.0)
	check(_faded_near(cave, Vector3(46.2, 0, -6.0)) == 0, "the boss stays solid")
	cave.free()


## How many meshes are faded in the thing that stands at a spot.
func _faded_near(cave: Node3D, spot: Vector3) -> int:
	var faded: int = 0
	for thing: Node in cave.get_children():
		if thing is Node3D and (thing as Node3D).position.distance_to(spot) < 0.1:
			for mesh: MeshInstance3D in thing.find_children("*", "MeshInstance3D", true, false):
				if mesh.transparency > 0.0:
					faded += 1
	return faded


## Pushes the player at things from all sides, and looks whether it gets inside.
func test_what_looks_solid_stops_the_player() -> void:
	var cave: Node3D = _open()
	var player: Player = cave.get_node("Player")
	# x and z of the middle, then how near the player's middle may get to it, and how
	# far out it starts: a pillar, an enemy and the boss.
	for thing: Vector4 in [
		Vector4(-4.8, 1.4, 1.1, 2.0), Vector4(6.4, 1.4, 0.7, 1.4), Vector4(46.2, -6.0, 1.2, 2.2)
	] as Array[Vector4]:
		for side: int in 8:
			var way: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, TAU * side / 8.0)
			var middle: Vector3 = Vector3(thing.x, 0.1, thing.y)
			await _walk(player, middle - way * thing.w, way, 20)
			var gap: float = (player.position - middle).slide(Vector3.UP).length()
			check(gap > thing.z, "stopped at %s from side %d" % [middle, side])
	# From the front: the portal, a bunch of crystals, and a bare wall.
	for start: Vector3 in [
		Vector3(-30.4, 0.1, 4.0), Vector3(0.6, 0.1, -3.4), Vector3(26.0, 0.1, 5.0)
	] as Array[Vector3]:
		await _walk(player, start, Vector3.FORWARD, 60)
		check(player.position.z > start.z - 3.2, "stopped in front of %s" % start)
	cave.free()


## The first shapes had many corners, and held the player for good at these spots.
func test_the_player_gets_away_from_between_crystals() -> void:
	var cave: Node3D = _open()
	var player: Player = cave.get_node("Player")
	# x and z of the start, then of the direction.
	for walk: Vector4 in [
		Vector4(-30.4, 4.0, -0.67, -0.74), Vector4(-28.6, 4.4, 0.41, -0.91),
		Vector4(13.8, 2.4, 0.29, -0.96), Vector4(-8.8, -0.8, 0.77, 0.64),
		Vector4(39.8, -4.2, -0.54, -0.84), Vector4(2.17, -4.47, 0.46, -0.89),
		Vector4(3.45, -4.71, -0.5, -0.87), Vector4(-23.72, 4.82, 0.84, 0.54)
	] as Array[Vector4]:
		var way: Vector3 = Vector3(walk.z, 0, walk.w).normalized()
		await _walk(player, Vector3(walk.x, 0.1, walk.y), way, 80)
		var held: Vector3 = player.position
		await _walk(player, held, -way, 30)
		check(player.position.distance_to(held) > 0.5, "gets away from %s" % held)
	cave.free()


func _open() -> Node3D:
	var cave: Node3D = (
		(load("res://scenes/concepts/crystal-cave/cave.tscn") as PackedScene).instantiate()
	)
	tree().root.add_child(cave)
	(cave.get_node("PlayerInput") as Node).process_mode = Node.PROCESS_MODE_DISABLED
	return cave


func _walk(player: Player, from: Vector3, way: Vector3, frames: int) -> void:
	player.position = from
	player.velocity = Vector3.ZERO
	player.move_direction = way
	for frame: int in frames:
		await tree().physics_frame
	player.move_direction = Vector3.ZERO
