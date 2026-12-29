class_name PlayerInput
extends Node
## Turns the local player's keyboard, mouse or controller into requests to one
## character and its camera.

@export var player: Player
@export var camera_rig: CameraRig

## True while the controller was used last, so that a mouse lying still doesn't
## fight the right stick.
var using_controller: bool = false


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton:
		using_controller = true
	elif event is InputEventJoypadMotion:
		var motion: InputEventJoypadMotion = event
		if absf(motion.axis_value) > InputMap.action_get_deadzone(&"aim_right"):
			using_controller = true
	elif event is InputEventKey or event is InputEventMouse:
		using_controller = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"camera_turn_left"):
		camera_rig.turn(-1)
	elif event.is_action_pressed(&"camera_turn_right"):
		camera_rig.turn(1)


func _physics_process(_delta: float) -> void:
	var move: Vector2 = Input.get_vector(
		&"move_left", &"move_right", &"move_up", &"move_down"
	)
	player.move_direction = PlayerMotion.camera_relative(move, camera_rig.yaw)
	player.face(_stick_aim() if using_controller else _mouse_aim())
	# Not as events, because a trigger sends many of them during one press.
	if Input.is_action_just_pressed(&"attack_light"):
		player.attack_light()
	if Input.is_action_just_pressed(&"attack_heavy"):
		player.attack_heavy()
	if Input.is_action_just_pressed(&"dodge"):
		player.dodge()


func _stick_aim() -> Vector3:
	var aim: Vector2 = Input.get_vector(&"aim_left", &"aim_right", &"aim_up", &"aim_down")
	if aim.is_zero_approx():
		# No aim given: look where the character walks instead of moonwalking.
		return player.move_direction
	return PlayerMotion.camera_relative(aim, camera_rig.yaw)


func _mouse_aim() -> Vector3:
	var camera: Camera3D = camera_rig.camera
	var mouse: Vector2 = camera.get_viewport().get_mouse_position()
	var from: Vector3 = player.center()
	var point: Vector3 = PlayerMotion.ray_at_height(
		camera.project_ray_origin(mouse), camera.project_ray_normal(mouse), from.y, from
	)
	return PlayerMotion.direction_to_point(from, point)
