class_name Player
extends CharacterBody3D
## A character that moves, turns and fights as asked. It doesn't read input
## itself, so that anything can drive it (D-0004). See `player_input.gd`.

signal defeated

## Metres per second.
@export var speed: float = 5.0
## Metres per second, per second. Also used for stopping.
@export var acceleration: float = 50.0
## Metres per second.
@export var dodge_speed: float = 9.0
## What the character carries, in the order of the keys that pick them.
@export var weapons: Array[WeaponData] = []

## Where to go on the floor, in world space. Length 1 is full speed.
var move_direction: Vector3 = Vector3.ZERO
var actions: PlayerActions = PlayerActions.new()
## Unit direction of the current or last dodge.
var dodge_direction: Vector3 = Vector3.ZERO
## The weapon in hand.
var weapon: WeaponData
## Degrees within which a shot bends to an enemy, for aim that isn't exact.
var aim_help: float = 0.0
## The place that the player points at, or not finite when the aim is only a direction.
var aim_point: Vector3 = Vector3.INF

## The weapon to take when the attack under way is over, or null.
var _next_weapon: WeaponData = null
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	weapon = weapons[0]
	actions.dodge_started.connect(_aim_dodge)
	actions.attack_started.connect(_take_next_weapon)
	actions.shot.connect(_shoot)
	actions.wound_up.connect(_cast)
	hurtbox.was_hit.connect(_on_hit)


func _physics_process(delta: float) -> void:
	if is_defeated():
		move_direction = Vector3.ZERO
		actions.interrupt()
	var was_dodging: bool = actions.phase == PlayerActions.Phase.DODGE
	actions.tick(delta)
	if not actions.is_attacking():
		_take_next_weapon()
	hurtbox.untouchable = actions.is_untouchable()
	if actions.phase == PlayerActions.Phase.HIT:
		Melee.strike(actions, hurtbox, facing(), delta)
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
	_press(_wanted_weapon().light)


func attack_heavy() -> void:
	_press(_wanted_weapon().heavy)


## Lets go of the attack button, which shoots what was drawn.
func release_attack() -> void:
	actions.release_attack()


## Takes a weapon in hand, by its place in `weapons`. During an attack, that waits
## for the end of it.
func switch_to(index: int) -> void:
	if is_defeated() or index >= weapons.size() or weapons[index] == _wanted_weapon():
		return
	_next_weapon = weapons[index]
	# An early press was meant for the other weapon.
	actions.forget_attack()


func switch_to_next() -> void:
	switch_to((weapons.find(_wanted_weapon()) + 1) % weapons.size())


func dodge() -> void:
	actions.press_dodge()


## Turns towards a direction on the floor. Zero keeps the current facing. So does
## an attack while it can hit, or it could be swept around the whole character.
func face(direction: Vector3) -> void:
	if not direction.is_zero_approx() and not is_defeated() and actions.phase != PlayerActions.Phase.HIT:
		rotation.y = PlayerMotion.facing_yaw(direction)


func is_defeated() -> bool:
	return hurtbox.health.is_empty()


## Unit direction the character faces.
func facing() -> Vector3:
	return -global_basis.z


## The middle of the body, which is what the player aims from.
func center() -> Vector3:
	return ($Shape as Node3D).global_position


## The weapon that the next attack will use.
func _wanted_weapon() -> WeaponData:
	return _next_weapon if _next_weapon != null else weapon


func _take_next_weapon() -> void:
	weapon = _wanted_weapon()
	_next_weapon = null


func _press(attack: AttackData) -> void:
	if attack != null:
		actions.press_attack(attack)


func _shoot(drawn: float) -> void:
	var data: ShotData = actions.attack
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var direction: Vector3 = ShotAim.direction(
		space, hurtbox, facing(), data.flight_at(drawn), aim_help
	)
	Arrow.shoot(data, drawn, hurtbox, direction, get_parent())


## Lets a spell go. The sword has none, and hits by itself.
func _cast() -> void:
	if actions.attack is ShotData:
		_shoot(0.0)
	elif actions.attack is BlastData:
		var data: BlastData = actions.attack
		var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
		var at: Vector3 = BlastAim.point(space, hurtbox, global_position, facing(), aim_point, data)
		Blast.cast(data, hurtbox, at, get_parent())


## Where the character is walking, or backwards when it stands still.
func _aim_dodge() -> void:
	dodge_direction = -facing() if move_direction.is_zero_approx() else move_direction.normalized()


func _on_hit(_attack: AttackData, _direction: Vector3) -> void:
	if is_defeated():
		defeated.emit()
