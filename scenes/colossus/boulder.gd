class_name Boulder
extends Blast
## A thrown stone. The ground where it will land is red while it flies.

## Metres above the thrower's middle that it starts from, and of its way's top above that.
const FROM: float = 2.0
const TOP: float = 2.5
const WARN_STRENGTH: float = 0.6

@onready var _stone: Node3D = $Stone
@onready var _start: Vector3 = _own.global_position + Vector3.UP * FROM


func _ready() -> void:
	# The model is for a stone that hits so many metres around it.
	_stone.scale = Vector3.ONE * _attack.reach / 1.8
	super()


func _show() -> void:
	var flown: float = 1.0 if _landed else minf(1.0, _seconds / _attack.delay)
	var fades: float = maxf(0.0, 1.0 - _seconds / WAVE) if _landed else 1.0
	_area.set_instance_shader_parameter(&"start", -PI)
	_area.set_instance_shader_parameter(&"end", PI)
	_area.set_instance_shader_parameter(
		&"strength", lerpf(WARN_STRENGTH / 2.0, WARN_STRENGTH, flown) * fades
	)
	_area.visible = fades > 0.0
	_light.light_energy = 0.0
	_stone.visible = not _landed
	_stone.global_position = (
		_start.lerp(global_position, flown) + Vector3.UP * TOP * 4.0 * flown * (1.0 - flown)
	)
	_stone.rotation = Vector3(flown * 7.0, 0.0, flown * 3.0)
