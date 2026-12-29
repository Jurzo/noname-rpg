class_name CameraMotion
## Camera maths, apart from the nodes that use it. Gives the same result however
## a stretch of time is cut into frames.


## Follows a target that moved in a straight line from `target_before` to
## `target_now` during `delta`. Higher `rate` follows more tightly.
##
## The usual `lerp(target, 1 - exp(-rate * delta))` treats the target as standing
## still within a frame, so it trails less at low frame rates. This is the exact
## answer for a moving one.
static func follow(
	position: Vector3, target_before: Vector3, target_now: Vector3, rate: float, delta: float
) -> Vector3:
	if delta <= 0.0:
		return position
	var trail: Vector3 = (target_now - target_before) / (rate * delta)
	return target_now - trail + (position - target_before + trail) * exp(-rate * delta)


## Moves an angle towards a goal that stands still.
static func approach_angle(angle: float, goal: float, rate: float, delta: float) -> float:
	return lerpf(goal, angle, exp(-rate * delta))
