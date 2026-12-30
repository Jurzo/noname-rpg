@abstract
class_name Enemy
extends CharacterBody3D
## What all enemies share: they notice players, find their way, are hit and vanish. Each
## kind decides how it moves and attacks once it is awake.

enum State { WAIT, CHASE, ATTACK }

## Metres from which it notices a player, unless a wall is in between.
const NOTICE_RANGE: float = 8.0
## Metres within which others come along when one notices a player.
const ALERT_RANGE: float = 5.0
## Seconds between two looks at the way to where it goes.
const PATH_EVERY: float = 0.2
## Degrees by which an enemy steps aside for one that is in its way.
const SIDESTEP: float = 80.0
## Seconds that it keeps to the same side after the last one in its way.
const KEEP_SIDE: float = 0.5
## Seconds without getting anywhere after which it tries the other side.
const STUCK_TIME: float = 0.3
## Seconds in which it gets no farther than so many metres, after which it squeezes past
## whoever gives way. Less than the slowest walk, and more than stepping from side to side.
const HELD_UP_TIME: float = 1.0
const HELD_UP_WITHIN: float = 1.5
## Seconds that it stands helpless after an attack that interrupts.
const STAGGER_TIME: float = 0.6

## Metres per second.
@export var speed: float = 4.5
## Metres per second, per second. Also used for stopping.
@export var acceleration: float = 30.0
## Radians per second.
@export var turn_rate: float = 7.0
@export var attack: AttackData
## Whether others that are held up may walk through it. For one that stands still to
## attack from a distance, or it would close a narrow gap for all behind it.
@export var gives_way: bool = false
## Metres between its middle and another enemy's at which the other one steps aside for it.
@export var crowded_within: float = 1.3
## Seconds between its defeat and its removal.
@export var vanish_time: float = 0.3

var state: State = State.WAIT
var target: Player = null
var actions: PlayerActions = PlayerActions.new()

var _path_wait: float = 0.0
var _stuck_for: float = 0.0
var _keep_side: float = 0.0
## 1 passes others on their left as it sees them, and -1 on their right.
var _side: float = 1.0
var _held_up_at: Vector3 = Vector3.INF
var _held_up_for: float = 0.0
## Whom it walks through now.
var _passing: Array[Enemy] = []
var _stagger_left: float = 0.0
var _vanish_left: float
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var hurtbox: Hurtbox = $Hurtbox
@onready var _agent: NavigationAgent3D = $NavigationAgent


func _ready() -> void:
	hurtbox.was_hit.connect(_on_hit)
	_vanish_left = vanish_time


func _physics_process(delta: float) -> void:
	if is_defeated():
		_vanish_left -= delta
		if _vanish_left <= 0.0:
			queue_free()
		return
	actions.tick(delta)
	var heading: Vector3 = Vector3.ZERO
	if _stagger_left > 0.0:
		_stagger_left -= delta
	else:
		match state:
			State.WAIT:
				heading = _wait(delta)
			State.CHASE:
				target = nearest(global_position, _players())
				if target == null:
					state = State.WAIT
				else:
					heading = _chase(delta)
			State.ATTACK:
				heading = _attack(delta)
	var wanted: Vector3 = heading * speed * actions.move_share() * hurtbox.effects.move_share()
	velocity = PlayerMotion.accelerate(velocity, wanted, acceleration * delta)
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= _gravity * delta
	move_and_slide()


## Looks for players. Returns where to walk, as `_chase` does.
func _wait(_delta: float) -> Vector3:
	_look_around()
	return Vector3.ZERO


## Moves towards a good place to attack `target` from, and starts attacks. Returns
## where to walk, as a unit direction or zero.
@abstract func _chase(delta: float) -> Vector3


## Goes on with an attack. Returns where to walk, as `_chase` does.
@abstract func _attack(delta: float) -> Vector3


## The nearest player who still stands, or null.
static func nearest(from: Vector3, players: Array[Player]) -> Player:
	var best: Player = null
	for player: Player in players:
		if player.is_defeated():
			continue
		if best == null or (
			from.distance_squared_to(player.global_position)
			< from.distance_squared_to(best.global_position)
		):
			best = player
	return best


func is_defeated() -> bool:
	return hurtbox.health.is_empty()


## Unit direction it faces.
func facing() -> Vector3:
	return -global_basis.z


## Starts to chase, if it was waiting.
func wake() -> void:
	if state == State.WAIT:
		state = State.CHASE


## How much of the stagger is left, from 1 to 0.
func stagger() -> float:
	return maxf(0.0, _stagger_left / STAGGER_TIME)


## How far it has vanished after its defeat, from 0 to 1.
func vanished() -> float:
	return 1.0 - maxf(0.0, _vanish_left / vanish_time)


func _players() -> Array[Player]:
	var players: Array[Player] = []
	players.assign(get_tree().get_nodes_in_group(&"players"))
	return players


func _look_around() -> void:
	var seen: Array[Player] = _players().filter(_notices)
	if seen.is_empty():
		return
	for other: Enemy in get_tree().get_nodes_in_group(&"enemies"):
		if global_position.distance_to(other.global_position) <= ALERT_RANGE:
			other.wake()


func _notices(player: Player) -> bool:
	return (
		not player.is_defeated()
		and global_position.distance_to(player.global_position) <= NOTICE_RANGE
		and _sees(player)
	)


func _sees(player: Player) -> bool:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	return not Melee.wall_between(space, hurtbox.global_position, player.center())


## Unit direction of the way to a place, around obstacles.
func _way_to(place: Vector3, delta: float) -> Vector3:
	_path_wait -= delta
	if _path_wait <= 0.0:
		_path_wait = PATH_EVERY
		_agent.target_position = place
	return PlayerMotion.direction_to_point(global_position, _agent.get_next_path_position())


## Bends the way past the nearest enemy ahead. Without it, they would queue behind
## the one that got to the player first.
func _around_others(heading: Vector3, delta: float) -> Vector3:
	_pass_who_gives_way(heading, delta)
	_keep_side -= delta
	_stuck_for = _stuck_for + delta if get_real_velocity().length() < speed * 0.25 else 0.0
	if _stuck_for > STUCK_TIME:
		_stuck_for = 0.0
		_side = -_side
	var nearest_ahead: float = INF
	var way: Vector3 = heading
	for other: Enemy in get_tree().get_nodes_in_group(&"enemies"):
		if other in _passing:
			continue
		var offset: Vector3 = other.global_position - global_position
		offset.y = 0.0
		var distance: float = offset.length()
		if other == self or distance >= minf(other.crowded_within, nearest_ahead):
			continue
		if heading.dot(offset) < distance * 0.5:
			continue
		nearest_ahead = distance
		# To the side that the other one leaves more room on.
		if _keep_side <= 0.0:
			_side = -1.0 if heading.cross(offset).y > 0.0 else 1.0
		_keep_side = KEEP_SIDE
		way = heading.rotated(Vector3.UP, _side * deg_to_rad(SIDESTEP))
	return way


## Lets it walk through those who give way, once it is held up, until it is past them.
func _pass_who_gives_way(heading: Vector3, delta: float) -> void:
	_passing = _passing.filter(func(other: Variant) -> bool: return is_instance_valid(other))
	for other: Enemy in _passing.duplicate():
		if global_position.distance_to(other.global_position) > other.crowded_within:
			remove_collision_exception_with(other)
			other.remove_collision_exception_with(self)
			_passing.erase(other)
	_held_up_for += delta
	if not _held_up_at.is_finite() or global_position.distance_to(_held_up_at) > HELD_UP_WITHIN:
		_held_up_at = global_position
		_held_up_for = 0.0
	if _held_up_for < HELD_UP_TIME:
		return
	for other: Enemy in get_tree().get_nodes_in_group(&"enemies"):
		var offset: Vector3 = other.global_position - global_position
		if other == self or not other.gives_way or other in _passing or offset.length() > other.crowded_within:
			continue
		if heading.dot(offset) > 0.0:
			add_collision_exception_with(other)
			other.add_collision_exception_with(self)
			_passing.append(other)


func _turn(direction: Vector3, delta: float) -> void:
	if not direction.is_zero_approx():
		rotation.y = rotate_toward(rotation.y, PlayerMotion.facing_yaw(direction), turn_rate * delta)


func _on_hit(by: AttackData, _direction: Vector3) -> void:
	if is_defeated():
		actions.interrupt()
		# Others can walk through it while it vanishes.
		collision_layer = 0
	elif by.interrupts:
		actions.interrupt()
		_stagger_left = STAGGER_TIME
		state = State.CHASE
	else:
		wake()
