extends "res://tests/test_case.gd"

const DIRECTIONS: int = 16
## The inside of the room, less the character's radius and a little slack.
const EDGE: float = 10.0 - 0.4 + 0.05

var _main: Node
var _player: Player


func test_directions_are_relative_to_the_camera() -> void:
	var up: Vector2 = Vector2(0, -1)
	check_direction(PlayerMotion.camera_relative(up, 0.0), Vector3(0, 0, -1), "up, no turn")
	check_direction(
		PlayerMotion.camera_relative(Vector2(1, 0), 0.0), Vector3(1, 0, 0), "right, no turn"
	)
	check_direction(
		PlayerMotion.camera_relative(up, PI / 2), Vector3(-1, 0, 0), "up, camera a quarter turned"
	)


func test_diagonal_input_is_not_longer() -> void:
	for step: int in DIRECTIONS:
		var input: Vector2 = Vector2.from_angle(TAU * step / DIRECTIONS)
		var square: Vector2 = input / maxf(absf(input.x), absf(input.y))
		check_near(
			PlayerMotion.camera_relative(square, 0.3).length(), 1.0, 0.001, "length of %s" % square
		)
	check_near(
		PlayerMotion.camera_relative(Vector2(0.5, 0), 0.0).length(), 0.5, 0.001, "half a stick"
	)


func test_same_speed_in_every_direction() -> void:
	await _open_room()
	for step: int in DIRECTIONS:
		var direction: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, TAU * step / DIRECTIONS)
		await _put_player(Vector3(0, 0, 2))
		_player.move_direction = direction
		await run_physics(0.2)
		var start: Vector3 = _player.global_position
		await run_physics(0.3)
		var moved: Vector3 = _player.global_position - start
		check_near(moved.length(), _player.speed * 0.3, 0.02, "distance towards %s" % direction)
		check_direction(moved.normalized(), direction, "direction")
	_close_room()


func test_stops_when_input_stops() -> void:
	await _open_room()
	_player.move_direction = Vector3.RIGHT
	await run_physics(0.5)
	_player.move_direction = Vector3.ZERO
	await run_physics(0.2)
	check_near(_player.velocity.length(), 0.0, 0.001, "speed after letting go")
	_close_room()


func test_never_leaves_the_room() -> void:
	await _open_room()
	# From the middle, a corner and the platform, which is as high as the walls look.
	for start: Vector3 in [Vector3(0, 0, 2), Vector3(-8, 0, 8), Vector3(-5, 1, -4)]:
		for step: int in DIRECTIONS:
			var direction: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, TAU * step / DIRECTIONS)
			await _put_player(start)
			_player.move_direction = direction
			await run_physics(4.0, _check_inside.bind("from %s towards %s" % [start, direction]))
	_close_room()


func test_walls_and_objects_stop_it() -> void:
	await _open_room()
	await _put_player(Vector3(0, 0, 2))
	_player.move_direction = Vector3.RIGHT
	await run_physics(4.0)
	check_near(_player.global_position.x, 9.6, 0.05, "stopped at the east wall")
	await _put_player(Vector3(-4, 0, 8))
	_player.move_direction = Vector3.FORWARD
	await run_physics(2.0)
	check_near(_player.global_position.z, 5.9, 0.05, "stopped at the low wall")
	_close_room()


func test_walks_up_and_down_the_ramp() -> void:
	await _open_room()
	await _put_player(Vector3(2, 0, -4))
	_player.move_direction = Vector3.LEFT
	await run_physics(1.4)
	check_near(_player.global_position.y, 1.0, 0.05, "height on the platform")
	_player.move_direction = Vector3.RIGHT
	await run_physics(1.6)
	check_near(_player.global_position.y, 0.0, 0.05, "height back on the floor")
	_close_room()


func _check_inside(what: String) -> void:
	var at: Vector3 = _player.global_position
	var inside: bool = absf(at.x) <= EDGE and absf(at.z) <= EDGE and at.y > -0.05
	# One message is enough; a character outside stays outside.
	if not inside and failures.is_empty():
		check(false, "%s: got out to %s" % [what, at])


func _open_room() -> void:
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	# These tests steer the character themselves.
	_main.get_node("PlayerInput").free()
	_player = _main.get_node("Player")
	tree().root.add_child(_main)
	await run_physics(0.1)


func _put_player(at: Vector3) -> void:
	_player.move_direction = Vector3.ZERO
	_player.velocity = Vector3.ZERO
	_player.global_position = at
	await run_physics(0.05)


func _close_room() -> void:
	_main.free()
