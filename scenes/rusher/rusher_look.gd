extends Node3D
## Shows what the rusher does. It leans back to warn and throws itself forward to
## hit. The ground that the attack will cover turns red with the warning.

const Phase := PlayerActions.Phase
## Degrees. Positive is backwards.
const WARN_LEAN: float = 28.0
const HIT_LEAN: float = -40.0
const STAGGER_LEAN: float = 35.0
const WARN_STRENGTH: float = 0.6
const HIT_STRENGTH: float = 0.95

@export var rusher: Rusher

@onready var _body: MeshInstance3D = $Body
@onready var _area: MeshInstance3D = $"../Area"


# In physics ticks, so that the engine smooths it between them like the body.
func _physics_process(_delta: float) -> void:
	var lean: float = _lean()
	basis = Basis(Vector3.RIGHT, deg_to_rad(lean)).scaled(
		Vector3.ONE * maxf(0.01, 1.0 - rusher.vanished())
	)
	_body.set_instance_shader_parameter(&"flash", 1.0 if rusher.hurtbox.is_flashing() else 0.0)
	_show_area()


func _lean() -> float:
	if rusher.stagger() > 0.0:
		return STAGGER_LEAN * sin(rusher.stagger() * PI)
	var amount: float = rusher.actions.progress()
	match rusher.actions.phase:
		Phase.WIND_UP:
			return WARN_LEAN * ease(amount, 0.4)
		Phase.HIT:
			return lerpf(WARN_LEAN, HIT_LEAN, amount)
		Phase.RECOVERY:
			return HIT_LEAN * (1.0 - smoothstep(0.2, 1.0, amount))
	return 0.0


## The whole area while it warns, and then the part that has been hit.
func _show_area() -> void:
	var amount: float = rusher.actions.progress()
	var end: float = 1.0
	var strength: float = 0.0
	match rusher.actions.phase:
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
	var side: float = deg_to_rad(rusher.attack.arc / 2.0)
	_area.scale = Vector3(rusher.attack.reach, 1, rusher.attack.reach)
	_area.set_instance_shader_parameter(&"start", -side)
	_area.set_instance_shader_parameter(&"end", lerpf(-side, side, end))
	_area.set_instance_shader_parameter(&"strength", strength)
