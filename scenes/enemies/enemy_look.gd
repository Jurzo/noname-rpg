@abstract
class_name EnemyLook
extends Node3D
## Shows what an enemy does. It leans with its attacks, staggers, flashes when it is hit
## and shrinks when it is defeated. Each kind shows its own warning on the ground.

## Degrees. Positive is backwards.
const STAGGER_LEAN: float = 35.0

@export var enemy: Enemy


# In physics ticks, so that the engine smooths it between them like the body.
func _physics_process(_delta: float) -> void:
	var lean: float = _lean()
	if enemy.stagger() > 0.0:
		lean = STAGGER_LEAN * sin(enemy.stagger() * PI)
	basis = Basis(Vector3.RIGHT, deg_to_rad(lean)).scaled(
		Vector3.ONE * maxf(0.01, _size())
	)
	_flash(1.0 if enemy.hurtbox.is_flashing() else 0.0)
	_show_warning()


## Share of its size that it has.
func _size() -> float:
	return 1.0 - enemy.vanished()


## 1 makes it bright white.
func _flash(amount: float) -> void:
	($Body as MeshInstance3D).set_instance_shader_parameter(&"flash", amount)


## Degrees that its attack makes it lean.
@abstract func _lean() -> float


@abstract func _show_warning() -> void
