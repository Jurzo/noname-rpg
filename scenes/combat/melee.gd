class_name Melee
## Finds what a melee attack reaches.

const WORLD_LAYER: int = 1
const HURTBOX_LAYER: int = 8


## Everything in reach of an attack from `from` towards `facing`, except `own`,
## which is the attacker's, and what is behind a wall.
static func targets(
	space: PhysicsDirectSpaceState3D, from: Vector3, facing: Vector3, attack: AttackData, own: Hurtbox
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
	for result: Dictionary in space.intersect_shape(query):
		var target: Hurtbox = result["collider"]
		var there: Vector3 = target.global_position
		if in_arc(from, facing, there, attack.arc) and not _wall_between(space, from, there):
			found.append(target)
	return found


## Whether a point lies within `arc` degrees centred on `facing`, seen from above.
static func in_arc(from: Vector3, facing: Vector3, point: Vector3, arc: float) -> bool:
	var ahead: Vector2 = Vector2(facing.x, facing.z)
	var there: Vector2 = Vector2(point.x - from.x, point.z - from.z)
	return absf(ahead.angle_to(there)) <= deg_to_rad(arc) / 2.0


static func _wall_between(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3) -> bool:
	var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to, WORLD_LAYER)
	return not space.intersect_ray(ray).is_empty()
