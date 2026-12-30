class_name Shooter
extends Enemy
## An enemy that keeps its distance and shoots at the nearest player. It backs off from
## one who comes close, and looks for a place with a free line when something is in the way.

## Metres from its target within which it is content. The farthest is less than the camera
## shows upwards, so that a player can always see who shoots.
const NEAREST: float = 6.0
const FARTHEST: float = 9.0
## Metres from the target of the places that it looks at, the best first. Away from both
## limits, so that a small step of the target doesn't send it off again.
const PLACES_AT: Array[float] = [7.5, 8.3, 6.7]
## Directions from the target in which it looks for a place.
const PLACES_AROUND: int = 16
## Seconds between two looks for a better place.
const LOOK_EVERY: float = 0.3
## Metres of a way past the target that it avoids, and how much longer a way it takes for it.
const TOO_CLOSE: float = 4.0
const DETOUR: float = 12.0
## Metres from its place at which it is there.
const THERE: float = 0.4
## The same while it can't shoot yet. A step beside its place, a tree may be in the way.
const EXACTLY_THERE: float = 0.1
## Metres between two shooters' places.
const APART: float = 2.0
## Metres to each side of a shot that must be free too, or it would graze a tree.
const SHOT_SIDE: float = 0.3
## Seconds from the start of one attack to the start of the next.
const SHOOT_EVERY: float = 2.0

## Where it is going, or not finite when it stays.
var place: Vector3 = Vector3.INF

## Metres beside a shot that must be free now. None while there is no good place, or it
## would press against a player who stands close to a wall, without ever shooting.
var _room: float = SHOT_SIDE
var _look_wait: float = 0.0
var _shot_wait: float = 0.0


func _ready() -> void:
	super()
	actions.wound_up.connect(_shoot)


func _physics_process(delta: float) -> void:
	_shot_wait -= delta
	_look_wait -= delta
	super(delta)


func _chase(delta: float) -> Vector3:
	var free: bool = _can_hit_from(hurtbox.global_position, _room)
	if free and _shot_wait <= 0.0 and _distance_from(global_position) <= FARTHEST:
		_shot_wait = SHOOT_EVERY
		state = State.ATTACK
		actions.press_attack(attack)
		return Vector3.ZERO
	if _look_wait <= 0.0:
		_look_wait = LOOK_EVERY
		_choose_place(free)
	var heading: Vector3 = Vector3.ZERO
	if place.is_finite():
		heading = _way_to(place, delta)
		if _flat(place - global_position).length() <= (THERE if free else EXACTLY_THERE):
			place = Vector3.INF
			heading = Vector3.ZERO
	# It backs off with its eyes on the target.
	_turn(_to_target() if free or heading.is_zero_approx() else heading, delta)
	return _around_others(heading, delta) if not heading.is_zero_approx() else heading


## Turns after the target while it warns. The shot then goes where it faces.
func _attack(delta: float) -> Vector3:
	match actions.phase:
		PlayerActions.Phase.FREE:
			state = State.CHASE
		PlayerActions.Phase.WIND_UP:
			if is_instance_valid(target):
				_turn(_to_target(), delta)
	return Vector3.ZERO


func _shoot() -> void:
	var data: ShotData = attack
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var direction: Vector3 = ShotAim.direction(space, hurtbox, facing(), data.flight, 0.0)
	Arrow.shoot(data, 0.0, hurtbox, direction, get_parent())


## Keeps the place it has or stands on while that is good, and looks for another if not.
func _choose_place(free: bool) -> void:
	if place.is_finite() and _is_good(place):
		return
	var here: float = _distance_from(global_position)
	place = Vector3.INF
	if not free or here < NEAREST or here > FARTHEST:
		place = _find_place()
		_room = SHOT_SIDE if place.is_finite() else 0.0
		if not place.is_finite() and (not free or here > FARTHEST):
			# No good place is left, so at least closer.
			place = target.global_position


## The nearest good place around the target that it can walk to. Not finite without any.
func _find_place() -> Vector3:
	var costs: Dictionary[Vector3, float] = {}
	for distance: float in PLACES_AT:
		for i: int in PLACES_AROUND:
			var side: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, TAU * i / PLACES_AROUND)
			var there: Vector3 = target.global_position + side * distance
			costs[there] = _cost_of_way(there)
	var places: Array[Vector3] = costs.keys()
	places.sort_custom(func(a: Vector3, b: Vector3) -> bool: return costs[a] < costs[b])
	var map: RID = _agent.get_navigation_map()
	for there: Vector3 in places:
		# A place inside a tree has its nearest ground somewhere else.
		var ground: Vector3 = NavigationServer3D.map_get_closest_point(map, there)
		if _flat(ground - there).length() > THERE or not _is_good(ground):
			continue
		var way: PackedVector3Array = NavigationServer3D.map_get_path(
			map, global_position, ground, true
		)
		if not way.is_empty() and _flat(way[-1] - ground).length() <= THERE:
			return ground
	return Vector3.INF


## Metres to a place, and more when the way there leads past the target.
func _cost_of_way(there: Vector3) -> float:
	var feet: Vector3 = target.global_position
	var closest: Vector3 = Geometry3D.get_closest_point_to_segment(feet, global_position, there)
	var past_target: bool = (
		_distance_from(closest) < minf(TOO_CLOSE, _distance_from(global_position) - 0.1)
	)
	return _flat(there - global_position).length() + (DETOUR if past_target else 0.0)


## Whether a place is at the right distance, not another shooter's, and has a free line.
func _is_good(there: Vector3) -> bool:
	var distance: float = _distance_from(there)
	if distance < NEAREST or distance > FARTHEST:
		return false
	for other: Enemy in get_tree().get_nodes_in_group(&"enemies"):
		var shooter: Shooter = other as Shooter
		if shooter == null or shooter == self:
			continue
		var taken: Vector3 = (
			shooter.place if shooter.place.is_finite() else shooter.global_position
		)
		if _flat(taken - there).length() < APART:
			return false
	return _can_hit_from(there + hurtbox.position, SHOT_SIDE + EXACTLY_THERE)


## Whether nothing solid is between a point and the target, and `room` metres beside that.
func _can_hit_from(from: Vector3, room: float) -> bool:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var to: Vector3 = target.center()
	var side: Vector3 = _flat(to - from).normalized().cross(Vector3.UP) * room
	for shift: Vector3 in [Vector3.ZERO, side, -side] as Array[Vector3]:
		if Melee.wall_between(space, from + shift, to + shift):
			return false
	return true


func _to_target() -> Vector3:
	return PlayerMotion.direction_to_point(global_position, target.global_position)


func _distance_from(point: Vector3) -> float:
	return _flat(target.global_position - point).length()


func _flat(offset: Vector3) -> Vector3:
	return Vector3(offset.x, 0, offset.z)
