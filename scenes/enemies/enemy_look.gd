@abstract
class_name EnemyLook
extends Node3D
## Shows what an enemy does. It leans with its attacks, staggers, flashes when it is hit
## and shrinks when it is defeated. Each kind shows its own warning on the ground.

## Degrees. Positive is backwards.
const STAGGER_LEAN: float = 35.0

@export var enemy: Enemy

@onready var _body: MeshInstance3D = $Body


# In physics ticks, so that the engine smooths it between them like the body.
func _physics_process(_delta: float) -> void:
	var lean: float = _lean()
	if enemy.stagger() > 0.0:
		lean = STAGGER_LEAN * sin(enemy.stagger() * PI)
	basis = Basis(Vector3.RIGHT, deg_to_rad(lean)).scaled(
		Vector3.ONE * maxf(0.01, 1.0 - enemy.vanished())
	)
	_body.set_instance_shader_parameter(&"flash", 1.0 if enemy.hurtbox.is_flashing() else 0.0)
	_show_warning()


## Degrees that its attack makes it lean.
@abstract func _lean() -> float


@abstract func _show_warning() -> void
