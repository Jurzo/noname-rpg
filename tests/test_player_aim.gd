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


func _open_room() -> void:
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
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
