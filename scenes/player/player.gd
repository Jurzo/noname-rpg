class_name Player
extends CharacterBody3D
## A character that moves and turns as asked. It doesn't read input itself, so
## that anything can drive it (D-0004). See `player_input.gd`.

## Metres per second.
@export var speed: float = 5.0
## Metres per second, per second. Also used for stopping.
@export var acceleration: float = 50.0

## Where to go on the floor, in world space. Length 1 is full speed.
var move_direction: Vector3 = Vector3.ZERO

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _physics_process(delta: float) -> void:
	var wanted: Vector3 = move_direction.limit_length(1.0) * speed
	velocity = PlayerMotion.accelerate(velocity, wanted, acceleration * delta)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= _gravity * delta
	move_and_slide()


## Turns towards a direction on the floor. Zero keeps the current facing.
func face(direction: Vector3) -> void:
	if not direction.is_zero_approx():
		rotation.y = PlayerMotion.facing_yaw(direction)


## Unit direction the character faces.
func facing() -> Vector3:
	return -global_basis.z


## The middle of the body, which is what the player aims from.
func center() -> Vector3:
	return ($Shape as Node3D).global_position
