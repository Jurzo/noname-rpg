class_name ArmouredHurtbox
extends Hurtbox
## A body in armour. Heavy swings break it, light attacks glance off, and full draws of a
## bow need one of its weak spots.

## Share of the damage of a tool that suits, and of one that doesn't.
const FAVOURED: float = 1.5
const POOR: float = 0.75


func take(attack: AttackData, direction: Vector3) -> bool:
	return super.take(_changed(attack, false), direction)


## The same for an attack that landed on a weak spot.
func take_on_weak_spot(attack: AttackData, direction: Vector3) -> bool:
	return super.take(_changed(attack, true), direction)


## Share of its damage that an attack does.
static func share(attack: AttackData, on_weak_spot: bool) -> float:
	match attack.weight:
		AttackData.Weight.LIGHT:
			return 1.0 if on_weak_spot else POOR
		AttackData.Weight.HEAVY:
			return FAVOURED if on_weak_spot or not attack is ShotData else 1.0
	return 1.0


func _changed(attack: AttackData, on_weak_spot: bool) -> AttackData:
	var changed: AttackData = attack.duplicate()
	changed.damage = roundi(attack.damage * share(attack, on_weak_spot))
	return changed
