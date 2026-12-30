class_name ShotAim
## Where a shot goes, apart from who shoots it.

## Metres beside the line of a shot within which an enemy counts as aimed at. As
## thick as the characters.
const IN_LINE: float = 0.4
## Metres by which a weak spot counts as nearer than the middle of its body, at least.
const BEFORE_BODY: float = 0.01


## Unit direction of a shot by `own` that faces `facing` and flies `flight` metres.
## It tilts up or down to the nearest enemy in its line, because the aim is only
## level. Without one, it bends to the enemy that is the fewest degrees beside the
## aim, up to `help`. So help never turns a hit into a miss. An open weak spot in the line
## comes before the body that it is on.
static func direction(
	space: PhysicsDirectSpaceState3D, own: Hurtbox, facing: Vector3, flight: float, help: float
) -> Vector3:
	var from: Vector3 = own.global_position
	var ahead: AttackData = AttackData.new()
	ahead.reach = flight
	ahead.arc = 180.0
	var in_line: Vector3 = Vector3.ZERO
	var nearest: float = INF
	var beside: Vector3 = Vector3.ZERO
	var fewest: float = deg_to_rad(help)
	for target: Hurtbox in Melee.targets(space, from, facing, ahead, 1.0, own, true):
		if target.is_enemy == own.is_enemy or target.health.is_empty():
			continue
		var offset: Vector3 = target.global_position - from
		var level: Vector3 = _level(offset)
		var angle: float = facing.angle_to(level)
		var spot: WeakSpot = target as WeakSpot
		var away: float = level.length()
		var wide: float = IN_LINE
		if spot != null:
			away = minf(away, _level(spot.body.global_position - from).length() - BEFORE_BODY)
			wide = spot.radius
		if sin(angle) * level.length() <= wide:
			if away < nearest:
				nearest = away
				in_line = facing * level.length() + Vector3.UP * offset.y
		elif angle <= fewest:
			fewest = angle
			beside = offset
	if in_line != Vector3.ZERO:
		return in_line.normalized()
	return beside.normalized() if beside != Vector3.ZERO else facing


static func _level(offset: Vector3) -> Vector3:
	return Vector3(offset.x, 0, offset.z)
