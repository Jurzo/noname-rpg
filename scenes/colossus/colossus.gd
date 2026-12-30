class_name Colossus
extends Enemy
## The boss of the forest. Slow and in armour, with weak spots that open while it is tired
## from a slam or a sweep. It stays in its clearing, and forgets a fight that nobody
## is left in.

## Metres from its home, where it stands at first, within which a player starts the fight,
## and beyond which a player has left it.
const STARTS_WITHIN: float = 8.0
const LEFT_BEYOND: float = 14.0
## Metres from its home that it goes at most.
const STAYS_WITHIN: float = 7.5
## It strikes when the target is within this share of its reach.
const ATTACK_WITHIN: float = 0.75
## Metres from the middle of a player to its side.
const PLAYER_RADIUS: float = 0.4
## Metres from which a target counts as far, and seconds of that before it throws.
const FAR: float = 6.0
const FAR_TIME: float = 1.2
## Seconds without getting close enough to strike, after which it throws at any distance.
const KEPT_AWAY_TIME: float = 3.5
## Seconds from one attack to the next, in the first and the second half of its health.
const REST: float = 1.4
const SHORT_REST: float = 0.7
## Metres from home at which the helpers that it calls appear, and degrees to each side
## of where it faces.
const HELPERS_AT: float = 6.5
const HELPERS_SIDE: float = 75.0

@export var sweep: AttackData
@export var throw: BlastData
## The attack that hits nobody, and calls helpers.
@export var call_helpers: AttackData
@export var helper: PackedScene
@export var weak_spots: Array[WeakSpot] = []

## Where it stands without a fight.
var home: Transform3D

var _rest_left: float = 0.0
var _far_for: float = 0.0
var _kept_away_for: float = 0.0
var _has_called: bool = false
var _helpers: Array[Enemy] = []
## Whether the next strike is a sweep.
var _sweeps_next: bool = false

@onready var _standing: CollisionShape3D = $Hurtbox/Standing
@onready var _slumped: CollisionShape3D = $Hurtbox/Slumped


func _ready() -> void:
	super()
	home = global_transform
	actions.wound_up.connect(_on_wound_up)


func _physics_process(delta: float) -> void:
	if state != State.WAIT and not is_defeated() and nearest(global_position, _players()) == null:
		_forget_fight()
	_rest_left -= delta
	super(delta)
	_open_weak_spots(is_tired())


## Whether a fight is on.
func is_fighting() -> bool:
	return state != State.WAIT and not is_defeated()


## Whether its weak spots are open, after a big attack.
func is_tired() -> bool:
	return (
		actions.phase == PlayerActions.Phase.RECOVERY
		and actions.attack in [attack, sweep]
		and not is_defeated()
	)


func is_in_second_half() -> bool:
	return hurtbox.health.current * 2 < hurtbox.health.maximum


## Only those in the fight.
func _players() -> Array[Player]:
	return super().filter(
		func(player: Player) -> bool: return _from_home(player.global_position) <= LEFT_BEYOND
	)


func _notices(player: Player) -> bool:
	return not player.is_defeated() and _from_home(player.global_position) <= STARTS_WITHIN


## Walks home, and waits there.
func _wait(delta: float) -> Vector3:
	_look_around()
	if _from_home(global_position) < 0.2:
		rotation.y = rotate_toward(rotation.y, home.basis.get_euler().y, turn_rate * delta)
		return Vector3.ZERO
	var heading: Vector3 = PlayerMotion.direction_to_point(global_position, home.origin)
	_turn(heading, delta)
	return heading


func _chase(delta: float) -> Vector3:
	var to: Vector3 = PlayerMotion.direction_to_point(global_position, target.global_position)
	var away: float = _flat(target.global_position - global_position) - PLAYER_RADIUS
	var can_strike: bool = away <= attack.reach * ATTACK_WITHIN
	_far_for = _far_for + delta if away > FAR else 0.0
	_kept_away_for = 0.0 if can_strike else _kept_away_for + delta
	_turn(to, delta)
	if _rest_left <= 0.0:
		if is_in_second_half() and not _has_called:
			_has_called = true
			_start(call_helpers)
			return Vector3.ZERO
		if can_strike:
			var beside: bool = rad_to_deg(facing().angle_to(to)) > attack.arc / 2.0
			_sweeps_next = _sweeps_next or beside
			_start(sweep if _sweeps_next and away <= sweep.reach * ATTACK_WITHIN else attack)
			return Vector3.ZERO
		if _far_for >= FAR_TIME or _kept_away_for >= KEPT_AWAY_TIME:
			_start(throw)
			return Vector3.ZERO
	if away <= sweep.reach * ATTACK_WITHIN or _is_at_its_edge(to):
		return Vector3.ZERO
	return to


## Whether another step that way takes it farther from home than it may go.
func _is_at_its_edge(to: Vector3) -> bool:
	var there: float = _from_home(global_position + to * 0.5)
	return there > STAYS_WITHIN and there > _from_home(global_position)


func _start(wanted: AttackData) -> void:
	state = State.ATTACK
	_far_for = 0.0
	_kept_away_for = 0.0
	if wanted != throw and wanted != call_helpers:
		_sweeps_next = wanted == attack
	actions.press_attack(wanted)


## Turns after the target while it warns of a slam. Then it keeps its direction.
func _attack(delta: float) -> Vector3:
	match actions.phase:
		PlayerActions.Phase.FREE:
			state = State.CHASE
			_rest_left = SHORT_REST if is_in_second_half() else REST
		PlayerActions.Phase.WIND_UP:
			if is_instance_valid(target) and actions.attack != sweep:
				_turn(PlayerMotion.direction_to_point(global_position, target.global_position), delta)
		PlayerActions.Phase.HIT:
			Melee.strike(actions, hurtbox, facing(), delta)
	return Vector3.ZERO


func _on_wound_up() -> void:
	if actions.attack == throw and is_instance_valid(target):
		var ground: Vector3 = target.global_position
		Blast.cast(throw, hurtbox, ground, get_parent())
	elif actions.attack == call_helpers:
		_call()


## Helpers come from the edge of the clearing, one on each side.
func _call() -> void:
	for side: float in [-1.0, 1.0]:
		var out: Vector3 = facing().rotated(Vector3.UP, deg_to_rad(HELPERS_SIDE) * side)
		var made: Enemy = helper.instantiate()
		get_parent().add_child(made)
		made.global_position = home.origin + out * HELPERS_AT
		made.reset_physics_interpolation()
		made.wake()
		_helpers.append(made)


## Tired, it kneels, so that shots get to its heart. They have to come from the front.
func _open_weak_spots(open: bool) -> void:
	for spot: WeakSpot in weak_spots:
		if spot.is_open != open:
			spot.is_open = open
	_standing.disabled = open
	_slumped.disabled = not open


## Everything is as before the fight, and it walks home.
func _forget_fight() -> void:
	state = State.WAIT
	target = null
	actions.interrupt()
	hurtbox.effects.clear()
	hurtbox.health.refill()
	_rest_left = 0.0
	_far_for = 0.0
	_kept_away_for = 0.0
	_has_called = false
	_sweeps_next = false
	_dismiss_helpers()


func _dismiss_helpers() -> void:
	for other: Variant in _helpers:
		if is_instance_valid(other):
			var left: Enemy = other
			left.hurtbox.health.lose(left.hurtbox.health.current)
	_helpers.clear()


## Nothing interrupts it.
func _on_hit(_by: AttackData, _direction: Vector3) -> void:
	if is_defeated():
		actions.interrupt()
		collision_layer = 0
		_dismiss_helpers()
	else:
		wake()


func _from_home(place: Vector3) -> float:
	return _flat(place - home.origin)


func _flat(offset: Vector3) -> float:
	return Vector2(offset.x, offset.z).length()
