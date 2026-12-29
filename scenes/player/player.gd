class_name Player
extends CharacterBody3D
## A character that moves, turns and fights as asked. It doesn't read input
## itself, so that anything can drive it (D-0004). See `player_input.gd`.

## Metres per second.
@export var speed: float = 5.0
## Metres per second, per second. Also used for stopping.
@export var acceleration: float = 50.0
## Metres per second.
@export var dodge_speed: float = 9.0
@export var weapon: WeaponData

## Where to go on the floor, in world space. Length 1 is full speed.
var move_direction: Vector3 = Vector3.ZERO
var actions: PlayerActions = PlayerActions.new()
## Unit direction of the current or last dodge.
var dodge_direction: Vector3 = Vector3.ZERO

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	actions.dodge_started.connect(_aim_dodge)


func _physics_process(delta: float) -> void:
	var was_dodging: bool = actions.phase == PlayerActions.Phase.DODGE
	actions.tick(delta)
	hurtbox.untouchable = actions.is_untouchable()
	if actions.phase == PlayerActions.Phase.HIT:
		_strike(delta)
	if actions.phase == PlayerActions.Phase.DODGE:
		velocity = dodge_direction * dodge_speed + Vector3.UP * velocity.y
	else:
		var wanted: Vector3 = move_direction.limit_length(1.0) * speed * actions.move_share()
		# A dodge ends at once, or its speed would carry the character on.
		var change: float = INF if was_dodging else acceleration * delta
		velocity = PlayerMotion.accelerate(velocity, wanted, change)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= _gravity * delta
	move_and_slide()


func attack_light() -> void:
	actions.press_attack(weapon.light)


func attack_heavy() -> void:
	actions.press_attack(weapon.heavy)


func dodge() -> void:
	actions.press_dodge()


## Turns towards a direction on the floor. Zero keeps the current facing. So does
## an attack while it can hit, or it could be swept around the whole character.
func face(direction: Vector3) -> void:
	if not direction.is_zero_approx() and actions.phase != PlayerActions.Phase.HIT:
		rotation.y = PlayerMotion.facing_yaw(direction)


## Unit direction the character faces.
func facing() -> Vector3:
	return -global_basis.z


## The middle of the body, which is what the player aims from.
func center() -> Vector3:
	return ($Shape as Node3D).global_position


## Where the character is walking, or backwards when it stands still.
func _aim_dodge() -> void:
	dodge_direction = -facing() if move_direction.is_zero_approx() else move_direction.normalized()


func _strike(delta: float) -> void:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var swept: float = actions.swept(delta)
	for target: Hurtbox in Melee.targets(
		space, center(), facing(), actions.attack, swept, hurtbox
	):
		if target in actions.struck:
			continue
		var away: Vector3 = PlayerMotion.direction_to_point(center(), target.global_position)
		if target.take(actions.attack, away):
			actions.land_on(target)
