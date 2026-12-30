class_name ShotAim
## Where a shot goes, apart from who shoots it.

## Metres beside the line of a shot within which an enemy counts as aimed at. As
## thick as the characters.
const IN_LINE: float = 0.4


## Unit direction of a shot by `own` that faces `facing` and flies `flight` metres.
## It tilts up or down to an enemy in its line, because the aim is only level, and
## bends sideways to one within `help` degrees.
static func direction(
	space: PhysicsDirectSpaceState3D, own: Hurtbox, facing: Vector3, flight: float, help: float
) -> Vector3:
	var from: Vector3 = own.global_position
	var ahead: AttackData = AttackData.new()
	ahead.reach = flight
	ahead.arc = 180.0
	var best: Vector3 = facing
	var best_angle: float = INF
	for target: Hurtbox in Melee.targets(space, from, facing, ahead, 1.0, own):
		if target.is_enemy == own.is_enemy or target.health.is_empty():
			continue
		var offset: Vector3 = target.global_position - from
		var level: Vector3 = Vector3(offset.x, 0, offset.z)
		var angle: float = facing.angle_to(level)
		var helped: bool = angle <= deg_to_rad(help)
		if angle >= best_angle or not helped and sin(angle) * level.length() > IN_LINE:
			continue
		best_angle = angle
		var way: Vector3 = level if helped else facing * level.length()
		best = (way + Vector3.UP * offset.y).normalized()
	return best