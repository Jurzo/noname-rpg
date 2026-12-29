class_name PlayerMotion
## Movement and aim maths, apart from the nodes that use it.
## Yaw is in radians around Y. At yaw 0 the camera looks along -Z.

## Closer to the character than this, an aim point gives no steady direction.
const MIN_AIM_DISTANCE: float = 0.2


## Turns a stick or WASD vector (x right, y down) into a direction on the floor,
## as seen through a camera with this yaw. Keeps the length, up to 1.
static func camera_relative(input: Vector2, camera_yaw: float) -> Vector3:
	var limited: Vector2 = input.limit_length(1.0)
	return Vector3(limited.x, 0.0, limited.y).rotated(Vector3.UP, camera_yaw)


## Moves the horizontal part of `velocity` towards `wanted`, and leaves the
## vertical part alone.
static func accelerate(velocity: Vector3, wanted: Vector3, max_change: float) -> Vector3:
	var flat: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	flat = flat.move_toward(Vector3(wanted.x, 0.0, wanted.z), max_change)
	return Vector3(flat.x, velocity.y, flat.z)


## Unit direction on the floor from the character to the aim point, or zero when
## the point is too close to tell.
static func direction_to_point(from: Vector3, point: Vector3) -> Vector3:
	var offset: Vector3 = Vector3(point.x - from.x, 0.0, point.z - from.z)
	return offset.normalized() if offset.length() >= MIN_AIM_DISTANCE else Vector3.ZERO


## Where a ray from the camera meets the horizontal plane at `height`. Returns
## `fallback` when it never does.
static func ray_at_height(
	origin: Vector3, direction: Vector3, height: float, fallback: Vector3
) -> Vector3:
	var hit: Variant = Plane(Vector3.UP, height).intersects_ray(origin, direction)
	return hit if hit != null else fallback


## Yaw that makes a node's -Z axis point along `direction`.
static func facing_yaw(direction: Vector3) -> float:
	return atan2(-direction.x, -direction.z)
