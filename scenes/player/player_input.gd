class_name PlayerInput
extends Node
## Turns the local player's keyboard, mouse or controller into requests to one
## character and its camera.

## Degrees within which a shot bends to an enemy with a controller, because a stick
## is less exact than a mouse.
const STICK_AIM_HELP: float = 8.0
## Seconds without a notch of the mouse wheel after which the next one counts. One
## flick turns it by several.
const WHEEL_PAUSE: float = 0.15

@export var player: Player
@export var camera_rig: CameraRig

## True while the controller was used last, so that a mouse lying still doesn't
## fight the right stick.
var using_controller: bool = false

var _wheel_wait: float = 0.0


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
	elif event.is_action_pressed(&"weapon_1"):
		player.switch_to(0)
	elif event.is_action_pressed(&"weapon_2"):
		player.switch_to(1)
	elif event.is_action_pressed(&"weapon_3"):
		player.switch_to(2)
	elif event.is_action_pressed(&"weapon_next"):
		if event is not InputEventMouseButton:
			player.switch_to_next()
			return
		if _wheel_wait <= 0.0:
			player.switch_to_next()
		_wheel_wait = WHEEL_PAUSE


func _physics_process(delta: float) -> void:
	_wheel_wait = maxf(0.0, _wheel_wait - delta)
	var move: Vector2 = Input.get_vector(
		&"move_left", &"move_right", &"move_up", &"move_down"
	)
	player.move_direction = PlayerMotion.camera_relative(move, camera_rig.yaw)
	player.aim_point = Vector3.INF if using_controller else _mouse_point(player.global_position.y)
	player.face(_stick_aim() if using_controller else _mouse_aim())
	player.aim_help = STICK_AIM_HELP if using_controller else 0.0
	# Not as events, because a trigger sends many of them during one press.
	if Input.is_action_just_pressed(&"attack_light"):
		player.attack_light()
	if not Input.is_action_pressed(&"attack_light"):
		player.release_attack()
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
	var from: Vector3 = player.center()
	return PlayerMotion.direction_to_point(from, _mouse_point(from.y))


## What the mouse points at: a place at this height, or an enemy, unless the sword is
## in hand.
func _mouse_point(height: float) -> Vector3:
	var camera: Camera3D = camera_rig.camera
	var mouse: Vector2 = camera.get_viewport().get_mouse_position()
	var origin: Vector3 = camera.project_ray_origin(mouse)
	var normal: Vector3 = camera.project_ray_normal(mouse)
	var point: Vector3 = PlayerMotion.ray_at_height(origin, normal, height, player.center())
	if player.weapon.kind == WeaponData.Kind.MELEE:
		return point
	return _pointed_at(origin, origin + normal * camera.far, point)


## The middle of the enemy under the mouse, or `fallback` without one. The head of an
## enemy is drawn over the floor behind it, so a shot at that floor would miss.
func _pointed_at(from: Vector3, to: Vector3, fallback: Vector3) -> Vector3:
	var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		from, to, Melee.HURTBOX_LAYER, [player.hurtbox.get_rid()]
	)
	ray.collide_with_areas = true
	ray.collide_with_bodies = false
	var hit: Dictionary = player.get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty() or not (hit["collider"] as Hurtbox).is_enemy:
		return fallback
	return (hit["collider"] as Hurtbox).global_position
