extends "res://tests/test_case.gd"
## The forest's concept art opens, and the player can walk in it behind a tree that
## fades, but not through what looks solid. How it looks needs eyes.

const Art: GDScript = preload("res://scenes/concepts/forest/forest_art.gd")

var forest: Node3D
var player: Player


func test_the_player_walks_and_trees_in_the_way_fade() -> void:
	_open()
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


func test_everything_that_looks_solid_is() -> void:
	_open()
	await run_physics(0.1)
	var space: PhysicsDirectSpaceState3D = forest.get_world_3d().direct_space_state
	var tried: int = 0
	for mesh: MeshInstance3D in forest.find_children("*", "MeshInstance3D", true, false):
		var box: AABB = mesh.global_transform * mesh.get_aabb()
		var soft: bool = mesh.is_in_group(Art.SOFT) or player.is_ancestor_of(mesh)
		if soft or box.end.y <= Art.LOW or box.position.y >= Art.HIGH:
			continue
		tried += 1
		# In the middle and near both ends, because roots reach far out.
		for share: float in [0.1, 0.5, 0.9]:
			var local: AABB = mesh.get_aabb()
			var at: Vector3 = local.get_center()
			at.y = local.position.y + local.size.y * share
			at = mesh.global_transform * at
			if at.y >= Art.HIGH:
				continue
			var point: PhysicsPointQueryParameters3D = PhysicsPointQueryParameters3D.new()
			point.position = Vector3(at.x, 0.5, at.z)
			point.exclude = [player.get_rid()]
			check(not space.intersect_point(point).is_empty(), "something solid at %s" % at)
	check(tried > 100, "looked at many shapes, not %d" % tried)
	# With shapes of many corners, the player got stuck for good now and then.
	for made: CollisionShape3D in forest.find_children("*", "CollisionShape3D", true, false):
		var simple: bool = not (made.shape is ConvexPolygonShape3D)
		check(simple and not (made.shape is ConcavePolygonShape3D), "%s is simple" % made.shape)
	forest.free()


func test_the_log_stops_the_player() -> void:
	_open()
	(forest.get_node("PlayerInput") as Node).process_mode = Node.PROCESS_MODE_DISABLED
	for x: float in [10.6, 13.0, 15.4]:
		player.position = Vector3(x, 0, 6.6)
		player.velocity = Vector3.ZERO
		player.move_direction = Vector3.BACK
		await run_physics(1.5)
		check(player.position.z < 9.4, "stopped by the log at x %s, not at %s" % [x, player.position])
		check(absf(player.position.y) < 0.1, "stays on the ground at x %s" % x)
	forest.free()


func test_the_player_slides_along_the_log() -> void:
	_open()
	(forest.get_node("PlayerInput") as Node).process_mode = Node.PROCESS_MODE_DISABLED
	for x: float in [11.0, 12.0, 13.0, 14.0]:
		for side: float in [-1.0, 1.0]:
			player.position = Vector3(x, 0, 7.4)
			player.velocity = Vector3.ZERO
			player.move_direction = Vector3.BACK
			await run_physics(0.5)
			var start: Vector3 = player.position
			player.move_direction = Vector3(side, 0, 1).normalized()
			await run_physics(0.5)
			var moved: float = (player.position.x - start.x) * side
			check(moved > 0.5, "from x %s, slides %s m to side %s" % [x, moved, side])
	forest.free()


func test_the_path_is_free_from_the_portal_to_the_hollow_tree() -> void:
	_open()
	(forest.get_node("PlayerInput") as Node).process_mode = Node.PROCESS_MODE_DISABLED
	player.position = Vector3(-10.5, 0, 0.6)
	for goal: Vector3 in [
		Vector3(-4, 0, 1.2), Vector3(1, 0, 0), Vector3(6, 0, 1.6), Vector3(11, 0, 0.8)
	] as Array[Vector3]:
		player.move_direction = player.position.direction_to(goal)
		await run_physics(player.position.distance_to(goal) / player.speed + 0.1)
		check(player.position.distance_to(goal) < 1.0, "%s reached, not %s" % [goal, player.position])
	forest.free()


func test_shadows_are_equally_dark_all_over_the_picture() -> void:
	# Godot fades them out near the end of their reach, and the end of the camera's.
	_open()
	var view: PixelView = forest.get_node("PixelView")
	settle_camera(forest.get_node("CameraRig"))
	view.update()
	# The top of the picture on a 1920x1080 screen, in the wide view.
	var window: Vector2 = Vector2(1920, 1080)
	var tall: float = window.y / (PixelGrid.scale_for(window) - 1) * PixelGrid.METRES_PER_PIXEL
	var eye: Transform3D = view.camera.global_transform
	var top: Vector3 = eye.origin + eye.basis.y * tall / 2.0
	var farthest: float = top.y / eye.basis.z.y
	for sun: DirectionalLight3D in forest.find_children("*", "DirectionalLight3D", true, false):
		var fades_from: float = view.camera.far * sun.directional_shadow_fade_start
		check(fades_from > farthest, "fade from %s m, ground up to %s m" % [fades_from, farthest])
	forest.free()


func _open() -> void:
	forest = (load("res://scenes/concepts/forest/forest.tscn") as PackedScene).instantiate()
	tree().root.add_child(forest)
	player = forest.get_node("Player")


func _press(key: Key, pressed: bool) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = key
	event.pressed = pressed
	return event
