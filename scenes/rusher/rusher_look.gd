extends EnemyLook
## The rusher leans back to warn and throws itself forward to hit. The ground that the
## attack will cover turns red with the warning.

const Phase := PlayerActions.Phase
## Degrees. Positive is backwards.
const WARN_LEAN: float = 28.0
const HIT_LEAN: float = -40.0
const WARN_STRENGTH: float = 0.6
const HIT_STRENGTH: float = 0.95

@onready var _area: MeshInstance3D = $"../Area"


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


## The whole area while it warns, and then the part that has been hit.
func _show_warning() -> void:
	var amount: float = enemy.actions.progress()
	var end: float = 1.0
	var strength: float = 0.0
	match enemy.actions.phase:
		Phase.WIND_UP:
			# Visible at once, and stronger as the hit gets closer.
			strength = lerpf(WARN_STRENGTH / 2.0, WARN_STRENGTH, amount)
		Phase.HIT:
			end = amount
			strength = HIT_STRENGTH
		Phase.RECOVERY:
			strength = HIT_STRENGTH * (1.0 - amount * 4.0)
	_area.visible = strength > 0.0
	if not _area.visible:
		return
	var side: float = deg_to_rad(enemy.attack.arc / 2.0)
	_area.scale = Vector3(enemy.attack.reach, 1, enemy.attack.reach)
	_area.set_instance_shader_parameter(&"start", -side)
	_area.set_instance_shader_parameter(&"end", lerpf(-side, side, end))
	_area.set_instance_shader_parameter(&"strength", strength)
