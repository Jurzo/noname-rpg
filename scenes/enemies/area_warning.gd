class_name AreaWarning
extends MeshInstance3D
## Paints the ground that a swing will cover red while it warns, and then the part that
## has been hit.

const Phase := PlayerActions.Phase
const WARN_STRENGTH: float = 0.6
const HIT_STRENGTH: float = 0.95


## Shows that all the ground around burns.
func show_burning(attack: AttackData, strength: float) -> void:
	visible = strength > 0.0
	scale = Vector3(attack.reach, 1, attack.reach)
	set_instance_shader_parameter(&"start", -PI)
	set_instance_shader_parameter(&"end", PI)
	set_instance_shader_parameter(&"strength", strength)


## Shows the attack under way, or nothing.
func show_attack(actions: PlayerActions) -> void:
	var amount: float = actions.progress()
	var end: float = 1.0
	var strength: float = 0.0
	match actions.phase:
		Phase.WIND_UP:
			# Visible at once, and stronger as the hit gets closer.
			strength = lerpf(WARN_STRENGTH / 2.0, WARN_STRENGTH, amount)
		Phase.HIT:
			end = amount
			strength = HIT_STRENGTH
		Phase.RECOVERY:
			strength = HIT_STRENGTH * (1.0 - amount * 4.0)
	visible = strength > 0.0
	if not visible:
		return
	var side: float = deg_to_rad(actions.attack.arc / 2.0)
	scale = Vector3(actions.attack.reach, 1, actions.attack.reach)
	set_instance_shader_parameter(&"start", -side)
	set_instance_shader_parameter(&"end", lerpf(-side, side, end))
	set_instance_shader_parameter(&"strength", strength)
