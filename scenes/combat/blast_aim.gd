class_name BlastAim
## Where on the ground a blast goes, apart from who casts it.

## Metres above the ground at which a blast spreads, as high as the middle of a
## character. Lower things don't stop it.
const SPREADS_AT: float = 0.9
## Metres above and below the aim within which it finds the ground.
const GROUND_ABOVE: float = 2.0
const GROUND_BELOW: float = 6.0
## Metres that it stays away from a wall that is in the way.
const BEFORE_WALL: float = 0.3


## A point on the ground for a blast by `own`, who stands at `feet` and faces
## `facing`. `pointed` is the place aimed at, or not finite when the aim is only a
## direction. A wall in the way stops it.
static func point(
	space: PhysicsDirectSpaceState3D,
	own: Hurtbox,
	feet: Vector3,
	facing: Vector3,
	pointed: Vector3,
	data: BlastData
) -> Vector3:
	var wanted: Vector3 = pointed
	if not pointed.is_finite():
		wanted = _nearest_enemy(space, own, facing, data, feet + facing * data.without_enemy)
	var there: Vector3 = Vector3(wanted.x - feet.x, 0, wanted.z - feet.z).limit_length(data.distance)
	there += Vector3(feet.x, wanted.y, feet.z)
	var ground: Vector3 = _ground(space, there + Vector3.UP * GROUND_ABOVE, there)
	var from: Vector3 = own.global_position
	var to: Vector3 = ground + Vector3.UP * SPREADS_AT
	var wall: Dictionary = space.intersect_ray(
		PhysicsRayQueryParameters3D.create(from, to, Melee.WORLD_LAYER)
	)
	if wall.is_empty():
		return ground
	var way: float = maxf(0.0, from.distance_to(wall["position"]) - BEFORE_WALL)
	var before: Vector3 = from + from.direction_to(to) * way
	return _ground(space, before, Vector3(before.x, feet.y, before.z))


static func _nearest_enemy(
	space: PhysicsDirectSpaceState3D,
	own: Hurtbox,
	facing: Vector3,
	data: BlastData,
	fallback: Vector3
) -> Vector3:
	var ahead: AttackData = AttackData.new()
	ahead.reach = data.distance
	ahead.arc = data.search * 2.0
	var from: Vector3 = own.global_position
	var best: Vector3 = fallback
	var nearest: float = INF
	for target: Hurtbox in Melee.targets(space, from, facing, ahead, 1.0, own):
		var away: float = from.distance_to(target.global_position)
		if target.is_enemy != own.is_enemy and not target.health.is_empty() and away < nearest:
			nearest = away
			best = target.global_position
	return best


## The ground straight below, or `fallback` without any.
static func _ground(space: PhysicsDirectSpaceState3D, from: Vector3, fallback: Vector3) -> Vector3:
	var down: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		from, from + Vector3.DOWN * (GROUND_ABOVE + GROUND_BELOW), Melee.WORLD_LAYER
	)
	return space.intersect_ray(down).get("position", fallback)
