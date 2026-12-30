extends EnemyLook
## The rusher leans back to warn and throws itself forward to hit. The ground that the
## attack will cover turns red with the warning.

const Phase := PlayerActions.Phase
## Degrees. Positive is backwards.
const WARN_LEAN: float = 28.0
const HIT_LEAN: float = -40.0

@onready var _area: AreaWarning = $"../Area"


func _lean() -> float:
	var amount: float = enemy.actions.progress()
	match enemy.actions.phase:
		Phase.WIND_UP:
			return WARN_LEAN * ease(amount, 0.4)
		Phase.HIT:
			return lerpf(WARN_LEAN, HIT_LEAN, amount)
		Phase.RECOVERY:
			return HIT_LEAN * (1.0 - smoothstep(0.2, 1.0, amount))
	return 0.0


func _show_warning() -> void:
	_area.show_attack(enemy.actions)
