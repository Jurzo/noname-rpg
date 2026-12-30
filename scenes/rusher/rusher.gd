class_name Rusher
extends Enemy
## An enemy that runs to the nearest player and strikes from close by.

## It starts an attack when the target is within this share of its reach, so that
## a small step back isn't enough to get away.
const ATTACK_WITHIN: float = 0.7
## Metres from the middle of a player to its side.
const PLAYER_RADIUS: float = 0.4


func _chase(delta: float) -> Vector3:
	var distance: float = hurtbox.global_position.distance_to(target.center()) - PLAYER_RADIUS
	if distance <= attack.reach * ATTACK_WITHIN and _sees(target):
		state = State.ATTACK
		actions.press_attack(attack)
		return Vector3.ZERO
	var heading: Vector3 = _way_to(target.global_position, delta)
	_turn(heading, delta)
	return _around_others(heading, delta)


## Turns and creeps after the target while it warns, then keeps its direction.
func _attack(delta: float) -> Vector3:
	match actions.phase:
		PlayerActions.Phase.FREE:
			state = State.CHASE
		PlayerActions.Phase.WIND_UP:
			if is_instance_valid(target):
				_turn(PlayerMotion.direction_to_point(global_position, target.global_position), delta)
			return facing()
		PlayerActions.Phase.HIT:
			Melee.strike(actions, hurtbox, facing(), delta)
	return Vector3.ZERO
