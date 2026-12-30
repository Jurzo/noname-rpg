class_name Melee
## Finds what a melee attack reaches.

const WORLD_LAYER: int = 1
const HURTBOX_LAYER: int = 8
## The physics engine silently drops what it finds beyond this many.
const MAX_TARGETS: int = 256


## Hits what the attack under way reaches in this tick, each target once. The
## attacker is `own`, and it faces `facing`.
static func strike(actions: PlayerActions, own: Hurtbox, facing: Vector3, delta: float) -> void:
	var space: PhysicsDirectSpaceState3D = own.get_world_3d().direct_space_state
	var from: Vector3 = own.global_position
	var swept: float = actions.swept(delta)
	for target: Hurtbox in targets(space, from, facing, actions.attack, swept, own):
		if target in actions.struck:
			continue
		var away: Vector3 = PlayerMotion.direction_to_point(from, target.global_position)
		if target.take(actions.attack, away):
			actions.land_on(target)


## Everything that an attack from `from` towards `facing` has reached when the
## weapon has come through `swept` of its arc, from 0 to 1. Leaves out `own`,
## which is the attacker's, other enemies when it is an enemy's, what is behind a wall,
## and weak spots, unless they are asked for: they are for shots, and the body around
## them is hit already.
static func targets(
	space: PhysicsDirectSpaceState3D,
	from: Vector3,
	facing: Vector3,
	attack: AttackData,
	swept: float,
	own: Hurtbox,
	weak_spots: bool = false
) -> Array[Hurtbox]:
	var ball: SphereShape3D = SphereShape3D.new()
	ball.radius = attack.reach
	var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	query.shape = ball
	query.transform.origin = from
	query.collision_mask = HURTBOX_LAYER
	query.collide_with_areas = true
	query.collide_with_bodies = false
	query.exclude = [own.get_rid()]
	var found: Array[Hurtbox] = []
	for result: Dictionary in space.intersect_shape(query, MAX_TARGETS):
		var target: Hurtbox = result["collider"]
		if own.is_enemy and target.is_enemy or target is WeakSpot and not weak_spots:
			continue
		var there: Vector3 = target.global_position
		var along: float = along_arc(from, facing, there, attack.arc)
		if along >= 0.0 and along <= swept and not wall_between(space, from, there):
			found.append(target)
	return found


## Where a point lies on an arc of `arc` degrees centred on `facing`, seen from
## above: 0 at its right end, where a swing starts, and 1 at its left end.
static func along_arc(from: Vector3, facing: Vector3, point: Vector3, arc: float) -> float:
	var ahead: Vector2 = Vector2(facing.x, facing.z)
	var there: Vector2 = Vector2(point.x - from.x, point.z - from.z)
	return 0.5 - rad_to_deg(ahead.angle_to(there)) / arc


static func wall_between(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3) -> bool:
	var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to, WORLD_LAYER)
	return not space.intersect_ray(ray).is_empty()
