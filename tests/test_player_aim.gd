extends "res://tests/test_case.gd"
## Plays the real scene through input events, as a mouse or controller sends them.

var _main: Node
var _player: Player
var _rig: CameraRig


func test_direction_to_a_point_ignores_height() -> void:
	check_direction(
		PlayerMotion.direction_to_point(Vector3(1, 1, 1), Vector3(1, 5, 4)), Vector3(0, 0, 1), "south"
	)
	check_eq(
		PlayerMotion.direction_to_point(Vector3.ZERO, Vector3(0.05, 0, 0)),
		Vector3.ZERO,
		"a point on the character gives no direction"
	)


func test_faces_the_mouse() -> void:
	await _open_room()
	for steps: int in [0, 1, 3]:
		_rig.turn(steps)
		settle_camera(_rig)
		for angle: float in [0.0, 1.0, 2.5, 4.0, 5.5]:
			var wanted: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, angle)
			var on_screen: Vector2 = _rig.camera.unproject_position(_player.center() + wanted * 3.0)
			_move_mouse(on_screen)
			await run_physics(0.1)
			check_direction(_player.facing(), wanted, "facing after %d camera steps" % _rig.step)
	_close_room()


func test_keeps_facing_when_the_mouse_is_on_it() -> void:
	await _open_room()
	_move_mouse(_rig.camera.unproject_position(_player.center() + Vector3.RIGHT * 3.0))
	await run_physics(0.1)
	_move_mouse(_rig.camera.unproject_position(_player.center()))
	await run_physics(0.1)
	check_direction(_player.facing(), Vector3.RIGHT, "facing")
	_close_room()


func test_faces_the_right_stick() -> void:
	await _open_room()
	_move_stick(JOY_AXIS_RIGHT_X, 1.0)
	await run_physics(0.1)
	check_direction(_player.facing(), Vector3.RIGHT, "stick right")
	_rig.turn(2)
	settle_camera(_rig)
	await run_physics(0.1)
	check_direction(_player.facing(), Vector3.FORWARD, "stick right, camera a quarter turned")
	_move_stick(JOY_AXIS_RIGHT_X, 0.0)
	await run_physics(0.1)
	check_direction(_player.facing(), Vector3.FORWARD, "stick let go")
	_close_room()


func test_faces_where_it_walks_without_the_right_stick() -> void:
	await _open_room()
	_move_stick(JOY_AXIS_LEFT_X, -1.0)
	await run_physics(0.2)
	check_direction(_player.facing(), Vector3.LEFT, "walking left")
	_move_stick(JOY_AXIS_RIGHT_Y, 1.0)
	await run_physics(0.1)
	check_direction(_player.facing(), Vector3.BACK, "walking left, aiming down")
	_move_stick(JOY_AXIS_RIGHT_Y, 0.0)
	_move_stick(JOY_AXIS_LEFT_X, 0.0)
	await run_physics(0.1)
	_close_room()


func test_the_bow_aims_at_the_enemy_under_the_mouse() -> void:
	await _open_room()
	var dummy: Node3D = _main.get_node("TestRoom/Dummy1")
	dummy.global_position = _player.global_position + Vector3.RIGHT * 4.0
	var head: Vector3 = dummy.global_position + Vector3.UP * 1.7
	_move_mouse(_rig.camera.unproject_position(head))
	await run_physics(0.1)
	check(_player.facing().distance_to(Vector3.RIGHT) > 0.1, "the sword aims at the floor behind the head")
	_player.switch_to(1)
	await run_physics(0.1)
	check_direction(_player.facing(), Vector3.RIGHT, "facing with the bow")
	check_eq(_player.aim_help, 0.0, "degrees of help with a mouse")
	_move_stick(JOY_AXIS_RIGHT_X, 1.0)
	await run_physics(0.05)
	check_eq(_player.aim_help, 8.0, "degrees of help with a controller")
	_move_stick(JOY_AXIS_RIGHT_X, 0.0)
	_close_room()


func test_the_staff_points_at_the_ground_or_the_enemy_under_the_mouse() -> void:
	await _open_room()
	_player.switch_to(2)
	var ground: Vector3 = _player.global_position + Vector3(3, 0, 1)
	_move_mouse(_rig.camera.unproject_position(ground))
	await run_physics(0.1)
	check_direction(_player.aim_point, ground, "on the ground")
	var dummy: TrainingDummy = _main.get_node("TestRoom/Dummy1")
	dummy.global_position = _player.global_position + Vector3.RIGHT * 4.0
	_move_mouse(_rig.camera.unproject_position(dummy.global_position + Vector3.UP * 1.7))
	await run_physics(0.1)
	check_direction(_player.aim_point, dummy.hurtbox.global_position, "on an enemy's head")
	_move_stick(JOY_AXIS_RIGHT_X, 1.0)
	await run_physics(0.05)
	check(not _player.aim_point.is_finite(), "a controller gives no point")
	_move_stick(JOY_AXIS_RIGHT_X, 0.0)
	_close_room()


func test_a_blast_lands_under_the_mouse_at_any_height() -> void:
	# Where the player stands, and the ground that the mouse is on: the platform from the
	# floor, the floor from the platform, the crate, the ramp, and the floor beyond which
	# the south wall reaches higher than it looks.
	for places: Array in [
		[Vector3(-5, 0, 1), Vector3(-5, 1, -5)],
		[Vector3(-5, 0, 1), Vector3(-5, 1, -3)],
		[Vector3(-5, 1, -4), Vector3(-5, 0, 0)],
		[Vector3(5, 0, 8.5), Vector3(5, 1.5, 4.5)],
		[Vector3(-1, 0, 0), Vector3(-1, 0.5, -4)],
		[Vector3(0, 0, 5), Vector3(0, 0, 9.5)],
	]:
		await _open_room()
		_player.global_position = places[0]
		_player.switch_to(2)
		await run_physics(0.05)
		settle_camera(_rig)
		# Or it could still move between the mouse and the blast.
		_rig.set_process(false)
		_move_mouse(_rig.camera.unproject_position(places[1]))
		await run_physics(0.05)
		_player.attack_heavy()
		await run_physics(0.25)
		var blasts: Array[Node] = _main.get_children().filter(
			func(node: Node) -> bool: return node is Blast
		)
		check_eq(blasts.size(), 1, "blasts")
		if blasts.size() == 1:
			var at: Vector3 = (blasts[0] as Blast).global_position
			check(at.distance_to(places[1]) < 0.1, "mouse on %s, lands at %s" % [places[1], at])
		_close_room()


func _open_room() -> void:
	_main = room_without_rushers()
	_player = _main.get_node("Player")
	_rig = _main.get_node("CameraRig")
	tree().root.add_child(_main)
	await run_physics(0.2)


func _close_room() -> void:
	_main.free()


func _move_mouse(to: Vector2) -> void:
	var event: InputEventMouseMotion = InputEventMouseMotion.new()
	event.position = to
	event.global_position = to
	send(event)


func _move_stick(axis: JoyAxis, value: float) -> void:
	var event: InputEventJoypadMotion = InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	send(event)
